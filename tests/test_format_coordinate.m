classdef test_format_coordinate < mandelbrot_test_case
% TEST_FORMAT_COORDINATE  Tests for FORMAT_COORDINATE, the text of the coordinate boxes.
%   results = runtests('tests/test_format_coordinate.m')
%
%   With a pixel spacing, the text must carry the fewest decimals whose last digit
%   steps by less than the spacing, so that it reads back within half a pixel and
%   neighbouring pixels differ, never more digits than double resolves, and no minus
%   sign on a zero. Without one, it must be '%.17g', which reads back exactly (B2.11).
%   In scientific notation the text must keep the same last digit, and be shorter near
%   zero at a deep zoom (B3.11). A coordinate given as decimal text, as a deep frame's
%   is, must be written to the spacing alone, every digit it asks for, and as a double
%   would be where the double holds the digits.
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

        function scientific_keeps_the_last_digit(test_case)
            % the same last digit as the fixed-point text, in scientific notation (B3.11)
            % {value, spacing, expected text}
            cases = {1.2345678e-21, 1e-24, '1.2346e-21'; ...
                -1.2345678e-21, 1e-24, '-1.2346e-21'; ...
                -0.840018751752590, 1e-3, '-8.400e-01'; ...
                9.996, 0.01, '9.996e+00'; ...
                9.9996, 0.01, '1.0000e+01'; ...
                1234.567, 3, '1.235e+03'; ...
                -1e-30, 0.02, '0'};
            for k = 1:size(cases, 1)
                [value, spacing, expected] = cases{k, :};
                test_case.verifyEqual(format_coordinate(value, spacing, 'scientific'), ...
                    expected, sprintf('%.17g at spacing %g', value, spacing));
            end
            test_case.verifyEqual(format_coordinate(0.1, NaN, 'scientific'), ...
                '0.10000000000000001', 'no spacing: in full, whatever the notation');
            test_case.verifyEqual(format_coordinate(0.1, 0.01, 'fixed'), '0.100');
        end

        function scientific_neighbouring_pixels_differ(test_case)
            % near zero at a deep zoom, where the fixed-point text is long (B3.11)
            for spacing = [1e-25 / 59, 1e-25 / 1099, 1e-35]  % above eps(3e-21)
                values = 3e-21 + (-10:10) * spacing;
                texts = arrayfun(@(v) format_coordinate(v, spacing, 'scientific'), ...
                    values, 'UniformOutput', false);
                label = sprintf('spacing %g', spacing);
                test_case.verifyEqual(numel(unique(texts)), numel(values), label);
                test_case.verifyEqual(str2double(texts), values, 'AbsTol', spacing / 2, label);
                fixed = format_coordinate(values(1), spacing);
                test_case.verifyLessThan(numel(texts{1}), numel(fixed), ...
                    [label, ': shorter than "', fixed, '"']);
            end
        end

        function text_follows_the_spacing(test_case)
            % decimal text, a deep frame's coordinate: the decimals follow the spacing,
            % past double's 17 significant digits, rounded from the text
            value = '-0.74364388703715870475219150611477412345';
            % a spacing of 1.7e-32 takes 32 decimals
            shown = format_coordinate(value, 1e-30 / 59);
            test_case.verifyEqual(shown, '-0.74364388703715870475219150611477');
            test_case.verifyEqual(format_coordinate(string(value), 1e-30 / 59), shown, ...
                'a string as a char');
            test_case.verifyEqual(format_coordinate(value, 1e-30 / 59, 'scientific'), ...
                '-7.4364388703715870475219150611477e-01');
            test_case.verifyEqual(format_coordinate(value), value, 'every digit, unspaced');
            % near zero: scientific notation is shorter, with the same last digit
            tiny = '0.0000000000000000000012345678';
            test_case.verifyEqual(format_coordinate(tiny, 1e-24), ...
                '0.0000000000000000000012346');
            test_case.verifyEqual(format_coordinate(tiny, 1e-24, 'scientific'), ...
                '1.2346e-21');
            test_case.verifyEqual(format_coordinate('-0.00000000001', 1e-5, 'scientific'), ...
                '0', 'rounds to zero');
            test_case.verifyEqual(format_coordinate('-0.00000000001', 1e-5), '0.000000', ...
                'no minus sign on a zero');
            % as a double is written, where the double holds the digits
            for value = [-1.98879123, 0.5, 12.3456]
                for spacing = [1, 0.01, 0.0099, 1e-6]
                    for notation = {'fixed', 'scientific'}
                        test_case.verifyEqual(format_coordinate(sprintf('%.8f', value), ...
                            spacing, notation{1}), format_coordinate(value, spacing, ...
                            notation{1}), sprintf('%g at %g, %s', value, spacing, ...
                            notation{1}));
                    end
                end
            end
        end
    end
end
