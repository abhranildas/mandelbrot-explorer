classdef test_mandelbrot_gui < mandelbrot_test_case
% TEST_MANDELBROT_GUI  Tests for MANDELBROT_GUI's controls, driven through their callbacks.
%   results = runtests('tests/test_mandelbrot_gui.m')
%
%   Each test launches mandelbrot_gui itself, since its callbacks are nested functions
%   that only the GUI can reach, and hides its figure straight away. The launch must open
%   exactly one figure, undocked and resolution pixels in size whatever the root default
%   WindowStyle (B2.12). A control is driven by calling its callback the way MATLAB
%   would, with a synthetic event, rather than by clicking it. Every global the GUI
%   writes is restored, and every figure the launch opened is closed, when each test
%   ends. GO! is never pressed: it would render 50 full-size frames (B2.16), open a
%   parallel pool for its parfor loop, and write movie.mp4 to the current folder, so the
%   movie centre is tested up to what GO! reads.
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

        function movie_centre_defaults_to_view_and_refuses_bad_input(test_case)
            % Movie mode starts from the view's centre; a bad entry is refused (B2.7)
            global center x_center y_center show_x_center show_y_center
            fig = start_gui(test_case);
            group = findall(fig, 'Type', 'uibuttongroup', 'Title', '');
            test_case.assertSize(group, [1, 1], 'no Explore / Movie button group');
            view_center = center;
            select_button(fig, group, 'Movie');
            test_case.verifyEqual(x_center, real(view_center), 'x_center on entering Movie');
            test_case.verifyEqual(y_center, imag(view_center), 'y_center on entering Movie');
            test_case.verifyEqual(str2double(show_x_center.String), real(view_center), ...
                'real-part box shows x_center in full');
            test_case.verifyEqual(str2double(show_y_center.String), imag(view_center), ...
                'imaginary-part box shows y_center in full');

            for typed = {'abc', '', 'Inf', 'NaN', '1+2i'}
                enter_text(test_case, show_x_center, typed{1}, true);
                test_case.verifyEqual(x_center, real(view_center), ...
                    sprintf('x_center kept after "%s"', typed{1}));
                test_case.verifyEqual(str2double(show_x_center.String), real(view_center), ...
                    sprintf('real-part box reverted after "%s"', typed{1}));
            end
            enter_text(test_case, show_y_center, 'oops', true);
            test_case.verifyEqual(y_center, imag(view_center), 'y_center kept after "oops"');
            test_case.verifyEqual(str2double(show_y_center.String), imag(view_center), ...
                'imaginary-part box reverted after "oops"');

            enter_text(test_case, show_x_center, '-0.75', false);
            enter_text(test_case, show_y_center, '0.1', false);
            test_case.verifyEqual(x_center, -0.75, 'x_center after "-0.75"');
            test_case.verifyEqual(y_center, 0.1, 'y_center after "0.1"');
        end
    end
end

function fig = start_gui(test_case)
% START_GUI  Launch mandelbrot_gui, check it opened one undocked figure, and hide it.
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

    old_figures = findall(groot, 'Type', 'figure');
    test_case.addTeardown(@close_new_figures, old_figures);
    mandelbrot_gui;
    new_figures = findall(groot, 'Type', 'figure');
    new_figures = new_figures(~ismember(new_figures, old_figures));
    test_case.assertSize(new_figures, [1, 1], 'the launch opened one figure (B2.12)');
    fig = new_figures(arrayfun(@(f) ~isempty(f.WindowButtonDownFcn), new_figures));
    test_case.assertSize(fig, [1, 1], 'no figure with a button-down callback');
    fig.Visible = 'off';
    test_case.verifyEqual(fig.WindowStyle, 'normal', 'the GUI figure is undocked (B2.12)');
    position = getpixelposition(fig);
    test_case.verifyEqual(position(3:4), resolution, 'the GUI figure size, pixels (B2.12)');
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

function enter_text(test_case, box, typed, refused)
% ENTER_TEXT  Type typed into an edit box and fire its callback; refused means it warns.
    set(box, 'String', typed);
    callback = box.Callback;
    if refused
        test_case.verifyWarning(@() callback(box, []), 'mandelbrot_gui:invalid_center', ...
            sprintf('warning for "%s"', typed));
    else
        test_case.verifyWarningFree(@() callback(box, []), sprintf('no warning for "%s"', typed));
    end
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
