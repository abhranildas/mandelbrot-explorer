function cmap = escape_colormap(cmap_name, n_colours)
% ESCAPE_COLORMAP  A colormap for the escapes, n_colours rows long, with no row drawn black.
%   cmap = escape_colormap(cmap_name, n_colours)
%
%   Builds the colormap cmap_name(n_colours), one of MATLAB's colormap functions, such
%   as 'hot' or 'gray', or PALETTE_COLORMAP(cmap_name, n_colours), one of the explorer's
%   own palettes, such as 'lagoon', for colouring the escaped pixels of a frame. The interior of the
%   set is drawn pure black, [0 0 0] (SHOW_FRAME, DEPTH_TO_RGB), so no escape may take
%   that colour, or the shallowest escapes could not be told from the interior (B1.4).
%   A map that starts at pure black, as gray and copper do, is built one row longer and
%   its black first row is dropped, so it runs from its second level to its full
%   brightness.
%
%   The screen and the movie hold 8 bits per channel, and both round down: a scaled
%   image's colormap on screen, and IM2FRAME for a movie frame, give a channel v the
%   level floor(255 * v) (checked in R2024a). So a row darker than 1/255 in every
%   channel is drawn black too, though it is not black in double precision (B2.31).
%   Long maps have such rows at their dark end: of the maps MANDELBROT_GUI's colormap
%   menu offers, bone from 86 rows, gray from 256, copper from 319 and hot from 683,
%   lengths COLOUR_SCALE asks for in log colour. Each such row is raised, in proportion,
%   until its brightest channel is 1/255, one 8-bit step: the darkest colour 8 bits can
%   draw in the row's own hue, [1 0 0] for hot and [0 0 1] for bone, in 8 bits. The
%   other rows are left as they are, so a map with no such row, hot(n_colours) for any
%   n_colours below 683, is returned unchanged. The map keeps n_colours rows, and in
%   every channel in which it brightens row by row, its 8-bit levels still do (checked
%   for the menu's 18 maps, n_colours from 1 to 2000, and 4096, COLOUR_SCALE's most).
%   Several raised rows take the same 8-bit colour, as neighbouring rows often do: a
%   long map can have more rows than it has 8-bit colours (B2.35). A map that would
%   still have a pure black row errors (escape_colormap:black_row); none of the menu's
%   18 does, for any n_colours from 1 to 2000, nor 4096; the palettes have no dark row
%   to raise: each row has a channel of 40/255 or more.
%
% Inputs
%   cmap_name  name of a MATLAB colormap function, char, e.g. 'hot', 'jet', 'gray', or
%              of a palette of PALETTE_COLORMAP's, in any case, e.g. 'lagoon'
%   n_colours  number of rows, a positive integer, one per colour level
% Output
%   cmap  n_colours-by-3 colormap, RGB in [0, 1], in which no row is [0 0 0], nor
%         drawn [0 0 0] in 8 bits
%
% See also SHOW_FRAME, DEPTH_TO_RGB, COLOUR_SCALE, MANDELBROT_GUI, PALETTE_COLORMAP,
%          COLORMAP, IM2FRAME

    if any(strcmpi(palette_colormap(), cmap_name))
        colormap_function = @(n) palette_colormap(cmap_name, n);  % the explorer's own
    else
        colormap_function = str2func(cmap_name);
    end
    cmap = colormap_function(n_colours + 1);
    if all(cmap(1, :) == 0)
        cmap = cmap(2:end, :);  % drop the black end
    else
        cmap = colormap_function(n_colours);
    end
    if any(all(cmap == 0, 2))
        error('escape_colormap:black_row', ...
            'The colourmap %s(%d) has a pure black row, the colour of the interior.', ...
            cmap_name, n_colours);
    end
    % rows drawn black in 8 bits, floor(255 * v) == 0 in every channel: brightest
    % channel up to exactly 1/255, the others in proportion
    too_dark = all(floor(255 * cmap) == 0, 2);
    cmap(too_dark, :) = cmap(too_dark, :) ./ max(cmap(too_dark, :), [], 2) / 255;
end
