function center = zoom_about_pixel(pixel_coords, center, width, resolution, factor)
% ZOOM_ABOUT_PIXEL  The centre that keeps a pixel's point in place as a frame's width is scaled.
%   center = zoom_about_pixel(pixel_coords, center, width, resolution, factor)
%
%   A frame width wide at center is zoomed to width * factor, in or out, about the
%   point under pixel_coords, rather than recentred on it as a click is
%   (EXPLORE_CLICK): the new centre is the one that puts that point at the same pixel
%   of the new frame, so the point under the pointer stays under it. The pixel's
%   offset from the centre, a double, is COMPLEX_AT_PIXEL's, the inverse of FRAME_GRID,
%   and since the offset is in proportion to the width, the new centre is center +
%   offset * (1 - factor). Everything comes in as an argument, and nothing else is
%   read or written.
%   The new centre is decimal text, a 1-by-2 string (CENTER_PARTS), every digit kept,
%   while the new frame is deep (USE_PERTURBATION), and a double otherwise, as a
%   click leaves it (B3.1). Where it is text, or the centre given was, the sum is
%   formed as COMPLEX_AT_PIXEL forms a deep point: the centre's decimal value, or a
%   double centre's exact binary value, plus the offset's, added exactly in
%   java.math.BigDecimal and rounded to 4 decimals past the new frame's pixel spacing
%   (FRAME_SPACING), a ten-thousandth of a pixel or finer. So a double centre zoomed
%   into a deep frame gains the digits the new frame needs, where a click keeps a
%   double, and the point stays put to well under a pixel however deep the frame. A
%   double centre on a frame that stays shallow is added in double, as a click's is.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint(1, 1:2)
%                 gives it: x rightward from the left edge, y downward from the top
%   center        frame centre, complex-plane units: a complex scalar, or decimal text
%                 in any form CENTER_PARTS takes
%   width         frame width, complex-plane units, positive
%   resolution    frame size [width height], pixels
%   factor        the new width over the old, positive: below 1 zooms in, above 1 out
% Output
%   center        the new frame's centre, complex-plane units: a complex double, or for
%                 a deep new frame a 1-by-2 string, its parts as decimal text
%
% See also COMPLEX_AT_PIXEL, EXPLORE_CLICK, MANDELBROT_GUI, USE_PERTURBATION,
%          CENTER_PARTS, FRAME_SPACING

    columns = resolution(1);
    rows = resolution(2);
    height = width * rows / columns;
    % the pixel's offset from the centre, as COMPLEX_AT_PIXEL has it
    offset = [0, 0];
    if columns > 1
        offset(1) = (pixel_coords(1) - (columns + 1) / 2) * width / (columns - 1);
    end
    if rows > 1
        offset(2) = ((rows + 1) / 2 - pixel_coords(2)) * height / (rows - 1);
    end
    shift = offset * (1 - factor);
    new_width = width * factor;
    [parts, value] = center_parts(center);
    moved = value + complex(shift(1), shift(2));
    deep = use_perturbation(moved, new_width, resolution);
    if isnumeric(center) && ~deep
        center = moved;
        return
    end
    if isnumeric(center)
        exact = {java.math.BigDecimal(real(value)), java.math.BigDecimal(imag(value))};
    else
        exact = {java.math.BigDecimal(char(parts(1))), java.math.BigDecimal(char(parts(2)))};
    end
    decimals = ceil(-log10(frame_spacing(new_width, resolution))) + 4;
    center = [add_shift(exact{1}, shift(1), decimals), ...
        add_shift(exact{2}, shift(2), decimals)];
    if ~deep
        [~, center] = center_parts(center);  % a shallow frame computes from a double
    end
end

function text = add_shift(part, shift, decimals)
% ADD_SHIFT  part + shift, exactly, rounded to decimals places, as decimal text.
%   part is a java.math.BigDecimal and shift a double, whose exact binary value is
%   added; the sum is rounded half to even and written without trailing zeros or an
%   exponent, as COMPLEX_AT_PIXEL writes a deep point.
    total = part.add(java.math.BigDecimal(shift));
    total = total.setScale(decimals, java.math.RoundingMode.HALF_EVEN).stripTrailingZeros();
    text = string(total.toPlainString());
end
