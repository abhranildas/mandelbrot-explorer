function [progress, progress_bar] = movie_waitbar(n_frames, window_title)
% MOVIE_WAITBAR  A waitbar with a Cancel button, and a progress function for WRITE_MOVIE.
%   [progress, progress_bar] = movie_waitbar(n_frames, window_title)
%
%   Opens a WAITBAR, empty, titled window_title, saying '0 of n_frames frames
%   written', with a Cancel button, and returns it with a function to pass to
%   WRITE_MOVIE as its progress input. WRITE_MOVIE calls that function after each block
%   of frames it writes, progress(frames_written, n_frames), which fills the bar to
%   frames_written / n_frames, says 'frames_written of n_frames frames written', and
%   returns true, telling WRITE_MOVIE to stop, once Cancel has been pressed, the window
%   closed, or the waitbar deleted. Cancel does not stop the frames already being
%   rendered: it greys itself out and reads 'Stopping', and the movie stops once that
%   block is written, which keeps the frames before it in the file (O2.7). The caller
%   deletes the waitbar when the movie is done, stopped or not, and also when it fails,
%   as MANDELBROT_GUI's Make Movie does with an onCleanup.
%
% Inputs
%   n_frames      number of frames in the movie, positive integer
%   window_title  the waitbar window's title, char, e.g. the movie's file name
% Output
%   progress      function handle, (frames_written, n_frames) -> stop, logical scalar,
%                 for WRITE_MOVIE
%   progress_bar  the waitbar figure (Tag 'TMWWaitbar'); its application data
%                 'canceling' is set, to true, once Cancel has been pressed or the
%                 window closed, and is not set before
%
% See also WRITE_MOVIE, MANDELBROT_GUI, WAITBAR

    progress_bar = waitbar(0, sprintf('0 of %d frames written', n_frames), ...
        'Name', window_title, 'CreateCancelBtn', @cancel_movie);
    % no setappdata(progress_bar, 'canceling', false) here: WAITBAR draws the new window,
    % which can run a press of Cancel already, and that must not be undone
    progress = @(frames_written, n_frames) ...
        report_progress(progress_bar, frames_written, n_frames);
end

function stop = report_progress(progress_bar, frames_written, n_frames)
% REPORT_PROGRESS  Fill the waitbar to frames_written of n_frames, and say whether to stop.
%   stop = report_progress(progress_bar, frames_written, n_frames)
%
%   WAITBAR draws the change, which also runs a pending press of Cancel first.
%
% Inputs
%   progress_bar    the waitbar figure from MOVIE_WAITBAR
%   frames_written  number of frames written so far
%   n_frames        number of frames in the movie
% Output
%   stop            true if Cancel was pressed, the window closed, or the waitbar
%                   deleted

    if ~isvalid(progress_bar)
        stop = true;
        return
    end
    waitbar(frames_written / n_frames, progress_bar, ...
        sprintf('%d of %d frames written', frames_written, n_frames));
    stop = ~isvalid(progress_bar) || (isappdata(progress_bar, 'canceling') ...
        && getappdata(progress_bar, 'canceling'));
end

function cancel_movie(src, ~)
% CANCEL_MOVIE  Cancel button and close request: ask the movie to stop after this block.
%   cancel_movie(src, event)
%
%   Sets the waitbar's application data 'canceling' to true and greys out the Cancel
%   button, relabelled 'Stopping'. The window stays open until its caller deletes it.
%
% Inputs
%   src    the Cancel button, or the waitbar figure for a close request
%   event  unused
% Output
%   none

    progress_bar = ancestor(src, 'figure');
    setappdata(progress_bar, 'canceling', true);
    set(findall(progress_bar, 'Type', 'uicontrol'), 'String', 'Stopping', 'Enable', 'off');
end
