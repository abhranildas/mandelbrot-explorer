function started = install_ffmpeg(on_done, options)
% INSTALL_FFMPEG  Download a static ffmpeg with H.264 into FFMPEG_FOLDER, in the background.
%   started = install_ffmpeg(on_done)
%   started = install_ffmpeg(on_done, name = value, ...)
%
%   Starts the install and returns at once, so the explorer can be used meanwhile; a
%   timer polls the download every 0.5 s, and the rest is done on MATLAB's own thread
%   when it is complete. On Windows (win64) and Linux (glnxa64) it downloads BtbN's
%   static GPL build, which has libx264, from its GitHub release 'latest':
%   ffmpeg-master-latest-win64-gpl.zip or ffmpeg-master-latest-linux64-gpl.tar.xz,
%   and that release's checksums.sha256, each by an external curl process (curl.exe
%   is part of Windows 10 and later), into the download folder of FFMPEG_FOLDER.
%   Then:
%     1. the archive's SHA-256, computed with java.security.MessageDigest, must be the
%        one checksums.sha256 gives for its name (else install_ffmpeg:checksum);
%     2. it is unpacked into the folder staging (UNZIP, or tar -xJf);
%     3. its bin/ffmpeg must run and list the libx264 encoder (ffmpeg -encoders, else
%        install_ffmpeg:no_h264);
%     4. that ffmpeg alone, about 170 MB of the build's 500, is moved into
%        FFMPEG_FOLDER's bin, which FIND_FFMPEG tries first; ffprobe and ffplay are
%        not kept. The download is about 200 MB.
%   The download and staging folders are deleted however it ends, so a failed or
%   partial download leaves nothing behind, and an earlier install stays as it was. On
%   macOS no static build is trusted enough to fetch: with Homebrew on the path it
%   runs brew install ffmpeg the same way, in the background, and otherwise it starts
%   nothing and gives on_done the command to run. Nothing else is changed: not the
%   system path, nor any system folder. Only one install runs at a time in a session.
%   When it ends, FIND_FFMPEG's answer is cleared, so it searches again, and on_done
%   is called with the installed ffmpeg's path, or '' and why not.
%
% Inputs
%   on_done     function handle, on_done(ffmpeg, message), called once the install
%               ends, unless it was not started: ffmpeg the full path of the installed
%               ffmpeg, char, or '' if it failed, and message '' or why it failed, char
%   Name-value arguments, all optional:
%   folder      where to install, char; default FFMPEG_FOLDER()
%   downloader  function handle, poll = downloader(url, file): starts downloading url
%               to file and returns poll, a function handle, no inputs, that returns
%               [] while the download runs and its exit status once it has ended, 0 for
%               success; default an external curl. A test passes one that copies files
%   platform    computer('arch') of the build to fetch, char; default this one's
%   wait        logical; if true, wait for the install to end before returning (a
%               trial install, or a test); default false
% Output
%   started     true if an install was started; false if one is already running, or
%               there is nothing to start (on_done has then been told why, unless one
%               was running)
%
% See also FFMPEG_FOLDER, FIND_FFMPEG, MOVIE_PROFILE, MANDELBROT_GUI

    arguments
        on_done (1, 1) function_handle
        options.folder {mustBeTextScalar} = ffmpeg_folder()
        options.downloader (1, 1) function_handle = @curl_download
        options.platform {mustBeTextScalar} = computer('arch')
        options.wait (1, 1) logical = false
    end

    started = false;
    if ~isempty(timerfindall('Tag', 'install_ffmpeg'))
        return  % one install at a time
    end
    folder = char(options.folder);
    download = fullfile(folder, 'download');
    staging = fullfile(folder, 'staging');
    build = ffmpeg_build(char(options.platform));
    try
        if ~isempty(build.archive)
            make_folder(download)
            archive = fullfile(download, build.archive);
            sums = fullfile(download, 'checksums.sha256');
            polls = {options.downloader([build.release, build.archive], archive), ...
                options.downloader([build.release, 'checksums.sha256'], sums)};
            finish = @() unpack_build(build, archive, sums, staging, folder);
        elseif ismac && ~isempty(brew_path())
            polls = {start_process({brew_path(), 'install', 'ffmpeg'}, '')};
            finish = @found_by_brew;
        else
            on_done('', ['No ffmpeg build is downloaded for this computer; install ', ...
                'one with H.264 (libx264) yourself, such as brew install ffmpeg on a Mac.']);
            return
        end
    catch failure
        remove_folder(download)
        on_done('', failure.message);
        return
    end
    poller = timer('Period', 0.5, 'ExecutionMode', 'fixedSpacing', ...
        'Tag', 'install_ffmpeg', 'TimerFcn', @(~, ~) check_download());
    start(poller)
    started = true;
    while options.wait && isvalid(poller)
        pause(0.1)
    end

    % The poller's callback: once every download has ended, finish the install on
    % MATLAB's thread, or clean up after a download that failed, and report.
    function check_download()
        statuses = cellfun(@(poll) poll(), polls, 'UniformOutput', false);
        if any(cellfun(@isempty, statuses))
            return  % still downloading
        end
        stop(poller)
        delete(poller)
        ffmpeg = '';
        message = '';
        try
            if any([statuses{:}] ~= 0)
                error('install_ffmpeg:download', ...
                    'The ffmpeg download failed (exit status %s).', mat2str([statuses{:}]));
            end
            ffmpeg = finish();
        catch failure
            message = failure.message;
        end
        remove_folder(download)
        remove_folder(staging)
        clear('find_ffmpeg')  % search again, and find this one
        on_done(ffmpeg, message);
    end
end

function build = ffmpeg_build(platform)
% FFMPEG_BUILD  The static ffmpeg build INSTALL_FFMPEG downloads for a platform.
%   build = ffmpeg_build(platform)
%
% Inputs
%   platform  computer('arch'), char: 'win64', 'glnxa64' or another
% Output
%   build     struct: release, the release's download address ending in '/', char;
%             archive, the archive's file name, char, '' if no build is fetched for
%             the platform; executable, the program's name in its bin folder, char

    build = struct('release', ['https://github.com/BtbN/FFmpeg-Builds/releases/', ...
        'download/latest/'], 'archive', '', 'executable', 'ffmpeg');
    switch platform
        case 'win64'
            build.archive = 'ffmpeg-master-latest-win64-gpl.zip';
            build.executable = 'ffmpeg.exe';
        case 'glnxa64'
            build.archive = 'ffmpeg-master-latest-linux64-gpl.tar.xz';
    end
end

function ffmpeg = unpack_build(build, archive, sums, staging, folder)
% UNPACK_BUILD  Check a downloaded build's SHA-256, unpack it, check its ffmpeg encodes
%   H.264, and move that ffmpeg into folder's bin.
%   ffmpeg = unpack_build(build, archive, sums, staging, folder)
%
% Inputs
%   build    FFMPEG_BUILD's struct
%   archive  the downloaded archive, full path, char
%   sums     the release's checksums.sha256, full path, char
%   staging  a folder to unpack into, made here, full path, char
%   folder   the install folder, full path, char
% Output
%   ffmpeg   the installed ffmpeg, full path, char; errors with install_ffmpeg:checksum,
%            :unpack or :no_h264 if a step fails

    listed = regexp(fileread(sums), ['(?m)^([0-9a-fA-F]{64})\s+\*?', ...
        regexptranslate('escape', build.archive), '\s*$'], 'tokens', 'once');
    if isempty(listed) || ~strcmpi(listed{1}, file_sha256(archive))
        error('install_ffmpeg:checksum', ['The downloaded %s does not match the ', ...
            'SHA-256 in its release''s checksums.sha256, so it was deleted.'], build.archive);
    end
    remove_folder(staging)
    make_folder(staging)
    if endsWith(archive, '.zip')
        unzip(archive, staging);
    else
        [status, output] = system(sprintf('tar -xJf "%s" -C "%s"', archive, staging));
        if status ~= 0
            error('install_ffmpeg:unpack', 'Could not unpack %s: %s', build.archive, output);
        end
    end
    found = dir(fullfile(staging, '**', 'bin', build.executable));
    if isempty(found)
        error('install_ffmpeg:unpack', 'No bin/%s in %s.', build.executable, build.archive);
    end
    candidate = fullfile(found(1).folder, found(1).name);
    [status, output] = system(sprintf('"%s" -hide_banner -encoders', candidate));
    if status ~= 0 || ~contains(output, 'libx264')
        error('install_ffmpeg:no_h264', 'The downloaded ffmpeg does not encode H.264.');
    end
    bin = fullfile(folder, 'bin');
    remove_folder(bin)
    make_folder(bin)
    ffmpeg = fullfile(bin, build.executable);
    movefile(candidate, ffmpeg);
end

function ffmpeg = found_by_brew()
% FOUND_BY_BREW  After brew install ffmpeg: the ffmpeg FIND_FFMPEG finds now.
%   ffmpeg = found_by_brew()
%
% Inputs
%   none
% Output
%   ffmpeg  full path, char; errors with install_ffmpeg:no_h264 if none is found

    clear('find_ffmpeg')
    ffmpeg = find_ffmpeg();
    if isempty(ffmpeg)
        error('install_ffmpeg:no_h264', 'brew install ffmpeg gave no ffmpeg with H.264.');
    end
end

function poll = curl_download(url, file)
% CURL_DOWNLOAD  Start downloading url to file with an external curl; INSTALL_FFMPEG's
%   default downloader.
%   poll = curl_download(url, file)
%
%   curl follows GitHub's redirects (-L), fails on an HTTP error (-f) and is quiet
%   (-sS); its messages go to file.log.
%
% Inputs
%   url   the address, char
%   file  where to write, full path, char
% Output
%   poll  function handle, no inputs: [] while curl runs, then its exit status

    program = 'curl';
    if ispc
        program = 'curl.exe';
    end
    poll = start_process({program, '-fLsS', '-o', file, url}, [file, '.log']);
end

function poll = start_process(command, log_file)
% START_PROCESS  Start an external program without waiting for it, by Java's
%   ProcessBuilder, its output to log_file, or discarded if log_file is ''.
%   poll = start_process(command, log_file)
%
% Inputs
%   command   the program and its arguments, 1-by-n cell array of char
%   log_file  where its output goes, full path, char, or ''
% Output
%   poll      function handle, no inputs: [] while the program runs, then its exit
%             status, a double

    builder = java.lang.ProcessBuilder(command);
    builder.redirectErrorStream(true);
    if isempty(log_file)
        builder.redirectOutput(java.lang.ProcessBuilder.Redirect.DISCARD);
    else
        builder.redirectOutput(java.io.File(log_file));
    end
    process = builder.start();
    poll = @() process_status(process);
end

function status = process_status(process)
% PROCESS_STATUS  [] while a java.lang.Process runs, then its exit status.
%   status = process_status(process)
%
% Inputs
%   process  java.lang.Process
% Output
%   status   [] or a double

    status = [];
    if ~process.isAlive()
        status = double(process.exitValue());
    end
end

function hex = file_sha256(file)
% FILE_SHA256  The SHA-256 of a file, as 64 lower-case hexadecimal digits.
%   hex = file_sha256(file)
%
%   Read 4 MB at a time, so a file of any size is hashed in little memory.
%
% Inputs
%   file  full path, char
% Output
%   hex   1-by-64 char

    digest = java.security.MessageDigest.getInstance('SHA-256');
    file_id = fopen(file, 'r');
    closer = onCleanup(@() fclose(file_id));
    while true
        chunk = fread(file_id, 4 * 2^20, '*uint8');
        if isempty(chunk)
            break
        end
        digest.update(typecast(chunk, 'int8'));
    end
    bytes = typecast(digest.digest(), 'uint8');
    hex = lower(reshape(dec2hex(bytes, 2)', 1, []));
end

function brew = brew_path()
% BREW_PATH  The full path of Homebrew's brew, or '' if it is not on the path.
%   brew = brew_path()
%
% Inputs
%   none
% Output
%   brew  char

    [status, listed] = system('which brew');
    brew = '';
    if status == 0
        brew = strtrim(listed);
    end
end

function make_folder(folder)
% MAKE_FOLDER  Make folder, and the folders above it, if it does not exist.
%   make_folder(folder)
%
% Inputs
%   folder  full path, char
% Output
%   none; errors if the folder cannot be made

    if ~isfolder(folder)
        [made, message] = mkdir(folder);
        if ~made
            error('install_ffmpeg:folder', 'Could not make %s: %s', folder, message);
        end
    end
end

function remove_folder(folder)
% REMOVE_FOLDER  Delete folder and everything in it, if it exists.
%   remove_folder(folder)
%
% Inputs
%   folder  full path, char
% Output
%   none

    if isfolder(folder)
        rmdir(folder, 's');
    end
end
