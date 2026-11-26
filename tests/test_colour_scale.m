classdef test_colour_scale < mandelbrot_test_case
% TEST_COLOUR_SCALE  Unit tests for COLOUR_SCALE, the colormap length and colour limits.
%   results = runtests('tests/test_colour_scale.m')
%
%   Integer depths get one row per integer in their range, gaps and all; log depths get
%   enough rows that the closest two still differ; NaN is ignored, and fewer than two
%   distinct escapes get one row. With that many rows, DEPTH_TO_RGB gives every distinct
%   escape depth of a real frame its own colour, the axes' binning under the colour
%   limits picks the same row as DEPTH_TO_RGB for every pixel, and SHOW_FRAME's frame on
%   screen is pixel for pixel the movie frame DEPTH_TO_RGB makes (B2.25).
%
% See also COLOUR_SCALE, DEPTH_TO_RGB, SHOW_FRAME, MANDELBROT_TEST_CASE

    methods (Test)
        function contiguous_depths_take_one_row_each(test_case)
            [n_colours, colour_limits] = colour_scale([3, 4, 5, 6; 7, 3, 4, 5]);
            test_case.verifyEqual(n_colours, 5);
            test_case.verifyEqual(colour_limits, [2.5, 7.5]);
        end

        function missing_depths_keep_their_rows(test_case)
            % 4 distinct depths over the range 0 to 7: 8 rows, so 1 and 3 do not share
            [n_colours, colour_limits] = colour_scale([0, 1; 3, 7]);
            test_case.verifyEqual(n_colours, 8);
            test_case.verifyEqual(colour_limits, [-0.5, 7.5]);
            rgb = depth_to_rgb([0, 1, 3, 7], gray(n_colours));
            test_case.verifyEqual(squeeze(rgb(1, :, 1))', [0, 1, 3, 7]' / 7);
        end

        function evenly_spaced_depths_need_no_extra_rows(test_case)
            [n_colours, colour_limits] = colour_scale([0, 2, 4]);
            test_case.verifyEqual(n_colours, 3);
            test_case.verifyEqual(colour_limits, [-1, 5]);
        end

        function log_depths_get_a_row_each(test_case)
            depths = log((0:48) + 1);
            n_colours = colour_scale(depths);
            test_case.verifyEqual(n_colours, ceil(log(49) / log(49 / 48)) + 1);
            rgb = depth_to_rgb(depths, hot(n_colours));
            test_case.verifySize(unique(squeeze(rgb), 'rows'), [49, 3]);
        end

        function interior_is_ignored(test_case)
            [n_colours, colour_limits] = colour_scale([0, NaN, 1; 3, 7, NaN]);
            [n_expected, limits_expected] = colour_scale([0, 1, 3, 7]);
            test_case.verifyEqual(n_colours, n_expected);
            test_case.verifyEqual(colour_limits, limits_expected);
        end

        function fewer_than_two_escapes_take_one_row(test_case)
            [n_colours, colour_limits] = colour_scale([42, NaN; 42, 42]);
            test_case.verifyEqual(n_colours, 1);
            test_case.verifyEqual(colour_limits, [41.5, 42.5]);
            [n_colours, colour_limits] = colour_scale(nan(3, 4));
            test_case.verifyEqual(n_colours, 1);
            test_case.verifyEqual(colour_limits, [-0.5, 0.5]);
        end

        function real_frame_has_one_colour_per_depth(test_case)
            for log_colour = [false, true]
                depth_map = generate_frame(3, -0.5, [60, 40], 50, log_colour, 'cpu');
                escapes = ~isnan(depth_map);
                rgb = reshape(depth_to_rgb(depth_map, hot(colour_scale(depth_map))), [], 3);
                test_case.verifyEqual(size(unique(rgb(escapes, :), 'rows'), 1), ...
                    numel(unique(depth_map(escapes))), sprintf('log_colour %d', log_colour));
            end
        end

        function limits_centre_the_bins_on_depth_to_rgb_rows(test_case)
            % a scaled image's row, by the CDataMapping rule, against depth_to_rgb's
            for log_colour = [false, true]
                depth_map = generate_frame(3, -0.5, [60, 40], 50, log_colour, 'cpu');
                [n_colours, colour_limits] = colour_scale(depth_map);
                escapes = depth_map(~isnan(depth_map));
                binned = fix((escapes - colour_limits(1)) ...
                    / (colour_limits(2) - colour_limits(1)) * n_colours) + 1;
                binned = min(max(binned, 1), n_colours);
                cmap = [(1:n_colours)', zeros(n_colours, 2)];  % row k has red k
                rounded = depth_to_rgb(escapes, cmap);
                test_case.verifyEqual(binned, rounded(:, :, 1), ...
                    sprintf('log_colour %d', log_colour));
            end
        end

        function screen_matches_movie_frame(test_case)
            % show_frame's frame, read back from the screen, is depth_to_rgb's movie frame
            global app_mode cmap depth_map zoom_rect
            old = {app_mode, cmap, depth_map, zoom_rect};
            test_case.addTeardown(@restore_show_frame_globals, old);
            app_mode = 'movie';  % no callbacks, no zoom rectangle
            for log_colour = [false, true]
                frame = generate_frame(3, -0.5, [60, 40], 50, log_colour, 'cpu');
                [rows, cols] = size(frame);
                fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', ...
                    'pixels', 'Position', [0, 0, 6 * cols, 6 * rows]);
                test_case.addTeardown(@close, fig);
                axes(fig, 'Position', [0, 0, 1, 1]);
                show_frame(frame);
                shot = getframe(fig.CurrentAxes);
                y = round(((1:rows) - 0.5) / rows * size(shot.cdata, 1) + 0.5);
                x = round(((1:cols) - 0.5) / cols * size(shot.cdata, 2) + 0.5);
                movie_frame = im2frame(depth_to_rgb(frame, ...
                    escape_colormap('hot', colour_scale(frame))));
                test_case.verifyEqual(shot.cdata(y, x, :), movie_frame.cdata, ...
                    sprintf('log_colour %d', log_colour));
            end
        end
    end
end

function restore_show_frame_globals(old)
% RESTORE_SHOW_FRAME_GLOBALS  Put back the globals show_frame reads or writes.
    global app_mode cmap depth_map zoom_rect
    [app_mode, cmap, depth_map, zoom_rect] = old{:};
end
