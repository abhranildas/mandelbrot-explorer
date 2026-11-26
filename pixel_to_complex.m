function complex_coords = pixel_to_complex(pixel_coords)
% PIXEL_TO_COMPLEX  Complex-plane coordinate of a pixel in the current frame.
%   complex_coords = pixel_to_complex(pixel_coords)
%
%   Assumes square pixels, width / resolution(1) complex-plane units on a side.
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
% See also GENERATE_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE

    % convert pixel coords to complex plane coords:
    global center width resolution
    if log10(width) < -11
        center = mp(center);
    end
    % pixel_coords is reused here for the offset from the centre, in complex-plane units
    pixel_coords = [pixel_coords(1) - resolution(1) / 2, resolution(2) / 2 - pixel_coords(2)] ...
        * width / resolution(1);
    complex_coords = center + complex(pixel_coords(1), pixel_coords(2));
end
