classdef test_explore_mouse_move < mandelbrot_test_case
% TEST_EXPLORE_MOUSE_MOVE  Tests for EXPLORE_MOUSE_MOVE, the mouse-move callback.
%   results = runtests('tests/test_explore_mouse_move.m')
%
%   Each test builds the explore state at a small frame size, the way MANDELBROT_GUI
%   does, or MANDELBROT when there are no coordinate boxes: the globals, a hidden figure
%   whose axes fill it, the boxes or none, and a first frame drawn with SHOW_FRAME in
%   'explore' mode, which itself calls explore_mouse_move once. It then sets the
%   figure's CurrentPoint (which moves the axes' CurrentPoint) and calls the
%   WindowButtonMotionFcn that show_frame installed. The zoom rectangle must be centred
%   on the pointer and location set from it, with or without the boxes; with live boxes,
%   they must show real(location) and imag(location) (B2.5). Only the real part of
%   location is checked against COMPLEX_AT_PIXEL, since the imaginary part is taken from
%   the wrong element of CurrentPoint (B2.22). Every global the callbacks touch is
%   restored, and the figure closed, when each test ends.
%
% See also EXPLORE_MOUSE_MOVE, SHOW_FRAME, COMPLEX_AT_PIXEL, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % the coordinate boxes: none (mandelbrot.m), deleted (a closed GUI), or live (the GUI)
        readout = {'none', 'deleted', 'live'}
    end

    methods (Test)
        function move_follows_pointer(test_case, readout)
            fig = start_explorer(test_case, readout);
            for figure_point = {[15, 30], [45, 10], [30, 20]}
                check_move(test_case, fig, figure_point{1}, readout);
            end
        end
    end
end

function fig = start_explorer(test_case, readout)
% START_EXPLORER  Explore-mode globals, a hidden figure, the boxes asked for, and a first frame.
    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center depth_map zoom_rect
    names = {'center', 'location', 'width', 'resolution', 'depth_levels', 'cmap', ...
        'log_colour', 'computation_mode', 'zoom_rect_frac', 'zoom_rect_size', 'app_mode', ...
        'show_x_center', 'show_y_center', 'depth_map', 'zoom_rect'};
    old_values = {center, location, width, resolution, depth_levels, cmap, log_colour, ...
        computation_mode, zoom_rect_frac, zoom_rect_size, app_mode, show_x_center, ...
        show_y_center, depth_map, zoom_rect};
    test_case.addTeardown(@restore_globals, cell2struct(old_values, names, 2));

    resolution = [60, 40];
    center = -0.5 + 0.1i;
    location = center;
    width = 3;
    depth_levels = 50;
    log_colour = true;
    cmap = hot(depth_levels);
    app_mode = 'explore';
    computation_mode = 'cpu';
    zoom_rect_frac = 0.1;
    zoom_rect_size = zoom_rect_frac * resolution;
    depth_map = [];

    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [100, 100, resolution]);
    test_case.addTeardown(@close, fig);
    set(groot, 'CurrentFigure', fig);
    set(gca, 'Position', [0, 0, 1, 1]);
    switch readout
        case 'none'  % mandelbrot.m never assigns them
            show_x_center = [];
            show_y_center = [];
        case 'deleted'  % left over from a mandelbrot_gui closed earlier in the session
            show_x_center = uicontrol(fig, 'Style', 'text');
            show_y_center = uicontrol(fig, 'Style', 'text');
            delete([show_x_center, show_y_center]);
        case 'live'
            show_x_center = uicontrol(fig, 'Style', 'text');
            show_y_center = uicontrol(fig, 'Style', 'text');
    end
    show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, 'cpu'));
    test_case.assertNotEmpty(fig.WindowButtonMotionFcn, 'show_frame installed no callback');
end

function check_move(test_case, fig, figure_point, readout)
% CHECK_MOVE  Move the pointer to figure_point (pixels) and verify the rectangle and readout.
    global zoom_rect zoom_rect_size location show_x_center show_y_center center width ...
        resolution
    fig.CurrentPoint = figure_point;
    ax = findobj(fig, 'Type', 'axes');
    pixel = ax.CurrentPoint(1, 1:2);
    location = [];

    callback = fig.WindowButtonMotionFcn;
    callback(fig, []);

    label = sprintf('%s readout, pointer at pixel [%g %g]', readout, pixel);
    test_case.verifyEqual(zoom_rect.Position, ...
        [pixel - zoom_rect_size / 2, zoom_rect_size], 'AbsTol', 1e-12, label);
    test_case.verifySize(location, [1, 1], label);
    expected = complex_at_pixel(pixel, center, width, resolution);
    test_case.verifyEqual(real(location), real(expected), label);
    if strcmp(readout, 'live')
        % assigned as a number, so shown to about 6 significant digits (B2.11)
        test_case.verifyEqual(str2double(show_x_center.String), real(location), ...
            'RelTol', 1e-5, label);
        test_case.verifyEqual(str2double(show_y_center.String), imag(location), ...
            'RelTol', 1e-5, label);
    end
end

function restore_globals(old)
% RESTORE_GLOBALS  Put back the globals START_EXPLORER saved.
    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center depth_map zoom_rect
    center = old.center;
    location = old.location;
    width = old.width;
    resolution = old.resolution;
    depth_levels = old.depth_levels;
    cmap = old.cmap;
    log_colour = old.log_colour;
    computation_mode = old.computation_mode;
    zoom_rect_frac = old.zoom_rect_frac;
    zoom_rect_size = old.zoom_rect_size;
    app_mode = old.app_mode;
    show_x_center = old.show_x_center;
    show_y_center = old.show_y_center;
    depth_map = old.depth_map;
    zoom_rect = old.zoom_rect;
end
