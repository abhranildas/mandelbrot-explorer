classdef test_smooth_depth < mandelbrot_test_case
% TEST_SMOOTH_DEPTH  Tests for the continuous escape depth: SMOOTH_DEPTH and FRAME_VALUES.
%   results = runtests('tests/test_smooth_depth.m')
%
%   SMOOTH_DEPTH must give the normalised iteration count of a point worked by hand,
%   NaN for the interior, and, for points within |c| <= 2, a value never half a step
%   below the integer depth and nearly always at most a step above it. GENERATE_FRAME's
%   second output must leave its first as it is with one output, on the CPU, the GPU
%   and by perturbation; must be NaN wherever the integer map two levels deeper is, cut
%   at its least value plus depth_levels, and NaN, not 0, in log colour where it is
%   NaN; must come out the same from call to call, and the same on the CPU as on the
%   GPU: to the bit on the direct path, and by perturbation, where the GPU takes the
%   steps after the escape in one kernel, NaN in the same places and within a rounding
%   step, 1e-15 relative; and must be continuous across the integer contours: along a fine
%   line through a frame, where
%   the integer depth steps by one between neighbouring samples, the continuous depth
%   steps by about as much as its neighbouring steps, not by one, at a shallow view and
%   at a deep one by perturbation. FRAME_VALUES must be that second output, in log
%   colour, in 'smooth' mode, and the first in 'layered' mode. GPU tests
%   need canUseGPU() and are filtered without it.
%
% See also SMOOTH_DEPTH, FRAME_VALUES, GENERATE_FRAME, PERTURBATION_FRAME,
%          MANDELBROT_TEST_CASE

    properties (TestParameter)
        % {width, centre}: a shallow frame on the direct path, a deep one by perturbation
        view = struct('shallow', {{3, -0.5}}, 'deep', {{1e-30, string({'3e-31', '1'})}})
    end

    methods (Test)
        function hand_worked_point(test_case)
            % c = 1: 1, 2, 5 escapes at step index 2; then 26, 677, 458330 > 2^16
            nu = smooth_depth(1, 0, 5, 0, 2);
            test_case.verifyEqual(nu, 2 + 3 + 1 - log2(log2(458330)), 'AbsTol', 1e-12);
            nu = smooth_depth([1, 0], [0, 0], [5, NaN], [0, NaN], [2, NaN]);
            test_case.verifyEqual(isnan(nu), [false, true], 'the interior is NaN');
        end

        function within_a_step_of_the_integer_depth(test_case)
            [depths, values] = generate_frame(4, 0, [200, 200], 60, 0, 'cpu');
            [x, y] = frame_grid(0, 4, [200, 200]);
            inside = (x.^2 + y'.^2 <= 4) & ~isnan(values);
            offsets = values(inside) - depths(inside);
            test_case.verifyGreaterThan(min(offsets), -0.45, 'never half a step below');
            test_case.verifyGreaterThan(mean(offsets <= 1.1), 0.95, ...
                'nearly always at most a step above');
        end

        function integer_map_unchanged_by_the_second_output(test_case, view)
            [width, center] = view{:};
            modes = {'cpu'};
            if canUseGPU()
                modes{end + 1} = 'gpu';
            end
            for mode = modes
                for log_colour = [0, 1]
                    label = sprintf('%s, log_colour %d', mode{1}, log_colour);
                    alone = generate_frame(width, center, [48, 32], 30, log_colour, mode{1});
                    [depths, values] = generate_frame(width, center, [48, 32], 30, ...
                        log_colour, mode{1});
                    test_case.verifyTrue(isequaln(alone, depths), label);
                    deeper = generate_frame(width, center, [48, 32], 32, log_colour, ...
                        mode{1});  % the levels the continuous depths run to
                    test_case.verifyTrue(all(isnan(values(isnan(deeper)))), ...
                        [label, ': NaN wherever the integer map two levels on is']);
                    if log_colour
                        test_case.verifyTrue(isequaln(values, frame_values(width, ...
                            center, [48, 32], 30, 'smooth', mode{1})), ...
                            [label, ': FRAME_VALUES''s, smooth']);
                        test_case.verifyTrue(isequaln(depths, frame_values(width, ...
                            center, [48, 32], 30, 'layered', mode{1})), ...
                            [label, ': FRAME_VALUES''s, layered']);
                    end
                end
            end
        end

        function cut_at_the_least_value_plus_depth_levels(test_case, view)
            [width, center] = view{:};
            values = smooth_map(width, center, [60, 40], 25, 0, 'cpu');
            test_case.verifyLessThanOrEqual(max(values(:)), min(values(:)) + 25);
            logs = smooth_map(width, center, [60, 40], 25, 1, 'cpu');
            expected = log(max(values, 0) + 1);
            expected(isnan(values)) = NaN;  % max(NaN, 0) is 0
            test_case.verifyEqual(logs, expected, 'log colour');
            test_case.verifyTrue(all(isnan(smooth_map(0.01, -0.1, [60, 40], 25, 1, ...
                'cpu', [], 10)), 'all'), 'a frame inside the set: all NaN in log colour');
        end

        function deterministic_and_the_same_on_cpu_and_gpu(test_case, view)
            [width, center] = view{:};
            first = smooth_map(width, center, [60, 40], 50, 0, 'cpu');
            test_case.verifyTrue(isequaln(first, smooth_map(width, center, [60, 40], ...
                50, 0, 'cpu')), 'the same twice');
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            on_gpu = smooth_map(width, center, [60, 40], 50, 0, 'gpu');
            if width > 1e-10  % the direct path
                test_case.verifyTrue(isequaln(on_gpu, first), 'CPU and GPU, to the bit');
            else  % by perturbation: the GPU kernel may fuse a multiply and an add
                test_case.verifyEqual(isnan(on_gpu), isnan(first), 'CPU and GPU: NaN alike');
                test_case.verifyEqual(on_gpu, first, 'RelTol', 1e-15, ...
                    'CPU and GPU, within a rounding step');
            end
        end

        function continuous_across_the_integer_contours(test_case, view)
            % excess of the step across a single-step contour over its neighbouring steps:
            % about 0 for a continuous map, 1 for the integer map
            [width, center] = view{:};
            [depths, values] = generate_frame(width, center, [8000, 1], 50, 0, 'cpu');
            depth_step = abs(diff(depths));
            value_step = abs(diff(values));
            k = find(depth_step == 1);
            k = k(k > 1 & k < numel(depth_step));
            k = k(depth_step(k - 1) == 0 & depth_step(k + 1) == 0 & ~isnan(value_step(k)));
            test_case.assertGreaterThan(numel(k), 10, 'contours crossed');
            excess = value_step(k) - (value_step(k - 1) + value_step(k + 1)) / 2;
            test_case.verifyLessThan(median(abs(excess)), 1e-2, 'typical contour');
            test_case.verifyLessThan(prctile(abs(excess), 90), 0.1, 'nearly every contour');
        end
    end
end

function values = smooth_map(varargin)
% SMOOTH_MAP  GENERATE_FRAME's second output alone, its continuous depths, for any inputs.
    [~, values] = generate_frame(varargin{:});
end
