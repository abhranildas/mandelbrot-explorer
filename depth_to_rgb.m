function rgb = depth_to_rgb(depth_map, cmap, interior_colour)
% DEPTH_TO_RGB  Colour a depth map through a colormap, stretched over its escaped range.
%   rgb = depth_to_rgb(depth_map, cmap)
%   rgb = depth_to_rgb(depth_map, cmap, interior_colour)
%
%   NaN pixels are the interior of the set (GENERATE_FRAME leaves them NaN) and take
%   interior_colour, black unless given. Every other pixel is an escape: the smallest
%   escape depth maps to the first row of cmap and the largest to the last, linearly in
%   between, rounding each value to the nearest row, so the escapes use the whole
%   colormap. If the escapes have no range to stretch (all one value, or there are
%   none), they take the first row. On a depth_map with no NaN this is exactly the
%   colouring of the File Exchange mat2im it replaced (work log 3.3, O1.3).
%
%   How many rows cmap needs is the caller's choice. With COLOUR_SCALE(depth_map) rows,
%   as SHOW_FRAME and the movie loops use, no two distinct escape depths share a row,
%   and the result agrees pixel for pixel with SHOW_FRAME's on-screen colouring, which
%   sets the axes' CLim to COLOUR_SCALE's colour limits so that its bins are centred on
%   these rows. With fewer rows than that, as when the length was the number of
%   distinct depths (B2.25), some neighbouring depths round to the same row.
%
%   The interior is told apart from the shallowest escapes only if cmap does not
%   contain interior_colour itself. The app's escape colormaps come from
%   ESCAPE_COLORMAP, hot unless another is chosen, which never has a row that is black,
%   nor one that IM2FRAME's 8 bits make black (B2.31), so with the default black the two
%   always differ, in the result and in a movie frame made from it.
%
% Inputs
%   depth_map        2-D numeric array of escape depths, iterations (or log(depth + 1)),
%                    NaN for interior pixels
%   cmap             n-by-3 colormap for the escapes, RGB in [0, 1], one row per colour
%                    level
%   interior_colour  optional, default [0, 0, 0] (black): 1-by-3 RGB in [0, 1] for the
%                    NaN pixels
% Output
%   rgb  size(depth_map, 1)-by-size(depth_map, 2)-by-3 truecolor image, in the class
%        of cmap, ready for IMAGE or IM2FRAME
%
% See also GENERATE_FRAME, SHOW_FRAME, ESCAPE_COLORMAP, COLOUR_SCALE, IND2RGB

    if nargin < 3
        interior_colour = [0, 0, 0];
    end
    depth_map = double(depth_map);
    n_colours = size(cmap, 1);
    low = min(depth_map(:));  % min and max ignore NaN
    high = max(depth_map(:));
    if high > low
        idx = round((depth_map - low) / (high - low) * (n_colours - 1) + 1);
    else
        idx = ones(size(depth_map));
    end
    % one extra row after the colormap, for the interior
    idx(isnan(depth_map)) = n_colours + 1;
    cmap = [cmap; cast(interior_colour, 'like', cmap)];
    rgb = reshape(cmap(idx(:), :), [size(depth_map), 3]);
end
