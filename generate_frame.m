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
%   Advanpix multiprecision (mp), with more digits the deeper the zoom.
%
% Inputs
%   width             frame width, complex-plane units
%   center            frame centre, complex scalar, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are returned as log(depth + 1)
%   computation_mode  'cpu' or 'gpu'
%   min_depth         shallowest escape depth expected in the frame, iterations;
%                     used by the GPU path only, and may be omitted on the CPU path
% Output
%   depth_map  resolution(2)-by-resolution(1) array of escape depths, iterations (or
%              log(depth + 1) if log_colour), row 1 at the top of the frame. Pixels
%              that never escaped are set to the frame's minimum depth.
%
% See also ESCAPE_DEPTH, PIXEL_TO_COMPLEX, SHOW_FRAME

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

    % get frame boundaries in complex plane:
    height = width * resolution(2) / resolution(1);
    left = real(center) - width / 2;
    right = real(center) + width / 2;
    top = imag(center) + height / 2;
    bottom = imag(center) - height / 2;

    if strcmp(computation_mode, 'cpu')
        % generate complex grid within frame:
        [x_grid, y_grid] = meshgrid(linspace(left, right, resolution(1)), ...
            linspace(top, bottom, resolution(2)));
        %[X,Y]=meshgrid(linspace(mp(left),mp(right),resolution(1)),linspace(mp(top),mp(bottom),resolution(2)));
        c_grid = complex(x_grid, y_grid);

        % initiate arrays:
        depth_map = nan(size(c_grid));  % depth array
        c = c_grid(:)';  % (flattened) location array
        z = zeros(size(c));  % (flattened) value array
        pixel_idx = 1:numel(z);  % (flattened) index array

        % evolve values:
        depth = 0;
        while (isnan(nanmin(depth_map(:))) || (depth < nanmin(depth_map(:)) + depth_levels))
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
        x = gpuArray.linspace(left, right, resolution(1));
        y = gpuArray.linspace(top, bottom, resolution(2));
        [x_grid, y_grid] = meshgrid(x, y);

        depth_map = arrayfun(@escape_depth, x_grid, y_grid, min_depth + depth_levels, log_colour);
        depth_map = gather(depth_map);  % Fetch the data back from the GPU
    end
    depth_map(isnan(depth_map)) = nanmin(depth_map(:));  % to make adaptive colour levels work
end
