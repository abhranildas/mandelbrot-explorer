classdef test_frame_rgb < mandelbrot_test_case
% TEST_FRAME_RGB  Tests for FRAME_RGB, SUPERSAMPLED_FRAME and MOVIE_SUPERSAMPLING.
%   results = runtests('tests/test_frame_rgb.m')
%
%   A supersampled frame's finer frame must place its samples evenly about each pixel's
%   centre. FRAME_RGB must return a frame of the size asked for, in [0, 1]; at factor 1
%   exactly the frame SHOW_FRAME's colouring gives, through DEPTH_TO_RGB with
%   COLOUR_SCALE's rows, in either colour mode; and at factor 3 exactly the mean of each
%   3-by-3 block of the finer frame coloured at factor 1, in either mode. FRAME_VALUES
%   must give GENERATE_FRAME's log-scaled integer depths in 'layered' mode and its
%   continuous ones in 'smooth' mode, and refuse any other mode; a layered frame takes a
%   row per depth, far fewer than 4096. Over the frames of a zoom, the colour limits of
%   the continuous depths must move by a small fraction of a level from frame to frame,
%   their span stay at depth_levels, and never jump by a level as the integer depths'
%   do. COLOUR_SCALE must give a continuous map its most rows, 4096, and agree with
%   DEPTH_TO_RGB there. MOVIE_SUPERSAMPLING must give 2 on the GPU and 1 on the CPU.
%
% See also FRAME_RGB, SUPERSAMPLED_FRAME, MOVIE_SUPERSAMPLING, COLOUR_SCALE,
%          FRAME_VALUES, MANDELBROT_TEST_CASE

    methods (Test)
        function samples_lie_evenly_about_each_pixel(test_case)
            for factor = [2, 3, 4]
                [sub_width, sub_resolution] = supersampled_frame(0.3, [50, 30], factor);
                test_case.verifyEqual(sub_resolution, factor * [50, 30]);
                x = frame_grid(-0.5, 0.3, [50, 30]);
                sub_x = frame_grid(-0.5, sub_width, sub_resolution);
                offsets = ((1:factor) - (factor + 1) / 2) / factor * (x(2) - x(1));
                expected = reshape(x + offsets', 1, []);
                test_case.verifyEqual(sub_x, expected, 'AbsTol', 1e-14, ...
                    sprintf('factor %d', factor));
            end
            [width, resolution] = supersampled_frame(0.3, [50, 30], 1);
            test_case.verifyEqual([width, resolution], [0.3, 50, 30], 'factor 1');
        end

        function factor_one_is_the_frame_as_shown(test_case)
            for colour_mode = {'smooth', 'layered'}
                rgb = frame_rgb(3, -0.5, [60, 40], 50, colour_mode{1}, 'cpu', [], [], ...
                    'jet', 1);
                values = frame_values(3, -0.5, [60, 40], 50, colour_mode{1}, 'cpu');
                expected = depth_to_rgb(values, escape_colormap('jet', colour_scale(values)));
                test_case.verifyEqual(rgb, expected, colour_mode{1});
            end
        end

        function supersampled_frame_averages_its_blocks(test_case)
            for view = {3, -0.5, 'smooth'; 0.05, -0.75 + 0.1i, 'smooth'; ...
                    0.05, -0.75 + 0.1i, 'layered'}'
                [width, center, colour_mode] = view{:};
                rgb = frame_rgb(width, center, [40, 30], 50, colour_mode, 'cpu', [], [], ...
                    'hot', 3);
                test_case.verifySize(rgb, [30, 40, 3]);
                test_case.verifyGreaterThanOrEqual(min(rgb(:)), 0);
                test_case.verifyLessThanOrEqual(max(rgb(:)), 1);
                [sub_width, sub_resolution] = supersampled_frame(width, [40, 30], 3);
                fine = frame_rgb(sub_width, center, sub_resolution, 50, colour_mode, ...
                    'cpu', [], [], 'hot', 1);
                blocks = reshape(fine, 3, 30, 3, 40, 3);
                expected = reshape(mean(mean(blocks, 1), 3), 30, 40, 3);
                test_case.verifyEqual(rgb, expected, 'AbsTol', 1e-12);
            end
        end

        function colour_limits_move_smoothly_through_a_zoom(test_case)
            center = -0.743643887037151 + 0.131825904205330i;
            widths = movie_widths(1e-2, 0.3, 2, 30);  % 60 frames, 0.3 decades
            [smooth_limits, integer_limits] = deal(zeros(numel(widths), 2));
            for k = 1:numel(widths)
                [depths, values] = generate_frame(widths(k), center, [160, 90], 50, 0, ...
                    'cpu');
                [~, smooth_limits(k, :)] = colour_scale(values);
                [~, integer_limits(k, :)] = colour_scale(depths);
            end
            test_case.assertGreaterThan(max(abs(diff(integer_limits(:, 2)))), 0.99, ...
                'the integer limits jump by a level');
            test_case.verifyLessThan(max(abs(diff(smooth_limits)), [], 'all'), 0.25, ...
                'the continuous limits move a fraction of a level a frame');
            span = diff(smooth_limits, 1, 2);
            test_case.verifyEqual(span, 50 * ones(size(span)), 'AbsTol', 0.5, ...
                'their span is depth_levels');
        end

        function continuous_map_gets_the_most_rows(test_case)
            [~, values] = generate_frame(3, -0.5, [60, 40], 50, 0, 'cpu');
            [n_colours, limits] = colour_scale(values);
            test_case.verifyEqual(n_colours, 4096);
            low = min(values(:));
            high = max(values(:));
            step = (high - low) / 4095;
            test_case.verifyEqual(limits, [low - step / 2, high + step / 2], 'RelTol', 1e-12);
            rgb = depth_to_rgb(values, gray(n_colours));
            expected = (round((values - low) / (high - low) * 4095 + 1) - 1) / 4095;
            expected(isnan(values)) = 0;  % the interior, black
            test_case.verifyEqual(rgb(:, :, 1), expected, 'AbsTol', 1e-12, ...
                'DEPTH_TO_RGB rounds to its rows');
        end

        function frame_values_are_the_log_depths_of_the_mode(test_case)
            args = {0.05, -0.75 + 0.1i, [60, 40], 50};
            [depths, values] = generate_frame(args{:}, true, 'cpu');
            test_case.verifyEqual(frame_values(args{:}, 'layered', 'cpu'), depths, ...
                'layered: the integer depths, log scaled');
            test_case.verifyEqual(frame_values(args{:}, "smooth", 'cpu'), values, ...
                'smooth: the continuous depths, log scaled');
            test_case.verifyEqual(frame_values(args{:}, 'layered', 'cpu', [], 1000), ...
                generate_frame(args{:}, true, 'cpu', [], 1000), 'its optional inputs');
            layers = exp(depths(~isnan(depths))) - 1;
            test_case.verifyEqual(layers, round(layers), 'AbsTol', 1e-9, ...
                'layered depths are whole steps');
            test_case.verifyLessThan(colour_scale(depths), 4096, ...
                'a layered frame takes a row per depth, not the most rows');
            test_case.verifyError(@() frame_values(args{:}, 'bright', 'cpu'), ...
                'frame_values:invalid_colour_mode');
        end

        function supersampling_is_two_on_the_gpu_and_one_on_the_cpu(test_case)
            test_case.verifyEqual(movie_supersampling('gpu'), 2);
            test_case.verifyEqual(movie_supersampling('cpu'), 1);
        end
    end
end
