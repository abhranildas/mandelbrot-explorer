function bounds = movie_chunks(n_frames, chunk_size)
% MOVIE_CHUNKS  Split a movie's frames into consecutive blocks of at most chunk_size frames.
%   bounds = movie_chunks(n_frames, chunk_size)
%
%   Frames 1 to n_frames are cut, in order, into blocks of chunk_size frames each, the
%   last block holding what is left over, so every frame is in exactly one block and the
%   blocks, read top to bottom, run through the frames in order. WRITE_MOVIE renders one
%   block at a time and writes it before rendering the next, which is what bounds its
%   memory (B2.29). No frames gives no blocks. n_frames must be a non-negative integer
%   and chunk_size a positive integer (movie_chunks:invalid_input).
%
% Inputs
%   n_frames    number of frames in the movie, non-negative integer
%   chunk_size  most frames in one block, positive integer
% Output
%   bounds      n_blocks-by-2 matrix, one row [first, last] per block, the frame
%               numbers of its first and last frame; n_blocks is
%               ceil(n_frames / chunk_size), and bounds is 0-by-2 for no frames
%
% See also WRITE_MOVIE, MANDELBROT_GUI, MANDELBROT

    is_count = @(value, least) isnumeric(value) && isscalar(value) && isreal(value) ...
        && value >= least && value == round(value) && isfinite(value);
    if ~is_count(n_frames, 0) || ~is_count(chunk_size, 1)
        error('movie_chunks:invalid_input', ['n_frames must be a non-negative integer ', ...
            'and chunk_size a positive integer.']);
    end
    first = (1:chunk_size:n_frames)';
    bounds = [first, min(first + chunk_size - 1, n_frames)];
end
