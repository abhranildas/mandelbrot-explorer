function complex_coords = pixel_to_complex(pixel_coords)
% PIXEL_TO_COMPLEX  Complex-plane coordinate of a pixel in the current frame.
%   complex_coords = pixel_to_complex(pixel_coords)
%
%   Reads the current frame from the globals below and hands it to COMPLEX_AT_PIXEL,
%   which does the conversion and documents how it differs from the grid in
%   FRAME_GRID. Below a width of 1e-11 the global center is first converted in place
%   to Advanpix multiprecision (mp), and stays mp afterwards.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint
%                 gives it: x rightward from the left edge, y downward from the top
% Output
%   complex_coords  complex scalar, complex-plane units
% Globals
%   center      read: current frame centre, complex-plane units; written: below a
%               width of 1e-11, converted in place to Advanpix multiprecision (mp)
%   width       read: current frame width, complex-plane units
%   resolution  read: frame size [width height], pixels
%
% See also COMPLEX_AT_PIXEL, FRAME_GRID, GENERATE_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE

    global center width resolution
    if log10(width) < -11
        center = mp(center);
    end
    complex_coords = complex_at_pixel(pixel_coords, center, width, resolution);
end
