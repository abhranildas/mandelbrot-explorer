function [x, y] = frame_grid(center, width, resolution, computation_mode)
% FRAME_GRID  Complex-plane coordinates of the pixel columns and rows of a frame.
%   [x, y] = frame_grid(center, width, resolution)
%   [x, y] = frame_grid(center, width, resolution, computation_mode)
%
%   The one definition of where a frame's pixels sit in the complex plane, used by
%   GENERATE_FRAME. The frame is width wide and height = width * resolution(2) /
%   resolution(1) tall, centred on center. Its columns are linspace(left, right,
%   resolution(1)) and its rows linspace(top, bottom, resolution(2)), so the first and
%   last pixel centres lie exactly on the frame edges. Column k sits at
%   real(center) + (k - (resolution(1) + 1) / 2) * width / (resolution(1) - 1) and row j
%   at imag(center) - (j - (resolution(2) + 1) / 2) * height / (resolution(2) - 1), up
%   to linspace's rounding: the frame centre falls at pixel (resolution + 1) / 2, and
%   the spacing is width / (resolution(1) - 1) across but height / (resolution(2) - 1)
%   down, which differ slightly unless resolution(1) == resolution(2). A single column
%   or row lies at the frame centre, real(center) or imag(center) exactly, since pixel 1
%   is then the centre pixel (resolution + 1) / 2; linspace alone would put it on the
%   right or bottom edge, since it returns its end point when asked for one point
%   (B3.7). COMPLEX_AT_PIXEL is the inverse of this grid. Pixel positions here are those
%   of imagesc, pixel k centred at k.
%
% Inputs
%   center            frame centre, complex scalar, complex-plane units, double (a deep
%                     frame, by perturbation, is placed by offsets from its centre, the
%                     same places, PERTURBATION_FRAME)
%   width             frame width, complex-plane units
%   resolution        frame size [width height], pixels
%   computation_mode  'gpu' to build the grid with gpuArray.linspace, so x and y are
%                     gpuArrays; anything else, or omitted, uses linspace
% Outputs
%   x  1-by-resolution(1) real parts of the pixel columns, left to right,
%      complex-plane units
%   y  1-by-resolution(2) imaginary parts of the pixel rows, top to bottom,
%      complex-plane units
%
% See also GENERATE_FRAME, COMPLEX_AT_PIXEL

    if nargin < 4
        computation_mode = 'cpu';
    end

    % get frame boundaries in complex plane:
    height = width * resolution(2) / resolution(1);
    left = real(center) - width / 2;
    right = real(center) + width / 2;
    top = imag(center) + height / 2;
    bottom = imag(center) - height / 2;

    % a single column or row sits at the frame centre, not on linspace's end point:
    if resolution(1) == 1
        left = real(center);
        right = left;
    end
    if resolution(2) == 1
        top = imag(center);
        bottom = top;
    end

    if strcmp(computation_mode, 'gpu')
        x = gpuArray.linspace(left, right, resolution(1));
        y = gpuArray.linspace(top, bottom, resolution(2));
    else
        x = linspace(left, right, resolution(1));
        y = linspace(top, bottom, resolution(2));
    end
end
