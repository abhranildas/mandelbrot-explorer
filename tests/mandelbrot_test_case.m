classdef (Abstract) mandelbrot_test_case < matlab.unittest.TestCase
% MANDELBROT_TEST_CASE  Base class for this repo's unit tests: path setup and pending bugs.
%   classdef test_name < mandelbrot_test_case
%
%   Puts the repo root on the path for the duration of each test class, so the tests
%   run from any folder (the test runner changes to tests/ when that folder is not on
%   the path). Also provides PENDING_BUG, which marks a test as waiting on an open bug,
%   and VERIFY_FAILS_IN_GENERATE_FRAME, which runs a callback with a GENERATE_FRAME that
%   errors. USE_STAND_IN_MP, a stand-in for the Advanpix mp class, went with the mp
%   path, which perturbation replaced.
%
% See also TEST_ESCAPE_DEPTH, TEST_GENERATE_FRAME, TEST_FRAME_GRID,
%          TEST_PIXEL_COORDINATES, TEST_DEPTH_TO_RGB, TEST_EXPLORE_CLICK,
%          TEST_EXPLORE_MOUSE_MOVE, TEST_MANDELBROT_GUI, TEST_FORMAT_COORDINATE,
%          TEST_MOVIE_WIDTHS, TEST_COLOUR_SCALE, TEST_WRITE_MOVIE, TEST_ESCAPE_COLORMAP,
%          TEST_MOVIE_WAITBAR, TEST_PERTURBATION, TEST_CENTER_PARTS, GENERATE_FRAME

    methods (TestClassSetup)
        function add_repo_root_to_path(test_case)
            repo_root = fileparts(fileparts(mfilename('fullpath')));
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(repo_root));
        end
    end

    methods
        function pending_bug(test_case, bug_ids, expectation)
        % PENDING_BUG  Mark a test as waiting on an open bug, so it is filtered, not failed.
        %   pending_bug(test_case, bug_ids, expectation)
        %
        %   Fails an assumption, so the calling test stops here and is reported as
        %   Incomplete (filtered by assumption), not Failed. Each pending test calls
        %   this as its first statement and is otherwise written as it should pass once
        %   the bug is fixed. When Stage 4 fixes a bug, it deletes the pending_bug line
        %   from that bug's tests, which turns them on. To list every pending test:
        %   grep -n pending_bug tests/*.m
        %
        % Inputs
        %   test_case    the running test
        %   bug_ids      bug ids in CLEANUP_TODO.md section 0.4, char, e.g. 'B1.1/B1.2'
        %   expectation  what the test checks once the bug is fixed, char
        % Output
        %   none
            test_case.assumeFail(sprintf('Pending %s: %s', bug_ids, expectation));
        end

        function verify_fails_in_generate_frame(test_case, action, label)
        % VERIFY_FAILS_IN_GENERATE_FRAME  Run action with a GENERATE_FRAME that errors.
        %   verify_fails_in_generate_frame(test_case, action, label)
        %
        %   Puts a stand-in GENERATE_FRAME first on the path, one that errors as soon as
        %   it is called, with the identifier mandelbrot_test_case:generate_frame_failed,
        %   as a compute that fails or is stopped with Ctrl+C ends before it returns a
        %   frame; calls action, which must end in that error; and takes the stand-in off
        %   the path again, however action ends, so the rest of the test computes with
        %   the real GENERATE_FRAME (B2.39).
        %
        % Inputs
        %   test_case  the running test
        %   action     function handle, no inputs: what must fail in its compute
        %   label      what action does, char, for the diagnostic
        % Output
        %   none
            folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            lines = {
                'function varargout = generate_frame(varargin) %#ok<STOUT>'
                '% Stand-in written by MANDELBROT_TEST_CASE/VERIFY_FAILS_IN_GENERATE_FRAME.'
                '    error(''mandelbrot_test_case:generate_frame_failed'', ...'
                '        ''Stand-in GENERATE_FRAME: the compute failed.'');'
                'end'};
            file_id = fopen(fullfile(folder, 'generate_frame.m'), 'w');
            fprintf(file_id, '%s\n', lines{:});
            fclose(file_id);
            addpath(folder);
            stand_in_off = onCleanup(@() rmpath(folder));
            test_case.assertEqual(which('generate_frame'), ...
                fullfile(folder, 'generate_frame.m'), 'the stand-in is first on the path');
            test_case.verifyError(action, 'mandelbrot_test_case:generate_frame_failed', ...
                label);
            delete(stand_in_off);  % the real GENERATE_FRAME from here on
        end
    end
end
