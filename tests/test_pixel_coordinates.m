classdef test_pixel_coordinates < mandelbrot_test_case
% TEST_PIXEL_COORDINATES  Unit tests for COMPLEX_AT_PIXEL, the pixel -> complex conversion.
%   results = runtests('tests/test_pixel_coordinates.m')
%
%   COMPLEX_AT_PIXEL must invert FRAME_GRID: at every grid point it returns that point,
%   to within a few rounding steps, and at the centre pixel of an odd-sized frame it
%   returns the frame centre exactly (B1.3). A frame one pixel wide or tall maps every
%   position in that direction to its one grid point, the frame centre (B3.7). It takes
%   exactly two elements, [x y]; a whole 2-by-3 CurrentPoint matrix, or any other count,
%   is an error (B2.22).
%   Below a width of 1e-11 without Advanpix mp, it stays double and warns once per
%   session. With mp, played by MANDELBROT_TEST_CASE's stand-in, its result is mp there,
%   and the caller's centre keeps its class (B3.1). Until O2.2 these tests also covered
%   PIXEL_TO_COMPLEX, a wrapper that read the frame from globals; the callbacks now call
%   COMPLEX_AT_PIXEL with the window's state, and the wrapper is gone.
%
% See also COMPLEX_AT_PIXEL, FRAME_GRID, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          MANDELBROT_TEST_CASE

    properties (TestParameter)
        % {center, width, resolution}, all above the 1e-11 multiprecision threshold
        frame = struct( ...
            'whole_set', {{-0.5, 3, [60, 40]}}, ...
            'deep', {{-0.840018751752592 + 0.224304941677260i, 1e-6, [40, 30]}}, ...
            'tall', {{0.3 - 0.2i, 0.123456789, [33, 57]}})
        % {center, width, resolution}, odd in both directions, so one pixel is the centre
        odd_frame = struct( ...
            'small', {{-1.25, 0.5, [7, 5]}}, ...
            'tall', {{0.3 - 0.2i, 0.123456789, [33, 57]}}, ...
            'wide', {{-0.743643887037151 + 0.131825904205330i, 2e-9, [1101, 601]}})
        % {center, width, resolution}, one pixel wide or tall
        thin_frame = struct( ...
            'one_column', {{-0.5 + 0.25i, 3, [1, 5]}}, ...
            'one_row', {{-0.5 + 0.25i, 3, [7, 1]}})
    end

    methods (Test)
        function core_inverts_frame_grid(test_case, frame)
            [center, width, resolution] = frame{:};
            [x, y] = frame_grid(center, width, resolution);
            % a few rounding steps at the size of the coordinates, not of the spacing
            tolerance = 8 * eps(abs(center) + width);
            for col = [1, 2, round(resolution(1) / 2), resolution(1)]
                for row = [1, 2, round(resolution(2) / 2), resolution(2)]
                    test_case.verifyEqual( ...
                        complex_at_pixel([col, row], center, width, resolution), ...
                        complex(x(col), y(row)), 'AbsTol', tolerance, ...
                        sprintf('column %d, row %d', col, row));
                end
            end
        end

        function centre_pixel_is_frame_centre(test_case, odd_frame)
            % a click on the middle pixel of an odd-sized frame recentres on the same point
            [center, width, resolution] = odd_frame{:};
            z = complex_at_pixel((resolution + 1) / 2, center, width, resolution);
            test_case.verifyEqual(real(z), real(center));
            test_case.verifyEqual(imag(z), imag(center));
        end

        function only_two_elements_are_taken(test_case, frame)
            % a whole CurrentPoint matrix, or any other count, is an error, not x read
            % twice (B2.22)
            [center, width, resolution] = frame{:};
            current_point = [10.25, 3.5, 1; 10.25, 3.5, -1];  % the axes' 2-by-3 shape
            for bad = {current_point, current_point(:, 1:2), 7, [], [1, 2, 3]}
                test_case.verifyError( ...
                    @() complex_at_pixel(bad{1}, center, width, resolution), ...
                    'complex_at_pixel:not_two_elements', mat2str(bad{1}));
            end
            % CurrentPoint(1, 1:2) is the pointer: its y sets the imaginary part
            z = complex_at_pixel(current_point(1, 1:2), center, width, resolution);
            z_lower = complex_at_pixel(current_point(1, 1:2) + [0, 1], center, width, ...
                resolution);
            test_case.verifyLessThan(imag(z_lower), imag(z), 'one pixel down, lower');
            test_case.verifyEqual(real(z_lower), real(z), 'one pixel down, same real');
        end

        function deep_zoom_without_advanpix(test_case)
            % Below a width of 1e-11 without Advanpix mp, the result stays double, with
            % one warning per session.
            test_case.assumeTrue(isempty(which('mp')), ...
                'Advanpix mp is installed, so the fallback cannot be exercised.');
            clear('use_multiprecision');  % reset its once-per-session warning
            test_case.addTeardown(@clear, 'use_multiprecision');
            center = -0.743643887037151 + 0.131825904205330i;
            width = 1e-13;
            resolution = [7, 5];
            z = test_case.verifyWarning( ...
                @() complex_at_pixel((resolution + 1) / 2, center, width, resolution), ...
                'use_multiprecision:no_advanpix');
            test_case.verifyClass(z, 'double');
            test_case.verifyEqual(z, center);
            [x, y] = frame_grid(center, width, resolution);
            z_corner = test_case.verifyWarningFree( ...
                @() complex_at_pixel(resolution, center, width, resolution));
            test_case.verifyClass(z_corner, 'double');
            test_case.verifyEqual(z_corner, complex(x(end), y(end)), ...
                'AbsTol', 8 * eps(abs(center) + width));
        end

        function mp_below_threshold_leaves_center_alone(test_case)
            % With mp installed (a stand-in here), the result is mp below a width of
            % 1e-11, from a centre converted locally: the caller's center keeps its class
            % and value (B3.1).
            use_stand_in_mp(test_case);
            center = -0.743643887037151 + 0.131825904205330i;
            width = 1e-13;
            resolution = [7, 5];
            for pixel = {[1, 1], [3, 4], (resolution + 1) / 2, resolution}
                z = complex_at_pixel(pixel{1}, center, width, resolution);
                label = sprintf('pixel [%g %g]', pixel{1});
                test_case.verifyClass(z, 'mp', label);
                test_case.verifyClass(center, 'double', label);
            end
            z = complex_at_pixel((resolution + 1) / 2, center, width, resolution);
            test_case.verifyEqual(double(z), center, 'the centre pixel');
        end

        function thin_frame_maps_to_its_grid(test_case, thin_frame)
            % a single column or row has no spacing: every position maps to its grid point
            [center, width, resolution] = thin_frame{:};
            [x, y] = frame_grid(center, width, resolution);
            tolerance = 8 * eps(abs(center) + width);
            for col = unique([1, resolution(1)])
                for row = unique([1, resolution(2)])
                    z = complex_at_pixel([col, row], center, width, resolution);
                    test_case.verifyEqual(z, complex(x(col), y(row)), 'AbsTol', tolerance, ...
                        sprintf('column %d, row %d', col, row));
                    test_case.verifyTrue(isfinite(z));
                    % the one column or row is the frame centre, exactly (B3.7)
                    if resolution(1) == 1
                        test_case.verifyEqual(real(z), real(center), 'one column');
                    end
                    if resolution(2) == 1
                        test_case.verifyEqual(imag(z), imag(center), 'one row');
                    end
                end
            end
            % positions off the grid in the thin direction land on the same point
            thin = resolution == 1;
            for shift = [-0.4, 0.4, 3]
                position = [1, 1];
                position(thin) = 1 + shift;
                z_on = complex_at_pixel([1, 1], center, width, resolution);
                z_off = complex_at_pixel(position, center, width, resolution);
                test_case.verifyEqual(z_off, z_on, sprintf('shift %g', shift));
            end
        end
    end
end
