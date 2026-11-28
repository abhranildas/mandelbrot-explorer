classdef test_escape_colormap < mandelbrot_test_case
% TEST_ESCAPE_COLORMAP  Unit tests for ESCAPE_COLORMAP, the escapes' colormap, never black.
%   results = runtests('tests/test_escape_colormap.m')
%
%   No row of any of the GUI's 13 maps is black, in double precision or in the 8 bits
%   the screen and IM2FRAME round down to, for any length from 1 to 2000; a map with no
%   row that 8 bits draw black is returned exactly as its colormap function gives it;
%   a row that 8 bits would draw black is raised, in its own hue, to one 8-bit step, and
%   no other row changes; the map keeps its length and, in 8 bits, its order; and a
%   real frame long enough to need it is drawn with no black escape, on screen and in a
%   movie frame, with the interior black (B2.31).
%
% See also ESCAPE_COLORMAP, SHOW_FRAME, DEPTH_TO_RGB, COLOUR_SCALE, MANDELBROT_TEST_CASE

    properties (Constant)
        % the GUI's colormap menu
        names = {'jet', 'hsv', 'hot', 'cool', 'spring', 'summer', 'autumn', 'winter', ...
            'gray', 'bone', 'copper', 'pink', 'lines'}
    end

    methods (Test)
        function eight_bit_rule_rounds_down(test_case)
            % the rule escape_colormap assumes: im2frame gives a channel floor(255 * v)
            levels = [0, 0.99, 1, 1.5, 2] / 255;
            movie_frame = im2frame(repmat(levels, 1, 1, 3));
            test_case.verifyEqual(double(movie_frame.cdata(1, :, 1)), [0, 0, 1, 1, 2]);
        end

        function no_row_is_black_in_8_bits(test_case)
            for k = 1:numel(test_case.names)
                name = test_case.names{k};
                black_at = [];
                for n = 1:2000
                    cmap = escape_colormap(name, n);
                    test_case.assertSize(cmap, [n, 3], sprintf('%s(%d)', name, n));
                    if any(all(floor(255 * cmap) == 0, 2))
                        black_at(end + 1) = n;  %#ok<AGROW> only on failure
                    end
                end
                test_case.verifyEmpty(black_at, [name, ': lengths with a row drawn black']);
            end
        end

        function maps_with_no_dark_row_are_unchanged(test_case)
            for n = [1, 50, 195, 682]
                test_case.verifyEqual(escape_colormap('hot', n), hot(n), sprintf('hot(%d)', n));
            end
            test_case.verifyEqual(escape_colormap('jet', 2000), jet(2000));
            test_case.verifyEqual(escape_colormap('bone', 85), bone(85));
            gray_256 = gray(256);
            test_case.verifyEqual(escape_colormap('gray', 255), gray_256(2:end, :));
        end

        function dark_rows_are_raised_one_step_in_their_hue(test_case)
            hot_1095 = hot(1095);  % first row [1/410 0 0], below one 8-bit step
            cmap = escape_colormap('hot', 1095);
            test_case.verifyEqual(cmap(1, :), [1, 0, 0] / 255);
            test_case.verifyEqual(cmap(2:end, :), hot_1095(2:end, :));
            bone_195 = bone(195);  % first row [0 0 b], b below one step
            cmap = escape_colormap('bone', 195);
            test_case.verifyEqual(cmap(1, :), [0, 0, 1] / 255);
            test_case.verifyEqual(cmap(2:end, :), bone_195(2:end, :));
            movie_frame = im2frame(reshape(cmap(1, :), 1, 1, 3));
            test_case.verifyEqual(squeeze(movie_frame.cdata)', uint8([0, 0, 1]));
        end

        function eight_bit_order_is_kept(test_case)
            % gray, bone, copper and hot brighten row by row in every channel
            for name = {'gray', 'bone', 'copper', 'hot'}
                for n = [100, 300, 700, 2000]
                    levels = floor(255 * escape_colormap(name{1}, n));
                    test_case.verifyTrue(all(diff(levels) >= 0, 'all'), ...
                        sprintf('%s(%d)', name{1}, n));
                end
            end
        end

        function long_map_frame_has_no_black_escape(test_case)
            % the first harness frame at 400 levels, log colour: 1095 rows of hot, whose
            % first row, the 96 depth-0 pixels, 8 bits drew black before B2.31
            global app_mode cmap depth_map zoom_rect
            old = {app_mode, cmap, depth_map, zoom_rect};
            test_case.addTeardown(@restore_show_frame_globals, old);
            app_mode = 'movie';  % no callbacks, no zoom rectangle
            frame = generate_frame(3, -0.5, [60, 40], 400, true, 'cpu');
            test_case.assertEqual(colour_scale(frame), 1095);
            [rows, cols] = size(frame);
            interior = isnan(frame);
            fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', ...
                'pixels', 'Position', [0, 0, 6 * cols, 6 * rows]);
            test_case.addTeardown(@close, fig);
            axes(fig, 'Position', [0, 0, 1, 1]);
            show_frame(frame);
            shot = getframe(fig.CurrentAxes);
            y = round(((1:rows) - 0.5) / rows * size(shot.cdata, 1) + 0.5);
            x = round(((1:cols) - 0.5) / cols * size(shot.cdata, 2) + 0.5);
            screen = reshape(shot.cdata(y, x, :), [], 3);
            % the same frame as a movie frame, coloured with its own 1095-row map
            movie_frame = im2frame(depth_to_rgb(frame, escape_colormap('hot', 1095)));
            movie = reshape(movie_frame.cdata, [], 3);
            for drawn = {screen, 'screen'; movie, 'movie'}'
                black = all(drawn{1} == 0, 2);
                test_case.verifyEqual(nnz(black(~interior(:))), 0, ...
                    [drawn{2}, ': escapes drawn black']);
                test_case.verifyTrue(all(black(interior(:))), ...
                    [drawn{2}, ': the interior is black']);
            end
        end
    end
end

function restore_show_frame_globals(old)
% RESTORE_SHOW_FRAME_GLOBALS  Put back the globals show_frame reads or writes.
    global app_mode cmap depth_map zoom_rect
    [app_mode, cmap, depth_map, zoom_rect] = old{:};
end
