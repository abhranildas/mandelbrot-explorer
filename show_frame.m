function show_frame(frame)
% SHOW_FRAME  Draw a depth map in the current axes and set the mouse callbacks for the mode.
%   show_frame(frame)
%
%   Draws frame with imagesc and installs escape_colormap(cmap_name, n) as the colormap,
%   with n rows and the axes' CLim both from COLOUR_SCALE, so the escapes (the non-NaN
%   values) are stretched over the whole colormap, each distinct escape depth has a row
%   of its own, and every pixel takes the row DEPTH_TO_RGB gives it with the same
%   colormap, as in a movie frame (B2.25). cmap_name is the current figure's
%   application data 'cmap_name', which MANDELBROT_GUI sets on its own figure ('hot' at
%   launch, then from its colormap menu); a figure without it, one the GUI did not
%   make, gets 'hot'. The NaN pixels, the interior of the set, are then painted black by a
%   second, truecolor image laid over the first and opaque only on them (AlphaData); a
%   frame with no escape is drawn all black. ESCAPE_COLORMAP never returns a row that
%   is black, nor one that the screen's 8 bits draw black (B2.31), so the interior never
%   shares its colour with an escape (B1.4). The overlay covers the same pixel positions
%   as the frame and sets no axes property, so the axes' data units, which
%   PIXEL_TO_COMPLEX relies on, stay as imagesc sets them.
%
%   It stores frame in the global depth_map, in either mode, so that depth_map is always
%   the frame on screen, in the colour mode it was drawn in. Every draw goes through
%   here, so a click can read it as the frame under the pointer (EXPLORE_CLICK, B2.10).
%
%   In 'explore' mode it also creates a zero-size zoom rectangle, places it with
%   explore_mouse_move, and sets explore_mouse_move and explore_click as the figure's
%   mouse-move and mouse-button-down callbacks. In 'movie' mode it clears both, so the
%   rectangle no longer follows the pointer and a click no longer zooms (B2.15), and it
%   draws no zoom rectangle: imagesc has already deleted the previous one, so none is
%   left on the frame, and the global zoom_rect is left holding that deleted handle,
%   which only the cleared callbacks would use.
%
%   The zoom rectangle is a plain rectangle object (base MATLAB), drawn in the colour of
%   the imrect it replaces, which needed the Image Processing Toolbox. It is only an
%   outline: unlike imrect it has no resize handles and cannot be dragged. Each call
%   creates a new one; imagesc's reset of the axes deletes the previous one, and the
%   previous overlay with it.
%
% Inputs
%   frame  escape depths, iterations (or log(depth + 1) if log_colour), NaN for the
%          interior; the 2-D array generate_frame returns
% Output
%   none
% Globals
%   app_mode   read: 'explore' or 'movie'
%   zoom_rect  written: handle of the zoom rectangle, a rectangle object, explore mode only
%   cmap       written: the colormap installed for the escapes,
%              escape_colormap(cmap_name, n), n-by-3 RGB, n from COLOUR_SCALE
%   depth_map  written: frame
% Figure application data (getappdata(gcf, name))
%   cmap_name  read: name of the escapes' colormap function, char; 'hot' if not set
%
% See also EXPLORE_CLICK, EXPLORE_MOUSE_MOVE, GENERATE_FRAME, ESCAPE_COLORMAP,
%          COLOUR_SCALE

    global app_mode zoom_rect cmap depth_map

    depth_map = frame;  % the frame on screen, which explore_click reads
    interior = isnan(frame);
    interior_colour = [0, 0, 0];  % black, as depth_to_rgb draws the interior
    cmap_name = getappdata(gcf, 'cmap_name');  % set only on mandelbrot_gui's figure
    if isempty(cmap_name)
        cmap_name = 'hot';
    end

    imagesc(frame);
    % a row of its own for each escape depth, centred on it, as depth_to_rgb colours it
    [n_colours, colour_limits] = colour_scale(frame);
    cmap = colormap(escape_colormap(cmap_name, n_colours));
    set(gca, 'CLim', colour_limits);
    image('CData', repmat(reshape(interior_colour, 1, 1, 3), size(frame)), ...
        'AlphaData', double(interior));
    axis off;

    if strcmp(app_mode, 'explore')
        zoom_rect = rectangle(gca, 'Position', [0, 0, 0, 0], ...
            'EdgeColor', [72, 72, 248] / 255, 'LineWidth', 0.75);
        explore_mouse_move()
        set(gcf, 'WindowButtonMotionFcn', @(src, event) explore_mouse_move());
        set(gcf, 'WindowButtonDownFcn', @(src, event) explore_click());

    elseif strcmp(app_mode, 'movie')
        set(gcf, 'WindowButtonMotionFcn', '');
        set(gcf, 'WindowButtonDownFcn', '');  % a click in movie mode must not zoom
    end
end
