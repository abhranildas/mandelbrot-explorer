function show_frame(state, frame)
% SHOW_FRAME  Draw a depth map in a window's axes and set the mouse callbacks for the mode.
%   show_frame(state, frame)
%
%   Draws frame with imagesc in state.frame_axes and installs
%   escape_colormap(state.cmap_name, n) as the colormap of the figure that holds them,
%   with n rows and the axes' CLim both from COLOUR_SCALE, so the escapes (the non-NaN
%   values) are stretched over the whole colormap, each distinct escape depth has a row
%   of its own, and every pixel takes the row DEPTH_TO_RGB gives it with the same
%   colormap, as in a movie frame (B2.25). The frames MANDELBROT_GUI draws are
%   log(depth + 1) in its colour mode (FRAME_VALUES): continuous depths in 'smooth'
%   mode, which take COLOUR_SCALE's most rows, 4096, so their colours run without
%   contours, or integer ones in 'layered' mode, a row, and a band, for each.
%   cmap_name is 'hot' at launch, and MANDELBROT_GUI's colormap menu sets it. The NaN
%   pixels, the interior of the set, are then painted black by a second, truecolor image
%   laid over the first and opaque only on them (AlphaData); a frame with no escape is
%   drawn all black. ESCAPE_COLORMAP never returns a row that is black, nor one that the
%   screen's 8 bits draw black (B2.31), so the interior never shares its colour with an
%   escape (B1.4). The overlay covers the same pixel positions as the frame and sets no
%   axes property, so the axes' data units, which COMPLEX_AT_PIXEL relies on, stay as
%   imagesc sets them. Everything is drawn in state's own axes and figure, whichever
%   figure is current, so two windows each draw in their own (O2.2).
%
%   It stores frame in state.depth_map, in either mode, so that depth_map is always the
%   frame on screen, in the colour mode it was drawn in. Every draw goes through here,
%   so a click can read it as the frame under the pointer (EXPLORE_CLICK, B2.10). For
%   the same reason it redraws the window's scale bar (SHOW_SCALE_BAR), so the bar
%   matches the view after a click, the home button, a go-to, a resolution change or a
%   switch of mode, and the max-depth box (SHOW_MAX_DEPTH), so an automatic cap shows
%   the value this view uses.
%
%   In 'explore' mode it also creates a zero-size zoom rectangle, places it with
%   explore_mouse_move, and sets explore_mouse_move and explore_click, both given state,
%   as the figure's mouse-move and mouse-button-down callbacks. In 'movie' mode it
%   clears both, so the rectangle no longer follows the pointer and a click no longer
%   zooms (B2.15), and it draws no zoom rectangle: imagesc has already deleted the
%   previous one, so none is left on the frame, and state.zoom_rect is left holding
%   that deleted handle, which only the cleared callbacks would use.
%
%   The zoom rectangle is a plain rectangle object (base MATLAB), drawn in the colour of
%   the imrect it replaces, which needed the Image Processing Toolbox. It is only an
%   outline: unlike imrect it has no resize handles and cannot be dragged. Each call
%   creates a new one; imagesc's reset of the axes deletes the previous one, and the
%   previous overlay with it.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            frame_axes  read: the axes to draw in
%            app_mode    read: 'explore' or 'movie'
%            cmap_name   read: name of the escapes' colormap function, char
%            zoom_rect   written: handle of the zoom rectangle, a rectangle object,
%                        explore mode only
%            cmap        written: the colormap installed for the escapes,
%                        escape_colormap(cmap_name, n), n-by-3 RGB, n from COLOUR_SCALE
%            depth_map   written: frame
%            scale_bar   read: the scale bar's axes, redrawn by SHOW_SCALE_BAR, or empty
%                        for none; width and resolution are read for it
%            max_depth_box  read: the max-depth box, written by SHOW_MAX_DEPTH, or
%                        empty for none; max_search_depth is read for it
%   frame  escape depths, log(depth + 1) (FRAME_VALUES), or any other values to colour,
%          NaN for the interior; a 2-D array
% Output
%   none
%
% See also EXPLORER_STATE, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE, GENERATE_FRAME,
%          ESCAPE_COLORMAP, COLOUR_SCALE, SHOW_SCALE_BAR, SHOW_MAX_DEPTH

    frame_axes = state.frame_axes;
    fig = ancestor(frame_axes, 'figure');
    state.depth_map = frame;  % the frame on screen, which explore_click reads
    interior = isnan(frame);
    interior_colour = [0, 0, 0];  % black, as depth_to_rgb draws the interior

    imagesc(frame_axes, frame);
    % a row of its own for each escape depth, centred on it, as depth_to_rgb colours it
    [n_colours, colour_limits] = colour_scale(frame);
    state.cmap = colormap(fig, escape_colormap(state.cmap_name, n_colours));
    set(frame_axes, 'CLim', colour_limits);
    image(frame_axes, 'CData', repmat(reshape(interior_colour, 1, 1, 3), size(frame)), ...
        'AlphaData', double(interior));
    axis(frame_axes, 'off');

    if strcmp(state.app_mode, 'explore')
        state.zoom_rect = rectangle(frame_axes, 'Position', [0, 0, 0, 0], ...
            'EdgeColor', [72, 72, 248] / 255, 'LineWidth', 0.75);
        explore_mouse_move(state)
        set(fig, 'WindowButtonMotionFcn', @(src, event) explore_mouse_move(state));
        set(fig, 'WindowButtonDownFcn', @(src, event) explore_click(state));

    elseif strcmp(state.app_mode, 'movie')
        set(fig, 'WindowButtonMotionFcn', '');
        set(fig, 'WindowButtonDownFcn', '');  % a click in movie mode must not zoom
    end
    show_scale_bar(state)
    show_max_depth(state)
end
