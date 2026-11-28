classdef (Abstract) mandelbrot_test_case < matlab.unittest.TestCase
% MANDELBROT_TEST_CASE  Base class for this repo's unit tests: path setup and pending bugs.
%   classdef test_name < mandelbrot_test_case
%
%   Puts the repo root on the path for the duration of each test class, so the tests
%   run from any folder (the test runner changes to tests/ when that folder is not on
%   the path). Also provides PENDING_BUG, which marks a test as waiting on an open bug,
%   USE_STAND_IN_MP, which puts a stand-in for the Advanpix mp class on the path, and
%   VERIFY_FAILS_IN_GENERATE_FRAME, which runs a callback with a GENERATE_FRAME that
%   errors.
%
% See also TEST_ESCAPE_DEPTH, TEST_GENERATE_FRAME, TEST_FRAME_GRID,
%          TEST_PIXEL_COORDINATES, TEST_DEPTH_TO_RGB, TEST_EXPLORE_CLICK,
%          TEST_EXPLORE_MOUSE_MOVE, TEST_MANDELBROT_GUI, TEST_FORMAT_COORDINATE,
%          TEST_MOVIE_WIDTHS, TEST_COLOUR_SCALE, TEST_WRITE_MOVIE, TEST_ESCAPE_COLORMAP,
%          TEST_MOVIE_WAITBAR, TEST_MULTIPRECISION_DIGITS, GENERATE_FRAME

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

        function use_stand_in_mp(test_case)
        % USE_STAND_IN_MP  Put a stand-in for Advanpix mp on the path for this test.
        %   use_stand_in_mp(test_case)
        %
        %   Advanpix is commercial and not installed here, so the code's mp path is
        %   exercised with a stand-in: a class mp, a subclass of double, whose plus,
        %   minus, real and imag return mp, as Advanpix's do (a subclass of double
        %   would otherwise get double back), and whose static Digits remembers the
        %   precision last set and returns it, as mp.Digits() does (empty until one is
        %   set). Its arithmetic is double, so it shows which class each value has,
        %   which branch the code takes and what precision it asks for, not anything
        %   about Advanpix's precision itself; num2str gives it as many significant
        %   digits as it is asked for, from the double's exact binary value, which is
        %   enough to stand for a long mp text. The
        %   class is written to a temporary folder put on the path; both are removed,
        %   and the class cleared, when the test ends. Call it before making any figure
        %   or EXPLORER_STATE that may come to hold an mp value, so that the figure is
        %   closed, and the value released, before the class is cleared. If
        %   which('mp') already finds a class, real Advanpix is installed and must not be
        %   shadowed, so the test is filtered by assumption instead.
        %
        % Inputs
        %   test_case  the running test
        % Output
        %   none
            test_case.assumeTrue(isempty(which('mp')), ...
                'Advanpix mp is installed, so the stand-in would shadow it.');
            folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            lines = {
                'classdef mp < double'
                '% Stand-in for Advanpix mp, written by MANDELBROT_TEST_CASE/USE_STAND_IN_MP.'
                '    methods'
                '        function obj = mp(x)'
                '            if nargin == 0'
                '                x = 0;'
                '            end'
                '            obj = obj@double(double(x));'
                '        end'
                '        function c = plus(a, b)'
                '            c = mp(double(a) + double(b));'
                '        end'
                '        function c = minus(a, b)'
                '            c = mp(double(a) - double(b));'
                '        end'
                '        function part = real(a)'
                '            part = mp(real(double(a)));'
                '        end'
                '        function part = imag(a)'
                '            part = mp(imag(double(a)));'
                '        end'
                '    end'
                '    methods (Static)'
                '        function digits = Digits(digits)'
                '            persistent current'
                '            if nargin > 0'
                '                current = digits;'
                '            end'
                '            digits = current;'
                '        end'
                '    end'
                'end'};
            file_id = fopen(fullfile(folder, 'mp.m'), 'w');
            fprintf(file_id, '%s\n', lines{:});
            fclose(file_id);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
            test_case.addTeardown(@clear, 'mp');  % runs before the path is restored
            test_case.assertEqual(which('mp'), fullfile(folder, 'mp.m'));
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
                'function depth_map = generate_frame(varargin) %#ok<STOUT>'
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
