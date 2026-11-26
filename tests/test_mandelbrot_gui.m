classdef test_mandelbrot_gui < mandelbrot_test_case
% TEST_MANDELBROT_GUI  Tests for MANDELBROT_GUI's controls, driven through their callbacks.
%   results = runtests('tests/test_mandelbrot_gui.m')
%
%   Each test launches mandelbrot_gui itself, since its callbacks are nested functions
%   that only the GUI can reach, and hides its figure straight away. The root default
%   WindowStyle is set to 'normal' for the launch, so that a 'docked' default does not
%   dock the GUI (B2.12). A control is driven by calling its callback the way MATLAB
%   would, with a synthetic event, rather than by clicking it. Every global the GUI
%   writes, and the root default, are restored, and every figure the launch opened
%   (the GUI's and the stray one, B2.12) is closed, when each test ends.
%
% See also MANDELBROT_GUI, GENERATE_FRAME, SHOW_FRAME, MANDELBROT_TEST_CASE

    methods (Test)
        function colour_buttons_set_log_colour_and_redraw(test_case)
            % each button sets log_colour and redraws the frame in that mode (B2.6)
            global log_colour
            fig = start_gui(test_case);
            group = findall(fig, 'Type', 'uibuttongroup', 'Title', 'Colours');
            test_case.assertSize(group, [1, 1], 'no Colours button group');
            test_case.verifyEqual(group.SelectedObject.String, 'bright', ...
                'bright is selected at launch');
            test_case.verifyEqual(double(log_colour), 1, 'log_colour at launch');
            for choice = {'smooth', 0; 'bright', 1; 'smooth', 0}'
                select_button(fig, group, choice{1});
                test_case.verifyEqual(double(log_colour), choice{2}, ...
                    sprintf('log_colour after selecting %s', choice{1}));
                verify_drawn_frame(test_case, fig, choice{1});
            end
        end
    end
end

function fig = start_gui(test_case)
% START_GUI  Launch mandelbrot_gui with a normal window style, and hide its figure.
    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center x_center y_center ...
        depth_map zoom_rect
    names = {'center', 'location', 'width', 'resolution', 'depth_levels', 'cmap', ...
        'log_colour', 'computation_mode', 'zoom_rect_frac', 'zoom_rect_size', 'app_mode', ...
        'show_x_center', 'show_y_center', 'x_center', 'y_center', 'depth_map', 'zoom_rect'};
    old_values = {center, location, width, resolution, depth_levels, cmap, log_colour, ...
        computation_mode, zoom_rect_frac, zoom_rect_size, app_mode, show_x_center, ...
        show_y_center, x_center, y_center, depth_map, zoom_rect};
    test_case.addTeardown(@restore_globals, cell2struct(old_values, names, 2));

    old_style = get(groot, 'DefaultFigureWindowStyle');
    test_case.addTeardown(@set, groot, 'DefaultFigureWindowStyle', old_style);
    set(groot, 'DefaultFigureWindowStyle', 'normal');

    old_figures = findall(groot, 'Type', 'figure');
    test_case.addTeardown(@close_new_figures, old_figures);
    mandelbrot_gui;
    new_figures = findall(groot, 'Type', 'figure');
    new_figures = new_figures(~ismember(new_figures, old_figures));
    fig = new_figures(arrayfun(@(f) ~isempty(f.WindowButtonDownFcn), new_figures));
    test_case.assertSize(fig, [1, 1], 'no figure with a button-down callback');
    fig.Visible = 'off';
end

function select_button(fig, group, label)
% SELECT_BUTTON  Select the radio button labelled label and fire the group's callback.
    new_button = findall(group, 'Style', 'radiobutton', 'String', label);
    event = struct('EventName', 'SelectionChanged', 'OldValue', group.SelectedObject, ...
        'NewValue', new_button);
    group.SelectedObject = new_button;  % does not fire SelectionChangedFcn itself
    set(groot, 'CurrentFigure', fig);
    callback = group.SelectionChangedFcn;
    callback(group, event);
end

function verify_drawn_frame(test_case, fig, label)
% VERIFY_DRAWN_FRAME  The 2-D image drawn must be the current frame in the current mode.
    global width center resolution depth_levels log_colour computation_mode
    images = findall(fig, 'Type', 'image');
    depths = images(arrayfun(@(h) ismatrix(h.CData), images));
    test_case.assertSize(depths, [1, 1], sprintf('one depth image after %s', label));
    expected = generate_frame(width, center, resolution, depth_levels, log_colour, ...
        computation_mode);
    test_case.verifyTrue(isequaln(depths.CData, expected), ...
        sprintf('frame drawn after selecting %s', label));
end

function close_new_figures(old_figures)
% CLOSE_NEW_FIGURES  Close every figure not in old_figures.
    figures = findall(groot, 'Type', 'figure');
    delete(figures(~ismember(figures, old_figures)));
end

function restore_globals(old)
% RESTORE_GLOBALS  Put back the globals START_GUI saved.
    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center x_center y_center ...
        depth_map zoom_rect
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
    x_center = old.x_center;
    y_center = old.y_center;
    depth_map = old.depth_map;
    zoom_rect = old.zoom_rect;
end
