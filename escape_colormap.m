function cmap = escape_colormap(cmap_name, n_colours)
% ESCAPE_COLORMAP  A colormap for the escapes, n_colours rows long, with no pure black row.
%   cmap = escape_colormap(cmap_name, n_colours)
%
%   Builds the colormap cmap_name(n_colours), one of MATLAB's colormap functions, such
%   as 'hot' or 'gray', for colouring the escaped pixels of a frame. The interior of the
%   set is drawn pure black, [0 0 0] (SHOW_FRAME, DEPTH_TO_RGB), so no escape may take
%   that colour, or the shallowest escapes could not be told from the interior (B1.4).
%   A map that starts at pure black, as gray and copper do, is built one row longer and
%   its black first row is dropped, so it runs from its second level to its full
%   brightness. Every other map is returned exactly as cmap_name(n_colours) gives it;
%   for hot, the app's default, that is hot(n_colours). Of the maps MANDELBROT_GUI's
%   colormap menu offers, only gray and copper start at black, and none has a black row
%   anywhere else, for any n_colours from 1 to 300 (checked in R2024a). Some start very
%   dark without being black, such as bone and hot, and are left as they are. A map
%   that would still have a black row errors (escape_colormap:black_row).
%
% Inputs
%   cmap_name  name of a MATLAB colormap function, char, e.g. 'hot', 'jet', 'gray'
%   n_colours  number of rows, a positive integer, one per colour level
% Output
%   cmap  n_colours-by-3 colormap, RGB in [0, 1], with no row equal to [0 0 0]
%
% See also SHOW_FRAME, DEPTH_TO_RGB, MANDELBROT_GUI, COLORMAP

    colormap_function = str2func(cmap_name);
    cmap = colormap_function(n_colours + 1);
    if all(cmap(1, :) == 0)
        cmap = cmap(2:end, :);  % drop the black end
    else
        cmap = colormap_function(n_colours);
    end
    if any(all(cmap == 0, 2))
        error('escape_colormap:black_row', ...
            'The colormap %s(%d) has a pure black row, the colour of the interior.', ...
            cmap_name, n_colours);
    end
end
