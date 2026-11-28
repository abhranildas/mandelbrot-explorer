classdef test_scale_bar_length < mandelbrot_test_case
% TEST_SCALE_BAR_LENGTH  Unit tests for SCALE_BAR_LENGTH, the scale bar's round distance.
%   results = runtests('tests/test_scale_bar_length.m')
%
%   For screen pixels from the whole set's to the deepest zoom's, the distance must be
%   1, 2 or 5 times a power of ten, the longest such whose bar fits, so the bar is more
%   than 2 / 5 of the room and no more than all of it, its length the distance over the
%   pixel; at an exact power of ten the bar takes all the room; and the label must be a
%   plain decimal from 0.001 to 1000 and TeX's m\times10^{k} or 10^{k} beyond.
%   MANDELBROT_GUI's own scale bar is tested by TEST_MANDELBROT_GUI.
%
% See also SCALE_BAR_LENGTH, SHOW_SCALE_BAR, MANDELBROT_GUI, MANDELBROT_TEST_CASE

    methods (Test)
        function distance_is_round_and_fits(test_case)
            for room = [100, 60]
                for units_per_pixel = [5 / 1099, 10 .^ (-1:-0.37:-293), 3.7e-12, 1e-293]
                    [value, pixels] = scale_bar_length(units_per_pixel, room);
                    label = sprintf('%g per pixel, %d pixels of room', units_per_pixel, room);
                    exponent = floor(log10(value) + 1e-9);
                    mantissa = value / 10 ^ exponent;
                    test_case.verifyTrue(any(abs(mantissa - [1, 2, 5]) < 1e-9), ...
                        sprintf('%s: %g is 1, 2 or 5 x 10^k', label, value));
                    test_case.verifyEqual(pixels, value / units_per_pixel, 'RelTol', 1e-9, ...
                        [label, ': the bar is the distance on screen']);
                    test_case.verifyLessThanOrEqual(pixels, room, [label, ': fits']);
                    test_case.verifyGreaterThan(pixels, room / 2.5 - 1e-9, ...
                        [label, ': the longest that fits']);
                end
            end
        end

        function exact_power_of_ten_takes_the_room(test_case)
            for exponent = [-290, -50, -12, 0, 3]
                [value, pixels] = scale_bar_length(10 ^ exponent / 100, 100);
                test_case.verifyEqual(value, 10 ^ exponent, 'RelTol', 1e-12, ...
                    sprintf('10^%d', exponent));
                test_case.verifyEqual(pixels, 100, 'AbsTol', 1e-9, sprintf('10^%d', exponent));
            end
        end

        function labels_are_decimal_or_tex(test_case)
            % {units per pixel at 100 pixels of room, label}
            cases = {
                0.0045, '0.2'
                0.012, '1'
                0.25, '20'
                12, '1000'
                120, '10^{4}'
                3e-6, '2\times10^{-4}'
                0.0025e-3, '2\times10^{-4}'
                1e-5 / 100, '10^{-5}'
                6e-22 / 100, '5\times10^{-22}'
                1e-290 / 1099, '5\times10^{-292}'};
            for row = cases'
                [units_per_pixel, expected] = row{:};
                [~, ~, label] = scale_bar_length(units_per_pixel, 100);
                test_case.verifyEqual(label, expected, sprintf('%g per pixel', units_per_pixel));
            end
        end
    end
end
