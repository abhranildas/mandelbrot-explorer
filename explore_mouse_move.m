function explore_mouse_move(state)
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move(state)
%
%   Centres the zoom rectangle on the pointer, converts the pointer position to a
%   complex-plane coordinate (COMPLEX_AT_PIXEL, in the frame on screen), stores it in
%   state.location, and shows its real and imaginary parts in the two coordinate boxes of
%   the GUI. The pointer position is the first row's x and y of the 2-by-3 CurrentPoint
%   matrix of state.frame_axes, CurrentPoint(1, 1:2), as in EXPLORE_CLICK, so the
%   imaginary part follows the pointer's y (B2.22). Each part is written by
%   FORMAT_COORDINATE to the precision of the frame's pixel spacing in its direction,
%   width / (resolution(1) - 1) across and height / (resolution(2) - 1) down, the spacing
%   of FRAME_GRID, so neighbouring pixels show different numbers at any zoom (B2.11); a
%   frame one pixel wide or tall takes its whole width or height instead. The centre is
%   only read: below a width of 1e-11 COMPLEX_AT_PIXEL converts its own copy to mp, and
%   state.center keeps its class (B3.1).
%
%   The readout is optional. A box that is empty in state, as in a figure the GUI did not
%   make, or whose handle is no longer valid, is skipped; the zoom rectangle and location
%   are updated either way (B2.5). The boxes are written with set, which does not move
%   the keyboard focus.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            frame_axes      read: the axes the frame is drawn in
%            zoom_rect       read: handle of the zoom rectangle, a rectangle object
%            zoom_rect_size  read: zoom rectangle size [width height], pixels
%            center          read: frame centre, complex-plane units
%            width           read: frame width, complex-plane units
%            resolution      read: frame size [width height], pixels
%            location        written: complex-plane coordinate under the pointer,
%                            complex scalar
%            show_x_center   read: handle of the box showing real(location), or empty
%                            for none
%            show_y_center   read: handle of the box showing imag(location), or empty
%                            for none
% Output
%   none
%
% See also EXPLORER_STATE, EXPLORE_CLICK, COMPLEX_AT_PIXEL, SHOW_FRAME, FORMAT_COORDINATE

    zoom_rect_width = state.zoom_rect_size(1);
    zoom_rect_height = state.zoom_rect_size(2);

    coords = get(state.frame_axes, 'CurrentPoint');

    left = coords(1, 1) - zoom_rect_width / 2;
    top = coords(1, 2) - zoom_rect_height / 2;

    set(state.zoom_rect, 'Position', [left, top, zoom_rect_width, zoom_rect_height]);
    width = state.width;
    resolution = state.resolution;
    location = complex_at_pixel(coords(1, 1:2), state.center, width, resolution);
    state.location = location;

    % the readout's precision: one pixel, across and down
    height = width * resolution(2) / resolution(1);
    spacing = [width, height] ./ max(resolution - 1, 1);
    show_readout(state.show_x_center, real(location), spacing(1));
    show_readout(state.show_y_center, imag(location), spacing(2));
end

function show_readout(box, value, spacing)
% SHOW_READOUT  Put value in the readout box, if there is one.
%   show_readout(box, value, spacing)
%
% Inputs
%   box      handle of a uicontrol, or empty; an empty or deleted handle is skipped
%   value    the number to show, complex-plane units
%   spacing  pixel spacing in value's direction, complex-plane units, the precision
%            FORMAT_COORDINATE writes value to
% Output
%   none

    if isscalar(box) && isgraphics(box)
        set(box, 'String', format_coordinate(value, spacing));
    end
end
