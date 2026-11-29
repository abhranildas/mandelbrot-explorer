classdef test_zoom_about_pixel < mandelbrot_test_case
% TEST_ZOOM_ABOUT_PIXEL  Unit tests for ZOOM_ABOUT_PIXEL, the scroll wheel's zoom about a point.
%   results = runtests('tests/test_zoom_about_pixel.m')
%
%   The point under the pixel, COMPLEX_AT_PIXEL's, must be the same before and after the
%   zoom, in and out, to a hundredth of the new frame's pixel or better: in double on
%   shallow frames, and to every digit on deep ones, compared exactly in
%   java.math.BigDecimal, less the ten-thousandth of a pixel COMPLEX_AT_PIXEL rounds a
%   deep point to. The centre pixel's point is the centre, unchanged. The new
%   centre is text while the new frame is deep and a double otherwise: a deep text
%   centre zoomed out to a shallow frame becomes a double, and a double one zoomed into
%   a deep frame becomes text, with the digits that frame needs.
%
% See also ZOOM_ABOUT_PIXEL, COMPLEX_AT_PIXEL, USE_PERTURBATION, MANDELBROT_TEST_CASE

    methods (Test)
        function shallow_point_stays_put(test_case)
            center = -0.75 + 0.1i;
            resolution = [1100, 600];
            for factor = [0.1, 0.5, 2, 10, 1e-3]
                for pixel = {[1, 1], [330.25, 240.5], [1100, 600], [700, 17]}
                    new_center = zoom_about_pixel(pixel{1}, center, 0.5, resolution, ...
                        factor);
                    test_case.verifyClass(new_center, 'double');
                    before = complex_at_pixel(pixel{1}, center, 0.5, resolution);
                    after = complex_at_pixel(pixel{1}, new_center, 0.5 * factor, ...
                        resolution);
                    spacing = frame_spacing(0.5 * factor, resolution);
                    test_case.verifyLessThan(abs(after - before), 0.01 * spacing, ...
                        sprintf('factor %g, pixel %s', factor, mat2str(pixel{1})));
                end
            end
        end

        function centre_pixel_keeps_the_centre(test_case)
            center = -0.75 + 0.1i;
            test_case.verifyEqual(zoom_about_pixel([550.5, 300.5], center, 0.5, ...
                [1100, 600], 0.1), center);
        end

        function deep_point_stays_put_to_every_digit(test_case)
            center = ["-0.743643887037158704752191506114774", ...
                "0.131825904205311970493132056385139"];
            resolution = [300, 200];
            for factor = [0.1, 1e-3, 10]
                width = 1e-20;
                new_center = zoom_about_pixel([71.3, 150.8], center, width, resolution, ...
                    factor);
                test_case.verifyClass(new_center, 'string', sprintf('factor %g', factor));
                before = complex_at_pixel([71.3, 150.8], center, width, resolution);
                after = complex_at_pixel([71.3, 150.8], new_center, width * factor, ...
                    resolution);
                % to a hundredth of the new pixel, and the ten-thousandth of a pixel
                % that COMPLEX_AT_PIXEL rounds each point to in its own frame
                tolerance = 0.01 * frame_spacing(width * factor, resolution) + ...
                    1e-4 * frame_spacing(width, resolution);
                test_case.verifyLessThan(decimal_distance(before, after), tolerance, ...
                    sprintf('factor %g', factor));
            end
        end

        function text_only_while_the_new_frame_is_deep(test_case)
            center = ["-0.743643887037158704752191506114774", ...
                "0.131825904205311970493132056385139"];
            shallow = zoom_about_pixel([10, 10], center, 1e-9, [300, 200], 100);
            test_case.verifyClass(shallow, 'double', 'zoomed out of the deep frames');
            double_center = -0.743643887037159 + 0.131825904205312i;
            resolution = [300, 200];
            deep = zoom_about_pixel([10, 190], double_center, 1e-8, resolution, 1e-6);
            test_case.verifyClass(deep, 'string', 'zoomed into the deep frames');
            % the point before, exactly: the double centre plus the pixel's offset, a
            % double, which COMPLEX_AT_PIXEL gives exactly about a centre of 0
            offset = complex_at_pixel([10, 190], 0, 1e-8, resolution);
            before = [exact_sum(real(double_center), real(offset)), ...
                exact_sum(imag(double_center), imag(offset))];
            after = complex_at_pixel([10, 190], deep, 1e-14, resolution);
            test_case.verifyLessThan(decimal_distance(before, after), ...
                0.01 * frame_spacing(1e-14, resolution), 'the point kept');
        end
    end
end

function distance = decimal_distance(a, b)
% DECIMAL_DISTANCE  The larger of the two parts' differences of a and b, 1-by-2 decimal
%   texts, worked out exactly in java.math.BigDecimal and returned as a double.
    distance = 0;
    for k = 1:2
        difference = java.math.BigDecimal(char(a(k))).subtract( ...
            java.math.BigDecimal(char(b(k))));
        distance = max(distance, abs(difference.doubleValue()));
    end
end

function text = exact_sum(a, b)
% EXACT_SUM  a + b, two doubles, exactly, as decimal text.
    total = java.math.BigDecimal(a).add(java.math.BigDecimal(b));
    text = string(total.toPlainString());
end
