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
%   offset * (1 - factor), added by SHIFT_CENTER. Everything comes in as an argument,
%   and nothing else is read or written.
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
% See also COMPLEX_AT_PIXEL, EXPLORE_CLICK, MANDELBROT, USE_PERTURBATION,
%          CENTER_PARTS, FRAME_SPACING, SHIFT_CENTER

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
    center = shift_center(center, offset * (1 - factor), width * factor, resolution);
end
