classdef test_explore_click < mandelbrot_test_case
% TEST_EXPLORE_CLICK  Tests for EXPLORE_CLICK, the click-to-zoom callback, in a hidden figure.
%   results = runtests('tests/test_explore_click.m')
%
%   Each test builds the explore state the way MANDELBROT_GUI does, at a small frame size:
%   the globals, a hidden figure whose axes fill it, the two coordinate boxes, and a
%   first frame drawn with SHOW_FRAME in 'explore' mode. It then sets the figure's
%   CurrentPoint (which moves the axes' CurrentPoint) and SelectionType, and calls the
%   WindowButtonDownFcn that show_frame installed. A normal click must divide the width
%   by 1 / zoom_rect_frac, an alt click multiply it, and any other click keep it; every
%   click must recentre on the complex point under the pointer and draw the frame
%   GENERATE_FRAME gives there (B2.2). Every global the callbacks touch is restored,
%   and the figure closed, when each test ends. The GPU test needs canUseGPU() and is
%   filtered without it; it stores the first frame in depth_map itself, which
%   mandelbrot_gui does not do yet (B2.10).
%
% See also EXPLORE_CLICK, SHOW_FRAME, COMPLEX_AT_PIXEL, GENERATE_FRAME, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % SelectionType of the click, and the factor it must apply to the width
        click = struct( ...
            'normal', {{'normal', 0.1}}, ...
            'alt', {{'alt', 10}}, ...
            'extend', {{'extend', 1}})
    end

    methods (Test)
        function cpu_click_zooms_and_recentres(test_case, click)
            [selection_type, width_factor] = click{:};
            fig = start_explorer(test_case, 'cpu');
            check_click(test_case, fig, [0.3, 0.6], selection_type, width_factor, 'cpu');
        end

        function cpu_clicks_in_a_row(test_case)
            % each click starts from the frame the previous one drew
            fig = start_explorer(test_case, 'cpu');
            check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'cpu');
            check_click(test_case, fig, [0.7, 0.2], 'alt', 10, 'cpu');
            check_click(test_case, fig, [0.5, 0.5], 'normal', 0.1, 'cpu');
        end

        function gpu_click_zooms_and_recentres(test_case)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            global depth_map width center resolution depth_levels log_colour
            fig = start_explorer(test_case, 'gpu');
            % the gpu branch reads the previous frame, which only explore_click stores
            depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
                'gpu');
            check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'gpu');
            check_click(test_case, fig, [0.7, 0.2], 'alt', 10, 'gpu');
        end
    end
end

function fig = start_explorer(test_case, device)
% START_EXPLORER  Explore-mode globals, a hidden figure and a first frame, as the GUI sets them.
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
    computation_mode = device;
    zoom_rect_frac = 0.1;
    zoom_rect_size = zoom_rect_frac * resolution;
    depth_map = [];

    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [100, 100, resolution]);
    test_case.addTeardown(@close, fig);
    set(groot, 'CurrentFigure', fig);
    set(gca, 'Position', [0, 0, 1, 1]);
    show_x_center = uicontrol(fig, 'Style', 'text');
    show_y_center = uicontrol(fig, 'Style', 'text');
    fig.Units = 'normalized';  % as mandelbrot_gui leaves it; CurrentPoint is then in [0 1]
    show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, device));
end

function check_click(test_case, fig, figure_point, selection_type, width_factor, device)
% CHECK_CLICK  Click at figure_point (normalized) and verify the new width, centre and frame.
    global width center depth_map resolution depth_levels log_colour
    fig.CurrentPoint = figure_point;
    fig.SelectionType = selection_type;
    ax = findobj(fig, 'Type', 'axes');
    pixel = ax.CurrentPoint(1, 1:2);
    test_case.assertTrue(all(pixel > 3 & pixel < resolution - 3), ...
        sprintf('click at pixel [%g %g] is too close to the edge', pixel));
    expected_width = width * width_factor;
    expected_center = complex_at_pixel(pixel, center, width, resolution);

    callback = fig.WindowButtonDownFcn;
    callback(fig, []);

    label = sprintf('%s click at pixel [%g %g]', selection_type, pixel);
    test_case.verifyEqual(width, expected_width, 'RelTol', 4 * eps, label);
    test_case.verifyEqual(center, expected_center, label);
    expected_map = generate_frame(width, center, resolution, depth_levels, log_colour, device);
    test_case.verifyEqual(depth_map, expected_map, label);
    images = findobj(ax, 'Type', 'image');
    drawn = images(arrayfun(@(image_handle) ismatrix(image_handle.CData), images));
    test_case.verifyNumElements(drawn, 1, label);
    test_case.verifyEqual(drawn.CData, expected_map, label);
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
