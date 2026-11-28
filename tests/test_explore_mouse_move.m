classdef test_explore_mouse_move < mandelbrot_test_case
% TEST_EXPLORE_MOUSE_MOVE  Tests for EXPLORE_MOUSE_MOVE, the mouse-move callback.
%   results = runtests('tests/test_explore_mouse_move.m')
%
%   Each test builds the explore state at a small frame size, the way MANDELBROT_GUI
%   does, with or without coordinate boxes: an EXPLORER_STATE, a hidden figure whose
%   axes fill it, the boxes or none, and a first frame drawn with SHOW_FRAME in
%   'explore' mode, which itself calls explore_mouse_move once. It then sets the
%   figure's CurrentPoint (which moves the axes' CurrentPoint) and calls the
%   WindowButtonMotionFcn that show_frame installed. The zoom rectangle must be centred
%   on the pointer and location set from it, with or without the boxes (B2.5). With live
%   boxes, each must read back as its part of location to within half a pixel spacing
%   in its direction, with a last digit that steps by less than a pixel but by no less
%   than a tenth of one (B2.11), at a shallow and at a deep zoom. location must equal
%   COMPLEX_AT_PIXEL at the pointer's pixel, CurrentPoint(1, 1:2), in both its real and
%   its imaginary part, so the imaginary part follows the pointer's y (B2.22). Live boxes
%   are the GUI's, 120 pixels wide, since a readout is fitted to its box. On deep frames,
%   where the location is decimal text (COMPLEX_AT_PIXEL), every readout must fit its
%   box: a part near zero in scientific notation, with no tooltip, and a part written
%   to a spacing of 1e-30, cut to the longest start that fits, ending in an ellipsis,
%   with the full text in the tooltip (B3.11). The state belongs to the test's own figure,
%   which is closed when each test ends, so nothing is left to restore.
%
% See also EXPLORE_MOUSE_MOVE, SHOW_FRAME, EXPLORER_STATE, COMPLEX_AT_PIXEL,
%          FORMAT_COORDINATE, MANDELBROT_TEST_CASE

    properties (TestParameter)
        % the coordinate boxes: none (a figure without the GUI's boxes), deleted (boxes
        % since deleted), or live (the GUI's)
        readout = {'none', 'deleted', 'live'}
        % the frame: {center, width}, at width 3 and at a depth where 6 digits show nothing
        frame = struct('shallow', {{-0.5 + 0.1i, 3}}, ...
            'deep', {{-0.840018751752590 + 0.224304941677271i, 1e-9}})
    end

    methods (Test)
        function move_follows_pointer(test_case, readout, frame)
            [fig, state] = start_explorer(test_case, readout, frame);
            for figure_point = {[15, 30], [45, 10], [30, 20]}
                check_move(test_case, fig, state, figure_point{1}, readout);
            end
        end

        function deep_readout_fits_its_box(test_case)
            % Below a frame width of about 1e-17 a readout can outgrow its box (B3.11).
            % Both frames are deep, so the location is decimal text: a real part near
            % zero is shown in scientific notation, which fits, and one at 1e-14, whose
            % fixed-point text fits, stays in fixed point, neither with a tooltip; the
            % imaginary part, near 1, fits as is at 1e-14 and is cut to fit at 1e-25,
            % every digit in its tooltip.
            % {center, width, real part's notation}
            frames = {3e-21 + 1i, 1e-25, 'scientific'; 3e-21 + 1i, 1e-14, 'fixed'};
            for k = 1:size(frames, 1)
                [fig, state] = start_explorer(test_case, 'live', frames(k, 1:2));
                for figure_point = {[15, 30], [45, 10]}
                    [location, spacing, label] = move_to(fig, state, figure_point{1});
                    verify_fits(test_case, state.show_x_center, label);
                    verify_fits(test_case, state.show_y_center, label);
                    test_case.assertClass(location, 'string', label);
                    test_case.verifyEqual(state.show_x_center.String, format_coordinate( ...
                        location(1), spacing(1), frames{k, 3}), [label, ', real part']);
                    test_case.verifyEqual(state.show_x_center.TooltipString, '', ...
                        [label, ', real part''s tooltip']);
                    full_text = format_coordinate(location(2), spacing(2));
                    shown = state.show_y_center.String;
                    if strcmp(shown, full_text)
                        test_case.verifyEqual(state.show_y_center.TooltipString, '', ...
                            [label, ', imaginary part, whole, no tooltip']);
                    else
                        test_case.verifyEqual(shown(end), char(8230), [label, ', cut']);
                        test_case.verifyTrue(startsWith(full_text, shown(1:end - 1)), label);
                        test_case.verifyEqual(state.show_y_center.TooltipString, full_text, ...
                            [label, ', imaginary part in full in the tooltip']);
                    end
                end
            end
        end

        function deep_text_readout_is_cut_to_fit(test_case)
            % On a deep frame the location is decimal text, written to the spacing alone,
            % past what any box holds: it is cut to fit, ending in an ellipsis, and the
            % tooltip carries it in full (B3.11).
            deep_frame = {-0.743643887037151 + 0.131825904205330i, 1e-30};
            [fig, state] = start_explorer(test_case, 'live', deep_frame);
            for figure_point = {[15, 30], [45, 10]}
                [location, spacing, label] = move_to(fig, state, figure_point{1});
                test_case.assertClass(location, 'string', label);
                parts = {location(1), location(2)};
                boxes = [state.show_x_center, state.show_y_center];
                for p = 1:2
                    box = boxes(p);
                    full_text = format_coordinate(parts{p}, spacing(p));
                    box_label = sprintf('%s, box %d, "%s"', label, p, box.String);
                    verify_fits(test_case, box, box_label);
                    test_case.verifyEqual(box.TooltipString, full_text, box_label);
                    shown = box.String;
                    test_case.verifyEqual(shown(end), char(8230), box_label);
                    kept = shown(1:end - 1);
                    test_case.verifyTrue(startsWith(full_text, kept), box_label);
                    test_case.verifyGreaterThan(numel(kept), 15, box_label);
                    % the longest start that fits: one character more would not
                    probe = uicontrol(fig, 'Style', 'text', 'Position', box.Position, ...
                        'String', [full_text(1:numel(kept) + 1), char(8230)]);
                    test_case.verifyGreaterThan(probe.Extent(3), probe.Position(3), ...
                        [box_label, ': one more character would not fit']);
                    delete(probe);
                end
            end
        end
    end
end

function [location, spacing, label] = move_to(fig, state, figure_point)
% MOVE_TO  Move the pointer to figure_point (pixels) and run the mouse-move callback.
    fig.CurrentPoint = figure_point;
    callback = fig.WindowButtonMotionFcn;
    callback(fig, []);
    location = state.location;
    resolution = state.resolution;
    spacing = [state.width, state.width * resolution(2) / resolution(1)] ./ (resolution - 1);
    label = sprintf('width %g, pointer at figure point [%g %g]', state.width, figure_point);
end

function verify_fits(test_case, box, label)
% VERIFY_FITS  The box's text must be no wider than the box.
    test_case.verifyLessThanOrEqual(box.Extent(3), box.Position(3), ...
        sprintf('%s: "%s" fits its box', label, box.String));
end

function [fig, state] = start_explorer(test_case, readout, frame)
% START_EXPLORER  An explore-mode state, a hidden figure, the boxes asked for, and a first frame.
    state = explorer_state();
    state.resolution = [60, 40];
    state.center = frame{1};
    state.location = state.center;
    state.width = frame{2};
    state.depth_levels = 50;
    state.log_colour = true;
    state.cmap = hot(state.depth_levels);
    state.app_mode = 'explore';
    state.computation_mode = 'cpu';
    state.zoom_rect_frac = 0.1;
    state.zoom_rect_size = state.zoom_rect_frac * state.resolution;

    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [100, 100, state.resolution]);
    test_case.addTeardown(@close, fig);
    state.frame_axes = axes(fig, 'Position', [0, 0, 1, 1]);
    switch readout
        case 'none'  % left empty, as in a figure the GUI did not make
            state.show_x_center = [];
            state.show_y_center = [];
        case 'deleted'  % boxes deleted since they were made
            state.show_x_center = uicontrol(fig, 'Style', 'text');
            state.show_y_center = uicontrol(fig, 'Style', 'text');
            delete([state.show_x_center, state.show_y_center]);
        case 'live'  % the GUI's boxes, at its size, since a readout is fitted to its box
            state.show_x_center = uicontrol(fig, 'Style', 'text', ...
                'Position', [289, 8, 120, 20]);
            state.show_y_center = uicontrol(fig, 'Style', 'text', ...
                'Position', [439, 8, 120, 20]);
    end
    show_frame(state, generate_frame(state.width, state.center, state.resolution, ...
        state.depth_levels, state.log_colour, 'cpu'));
    test_case.assertNotEmpty(fig.WindowButtonMotionFcn, 'show_frame installed no callback');
end

function check_move(test_case, fig, state, figure_point, readout)
% CHECK_MOVE  Move the pointer to figure_point (pixels) and verify the rectangle and readout.
    fig.CurrentPoint = figure_point;
    ax = findobj(fig, 'Type', 'axes');
    pixel = ax.CurrentPoint(1, 1:2);
    state.location = [];
    width = state.width;
    resolution = state.resolution;

    callback = fig.WindowButtonMotionFcn;
    callback(fig, []);

    label = sprintf('%s readout, width %g, pointer at pixel [%g %g]', readout, width, pixel);
    test_case.verifyEqual(state.zoom_rect.Position, ...
        [pixel - state.zoom_rect_size / 2, state.zoom_rect_size], 'AbsTol', 1e-12, label);
    test_case.verifySize(state.location, [1, 1], label);
    expected = complex_at_pixel(pixel, state.center, width, resolution);
    test_case.verifyEqual(real(state.location), real(expected), label);
    test_case.verifyEqual(imag(state.location), imag(expected), label);  % from y (B2.22)
    if strcmp(readout, 'live')
        % to the pixel, across and down, as FRAME_GRID spaces them (B2.11)
        spacing = [width, width * resolution(2) / resolution(1)] ./ (resolution - 1);
        verify_readout(test_case, state.show_x_center.String, real(state.location), ...
            spacing(1), label);
        verify_readout(test_case, state.show_y_center.String, imag(state.location), ...
            spacing(2), label);
    end
end

function verify_readout(test_case, shown, value, spacing, label)
% VERIFY_READOUT  shown must read back as value to half a pixel, and its last digit fit one.
    label = sprintf('%s, box "%s"', label, shown);
    test_case.verifyEqual(str2double(shown), value, 'AbsTol', spacing / 2, label);
    point = strfind(shown, '.');
    test_case.assertNotEmpty(point, label);
    last_digit_step = 10^-(numel(shown) - point);
    test_case.verifyLessThan(last_digit_step, spacing, label);
    test_case.verifyGreaterThanOrEqual(last_digit_step, spacing / 10, label);
end
