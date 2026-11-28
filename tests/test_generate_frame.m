classdef test_generate_frame < mandelbrot_test_case
% TEST_GENERATE_FRAME  Unit tests for GENERATE_FRAME, on the CPU and GPU paths.
%   results = runtests('tests/test_generate_frame.m')
%
%   The CPU path is checked against a plain per-pixel iteration written here, on
%   frames whose every pixel escapes. interior_pixels_stay_nan and its GPU twin check
%   that pixels that never escape come back NaN, and frame_inside_set_returns and its
%   GPU twin that a frame wholly inside the set comes back all NaN once the search for
%   an escape reaches its hard cap. max_search_depth_caps_the_search and its GPU twin
%   check the optional cap argument: its default, and a cap just at and just below a
%   frame's shallowest escape. deep_zoom_without_advanpix checks that a frame
%   below a width of 1e-11 falls back to double, with one warning, when Advanpix mp is
%   not installed, and is filtered when it is. mp_frame_on_gpu_takes_cpu_path checks,
%   with a stand-in mp, that a frame in mp takes the CPU path in gpu mode, with one
%   warning, and runs with or without a GPU (B3.4). GPU tests need canUseGPU() and are
%   filtered without it. Frames are a few dozen pixels, so the class runs in seconds.
%
% See also GENERATE_FRAME, FRAME_GRID, TEST_ESCAPE_DEPTH, MANDELBROT_TEST_CASE,
%          USE_MULTIPRECISION

    properties (Constant)
        % a frame wholly outside the set, above the real axis, so every pixel escapes
        % and the frame is not symmetric top to bottom: {center, width, resolution}
        outside_frame = {1.5 + 1i, 1, [7, 5]}
    end

    methods (Test)
        function cpu_matches_plain_iteration(test_case)
            [center, width, resolution] = test_case.outside_frame{:};
            depth_map = generate_frame(width, center, resolution, 100, false, 'cpu');
            [x, y] = frame_grid(center, width, resolution);
            expected = zeros(resolution(2), resolution(1));
            for row = 1:resolution(2)
                for col = 1:resolution(1)
                    expected(row, col) = plain_depth(complex(x(col), y(row)), 100);
                end
            end
            test_case.verifyFalse(any(isnan(expected(:))), 'frame should be all escaping');
            test_case.verifyEqual(size(depth_map), [resolution(2), resolution(1)]);
            test_case.verifyEqual(depth_map, expected);
        end

        function one_escapes_at_step_two_on_cpu(test_case)
            % Column 1, row 2 of this frame is exactly c = 1: from z = 0, z1 = 1,
            % z2 = 2 (not > 2), z3 = 5, so the CPU path records step index 2.
            [x, y] = frame_grid(1.5, 1, [3, 3]);
            test_case.assertEqual([x(1), y(2)], [1, 0]);
            depth_map = generate_frame(1, 1.5, [3, 3], 50, false, 'cpu');
            test_case.verifyEqual(depth_map(2, 1), 2);
        end

        function just_outside_cusp_escapes_late_on_cpu(test_case)
            % Every pixel has real part above 1/4 + 1e-4 - 1e-6, just right of the main
            % cardioid's cusp, so all escape, after about pi / sqrt(1e-4) = 314 steps.
            depth_map = generate_frame(2e-6, 0.25 + 1e-4, [5, 4], 20, false, 'cpu');
            test_case.verifyGreaterThan(min(depth_map(:)), 0.9 * 314);
            test_case.verifyLessThan(max(depth_map(:)), 1.1 * 314);
        end

        function log_colour_is_log_of_depth(test_case)
            [center, width, resolution] = test_case.outside_frame{:};
            depth_map = generate_frame(width, center, resolution, 100, false, 'cpu');
            log_map = generate_frame(width, center, resolution, 100, true, 'cpu');
            test_case.verifyEqual(log_map, log(depth_map + 1));
        end

        function gpu_returns_gathered_frame(test_case)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            depth_map = generate_frame(3, -0.5, [12, 8], 50, false, 'gpu', 0);
            test_case.verifyClass(depth_map, 'double');
            test_case.verifyEqual(size(depth_map), [8, 12]);
        end

        function cpu_and_gpu_agree(test_case)
            % The last three frames have their first escape late, near step 310 and
            % near step 9929 (just short of the hard cap of 10000), and none at all.
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            frames = {-0.5, 3, [12, 8]; -0.75 + 0.1i, 0.05, [10, 10]; ...
                -0.840018751752592 + 0.224304941677260i, 1e-6, [8, 6]; ...
                0.25 + 1e-4, 2e-6, [5, 4]; 0.25 + 1e-7, 1e-10, [5, 4]; -0.1, 1e-3, [8, 8]};
            for k = 1:size(frames, 1)
                [center, width, resolution] = frames{k, :};
                for log_colour = [false, true]
                    cpu_map = generate_frame(width, center, resolution, 50, log_colour, 'cpu');
                    gpu_map = generate_frame(width, center, resolution, 50, log_colour, ...
                        'gpu', 0);
                    test_case.verifyEqual(gpu_map, cpu_map, sprintf('frame %d', k));
                end
            end
        end

        function gpu_map_does_not_depend_on_min_depth(test_case)
            % min_depth is only the GPU path's first guess at the shallowest escape
            % (96 on this frame), so too low, exact, too high or omitted all agree.
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            center = -0.840018751752592 + 0.224304941677260i;
            cpu_map = generate_frame(1e-6, center, [8, 6], 50, false, 'cpu');
            for min_depth = {{}, {0}, {96}, {130}, {1000}}
                gpu_map = generate_frame(1e-6, center, [8, 6], 50, false, 'gpu', ...
                    min_depth{1}{:});
                test_case.verifyEqual(gpu_map, cpu_map);
            end
        end

        function frame_inside_set_returns_on_gpu(test_case)
            % the CPU twin of this test is frame_inside_set_returns
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            depth_map = generate_frame(1e-3, -0.1, [8, 8], 20, false, 'gpu');
            test_case.verifyEqual(size(depth_map), [8, 8]);
            test_case.verifyTrue(all(isnan(depth_map(:))));
        end

        function interior_pixels_stay_nan(test_case)
            % This frame's grid passes exactly through c = -1 and c = 0 (row 3, columns
            % 3 and 5), both in the set, and has escaping pixels.
            [x, y] = frame_grid(-0.5, 3, [7, 5]);
            test_case.assertEqual([x(3), x(5), y(3)], [-1, 0, 0]);
            depth_map = generate_frame(3, -0.5, [7, 5], 50, false, 'cpu');
            test_case.verifyTrue(all(isnan(depth_map(3, [3, 5]))));
            test_case.verifyFalse(any(isnan(depth_map(:, 7))));
        end

        function interior_pixels_stay_nan_on_gpu(test_case)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            depth_map = generate_frame(3, -0.5, [7, 5], 50, false, 'gpu');
            test_case.verifyTrue(all(isnan(depth_map(3, [3, 5]))));
            test_case.verifyFalse(any(isnan(depth_map(:, 7))));
        end

        function frame_inside_set_returns(test_case)
            % 8-by-8 pixels around c = -0.1, well inside the main cardioid: no pixel
            % escapes, so the CPU loop stops at the hard cap and the frame is all NaN
            depth_map = generate_frame(1e-3, -0.1, [8, 8], 20, false, 'cpu');
            test_case.verifyEqual(size(depth_map), [8, 8]);
            test_case.verifyTrue(all(isnan(depth_map(:))));
        end

        function max_search_depth_caps_the_search(test_case)
            % The cusp frame's shallowest escape s is at step 310. Omitted, empty and
            % 10000 are the default; a cap of s still finds it and runs on past the cap
            % to s + depth_levels - 1, as the default does; a cap of s - 1 finds nothing.
            frame = {2e-6, 0.25 + 1e-4, [5, 4], 20, false, 'cpu'};
            default_map = generate_frame(frame{:});
            test_case.verifyEqual(generate_frame(frame{:}, [], []), default_map, 'empty');
            test_case.verifyEqual(generate_frame(frame{:}, 0, 1e4), default_map, '10000');
            shallowest = min(default_map(:));
            test_case.verifyEqual(generate_frame(frame{:}, [], shallowest), default_map, ...
                'a cap at the shallowest escape');
            test_case.verifyGreaterThan(max(default_map(:)), shallowest, ...
                'the frame runs past the shallowest escape');
            capped = generate_frame(frame{:}, [], shallowest - 1);
            test_case.verifyEqual(size(capped), [4, 5]);
            test_case.verifyTrue(all(isnan(capped(:))), 'a cap below the shallowest escape');
        end

        function max_search_depth_cpu_and_gpu_agree(test_case)
            % caps around the cusp frame's shallowest escape s, and small and large ones
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            frames = {0.25 + 1e-4, 2e-6, [5, 4]; -0.5, 3, [12, 8]; -0.1, 1e-3, [8, 8]};
            cusp_map = generate_frame(2e-6, 0.25 + 1e-4, [5, 4], 20, false, 'cpu');
            s = min(cusp_map(:));
            caps = {[], 1, 50, s - 1, s, s + 1, 1e4};
            for k = 1:size(frames, 1)
                [center, width, resolution] = frames{k, :};
                for log_colour = [false, true]
                    for cap = caps
                        cpu_map = generate_frame(width, center, resolution, 20, log_colour, ...
                            'cpu', [], cap{1});
                        gpu_map = generate_frame(width, center, resolution, 20, log_colour, ...
                            'gpu', [], cap{1});
                        test_case.verifyEqual(gpu_map, cpu_map, ...
                            sprintf('frame %d, log %d, cap %s', k, log_colour, mat2str(cap{1})));
                    end
                end
            end
        end

        function deep_zoom_without_advanpix(test_case)
            % Below a width of 1e-11 without Advanpix mp, the frame is computed in
            % double, with one warning per session: the second frame is warning-free.
            test_case.assumeTrue(isempty(which('mp')), ...
                'Advanpix mp is installed, so the fallback cannot be exercised.');
            clear('use_multiprecision');  % reset its once-per-session warning
            test_case.addTeardown(@clear, 'use_multiprecision');
            frame = {1e-12, -0.75 + 0.1i, [6, 4], 50, false, 'cpu'};
            depth_map = test_case.verifyWarning(@() generate_frame(frame{:}), ...
                'use_multiprecision:no_advanpix');
            test_case.verifyClass(depth_map, 'double');
            test_case.verifyEqual(size(depth_map), [4, 6]);
            test_case.verifyTrue(all(isfinite(depth_map(:)) | isnan(depth_map(:))));
            test_case.verifyFalse(all(isnan(depth_map(:))), 'frame should have escapes');
            test_case.verifyWarningFree(@() generate_frame(frame{:}));
        end

        function mp_frame_on_gpu_takes_cpu_path(test_case)
            % A frame computed in mp, below 1e-11 with mp installed or with an mp centre
            % passed in, takes the CPU path in gpu mode, with one warning per session
            % (B3.4). The stand-in mp is a subclass of double, which gpuArray would
            % take, so the warning is what shows the path; no GPU is needed.
            use_stand_in_mp(test_case);
            clear('generate_frame');  % reset its once-per-session warning
            test_case.addTeardown(@clear, 'generate_frame');
            center = -0.743643887037151 + 0.131825904205330i;
            frame = {1e-13, center, [12, 8], 20, false};
            depth_map = test_case.verifyWarning(@() generate_frame(frame{:}, 'gpu'), ...
                'generate_frame:gpu_multiprecision');
            test_case.verifyEqual(depth_map, generate_frame(frame{:}, 'cpu'), ...
                'the CPU path''s map');
            test_case.verifyFalse(all(isnan(depth_map(:))), 'frame should have escapes');
            test_case.verifyWarningFree(@() generate_frame(frame{:}, 'gpu'), ...
                'the warning is given once');
            % an mp centre above 1e-11 is computed in mp, so it takes the CPU path too
            clear('generate_frame');
            test_case.verifyWarning(@() generate_frame(1e-6, mp(center), [12, 8], 20, ...
                false, 'gpu'), 'generate_frame:gpu_multiprecision');
            % a double frame above 1e-11 is not in mp, so it stays on the GPU, if any
            if canUseGPU()
                clear('generate_frame');
                test_case.verifyWarningFree(@() generate_frame(1e-6, center, [12, 8], ...
                    20, false, 'gpu'));
            end
        end
    end
end

function depth = plain_depth(c, cap)
% PLAIN_DEPTH  Escape depth of c from z = 0, as GENERATE_FRAME's CPU path counts it.
%   Step index, from 0, of the first |z| > 2; NaN if none by step index cap.
    z = 0;
    depth = nan;
    for step = 0:cap
        z = z^2 + c;
        if abs(z) > 2
            depth = step;
            return
        end
    end
end
