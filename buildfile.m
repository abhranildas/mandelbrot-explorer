function plan = buildfile
% BUILDFILE  Build plan for the Mandelbrot explorer: Code Analyzer check and unit tests.
%   plan = buildfile
%
%   Run from the repo root with buildtool, which runs the default tasks, check then
%   test; buildtool check or buildtool test runs one. Needs MATLAB R2023b or later for
%   the built-in CodeIssuesTask and TestTask (buildfile itself dates from R2022b).
%
%   check  Code Analyzer over the explorer's own code, the root .m files and tests/.
%          Fails on any error; warnings are reported but do not fail it (the task's
%          default WarningThreshold of Inf). tools/
%          is left out on purpose: it is the cleanup's own scaffolding, pinned to
%          R2024a and to the undocumented mtree API, verified by its own runs and not
%          part of the explorer.
%   test   Every test class in tests/. Tests waiting on an open bug call the
%          pending_bug method of MANDELBROT_TEST_CASE and are reported as Incomplete
%          (filtered by assumption), not Failed.
%          Results are also written to test-results/results.xml (JUnit), which CI
%          reads to list failed tests on the run page.
%
% Inputs
%   none
% Output
%   plan  matlab.buildtool.Plan with tasks check and test, both run by default
%
% See also MANDELBROT_TEST_CASE, GENERATE_FRAME

    import matlab.buildtool.tasks.CodeIssuesTask
    import matlab.buildtool.tasks.TestTask

    plan = buildplan();
    plan("check") = CodeIssuesTask(["*.m", "tests"]);
    plan("check").Description = "Code Analyzer over the root .m files and tests/";
    plan("test") = TestTask("tests", TestResults="test-results/results.xml");
    plan("test").Description = "Unit tests in tests/: compute core, explore callbacks, " ...
        + "GUI controls";
    plan.DefaultTasks = ["check", "test"];
end
