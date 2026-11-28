function [file_path, frames_written] = write_movie(file_name, frame_rate, n_frames, ...
    render_frame, chunk_size, profile, progress)
% WRITE_MOVIE  Render a movie's frames in parallel and write them to a video file in blocks.
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame)
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size)
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size, ...
%       profile)
%   [file_path, frames_written] = write_movie(file_name, frame_rate, n_frames, ...
%       render_frame, chunk_size, profile, progress)
%
%   Opens a VideoWriter for file_name with the profile MOVIE_PROFILE chooses, 'MPEG-4'
%   where VideoWriter has it and 'Motion JPEG AVI', with a warning, where it has not, as
%   on Linux (B3.2), at frame_rate frames per second, then renders frames 1 to n_frames,
%   render_frame(k) for frame k, and writes them to the file in that order. VideoWriter
%   adds the profile's extension, so the file is movie.mp4 or movie.avi for 'movie', and
%   file_path says which. The frames are rendered in blocks of chunk_size consecutive
%   frames (MOVIE_CHUNKS), each block in a parfor loop, and each block is written before
%   the next is rendered, so at most one block of frames is held in memory, not the whole
%   movie (B2.29). The file is the same as from rendering every frame first and writing
%   them all at once: the same frames, in the same order, to the same encoder. The
%   writer is closed when write_movie returns, and also when it stops on an error, which
%   then leaves a playable file holding the blocks written before it.
%
%   If a progress function is given, it is called in the client after each block is
%   written, progress(frames_written, n_frames), so once per block, the last time with
%   frames_written equal to n_frames, and it can stop the movie there: if it returns
%   true, no further block is rendered, and the file is closed holding the frames
%   written so far, frames 1 to frames_written, playable, as after an error (O2.7).
%   Progress is reported a block at a time, not a frame at a time, so that it needs no
%   Parallel Computing Toolbox and is called in the same order everywhere.
%
%   The default chunk_size is 4 frames per worker of the parallel pool that the parfor
%   loops use (GCP, which starts one where parfor would), so that every worker has
%   several frames per block; with 10 workers, 40 frames, about 76 MB at 1100x600. With
%   no pool, or without the Parallel Computing Toolbox, the parfor loops run one frame
%   after another in the client, and the default is 4 frames.
%
% Inputs
%   file_name     movie file name without an extension, char, passed to VideoWriter,
%                 which adds the profile's: 'movie' writes movie.mp4 in the current
%                 folder, or movie.avi without MPEG-4
%   frame_rate    frames per second
%   n_frames      number of frames, positive integer
%   render_frame  function handle, k -> the image of frame k, an RGB array as IM2FRAME
%                 takes it (height-by-width-by-3, uint8 or double in [0, 1]); called on
%                 the parfor workers, so it must not rely on globals or figures there
%   chunk_size    optional: most frames rendered and held at once, positive integer
%   profile       optional: VideoWriter profile name, char; empty or omitted for
%                 MOVIE_PROFILE's choice
%   progress      optional: function handle, (frames_written, n_frames) -> stop, a
%                 logical scalar, true to stop after the block just written; empty or
%                 omitted for none (MOVIE_WAITBAR makes one that shows a waitbar)
% Output
%   file_path       full path of the file written, char, extension included
%   frames_written  number of frames in the file: n_frames, or fewer if progress
%                   stopped the movie
%
% See also MOVIE_PROFILE, MOVIE_CHUNKS, MOVIE_WAITBAR, MOVIE_WIDTHS, MANDELBROT_GUI,
%          VIDEOWRITER

    if nargin < 5 || isempty(chunk_size)
        chunk_size = 4 * pool_workers();
    end
    bounds = movie_chunks(n_frames, chunk_size);

    if nargin < 6 || isempty(profile)
        profile = movie_profile();  % MPEG-4, or Motion JPEG AVI with a warning (B3.2)
    end
    video = VideoWriter(file_name, profile);
    file_path = fullfile(video.Path, video.Filename);
    video.FrameRate = frame_rate;
    open(video);
    closer = onCleanup(@() close(video));  % on return and on error alike

    if nargin < 7
        progress = [];
    end
    frames_written = 0;
    for block = 1:size(bounds, 1)
        writeVideo(video, render_block(render_frame, bounds(block, 1), bounds(block, 2)));
        frames_written = bounds(block, 2);
        if ~isempty(progress) && progress(frames_written, n_frames)
            break  % stopped by the caller: the file keeps the blocks written (O2.7)
        end
    end
end

function frames = render_block(render_frame, first, last)
% RENDER_BLOCK  Render frames first to last in a parfor loop, as a struct array of frames.
%   frames = render_block(render_frame, first, last)
%
%   frames is new on every call, so a short block never carries frames over from a
%   longer one before it.
%
% Inputs
%   render_frame  function handle, k -> the image of frame k (see WRITE_MOVIE)
%   first, last   frame numbers of the block's first and last frame
% Output
%   frames        1-by-(last - first + 1) struct array from IM2FRAME, frame first first

    parfor offset = 1:last - first + 1
        frames(offset) = im2frame(render_frame(first + offset - 1));  %#ok<PFBNS> one handle
    end
end

function n_workers = pool_workers()
% POOL_WORKERS  Number of workers in the pool a parfor loop would use, at least 1.
%   n_workers = pool_workers()
%
%   GCP returns the current pool, or starts one if the parallel preferences let parfor
%   start one, so the pool asked about is the one the parfor loops then run on. With no
%   pool, or without the Parallel Computing Toolbox, parfor runs in the client: 1.
%
% Inputs
%   none
% Output
%   n_workers  number of pool workers, or 1 with no pool

    n_workers = 1;
    if ~isempty(ver('parallel')) && license('test', 'Distrib_Computing_Toolbox')
        pool = gcp();
        if ~isempty(pool)
            n_workers = pool.NumWorkers;
        end
    end
end
