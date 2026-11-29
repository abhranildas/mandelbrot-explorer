function [file_path, frames_written] = write_movie(file_name, frame_rate, n_frames, ...
    render_frame, chunk_size, profile, progress, in_client)
% WRITE_MOVIE  Render a movie's frames in parallel and encode them to a video file in blocks.
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame)
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size)
%   file_path = write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size, ...
%       profile)
%   [file_path, frames_written] = write_movie(file_name, frame_rate, n_frames, ...
%       render_frame, chunk_size, profile, progress)
%   [file_path, frames_written] = write_movie(..., progress, in_client)
%
%   Renders frames 1 to n_frames, render_frame(k) for frame k, and encodes them, in that
%   order, at frame_rate frames per second, with the profile MOVIE_PROFILE chooses:
%   'H.264 (ffmpeg)' where an ffmpeg with libx264 is found (FIND_FFMPEG), and 'Motion
%   JPEG AVI' otherwise. The file is file_name with the profile's extension, movie.mp4
%   or movie.avi for 'movie', and file_path says which, in full.
%
%   With 'H.264 (ffmpeg)' the frames are streamed, as raw 8-bit RGB, into the standard
%   input of an ffmpeg process (java.lang.ProcessBuilder), which encodes them with
%   libx264 at CRF 10, preset slow, adaptive quantisation mode 3 (aq-mode 3), as
%   yuv420p, the pixel format every player decodes, and with the index at the front of
%   the file (+faststart) so it plays as it downloads. aq-mode 3 spends more bits on
%   dark, flat areas, where x264 would otherwise flatten the fine grain of
%   DITHER_FRAME, which frames in continuous colour are rounded to 8 bits with, back
%   into bands. On a dark Ember gradient in Seahorse Valley the bands' blurred luma
%   error, against the frames before rounding, fell from 0.21 levels, rounded, to 0.16
%   dithered and 0.154 with aq-mode 3, where near-lossless coding (CRF 1) keeps 0.14;
%   the file grew 1.7 times for the grain, and aq-mode 3 1.14 times more, nothing on a
%   busy deep zoom, which the grain grew 1.16 times. -tune grain gave 0.148 but grew
%   the files 1.35 times more; the rest is the rounding of RGB to 8-bit YUV, which only
%   ffmpeg's zscale could dither, and not every build has it. Its colour matrix is the
%   one decoders assume for the frame's size, so
%   the colours come back as they were: BT.709, tagged as such, for a frame more than
%   576 pixels tall, and ffmpeg's default, BT.601, untagged, for a smaller one.
%   Windows' own decoder, which VideoReader uses, decodes a 601 tag wrongly, and ignores
%   a 709 tag on a small frame. Its messages go to a temporary log file, so its error
%   stream can never fill and stall it, and are given in the error if it fails. yuv420p
%   needs an even width and height, so a frame of odd size is padded, not scaled, by
%   one black row or column at the bottom or right. Streaming keeps the
%   frames exact, with no lossy or temporary file between MATLAB and the encoder. On a
%   deep zoom at 1100x600 its luma is about 12 dB closer to the frames than
%   VideoWriter's own MPEG-4, whose encoder caps the bit rate (MOVIE_PROFILE); yuv420p
%   halves the colour resolution, which holds the RGB error at the colormap's sharp
%   colour edges near that of Motion JPEG. With 'Motion JPEG AVI', or any other
%   VideoWriter profile named, the frames go to a VideoWriter, at Quality 100 where the
%   profile has a Quality.
%
%   The frames are rendered in blocks of chunk_size consecutive frames (MOVIE_CHUNKS),
%   each block in a parfor loop, and each block is written before the next is rendered,
%   so at most one block of frames is held in memory, not the whole movie (B2.29). The
%   file is the same as from rendering every frame first and writing them all at once:
%   the same frames, in the same order, to the same encoder. The file is closed when
%   write_movie returns, and also when it stops on an error, which then leaves a
%   playable file holding the blocks written before it: ffmpeg's input is closed, and
%   it finishes the file with the frames it has.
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
%   With in_client true, each block is rendered in the client instead, frame by frame,
%   in order, which a render_frame that keeps state from one frame to the next needs,
%   such as KEYFRAME_RENDERER's, which holds the keyframes the frames are cut from;
%   the default chunk_size is then 8 frames, and no pool is started.
%
% Inputs
%   file_name     movie file name without an extension, char; the profile's extension
%                 is added: 'movie' writes movie.mp4 in the current folder, or movie.avi
%                 without ffmpeg
%   frame_rate    frames per second
%   n_frames      number of frames, positive integer
%   render_frame  function handle, k -> the image of frame k, an RGB array as IM2FRAME
%                 takes it (height-by-width-by-3, uint8 or double in [0, 1]); called on
%                 the parfor workers, so it must not rely on globals or figures there
%   chunk_size    optional: most frames rendered and held at once, positive integer
%   profile       optional: 'H.264 (ffmpeg)', or a VideoWriter profile name, char;
%                 empty or omitted for MOVIE_PROFILE's choice
%   progress      optional: function handle, (frames_written, n_frames) -> stop, a
%                 logical scalar, true to stop after the block just written; empty or
%                 omitted for none (MOVIE_WAITBAR makes one that shows a waitbar)
%   in_client     optional, default false: true to render the frames in the client, in
%                 order, not in parfor loops
% Output
%   file_path       full path of the file written, char, extension included
%   frames_written  number of frames in the file: n_frames, or fewer if progress
%                   stopped the movie
%
% See also MOVIE_PROFILE, FIND_FFMPEG, MOVIE_CHUNKS, MOVIE_WAITBAR, MOVIE_WIDTHS,
%          KEYFRAME_RENDERER, MANDELBROT, VIDEOWRITER

    if nargin < 8 || isempty(in_client)
        in_client = false;
    end
    if nargin < 5 || isempty(chunk_size)
        if in_client
            chunk_size = 8;
        else
            chunk_size = 4 * pool_workers();
        end
    end
    bounds = movie_chunks(n_frames, chunk_size);

    if nargin < 6 || isempty(profile)
        profile = movie_profile();  % H.264 by ffmpeg, or Motion JPEG AVI with a notice
    end
    if strcmp(profile, 'H.264 (ffmpeg)')
        ffmpeg = find_ffmpeg();
        if isempty(ffmpeg)
            error('write_movie:no_ffmpeg', ['No ffmpeg with H.264 (libx264) found for ', ...
                'the profile ''H.264 (ffmpeg)''.']);
        end
        writer = ffmpeg_writer(ffmpeg, full_path([file_name, '.mp4']), frame_rate);
    else
        writer = video_writer(file_name, profile, frame_rate);
    end
    file_path = writer.file_path;
    closer = onCleanup(writer.close);  % on an error: a playable file, the blocks so far

    if nargin < 7
        progress = [];
    end
    frames_written = 0;
    for block = 1:size(bounds, 1)
        writer.write(render_block(render_frame, bounds(block, 1), bounds(block, 2), ...
            in_client));
        frames_written = bounds(block, 2);
        if ~isempty(progress) && progress(frames_written, n_frames)
            break  % stopped by the caller: the file keeps the blocks written (O2.7)
        end
    end
    writer.close();  % here, so that a failure to finish the file is an error
end

function writer = video_writer(file_name, profile, frame_rate)
% VIDEO_WRITER  A movie writer on a VideoWriter: Motion JPEG AVI, or another profile.
%   writer = video_writer(file_name, profile, frame_rate)
%
%   Opens a VideoWriter for file_name with profile, at frame_rate and, where the profile
%   has a Quality, at Quality 100. VideoWriter adds the profile's extension.
%
% Inputs
%   file_name   movie file name without an extension, char
%   profile     VideoWriter profile name, char
%   frame_rate  frames per second
% Output
%   writer      struct: file_path, the file's full path, char; write, a function
%               handle taking a struct array of frames from IM2FRAME; close, a function
%               handle with no inputs, which closes the file, and may be called again

    video = VideoWriter(file_name, profile);
    video.FrameRate = frame_rate;
    if isprop(video, 'Quality')
        video.Quality = 100;
    end
    open(video);
    writer = struct('file_path', fullfile(video.Path, video.Filename), ...
        'write', @(frames) writeVideo(video, frames), 'close', @() close(video));
end

function writer = ffmpeg_writer(ffmpeg, file_path, frame_rate)
% FFMPEG_WRITER  A movie writer that streams frames into ffmpeg, which encodes H.264.
%   writer = ffmpeg_writer(ffmpeg, file_path, frame_rate)
%
%   ffmpeg is started with the first frame, whose size it needs, and reads raw RGB24
%   frames from its standard input (see WRITE_MOVIE for its settings); its output and
%   error streams go to a temporary log file. Closing the writer closes ffmpeg's
%   input, which makes it finish the file with the frames it has, waits for it, and
%   deletes the log; if ffmpeg failed, while writing or finishing, the error
%   write_movie:ffmpeg_failed gives its log. Closing again does nothing.
%
% Inputs
%   ffmpeg      full path of the ffmpeg executable, char
%   file_path   full path of the .mp4 file to write, char
%   frame_rate  frames per second
% Output
%   writer      struct: file_path; write, a function handle taking a struct array of
%               frames from IM2FRAME; close, a function handle with no inputs

    process = [];  % the running ffmpeg, a java.lang.Process, once started
    input = [];  % its standard input, buffered
    log_file = [tempname(), '.log'];
    writer = struct('file_path', file_path, 'write', @write_frames, ...
        'close', @close_ffmpeg);

    function write_frames(frames)
        for frame = frames
            if isempty(process)
                start_ffmpeg(size(frame.cdata, 2), size(frame.cdata, 1))
            end
            % rows of RGB triples, top row first, as rawvideo rgb24 is laid out
            bytes = typecast(reshape(permute(frame.cdata, [3, 2, 1]), 1, []), 'int8');
            try
                input.write(bytes);
            catch failure
                close_ffmpeg()  % gives ffmpeg's own message if it stopped
                rethrow(failure)
            end
        end
    end

    function start_ffmpeg(width, height)
        % the colour matrix decoders assume for the frame's height (see WRITE_MOVIE)
        filters = 'pad=ceil(iw/2)*2:ceil(ih/2)*2';
        colour = {};
        if height > 576
            filters = [filters, ',scale=out_color_matrix=bt709'];
            colour = {'-colorspace', 'bt709', '-color_primaries', 'bt709', ...
                '-color_trc', 'bt709'};
        end
        command = [{ffmpeg, '-hide_banner', '-loglevel', 'error', '-y', ...
            '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', sprintf('%dx%d', width, height), ...
            '-framerate', sprintf('%g', frame_rate), '-i', '-', ...
            '-vf', filters, ...
            '-c:v', 'libx264', '-preset', 'slow', '-crf', '10', '-aq-mode', '3', ...
            '-pix_fmt', 'yuv420p'}, ...
            colour, {'-movflags', '+faststart', file_path}];
        builder = java.lang.ProcessBuilder(command);
        builder.redirectErrorStream(true);
        builder.redirectOutput(java.io.File(log_file));
        process = builder.start();
        input = java.io.BufferedOutputStream(process.getOutputStream(), 2 ^ 20);
    end

    function close_ffmpeg()
        if isempty(process)
            return
        end
        running = process;
        process = [];
        try
            input.close();  % ffmpeg finishes the file with the frames it has
        catch
            % ffmpeg has already stopped: its exit status and log say why
        end
        status = running.waitFor();
        messages = '';
        if isfile(log_file)
            messages = strtrim(fileread(log_file));
            delete(log_file);
        end
        if status ~= 0
            error('write_movie:ffmpeg_failed', 'ffmpeg stopped with status %d: %s', ...
                status, messages);
        end
    end
end

function file_path = full_path(file_path)
% FULL_PATH  file_path made absolute from the current folder, if it is relative.
%   file_path = full_path(file_path)
%
% Inputs
%   file_path  a file path, char, absolute or relative to the current folder
% Output
%   file_path  the absolute path, char

    if ~java.io.File(file_path).isAbsolute()
        file_path = fullfile(pwd, file_path);
    end
end

function frames = render_block(render_frame, first, last, in_client)
% RENDER_BLOCK  Render frames first to last, in a parfor loop or in the client, as frames.
%   frames = render_block(render_frame, first, last, in_client)
%
%   frames is new on every call, so a short block never carries frames over from a
%   longer one before it. With in_client, the frames are rendered in the client, one
%   after another, in order. A frame rendered in continuous colour, double or
%   single, is rounded to 8 bits with DITHER_FRAME's grain, seeded with its number,
%   in the client; an 8-bit one is kept as it is.
%
% Inputs
%   render_frame  function handle, k -> the image of frame k (see WRITE_MOVIE)
%   first, last   frame numbers of the block's first and last frame
%   in_client     logical: render in the client, in order, rather than in parfor
% Output
%   frames        1-by-(last - first + 1) struct array from IM2FRAME, frame first first

    images = cell(1, last - first + 1);
    if in_client
        for offset = 1:last - first + 1
            images{offset} = render_frame(first + offset - 1);
        end
    else
        parfor offset = 1:last - first + 1
            images{offset} = render_frame(first + offset - 1);  %#ok<PFBNS> one handle
        end
    end
    % in the client, so the workers need no function of the repo's
    frames = repmat(struct('cdata', [], 'colormap', []), 1, numel(images));
    for offset = 1:numel(images)
        frames(offset) = im2frame(dither_frame(images{offset}, first + offset - 1));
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
