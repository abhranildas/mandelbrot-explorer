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
%   doubles next to it, so at most 17 significant digits are shown even below the
%   pixelation width of 1e-11 without Advanpix. A result that rounds to zero is shown
%   without a minus sign. Without a spacing, or with one that is not a positive finite
%   number, value is written in full, with 17 significant digits ('%.17g'), which reads
%   back with str2double as the same double; the movie centre boxes use this.
%
%   With notation 'scientific', a double value is written with the same last digit in
%   scientific notation, '%.*e', which is shorter for a value near zero at a fine
%   spacing, whose fixed-point text starts with a run of zeros: at a spacing of 1e-24,
%   1.2345678e-21 is '1.2346e-21' rather than '0.0000000000000000000012346'. A value that
%   rounds to zero there is '0'. EXPLORE_MOUSE_MOVE asks for it only when the
%   fixed-point text does not fit its box (B3.11). 'fixed', the default, is the
%   fixed-point text above; notation has no effect without a spacing.
%
%   An mp value, from the Advanpix Multiprecision Toolbox (which COMPLEX_AT_PIXEL
%   returns below a width of 1e-11 when it is installed), is written with num2str and
%   a count of significant digits, which the mp class overloads, in either notation;
%   its precision then follows the pixel spacing alone, since mp carries more digits
%   than double, and num2str chooses the notation. It is tested with a stand-in mp,
%   not with Advanpix, which is not installed here.
%
% Inputs
%   value     one part of a coordinate, real scalar, complex-plane units (double, or mp)
%   spacing   distance between neighbouring pixels in that direction, complex-plane
%             units; optional
%   notation  'fixed' (default) or 'scientific'; optional
% Output
%   coordinate_text  char row vector
%
% See also EXPLORE_MOUSE_MOVE, MANDELBROT_GUI, COMPLEX_AT_PIXEL

    is_mp = isa(value, 'mp');
    if nargin < 2 || ~(double(spacing) > 0 && isfinite(double(spacing)))
        if is_mp
            coordinate_text = num2str(value, 17);
        else
            coordinate_text = sprintf('%.17g', value);
        end
        return
    end
    scientific = nargin >= 3 && strcmp(notation, 'scientific');

    step = double(spacing);
    if ~is_mp
        step = max(step, eps(value));  % max ignores the NaN of eps(NaN)
    end
    decimals = max(floor(-log10(step)) + 1, 0);

    if ~is_mp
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
