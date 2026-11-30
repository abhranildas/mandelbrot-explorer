classdef test_point_over_dock < mandelbrot_test_case
% TEST_POINT_OVER_DOCK  Tests for POINT_OVER_DOCK, whether the pointer is over the dock.
%   results = runtests('tests/test_point_over_dock.m')
%
%   A hidden figure, in normalized units as MANDELBROT leaves it, holds an axes in
%   pixels playing the dock, 200 by 36 pixels at [101 1]. The pointer, the figure's
%   CurrentPoint, must count as over the dock inside its box, a pixel or two in from its
%   edges, and not outside it; a state with no dock, or a deleted one, never has the
%   pointer over it. The figure is closed when each test ends.
%
% See also POINT_OVER_DOCK, EXPLORE_CLICK, MANDELBROT_TEST_CASE

    methods (Test)
        function inside_the_box_only(test_case)
            fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
                'Position', [100, 100, 400, 300]);
            test_case.addTeardown(@close, fig);
            dock = axes(fig, 'Units', 'pixels', 'Position', [101, 1, 200, 36], ...
                'Visible', 'off');
            fig.Units = 'normalized';
            state = explorer_state();
            test_case.verifyFalse(point_over_dock(state), 'no dock: never over it');
            state.dock = dock;
            % {figure pixel, over the dock}
            for point = {[150, 20], true; [103, 3], true; [299, 35], true; ...
                    [98, 20], false; [304, 20], false; [150, 40], false; [150, 200], false}'
                fig.CurrentPoint = point{1} ./ [400, 300];
                test_case.verifyEqual(point_over_dock(state), point{2}, ...
                    sprintf('the pointer at [%g %g]', point{1}));
            end
            test_case.verifyEqual(char(fig.Units), 'normalized', 'the figure''s units kept');
            delete(dock);
            test_case.verifyFalse(point_over_dock(state), 'a deleted dock: never over it');
        end
    end
end
