classdef test_multiprecision_digits < mandelbrot_test_case
% TEST_MULTIPRECISION_DIGITS  Unit tests for MULTIPRECISION_DIGITS and where it is used.
%   results = runtests('tests/test_multiprecision_digits.m')
%
%   Checks the rule's values at the GUI's 1100-by-600 frame, its floor of 34, and that
%   over frames of many shapes, sizes and centres one rounding unit at the size the
%   iteration rounds at is a thousandth of a pixel or less (B3.9). With a stand-in mp,
%   whose Digits remembers the precision last set, it checks that GENERATE_FRAME and
%   COMPLEX_AT_PIXEL both set mp.Digits to the rule's value for the frame they are
%   given, and leave it alone above 1e-11. Needs no Advanpix; the stand-in tests are
%   filtered when Advanpix is installed, since the stand-in would shadow it.
%
% See also MULTIPRECISION_DIGITS, GENERATE_FRAME, COMPLEX_AT_PIXEL, MANDELBROT_TEST_CASE

    properties (Constant)
        % seahorse valley, as in TEST_PIXEL_COORDINATES
        center = -0.743643887037151 + 0.131825904205330i
    end

    methods (Test)
        function values_at_the_gui_frame(test_case)
            % 34 down to about 4.4e-28 wide, then one more digit for each tenfold zoom
            widths = [1e-3, 1e-12, 1e-27, 3e-28, 1e-28, 1e-31, 1e-33, 1e-40, 1e-60];
            expected = [34, 34, 34, 35, 35, 38, 40, 47, 67];
            for k = 1:numel(widths)
                test_case.verifyEqual(multiprecision_digits(test_case.center, widths(k), ...
                    [1100, 600]), expected(k), sprintf('width %g', widths(k)));
            end
        end

        function rounding_unit_is_a_thousandth_of_a_pixel(test_case)
            frame_centers = [0, test_case.center, -1.9999, 0.3 - 0.5i, 10 + 10i];
            resolutions = {[1100, 600], [600, 1100], [12, 8], [1, 5], [5, 1], [3840, 2160]};
            for frame_center = frame_centers
                for k = 1:numel(resolutions)
                    resolution = resolutions{k};
                    for width = 10.^(-12:-7:-110)
                        digits = multiprecision_digits(frame_center, width, resolution);
                        height = width * resolution(2) / resolution(1);
                        spacing = min([width, height] ./ max(resolution - 1, 1));
                        scale = max(abs(frame_center) + hypot(width, height) / 2, 4);
                        label = sprintf('centre %s, width %g, resolution %s', ...
                            num2str(frame_center), width, mat2str(resolution));
                        test_case.verifyGreaterThanOrEqual(digits, 34, label);
                        test_case.verifyEqual(digits, round(digits), label);
                        % in logs, as 10^-digits underflows for the deepest frames
                        test_case.verifyLessThanOrEqual(log10(scale) - digits, ...
                            log10(spacing) - 3, label);
                        if digits > 34  % above the floor, no more digits than that
                            test_case.verifyGreaterThan(log10(scale) - digits, ...
                                log10(spacing) - 4, [label, ': no more than needed']);
                        end
                    end
                end
            end
        end

        function takes_mp_center_and_width(test_case)
            use_stand_in_mp(test_case);
            test_case.verifyEqual(multiprecision_digits(mp(test_case.center), mp(1e-40), ...
                [1100, 600]), 47);
        end

        function generate_frame_sets_digits(test_case)
            use_stand_in_mp(test_case);
            for width = [1e-31, 1e-40]
                mp.Digits(20);
                generate_frame(width, test_case.center, [12, 8], 20, false, 'cpu', [], 300);
                test_case.verifyEqual(mp.Digits(), ...
                    multiprecision_digits(test_case.center, width, [12, 8]), ...
                    sprintf('width %g', width));
            end
            mp.Digits(20);
            generate_frame(1e-6, test_case.center, [12, 8], 20, false, 'cpu', [], 300);
            test_case.verifyEqual(mp.Digits(), 20, 'above 1e-11, left alone');
        end

        function complex_at_pixel_sets_digits(test_case)
            use_stand_in_mp(test_case);
            for width = [1e-31, 1e-40]
                mp.Digits(80);
                point = complex_at_pixel([3, 4], test_case.center, width, [12, 8]);
                test_case.verifyClass(point, 'mp');
                test_case.verifyEqual(mp.Digits(), ...
                    multiprecision_digits(test_case.center, width, [12, 8]), ...
                    sprintf('width %g', width));
            end
            mp.Digits(80);
            complex_at_pixel([3, 4], test_case.center, 1e-6, [12, 8]);
            test_case.verifyEqual(mp.Digits(), 80, 'above 1e-11, left alone');
        end
    end
end
