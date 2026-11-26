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
%   movie centre, zoom level and movie time are tested up to what GO! reads. The GPU
%   checkbox's tick is tested only where canUseGPU() is true; its disabled state is
%   tested everywhere, by putting a temporary canUseGPU that returns false first on the
%   path.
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
                enter_text(test_case, show_x_center, typed{1}, 'mandelbrot_gui:invalid_center');
                test_case.verifyEqual(x_center, real(view_center), ...
                    sprintf('x_center kept after "%s"', typed{1}));
                test_case.verifyEqual(str2double(show_x_center.String), real(view_center), ...
                    sprintf('real-part box reverted after "%s"', typed{1}));
            end
            enter_text(test_case, show_y_center, 'oops', 'mandelbrot_gui:invalid_center');
            test_case.verifyEqual(y_center, imag(view_center), 'y_center kept after "oops"');
            test_case.verifyEqual(str2double(show_y_center.String), imag(view_center), ...
                'imaginary-part box reverted after "oops"');

            enter_text(test_case, show_x_center, '-0.75', '');
            enter_text(test_case, show_y_center, '0.1', '');
            test_case.verifyEqual(x_center, -0.75, 'x_center after "-0.75"');
            test_case.verifyEqual(y_center, 0.1, 'y_center after "0.1"');
        end

        function colour_buttons_sit_inside_their_group(test_case)
            % both buttons visible, inside the group's inner area, not overlapping (B2.13)
            fig = start_gui(test_case);
            group = findall(fig, 'Type', 'uibuttongroup', 'Title', 'Colours');
            group.Units = 'pixels';
            inner = group.InnerPosition;  % figure pixels
            buttons = findall(group, 'Style', 'radiobutton');
            test_case.assertNumElements(buttons, 2);
            others = findall(fig, '-property', 'Style', 'Visible', 'on');
            others = others(~strcmp(get(others, 'Style'), 'radiobutton'));
            for k = 1:2
                box = getpixelposition(buttons(k), true);
                label = buttons(k).String;
                test_case.verifyEqual(char(buttons(k).Visible), 'on', [label, ': visible']);
                test_case.verifyGreaterThanOrEqual(box(1:2), inner(1:2), [label, ': left, bottom']);
                test_case.verifyLessThanOrEqual(box(1:2) + box(3:4), inner(1:2) + inner(3:4), ...
                    [label, ': right, top']);
                for other = others'
                    test_case.verifyEqual(rectint(box, getpixelposition(other, true)), 0, ...
                        sprintf('%s overlaps the %s "%s"', label, other.Style, ...
                        strjoin(cellstr(other.String), '|')));
                end
            end
            test_case.verifyEqual(rectint(getpixelposition(buttons(1), true), ...
                getpixelposition(buttons(2), true)), 0, 'the two buttons overlap');
        end

        function colormap_menu_sets_escape_colours(test_case)
            % each entry recolours the escapes of the same frame, never in black (B2.13)
            global cmap depth_map
            fig = start_gui(test_case);
            menu = find_control(fig, 'set_color_map');
            names = menu.String;
            test_case.verifyEqual(names{menu.Value}, 'Hot', 'Hot is selected at launch');
            test_case.verifyEqual(getappdata(fig, 'cmap_name'), 'hot', 'cmap_name at launch');
            frame = depth_map;
            n_escapes = numel(unique(frame(~isnan(frame))));
            for k = 1:numel(names)
                menu.Value = k;
                fire(test_case, fig, menu, '');
                name = lower(names{k});
                test_case.verifyEqual(getappdata(fig, 'cmap_name'), name);
                test_case.verifyEqual(cmap, escape_colormap(name, n_escapes), name);
                test_case.verifyFalse(any(all(cmap == 0, 2)), [name, ': a black row']);
                test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), frame), ...
                    [name, ': the frame is recoloured, not recomputed']);
                for n = 1:256
                    escape_rows = escape_colormap(name, n);
                    test_case.verifySize(escape_rows, [n, 3]);
                    test_case.verifyFalse(any(all(escape_rows == 0, 2)), ...
                        sprintf('%s(%d): a black row', name, n));
                end
            end
            menu.Value = 99;
            fire(test_case, fig, menu, 'mandelbrot_gui:invalid_colormap');
            test_case.verifyEqual(names{menu.Value}, names{end}, 'the menu reverted');
            test_case.verifyEqual(getappdata(fig, 'cmap_name'), lower(names{end}));
        end

        function colour_levels_box_sets_depth_levels_and_redraws(test_case)
            % a positive integer sets depth_levels and redraws; anything else is refused
            global depth_levels
            fig = start_gui(test_case);
            box = find_control(fig, 'enter_color_levels');
            test_case.verifyEqual(box.String, '50', 'the box at launch');
            for typed = {'abc', '0', '-3', '2.5', 'Inf', '', '1+2i'}
                enter_text(test_case, box, typed{1}, 'mandelbrot_gui:invalid_color_levels');
                test_case.verifyEqual(depth_levels, 50, sprintf('kept after "%s"', typed{1}));
                test_case.verifyEqual(box.String, '50', sprintf('reverted after "%s"', typed{1}));
            end
            enter_text(test_case, box, '30', '');
            test_case.verifyEqual(depth_levels, 30, 'depth_levels after "30"');
            verify_drawn_frame(test_case, fig, 'colour levels 30');
        end

        function max_depth_box_caps_the_search_and_redraws(test_case)
            % At this view the shallowest escape is at step s: a cap of s - 1 finds no
            % escape, s finds it, and empty is generate_frame's default (B2.13).
            global center width resolution depth_levels log_colour
            fig = start_gui(test_case);
            box = find_control(fig, 'enter_max_depth');
            test_case.verifyEqual(box.String, '', 'the box at launch');
            test_case.verifyEmpty(getappdata(fig, 'max_search_depth'), 'the cap at launch');
            center = 0.25 + 1e-4;
            width = 2e-6;
            default_view = generate_frame(width, center, resolution, depth_levels, ...
                log_colour, 'cpu');
            s = round(exp(min(default_view(:))) - 1);
            for typed = {'abc', '0', '1.5', 'Inf'}
                enter_text(test_case, box, typed{1}, 'mandelbrot_gui:invalid_max_depth');
                test_case.verifyEmpty(getappdata(fig, 'max_search_depth'), ...
                    sprintf('kept after "%s"', typed{1}));
                test_case.verifyEqual(box.String, '', sprintf('reverted after "%s"', typed{1}));
            end
            enter_text(test_case, box, sprintf('%d', s - 1), '');
            test_case.verifyEqual(getappdata(fig, 'max_search_depth'), s - 1);
            test_case.verifyTrue(all(isnan(drawn_frame(test_case, fig)), 'all'), ...
                'a cap below the shallowest escape');
            enter_text(test_case, box, sprintf('%d', s), '');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), default_view), ...
                'a cap at the shallowest escape');
            enter_text(test_case, box, '', '');
            test_case.verifyEmpty(getappdata(fig, 'max_search_depth'), 'empty is the default');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), default_view), ...
                'the default cap');
        end

        function zoom_level_and_movie_time_boxes_store_valid_values(test_case)
            % positive numbers are stored for GO! (B2.16); anything else is refused
            fig = start_gui(test_case);
            select_button(fig, findall(fig, 'Type', 'uibuttongroup', 'Title', ''), 'Movie');
            boxes = {'set_zoom_level', 'zoom_exponent', 15, 'mandelbrot_gui:invalid_zoom_level';
                'set_movie_time', 'movie_seconds', 60, 'mandelbrot_gui:invalid_movie_time'};
            for row = boxes'
                [callback_name, setting, start, warning_id] = row{:};
                box = find_control(fig, callback_name);
                test_case.verifyEqual(char(box.Visible), 'on', [setting, ': box visible']);
                test_case.verifyEqual(getappdata(fig, setting), start, [setting, ' at launch']);
                test_case.verifyEqual(box.String, num2str(start), [setting, ': the box']);
                for typed = {'abc', '0', '-2', 'Inf', 'NaN', ''}
                    enter_text(test_case, box, typed{1}, warning_id);
                    test_case.verifyEqual(getappdata(fig, setting), start, ...
                        sprintf('%s kept after "%s"', setting, typed{1}));
                    test_case.verifyEqual(box.String, num2str(start), ...
                        sprintf('%s: box reverted after "%s"', setting, typed{1}));
                end
                enter_text(test_case, box, '12.5', '');
                test_case.verifyEqual(getappdata(fig, setting), 12.5, [setting, ' after "12.5"']);
            end
        end

        function gpu_checkbox_switches_computation_mode(test_case)
            % ticked: 'gpu', the same frame as on the CPU; cleared: 'cpu' (B2.13)
            global computation_mode
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            fig = start_gui(test_case);
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(char(box.Enable), 'on', 'enabled');
            test_case.verifyEqual(box.Value, 0, 'cleared at launch');
            cpu_frame = drawn_frame(test_case, fig);
            box.Value = 1;
            fire(test_case, fig, box, '');
            test_case.verifyEqual(computation_mode, 'gpu', 'mode when ticked');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), cpu_frame), ...
                'the GPU frame is the CPU frame');
            box.Value = 0;
            fire(test_case, fig, box, '');
            test_case.verifyEqual(computation_mode, 'cpu', 'mode when cleared');
            verify_drawn_frame(test_case, fig, 'clearing GPU');
        end

        function gpu_checkbox_disabled_without_gpu(test_case)
            % With canUseGPU() false the box is greyed out at launch, and if it is ticked
            % anyway it clears itself, warns and stays on the CPU (B2.13).
            global computation_mode
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'canUseGPU.m'), 'w');
            fprintf(file, 'function tf = canUseGPU()\ntf = false;\nend\n');
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.assertFalse(canUseGPU(), 'the shadow canUseGPU is first on the path');
            fig = start_gui(test_case);
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(char(box.Enable), 'off', 'disabled');
            test_case.verifyNotEmpty(box.TooltipString, 'the tooltip says why');
            box.Value = 1;
            fire(test_case, fig, box, 'mandelbrot_gui:no_gpu');
            test_case.verifyEqual(box.Value, 0, 'cleared again');
            test_case.verifyEqual(computation_mode, 'cpu', 'still on the CPU');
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

function enter_text(test_case, box, typed, warning_id)
% ENTER_TEXT  Type typed into an edit box and fire its callback, which must warn with
%   warning_id, or not warn at all if warning_id is ''.
    set(box, 'String', typed);
    callback = box.Callback;
    if isempty(warning_id)
        test_case.verifyWarningFree(@() callback(box, []), sprintf('no warning for "%s"', typed));
    else
        test_case.verifyWarning(@() callback(box, []), warning_id, ...
            sprintf('warning for "%s"', typed));
    end
end

function fire(test_case, fig, control, warning_id)
% FIRE  Fire a control's Callback with the GUI's figure current; it must warn with
%   warning_id, or not warn at all if warning_id is ''.
    set(groot, 'CurrentFigure', fig);
    callback = control.Callback;
    if isempty(warning_id)
        test_case.verifyWarningFree(@() callback(control, []), ...
            sprintf('no warning from the %s', control.Style));
    else
        test_case.verifyWarning(@() callback(control, []), warning_id, ...
            sprintf('warning from the %s', control.Style));
    end
end

function control = find_control(fig, callback_name)
% FIND_CONTROL  The one uicontrol of fig whose Callback is the nested callback_name.
    controls = findall(fig, 'Type', 'uicontrol');
    control = controls(arrayfun(@(h) isa(h.Callback, 'function_handle') && ...
        endsWith(func2str(h.Callback), callback_name), controls));
    assert(isscalar(control), 'no single control calls %s', callback_name);
end

function frame = drawn_frame(test_case, fig)
% DRAWN_FRAME  The depth map drawn in fig: the CData of its one 2-D image.
    images = findall(fig, 'Type', 'image');
    depths = images(arrayfun(@(h) ismatrix(h.CData), images));
    test_case.assertSize(depths, [1, 1], 'one depth image');
    frame = depths.CData;
end

function verify_drawn_frame(test_case, fig, label)
% VERIFY_DRAWN_FRAME  The 2-D image drawn must be the current frame in the current mode,
%   at the figure's search cap.
    global width center resolution depth_levels log_colour computation_mode
    expected = generate_frame(width, center, resolution, depth_levels, log_colour, ...
        computation_mode, [], getappdata(fig, 'max_search_depth'));
    test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), expected), ...
        sprintf('frame drawn after %s', label));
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
