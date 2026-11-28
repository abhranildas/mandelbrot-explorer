function complex_coords = pixel_to_complex(pixel_coords)
% PIXEL_TO_COMPLEX  Complex-plane coordinate of a pixel in the current frame.
%   complex_coords = pixel_to_complex(pixel_coords)
%
%   Reads the current frame from the globals below and hands it to COMPLEX_AT_PIXEL,
%   which does the conversion as the inverse of the grid in FRAME_GRID. Nothing global
%   is written. Below a width of 1e-11, COMPLEX_AT_PIXEL converts its own copy of the
%   centre to Advanpix multiprecision (mp), so the result is mp while the global center
%   keeps its class; until B3.1 this wrapper converted the global in place, so a mouse
%   move over a deep frame left center mp. Without Advanpix, USE_MULTIPRECISION warns
%   once per session and the result stays double.
%
% Inputs
%   pixel_coords  [x y] position in the frame, pixels, as the axes' CurrentPoint(1, 1:2)
%                 gives it: x rightward from the left edge, y downward from the top;
%                 exactly two elements, or COMPLEX_AT_PIXEL errors
% Output
%   complex_coords  complex scalar, complex-plane units
% Globals
%   center      read: current frame centre, complex-plane units
%   width       read: current frame width, complex-plane units
%   resolution  read: frame size [width height], pixels
%
% See also COMPLEX_AT_PIXEL, FRAME_GRID, GENERATE_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          USE_MULTIPRECISION

    global center width resolution
    complex_coords = complex_at_pixel(pixel_coords, center, width, resolution);
end
