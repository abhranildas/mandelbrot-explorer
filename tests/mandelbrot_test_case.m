classdef (Abstract) mandelbrot_test_case < matlab.unittest.TestCase
% MANDELBROT_TEST_CASE  Base class for this repo's unit tests: path setup and pending bugs.
%   classdef test_name < mandelbrot_test_case
%
%   Puts the repo root on the path for the duration of each test class, so the tests
%   run from any folder (the test runner changes to tests/ when that folder is not on
%   the path). Also provides PENDING_BUG, which marks a test as waiting on an open bug.
%
% See also TEST_ESCAPE_DEPTH, TEST_GENERATE_FRAME, TEST_FRAME_GRID,
%          TEST_PIXEL_COORDINATES, TEST_DEPTH_TO_RGB, TEST_EXPLORE_CLICK,
%          TEST_EXPLORE_MOUSE_MOVE, TEST_MANDELBROT_GUI, TEST_FORMAT_COORDINATE,
%          TEST_MOVIE_WIDTHS, TEST_MANDELBROT, TEST_COLOUR_SCALE, TEST_WRITE_MOVIE,
%          TEST_ESCAPE_COLORMAP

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
    end
end
