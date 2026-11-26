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
%   whole frame until that step. The GPU path runs ESCAPE_DEPTH per pixel, first with
%   a cap guessed from min_depth, doubling the cap until some pixel escapes, then once
%   more with the cap the rule gives if the guess fell short. On both paths the search
%   for the shallowest escape gives up after step index max_search_depth, 10000 unless
%   given, a default set in one place, at the top of the function: a frame with no
%   escape by then, such as one wholly inside the set, comes back all NaN, while a
%   frame whose first escape is found still runs on to m + depth_levels - 1, even past
%   the cap. A wholly interior frame pays for all max_search_depth + 1 steps on every
%   pixel.
%   Below a width of 1e-11 the frame is computed in Advanpix multiprecision
%   (mp), with more digits the deeper the zoom, if that toolbox is installed. Without
%   it, USE_MULTIPRECISION warns once per session (identifier
%   use_multiprecision:no_advanpix) and the frame is computed in double, which
%   pixelates at this depth. The point each pixel stands for is defined by FRAME_GRID.
%
%   The GPU path needs the Parallel Computing Toolbox and a supported GPU. If
%   computation_mode is 'gpu' but canUseGPU() is false, it warns (identifier
%   generate_frame:no_gpu) and takes the CPU path instead, which ignores min_depth.
%
% Inputs
%   width             frame width, complex-plane units
%   center            frame centre, complex scalar, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are returned as log(depth + 1)
%   computation_mode  'cpu' or 'gpu'; 'gpu' falls back to 'cpu' when canUseGPU() is false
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
% See also FRAME_GRID, ESCAPE_DEPTH, PIXEL_TO_COMPLEX, SHOW_FRAME, USE_MULTIPRECISION

    if nargin < 7 || isempty(min_depth)
        min_depth = 0;
    end
    % hard cap on the search for the frame's shallowest escape, step index; both paths
    if nargin < 8 || isempty(max_search_depth)
        max_search_depth = 1e4;
    end

    % variable precision
    if use_multiprecision(width)
        if log10(width) > -33
            mp.Digits(34);  % optimized quad precision
        else
            mp.Digits(ceil(abs(log10(width))) + 3);  % truly variable precision
        end
        center = mp(center);
        width = mp(width);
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

        % evolve values; while no pixel has escaped, stop after step index
        % max_search_depth, where the GPU path's search stops:
        depth = 0;
        while (isnan(min(depth_map(:), [], 'omitnan')) && depth <= max_search_depth) || ...
            (depth < min(depth_map(:), [], 'omitnan') + depth_levels)
            z = z.^2 + c;  % iterate function
            escaped = abs(z) > 2;  % logically index escaped values
            depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values

            % remove escaped elements:
            pixel_idx(escaped) = [];
            z(escaped) = [];
            c(escaped) = [];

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
        cap = min(last_step(floor(max(min_depth, 0)), depth_levels), max_search_depth);
        while true
            depth_map = arrayfun(@escape_depth, x_grid, y_grid, cap, false);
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
                depth_map = arrayfun(@escape_depth, x_grid, y_grid, last_depth, false);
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
