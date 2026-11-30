function explore_press(state)
% EXPLORE_PRESS  Window-button-down callback: a click zooms, a drag pans the view.
%   explore_press(state)
%
%   A left press on the frame waits to see what it is. Released within 4 screen pixels
%   of where it went down, it is a click, and EXPLORE_CLICK zooms as it always has; in
%   movie mode, where a click does not zoom, it does nothing. Moved further while held,
%   it is a drag: the pointer turns to a closed hand (GRAB_POINTER), the zoom rectangle
%   is hidden, and the frame on screen follows the pointer, by moving the axes' limits,
%   with nothing computed until the button is let go. Then the view's centre moves by
%   the drag, the point that was under the pointer when it went down being under it
%   again, through SHIFT_CENTER, so a deep view keeps every digit of its centre; the
%   frame is computed there, at the same width, and drawn (SHOW_FRAME), and the
%   pointer is put back as it was. As a click does, the drag writes the new centre to
%   state only once its frame is computed, so a compute that fails or is stopped
%   leaves the view, depth_map and the frame on screen as they were (B2.39).
%   Any other press, a right click, a double click, or one off the frame or before
%   there is a frame, goes straight to EXPLORE_CLICK in explore mode, as before, and
%   does nothing in movie mode. A press on the dock (POINT_OVER_DOCK) does nothing.
%   While the button is held the window's WindowButtonMotionFcn and WindowButtonUpFcn
%   are this press's; both are put back as they were when it is let go.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object; reads frame_axes, app_mode,
%          resolution, depth_map and zoom_rect, and, for a drag, what EXPLORE_CLICK
%          reads to compute a frame; writes center, and through SHOW_FRAME the rest
% Output
%   none
%
% See also EXPLORE_CLICK, SHOW_FRAME, SHIFT_CENTER, GRAB_POINTER, MANDELBROT,
%          POINT_OVER_DOCK

    if point_over_dock(state)
        return  % a press on the dock: neither a click nor a drag
    end
    frame_axes = state.frame_axes;
    fig = ancestor(frame_axes, 'figure');
    explore = strcmp(state.app_mode, 'explore');
    press = frame_axes.CurrentPoint(1, 1:2);
    on_frame = all(press >= 0.5 & press <= state.resolution + 0.5);
    if ~(strcmp(get(fig, 'SelectionType'), 'normal') && on_frame && ...
            isequal(size(state.depth_map), flip(state.resolution)))
        if explore
            explore_click(state)
        end
        return
    end

    limits = {frame_axes.XLim, frame_axes.YLim, frame_axes.XLimMode, frame_axes.YLimMode};
    callbacks = {fig.WindowButtonMotionFcn, fig.WindowButtonUpFcn};
    pointer = {fig.Pointer, fig.PointerShapeCData, fig.PointerShapeHotSpot};
    shown = getpixelposition(frame_axes);
    per_pixel = shown(3) / diff(limits{1});  % screen pixels per frame pixel
    moved = [0, 0];  % the pointer's movement since the press, frame pixels
    dragging = false;
    set(fig, 'WindowButtonMotionFcn', @drag, 'WindowButtonUpFcn', @release);

    % The pointer moved with the button held: once it is more than 4 screen pixels from
    % the press, move the frame on screen with it.
    function drag(~, ~)
        at = frame_axes.CurrentPoint(1, 1:2);
        % the axes' limits are shifted by -moved, so the point is that much off too
        offset = [frame_axes.XLim(1) - limits{1}(1), frame_axes.YLim(1) - limits{2}(1)];
        moved = at - offset - press;
        if ~dragging
            if norm(moved) * per_pixel <= 4
                return
            end
            dragging = true;
            [cdata, hotspot] = grab_pointer();
            set(fig, 'Pointer', 'custom', 'PointerShapeCData', cdata, ...
                'PointerShapeHotSpot', hotspot);
            show_zoom_rect('off')
        end
        set(frame_axes, 'XLim', limits{1} - moved(1), 'YLim', limits{2} - moved(2));
    end

    % The button let go: a click zooms, a drag computes the view it moved to.
    function release(~, ~)
        drag()
        set(fig, 'WindowButtonMotionFcn', callbacks{1}, 'WindowButtonUpFcn', callbacks{2});
        if ~dragging
            if explore
                explore_click(state)
            end
            return
        end
        set(fig, 'Pointer', pointer{1}, 'PointerShapeCData', pointer{2}, ...
            'PointerShapeHotSpot', pointer{3});
        resolution = state.resolution;
        width = state.width;
        % the frame moved by moved, so the centre is the point that was -moved from it
        spacing = [width / (resolution(1) - 1), width * resolution(2) / resolution(1) / ...
            (resolution(2) - 1)];
        center = shift_center(state.center, [-moved(1), moved(2)] .* spacing, width, ...
            resolution);
        min_depth = [];
        if strcmp(state.computation_mode, 'gpu')
            min_depth = min(exp(state.depth_map(:)) - 1, [], 'omitnan');
        end
        try
            frame = frame_values(width, center, resolution, state.depth_levels, ...
                state.colour_mode, state.computation_mode, min_depth, ...
                state.max_search_depth);
        catch failure
            put_back_limits()
            show_zoom_rect('on')
            rethrow(failure)
        end
        put_back_limits()
        state.center = center;
        show_frame(state, frame);
    end

    function put_back_limits()
        set(frame_axes, 'XLim', limits{1}, 'YLim', limits{2}, 'XLimMode', limits{3}, ...
            'YLimMode', limits{4});
    end

    function show_zoom_rect(visible)
        if isscalar(state.zoom_rect) && isgraphics(state.zoom_rect)
            state.zoom_rect.Visible = visible;
        end
    end
end
