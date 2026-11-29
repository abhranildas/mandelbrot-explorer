classdef test_dither_frame < mandelbrot_test_case
% TEST_DITHER_FRAME  Tests for DITHER_FRAME.
%   results = runtests('tests/test_dither_frame.m')
%
%   DITHER_FRAME must give the same 8-bit frame every time for the same frame number,
%   a different grain for another, and keep every pixel within one level of plain
%   rounding, its three channels moved alike, within 0 to 255. Its grain must average
%   out: over a slow gradient, a frame's columns' means must follow the gradient to a
%   tenth of a level, where plain rounding steps by half a level. An 8-bit frame must
%   come back as it is.
%
% See also DITHER_FRAME, WRITE_MOVIE, MANDELBROT_TEST_CASE

    methods (Test)
        function dither_is_deterministic_and_varies_by_frame(test_case)
            rgb = repmat(linspace(0, 1, 40), 30, 1, 3);
            first = dither_frame(rgb, 7);
            test_case.verifyClass(first, 'uint8');
            test_case.verifyEqual(dither_frame(rgb, 7), first, 'the same frame again');
            test_case.verifyNotEqual(dither_frame(rgb, 8), first, 'another frame''s grain');
        end

        function dither_stays_within_a_level_of_rounding(test_case)
            stream = RandStream('mt19937ar', 'Seed', 1);
            rgb = rand(stream, 50, 60, 3);
            rgb(:, 31:60, :) = repmat(rgb(:, 31:60, 1), 1, 1, 3);  % grey on the right
            rgb(1, :, :) = 0;  % clipped at the ends
            rgb(2, :, :) = 1;
            rounded = double(uint8(round(255 * rgb)));
            for k = [0, 1, 99, 2700]
                difference = double(dither_frame(rgb, k)) - rounded;
                test_case.verifyLessThanOrEqual(abs(difference), 1, sprintf('frame %d', k));
                test_case.verifyEqual(difference(:, 31:60, 2), difference(:, 31:60, 1), ...
                    'the same noise in every channel: a grey stays grey');
            end
        end

        function grain_averages_to_the_gradient(test_case)
            % a dark gradient of 2 levels over 400 columns: rounding makes 3 flat bands
            levels = linspace(20, 22, 400);
            rgb = repmat(levels / 255, 300, 1, 3);
            dithered = double(dither_frame(rgb, 3));
            column_means = mean(dithered(:, :, 1), 1);
            test_case.verifyLessThan(max(abs(movmean(column_means, 9) - levels)), 0.1, ...
                'the grain''s column means follow the gradient');
            rounded = double(uint8(round(255 * rgb(1, :, 1))));
            test_case.verifyGreaterThan(max(abs(rounded - levels)), 0.45, ...
                'where plain rounding is up to half a level off');
        end

        function eight_bit_frames_are_kept(test_case)
            frame = uint8(randi([0, 255], 8, 9, 3));
            test_case.verifyEqual(dither_frame(frame, 4), frame);
        end
    end
end
