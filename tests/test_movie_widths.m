classdef test_movie_widths < mandelbrot_test_case
% TEST_MOVIE_WIDTHS  Tests for MOVIE_WIDTHS, the frame count and zoom schedule of Make Movie's movie.
%   results = runtests('tests/test_movie_widths.m')
%
%   The movie must have round(movie_seconds * frame_rate) frames, the first start_width
%   wide, each the same fraction of the one before, and the last 10^zoom_exponent times
%   narrower than the first (B2.16); fewer than 2 frames is an error.
%
% See also MOVIE_WIDTHS, TEST_MANDELBROT_GUI, MANDELBROT_TEST_CASE

    methods (Test)
        function frame_count_is_seconds_times_rate(test_case)
            % {movie_seconds, frame_rate, frames}
            cases = {2, 30, 60; 60, 30, 1800; 0.2, 30, 6; 0.05, 30, 2; 0.11, 30, 3; ...
                1.7, 24, 41; 1 / 15, 30, 2};
            for k = 1:size(cases, 1)
                [seconds, rate, expected] = cases{k, :};
                test_case.verifySize(movie_widths(5, 1, seconds, rate), [1, expected], ...
                    sprintf('%g s at %g frames per second', seconds, rate));
            end
        end

        function first_frame_is_start_and_each_shrinks_by_one_factor(test_case)
            for setting = {5, 0.5, 2; 0.05, 1, 0.2; 3e-7, 15, 60; 1, 2.5, 0.1}'
                [start, zoom, seconds] = setting{:};
                widths = movie_widths(start, zoom, seconds, 30);
                n_frames = round(seconds * 30);
                label = sprintf('start %g, 10^%g over %g s', start, zoom, seconds);
                factor = 10^(-zoom / (n_frames - 1));
                test_case.verifyEqual(widths(1), start, label);
                test_case.verifyEqual(widths, start * factor.^(0:n_frames - 1), ...
                    'RelTol', 4 * eps, label);
                test_case.verifyEqual(widths(end), start * 10^-zoom, 'RelTol', 1e-12, label);
                test_case.verifyEqual(widths(2:end) ./ widths(1:end - 1), ...
                    repmat(factor, 1, n_frames - 1), 'RelTol', 1e-12, label);
            end
        end

        function two_frames_zoom_by_the_whole_exponent(test_case)
            test_case.verifyEqual(movie_widths(5, 1, 0.05, 30), [5, 0.5], 'RelTol', eps);
        end

        function fewer_than_two_frames_is_an_error(test_case)
            for seconds = [0.04, 1 / 30, 0.01, 0]
                test_case.verifyError(@() movie_widths(5, 1, seconds, 30), ...
                    'movie_widths:too_few_frames', sprintf('%g s', seconds));
            end
        end
    end
end
