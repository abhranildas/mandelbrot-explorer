function rgb = depth_to_rgb(depth_map, cmap)
% DEPTH_TO_RGB  Colour a depth map through a colormap, stretched over its full range.
%   rgb = depth_to_rgb(depth_map, cmap)
%
%   Maps the smallest value in depth_map to the first row of cmap and the largest to
%   the last, linearly in between, rounding each value to the nearest row. A
%   depth_map with no range to stretch (every value equal, or every value NaN) takes
%   the first row throughout. Otherwise NaN values are ignored when finding the range,
%   but a NaN pixel cannot be coloured and is an error.
%
% Inputs
%   depth_map  2-D numeric array of escape depths, iterations (or log(depth + 1))
%   cmap       n-by-3 colormap, RGB in [0, 1], one row per colour level
% Output
%   rgb  size(depth_map, 1)-by-size(depth_map, 2)-by-3 truecolor image, in the class
%        of cmap, ready for IMAGE or IM2FRAME
%
% See also GENERATE_FRAME, SHOW_FRAME, IND2RGB

    depth_map = double(depth_map);
    n_colours = size(cmap, 1);
    low = min(depth_map(:));
    high = max(depth_map(:));
    if high > low
        idx = round((depth_map - low) / (high - low) * (n_colours - 1) + 1);
    else
        idx = ones(size(depth_map));
    end
    rgb = reshape(cmap(idx(:), :), [size(depth_map), 3]);
end
