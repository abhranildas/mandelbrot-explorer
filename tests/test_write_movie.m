classdef test_write_movie < mandelbrot_test_case
% TEST_WRITE_MOVIE  Tests for WRITE_MOVIE, MOVIE_CHUNKS, MOVIE_PROFILE and FIND_FFMPEG.
%   results = runtests('tests/test_write_movie.m')
%
%   MOVIE_CHUNKS must cut frames 1 to n_frames into consecutive blocks of at most
%   chunk_size frames, every frame in exactly one block, in order. WRITE_MOVIE must write
%   every frame once, in order, across blocks, whatever the block size, including a short
%   last block, and give the same movie for any block size; and it must close the file
%   when a frame fails, leaving the blocks written before it (B2.29). It must call its
%   progress function once after each block, with the frames written so far and the
%   movie's length, and stop after the block where that function returns true, leaving
%   a closed file with the frames written up to there (O2.7). Each movie test but the
%   progress count runs twice: with the profile WRITE_MOVIE chooses on this machine,
%   H.264 by ffmpeg where FIND_FFMPEG finds one, and with Motion JPEG AVI, the fallback
%   where it does not, so both are tested here wherever ffmpeg is installed; each checks
%   that WRITE_MOVIE returns the full path of the file it wrote, with that profile's
%   extension. Where ffmpeg is found, FIND_FFMPEG must return a working one with
%   libx264, the same on a second call; an H.264 movie of Mandelbrot frames, one of
%   them of odd size, must decode (VIDEOREADER) to the frames rendered, above 38 dB
%   PSNR in luma, where blur and blocking show, and above 28 dB in RGB, which yuv420p's
%   halved colour resolution holds down at the colormap's sharp colour edges, with the
%   right frame count, size (padded to even) and 30 frames per second;
%   and an ffmpeg that cannot write its file must give the error
%   write_movie:ffmpeg_failed. MOVIE_PROFILE must choose H.264 when given an ffmpeg,
%   and Motion JPEG AVI without one, warning movie_profile:no_ffmpeg once a session;
%   and with a temporary FIND_FFMPEG that finds none first on the path, WRITE_MOVIE
%   must write an .avi, at Quality 100, closer to the frames than VideoWriter's
%   default Quality 75, and warn once. The movies are small
%   synthetic ones, 64 by 48 pixels, made of builtins only, so the frames need no repo
%   function on the parfor workers; they are written in a temporary folder. Their parfor
%   loops open a parallel pool if there is none, and the class closes that pool again
%   when it ends.
%
% See also WRITE_MOVIE, MOVIE_CHUNKS, MOVIE_PROFILE, FIND_FFMPEG, TEST_MOVIE_WAITBAR,
%          TEST_MANDELBROT_GUI, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % '' leaves the choice to WRITE_MOVIE (MOVIE_PROFILE); the other names it
        profile = struct('chosen', '', 'avi', 'Motion JPEG AVI');
    end

    methods (TestClassSetup)
        function close_any_pool_this_class_opens(test_case)
            if ~isempty(ver('parallel')) && isempty(gcp('nocreate'))
                test_case.addTeardown(@() delete(gcp('nocreate')));
            end
        end
    end

    methods (Test)
        function chunks_cover_every_frame_once_in_order(test_case)
            % {n_frames, chunk_size, expected bounds}
            cases = {10, 3, [1, 3; 4, 6; 7, 9; 10, 10]; 9, 3, [1, 3; 4, 6; 7, 9]; ...
                1, 40, [1, 1]; 40, 40, [1, 40]; 41, 40, [1, 40; 41, 41]; ...
                5, 1, [(1:5)', (1:5)']; 0, 4, zeros(0, 2)};
            for k = 1:size(cases, 1)
                [n_frames, chunk_size, expected] = cases{k, :};
                label = sprintf('%d frames in blocks of %d', n_frames, chunk_size);
                bounds = movie_chunks(n_frames, chunk_size);
                test_case.verifyEqual(bounds, expected, label);
                covered = arrayfun(@(row) bounds(row, 1):bounds(row, 2), ...
                    1:size(bounds, 1), 'UniformOutput', false);
                test_case.verifyEqual([zeros(1, 0), covered{:}], 1:n_frames, label);
            end
        end

        function chunks_refuse_bad_counts(test_case)
            for setting = {-1, 3; 2.5, 3; 10, 0; 10, 1.5; 10, Inf; NaN, 3; [1, 2], 3}'
                [n_frames, chunk_size] = setting{:};
                test_case.verifyError(@() movie_chunks(n_frames, chunk_size), ...
                    'movie_chunks:invalid_input', ...
                    sprintf('%s frames in blocks of %s', mat2str(n_frames), ...
                    mat2str(chunk_size)));
            end
        end

        function frames_are_written_in_order_across_blocks(test_case, profile)
            extension = in_temporary_folder(test_case, profile);
            % frame k is flat grey, level 20 * k, so its decoded mean names it
            render_frame = @(k) repmat(uint8(20 * k), 48, 64, 3);
            for chunk_size = {3, []}  % blocks of 3, 3, 3 and 1; and the default
                file = write_movie('ordered', 30, 10, render_frame, chunk_size{1}, profile);
                label = sprintf('chunk size %s', mat2str(chunk_size{1}));
                test_case.verifyEqual(file, fullfile(pwd, ['ordered', extension]), label);
                movie = read(VideoReader(file));
                test_case.assertSize(movie, [48, 64, 3, 10], label);
                levels = squeeze(mean(double(movie), [1, 2, 3]))' / 20;
                test_case.verifyEqual(round(levels), 1:10, label);
                test_case.verifyLessThan(abs(levels - (1:10)), 0.1, label);
                delete(file);
            end
        end

        function block_size_does_not_change_the_movie(test_case, profile)
            in_temporary_folder(test_case, profile);
            % a pattern that moves from frame to frame, so the encoder has work to do
            render_frame = @(k) repmat(uint8(mod((1:48)' + 2 * (1:64) + 7 * k, 256)), ...
                1, 1, 3);
            in_blocks = read(VideoReader(write_movie('blocks', 30, 10, render_frame, 3, ...
                profile)));
            whole = read(VideoReader(write_movie('whole', 30, 10, render_frame, 10, profile)));
            test_case.verifySize(in_blocks, [48, 64, 3, 10], 'frames written in blocks');
            test_case.verifyEqual(in_blocks, whole, ...
                'blocks of 3 decode exactly as one block of all 10');
        end

        function a_failed_frame_closes_the_file(test_case, profile)
            file = ['failed', in_temporary_folder(test_case, profile)];
            % frame 5 has 4 colour planes, which IM2FRAME refuses
            render_frame = @(k) repmat(uint8(20 * k), 48, 64, 3 + (k == 5));
            test_case.verifyError(@() write_movie('failed', 30, 10, render_frame, 3, ...
                profile), ?MException, 'a bad frame 5 stops the movie');
            test_case.verifyEqual(VideoReader(file).NumFrames, 3, ...
                'the file is closed, with the first block, frames 1 to 3');
            delete(file);
            test_case.verifyFalse(isfile(file), 'the closed file can be deleted');
        end

        function progress_is_reported_after_every_block(test_case)
            extension = in_temporary_folder(test_case, '');
            render_frame = @(k) repmat(uint8(20 * k), 48, 64, 3);
            calls = containers.Map('KeyType', 'double', 'ValueType', 'any');
            [file, frames_written] = write_movie('reported', 30, 10, render_frame, 3, '', ...
                @(written, total) record_progress(calls, written, total, Inf));
            test_case.verifyEqual(file, fullfile(pwd, ['reported', extension]));
            test_case.verifyEqual(recorded(calls), [3, 10; 6, 10; 9, 10; 10, 10], ...
                'once per block, in the client, frames written so far and the total');
            test_case.verifyEqual(frames_written, 10, 'every frame written');
            test_case.verifyEqual(VideoReader(file).NumFrames, 10, 'the whole movie');
            [~, frames_written] = write_movie('unreported', 30, 10, render_frame, 3, '');
            test_case.verifyEqual(frames_written, 10, 'without a progress function');
        end

        function progress_can_stop_the_movie(test_case, profile)
            file = ['stopped', in_temporary_folder(test_case, profile)];
            render_frame = @(k) repmat(uint8(20 * k), 48, 64, 3);
            calls = containers.Map('KeyType', 'double', 'ValueType', 'any');
            % asked to stop once 4 frames are written: after the block that ends at 6
            [written_file, frames_written] = write_movie('stopped', 30, 10, render_frame, 3, ...
                profile, @(written, total) record_progress(calls, written, total, 4));
            test_case.verifyEqual(written_file, fullfile(pwd, file), 'the file written');
            test_case.verifyEqual(recorded(calls), [3, 10; 6, 10], ...
                'no block rendered after the stop');
            test_case.verifyEqual(frames_written, 6, 'frames 1 to 6 written');
            movie = read(VideoReader(file));
            test_case.assertSize(movie, [48, 64, 3, 6], 'the file is closed, with 6 frames');
            levels = squeeze(mean(double(movie), [1, 2, 3]))' / 20;
            test_case.verifyEqual(round(levels), 1:6, 'frames 1 to 6, in order');
            delete(file);
            test_case.verifyFalse(isfile(file), 'the closed file can be deleted');
        end

        function profile_is_h264_with_ffmpeg(test_case)
            [chosen, extension] = test_case.verifyWarningFree( ...
                @() movie_profile(fullfile('C:', 'ffmpeg', 'bin', 'ffmpeg.exe')), ...
                'an ffmpeg given');
            test_case.verifyEqual({chosen, extension}, {'H.264 (ffmpeg)', '.mp4'});
        end

        function profile_falls_back_to_avi_and_warns_once(test_case)
            clear('movie_profile');  % a new session's notice
            test_case.addTeardown(@() clear('movie_profile'));
            [chosen, extension] = test_case.verifyWarning(@() movie_profile(''), ...
                'movie_profile:no_ffmpeg', 'no ffmpeg: a notice');
            test_case.verifyEqual({chosen, extension}, {'Motion JPEG AVI', '.avi'});
            [chosen, extension] = test_case.verifyWarningFree(@() movie_profile(''), ...
                'no ffmpeg again: no second notice');
            test_case.verifyEqual({chosen, extension}, {'Motion JPEG AVI', '.avi'});
        end

        function profile_follows_this_machine(test_case)
            test_case.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
                'movie_profile:no_ffmpeg'));
            expected = {'Motion JPEG AVI', 'H.264 (ffmpeg)'};
            test_case.verifyEqual(movie_profile(), expected{1 + ~isempty(find_ffmpeg())}, ...
                'H.264 exactly when FIND_FFMPEG finds an ffmpeg');
        end

        function find_ffmpeg_finds_a_working_one(test_case)
            ffmpeg = find_ffmpeg();
            test_case.assumeNotEmpty(ffmpeg, 'No ffmpeg with libx264 installed here.');
            test_case.verifyTrue(isfile(ffmpeg), 'an existing file');
            [status, listed] = system(sprintf('"%s" -hide_banner -encoders', ffmpeg));
            test_case.verifyEqual(status, 0, 'it runs');
            test_case.verifySubstring(listed, 'libx264', 'it encodes H.264');
            test_case.verifyEqual(find_ffmpeg(), ffmpeg, 'the same on a second call');
        end

        function h264_movie_decodes_to_the_rendered_frames(test_case)
            test_case.assumeNotEmpty(find_ffmpeg(), 'No ffmpeg with libx264 installed here.');
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            center = -0.743643887037151 + 0.131825904205330i;
            for frame_size = {[660, 360], [661, 361]}  % even, and odd: padded to even
                resolution = frame_size{1};
                label = sprintf('%dx%d', resolution);
                widths = 0.01 * 0.9 .^ (0:5);
                frames = zeros(resolution(2), resolution(1), 3, numel(widths), 'uint8');
                for k = 1:numel(widths)
                    depths = generate_frame(widths(k), center, resolution, 50, 1, 'cpu');
                    shot = im2frame(depth_to_rgb(depths, escape_colormap('hot', ...
                        colour_scale(depths))));
                    frames(:, :, :, k) = shot.cdata;
                end
                file = write_movie(['crisp_', label], 30, numel(widths), ...
                    @(k) frames(:, :, :, k), 3, 'H.264 (ffmpeg)');
                test_case.verifyEqual(file, fullfile(pwd, ['crisp_', label, '.mp4']), label);
                reader = VideoReader(file);
                test_case.verifyEqual(reader.FrameRate, 30, 'AbsTol', 1e-6, [label, ': fps']);
                movie = read(reader);
                test_case.assertSize(movie, [2 * ceil(resolution([2, 1]) / 2), 3, ...
                    numel(widths)], [label, ': every frame, padded to even']);
                shown = movie(1:resolution(2), 1:resolution(1), :, :);
                % luma as the encoder made it: BT.601 weights at this height, not 709
                luma = @(rgb) double(rgb) .* reshape([0.299, 0.587, 0.114], 1, 1, 3);
                error_power = mean((sum(luma(shown), 3) - sum(luma(frames), 3)) .^ 2, 'all');
                test_case.verifyGreaterThan(10 * log10(255 ^ 2 / error_power), 38, ...
                    [label, ': luma PSNR against the frames rendered, dB']);
                error_power = mean((double(shown) - double(frames)) .^ 2, 'all');
                test_case.verifyGreaterThan(10 * log10(255 ^ 2 / error_power), 28, ...
                    [label, ': RGB PSNR, dB, held down by yuv420p''s halved colour']);
            end
        end

        function ffmpeg_failure_is_an_error(test_case)
            test_case.assumeNotEmpty(find_ffmpeg(), 'No ffmpeg with libx264 installed here.');
            folder = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            nowhere = fullfile(folder.Folder, 'no_such_folder', 'movie');
            render_frame = @(k) repmat(uint8(20 * k), 48, 64, 3);
            test_case.verifyError(@() write_movie(nowhere, 30, 4, render_frame, 2, ...
                'H.264 (ffmpeg)'), 'write_movie:ffmpeg_failed', ...
                'ffmpeg cannot write into a folder that does not exist');
        end

        function without_ffmpeg_avi_at_full_quality(test_case)
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'find_ffmpeg.m'), 'w');
            fprintf(file, 'function ffmpeg = find_ffmpeg()\nffmpeg = '''';\nend\n');
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.assertEmpty(find_ffmpeg(), 'the shadow find_ffmpeg is first on the path');
            clear('movie_profile');  % a new session's notice
            test_case.addTeardown(@() clear('movie_profile'));
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            % a pattern with edges, which Motion JPEG's quality shows on
            render_frame = @(k) repmat(uint8(mod((1:48)' * 7 + 13 * (1:64) + 5 * k, ...
                256)), 1, 1, 3);
            written = test_case.verifyWarning(@() write_movie('fallback', 30, 4, ...
                render_frame, 2), 'movie_profile:no_ffmpeg', 'the notice');
            test_case.verifyEqual(written, fullfile(pwd, 'fallback.avi'), 'an .avi');
            again = test_case.verifyWarningFree(@() write_movie('again', 30, 4, ...
                render_frame, 2), 'no second notice');
            test_case.verifyEqual(again, fullfile(pwd, 'again.avi'), 'an .avi again');
            video = VideoWriter('quality_75', 'Motion JPEG AVI');  % the default Quality
            open(video);
            for k = 1:4
                writeVideo(video, render_frame(k));
            end
            close(video);
            expected = cat(4, render_frame(1), render_frame(2), render_frame(3), ...
                render_frame(4));
            error_of = @(name) mean((double(read(VideoReader(name))) - ...
                double(expected)) .^ 2, 'all');
            test_case.verifyLessThan(error_of('fallback.avi'), ...
                error_of('quality_75.avi') / 2, 'Quality 100: well under Quality 75''s error');
        end
    end
end

function stop = record_progress(calls, frames_written, n_frames, stop_from)
% RECORD_PROGRESS  A progress function for WRITE_MOVIE that records each call in calls,
%   a containers.Map keyed by call number, and asks to stop once frames_written reaches
%   stop_from.
    calls(calls.Count + 1) = [frames_written, n_frames];  %#ok<NASGU> a handle: kept
    stop = frames_written >= stop_from;
end

function rows = recorded(calls)
% RECORDED  The calls RECORD_PROGRESS recorded, one row [frames_written, n_frames] each,
%   in the order they were made.
    rows = values(calls);
    rows = vertcat(rows{:});
end

function extension = in_temporary_folder(test_case, profile)
% IN_TEMPORARY_FOLDER  Write the test's movies in a temporary folder that is deleted
%   afterwards, and return the extension WRITE_MOVIE gives a file name with profile:
%   '.avi', or with '' (its own choice) '.mp4' where FIND_FFMPEG finds an ffmpeg and
%   '.avi', with its fallback notice silenced, where it does not.
    test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
    if isempty(profile)
        if ~isempty(find_ffmpeg())
            extension = '.mp4';
            return
        end
        % the fallback's notice is tested by profile_falls_back_to_avi_and_warns_once
        test_case.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
            'movie_profile:no_ffmpeg'));
    end
    extension = '.avi';
end
