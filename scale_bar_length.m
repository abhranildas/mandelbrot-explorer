function [value, pixels, label] = scale_bar_length(units_per_pixel, max_pixels)
% SCALE_BAR_LENGTH  The scale bar's round length: 1, 2 or 5 x 10^k, as long as fits.
%   [value, pixels, label] = scale_bar_length(units_per_pixel, max_pixels)
%
%   The largest distance in the complex plane of the form 1, 2 or 5 times a power of
%   ten whose bar, at units_per_pixel complex-plane units to a screen pixel, is no
%   longer than max_pixels. The steps 1, 2, 5, 10 are at most 2.5 apart, so the bar is
%   always more than max_pixels / 2.5 long: 40 to 100 pixels for max_pixels 100. Works
%   from the whole set down to the deepest zoom, a frame 1e-290 wide, whose screen
%   pixel is about 1e-293, since only the exponent and the leading digit are formed.
%   The label is TeX for a text object (SHOW_SCALE_BAR): a plain decimal from 0.001 to
%   1000, such as '0.5' or '20', and otherwise the mantissa times a power of ten, such
%   as '2\times10^{-12}', or '10^{-50}' for a mantissa of 1.
%
% Inputs
%   units_per_pixel  complex-plane units per screen pixel: a finite positive scalar
%   max_pixels       the longest the bar may be, screen pixels: a positive scalar
% Output
%   value            the bar's length, complex-plane units: 1, 2 or 5 times 10^k
%   pixels           the bar's length, screen pixels: value / units_per_pixel, in
%                    (max_pixels / 2.5, max_pixels]
%   label            value as TeX text, char
%
% See also SHOW_SCALE_BAR, MANDELBROT_GUI

    longest = units_per_pixel * max_pixels;  % the longest bar, complex-plane units
    exponent = floor(log10(longest));
    leading = longest / 10 ^ exponent;  % in [1, 10), up to rounding
    mantissas = [1, 2, 5, 10];
    mantissa = mantissas(find(mantissas <= leading * (1 + 1e-12), 1, 'last'));
    if isempty(mantissa)  % leading just under 1, by rounding
        exponent = exponent - 1;
        mantissa = 5;
    elseif mantissa == 10
        exponent = exponent + 1;
        mantissa = 1;
    end
    value = mantissa * 10 ^ exponent;
    pixels = min(value / units_per_pixel, max_pixels);
    if exponent >= -3 && exponent <= 3
        label = sprintf('%g', value);
    elseif mantissa == 1
        label = sprintf('10^{%d}', exponent);
    else
        label = sprintf('%d\\times10^{%d}', mantissa, exponent);
    end
end
