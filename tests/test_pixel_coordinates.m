classdef test_pixel_coordinates < mandelbrot_test_case
% TEST_PIXEL_COORDINATES  Unit tests for COMPLEX_AT_PIXEL and its wrapper PIXEL_TO_COMPLEX.
%   results = runtests('tests/test_pixel_coordinates.m')
%
%   The wrapper must give exactly what the pure core gives for the frame held in the
%   globals center, width and resolution. Each test that sets those globals restores
%   their previous values when it ends. That the core inverts FRAME_GRID at its grid
%   points is pending B1.3, the half-pixel offset.
%
% See also COMPLEX_AT_PIXEL, PIXEL_TO_COMPLEX, FRAME_GRID, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % {center, width, resolution}, all above the 1e-11 multiprecision threshold
        frame = struct( ...
            'whole_set', {{-0.5, 3, [60, 40]}}, ...
            'deep', {{-0.840018751752592 + 0.224304941677260i, 1e-6, [40, 30]}}, ...
            'tall', {{0.3 - 0.2i, 0.123456789, [33, 57]}})
    end

    methods (Test)
        function wrapper_matches_core(test_case, frame)
            [center, width, resolution] = frame{:};
            set_frame_globals(test_case, center, width, resolution);
            pixels = [1, 1; resolution; resolution / 2; (resolution + 1) / 2; ...
                10.25, 3.5; -4, 7; resolution + 3];
            for k = 1:size(pixels, 1)
                test_case.verifyEqual(pixel_to_complex(pixels(k, :)), ...
                    complex_at_pixel(pixels(k, :), center, width, resolution), ...
                    sprintf('pixel [%g %g]', pixels(k, :)));
            end
        end

        function wrapper_leaves_globals_alone(test_case, frame)
            % above a width of 1e-11 nothing global is written (B3.1 is below it)
            [center, width, resolution] = frame{:};
            set_frame_globals(test_case, center, width, resolution);
            pixel_to_complex([3, 4]);
            [center_now, width_now, resolution_now] = get_frame_globals();
            test_case.verifyEqual(center_now, center);
            test_case.verifyEqual(width_now, width);
            test_case.verifyEqual(resolution_now, resolution);
        end

        function core_inverts_frame_grid(test_case, frame)
            pending_bug(test_case, 'B1.3', ...
                'complex_at_pixel at pixel (k, j) is the frame_grid point of column k, row j');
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
    end
end

function set_frame_globals(test_case, center_value, width_value, resolution_value)
% SET_FRAME_GLOBALS  Set the frame globals PIXEL_TO_COMPLEX reads, restoring them at teardown.
    global center width resolution
    test_case.addTeardown(@restore_frame_globals, {center, width, resolution});
    center = center_value;
    width = width_value;
    resolution = resolution_value;
end

function [center_value, width_value, resolution_value] = get_frame_globals()
% GET_FRAME_GLOBALS  Current values of the frame globals PIXEL_TO_COMPLEX reads.
    global center width resolution
    center_value = center;
    width_value = width;
    resolution_value = resolution;
end

function restore_frame_globals(old_values)
% RESTORE_FRAME_GLOBALS  Put back the frame globals saved by SET_FRAME_GLOBALS.
    global center width resolution
    [center, width, resolution] = old_values{:};
end
