function [n_colours, colour_limits] = colour_scale(depth_map)
% COLOUR_SCALE  Colormap length and colour limits that give each escape depth its own row.
%   n_colours = colour_scale(depth_map)
%   [n_colours, colour_limits] = colour_scale(depth_map)
%
%   A frame's escapes are coloured linearly in their value: the shallowest escape takes
%   the first row of an n_colours-row colormap, the deepest the last, and every value in
%   between the nearest row (DEPTH_TO_RGB). n_colours is a length at which no two
%   distinct escape values can share a row, the shortest that guarantees it: the escape
%   range divided by the smallest gap between two distinct values, rounded up, plus
%   one, so neighbouring values are at least a row apart. For integer depths
%   (log_colour off) that is one row per integer in the range, max - min + 1, so each
%   depth has a row of its own, in order, and when every depth in the range occurs, as
%   it usually does, every row is used. With log colour the values are log(depth + 1),
%   closer together the deeper they are, so n_colours is larger than the number of
%   depths (190 for depths 0 to 48), and the rows between the shallowest values stay
%   unused: that keeps the colours log-spaced, as log colour intends, while the two
%   deepest, closest values still get a row each. NaN pixels, the interior, are
%   ignored. A frame with fewer than two distinct escape values gets one row.
%
%   On a frame from GENERATE_FRAME, whose depths span at most depth_levels integers,
%   n_colours is at most depth_levels without log colour, and with it at most about
%   depth_levels * log(depth_levels), when the shallowest escape is depth 0, falling
%   towards depth_levels as the shallowest escape deepens.
%
%   colour_limits is [low - step / 2, high + step / 2], low and high being the escape
%   range and step the distance between rows, (high - low) / (n_colours - 1), or 1 for
%   a single row. Set as the CLim of the axes that hold a scaled image of depth_map, it
%   centres each colormap row on the value DEPTH_TO_RGB maps to that row, so that the
%   axes' linear binning and DEPTH_TO_RGB's rounding pick the same row for every pixel,
%   and a frame is coloured the same on screen (SHOW_FRAME) as in a movie.
%
% Inputs
%   depth_map  escape depths, iterations (or log(depth + 1) if log_colour), NaN for the
%              interior; the array GENERATE_FRAME returns
% Output
%   n_colours      colormap length, a positive integer, one row per colour level
%   colour_limits  1-by-2 colour limits [low high] for a scaled image, depth_map's units
%
% See also SHOW_FRAME, DEPTH_TO_RGB, ESCAPE_COLORMAP, GENERATE_FRAME

    escapes = unique(double(depth_map(~isnan(depth_map))));  % sorted, distinct
    if numel(escapes) < 2
        n_colours = 1;
        step = 1;
    else
        escape_range = escapes(end) - escapes(1);
        n_colours = ceil(escape_range / min(diff(escapes))) + 1;
        step = escape_range / (n_colours - 1);
    end
    if isempty(escapes)
        escapes = 0;  % no escape: any limits will do, since every row is the one row
    end
    colour_limits = [escapes(1) - step / 2, escapes(end) + step / 2];
end
