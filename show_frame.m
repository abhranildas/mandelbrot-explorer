function show_frame(frame)
% SHOW_FRAME  Draw a depth map in the current axes and set the mouse callbacks for the mode.
%   show_frame(frame)
%
%   Draws frame with imagesc and installs a colormap of one row per distinct value in it:
%   black first, then hot(n - 1), n being the number of distinct values. In 'explore'
%   mode it also creates a zero-size zoom rectangle, places it with explore_mouse_move,
%   and sets explore_mouse_move and explore_click as the figure's mouse-move and
%   mouse-button-down callbacks. In 'movie' mode it only clears the mouse-move callback,
%   leaving any button-down callback in place.
%
% Inputs
%   frame  escape depths, iterations (or log(depth + 1) if log_colour); the 2-D array
%          generate_frame returns
% Output
%   none
% Globals
%   app_mode   read: 'explore' or 'movie'
%   zoom_rect  written: handle of the imrect zoom rectangle, explore mode only
%   cmap       written: the colormap installed, n-by-3 RGB
%
% See also EXPLORE_CLICK, EXPLORE_MOUSE_MOVE, GENERATE_FRAME

    global app_mode zoom_rect cmap

    imagesc(frame);
    cmap = colormap([0, 0, 0; colormap(hot(numel(unique(frame(:))) - 1))]);
    axis off;

    if strcmp(app_mode, 'explore')
        zoom_rect = imrect(gca, [0, 0, 0, 0]);
        explore_mouse_move()
        set(gcf, 'WindowButtonMotionFcn', @(src, event) explore_mouse_move());
        set(gcf, 'WindowButtonDownFcn', @(src, event) explore_click());

    elseif strcmp(app_mode, 'movie')
        set(gcf, 'WindowButtonMotionFcn', '');
    end
end
