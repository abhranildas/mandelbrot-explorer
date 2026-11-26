classdef test_depth_to_rgb < mandelbrot_test_case
% TEST_DEPTH_TO_RGB  Unit tests for DEPTH_TO_RGB, the colormap stretch for movie frames.
%   results = runtests('tests/test_depth_to_rgb.m')
%
%   The smallest depth takes the first colormap row and the largest the last, linearly
%   in between; a frame with no range takes the first row throughout; the image is
%   rows-by-columns-by-3 in the colormap's class.
%
% See also DEPTH_TO_RGB, TEST_GENERATE_FRAME, MANDELBROT_TEST_CASE

    properties (Constant)
        % 5 distinct colours, so every row index is recoverable from its colour
        cmap = [0, 0, 0; 0.25, 0, 0; 0.5, 0.5, 0; 0.75, 0.75, 0.75; 1, 1, 1]
    end

    methods (Test)
        function min_to_first_row_max_to_last(test_case)
            depth_map = [3, 7, 11; 15, 19, 7];
            rgb = depth_to_rgb(depth_map, test_case.cmap);
            test_case.verifyEqual(squeeze(rgb(1, 1, :))', test_case.cmap(1, :));
            test_case.verifyEqual(squeeze(rgb(2, 2, :))', test_case.cmap(end, :));
        end

        function linear_in_between(test_case)
            % 3, 7, 11, 15, 19 span the range in equal quarters, so rows 1 to 5 in order
            depth_map = [3, 7, 11, 15, 19];
            rgb = depth_to_rgb(depth_map, test_case.cmap);
            test_case.verifyEqual(squeeze(rgb(1, :, :)), test_case.cmap);
        end

        function constant_frame_takes_first_row(test_case)
            for depth_map = {repmat(42, 3, 4), nan(3, 4)}
                rgb = depth_to_rgb(depth_map{1}, test_case.cmap);
                expected = repmat(reshape(test_case.cmap(1, :), 1, 1, 3), 3, 4);
                test_case.verifyEqual(rgb, expected);
            end
        end

        function size_and_class(test_case)
            depth_map = reshape(1:12, 3, 4);
            rgb = depth_to_rgb(depth_map, test_case.cmap);
            test_case.verifySize(rgb, [3, 4, 3]);
            test_case.verifyClass(rgb, 'double');
            rgb = depth_to_rgb(single(depth_map), single(test_case.cmap));
            test_case.verifySize(rgb, [3, 4, 3]);
            test_case.verifyClass(rgb, 'single');
        end
    end
end
