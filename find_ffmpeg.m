function ffmpeg = find_ffmpeg()
% FIND_FFMPEG  The path of an ffmpeg that can encode H.264 (libx264), or '' if there is none.
%   ffmpeg = find_ffmpeg()
%
%   Looks first for the ffmpeg INSTALL_FFMPEG downloads, in FFMPEG_FOLDER's bin, then
%   on the system path ('where ffmpeg' on Windows, 'which ffmpeg' elsewhere), then
%   where installers put it when the path does not say so: a
%   winget install of Gyan.FFmpeg, under %LOCALAPPDATA%\Microsoft\WinGet\Packages\
%   Gyan.FFmpeg*\...\bin\ffmpeg.exe, and %LOCALAPPDATA%\Microsoft\WinGet\Links, which a
%   MATLAB started before the install does not have on its path; C:\ffmpeg\bin and
%   C:\Program Files\ffmpeg\bin; and /usr/bin, /usr/local/bin and /opt/homebrew/bin
%   (apt, Homebrew). The first candidate that runs and lists the libx264 encoder
%   (ffmpeg -encoders) is returned. The answer is kept for the rest of the session,
%   found or not, since the search runs programs; clear find_ffmpeg searches again,
%   as INSTALL_FFMPEG does once it ends. WRITE_MOVIE encodes with it (MOVIE_PROFILE).
%
% Inputs
%   none
% Output
%   ffmpeg  full path of the ffmpeg executable, char, or '' if none was found
%
% See also MOVIE_PROFILE, WRITE_MOVIE, INSTALL_FFMPEG, FFMPEG_FOLDER

    persistent found  % {path}, once searched
    if iscell(found)
        ffmpeg = found{1};
        return
    end
    ffmpeg = '';
    for candidate = ffmpeg_candidates()
        if encodes_h264(candidate{1})
            ffmpeg = candidate{1};
            break
        end
    end
    found = {ffmpeg};
end

function candidates = ffmpeg_candidates()
% FFMPEG_CANDIDATES  Where ffmpeg may be, in the order FIND_FFMPEG tries them, existing
%   files only, each once.
%   candidates = ffmpeg_candidates()
%
% Inputs
%   none
% Output
%   candidates  1-by-n cell array of char, full paths

    if ispc
        name = 'ffmpeg.exe';
    else
        name = 'ffmpeg';
    end
    downloaded = {fullfile(ffmpeg_folder(), 'bin', name)};  % by INSTALL_FFMPEG
    if ispc
        [status, listed] = system('where ffmpeg');
        local = getenv('LOCALAPPDATA');
        packages = dir(fullfile(local, 'Microsoft', 'WinGet', 'Packages', 'Gyan.FFmpeg*'));
        installed = {};
        for package = packages(:)'
            hits = dir(fullfile(package.folder, package.name, '**', name));
            installed = [installed, fullfile({hits.folder}, {hits.name})];  %#ok<AGROW> few
        end
        installed = [installed, {fullfile(local, 'Microsoft', 'WinGet', 'Links', name), ...
            fullfile('C:', 'ffmpeg', 'bin', name), ...
            fullfile('C:', 'Program Files', 'ffmpeg', 'bin', name)}];
    else
        [status, listed] = system('which ffmpeg');
        installed = {'/usr/bin/ffmpeg', '/usr/local/bin/ffmpeg', '/opt/homebrew/bin/ffmpeg'};
    end
    on_path = {};
    if status == 0
        on_path = strtrim(strsplit(strtrim(listed), newline));
    end
    candidates = unique([downloaded, on_path, installed], 'stable');
    candidates = candidates(cellfun(@(file) ~isempty(file) && isfile(file), candidates));
end

function works = encodes_h264(ffmpeg)
% ENCODES_H264  True if the program at ffmpeg runs and lists the libx264 encoder.
%   works = encodes_h264(ffmpeg)
%
% Inputs
%   ffmpeg  full path of a candidate ffmpeg, char
% Output
%   works   logical scalar

    [status, listed] = system(sprintf('"%s" -hide_banner -encoders', ffmpeg));
    works = status == 0 && contains(listed, 'libx264');
end
