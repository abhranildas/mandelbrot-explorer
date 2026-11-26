classdef test_depth_to_rgb < mandelbrot_test_case
% TEST_DEPTH_TO_RGB  Unit tests for DEPTH_TO_RGB, the colormap stretch for movie frames.
%   results = runtests('tests/test_depth_to_rgb.m')
%
%   The smallest depth takes the first colormap row and the largest the last, linearly
%   in between; escapes with no range take the first row; NaN (interior) pixels take the
%   interior colour, black by default, and do not count towards the range; on a real
%   frame coloured with hot through ESCAPE_COLORMAP, as the app colours it, the interior
%   and the shallowest escapes differ; the image is rows-by-columns-by-3 in the
%   colormap's class. How many rows the app's colormap has is tested in
%   TEST_COLOUR_SCALE, and its colours in TEST_ESCAPE_COLORMAP.
%
% See also DEPTH_TO_RGB, TEST_COLOUR_SCALE, TEST_ESCAPE_COLORMAP, TEST_GENERATE_FRAME,
%          MANDELBROT_TEST_CASE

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
            rgb = depth_to_rgb(repmat(42, 3, 4), test_case.cmap);
            expected = repmat(reshape(test_case.cmap(1, :), 1, 1, 3), 3, 4);
            test_case.verifyEqual(rgb, expected);
        end

        function nan_takes_interior_colour(test_case)
            % the escapes 3 to 19 span the colormap as if the NaNs were not there
            depth_map = [3, NaN, 11; 15, 19, NaN];
            rgb = depth_to_rgb(depth_map, test_case.cmap);
            test_case.verifyEqual(squeeze(rgb(1, 2, :))', [0, 0, 0]);
            test_case.verifyEqual(squeeze(rgb(2, 3, :))', [0, 0, 0]);
            test_case.verifyEqual(squeeze(rgb(1, 1, :))', test_case.cmap(1, :));
            test_case.verifyEqual(squeeze(rgb(1, 3, :))', test_case.cmap(3, :));
            test_case.verifyEqual(squeeze(rgb(2, 2, :))', test_case.cmap(end, :));
            blue = [0, 0, 1];
            rgb_blue = depth_to_rgb(depth_map, test_case.cmap, blue);
            test_case.verifyEqual(squeeze(rgb_blue(1, 2, :))', blue);
            escaped = repmat(~isnan(depth_map), 1, 1, 3);
            test_case.verifyEqual(rgb_blue(escaped), rgb(escaped));
        end

        function all_nan_frame_takes_interior_colour(test_case)
            rgb = depth_to_rgb(nan(3, 4), test_case.cmap);
            test_case.verifyEqual(rgb, zeros(3, 4, 3));
            rgb = depth_to_rgb(nan(3, 4), test_case.cmap, [0, 0, 1]);
            test_case.verifyEqual(rgb, repmat(reshape([0, 0, 1], 1, 1, 3), 3, 4));
        end

        function constant_escapes_take_first_row_beside_interior(test_case)
            rgb = depth_to_rgb([42, NaN; 42, 42], test_case.cmap, [0, 0, 1]);
            test_case.verifyEqual(squeeze(rgb(1, 1, :))', test_case.cmap(1, :));
            test_case.verifyEqual(squeeze(rgb(1, 2, :))', [0, 0, 1]);
        end

        function interior_differs_from_shallowest_escape(test_case)
            % A real frame with interior pixels (c = -1 and c = 0, row 3, columns 3 and
            % 5), coloured as the app colours it: hot through escape_colormap, n rows from
            % colour_scale.
            depth_map = generate_frame(3, -0.5, [7, 5], 50, false, 'cpu');
            interior = isnan(depth_map);
            test_case.assertTrue(any(interior(:)) && ~all(interior(:)));
            escapes = depth_map(~interior);
            rgb = depth_to_rgb(depth_map, escape_colormap('hot', colour_scale(depth_map)));
            [row, col] = find(depth_map == min(escapes), 1);
            shallowest = squeeze(rgb(row, col, :))';
            test_case.verifyEqual(squeeze(rgb(3, 3, :))', [0, 0, 0]);
            test_case.verifyEqual(squeeze(rgb(3, 5, :))', [0, 0, 0]);
            test_case.verifyNotEqual(shallowest, [0, 0, 0]);
            % no escape anywhere in the frame is drawn in the interior colour
            colours = reshape(rgb, [], 3);
            test_case.verifyFalse(any(all(colours(~interior(:), :) == 0, 2)));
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
