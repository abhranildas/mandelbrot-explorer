classdef test_write_movie < mandelbrot_test_case
% TEST_WRITE_MOVIE  Tests for WRITE_MOVIE, MOVIE_CHUNKS and MOVIE_PROFILE, the movie file.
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
%   MPEG-4 where VideoWriter has it, and with Motion JPEG AVI, the fallback where it has
%   not (B3.2), so both are tested here whatever the platform; each checks that
%   WRITE_MOVIE returns the full path of the file it wrote, with that profile's
%   extension.
%   MOVIE_PROFILE must choose MPEG-4 when it is among the profiles, and Motion JPEG AVI
%   with the warning movie_profile:no_mpeg4 when it is not. The movies are small
%   synthetic ones, 64 by 48 pixels, made of builtins only, so the frames need no repo
%   function on the parfor workers; they are written in a temporary folder. Their parfor
%   loops open a parallel pool if there is none, and the class closes that pool again
%   when it ends.
%
% See also WRITE_MOVIE, MOVIE_CHUNKS, MOVIE_PROFILE, TEST_MOVIE_WAITBAR,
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

        function profile_is_mpeg4_where_available(test_case)
            for available = {{'Motion JPEG AVI', 'MPEG-4', 'Uncompressed AVI'}, {'MPEG-4'}}
                label = strjoin(available{1}, ', ');
                chosen = test_case.verifyWarningFree(@() movie_profile(available{1}), label);
                test_case.verifyEqual(chosen, 'MPEG-4', label);
            end
        end

        function profile_falls_back_to_avi_with_a_warning(test_case)
            % as on Linux (B3.2), and with no profiles at all
            for available = {{'Archival', 'Motion JPEG AVI', 'Uncompressed AVI'}, {}}
                label = strjoin(available{1}, ', ');
                chosen = test_case.verifyWarning(@() movie_profile(available{1}), ...
                    'movie_profile:no_mpeg4', label);
                test_case.verifyEqual(chosen, 'Motion JPEG AVI', label);
            end
        end

        function profile_follows_this_machine(test_case)
            has_mpeg4 = any(strcmp({VideoWriter.getProfiles().Name}, 'MPEG-4'));
            test_case.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
                'movie_profile:no_mpeg4'));
            expected = {'Motion JPEG AVI', 'MPEG-4'};
            test_case.verifyEqual(movie_profile(), expected{1 + has_mpeg4}, ...
                'MPEG-4 exactly when VideoWriter.getProfiles() lists it');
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
%   '.avi', or with '' (its own choice) '.mp4' where VideoWriter has MPEG-4 and '.avi',
%   with its fallback warning silenced, where it has not.
    test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
    if isempty(profile)
        if any(strcmp({VideoWriter.getProfiles().Name}, 'MPEG-4'))
            extension = '.mp4';
            return
        end
        % the fallback's warning is tested by profile_falls_back_to_avi_with_a_warning
        test_case.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
            'movie_profile:no_mpeg4'));
    end
    extension = '.avi';
end
