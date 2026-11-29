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
%   n_colours is at most 4096. A continuous map (GENERATE_FRAME's smooth_map, which
%   MANDELBROT_GUI draws) has nearly as many distinct values as pixels, and gets 4096
%   rows, so its colours are the colormap read at 4096 points: a row is 1/4095 of the
%   escape range, finer than one 8-bit step of any of the app's colormaps, which have
%   at most 1528 distinct 8-bit colours from end to end (hsv; hot has 765), so the
%   colours run as smoothly as 8 bits can show them. Neighbouring values of such a map then share a
%   row; values a row or more apart never do. Below the cap, n_colours is as above. The
%   values are not sorted to find the smallest gap: each is put in its row of a
%   4096-row map, and if any row gets two distinct values, the map needs more rows than
%   4096; if none does, the distinct values are one to a row, in order.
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
%              interior; either array GENERATE_FRAME returns
% Output
%   n_colours      colormap length, a positive integer, one row per colour level
%   colour_limits  1-by-2 colour limits [low high] for a scaled image, depth_map's units
%
% See also SHOW_FRAME, DEPTH_TO_RGB, ESCAPE_COLORMAP, GENERATE_FRAME

    max_colours = 4096;
    escapes = double(depth_map(~isnan(depth_map)));
    escapes = escapes(:);  % a column, as ACCUMARRAY takes it
    low = min(escapes);
    high = max(escapes);
    if isempty(escapes)
        [low, high] = deal(0);  % no escape: any limits will do, since every row is the one
    end
    n_colours = 1;
    step = 1;
    if high > low
        escape_range = high - low;
        % each value's row in a map of max_colours rows; two distinct values in one row
        % are closer than a row apart, and need more rows than that
        rows = floor((escapes - low) / escape_range * (max_colours - 1)) + 1;
        row_low = accumarray(rows, escapes, [max_colours, 1], @min, NaN);
        row_high = accumarray(rows, escapes, [max_colours, 1], @max, NaN);
        if any(row_high > row_low)
            n_colours = max_colours;
        else  % one distinct value to a row: they are these, in order
            distinct = row_low(~isnan(row_low));
            n_colours = min(ceil(escape_range / min(diff(distinct))) + 1, max_colours);
        end
        step = escape_range / (n_colours - 1);
    end
    colour_limits = [low - step / 2, high + step / 2];
end
