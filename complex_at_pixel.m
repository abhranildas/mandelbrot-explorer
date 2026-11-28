function complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
% COMPLEX_AT_PIXEL  Complex-plane coordinate of a pixel position in a given frame.
%   complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
%
%   Everything comes in as an argument and nothing else is read or written; the explore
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
%   column, or its one row, at the frame centre, and every position in that direction
%   maps there, exactly (B3.7). pixel_coords must have exactly two elements, x then y.
%   Anything else is refused with the error complex_at_pixel:not_two_elements, before
%   any conversion; that includes the whole 2-by-3 CurrentPoint matrix, whose first two
%   elements by linear index are both x, which the mouse-move readout once passed
%   (B2.22). A deep frame, one USE_PERTURBATION sends to the perturbation path, has
%   pixels closer together than a double resolves; there the result is the centre's
%   decimal text plus the offset, added exactly in java.math.BigDecimal and rounded to
%   4 decimals past the frame's pixel spacing (FRAME_SPACING), a ten-thousandth of a
%   pixel or finer, and returned as text, a 1-by-2 string of the real and imaginary
%   parts (CENTER_PARTS), so a click recentres a deep frame without losing a digit
%   however deep it goes. The offset stays double, which is ample for a distance of
%   under one frame width. Every other frame gives a double, from the centre rounded
%   to double, exactly as before there was a deep path.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint(1, 1:2)
%                 gives it: x rightward from the left edge, y downward from the top;
%                 exactly two elements
%   center        frame centre, complex-plane units: a complex scalar, or decimal text
%                 in any form CENTER_PARTS takes
%   width         frame width, complex-plane units
%   resolution    frame size [width height], pixels
% Output
%   complex_coords  complex scalar, complex-plane units; for a deep frame a 1-by-2
%                   string, the real and imaginary parts as decimal text
%
% See also FRAME_GRID, GENERATE_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          USE_PERTURBATION, CENTER_PARTS

    if numel(pixel_coords) ~= 2
        error('complex_at_pixel:not_two_elements', ...
            ['pixel_coords must be the two elements [x y], but it is %s; for an axes'' ', ...
            'CurrentPoint, pass CurrentPoint(1, 1:2).'], ...
            char(join(string(size(pixel_coords)), '-by-')));
    end
    deep = use_perturbation(center, width, resolution);
    [parts, center] = center_parts(center);
    columns = resolution(1);
    rows = resolution(2);
    height = width * rows / columns;

    % offset from the centre, complex-plane units, the inverse of frame_grid:
    if columns > 1
        real_offset = (pixel_coords(1) - (columns + 1) / 2) * width / (columns - 1);
    else
        real_offset = 0;  % frame_grid's one column is at the centre
    end
    if rows > 1
        imag_offset = ((rows + 1) / 2 - pixel_coords(2)) * height / (rows - 1);
    else
        imag_offset = 0;  % frame_grid's one row is at the centre
    end
    if ~deep
        complex_coords = center + complex(real_offset, imag_offset);
        return
    end
    % to a ten-thousandth of a pixel, in decimal, exactly
    decimals = ceil(-log10(frame_spacing(width, resolution))) + 4;
    complex_coords = [add_offset(parts(1), real_offset, decimals), ...
        add_offset(parts(2), imag_offset, decimals)];
end

function text = add_offset(part, offset, decimals)
% ADD_OFFSET  part + offset, exactly, rounded to decimals places, as decimal text.
%   part is decimal text and offset a double, whose exact binary value is added; the
%   sum is rounded half to even and written without trailing zeros or an exponent.
    total = java.math.BigDecimal(char(part)).add(java.math.BigDecimal(offset));
    total = total.setScale(decimals, java.math.RoundingMode.HALF_EVEN).stripTrailingZeros();
    text = string(total.toPlainString());
end
