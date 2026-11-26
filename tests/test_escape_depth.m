classdef test_escape_depth < mandelbrot_test_case
% TEST_ESCAPE_DEPTH  Unit tests for ESCAPE_DEPTH, the per-pixel GPU kernel, run on the CPU.
%   results = runtests('tests/test_escape_depth.m')
%
%   Known points of the Mandelbrot iteration, checked against the kernel called
%   directly with scalar arguments. The CPU path of GENERATE_FRAME starts each orbit at
%   z = 0 and the kernel at z = c (B1.1), so every check that depends on the start is
%   either written loosely enough to hold under both, or is pending B1.1.
%
% See also ESCAPE_DEPTH, TEST_GENERATE_FRAME, MANDELBROT_TEST_CASE

    methods (Test)
        function origin_never_escapes(test_case)
            % c = 0 is a fixed point: z stays 0 forever
            for log_colour = [false, true]
                test_case.verifyTrue(isnan(escape_depth(0, 0, 1000, log_colour)));
            end
        end

        function minus_one_never_escapes(test_case)
            % c = -1 falls into the cycle 0, -1, 0, -1, ...
            for log_colour = [false, true]
                test_case.verifyTrue(isnan(escape_depth(-1, 0, 1000, log_colour)));
            end
        end

        function far_point_escapes_on_first_step(test_case)
            % |c| > 2 escapes on step 0 whether the orbit starts at 0 or at c
            for c = [3, -2.5, 2.1i, 1.6 - 1.6i]
                test_case.verifyEqual(escape_depth(real(c), imag(c), 100, false), 0);
                test_case.verifyEqual(escape_depth(real(c), imag(c), 100, true), 0);
            end
        end

        function just_outside_cusp_escapes_late(test_case)
            % Just right of the main cardioid's cusp, c = 1/4 + epsilon escapes after
            % about pi / sqrt(epsilon) steps; both starts give about the same count.
            depths = zeros(1, 2);
            epsilons = [1e-4, 1e-5];
            for k = 1:2
                expected = pi / sqrt(epsilons(k));
                depths(k) = escape_depth(0.25 + epsilons(k), 0, 1e6, false);
                test_case.verifyGreaterThan(depths(k), 0.9 * expected);
                test_case.verifyLessThan(depths(k), 1.1 * expected);
            end
            test_case.verifyGreaterThan(depths(2), depths(1));
        end

        function cap_stops_the_iteration(test_case)
            % c = 1/4 + 1e-4 escapes near step 310, well clear of both caps below
            c = 0.25 + 1e-4;
            test_case.verifyTrue(isnan(escape_depth(c, 0, 250, false)));
            test_case.verifyFalse(isnan(escape_depth(c, 0, 400, false)));
        end

        function log_colour_is_log_of_depth(test_case)
            for c = [0.3, -0.75 + 0.2i, 0.25 + 1e-3, 3]
                depth = escape_depth(real(c), imag(c), 1000, false);
                test_case.verifyEqual(escape_depth(real(c), imag(c), 1000, true), ...
                    log(depth + 1));
            end
        end

        function one_escapes_at_step_two(test_case)
            pending_bug(test_case, 'B1.1', ...
                'escape_depth starts at z = 0 like the CPU path, so c = 1 escapes at step 2');
            % From z = 0: z1 = 1, z2 = 2 (not > 2), z3 = 5, so step index 2 counting from
            % 0, as GENERATE_FRAME's CPU path reports it. From z = c today it is 1.
            test_case.verifyEqual(escape_depth(1, 0, 100, false), 2);
        end
    end
end
