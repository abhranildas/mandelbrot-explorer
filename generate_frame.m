function depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
    computation_mode, min_depth, max_search_depth)
% GENERATE_FRAME  Escape-depth map of one rectangular frame of the complex plane.
%   depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
%       computation_mode)
%   depth_map = generate_frame(..., min_depth)
%   depth_map = generate_frame(..., min_depth, max_search_depth)
%
%   Iterates z = z^2 + c for every pixel of the frame and records the iteration at
%   which |z| first exceeds 2. The iteration cap is adaptive rather than fixed: if the
%   frame's shallowest escape is at step index m, iteration stops after step index
%   m + depth_levels - 1, and pixels that have not escaped by then count as interior. Both
%   paths apply this same rule and return the same map. The CPU path iterates the
%   whole frame until that step. The GPU path runs ESCAPE_DEPTH's iteration per pixel,
%   first with a cap guessed from min_depth, doubling the cap until some pixel escapes,
%   then once more with the cap the rule gives if the guess fell short; each pass
%   resumes every pixel from the value and step where the last one stopped, through
%   the local kernel ESCAPE_DEPTH_FROM, a resumable copy of ESCAPE_DEPTH (S3.4), whose
%   steps, and so whose depths, are the same. On both paths the search
%   for the shallowest escape gives up after step index max_search_depth, 10000 unless
%   given, a default set in one place, at the top of the function: a frame with no
%   escape by then, such as one wholly inside the set, comes back all NaN, while a
%   frame whose first escape is found still runs on to m + depth_levels - 1, even past
%   the cap. Both paths retire a pixel as interior as soon as its value comes back
%   exactly to an earlier one, which makes it repeat forever, so it never escapes, and
%   so a wholly interior frame need not run all max_search_depth + 1 steps: the CPU
%   path while no pixel has escaped, stopping once no pixel is left (S3.5), and the
%   GPU path in ESCAPE_DEPTH_FROM, on every pass (S3.7).
%   Below a width of 1e-11 the frame is computed in Advanpix multiprecision
%   (mp), if that toolbox is installed, with mp.Digits set by MULTIPRECISION_DIGITS:
%   at least 34 digits, and enough beyond that to keep neighbouring pixel centres
%   apart, so more the deeper the zoom (B3.9). Without
%   it, USE_MULTIPRECISION warns once per session (identifier
%   use_multiprecision:no_advanpix) and the frame is computed in double, which
%   pixelates at this depth. The point each pixel stands for is defined by FRAME_GRID.
%
%   The GPU path needs the Parallel Computing Toolbox and a supported GPU. If
%   computation_mode is 'gpu' but canUseGPU() is false, it warns (identifier
%   generate_frame:no_gpu) and takes the CPU path instead, which ignores min_depth.
%   The GPU computes in double only, as gpuArray holds only MATLAB's built-in numeric
%   types, so a frame computed in mp takes the CPU path too (B3.4): one below 1e-11 with
%   Advanpix installed, or one whose center or width the caller passes as mp. It warns
%   once per MATLAB session, not once per call, since explore mode computes a frame on
%   every click and a movie one per frame (identifier generate_frame:gpu_multiprecision;
%   clear generate_frame resets the count, and each parfor worker keeps its own).
%
% Inputs
%   width             frame width, complex-plane units
%   center            frame centre, complex scalar, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are returned as log(depth + 1)
%   computation_mode  'cpu' or 'gpu'; 'gpu' falls back to 'cpu' when canUseGPU() is
%                     false or the frame is computed in mp
%   min_depth         optional, default 0 (also when empty): a guess at the frame's
%                     shallowest escape depth, iterations. GPU path only, where it sets
%                     the first cap tried; it changes how long the frame takes, never
%                     the map. NaN, negative and Inf are safe
%   max_search_depth  optional, default 10000 (also when empty): the hard cap on the
%                     search for the frame's shallowest escape, step index, applied the
%                     same way on both paths; a positive integer. MANDELBROT_GUI's
%                     max-depth box sets it. Inf would never stop on a frame wholly
%                     inside the set (B2.3)
% Output
%   depth_map  resolution(2)-by-resolution(1) array of escape depths, iterations (or
%              log(depth + 1) if log_colour), row 1 at the top of the frame. Pixels
%              that never escaped (the interior) are NaN, so that a renderer can tell
%              them from the shallowest escapes: SHOW_FRAME and DEPTH_TO_RGB draw them
%              in their own colour, black.
%
% See also FRAME_GRID, ESCAPE_DEPTH, COMPLEX_AT_PIXEL, SHOW_FRAME, USE_MULTIPRECISION,
%          MULTIPRECISION_DIGITS

    persistent warned_gpu_multiprecision  % the mp-on-GPU warning, once per session

    if nargin < 7 || isempty(min_depth)
        min_depth = 0;
    end
    % hard cap on the search for the frame's shallowest escape, step index; both paths
    if nargin < 8 || isempty(max_search_depth)
        max_search_depth = 1e4;
    end

    % variable precision
    if use_multiprecision(width)
        mp.Digits(multiprecision_digits(center, width, resolution));  % to the pixel (B3.9)
        center = mp(center);
        width = mp(width);
    end

    % the GPU computes in double only: a frame in mp takes the CPU path (B3.4)
    if strcmp(computation_mode, 'gpu') && (isa(center, 'mp') || isa(width, 'mp'))
        if isempty(warned_gpu_multiprecision)
            warned_gpu_multiprecision = true;
            warning('generate_frame:gpu_multiprecision', ...
                ['Width %g is computed in multiprecision (mp), which the GPU cannot ' ...
                'compute; computing frames in mp on the CPU. Shown once per session.'], ...
                double(width));
        end
        computation_mode = 'cpu';
    end

    % without the Parallel Computing Toolbox or a supported GPU, use the CPU path
    if strcmp(computation_mode, 'gpu') && ~canUseGPU()
        warning('generate_frame:no_gpu', ...
            'No usable GPU (canUseGPU() is false); computing the frame on the CPU.');
        computation_mode = 'cpu';
    end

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

        % An escaped pixel's value is set to NaN, which stays NaN and never tests as
        % escaped again, and the NaNs are deleted from the arrays only every
        % compact_every steps, since deleting costs more than iterating them a few
        % more steps (S3.1). In mp the arithmetic is the dearer part, so delete at once.
        compact_every = 8;
        if isa(c, 'mp')
            compact_every = 1;
        end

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

        if log_colour
            % logarithmic colour map
            depth_map = log(depth_map + 1);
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
                depth_map = arrayfun(@escape_depth_from, x_grid, y_grid, z_re, z_im, ...
                    saved_re, saved_im, depth_map, done + 1, last_depth);
            else
                depth_map(depth_map > last_depth) = nan;
            end
        end
        depth_map = gather(depth_map);  % Fetch the data back from the GPU

        if log_colour
            % logarithmic colour map, taken on the CPU, exactly as the CPU path takes it
            depth_map = log(depth_map + 1);
        end
    end
end

function last = last_step(shallowest, depth_levels)
% LAST_STEP  Last step index the CPU path records, given the frame's shallowest escape.
%   The CPU loop runs step index depth while depth < shallowest + depth_levels, and
%   always runs the step of the first escape itself.
    last = max(shallowest, ceil(shallowest + depth_levels) - 1);
end

function [depth, z_re, z_im, saved_re, saved_im] = escape_depth_from(x, y, z_re, z_im, ...
    saved_re, saved_im, depth, first, last)
% ESCAPE_DEPTH_FROM  ESCAPE_DEPTH's iteration, resumed from a given value and step.
%   For the point c = x + i*y, whose value after step index first - 1 is
%   z_re + i*z_im (0 when first is 0), runs step indices first through last exactly
%   as ESCAPE_DEPTH does, z = z * z + c, and returns the step index at which abs(z)
%   first exceeds 2, or NaN, with the value it stopped at. A point already escaped
%   (depth not NaN) is returned as it is. Scalar operations only, for GPU arrayfun;
%   GENERATE_FRAME's GPU path runs it in passes, so no pass repeats an earlier one's
%   steps (S3.4). Its steps are ESCAPE_DEPTH's, so its depths are too, which
%   test_generate_frame's CPU and GPU agreement checks.
%
%   Like the CPU path (S3.5), it retires a point whose value comes back exactly to
%   one it held at an earlier step: that point repeats those steps forever and never
%   escapes, so its depth is NaN whatever the cap. The value is saved after the
%   step indices 127, 255, 511, ... (Brent's method), or the first check after each,
%   in saved_re + i*saved_im, NaN until the first save and carried between passes
%   like z, and compared once every check_every steps, since a check every step
%   costs up to 28% on frames that never cycle (S3.7). A retired point is returned
%   with depth NaN and z_re NaN, which later passes return as it is.
    if ~isnan(depth) || isnan(z_re)
        return
    end
    check_every = 32;
    save_at = 127;  % the next step index after which z is saved
    while save_at < first
        save_at = 2 * save_at + 1;
    end
    c = complex(x, y);
    z = complex(z_re, z_im);  % complex from the start, for GPU arrayfun
    cycles = false;
    iter = first;
    while iter <= last
        stop = min(iter + check_every - 1, last);
        while iter <= stop
            z = z * z + c;
            if real(z) * real(z) + imag(z) * imag(z) > 3.99 && abs(z) > 2  % as ESCAPE_DEPTH
                depth = iter;
                break
            end
            iter = iter + 1;
        end
        if ~isnan(depth)
            break
        end
        % z is the value after step index stop; NaN, before the first save, equals nothing
        if real(z) == saved_re && imag(z) == saved_im
            cycles = true;
            break
        end
        if stop >= save_at
            saved_re = real(z);
            saved_im = imag(z);
            save_at = 2 * save_at + 1;
        end
    end
    z_re = real(z);
    z_im = imag(z);
    if cycles
        z_re = nan;
    end
end
