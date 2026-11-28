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
%   and the figure closed, when each test ends. The GPU tests need canUseGPU() and are
%   filtered without it. They check the zoom hint the GPU branch reads from depth_map
%   (B2.10): depth_map must be the frame on screen after every draw, in a fresh session
%   and after an earlier one, and after a colour-mode switch; a click must still zoom
%   when depth_map is of another size, and at every corner and edge of the frame, where
%   the hint's window would cross the edge. With mp installed, played by
%   MANDELBROT_TEST_CASE's stand-in, a click on a frame below a width of 1e-11 must
%   leave an mp centre while the width stays below it, and a double one once a zoom
%   takes it back to 1e-11 or wider; a mouse move must never convert it (B3.1).
%
% See also EXPLORE_CLICK, SHOW_FRAME, COMPLEX_AT_PIXEL, GENERATE_FRAME, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % SelectionType of the click, and the factor it must apply to the width
        click = struct( ...
            'normal', {{'normal', 0.1}}, ...
            'alt', {{'alt', 10}}, ...
            'extend', {{'extend', 1}})
        % a click at a corner or edge of the figure, normalized [x y], y up
        edge = struct( ...
            'top_left', [0, 1], 'top', [0.5, 1], 'top_right', [1, 1], ...
            'left', [0, 0.5], 'right', [1, 0.5], ...
            'bottom_left', [0, 0], 'bottom', [0.5, 0], 'bottom_right', [1, 0])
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

        function deep_centre_is_mp_only_while_deep(test_case)
            % With mp installed (a stand-in here), a click on a frame below 1e-11 gives an
            % mp centre, kept while the width stays below it; a zoom back out to 1e-11
            % or wider turns it back to double, and a mouse move never converts it (B3.1).
            use_stand_in_mp(test_case);
            global width center depth_map resolution depth_levels log_colour
            fig = start_explorer(test_case, 'cpu');
            setappdata(fig, 'max_search_depth', 3000);  % keeps the deep frames quick
            width = 3e-11;
            center = -0.743643887037151 + 0.131825904205330i;
            depth_levels = 20;
            show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
                'cpu', [], 3000));
            test_case.verifyClass(center, 'double', 'after a draw at width 3e-11');
            % {SelectionType, figure point, new width, class of center after the click}
            clicks = {
                'normal', [0.3, 0.6], 3e-12, 'double'  % from a wider frame: no mp digits
                'normal', [0.6, 0.4], 3e-13, 'mp'
                'alt', [0.4, 0.5], 3e-12, 'mp'
                'alt', [0.55, 0.45], 3e-11, 'double'  % zoomed back out
                'alt', [0.5, 0.5], 3e-10, 'double'};
            for k = 1:size(clicks, 1)
                [selection_type, figure_point, new_width, expected_class] = clicks{k, :};
                fig.CurrentPoint = figure_point;
                fig.SelectionType = selection_type;
                ax = findobj(fig, 'Type', 'axes');
                pixel = ax.CurrentPoint(1, 1:2);
                expected_center = complex_at_pixel(pixel, center, width, resolution);
                callback = fig.WindowButtonDownFcn;
                callback(fig, []);
                label = sprintf('click %d, %s, to width %g', k, selection_type, new_width);
                test_case.verifyEqual(width, new_width, 'RelTol', 4 * eps, label);
                test_case.verifyClass(center, expected_class, label);
                test_case.verifyEqual(double(center), double(expected_center), label);
                test_case.verifyEqual(depth_map, generate_frame(width, center, resolution, ...
                    depth_levels, log_colour, 'cpu', [], 3000), label);
            end
        end

        function gpu_click_zooms_and_recentres(test_case)
            % a fresh session: depth_map starts empty, and the first draw fills it
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            fig = start_explorer(test_case, 'gpu');
            verify_frame_stored(test_case, 'gpu', 'after the first draw');
            check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'gpu');
            check_click(test_case, fig, [0.7, 0.2], 'alt', 10, 'gpu');
        end

        function gpu_first_click_after_an_earlier_session(test_case)
            % globals outlive a relaunch; the first draw must replace the earlier frame
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            earlier_map = generate_frame(0.01, -0.75 + 0.1i, [60, 40], 50, false, 'gpu');
            fig = start_explorer(test_case, 'gpu', earlier_map);
            verify_frame_stored(test_case, 'gpu', 'after the first draw');
            check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'gpu');
        end

        function gpu_click_with_a_map_of_another_size(test_case)
            % as the resolution menu left it before B2.14 redrew: no hint, same frame
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            global depth_map
            fig = start_explorer(test_case, 'gpu');
            depth_map = generate_frame(3, -0.5 + 0.1i, [30, 20], 50, true, 'gpu');
            check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'gpu');
            depth_map = [];
            check_click(test_case, fig, [0.7, 0.2], 'alt', 10, 'gpu');
        end

        function gpu_click_at_an_edge(test_case, edge)
            % the hint's window is cut to the frame rather than indexing past it
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            fig = start_explorer(test_case, 'gpu');
            check_click(test_case, fig, edge, 'normal', 0.1, 'gpu');
            check_click(test_case, fig, edge, 'alt', 10, 'gpu');
        end

        function gpu_click_after_a_colour_switch(test_case)
            % as set_color_mode does: change log_colour, redraw, then click
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            global log_colour width center resolution depth_levels
            fig = start_explorer(test_case, 'gpu');
            for new_mode = [false, true]
                log_colour = new_mode;
                show_frame(generate_frame(width, center, resolution, depth_levels, ...
                    log_colour, 'gpu'));
                label = sprintf('after switching log_colour to %d', new_mode);
                verify_frame_stored(test_case, 'gpu', label);
                check_click(test_case, fig, [0.3, 0.6], 'normal', 0.1, 'gpu');
            end
        end
    end
end

function fig = start_explorer(test_case, device, earlier_map)
% START_EXPLORER  Explore-mode globals, a hidden figure and a first frame, as the GUI sets them.
%   earlier_map, optional, default empty (a fresh session), is the depth_map left
%   before the launch, as by an earlier session.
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
    if nargin < 3
        earlier_map = [];
    end
    depth_map = earlier_map;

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
    % a figure point is whole figure pixels, so an edge click can land just off the frame
    test_case.assertTrue(all(pixel >= 0 & pixel <= resolution + 1), ...
        sprintf('click at pixel [%g %g] is more than a pixel off the frame', pixel));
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

function verify_frame_stored(test_case, device, label)
% VERIFY_FRAME_STORED  depth_map must be the frame on screen, the current view's frame.
    global width center depth_map resolution depth_levels log_colour
    expected_map = generate_frame(width, center, resolution, depth_levels, log_colour, device);
    test_case.verifyEqual(depth_map, expected_map, ['depth_map ', label]);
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
