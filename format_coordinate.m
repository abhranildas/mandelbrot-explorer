function coordinate_text = format_coordinate(value, spacing, notation)
% FORMAT_COORDINATE  Text for one part of a complex-plane coordinate, as the GUI shows it.
%   coordinate_text = format_coordinate(value)
%   coordinate_text = format_coordinate(value, spacing)
%   coordinate_text = format_coordinate(value, spacing, notation)
%
%   The one place that decides how a coordinate is written into a box (B2.11). With a
%   pixel spacing, value is written in fixed point with the fewest decimals whose last
%   digit steps by less than one pixel, floor(-log10(spacing)) + 1 of them, and none for
%   a spacing of 1 or more: neighbouring pixels then show different numbers, the text
%   is within half a pixel of value, and no digit is shown that the zoom cannot resolve.
%   For a double value the step is never taken finer than eps(value), the gap between
%   doubles next to it, so at most 17 significant digits are shown, all a double has;
%   a deep frame's coordinates come as text (below), with every digit. A result that
%   rounds to zero is shown without a minus sign. Without a spacing, or with one that is
%   not a positive finite number, value is written in full, with 17 significant digits
%   ('%.17g'), which reads back with str2double as the same double; the movie centre
%   boxes use this.
%
%   With notation 'scientific', a double value is written with the same last digit in
%   scientific notation, '%.*e', which is shorter for a value near zero at a fine
%   spacing, whose fixed-point text starts with a run of zeros: at a spacing of 1e-24,
%   1.2345678e-21 is '1.2346e-21' rather than '0.0000000000000000000012346'. A value that
%   rounds to zero there is '0'. EXPLORE_MOUSE_MOVE asks for it only when the
%   fixed-point text does not fit its box (B3.11). 'fixed', the default, is the
%   fixed-point text above; notation has no effect without a spacing.
%
%   A value given as decimal text, as COMPLEX_AT_PIXEL gives a deep frame's parts
%   (CENTER_PARTS), carries more digits than a double, and is written from those
%   digits with java.math.BigDecimal, rounded half away from zero, as ROUND rounds a
%   double, to the same number of decimals, in either notation; its precision then
%   follows the pixel spacing alone. Scientific notation is written as sprintf's '%.*e'
%   writes a double: one digit, a point, the rest, and an exponent of at least two
%   digits. Without a spacing, text is returned as it is, every digit; the movie centre
%   boxes show it so.
%
% Inputs
%   value     one part of a coordinate, complex-plane units: a real double scalar, or
%             decimal text, char or string, for more digits than double
%   spacing   distance between neighbouring pixels in that direction, complex-plane
%             units; optional
%   notation  'fixed' (default) or 'scientific'; optional
% Output
%   coordinate_text  char row vector
%
% See also EXPLORE_MOUSE_MOVE, MANDELBROT_GUI, COMPLEX_AT_PIXEL

    is_text = ischar(value) || isstring(value);
    if nargin < 2 || ~(spacing > 0 && isfinite(spacing))
        if is_text
            coordinate_text = char(value);
        else
            coordinate_text = sprintf('%.17g', value);
        end
        return
    end
    scientific = nargin >= 3 && strcmp(notation, 'scientific');

    step = spacing;
    if ~is_text
        step = max(step, eps(value));  % max ignores the NaN of eps(NaN)
    end
    decimals = max(floor(-log10(step)) + 1, 0);

    if is_text
        coordinate_text = text_coordinate(char(value), decimals, scientific);
        return
    end
    rounded = round(value, decimals);
    if rounded == 0
        value = 0;  % not -0, which sprintf writes with a minus sign
    end
    if ~scientific
        coordinate_text = sprintf('%.*f', decimals, value);
    elseif rounded == 0
        coordinate_text = '0';
    else
        % the same last digit, from the rounded value, so that 9.9996 at a spacing
        % of 0.01 is 1.0000e+01, as its fixed-point text is 10.000
        significant = max(decimals + floor(log10(abs(rounded))) + 1, 1);
        coordinate_text = sprintf('%.*e', significant - 1, rounded);
    end
end

function coordinate_text = text_coordinate(value, decimals, scientific)
% TEXT_COORDINATE  Decimal text rounded to decimals places, in fixed or scientific notation.
%   As the double branch writes a double: the same rounding to decimals places, half
%   away from zero, and in scientific notation the same last digit, every digit of the rounded
%   value; one that rounds to zero is '0' in scientific notation and has no minus sign.
    rounded = java.math.BigDecimal(value).setScale(decimals, ...
        java.math.RoundingMode.HALF_UP);
    if ~scientific
        coordinate_text = char(rounded.toPlainString());
        return
    end
    if rounded.signum() == 0
        coordinate_text = '0';
        return
    end
    digits = char(rounded.unscaledValue().abs().toString());
    exponent = numel(digits) - decimals - 1;
    mantissa = digits(1);
    if numel(digits) > 1
        mantissa = [mantissa, '.', digits(2:end)];
    end
    if rounded.signum() < 0
        mantissa = ['-', mantissa];
    end
    coordinate_text = sprintf('%se%+03d', mantissa, exponent);
end
