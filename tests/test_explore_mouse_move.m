classdef test_explore_mouse_move < mandelbrot_test_case
% TEST_EXPLORE_MOUSE_MOVE  Tests for EXPLORE_MOUSE_MOVE, the mouse-move callback.
%   results = runtests('tests/test_explore_mouse_move.m')
%
%   Each test builds the explore state at a small frame size, the way MANDELBROT does:
%   an EXPLORER_STATE, a hidden figure whose axes fill it, and a first frame drawn with
%   SHOW_FRAME in 'explore' mode, which itself calls explore_mouse_move once. It then
%   sets the figure's CurrentPoint (which moves the axes' CurrentPoint) and calls the
%   WindowButtonMotionFcn that show_frame installed. The zoom rectangle must be centred
%   on the pointer's pixel, CurrentPoint(1, 1:2), at its size, at a shallow and at a deep
%   zoom, and the view must be left as it was. The coordinate readout it also wrote, and
%   its tests, went with the GUI's position boxes. The state belongs to the test's own
%   figure, which is closed when each test ends, so nothing is left to restore.
%
% See also EXPLORE_MOUSE_MOVE, SHOW_FRAME, EXPLORER_STATE, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % the frame: {center, width}, at width 3 and at a deep zoom, its centre text
        frame = struct('shallow', {{-0.5 + 0.1i, 3}}, ...
            'deep', {{["-0.743643887037151", "0.131825904205330"], 1e-30}})
    end

    methods (Test)
        function move_follows_pointer(test_case, frame)
            [fig, state] = start_explorer(test_case, frame);
            for figure_point = {[15, 30], [45, 10], [30, 20]}
                check_move(test_case, fig, state, figure_point{1});
            end
        end
    end
end

function [fig, state] = start_explorer(test_case, frame)
% START_EXPLORER  An explore-mode state, a hidden figure and a first frame.
    state = explorer_state();
    state.resolution = [60, 40];
    state.center = frame{1};
    state.width = frame{2};
    state.depth_levels = 50;
    state.colour_mode = 'smooth';
    state.cmap = hot(state.depth_levels);
    state.app_mode = 'explore';
    state.computation_mode = 'cpu';
    state.zoom_rect_frac = 0.1;
    state.zoom_rect_size = state.zoom_rect_frac * state.resolution;

    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [100, 100, state.resolution]);
    test_case.addTeardown(@close, fig);
    state.frame_axes = axes(fig, 'Position', [0, 0, 1, 1]);
    show_frame(state, frame_values(state.width, state.center, state.resolution, ...
        state.depth_levels, state.colour_mode, 'cpu'));
    test_case.assertNotEmpty(fig.WindowButtonMotionFcn, 'show_frame installed no callback');
end

function check_move(test_case, fig, state, figure_point)
% CHECK_MOVE  Move the pointer to figure_point (pixels) and verify the rectangle and view.
    fig.CurrentPoint = figure_point;
    ax = findobj(fig, 'Type', 'axes');
    pixel = ax.CurrentPoint(1, 1:2);
    view = {state.center, state.width, state.depth_map};

    callback = fig.WindowButtonMotionFcn;
    callback(fig, []);

    label = sprintf('width %g, pointer at pixel [%g %g]', state.width, pixel);
    test_case.verifyEqual(state.zoom_rect.Position, ...
        [pixel - state.zoom_rect_size / 2, state.zoom_rect_size], 'AbsTol', 1e-12, label);
    test_case.verifyEqual({state.center, state.width, state.depth_map}, view, ...
        [label, ': the view as it was']);
end
