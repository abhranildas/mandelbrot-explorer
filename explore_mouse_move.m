function explore_mouse_move()
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move()
%
%   Centres the zoom rectangle on the pointer, converts the pointer position to a
%   complex-plane coordinate, and shows its real and imaginary parts in the two
%   coordinate boxes of the GUI. The whole 2-by-3 CurrentPoint matrix of the axes is
%   passed to pixel_to_complex, not just its first row. The numbers are assigned to the
%   boxes' String property as they are, so they display with MATLAB's default precision.
%
% Inputs
%   none
% Output
%   none
% Globals
%   zoom_rect       read: handle of the zoom rectangle, a rectangle object
%   zoom_rect_size  read: zoom rectangle size [width height], pixels
%   location        written: complex-plane coordinate under the pointer, complex scalar
%   show_x_center   read: handle of the box showing real(location)
%   show_y_center   read: handle of the box showing imag(location)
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
    set(uicontrol(show_x_center), 'String', real(location));
    set(uicontrol(show_y_center), 'String', imag(location));
end
