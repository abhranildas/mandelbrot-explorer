classdef test_frame_grid < mandelbrot_test_case
% TEST_FRAME_GRID  Unit tests for FRAME_GRID, the one definition of a frame's pixel grid.
%   results = runtests('tests/test_frame_grid.m')
%
%   Size, orientation (column 1 at the left, row 1 at the top), endpoints, spacing,
%   and equality of the CPU and GPU grids. The row endpoints pin the frame height to
%   width * resolution(2) / resolution(1); one way of fixing B1.3, making the pixels
%   square, would change that deliberately, and these expectations with it.
%
% See also FRAME_GRID, TEST_PIXEL_COORDINATES, TEST_GENERATE_FRAME, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % {center, width, resolution}, including non-square and deep frames
        frame = struct( ...
            'whole_set', {{-0.5, 3, [60, 40]}}, ...
            'square', {{-0.75 + 0.1i, 0.05, [48, 48]}}, ...
            'deep', {{-0.840018751752592 + 0.224304941677260i, 1e-6, [40, 30]}}, ...
            'tall', {{0.3 - 0.2i, 0.123456789, [17, 91]}}, ...
            'odd', {{-1.25, 0.5, [7, 5]}})
    end

    methods (Test)
        function size_and_class(test_case, frame)
            [center, width, resolution] = frame{:};
            [x, y] = frame_grid(center, width, resolution);
            test_case.verifySize(x, [1, resolution(1)]);
            test_case.verifySize(y, [1, resolution(2)]);
            test_case.verifyClass(x, 'double');
            test_case.verifyClass(y, 'double');
        end

        function orientation(test_case, frame)
            % columns run left to right, rows top to bottom (imagesc's row 1 at the top)
            [center, width, resolution] = frame{:};
            [x, y] = frame_grid(center, width, resolution);
            test_case.verifyTrue(all(diff(x) > 0), 'columns should increase in real part');
            test_case.verifyTrue(all(diff(y) < 0), 'rows should decrease in imaginary part');
        end

        function endpoints_on_frame_edges(test_case, frame)
            [center, width, resolution] = frame{:};
            height = width * resolution(2) / resolution(1);
            [x, y] = frame_grid(center, width, resolution);
            test_case.verifyEqual([x(1), x(end)], real(center) + [-1, 1] * width / 2);
            test_case.verifyEqual([y(1), y(end)], imag(center) + [1, -1] * height / 2);
        end

        function even_spacing(test_case, frame)
            [center, width, resolution] = frame{:};
            height = width * resolution(2) / resolution(1);
            [x, y] = frame_grid(center, width, resolution);
            % a few rounding steps at the size of the coordinates, not of the spacing
            tolerance = 8 * eps(abs(center) + width);
            test_case.verifyEqual(diff(x), repmat(width / (resolution(1) - 1), ...
                1, resolution(1) - 1), 'AbsTol', tolerance);
            test_case.verifyEqual(diff(y), repmat(-height / (resolution(2) - 1), ...
                1, resolution(2) - 1), 'AbsTol', tolerance);
        end

        function mode_other_than_gpu_uses_cpu(test_case)
            [x, y] = frame_grid(-0.5, 3, [6, 4]);
            [x_cpu, y_cpu] = frame_grid(-0.5, 3, [6, 4], 'cpu');
            test_case.verifyEqual(x_cpu, x);
            test_case.verifyEqual(y_cpu, y);
        end

        function gpu_matches_cpu(test_case, frame)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [center, width, resolution] = frame{:};
            [x, y] = frame_grid(center, width, resolution);
            [x_gpu, y_gpu] = frame_grid(center, width, resolution, 'gpu');
            test_case.verifyClass(x_gpu, 'gpuArray');
            test_case.verifyClass(y_gpu, 'gpuArray');
            test_case.verifyEqual(gather(x_gpu), x);
            test_case.verifyEqual(gather(y_gpu), y);
        end
    end
end
