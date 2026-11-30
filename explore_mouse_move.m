function explore_mouse_move(state)
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move(state)
%
%   Centres the zoom rectangle on the pointer, at its size. The pointer position is
%   the first row's x and y of the 2-by-3 CurrentPoint matrix of state.frame_axes,
%   CurrentPoint(1, 1:2), the frame's pixels, as in EXPLORE_CLICK (B2.22).
%
%   It also wrote the complex-plane coordinate under the pointer to state.location and
%   showed it in the GUI's two position boxes, fitted to them (B2.11, B3.11), off the
%   frame the view's centre; the boxes, the readout and location are gone, and so is
%   FORMAT_COORDINATE, which wrote it.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            frame_axes      read: the axes the frame is drawn in
%            zoom_rect       read: handle of the zoom rectangle, a rectangle object
%            zoom_rect_size  read: zoom rectangle size [width height], pixels
% Output
%   none
%
% See also EXPLORER_STATE, EXPLORE_CLICK, SHOW_FRAME

    zoom_rect_width = state.zoom_rect_size(1);
    zoom_rect_height = state.zoom_rect_size(2);

    coords = get(state.frame_axes, 'CurrentPoint');

    left = coords(1, 1) - zoom_rect_width / 2;
    top = coords(1, 2) - zoom_rect_height / 2;

    set(state.zoom_rect, 'Position', [left, top, zoom_rect_width, zoom_rect_height]);
end
