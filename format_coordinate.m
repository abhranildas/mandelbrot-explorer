function coordinate_text = format_coordinate(value, spacing)
% FORMAT_COORDINATE  Text for one part of a complex-plane coordinate, as the GUI shows it.
%   coordinate_text = format_coordinate(value)
%   coordinate_text = format_coordinate(value, spacing)
%
%   The one place that decides how a coordinate is written into a box (B2.11). With a
%   pixel spacing, value is written in fixed point with the fewest decimals whose last
%   digit steps by less than one pixel, floor(-log10(spacing)) + 1 of them, and none for
%   a spacing of 1 or more: neighbouring pixels then show different numbers, the text
%   is within half a pixel of value, and no digit is shown that the zoom cannot resolve.
%   For a double value the step is never taken finer than eps(value), the gap between
%   doubles next to it, so at most 17 significant digits are shown even below the
%   pixelation width of 1e-11 without Advanpix. A result that rounds to zero is shown
%   without a minus sign. Without a spacing, or with one that is not a positive finite
%   number, value is written in full, with 17 significant digits ('%.17g'), which reads
%   back with str2double as the same double; the movie centre boxes use this.
%
%   A value that is not a double, such as an mp number from the Advanpix Multiprecision
%   Toolbox (which COMPLEX_AT_PIXEL returns below a width of 1e-11 when it is
%   installed), is written with num2str and a count of significant digits, which the
%   mp class overloads; its precision then follows the pixel spacing alone, since mp
%   carries more digits than double. This path has not been run, as mp is not installed
%   here.
%
% Inputs
%   value    one part of a coordinate, real scalar, complex-plane units (double, or mp)
%   spacing  distance between neighbouring pixels in that direction, complex-plane
%            units; optional
% Output
%   coordinate_text  char row vector
%
% See also EXPLORE_MOUSE_MOVE, MANDELBROT_GUI, COMPLEX_AT_PIXEL

    if nargin < 2 || ~(double(spacing) > 0 && isfinite(double(spacing)))
        if isa(value, 'double')
            coordinate_text = sprintf('%.17g', value);
        else
            coordinate_text = num2str(value, 17);
        end
        return
    end

    step = double(spacing);
    if isa(value, 'double')
        step = max(step, eps(value));  % max ignores the NaN of eps(NaN)
    end
    decimals = max(floor(-log10(step)) + 1, 0);

    if isa(value, 'double')
        if round(value, decimals) == 0
            value = 0;  % not -0, which sprintf writes with a minus sign
        end
        coordinate_text = sprintf('%.*f', decimals, value);
    else
        magnitude = abs(double(value));
        if magnitude > 0
            significant = max(decimals + floor(log10(magnitude)) + 1, 1);
        else
            significant = 1;
        end
        coordinate_text = num2str(value, significant);
    end
end
