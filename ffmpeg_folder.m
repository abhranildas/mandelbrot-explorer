function folder = ffmpeg_folder()
% FFMPEG_FOLDER  Where INSTALL_FFMPEG puts the ffmpeg it downloads, for this user.
%   folder = ffmpeg_folder()
%
%   fullfile(prefdir, 'mandelbrot-explorer', 'ffmpeg'): a folder of MATLAB's own
%   preferences, which MATLAB can write without administrator rights, outside the
%   repo and the system's own folders; nothing else is changed, the system path
%   included. The environment variable MANDELBROT_EXPLORER_FFMPEG_FOLDER, if set and
%   not empty, names another folder instead, so a test or a trial install can use a
%   folder of its own. The folder need not exist. Its ffmpeg, once installed, is
%   fullfile(folder, 'bin', 'ffmpeg.exe') on Windows and fullfile(folder, 'bin',
%   'ffmpeg') elsewhere, which FIND_FFMPEG tries first.
%
% Inputs
%   none
% Output
%   folder  full path, char
%
% See also INSTALL_FFMPEG, FIND_FFMPEG

    folder = getenv('MANDELBROT_EXPLORER_FFMPEG_FOLDER');
    if isempty(folder)
        folder = fullfile(prefdir, 'mandelbrot-explorer', 'ffmpeg');
    end
end
