function [profile, extension] = movie_profile(ffmpeg)
% MOVIE_PROFILE  How a movie is encoded: H.264 by ffmpeg, or else Motion JPEG AVI, with a notice.
%   [profile, extension] = movie_profile()
%   [profile, extension] = movie_profile(ffmpeg)
%
%   Returns 'H.264 (ffmpeg)' and '.mp4' when an ffmpeg that can encode H.264 is found
%   (FIND_FFMPEG): WRITE_MOVIE then pipes the frames to it, encoded by libx264 at CRF
%   10, which keeps a fractal's fine edges crisp. Without one it returns 'Motion JPEG
%   AVI' and '.avi', which VideoWriter has on every platform and WRITE_MOVIE writes at
%   Quality 100, with a one-line warning, identifier movie_profile:no_ffmpeg, saying
%   that installing ffmpeg gives better movies, once a session (clear movie_profile
%   gives it again). VideoWriter's own 'MPEG-4', which Make Movie used before, is no
%   longer chosen: its encoder (Windows Media Foundation, macOS AVFoundation) caps the
%   bit rate, so even at Quality 100 it blurred and blocked the frames' edges, about
%   30.5 dB PSNR on a deep zoom against 34 dB for Motion JPEG at Quality 100, and it is
%   missing on Linux (B3.2). WRITE_MOVIE calls this once per movie, unless its caller
%   names a profile, and so does Make Movie, for the file's extension.
%
% Inputs
%   ffmpeg     optional: the ffmpeg to use, char, '' for none; by default FIND_FFMPEG's
% Output
%   profile    'H.264 (ffmpeg)' or 'Motion JPEG AVI', char
%   extension  the movie file's extension, '.mp4' or '.avi', char
%
% See also WRITE_MOVIE, FIND_FFMPEG, VIDEOWRITER

    persistent warned  % the no-ffmpeg notice has been given this session
    if nargin < 1
        ffmpeg = find_ffmpeg();
    end
    if ~isempty(ffmpeg)
        profile = 'H.264 (ffmpeg)';
        extension = '.mp4';
        return
    end
    profile = 'Motion JPEG AVI';
    extension = '.avi';
    if isempty(warned)
        warned = true;
        warning('movie_profile:no_ffmpeg', ['No ffmpeg with H.264 found, so the movie ', ...
            'is written as Motion JPEG AVI (.avi); install ffmpeg (winget install ', ...
            'Gyan.FFmpeg, brew install ffmpeg or apt install ffmpeg) for crisper, ', ...
            'smaller .mp4 movies.']);
    end
end
