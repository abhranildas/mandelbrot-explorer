function depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
    computation_mode, min_depth)
% GENERATE_FRAME  Escape-depth map of one rectangular frame of the complex plane.
%   depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
%       computation_mode, min_depth)
%
%   Iterates z = z^2 + c for every pixel of the frame and records the iteration at
%   which |z| first exceeds 2. The iteration cap is adaptive rather than fixed: the
%   CPU path keeps iterating until depth_levels iterations past the shallowest escape
%   seen so far; the GPU path runs ESCAPE_DEPTH per pixel with a cap of
%   min_depth + depth_levels. Below a width of 1e-11 the frame is computed in
%   Advanpix multiprecision (mp), with more digits the deeper the zoom. The point each
%   pixel stands for is defined by FRAME_GRID.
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
%   min_depth         shallowest escape depth expected in the frame, iterations;
%                     used by the GPU path only, and may be omitted on the CPU path
% Output
%   depth_map  resolution(2)-by-resolution(1) array of escape depths, iterations (or
%              log(depth + 1) if log_colour), row 1 at the top of the frame. Pixels
%              that never escaped are set to the frame's minimum depth.
%
% See also FRAME_GRID, ESCAPE_DEPTH, PIXEL_TO_COMPLEX, SHOW_FRAME

    % variable precision
    if log10(width) < -11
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

        % evolve values:
        depth = 0;
        while (isnan(min(depth_map(:), [], 'omitnan')) || ...
            (depth < min(depth_map(:), [], 'omitnan') + depth_levels))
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

        depth_map = arrayfun(@escape_depth, x_grid, y_grid, min_depth + depth_levels, log_colour);
        depth_map = gather(depth_map);  % Fetch the data back from the GPU
    end
    % to make adaptive colour levels work:
    depth_map(isnan(depth_map)) = min(depth_map(:), [], 'omitnan');
end
