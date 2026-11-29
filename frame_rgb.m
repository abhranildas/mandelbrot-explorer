function rgb = frame_rgb(width, center, resolution, depth_levels, log_colour, ...
    computation_mode, max_search_depth, reference, cmap_name, factor)
% FRAME_RGB  A frame coloured as the explorer shows it, supersampled: a movie frame.
%   rgb = frame_rgb(width, center, resolution, depth_levels, log_colour, ...
%       computation_mode, max_search_depth, reference, cmap_name, factor)
%
%   Computes the frame's continuous escape depths (SMOOTH_FRAME) at factor samples per
%   pixel across and down, on the finer frame SUPERSAMPLED_FRAME lays out, colours them
%   as SHOW_FRAME colours a frame, through DEPTH_TO_RGB with ESCAPE_COLORMAP(cmap_name,
%   n) and n from COLOUR_SCALE of the finer frame, and averages each factor-by-factor
%   block of colours into one pixel. A pixel is then the mean colour of the patch of
%   plane it covers, not the colour of one point of it, so detail finer than a pixel,
%   which a zoom brings in and out of the frame's sampling from one frame to the next,
%   blends into a steady colour instead of flickering; and the edge of the set, and of
%   the coloured region, is antialiased. factor 1 is the frame as SHOW_FRAME draws it,
%   pixel for pixel.
%
%   A zoom movie's colours are steady from frame to frame as well: the continuous
%   depths have no contours to jump, and their colour range runs from the frame's least
%   depth to that plus depth_levels (GENERATE_FRAME), both of which move smoothly as
%   the frame narrows.
%
% Inputs
%   width, center, resolution, depth_levels, log_colour, computation_mode: as
%                     GENERATE_FRAME's, for the frame as shown
%   max_search_depth  as GENERATE_FRAME's, or empty for its default
%   reference         the centre's orbit for a deep frame, a struct from REFERENCE_ORBIT
%                     computed for the finer frame, or empty
%   cmap_name         name of the escapes' colormap function, char (ESCAPE_COLORMAP)
%   factor            samples per pixel across and down, a positive integer
% Output
%   rgb  resolution(2)-by-resolution(1)-by-3 truecolor image, double in [0, 1], ready
%        for IM2FRAME
%
% See also SUPERSAMPLED_FRAME, SMOOTH_FRAME, DEPTH_TO_RGB, COLOUR_SCALE, SHOW_FRAME,
%          MOVIE_SUPERSAMPLING, WRITE_MOVIE

    [sub_width, sub_resolution] = supersampled_frame(width, resolution, factor);
    values = smooth_frame(sub_width, center, sub_resolution, depth_levels, log_colour, ...
        computation_mode, [], max_search_depth, reference);
    rgb = depth_to_rgb(values, escape_colormap(cmap_name, colour_scale(values)));
    if factor > 1
        % rows (block row a, pixel row i) and columns (b, j) apart, then the blocks' mean
        rgb = reshape(rgb, factor, resolution(2), factor, resolution(1), 3);
        rgb = reshape(sum(sum(rgb, 1), 3) / factor ^ 2, resolution(2), resolution(1), 3);
    end
end
