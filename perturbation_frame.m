function [depth_map, nu] = perturbation_frame(reference, width, resolution, depth_levels, ...
    computation_mode, min_depth, max_search_depth)
% PERTURBATION_FRAME  Escape-depth map of a deep frame, by perturbation about a reference orbit.
%   depth_map = perturbation_frame(reference, width, resolution, depth_levels, ...
%       computation_mode, min_depth, max_search_depth)
%   [depth_map, nu] = perturbation_frame(...)
%
%   GENERATE_FRAME's deep path (USE_PERTURBATION), for frames whose pixels are too
%   close together for double. The frame's centre C is iterated once in arbitrary
%   precision (REFERENCE_ORBIT), giving the orbit Z_n, and every pixel c = C + dc is
%   iterated in double as its difference from that orbit, d_n = z_n - Z_n:
%
%     d_(n+1) = (2 Z_n + d_n) d_n + dc,   z_(n+1) = Z_(n+1) + d_(n+1)
%
%   which is z = z^2 + c exactly, rearranged so that the tiny dc and d are never
%   added to the large Z and lost. dc is the pixel's offset from the frame centre,
%   (k - (resolution(1) + 1) / 2) * width / (resolution(1) - 1) across and the like
%   down, as COMPLEX_AT_PIXEL and FRAME_GRID place pixels; a double holds it to 16
%   digits down to about 1e-300, so a frame narrower than 1e-290 is refused
%   (GENERATE_FRAME). The escape test is the direct path's, abs(z) > 2 with its square
%   root taken only where |z|^2 > 3.99 (S2.1), on the same step indices, step 0
%   testing z = c, so the depths are those of ESCAPE_DEPTH_FROM had it the digits.
%
%   Glitches are avoided by rebasing (Zhuoran's method): where |z| < |d|, the pixel
%   has strayed from the reference far enough that d holds z less precisely than z
%   itself would, so d is set to z and the pixel follows the orbit again from its
%   start, Z_0 = 0; also where the orbit ends, at the step where the reference itself
%   escaped. So one reference serves every pixel, whatever its depth, and the
%   reference needs to be computed no further than the frame's last step.
%
%   The iteration cap is GENERATE_FRAME's adaptive rule, on both paths: the search for
%   the shallowest escape, m, stops after step index max_search_depth, and a frame
%   with an escape runs on to step m + depth_levels - 1. The CPU path iterates the
%   whole frame, vectorised over the pixels not yet escaped, as GENERATE_FRAME's
%   direct CPU path does; the GPU path runs a per-pixel arrayfun kernel that reads the
%   orbit from upvalue gpuArrays, in passes, first with a cap guessed from min_depth
%   and doubled until a pixel escapes, each pass resuming every pixel where the last
%   stopped, as the direct GPU path does (S3.4). Both do the same operations in the
%   same order in double, so they give the same map. Unlike the direct path, no pixel
%   is retired early as cycling: a pixel's value is the sum of the orbit's and its
%   own, which does not repeat exactly, so a frame with no escape runs every step to
%   max_search_depth.
%
%   With a second output, each escaped pixel's continuous depth nu (SMOOTH_DEPTH) is
%   returned too, from its value at its escape step, z = Z + d, which perturbation
%   gives to double's relative precision, iterated on directly in double, with c the
%   centre rounded to double plus dc: once |z| exceeds 2, c changes the steps after by
%   no more than its own rounding, far below what nu resolves. The CPU path keeps each
%   pixel's value as it escapes; the GPU kernel leaves an escaped pixel's d and its
%   place in the orbit as they were at its escape step, from which z is formed again,
%   and takes nu on the GPU too (SMOOTH_DEPTH), not gathering the frame first: its nu
%   can differ from the CPU path's by a rounding step.
%
% Inputs
%   reference         the centre's orbit, a struct from REFERENCE_ORBIT, with at least
%                     max_search_depth + depth_levels + 1 steps unless it escaped
%   width             frame width, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   computation_mode  'cpu' or 'gpu' (GENERATE_FRAME has checked canUseGPU())
%   min_depth         a guess at the frame's shallowest escape depth, iterations; GPU
%                     path only, where it sets the first cap tried; NaN, negative and
%                     Inf are safe
%   max_search_depth  the hard cap on the search for the shallowest escape, step index
% Output
%   depth_map  resolution(2)-by-resolution(1) array of escape depths, iterations, row 1
%              at the top; NaN for pixels that did not escape
%   nu         optional: continuous escape depths, iterations, the size of depth_map,
%              NaN where it is
%
% See also GENERATE_FRAME, REFERENCE_ORBIT, USE_PERTURBATION, ESCAPE_DEPTH_FROM,
%          SMOOTH_DEPTH

    columns = resolution(1);
    rows = resolution(2);
    height = width * rows / columns;
    offset_re = ((1:columns) - (columns + 1) / 2) * width / max(columns - 1, 1);
    offset_im = ((rows + 1) / 2 - (1:rows)) * height / max(rows - 1, 1);
    [dc_re, dc_im] = meshgrid(offset_re, offset_im);
    orbit_re = real(reference.z);
    orbit_im = imag(reference.z);
    orbit_end = numel(reference.z) - 1;  % the index of the orbit's last value

    if strcmp(computation_mode, 'gpu')
        orbit_re = gpuArray(orbit_re);
        orbit_im = gpuArray(orbit_im);
        dc_re = gpuArray(dc_re);
        dc_im = gpuArray(dc_im);
        depth_map = nan(size(dc_re), 'gpuArray');
        d_re = zeros(size(dc_re), 'gpuArray');
        d_im = d_re;
        index = d_re;
        done = -1;  % no step run yet
        cap = min(last_step(floor(max(min_depth, 0)), depth_levels), max_search_depth);
        while true
            [depth_map, d_re, d_im, index] = arrayfun(@resume, dc_re, dc_im, d_re, d_im, ...
                index, depth_map, done + 1, cap);
            done = cap;
            shallowest = gather(min(depth_map(:), [], 'omitnan'));
            if ~isnan(shallowest) || cap >= max_search_depth
                break
            end
            cap = min(2 * cap + 1, max_search_depth);
        end
        if ~isnan(shallowest)
            last_depth = last_step(shallowest, depth_levels);
            if last_depth > cap
                [depth_map, d_re, d_im, index] = arrayfun(@resume, dc_re, dc_im, d_re, ...
                    d_im, index, depth_map, done + 1, last_depth);
            else
                depth_map(depth_map > last_depth) = nan;
            end
        end
        if nargout > 1  % an escaped pixel's value: its orbit value and d, as it escaped
            % (reshaped, since a vector indexed by a vector, a one-row frame's index,
            % takes the orientation of the vector, not of the index), and nu from it
            % on the GPU, in SMOOTH_DEPTH's one kernel, which keyframes need fast; it
            % differs from the CPU path's by a rounding step at most (a fused multiply
            % and add), far below what a frame's colours resolve
            z_re = reshape(orbit_re(index + 1), size(index)) + d_re;
            z_im = reshape(orbit_im(index + 1), size(index)) + d_im;
            nu = gather(continuous_depths(reference, dc_re, dc_im, z_re, z_im, depth_map));
        end
        depth_map = gather(depth_map);
        return
    end

    [depth_map, z_re, z_im] = cpu_depths(orbit_re, orbit_im, dc_re, dc_im, depth_levels, ...
        max_search_depth);
    if nargout > 1
        nu = continuous_depths(reference, dc_re, dc_im, z_re, z_im, depth_map);
    end

    function [depth, d_re, d_im, index] = resume(dc_re, dc_im, d_re, d_im, index, ...
            depth, first, last)
    % RESUME  The CPU loop's steps for one pixel, step indices first to last, on the GPU.
    %   A GPU arrayfun kernel: scalars in and out, the orbit read from the upvalues
    %   orbit_re, orbit_im and orbit_end. A pixel already escaped is returned as it is.
        if ~isnan(depth)
            return
        end
        step = first;
        while step <= last
            a_re = 2 * orbit_re(index + 1) + d_re;
            a_im = 2 * orbit_im(index + 1) + d_im;
            new_re = a_re * d_re - a_im * d_im + dc_re;
            d_im = a_re * d_im + a_im * d_re + dc_im;
            d_re = new_re;
            index = index + 1;
            z_re = orbit_re(index + 1) + d_re;
            z_im = orbit_im(index + 1) + d_im;
            z_squared = z_re * z_re + z_im * z_im;
            if z_squared > 3.99 && abs(complex(z_re, z_im)) > 2
                depth = step;
                return
            end
            if z_squared < d_re * d_re + d_im * d_im || index == orbit_end
                d_re = z_re;
                d_im = z_im;
                index = 0;
            end
            step = step + 1;
        end
    end
end

function nu = continuous_depths(reference, dc_re, dc_im, z_re, z_im, depth_map)
% CONTINUOUS_DEPTHS  SMOOTH_DEPTH of every pixel, with c the centre in double plus dc.
%   z_re and z_im are each pixel's value at its escape step; arrays the size of the
%   frame, on the CPU or the GPU.
    [~, center] = center_parts(reference.center);
    nu = smooth_depth(real(center) + dc_re, imag(center) + dc_im, z_re, z_im, depth_map);
end

function [depth_map, escape_re, escape_im] = cpu_depths(orbit_re, orbit_im, dc_re, ...
    dc_im, depth_levels, max_search_depth)
% CPU_DEPTHS  The CPU path: every pixel at once, vectorised over those not yet escaped.
%   orbit_re and orbit_im are the orbit's parts, from Z_0; dc_re and dc_im the pixels'
%   offsets from the centre, an array the size of the frame, as is depth_map, and as are
%   escape_re and escape_im, each pixel's value at its escape step, NaN if none.
    depth_map = nan(size(dc_re));
    escape_re = depth_map;
    escape_im = depth_map;
    orbit_re = orbit_re(:)';  % rows, as the pixels are, so orbit_re(index + 1) is too
    orbit_im = orbit_im(:)';
    orbit_end = numel(orbit_re) - 1;
    dc_re = dc_re(:)';
    dc_im = dc_im(:)';
    d_re = zeros(size(dc_re));
    d_im = d_re;
    index = d_re;  % each pixel's place in the orbit
    pixel_idx = 1:numel(d_re);
    compact_every = 8;  % as the direct path, retired pixels are deleted every 8 steps
    depth = 0;
    shallowest = nan;
    while (isnan(shallowest) && depth <= max_search_depth) || ...
            (depth < shallowest + depth_levels)
        a_re = 2 * orbit_re(index + 1) + d_re;
        a_im = 2 * orbit_im(index + 1) + d_im;
        new_re = a_re .* d_re - a_im .* d_im + dc_re;
        d_im = a_re .* d_im + a_im .* d_re + dc_im;
        d_re = new_re;
        index = index + 1;
        z_re = orbit_re(index + 1) + d_re;
        z_im = orbit_im(index + 1) + d_im;
        z_squared = z_re .^ 2 + z_im .^ 2;
        escaped = find(z_squared > 3.99);
        escaped = escaped(abs(complex(z_re(escaped), z_im(escaped))) > 2);  % S2.1
        % rebase where z has strayed from the orbit, or the orbit ends
        rebase = z_squared < d_re .^ 2 + d_im .^ 2 | index == orbit_end;
        d_re(rebase) = z_re(rebase);
        d_im(rebase) = z_im(rebase);
        index(rebase) = 0;
        depth_map(pixel_idx(escaped)) = depth;
        escape_re(pixel_idx(escaped)) = z_re(escaped);
        escape_im(pixel_idx(escaped)) = z_im(escaped);
        d_re(escaped) = nan;  % retired; a NaN stays NaN, and never tests as escaped
        if isnan(shallowest) && ~isempty(escaped)
            shallowest = depth;
        end
        if mod(depth + 1, compact_every) == 0
            retired = isnan(d_re);
            pixel_idx(retired) = [];
            d_re(retired) = [];
            d_im(retired) = [];
            index(retired) = [];
            dc_re(retired) = [];
            dc_im(retired) = [];
            if isempty(d_re)
                break
            end
        end
        depth = depth + 1;
    end
end

function last = last_step(shallowest, depth_levels)
% LAST_STEP  Last step index the CPU path records, given the frame's shallowest escape.
%   As GENERATE_FRAME's: the loop runs step index depth while depth < shallowest +
%   depth_levels, and always runs the step of the first escape itself.
    last = max(shallowest, ceil(shallowest + depth_levels) - 1);
end
