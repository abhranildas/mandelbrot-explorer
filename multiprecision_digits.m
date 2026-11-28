function digits = multiprecision_digits(center, width, resolution)
% MULTIPRECISION_DIGITS  Decimal digits an Advanpix mp frame is computed with.
%   digits = multiprecision_digits(center, width, resolution)
%
%   The one rule for mp.Digits, which GENERATE_FRAME and COMPLEX_AT_PIXEL both set from
%   it before they compute in mp (B3.9), so a frame and the readout over it carry the
%   same precision. Enough significant digits that neighbouring pixel centres stay
%   apart, with margin, at the size of the numbers the iteration works with:
%
%     digits = max(34, ceil(log10(scale / spacing)) + 3)
%
%   spacing is the smaller of the frame's pixel spacings, width / (resolution(1) - 1)
%   across and height / (resolution(2) - 1) down, as FRAME_GRID lays them out, with
%   height = width * resolution(2) / resolution(1) (a frame one pixel wide or tall
%   takes its whole width or height in that direction). scale is the size the
%   arithmetic rounds at: the largest abs(c) in the frame, abs(center) plus half the
%   frame's diagonal, but at least 4, since before a pixel escapes abs(z) is at most 2
%   and z^2 + c is rounded at the size of abs(z)^2. log10(scale / spacing) digits put
%   one rounding unit at the pixel spacing; the 3 guard digits put it at a thousandth
%   of a pixel. Each step's rounding acts, to first order, like moving c by about one
%   rounding unit, and the iteration then stretches that the same way it stretches the
%   distance between neighbouring pixels, so a thousandth of a pixel keeps them apart.
%   34 is the floor: Advanpix's default precision, which it computes in quadruple
%   precision, faster than any other. At 1100 columns the formula passes 34 below a
%   width of about 4.4e-28; the rule it replaced, 34 above 1e-33 and
%   ceil(abs(log10(width))) + 3 below, left one rounding unit at the size of 4 coarser
%   than the pixel spacing from a width of about 1e-30 down.
%
% Inputs
%   center      frame centre, complex scalar, complex-plane units (double, or mp)
%   width       frame width, complex-plane units, positive (double, or mp)
%   resolution  frame size [width height], pixels
% Output
%   digits  significant decimal digits, a positive integer, 34 or more (double)
%
% See also GENERATE_FRAME, COMPLEX_AT_PIXEL, FRAME_GRID, USE_MULTIPRECISION

    center = double(center);
    width = double(width);
    height = width * resolution(2) / resolution(1);
    spacing = min([width, height] ./ max(resolution - 1, 1));
    scale = max(abs(center) + hypot(width, height) / 2, 4);
    digits = max(34, ceil(log10(scale / spacing)) + 3);
end
