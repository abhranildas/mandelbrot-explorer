function widths = movie_widths(start_width, zoom_exponent, movie_seconds, frame_rate)
% MOVIE_WIDTHS  Frame widths of a zoom movie: how many frames, and how wide each one is.
%   widths = movie_widths(start_width, zoom_exponent, movie_seconds, frame_rate)
%
%   The movie has round(movie_seconds * frame_rate) frames. The first is start_width
%   wide and each one after it is zoom_frac times the width of the one before, with
%   zoom_frac = 10^(-zoom_exponent / (n_frames - 1)), so the last frame is
%   10^zoom_exponent times narrower than the first: frame k is
%   start_width * zoom_frac^(k - 1) wide. A movie needs at least two frames, one to zoom
%   from and one to zoom to, so fewer is an error (movie_widths:too_few_frames).
%
% Inputs
%   start_width    width of the first frame, complex-plane units, positive
%   zoom_exponent  the movie's whole zoom, as a power of ten, from the first frame to the
%                  last: 1 makes the last frame a tenth the width of the first
%   movie_seconds  the movie's length, seconds
%   frame_rate     frames per second
% Output
%   widths         1-by-n_frames row vector of frame widths, complex-plane units, first
%                  frame first
%
% See also MANDELBROT_GUI, GENERATE_FRAME

    n_frames = round(movie_seconds * frame_rate);
    if ~(n_frames >= 2)
        error('movie_widths:too_few_frames', ...
            ['A movie of %g s at %g frames per second has %d frames; it needs at ', ...
            'least 2.'], movie_seconds, frame_rate, n_frames);
    end
    zoom_frac = 10^(-zoom_exponent / (n_frames - 1));
    widths = zoom_frac.^(0:n_frames - 1) * start_width;
end
