classdef test_mandelbrot < mandelbrot_test_case
% TEST_MANDELBROT  Tests for MANDELBROT, the script version, run as it stands in explore mode.
%   results = runtests('tests/test_mandelbrot.m')
%
%   The test runs the script through a local function, so that the script's globals and
%   its other variables land in that function's workspace, not the test's. That function
%   is the script's caller, and it sets a variable of its own first, which the script
%   must leave alone (B2.30). Before the run the test sets the root default WindowStyle
%   to 'docked', so that it checks the same thing on every machine. The script must open
%   exactly one figure, undocked, with no menu bar and resolution pixels in size, draw
%   the first frame GENERATE_FRAME gives for its settings, install the explore callbacks,
%   and leave every root graphics default as it found it (B2.21). Every global the script
%   writes is restored, every figure it opened is closed, and the root defaults are put
%   back, when the test ends. Movie mode is not run: it would open a parallel pool for
%   its parfor loop and write movie.mp4, or movie.avi without MPEG-4, to the current
%   folder.
%
% See also MANDELBROT, GENERATE_FRAME, SHOW_FRAME, MANDELBROT_TEST_CASE

    methods (Test)
        function explore_figure_is_its_own_and_root_defaults_stay(test_case)
            global center width resolution depth_levels log_colour depth_map
            save_globals(test_case);
            test_case.addTeardown(@restore_root_defaults, get(groot, 'Default'));
            set(groot, 'DefaultFigureWindowStyle', 'docked');
            defaults = get(groot, 'Default');
            old_figures = findall(groot, 'Type', 'figure');
            test_case.addTeardown(@close_new_figures, old_figures);

            caller_variable = run_script();

            test_case.verifyEqual(caller_variable, {'set by the caller', 42}, ...
                'the caller''s own variable survives the script (B2.30)');
            test_case.verifyEqual(get(groot, 'Default'), defaults, ...
                'the root graphics defaults are as the script found them (B2.21)');
            new_figures = findall(groot, 'Type', 'figure');
            new_figures = new_figures(~ismember(new_figures, old_figures));
            test_case.assertSize(new_figures, [1, 1], 'the script opened one figure');
            fig = new_figures;
            fig.Visible = 'off';
            test_case.verifyEqual(fig.WindowStyle, 'normal', 'the figure is undocked (B2.21)');
            test_case.verifyEqual(fig.MenuBar, 'none', 'the figure has no menu bar (B2.21)');
            position = getpixelposition(fig);
            test_case.verifyEqual(position(3:4), resolution, 'the figure size, pixels');
            test_case.verifyNotEmpty(fig.WindowButtonDownFcn, 'click-to-zoom is installed');
            test_case.verifyNotEmpty(fig.WindowButtonMotionFcn, 'the zoom rectangle follows');

            expected_map = generate_frame(width, center, resolution, depth_levels, ...
                log_colour, 'cpu');
            images = findobj(fig, 'Type', 'image');
            drawn = images(arrayfun(@(image_handle) ismatrix(image_handle.CData), images));
            test_case.assertNumElements(drawn, 1, 'one depth image in the figure');
            test_case.verifyEqual(drawn.CData, expected_map, 'the first frame');
            test_case.verifyEqual(depth_map, expected_map, 'depth_map is the first frame');
        end
    end
end

function caller_variable = run_script()
% RUN_SCRIPT  Run mandelbrot.m in this workspace, after setting a variable of its own;
%   return that variable as the script left it, or 'cleared' if the script removed it.
    sentinel = {'set by the caller', 42};
    mandelbrot
    if exist('sentinel', 'var') == 1
        caller_variable = sentinel;
    else
        caller_variable = 'cleared';
    end
end

function save_globals(test_case)
% SAVE_GLOBALS  Save every global the script and SHOW_FRAME write, restored at teardown.
    global center location width resolution depth_levels log_colour app_mode ...
        computation_mode zoom_rect_frac zoom_rect_size zoom_rect cmap depth_map
    names = {'center', 'location', 'width', 'resolution', 'depth_levels', 'log_colour', ...
        'app_mode', 'computation_mode', 'zoom_rect_frac', 'zoom_rect_size', 'zoom_rect', ...
        'cmap', 'depth_map'};
    old_values = {center, location, width, resolution, depth_levels, log_colour, app_mode, ...
        computation_mode, zoom_rect_frac, zoom_rect_size, zoom_rect, cmap, depth_map};
    test_case.addTeardown(@restore_globals, cell2struct(old_values, names, 2));
end

function restore_globals(old)
% RESTORE_GLOBALS  Put back the globals SAVE_GLOBALS saved.
    global center location width resolution depth_levels log_colour app_mode ...
        computation_mode zoom_rect_frac zoom_rect_size zoom_rect cmap depth_map
    center = old.center;
    location = old.location;
    width = old.width;
    resolution = old.resolution;
    depth_levels = old.depth_levels;
    log_colour = old.log_colour;
    app_mode = old.app_mode;
    computation_mode = old.computation_mode;
    zoom_rect_frac = old.zoom_rect_frac;
    zoom_rect_size = old.zoom_rect_size;
    zoom_rect = old.zoom_rect;
    cmap = old.cmap;
    depth_map = old.depth_map;
end

function close_new_figures(old_figures)
% CLOSE_NEW_FIGURES  Close every figure not in old_figures.
    figures = findall(groot, 'Type', 'figure');
    delete(figures(~ismember(figures, old_figures)));
end

function restore_root_defaults(old)
% RESTORE_ROOT_DEFAULTS  Make get(groot, 'Default') equal old again: remove each default
%   old does not have, and set each one it has to its old value.
    current = get(groot, 'Default');
    for name = fieldnames(current)'
        if ~isfield(old, name{1})
            set(groot, name{1}, 'remove');
        end
    end
    for name = fieldnames(old)'
        set(groot, name{1}, old.(name{1}));
    end
end
