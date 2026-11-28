function complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
% COMPLEX_AT_PIXEL  Complex-plane coordinate of a pixel position in a given frame.
%   complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
%
%   Everything comes in as an argument and nothing else is read or written, but for
%   Advanpix's precision, mp.Digits, below 1e-11 (see below); the explore
%   callbacks pass the frame on screen from their window's EXPLORER_STATE
%   (EXPLORE_CLICK, EXPLORE_MOUSE_MOVE). It is the inverse of FRAME_GRID, which
%   GENERATE_FRAME draws from: pixel (k, j) maps to the grid point of column k and row
%   j. The frame centre is at pixel (resolution + 1) / 2, the spacing is width /
%   (resolution(1) - 1) across and height / (resolution(2) - 1) down, with height =
%   width * resolution(2) / resolution(1), and positions between pixels are interpolated
%   linearly. Pixel positions are those of imagesc with its default XData and YData, [1
%   resolution(1)] and [1 resolution(2)]: pixel k is centred at k, the image spans 0.5
%   to resolution + 0.5, and y runs downward, which is what the axes' CurrentPoint gives
%   for a click on the frame drawn by SHOW_FRAME. At the frame centre the result is
%   center exactly; at the other grid points it agrees with FRAME_GRID to within a few
%   rounding steps at the size of the coordinates, since linspace computes the same
%   points in a different order (the tests allow 8 * eps(abs(center) + width)). A frame
%   one pixel wide or tall has no spacing in that direction: FRAME_GRID puts its one
%   column on the right edge, or its one row on the bottom edge, because linspace
%   returns its end point when asked for one point, and every position in that direction
%   maps there. pixel_coords must have exactly two elements, x then y. Anything else is
%   refused with the error complex_at_pixel:not_two_elements, before any conversion;
%   that includes the whole 2-by-3 CurrentPoint matrix, whose first two elements by
%   linear index are both x, which the mouse-move readout once passed (B2.22). Below a
%   width of 1e-11, center is converted to Advanpix multiprecision (mp) locally, so the
%   result is an mp value; the offset from the centre stays double, which is ample for a
%   distance of under one frame width. mp.Digits is first set by MULTIPRECISION_DIGITS,
%   from the frame passed in, to the precision GENERATE_FRAME computes that frame with,
%   so the point is resolved to the frame's pixels whatever frame was computed last
%   (B3.9). Without Advanpix, USE_MULTIPRECISION warns once per session and the result
%   stays double.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint(1, 1:2)
%                 gives it: x rightward from the left edge, y downward from the top;
%                 exactly two elements
%   center        frame centre, complex scalar, complex-plane units
%   width         frame width, complex-plane units
%   resolution    frame size [width height], pixels
% Output
%   complex_coords  complex scalar, complex-plane units
%
% See also FRAME_GRID, GENERATE_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          USE_MULTIPRECISION, MULTIPRECISION_DIGITS

    if numel(pixel_coords) ~= 2
        error('complex_at_pixel:not_two_elements', ...
            ['pixel_coords must be the two elements [x y], but it is %s; for an axes'' ', ...
            'CurrentPoint, pass CurrentPoint(1, 1:2).'], ...
            char(join(string(size(pixel_coords)), '-by-')));
    end
    if use_multiprecision(width)
        mp.Digits(multiprecision_digits(center, width, resolution));  % as generate_frame
        center = mp(center);
    end
    columns = resolution(1);
    rows = resolution(2);
    height = width * rows / columns;

    % offset from the centre, complex-plane units, the inverse of frame_grid:
    if columns > 1
        real_offset = (pixel_coords(1) - (columns + 1) / 2) * width / (columns - 1);
    else
        real_offset = width / 2;  % linspace(left, right, 1) is right
    end
    if rows > 1
        imag_offset = ((rows + 1) / 2 - pixel_coords(2)) * height / (rows - 1);
    else
        imag_offset = -height / 2;  % linspace(top, bottom, 1) is bottom
    end
    complex_coords = center + complex(real_offset, imag_offset);
end
