function explore_mouse_move()
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move()
%
%   Centres the zoom rectangle on the pointer, converts the pointer position to a
%   complex-plane coordinate, stores it in location, and shows its real and imaginary
%   parts in the two coordinate boxes of the GUI. The whole 2-by-3 CurrentPoint matrix
%   of the axes is passed to pixel_to_complex, not just its first row. The numbers are
%   assigned to the boxes' String property as they are, so they display with MATLAB's
%   default precision.
%
%   The readout is optional. A box whose global is empty, as in mandelbrot.m, which has
%   no boxes, or whose handle is no longer valid, as when the GUI was closed earlier in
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
%   location        written: complex-plane coordinate under the pointer, complex scalar
%   show_x_center   read: handle of the box showing real(location), or empty for none
%   show_y_center   read: handle of the box showing imag(location), or empty for none
%
% See also EXPLORE_CLICK, PIXEL_TO_COMPLEX, SHOW_FRAME

    global zoom_rect zoom_rect_size location show_x_center show_y_center
    zoom_rect_width = zoom_rect_size(1);
    zoom_rect_height = zoom_rect_size(2);

    coords = get(gca, 'CurrentPoint');

    left = coords(1, 1) - zoom_rect_width / 2;
    top = coords(1, 2) - zoom_rect_height / 2;

    set(zoom_rect, 'Position', [left, top, zoom_rect_width, zoom_rect_height]);
    location = pixel_to_complex(coords);
    show_readout(show_x_center, real(location));
    show_readout(show_y_center, imag(location));
end

function show_readout(box, value)
% SHOW_READOUT  Put value in the readout box, if there is one.
%   show_readout(box, value)
%
% Inputs
%   box    handle of a uicontrol, or empty; an empty or deleted handle is skipped
%   value  the number to show, assigned to the box's String as it is
% Output
%   none

    if isscalar(box) && isgraphics(box)
        set(box, 'String', value);
    end
end
