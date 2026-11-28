function explore_mouse_move()
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move()
%
%   Centres the zoom rectangle on the pointer, converts the pointer position to a
%   complex-plane coordinate, stores it in location, and shows its real and imaginary
%   parts in the two coordinate boxes of the GUI. The pointer position is the first row's
%   x and y of the axes' 2-by-3 CurrentPoint matrix, CurrentPoint(1, 1:2), as in
%   EXPLORE_CLICK, so the imaginary part follows the pointer's y (B2.22). Each part is
%   written by FORMAT_COORDINATE to the precision of the frame's pixel spacing in its
%   direction, width / (resolution(1) - 1) across and height / (resolution(2) - 1) down,
%   the spacing of FRAME_GRID, so neighbouring pixels show different numbers at any zoom
%   (B2.11); a frame one pixel wide or tall takes its whole width or height instead.
%
%   The readout is optional. A box whose global is empty, as when no GUI has been opened
%   in the session, or whose handle is no longer valid, as when the GUI was closed earlier in
%   the session, is skipped; the zoom rectangle and location are updated either way
%   (B2.5). The boxes are written with set, which does not move the keyboard focus.
%
% Inputs
%   none
% Output
%   none
% Globals
%   zoom_rect       read: handle of the zoom rectangle, a rectangle object
%   zoom_rect_size  read: zoom rectangle size [width height], pixels
%   width           read: frame width, complex-plane units
%   resolution      read: frame size [width height], pixels
%   location        written: complex-plane coordinate under the pointer, complex scalar
%   show_x_center   read: handle of the box showing real(location), or empty for none
%   show_y_center   read: handle of the box showing imag(location), or empty for none
%
% See also EXPLORE_CLICK, PIXEL_TO_COMPLEX, SHOW_FRAME, FORMAT_COORDINATE

    global zoom_rect zoom_rect_size location show_x_center show_y_center width resolution
    zoom_rect_width = zoom_rect_size(1);
    zoom_rect_height = zoom_rect_size(2);

    coords = get(gca, 'CurrentPoint');

    left = coords(1, 1) - zoom_rect_width / 2;
    top = coords(1, 2) - zoom_rect_height / 2;

    set(zoom_rect, 'Position', [left, top, zoom_rect_width, zoom_rect_height]);
    location = pixel_to_complex(coords(1, 1:2));

    % the readout's precision: one pixel, across and down
    height = width * resolution(2) / resolution(1);
    spacing = [width, height] ./ max(resolution - 1, 1);
    show_readout(show_x_center, real(location), spacing(1));
    show_readout(show_y_center, imag(location), spacing(2));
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
