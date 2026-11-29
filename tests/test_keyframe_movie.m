classdef test_keyframe_movie < mandelbrot_test_case
% TEST_KEYFRAME_MOVIE  Tests for KEYFRAME_PLAN, KEYFRAME_FRAME, RENDER_KEYFRAME, KEYFRAME_RENDERER.
%   results = runtests('tests/test_keyframe_movie.m')
%
%   KEYFRAME_PLAN must start its keyframes at the first frame's width and end them at the
%   last's, each at most ratio narrower than the one before, and give every frame a base
%   keyframe at least as wide as it whose samples cover every pixel's footprint at at
%   least density samples a pixel, across and down, with the next keyframe at least
%   ratio times as dense; a frame exactly as wide as a keyframe takes it, at phase 0.
%   KEYFRAME_FRAME, given keyframes holding a smooth pattern of depths, must give each
%   frame as a direct 8-by-8 supersampled colouring of that pattern gives it, to within
%   an 8-bit level on average, at every phase, including just before a keyframe
%   switch, and the frames either side of a switch must differ only by the zoom. On the
%   Mandelbrot set, KEYFRAME_RENDERER's first and last frames must be the movie's first
%   and last views: close to FRAME_RGB's supersampled frames at those widths. A movie
%   written in the client with it, and stopped by its progress function after the first
%   block, must hold that block's frames and not ask for any frame after them.
%
% See also KEYFRAME_PLAN, KEYFRAME_FRAME, RENDER_KEYFRAME, KEYFRAME_RENDERER,
%          WRITE_MOVIE, MANDELBROT_TEST_CASE

    methods (Test)
        function keyframes_cover_every_frame_densely_enough(test_case)
            resolution = [64, 40];
            for density = [1, 2]
                for ratio = [2, 1.5]
                    widths = movie_widths(5, 7.3, 3, 30);
                    plan = keyframe_plan(widths, resolution, density, ratio);
                    label = sprintf('density %d, ratio %g', density, ratio);
                    keys = plan.key_widths;
                    test_case.verifyEqual(keys([1, end]), widths([1, end]), label);
                    test_case.verifyLessThanOrEqual(keys(1:end - 1) ./ keys(2:end), ...
                        ratio * (1 + 1e-12), [label, ': keyframes a ratio apart']);
                    test_case.verifyGreaterThan(keys(1:end - 1) ./ keys(2:end), 1, label);
                    n = plan.key_resolution;
                    test_case.verifyEqual(mod(n, 2), [1, 1], 'a sample at the centre');
                    for k = 1:numel(widths)
                        base = keys(plan.base(k));
                        test_case.assertGreaterThanOrEqual(base, widths(k) * (1 - 1e-12));
                        if plan.base(k) < numel(keys)
                            test_case.assertLessThan(keys(plan.base(k) + 1), widths(k));
                        end
                        verify_covered(test_case, plan, k, base, density, label);
                    end
                    test_case.verifyGreaterThanOrEqual(plan.phase, 0, label);
                    test_case.verifyLessThan(plan.phase, 1, label);
                    test_case.verifyTrue(all(diff(plan.base) >= 0), 'bases in order');
                    for key = 1:numel(keys)
                        at = find(abs(widths - keys(key)) <= 1e-12 * keys(key));
                        test_case.verifyEqual(plan.base(at), key * ones(size(at)), label);
                        test_case.verifyEqual(plan.phase(at), zeros(size(at)), label);
                    end
                end
            end
        end

        function plan_refuses_bad_input(test_case)
            test_case.verifyError(@() keyframe_plan([1, 2], [64, 40], 2), ...
                'keyframe_plan:invalid_input', 'widths must narrow');
            test_case.verifyError(@() keyframe_plan([2, 1], [64, 40], 2, 1), ...
                'keyframe_plan:invalid_input', 'ratio more than 1');
        end

        function cut_frames_match_a_direct_render_of_a_smooth_pattern(test_case)
            % depths that vary smoothly across a frame at every width: a pattern in the
            % log of the distance from the centre and the angle, which zooming only turns
            resolution = [64, 40];
            widths = movie_widths(5, 3, 2, 30);  % 60 frames, about 10 keyframes
            plan = keyframe_plan(widths, resolution, 2);
            pattern = @(x, y) 20 + 6 * sin(3 * log(hypot(x, y) + 1e-300)) .* ...
                cos(2 * atan2(y, x));
            keys = smooth_keys(plan, pattern);
            switches = find(diff(plan.base) > 0);
            frames = unique([1, 10, 25, switches, switches + 1, numel(widths)]);
            for k = frames
                rgb = keyframe_frame(keys, plan, k, 50, 'smooth', 'hot');
                expected = direct_pattern(widths(k), resolution, pattern, 8);
                test_case.verifySize(rgb, [resolution([2, 1]), 3]);
                test_case.verifyLessThan(mean(abs(rgb - expected), 'all') * 255, 1, ...
                    sprintf('frame %d, phase %.2f: as a direct 8-by-8 render', k, ...
                    plan.phase(k)));
            end
            % across a switch the frame is continuous: frame k + 1 is frame k zoomed
            for k = switches
                before = keyframe_frame(keys, plan, k, 50, 'smooth', 'hot');
                after = keyframe_frame(keys, plan, k + 1, 50, 'smooth', 'hot');
                expected_change = direct_pattern(widths(k + 1), resolution, pattern, 8) - ...
                    direct_pattern(widths(k), resolution, pattern, 8);
                test_case.verifyLessThan(mean(abs(after - before - expected_change), ...
                    'all') * 255, 0.6, sprintf('no jump at the switch after frame %d', k));
            end
        end

        function first_and_last_frames_are_the_movie_views(test_case)
            center = -0.743643887037151 + 0.131825904205330i;
            resolution = [48, 32];
            widths = movie_widths(5, 2, 1, 30);
            plan = keyframe_plan(widths, resolution, 2);
            render_frame = keyframe_renderer(plan, center, 50, 'smooth', 'cpu', [], ...
                'hot', [], 1);
            for k = [1, numel(widths)]
                rgb = render_frame(k);
                direct = frame_rgb(widths(k), center, resolution, 50, 'smooth', 'cpu', ...
                    [], [], 'hot', 4);
                test_case.verifySize(rgb, [resolution([2, 1]), 3]);
                error_db = 10 * log10(1 / mean((rgb - direct) .^ 2, 'all'));
                test_case.verifyGreaterThan(error_db, 25, ...
                    sprintf('frame %d: the view a 4-by-4 supersampled frame shows', k));
            end
        end

        function keyframe_holds_its_frames_levels(test_case)
            % the keyframe is computed past depth_levels by as much as its narrowest
            % frame's least depths lie past its own
            center = -0.743643887037151 + 0.131825904205330i;
            widths = movie_widths(1e-3, 1, 1, 30);
            plan = keyframe_plan(widths, [48, 32], 2);
            key = render_keyframe(plan, 1, center, 20, 0, 'cpu', [], []);
            test_case.verifySize(key.nu, plan.key_resolution([2, 1]));
            test_case.verifyGreaterThanOrEqual(key.extra_levels, key.rise);
            test_case.verifyGreaterThan(key.rise, 0, 'a zoom deepens the least depth');
        end

        function stopping_a_client_movie_renders_no_more_frames(test_case)
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            calls = containers.Map('KeyType', 'double', 'ValueType', 'any');
            render_frame = @(k) record_frame(calls, k);
            [~, frames_written] = write_movie('stopped', 30, 20, render_frame, 4, ...
                'Motion JPEG AVI', @(written, ~) written >= 4, true);
            test_case.verifyEqual(frames_written, 4, 'stopped after the first block');
            test_case.verifyEqual(cell2mat(values(calls)), 1:4, ...
                'frames 1 to 4 rendered, in order, and no more');
            movie = read(VideoReader('stopped.avi'));
            test_case.verifySize(movie, [32, 48, 3, 4], 'the file holds them');
        end
    end
end

function verify_covered(test_case, plan, k, key_width, density, label)
% VERIFY_COVERED  Frame k's pixel footprints lie in its base keyframe's sample cells,
%   at at least density samples a pixel across and down.
    resolution = plan.resolution;
    width = plan.frame_widths(k);
    height = width * resolution(2) / resolution(1);
    pixel = [width / (resolution(1) - 1), height / (resolution(2) - 1)];
    n = plan.key_resolution;
    extent = plan.key_extent * key_width * [1, n(2) / n(1)];
    step = extent ./ (n - 1);
    test_case.verifyGreaterThanOrEqual(pixel ./ step, density * (1 - 1e-9), ...
        sprintf('%s, frame %d: samples a pixel', label, k));
    test_case.verifyGreaterThanOrEqual((extent + step) / 2, ...
        ([width, height] + pixel) / 2 * (1 - 1e-12), ...
        sprintf('%s, frame %d: footprints covered', label, k));
end

function keys = smooth_keys(plan, pattern)
% SMOOTH_KEYS  Keyframes holding pattern's depths at their samples, centre 0.
    keys = [];
    for level = 1:numel(plan.key_widths)
        [x, y] = frame_grid(0, plan.key_extent * plan.key_widths(level), ...
            plan.key_resolution);
        nu = pattern(x, y');
        keys = [keys, struct('level', level, 'nu', nu, 'depth', floor(nu))]; %#ok<AGROW>
    end
end

function rgb = direct_pattern(width, resolution, pattern, factor)
% DIRECT_PATTERN  The pattern coloured as FRAME_RGB colours a frame, factor-by-factor.
    [sub_width, sub_resolution] = supersampled_frame(width, resolution, factor);
    [x, y] = frame_grid(0, sub_width, sub_resolution);
    values = log(pattern(x, y') + 1);
    rgb = depth_to_rgb(values, escape_colormap('hot', colour_scale(values)));
    rgb = reshape(rgb, factor, resolution(2), factor, resolution(1), 3);
    rgb = reshape(mean(mean(rgb, 1), 3), resolution(2), resolution(1), 3);
end

function rgb = record_frame(calls, k)
% RECORD_FRAME  A plain grey frame k, its number recorded in calls, in call order.
    calls(calls.Count + 1) = k;  %#ok<NASGU> a handle: kept
    rgb = repmat(uint8(10 * k), 32, 48, 3);
end
