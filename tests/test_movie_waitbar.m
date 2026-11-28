classdef test_movie_waitbar < mandelbrot_test_case
% TEST_MOVIE_WAITBAR  Tests for MOVIE_WAITBAR, Make Movie's waitbar and its Cancel button.
%   results = runtests('tests/test_movie_waitbar.m')
%
%   MOVIE_WAITBAR must open a waitbar titled as asked, saying '0 of n frames written',
%   with a Cancel button, and return a progress function for WRITE_MOVIE that says how
%   many frames are written and returns false until Cancel is pressed or the window is
%   closed, and true from then on (O2.7). Cancel must grey itself out and read
%   'Stopping' and leave the window open, since the movie stops only once the block
%   being rendered is written; a press of Cancel before the first progress call must
%   be kept (one made while WAITBAR first draws the window, which runs it at once, is
%   tested through Make Movie by TEST_MANDELBROT_GUI); and a progress call after the waitbar
%   has been deleted must ask to stop, not error. Cancel and the close request are
%   pressed by calling their callbacks, as MATLAB would. How far the bar is filled is
%   not checked: WAITBAR draws it with a Java component. Every waitbar a test opens is
%   deleted when it ends.
%
% See also MOVIE_WAITBAR, WRITE_MOVIE, TEST_WRITE_MOVIE, TEST_MANDELBROT_GUI,
%          MANDELBROT_TEST_CASE

    methods (Test)
        function progress_says_how_many_frames_are_written(test_case)
            [progress, window] = open_waitbar(test_case, 10);
            test_case.verifyEqual(window.Name, 'Make Movie: zoom', 'the title');
            test_case.verifyEqual(window.Tag, 'TMWWaitbar', 'a waitbar');
            test_case.verifyEqual(message_of(window), '0 of 10 frames written', 'at first');
            for written = [4, 8, 10]
                label = sprintf('%d of 10 written', written);
                test_case.verifyFalse(progress(written, 10), [label, ': go on']);
                test_case.verifyEqual(message_of(window), ...
                    sprintf('%d of 10 frames written', written), label);
            end
            test_case.verifyTrue(isvalid(window), 'the caller closes the waitbar, not progress');
        end

        function cancel_asks_to_stop_after_the_block(test_case)
            [progress, window] = open_waitbar(test_case, 10);
            test_case.verifyFalse(progress(4, 10), 'before Cancel: go on');
            button = findall(window, 'Type', 'uicontrol');
            test_case.assertSize(button, [1, 1], 'one Cancel button');
            test_case.verifyEqual(button.String, 'Cancel', 'labelled Cancel');
            button.Callback(button, []);
            test_case.verifyTrue(isvalid(window), 'the window stays open');
            test_case.verifyEqual(button.String, 'Stopping', 'the button says so');
            test_case.verifyEqual(char(button.Enable), 'off', 'and is greyed out');
            test_case.verifyTrue(progress(8, 10), 'after Cancel: stop');
            test_case.verifyEqual(message_of(window), '8 of 10 frames written', ...
                'the block being rendered is still counted');
        end

        function cancel_before_the_first_block_is_kept(test_case)
            % pressed before WRITE_MOVIE reports its first block
            [progress, window] = open_waitbar(test_case, 10);
            button = findall(window, 'Type', 'uicontrol');
            button.Callback(button, []);
            test_case.verifyTrue(progress(4, 10), 'stop after the first block');
        end

        function closing_the_window_asks_to_stop(test_case)
            [progress, window] = open_waitbar(test_case, 10);
            window.CloseRequestFcn(window, []);
            test_case.verifyTrue(isvalid(window), 'the window stays open until deleted');
            test_case.verifyTrue(progress(4, 10), 'closed: stop');
        end

        function a_deleted_waitbar_asks_to_stop(test_case)
            [progress, window] = open_waitbar(test_case, 10);
            delete(window);
            stop = test_case.verifyWarningFree(@() progress(4, 10), 'no error, no warning');
            test_case.verifyTrue(stop, 'deleted: stop');
        end
    end
end

function [progress, window] = open_waitbar(test_case, n_frames)
% OPEN_WAITBAR  MOVIE_WAITBAR for n_frames, titled 'Make Movie: zoom', deleted when the test
%   ends; window is the waitbar figure.
    [progress, window] = movie_waitbar(n_frames, 'Make Movie: zoom');
    test_case.addTeardown(@() delete(window));
end

function text = message_of(window)
% MESSAGE_OF  The message a waitbar shows, char: the title of its axes.
    text = char(findall(window, 'Type', 'text').String);
end
