function [depth_map, smooth_map] = generate_frame(width, center, resolution, depth_levels, ...
    log_colour, computation_mode, min_depth, max_search_depth, reference)
% GENERATE_FRAME  Escape-depth map of one rectangular frame of the complex plane.
%   depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
%       computation_mode)
%   depth_map = generate_frame(..., min_depth)
%   depth_map = generate_frame(..., min_depth, max_search_depth)
%   depth_map = generate_frame(..., min_depth, max_search_depth, reference)
%   [depth_map, smooth_map] = generate_frame(...)
%
%   Iterates z = z^2 + c for every pixel of the frame and records the iteration at
%   which |z| first exceeds 2. The iteration cap is adaptive rather than fixed: if the
%   frame's shallowest escape is at step index m, iteration stops after step index
%   m + depth_levels - 1, and pixels that have not escaped by then count as interior. Both
%   paths apply this same rule and return the same map. The CPU path iterates the
%   whole frame until that step. The GPU path runs the iteration per pixel,
%   first with a cap guessed from min_depth, doubling the cap until some pixel escapes,
%   then once more with the cap the rule gives if the guess fell short; each pass
%   resumes every pixel from the value and step where the last one stopped, through
%   the resumable kernel ESCAPE_DEPTH_FROM (S3.4), which ESCAPE_DEPTH also runs, so
%   its steps, and so its depths, are the CPU path's. On both paths the search
%   for the shallowest escape gives up after step index max_search_depth, by default
%   DEFAULT_SEARCH_DEPTH(width), 10000 down to a width of 1e-10 and 1000 more per
%   decade below: a frame with no escape by then, such as one wholly inside the set,
%   comes back all NaN, while a frame whose first escape is found still runs on to
%   m + depth_levels - 1, even past the cap. Both paths retire a pixel as interior as
%   soon as its value comes back exactly to an earlier one, which makes it repeat
%   forever, so it never escapes, and so a wholly interior frame need not run all
%   max_search_depth + 1 steps: the CPU path while no pixel has escaped, stopping once
%   no pixel is left (S3.5), and the GPU path in ESCAPE_DEPTH_FROM, on every pass
%   (S3.7). The point each pixel stands for is defined by FRAME_GRID.
%
%   Deep frames. Iterated in double, a frame whose pixels are only a few thousand
%   rounding steps apart turns blocky and streaked. Such a frame, as USE_PERTURBATION
%   decides (pixel spacing below 1e4 * eps * max(abs(center), 1), a width of about
%   2.4e-9 at 1100 pixels), is computed by perturbation instead (PERTURBATION_FRAME):
%   the centre's orbit is iterated once in arbitrary precision (REFERENCE_ORBIT, on
%   Java's BigInteger), and each pixel in double as its difference from that orbit,
%   with the same escape test, step count, adaptive cap and colouring, on the CPU or
%   the GPU; it does not retire cycling pixels. Every other frame takes the direct
%   path above, unchanged. center can then carry more digits than a double, as decimal
%   text (CENTER_PARTS), which the orbit is computed from; each pixel is placed by its
%   offset from the centre, where FRAME_GRID places it. A frame narrower than 1e-290 is
%   refused (generate_frame:too_deep), since its pixel offsets would underflow double.
%   The orbit is computed for max_search_depth + depth_levels + 1 steps, or until the
%   centre escapes. A reference passed in, as Make Movie passes one orbit for all its
%   frames at one centre, is used instead if it is the orbit of this centre, with at
%   least the bits this frame needs, and long enough; it never makes a frame deep.
%
%   Continuous depths. Coloured by its integer depths, a frame shows a contour at every
%   step, which no colormap can hide. With a second output, the frame's continuous
%   escape depths are returned as well, as smooth_map: SMOOTH_DEPTH's normalised
%   iteration count nu, from each escaped pixel's value at its escape step, iterated on
%   past it, so continuous across the contours of depth_map. All three paths, CPU, GPU
%   and perturbation, keep that value, and give the same nu: to the bit on the direct
%   paths, since it is taken on the CPU from escape values that are, and within a
%   rounding step by perturbation, whose GPU path takes it on the GPU. Then the frame is iterated two steps further
%   than depth_levels asks, to step m + depth_levels + 1, and depth_map is cut back to
%   m + depth_levels - 1, which leaves it what it is with one output, since an escape's
%   step does not depend on how far the frame runs. smooth_map holds nu for every pixel
%   with nu at most nu_min + depth_levels, nu_min being the frame's least nu, and NaN
%   for the rest, the interior and the escapes past that: a cut on nu rather than on
%   the integer depth, so that, as a zoom moves on, the edge of the coloured region and
%   the deepest colour move smoothly with nu_min, instead of jumping a whole step
%   whenever m does, which made a movie's deep colours pulse. Every pixel with nu below
%   the cut has escaped by the frame's last step, since nu is at least n - 0.45 for |c|
%   up to 2.5 (SMOOTH_DEPTH); in the rare frame whose nu_min is more than 1.5 above m,
%   which only pixels creeping out near c = -2 give, the cut is m + depth_levels + 1.5,
%   to keep it so. With log_colour, smooth_map is log(max(nu, 0) + 1). With one output
%   none of this is computed, and the frame is computed exactly as before.
%
%   The GPU path needs the Parallel Computing Toolbox and a supported GPU. If
%   computation_mode is 'gpu' but canUseGPU() is false, it warns (identifier
%   generate_frame:no_gpu) and takes the CPU path instead, which ignores min_depth.
%
% Inputs
%   width             frame width, complex-plane units
%   center            frame centre, complex-plane units: a complex scalar, or decimal
%                     text in any form CENTER_PARTS takes, for more digits than double
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are returned as log(depth + 1)
%   computation_mode  'cpu' or 'gpu'; 'gpu' falls back to 'cpu' when canUseGPU() is
%                     false
%   min_depth         optional, default 0 (also when empty): a guess at the frame's
%                     shallowest escape depth, iterations. GPU path only, where it sets
%                     the first cap tried; it changes how long the frame takes, never
%                     the map. NaN, negative and Inf are safe
%   max_search_depth  optional, default DEFAULT_SEARCH_DEPTH(width) (also when empty),
%                     10000 down to width 1e-10 and more below: the hard cap on the
%                     search for the frame's shallowest escape, step index, applied the
%                     same way on both paths; a positive integer. MANDELBROT's
%                     max_search_depth input sets it. Inf would never stop on a frame wholly
%                     inside the set (B2.3)
%   reference         optional, deep frames only: the centre's orbit, a struct from
%                     REFERENCE_ORBIT, used if it fits the frame (above); empty or
%                     omitted to compute it
% Output
%   depth_map   resolution(2)-by-resolution(1) array of escape depths, iterations (or
%               log(depth + 1) if log_colour), row 1 at the top of the frame. Pixels
%               that never escaped (the interior) are NaN, so that a renderer can tell
%               them from the shallowest escapes: SHOW_FRAME and DEPTH_TO_RGB draw them
%               in their own colour, black.
%   smooth_map  optional: the frame's continuous escape depths (above), iterations,
%               or log(max(depth, 0) + 1) if log_colour, the size of depth_map; NaN for
%               the interior and for the escapes past the cut
%
% See also FRAME_GRID, ESCAPE_DEPTH_FROM, ESCAPE_DEPTH, COMPLEX_AT_PIXEL, SHOW_FRAME,
%          USE_PERTURBATION, PERTURBATION_FRAME, REFERENCE_ORBIT, CENTER_PARTS,
%          DEFAULT_SEARCH_DEPTH, SMOOTH_DEPTH, FRAME_VALUES

    if nargin < 7 || isempty(min_depth)
        min_depth = 0;
    end
    % hard cap on the search for the frame's shallowest escape, step index; both paths
    if nargin < 8 || isempty(max_search_depth)
        max_search_depth = default_search_depth(width);
    end
    if nargin < 9
        reference = [];
    end
    if ~(width >= 1e-290)
        error('generate_frame:too_deep', ['Width %g is below 1e-290, the deepest ' ...
            'frame the explorer computes: its pixel offsets would underflow double.'], ...
            width);
    end
    % with continuous depths, two levels more, cut back by CUT_TO_LEVELS
    smooth = nargout > 1;
    asked_levels = depth_levels;
    depth_levels = depth_levels + 2 * smooth;

    % without the Parallel Computing Toolbox or a supported GPU, use the CPU path
    if strcmp(computation_mode, 'gpu') && ~canUseGPU()
        warning('generate_frame:no_gpu', ...
            'No usable GPU (canUseGPU() is false); computing the frame on the CPU.');
        computation_mode = 'cpu';
    end

    % too deep for double: by perturbation about the centre's orbit
    if use_perturbation(center, width, resolution)
        parts = center_parts(center);
        spacing = frame_spacing(width, resolution);
        steps = max_search_depth + depth_levels + 1;
        if ~fits_frame(reference, parts, spacing, steps)
            reference = reference_orbit(parts, spacing, steps);
        end
        if smooth
            [depth_map, nu] = perturbation_frame(reference, width, resolution, ...
                depth_levels, computation_mode, min_depth, max_search_depth);
            [depth_map, smooth_map] = cut_to_levels(depth_map, nu, asked_levels);
        else
            depth_map = perturbation_frame(reference, width, resolution, depth_levels, ...
                computation_mode, min_depth, max_search_depth);
        end
        if log_colour
            depth_map = log(depth_map + 1);  % as the direct paths take it
            if smooth
                smooth_map = log_depths(smooth_map);
            end
        end
        return
    end
    [~, center] = center_parts(center);  % double; a double centre exactly as given

    if strcmp(computation_mode, 'cpu')
        % generate complex grid within frame:
        [x, y] = frame_grid(center, width, resolution);
        [x_grid, y_grid] = meshgrid(x, y);
        c_grid = complex(x_grid, y_grid);

        % initiate arrays:
        depth_map = nan(size(c_grid));  % depth array
        c = c_grid(:)';  % (flattened) location array
        z = zeros(size(c));  % (flattened) value array
        pixel_idx = 1:numel(z);  % (flattened) index array
        if smooth
            z_escape = nan(size(c_grid));  % each pixel's value at its escape step
        end

        % An escaped pixel's value is set to NaN, which stays NaN and never tests as
        % escaped again, and the NaNs are deleted from the arrays only every
        % compact_every steps, since deleting costs more than iterating them a few
        % more steps (S3.1).
        compact_every = 8;

        % A pixel whose value comes back exactly to one it held at an earlier step, with
        % no escape in between, repeats those steps forever and never escapes, so it is
        % retired at once, as interior, instead of iterated to the end (S3.5). Values
        % are saved after steps 128, 256, 512, ... (Brent's method) and compared every
        % check_every steps, which finds a cycle of any length once the gap between two
        % saves is past it. The checks run only until the first escape: after it at
        % most depth_levels steps are left, and near the boundary, where interior
        % values settle slowly, checks cost more than they save; a frame whose first
        % escape comes before step 128 pays for none.
        check_every = 8;
        first_save = 128;  % the step count at the first save, a multiple of check_every
        next_save = first_save;
        z_saved = z;  % set at the first save, before it is first compared

        % evolve values; while no pixel has escaped, stop after step index
        % max_search_depth, where the GPU path's search stops. Escapes are recorded at
        % increasing depth, so the frame's shallowest escape, the minimum of depth_map,
        % is the step of the first one, held here rather than rescanned (S3.3):
        depth = 0;
        shallowest = nan;
        while (isnan(shallowest) && depth <= max_search_depth) || ...
            (depth < shallowest + depth_levels)
            z = z.^2 + c;  % iterate function
            % escaped values: abs(z) > 2, taken only where |z|^2 > 3.99, which every
            % value with abs(z) > 2 meets with a wide margin, so the square root is
            % skipped for the rest and the set is exactly abs(z) > 2's (S2.1)
            escaped = find(real(z).^2 + imag(z).^2 > 3.99);
            escaped = escaped(abs(z(escaped)) > 2);
            depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values
            if smooth
                % c is c_grid(:)', conjugated, which the set's mirror symmetry leaves
                % every depth as it is, so z is the mirror image of the pixel's value
                z_escape(pixel_idx(escaped)) = conj(z(escaped));
            end
            z(escaped) = nan;  % retire them
            if isnan(shallowest) && ~isempty(escaped)
                shallowest = depth;
            end

            % retire the pixels that cycle (NaN equals nothing), then save:
            if isnan(shallowest) && depth + 1 >= first_save && ...
                    mod(depth + 1, check_every) == 0
                if depth + 1 > first_save
                    z(z == z_saved) = nan;
                end
                if depth + 1 == next_save
                    z_saved = z;
                    next_save = 2 * next_save;
                end
            end

            % remove retired elements:
            if mod(depth + 1, compact_every) == 0
                retired = isnan(z);
                pixel_idx(retired) = [];
                z(retired) = [];
                c(retired) = [];
                if isnan(shallowest) && depth + 1 >= first_save
                    z_saved(retired) = [];  % kept beside z while the checks run
                end
                if isempty(z)
                    break  % every pixel escaped or cycles, so no later step changes a thing
                end
            end

            depth = depth + 1;
        end
        if smooth
            nu = smooth_depth(x_grid, y_grid, real(z_escape), imag(z_escape), depth_map);
        end
    elseif strcmp(computation_mode, 'gpu')
        [x, y] = frame_grid(center, width, resolution, 'gpu');
        [x_grid, y_grid] = meshgrid(x, y);

        % Find the shallowest escape: try a cap, doubling it while no pixel escapes.
        % A pixel's depth does not depend on the cap, as long as the cap reaches it.
        % Each pass resumes every pixel where the last one stopped (S3.4): z_re and
        % z_im hold its value after step index done.
        depth_map = nan(size(x_grid), 'gpuArray');
        z_re = zeros(size(x_grid), 'gpuArray');
        z_im = z_re;
        saved_re = nan(size(x_grid), 'gpuArray');  % no value saved yet (S3.7)
        saved_im = saved_re;
        done = -1;  % no step run yet
        cap = min(last_step(floor(max(min_depth, 0)), depth_levels), max_search_depth);
        while true
            [depth_map, z_re, z_im, saved_re, saved_im] = arrayfun(@escape_depth_from, ...
                x_grid, y_grid, z_re, z_im, saved_re, saved_im, depth_map, done + 1, cap);
            done = cap;
            shallowest = gather(min(depth_map(:), [], 'omitnan'));
            if ~isnan(shallowest) || cap >= max_search_depth
                break
            end
            cap = min(2 * cap + 1, max_search_depth);
        end

        % Then cap the frame where the CPU path stops.
        if ~isnan(shallowest)
            last_depth = last_step(shallowest, depth_levels);
            if last_depth > cap
                [depth_map, z_re, z_im] = arrayfun(@escape_depth_from, x_grid, y_grid, ...
                    z_re, z_im, saved_re, saved_im, depth_map, done + 1, last_depth);
            else
                depth_map(depth_map > last_depth) = nan;
            end
        end
        if smooth  % an escaped pixel's z_re and z_im hold its value at its escape step
            % on the CPU, as the CPU path takes it, to the bit
            nu = smooth_depth(gather(x_grid), gather(y_grid), gather(z_re), ...
                gather(z_im), gather(depth_map));
        end
        depth_map = gather(depth_map);  % Fetch the data back from the GPU
    end
    if smooth
        [depth_map, smooth_map] = cut_to_levels(depth_map, nu, asked_levels);
    end

    if log_colour
        % logarithmic colour map, taken on the CPU on both paths
        depth_map = log(depth_map + 1);
        if smooth
            smooth_map = log_depths(smooth_map);
        end
    end
end

function values = log_depths(nu)
% LOG_DEPTHS  log(max(nu, 0) + 1), NaN kept NaN (max would make it 0, as it ignores NaN).
    nu(nu < 0) = 0;
    values = log(nu + 1);
end

function [depth_map, smooth_map] = cut_to_levels(depth_map, nu, depth_levels)
% CUT_TO_LEVELS  A frame's two maps, iterated two levels past depth_levels, cut back.
%   depth_map is cut to the last step a frame computed for depth_levels records, and nu
%   to smooth_map at nu_min + depth_levels, or at m + depth_levels + 1.5 if that is
%   lower, m being the frame's shallowest escape (see GENERATE_FRAME).
    shallowest = min(depth_map(:));  % min ignores NaN; NaN if nothing escaped
    smooth_map = nu;
    if isnan(shallowest)
        return  % all NaN, as nu is
    end
    depth_map(depth_map > last_step(shallowest, depth_levels)) = nan;
    smooth_map(nu > min(min(nu(:)) + depth_levels, shallowest + depth_levels + 1.5)) = nan;
end

function last = last_step(shallowest, depth_levels)
% LAST_STEP  Last step index the CPU path records, given the frame's shallowest escape.
%   The CPU loop runs step index depth while depth < shallowest + depth_levels, and
%   always runs the step of the first escape itself.
    last = max(shallowest, ceil(shallowest + depth_levels) - 1);
end

function fits = fits_frame(reference, parts, spacing, steps)
% FITS_FRAME  True if a reference orbit passed in can serve this deep frame.
%   It must be the orbit of this centre, to the digit, computed with at least the bits
%   this frame's spacing asks for (REFERENCE_ORBIT's rule), and have escaped or run for
%   at least steps.
    fits = isstruct(reference) && isequal(reference.center, parts) && ...
        reference.bits >= max(ceil(log2(1 / spacing)), 0) + 64 && ...
        (reference.escaped || numel(reference.z) > steps);
end
