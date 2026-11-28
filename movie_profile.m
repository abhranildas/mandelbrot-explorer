function profile = movie_profile(available)
% MOVIE_PROFILE  The VideoWriter profile a movie is written with: MPEG-4, or else Motion JPEG AVI.
%   profile = movie_profile()
%   profile = movie_profile(available)
%
%   Returns 'MPEG-4' when VideoWriter has that profile, as it has on Windows and macOS,
%   and 'Motion JPEG AVI' when it has not, as on Linux (B3.2), with a one-line warning,
%   identifier movie_profile:no_mpeg4. VideoWriter adds the profile's own extension to
%   a file name without one, so the movie 'movie' is then written to movie.avi, not
%   movie.mp4. Motion JPEG AVI is available on every platform. WRITE_MOVIE calls this
%   once per movie, unless its caller names a profile.
%
% Inputs
%   available  optional: names of the profiles to choose from, cell array of char; by
%              default VideoWriter's own, {VideoWriter.getProfiles().Name}
% Output
%   profile    'MPEG-4' if it is in available, otherwise 'Motion JPEG AVI'
%
% See also WRITE_MOVIE, VIDEOWRITER

    if nargin < 1
        available = {VideoWriter.getProfiles().Name};
    end
    if any(strcmp(available, 'MPEG-4'))
        profile = 'MPEG-4';
    else
        profile = 'Motion JPEG AVI';
        warning('movie_profile:no_mpeg4', ['VideoWriter has no MPEG-4 profile here, ', ...
            'so the movie is written as Motion JPEG AVI (.avi).']);
    end
end
