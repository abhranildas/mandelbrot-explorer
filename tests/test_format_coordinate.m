classdef test_format_coordinate < mandelbrot_test_case
% TEST_FORMAT_COORDINATE  Tests for FORMAT_COORDINATE, the text of the coordinate boxes.
%   results = runtests('tests/test_format_coordinate.m')
%
%   With a pixel spacing, the text must carry the fewest decimals whose last digit
%   steps by less than the spacing, so that it reads back within half a pixel and
%   neighbouring pixels differ, never more digits than double resolves, and no minus
%   sign on a zero. Without one, it must be '%.17g', which reads back exactly (B2.11).
%   The mp path is not tested, since Advanpix is not installed here.
%
% See also FORMAT_COORDINATE, TEST_EXPLORE_MOUSE_MOVE, MANDELBROT_TEST_CASE

    methods (Test)
        function decimals_follow_the_spacing(test_case)
            % {value, spacing, expected text}
            cases = {-1.98879123, 5 / 1099, '-1.989'; ...
                -1.98879123, 0.01, '-1.989'; ...
                -1.98879123, 0.0099, '-1.989'; ...
                -1.98879123, 0.011, '-1.99'; ...
                0.224304941677271, 1e-9 / 1099, '0.2243049416773'; ...
                -0.840018751752590, 2e-15 / 1099, '-0.8400187517525900'; ...
                1234.567, 3, '1235'; ...
                1234.567, 30, '1235'};
            for k = 1:size(cases, 1)
                [value, spacing, expected] = cases{k, :};
                test_case.verifyEqual(format_coordinate(value, spacing), expected, ...
                    sprintf('%.17g at spacing %g', value, spacing));
            end
        end

        function neighbouring_pixels_differ(test_case)
            for spacing = [5 / 1099, 3 / 59, 1e-9 / 59, 1e-9 / 1099, 0.1, 1]
                values = -0.840018751752590 + (0:20) * spacing;
                texts = arrayfun(@(v) format_coordinate(v, spacing), values, ...
                    'UniformOutput', false);
                label = sprintf('spacing %g', spacing);
                test_case.verifyEqual(numel(unique(texts)), numel(values), label);
                test_case.verifyEqual(str2double(texts), values, 'AbsTol', spacing / 2, label);
            end
        end

        function capped_at_double_precision(test_case)
            % below the pixelation width, the gap between doubles limits the digits;
            % the 2e-15 case above is capped the same way, at 16 decimals
            for value = [-0.840018751752590, 1.5, -1.9999999999999998]
                shown = format_coordinate(value, 1e-30);
                label = sprintf('%.17g, box "%s"', value, shown);
                digits = numel(regexprep(shown, '^-?0*\.?0*|\.', ''));
                test_case.verifyLessThanOrEqual(digits, 17, label);
                test_case.verifyEqual(str2double(shown), value, 'AbsTol', eps(value), label);
            end
        end

        function zero_has_no_minus_sign(test_case)
            test_case.verifyEqual(format_coordinate(-1e-20, 0.02), '0.00');
            test_case.verifyEqual(format_coordinate(-0, 0.02), '0.00');
            test_case.verifyEqual(format_coordinate(-0.004, 0.02), '0.00');
            test_case.verifyEqual(format_coordinate(-0.006, 0.02), '-0.01');
        end

        function full_precision_without_spacing(test_case)
            for value = [-0.840018751752590, 0.224304941677271, 0.1, -2, 1e-300]
                test_case.verifyEqual(format_coordinate(value), sprintf('%.17g', value));
                test_case.verifyEqual(str2double(format_coordinate(value)), value);
            end
            for spacing = {0, -1, Inf, NaN}
                test_case.verifyEqual(format_coordinate(0.1, spacing{1}), ...
                    '0.10000000000000001', sprintf('spacing %g', spacing{1}));
            end
        end
    end
end
