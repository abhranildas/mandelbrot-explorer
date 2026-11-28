classdef test_explore_click < mandelbrot_test_case
% TEST_EXPLORE_CLICK  Tests for EXPLORE_CLICK, the click-to-zoom callback, in a hidden figure.
%   results = runtests('tests/test_explore_click.m')
%
%   Each test builds the explore state the way MANDELBROT_GUI does, at a small frame size:
%   an EXPLORER_STATE, a hidden figure whose axes fill it, the two coordinate boxes, and
%   a first frame drawn with SHOW_FRAME in 'explore' mode. It then sets the figure's
%   CurrentPoint (which moves the axes' CurrentPoint) and SelectionType, and calls the
%   WindowButtonDownFcn that show_frame installed. A normal click must divide the width
%   by 1 / zoom_rect_frac, an alt click multiply it, and any other click keep it; every
%   click must recentre on the complex point under the pointer and draw the frame
%   GENERATE_FRAME gives there (B2.2). The state belongs to the test's own figure, which
%   is closed when each test ends, so nothing is left to restore. The GPU tests need
%   canUseGPU() and are filtered without it. They check the zoom hint the GPU branch
%   reads from depth_map (B2.10): depth_map must be the frame on screen after every draw,
%   from an empty state and from one holding a stale frame, and after a colour-mode
%   switch; a click must still zoom when depth_map is of another size, and at every
%   corner and edge of the frame, where the hint's window would cross the edge. With mp
%   installed, played by MANDELBROT_TEST_CASE's stand-in, a click on a frame below a
%   width of 1e-11 must leave an mp centre while the width stays below it, and a double
%   one once a zoom takes it back to 1e-11 or wider; a mouse move must never convert it
%   (B3.1). A click whose compute fails, played by MANDELBROT_TEST_CASE's stand-in
%   GENERATE_FRAME that errors, must leave the centre, the width, depth_map and the frame
%   on screen as they were, and the next click must zoom from them (B2.39).
%
% See also EXPLORE_CLICK, SHOW_FRAME, EXPLORER_STATE, COMPLEX_AT_PIXEL, GENERATE_FRAME,
%          MANDELBROT_TEST_CASE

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
            [fig, state] = start_explorer(test_case, 'cpu');
            check_click(test_case, fig, state, [0.3, 0.6], selection_type, width_factor, ...
                'cpu');
        end

        function cpu_clicks_in_a_row(test_case)
            % each click starts from the frame the previous one drew
            [fig, state] = start_explorer(test_case, 'cpu');
            check_click(test_case, fig, state, [0.3, 0.6], 'normal', 0.1, 'cpu');
            check_click(test_case, fig, state, [0.7, 0.2], 'alt', 10, 'cpu');
            check_click(test_case, fig, state, [0.5, 0.5], 'normal', 0.1, 'cpu');
        end

        function deep_centre_is_mp_only_while_deep(test_case)
            % With mp installed (a stand-in here), a click on a frame below 1e-11 gives an
            % mp centre, kept while the width stays below it; a zoom back out to 1e-11
            % or wider turns it back to double, and a mouse move never converts it (B3.1).
            use_stand_in_mp(test_case);
            [fig, state] = start_explorer(test_case, 'cpu');
            state.max_search_depth = 3000;  % keeps the deep frames quick
            state.width = 3e-11;
            state.center = -0.743643887037151 + 0.131825904205330i;
            state.depth_levels = 20;
            show_frame(state, generate_frame(state.width, state.center, state.resolution, ...
                state.depth_levels, state.log_colour, 'cpu', [], 3000));
            test_case.verifyClass(state.center, 'double', 'after a draw at width 3e-11');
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
                expected_center = complex_at_pixel(pixel, state.center, state.width, ...
                    state.resolution);
                callback = fig.WindowButtonDownFcn;
                callback(fig, []);
                label = sprintf('click %d, %s, to width %g', k, selection_type, new_width);
                test_case.verifyEqual(state.width, new_width, 'RelTol', 4 * eps, label);
                test_case.verifyClass(state.center, expected_class, label);
                test_case.verifyEqual(double(state.center), double(expected_center), label);
                test_case.verifyEqual(state.depth_map, generate_frame(state.width, ...
                    state.center, state.resolution, state.depth_levels, state.log_colour, ...
                    'cpu', [], 3000), label);
            end
        end

        function failed_click_leaves_the_view_and_the_frame(test_case, click)
            % A click whose compute fails, as one stopped with Ctrl+C does, must leave
            % the centre, the width, depth_map and the frame on screen as they were, in
            % step, so the next click zooms from the frame under the pointer (B2.39).
            [selection_type, width_factor] = click{:};
            [fig, state] = start_explorer(test_case, 'cpu');
            before = {state.center, state.width, state.depth_map, drawn_image(fig).CData};
            fig.CurrentPoint = [0.3, 0.6];
            fig.SelectionType = selection_type;
            callback = fig.WindowButtonDownFcn;
            verify_fails_in_generate_frame(test_case, @() callback(fig, []), ...
                [selection_type, ' click']);
            test_case.verifyEqual({state.center, state.width, state.depth_map, ...
                drawn_image(fig).CData}, before, ...
                'centre, width, depth_map and the frame on screen after a failed click');
            check_click(test_case, fig, state, [0.3, 0.6], selection_type, width_factor, ...
                'cpu');
        end

        function gpu_click_zooms_and_recentres(test_case)
            % a new state: depth_map starts empty, and the first draw fills it
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [fig, state] = start_explorer(test_case, 'gpu');
            verify_frame_stored(test_case, state, 'gpu', 'after the first draw');
            check_click(test_case, fig, state, [0.3, 0.6], 'normal', 0.1, 'gpu');
            check_click(test_case, fig, state, [0.7, 0.2], 'alt', 10, 'gpu');
        end

        function gpu_first_click_after_an_earlier_session(test_case)
            % a state holding a stale frame, as the global depth_map did after an earlier
            % session until O2.2: the first draw must replace it
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            earlier_map = generate_frame(0.01, -0.75 + 0.1i, [60, 40], 50, false, 'gpu');
            [fig, state] = start_explorer(test_case, 'gpu', earlier_map);
            verify_frame_stored(test_case, state, 'gpu', 'after the first draw');
            check_click(test_case, fig, state, [0.3, 0.6], 'normal', 0.1, 'gpu');
        end

        function gpu_click_with_a_map_of_another_size(test_case)
            % as the resolution menu left it before B2.14 redrew: no hint, same frame
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [fig, state] = start_explorer(test_case, 'gpu');
            state.depth_map = generate_frame(3, -0.5 + 0.1i, [30, 20], 50, true, 'gpu');
            check_click(test_case, fig, state, [0.3, 0.6], 'normal', 0.1, 'gpu');
            state.depth_map = [];
            check_click(test_case, fig, state, [0.7, 0.2], 'alt', 10, 'gpu');
        end

        function gpu_click_at_an_edge(test_case, edge)
            % the hint's window is cut to the frame rather than indexing past it
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [fig, state] = start_explorer(test_case, 'gpu');
            check_click(test_case, fig, state, edge, 'normal', 0.1, 'gpu');
            check_click(test_case, fig, state, edge, 'alt', 10, 'gpu');
        end

        function gpu_click_after_a_colour_switch(test_case)
            % as set_color_mode does: change log_colour, redraw, then click
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [fig, state] = start_explorer(test_case, 'gpu');
            for new_mode = [false, true]
                state.log_colour = new_mode;
                show_frame(state, generate_frame(state.width, state.center, ...
                    state.resolution, state.depth_levels, state.log_colour, 'gpu'));
                label = sprintf('after switching log_colour to %d', new_mode);
                verify_frame_stored(test_case, state, 'gpu', label);
                check_click(test_case, fig, state, [0.3, 0.6], 'normal', 0.1, 'gpu');
            end
        end
    end
end

function [fig, state] = start_explorer(test_case, device, earlier_map)
% START_EXPLORER  An explore-mode state, a hidden figure and a first frame, as the GUI makes them.
%   earlier_map, optional, default empty (a new state), is a stale depth_map the state
%   holds before the first draw.
    state = explorer_state();
    state.resolution = [60, 40];
    state.center = -0.5 + 0.1i;
    state.location = state.center;
    state.width = 3;
    state.depth_levels = 50;
    state.log_colour = true;
    state.cmap = hot(state.depth_levels);
    state.app_mode = 'explore';
    state.computation_mode = device;
    state.zoom_rect_frac = 0.1;
    state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
    if nargin < 3
        earlier_map = [];
    end
    state.depth_map = earlier_map;

    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [100, 100, state.resolution]);
    test_case.addTeardown(@close, fig);
    state.frame_axes = axes(fig, 'Position', [0, 0, 1, 1]);
    state.show_x_center = uicontrol(fig, 'Style', 'text');
    state.show_y_center = uicontrol(fig, 'Style', 'text');
    fig.Units = 'normalized';  % as mandelbrot_gui leaves it; CurrentPoint is then in [0 1]
    show_frame(state, generate_frame(state.width, state.center, state.resolution, ...
        state.depth_levels, state.log_colour, device));
end

function check_click(test_case, fig, state, figure_point, selection_type, width_factor, ...
    device)
% CHECK_CLICK  Click at figure_point (normalized) and verify the new width, centre and frame.
    fig.CurrentPoint = figure_point;
    fig.SelectionType = selection_type;
    ax = findobj(fig, 'Type', 'axes');
    pixel = ax.CurrentPoint(1, 1:2);
    % a figure point is whole figure pixels, so an edge click can land just off the frame
    test_case.assertTrue(all(pixel >= 0 & pixel <= state.resolution + 1), ...
        sprintf('click at pixel [%g %g] is more than a pixel off the frame', pixel));
    expected_width = state.width * width_factor;
    expected_center = complex_at_pixel(pixel, state.center, state.width, state.resolution);

    callback = fig.WindowButtonDownFcn;
    callback(fig, []);

    label = sprintf('%s click at pixel [%g %g]', selection_type, pixel);
    test_case.verifyEqual(state.width, expected_width, 'RelTol', 4 * eps, label);
    test_case.verifyEqual(state.center, expected_center, label);
    expected_map = generate_frame(state.width, state.center, state.resolution, ...
        state.depth_levels, state.log_colour, device);
    test_case.verifyEqual(state.depth_map, expected_map, label);
    images = findobj(ax, 'Type', 'image');
    drawn = images(arrayfun(@(image_handle) ismatrix(image_handle.CData), images));
    test_case.verifyNumElements(drawn, 1, label);
    test_case.verifyEqual(drawn.CData, expected_map, label);
end

function verify_frame_stored(test_case, state, device, label)
% VERIFY_FRAME_STORED  depth_map must be the frame on screen, the current view's frame.
    expected_map = generate_frame(state.width, state.center, state.resolution, ...
        state.depth_levels, state.log_colour, device);
    test_case.verifyEqual(state.depth_map, expected_map, ['depth_map ', label]);
end

function image_handle = drawn_image(fig)
% DRAWN_IMAGE  The one image in fig that holds a depth map, a 2-D CData; the overlay
%   that paints the interior black is truecolor.
    images = findobj(fig, 'Type', 'image');
    image_handle = images(arrayfun(@(candidate) ismatrix(candidate.CData), images));
    assert(isscalar(image_handle), 'no single depth image');
end
