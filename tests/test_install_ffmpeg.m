classdef test_install_ffmpeg < mandelbrot_test_case
% TEST_INSTALL_FFMPEG  Tests for INSTALL_FFMPEG, with no network: a stand-in downloader.
%   results = runtests('tests/test_install_ffmpeg.m')
%
%   Each test installs into a temporary folder, named by the environment variable
%   MANDELBROT_EXPLORER_FFMPEG_FOLDER (FFMPEG_FOLDER), and hands INSTALL_FFMPEG a
%   downloader that copies files from a release folder the test makes, the build's
%   archive and its checksums.sha256, as BtbN's release holds them, instead of
%   downloading them. A good archive must be unpacked and its ffmpeg installed where
%   FIND_FFMPEG then finds it first: it holds a copy of the ffmpeg FIND_FFMPEG finds
%   here, so that test runs only where one is installed. An archive whose SHA-256 is
%   not its checksum's, a download that fails, and an ffmpeg that does not run must
%   each be refused, with nothing left in the folder, and a second install must not
%   start while one runs. Only the platform's own build, a .zip on Windows and a
%   .tar.xz on Linux, is tested.
%
% See also INSTALL_FFMPEG, FFMPEG_FOLDER, FIND_FFMPEG, MANDELBROT_TEST_CASE

    properties
        folder  % the install folder, temporary
    end

    methods (TestMethodSetup)
        function use_a_temporary_install_folder(test_case)
            test_case.assumeTrue(ispc || strcmp(computer('arch'), 'glnxa64'), ...
                'No ffmpeg build is downloaded for this platform.');
            test_case.folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            test_case.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture( ...
                'MANDELBROT_EXPLORER_FFMPEG_FOLDER', test_case.folder));
            clear('find_ffmpeg')
            test_case.addTeardown(@clear, 'find_ffmpeg');
            test_case.addTeardown(@delete_install_timers);
        end
    end

    methods (Test)
        function good_build_is_installed_and_found_first(test_case)
            real = real_ffmpeg();
            test_case.assumeNotEmpty(real, 'No ffmpeg with libx264 installed here.');
            release = make_release(test_case, real, false);
            [started, result] = install(test_case, release);
            test_case.verifyTrue(started, 'started');
            expected = fullfile(test_case.folder, 'bin', executable_name());
            test_case.verifyEqual(result.ffmpeg, expected, result.message);
            test_case.verifyEqual(result.message, '', 'no failure');
            test_case.verifyTrue(isfile(expected), 'installed');
            test_case.verifyEqual(find_ffmpeg(), expected, 'FIND_FFMPEG finds it first');
            verify_clean(test_case, true);
        end

        function checksum_mismatch_is_rejected(test_case)
            release = make_release(test_case, '', true);
            [started, result] = install(test_case, release);
            test_case.verifyTrue(started, 'started');
            test_case.verifyEmpty(result.ffmpeg, 'nothing installed');
            test_case.verifySubstring(result.message, 'SHA-256', 'says why');
            verify_clean(test_case, false);
        end

        function failed_download_is_cleaned_up(test_case)
            release = make_release(test_case, '', false);
            [~, result] = install(test_case, release, 22);
            test_case.verifyEmpty(result.ffmpeg, 'nothing installed');
            test_case.verifySubstring(result.message, 'download failed', 'says why');
            verify_clean(test_case, false);
        end

        function ffmpeg_without_h264_is_rejected(test_case)
            release = make_release(test_case, '', false);  % a text file, not a program
            [~, result] = install(test_case, release);
            test_case.verifyEmpty(result.ffmpeg, 'nothing installed');
            test_case.verifySubstring(result.message, 'H.264', 'says why');
            verify_clean(test_case, false);
        end

        function one_install_at_a_time(test_case)
            never = @(~, ~) @() [];  % a download that never ends
            test_case.verifyTrue(install_ffmpeg(@(~, ~) [], 'downloader', never), ...
                'the first starts');
            test_case.verifyFalse(install_ffmpeg(@(~, ~) [], 'downloader', never), ...
                'the second does not, while the first runs');
        end
    end
end

function [started, result] = install(test_case, release, exit_status)
% INSTALL  Run INSTALL_FFMPEG into the test's folder, waiting for it, with a downloader
%   that copies each file from release and ends with exit_status (default 0); return
%   whether it started and what it gave on_done, a struct with ffmpeg and message.
    if nargin < 3
        exit_status = 0;
    end
    results = containers.Map();
    started = install_ffmpeg(@(ffmpeg, message) keep_result(results, ffmpeg, message), ...
        'folder', test_case.folder, 'wait', true, ...
        'downloader', @(url, file) copy_download(release, url, file, exit_status));
    test_case.assertTrue(isKey(results, 'ffmpeg'), 'on_done was called');
    result = struct('ffmpeg', results('ffmpeg'), 'message', results('message'));
end

function delete_install_timers()
% DELETE_INSTALL_TIMERS  Stop and delete any timer an install left polling.
    pollers = timerfindall('Tag', 'install_ffmpeg');
    if ~isempty(pollers)
        stop(pollers)
        delete(pollers)
    end
end

function keep_result(results, ffmpeg, message)
% KEEP_RESULT  INSTALL's on_done: keep what it was given.
    results('ffmpeg') = ffmpeg;
    results('message') = message;  %#ok<NASGU> a handle, read by the caller
end

function poll = copy_download(release, url, file, exit_status)
% COPY_DOWNLOAD  A stand-in downloader: copy the file named at the end of url from
%   release to file, and end at once with exit_status.
    [~, name, extension] = fileparts(url);
    if endsWith(url, '.tar.xz')
        name = extractBefore([name, extension], '.tar.xz');
        extension = '.tar.xz';
    end
    copyfile(fullfile(release, [name, extension]), file);
    poll = @() exit_status;
end

function release = make_release(test_case, executable, wrong_checksum)
% MAKE_RELEASE  A folder holding the platform's build as BtbN's release names it, an
%   archive with <name>/bin/ffmpeg(.exe), a copy of executable or, if that is '', a
%   text file, and checksums.sha256, which gives the archive's SHA-256, or another if
%   wrong_checksum.
    release = test_case.applyFixture( ...
        matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
    source = test_case.applyFixture( ...
        matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
    if ispc
        top = 'ffmpeg-master-latest-win64-gpl';
        archive = [top, '.zip'];
    else
        top = 'ffmpeg-master-latest-linux64-gpl';
        archive = [top, '.tar.xz'];
    end
    bin = fullfile(source, top, 'bin');
    mkdir(bin);
    target = fullfile(bin, executable_name());
    if isempty(executable)
        file_id = fopen(target, 'w');
        fprintf(file_id, 'not a program\n');
        fclose(file_id);
    else
        copyfile(executable, target);
    end
    if ispc
        zip(fullfile(release, archive), top, source);
    else
        system(sprintf('tar -cJf "%s" -C "%s" "%s"', fullfile(release, archive), ...
            source, top));
    end
    checksum = sha256_of(fullfile(release, archive));
    if wrong_checksum
        checksum = repmat('0', 1, 64);
    end
    file_id = fopen(fullfile(release, 'checksums.sha256'), 'w');
    fprintf(file_id, '%s  %s\n%s  other-build.zip\n', checksum, archive, repmat('1', 1, 64));
    fclose(file_id);
end

function verify_clean(test_case, installed)
% VERIFY_CLEAN  The install folder must hold no download or staging folder, and a bin
%   folder only if installed.
    test_case.verifyFalse(isfolder(fullfile(test_case.folder, 'download')), ...
        'the download deleted');
    test_case.verifyFalse(isfolder(fullfile(test_case.folder, 'staging')), ...
        'the staging folder deleted');
    test_case.verifyEqual(isfolder(fullfile(test_case.folder, 'bin')), installed, ...
        'a bin folder only if installed');
end

function name = executable_name()
% EXECUTABLE_NAME  ffmpeg's file name here: ffmpeg.exe on Windows, else ffmpeg.
    name = 'ffmpeg';
    if ispc
        name = 'ffmpeg.exe';
    end
end

function ffmpeg = real_ffmpeg()
% REAL_FFMPEG  The ffmpeg FIND_FFMPEG finds here without an install folder, or ''.
    folder = getenv('MANDELBROT_EXPLORER_FFMPEG_FOLDER');
    setenv('MANDELBROT_EXPLORER_FFMPEG_FOLDER', tempname);
    clear('find_ffmpeg')
    ffmpeg = find_ffmpeg();
    clear('find_ffmpeg')
    setenv('MANDELBROT_EXPLORER_FFMPEG_FOLDER', folder);
end

function hex = sha256_of(file)
% SHA256_OF  The SHA-256 of a file, 64 lower-case hexadecimal digits, by Java.
    digest = java.security.MessageDigest.getInstance('SHA-256');
    file_id = fopen(file, 'r');
    bytes = fread(file_id, Inf, '*uint8');
    fclose(file_id);
    digest.update(typecast(bytes, 'int8'));
    hex = lower(reshape(dec2hex(typecast(digest.digest(), 'uint8'), 2)', 1, []));
end
