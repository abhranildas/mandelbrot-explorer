function complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
% COMPLEX_AT_PIXEL  Complex-plane coordinate of a pixel position in a given frame.
%   complex_coords = complex_at_pixel(pixel_coords, center, width, resolution)
%
%   The pure core of PIXEL_TO_COMPLEX: everything comes in as an argument and nothing
%   global is read or written. The pixel is taken as an offset from pixel
%   resolution / 2, scaled by width / resolution(1) complex-plane units per pixel in
%   both directions, and added to center. This is not the exact inverse of FRAME_GRID,
%   which GENERATE_FRAME draws from: there the frame centre falls at pixel
%   (resolution + 1) / 2, half a pixel further right and down, and the spacing is
%   width / (resolution(1) - 1) across and height / (resolution(2) - 1) down, with
%   height = width * resolution(2) / resolution(1). Only the single statement that
%   computes the offset below encodes this mapping. Only pixel_coords(1) and
%   pixel_coords(2) are read, by linear index, so a 2-by-3 CurrentPoint matrix passed
%   whole yields its first column, the x of both of its rows. Below a width of 1e-11,
%   center is converted to Advanpix multiprecision (mp) locally, so the result is an mp
%   value.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint gives
%                 it: x rightward from the left edge, y downward from the top
%   center        frame centre, complex scalar, complex-plane units
%   width         frame width, complex-plane units
%   resolution    frame size [width height], pixels
% Output
%   complex_coords  complex scalar, complex-plane units
%
% See also PIXEL_TO_COMPLEX, FRAME_GRID, GENERATE_FRAME

    if log10(width) < -11
        center = mp(center);
    end
    % offset from the centre, complex-plane units:
    offset = [pixel_coords(1) - resolution(1) / 2, resolution(2) / 2 - pixel_coords(2)] ...
        * width / resolution(1);
    complex_coords = center + complex(offset(1), offset(2));
end
