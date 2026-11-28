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
%   frame's shallowest escape. deep_frame_takes_perturbation_path checks that a frame
%   too deep for double is PERTURBATION_FRAME's, and the tests after it the reference
%   orbit passed in, the 1e-290 floor and the default search cap's growth with depth;
%   TEST_PERTURBATION checks the deep path itself. GPU tests need canUseGPU() and are
%   filtered without it. Frames are a few dozen pixels, so the class runs in seconds.
%
% See also GENERATE_FRAME, FRAME_GRID, TEST_ESCAPE_DEPTH, TEST_PERTURBATION,
%          MANDELBROT_TEST_CASE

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

        function deep_frame_takes_perturbation_path(test_case)
            % A frame too deep for double (USE_PERTURBATION) is the map of
            % PERTURBATION_FRAME about the centre's orbit, in log colour too, and has
            % escapes; a centre given as text is the same frame as its double.
            center = -0.743643887037151 + 0.131825904205330i;
            frame = {1e-13, center, [12, 8], 20};
            test_case.assertTrue(use_perturbation(center, 1e-13, [12, 8]));
            depth_map = generate_frame(frame{:}, false, 'cpu', [], 3000);
            reference = reference_orbit(center, frame_spacing(1e-13, [12, 8]), 3000 + 21);
            test_case.verifyEqual(depth_map, perturbation_frame(reference, 1e-13, ...
                [12, 8], 20, 'cpu', 0, 3000));
            test_case.verifyFalse(all(isnan(depth_map(:))), 'frame should have escapes');
            test_case.verifyEqual(generate_frame(frame{:}, true, 'cpu', [], 3000), ...
                log(depth_map + 1));
            test_case.verifyEqual(generate_frame(1e-13, center_parts(center), [12, 8], 20, ...
                false, 'cpu', [], 3000), depth_map, 'the centre as text');
        end

        function reference_passed_in_is_used_only_if_it_fits(test_case)
            % A reference orbit of this centre, precise and long enough, gives the
            % frame computed without one; one of another centre, too coarse or too
            % short is not used, and the frame is the same.
            center = "-0.74364388703715870475 + 0.13182590420531197049i";
            frame = {1e-18, center, [12, 8], 20, false, 'cpu', [], 6000};
            expected = generate_frame(frame{:});
            spacing = frame_spacing(1e-18, [12, 8]);
            references = {
                reference_orbit(center, spacing / 100, 1e4), 'a deeper, longer orbit'
                reference_orbit(-0.75 + 0.1i, spacing, 1e4), 'another centre'
                reference_orbit(center, spacing * 1e6, 1e4), 'too coarse'
                reference_orbit(center, spacing, 10), 'too short'};
            for k = 1:size(references, 1)
                test_case.verifyEqual(generate_frame(frame{:}, references{k, 1}), ...
                    expected, references{k, 2});
            end
        end

        function too_deep_is_refused(test_case)
            % below 1e-290 the pixel offsets would underflow double
            test_case.verifyError(@() generate_frame(1e-291, 0.1i, [4, 3], 20, false, ...
                'cpu'), 'generate_frame:too_deep');
        end

        function default_search_depth_grows_with_depth(test_case)
            % 10000 down to 1e-10, as before there was a deep path, then 1000 a decade
            test_case.verifyEqual(arrayfun(@default_search_depth, ...
                [5, 1e-6, 1e-10, 1e-20, 1e-100, 1e-290]), ...
                [1e4, 1e4, 1e4, 2e4, 1e5, 2.9e5]);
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
