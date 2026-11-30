function explore_click(state)
% EXPLORE_CLICK  Window-button-down callback: recentre on the clicked point, zoom, redraw.
%   explore_click(state)
%
%   Takes the clicked pixel from state.frame_axes, makes its complex-plane coordinate
%   (COMPLEX_AT_PIXEL, in the frame on screen) the new frame centre, and scales the frame
%   width by zoom_rect_frac on a normal (left) click (zoom in) or divides it by
%   zoom_rect_frac on an alt (right) click (zoom out), the click type being the
%   SelectionType of the figure that holds the axes. Any other click type recentres
%   without changing the width. The frame is then regenerated in the window's colour
%   mode (FRAME_VALUES), as MANDELBROT draws every frame, and drawn with show_frame.
%   The new centre and width are written to state only once that frame is computed, so a
%   compute that fails or is stopped with Ctrl+C leaves center, width, depth_map and the
%   frame on screen as they were, still in step, and the next click zooms from the frame
%   under the pointer (B2.39).
%   In gpu mode it first takes min_depth as the shallowest escape depth inside
%   depth_map, the frame on screen, which show_frame stores at every draw, over a window
%   the size of the zoom rectangle around the click, cut to the frame where it would
%   cross an edge (undoing the log scale first: depth_map is log(depth + 1), in either
%   colour mode), ignoring the interior's NaN pixels. It is NaN if
%   the window holds no escape, which generate_frame accepts, since min_depth only sets
%   its GPU path's first guess. If depth_map is not resolution in size (empty, or a frame
%   of another size, B2.10), there is no guess: min_depth stays empty, which
%   generate_frame takes as omitted. In cpu mode min_depth stays empty too; the CPU path
%   does not use it (B2.2). The frame's hard search cap is state.max_search_depth, which
%   MANDELBROT's max_search_depth input sets; where it is empty, the default, generate_frame's
%   own default applies. A click on a deep frame, one USE_PERTURBATION sends to the
%   perturbation path, gives the clicked point as decimal text (COMPLEX_AT_PIXEL), every
%   digit to a ten-thousandth of a pixel, and center keeps it as text while the new
%   frame is deep too; once it is not, center is turned back to double, so the view
%   computes on the direct path again, as before it went deep (B3.1). A centre from a
%   shallower frame stays double even when the zoom takes the frame deep, since text
%   would add no digits to it; GENERATE_FRAME reads either. A zoom in that would take
%   the width below 1e-290, the deepest GENERATE_FRAME computes, keeps the width and
%   only recentres, with the warning explore_click:too_deep. Everything is read from
%   and written to state, so a click in one window leaves every other window as it was
%   (O2.2). A press over the window's dock of controls (POINT_OVER_DOCK) does nothing:
%   the dock floats over the frame, but a click on it is not a click on the frame.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            frame_axes        read: the axes the frame is drawn in
%            depth_map         read, gpu mode only: the frame on screen, escape depths,
%                              log(depth + 1) (FRAME_VALUES), NaN for the interior;
%                              show_frame then writes the new frame there
%            center            read, and written once the new frame is computed: frame
%                              centre, complex-plane units; the clicked point after the
%                              click, as decimal text, a 1-by-2 string, if the click
%                              was on a deep frame and the new frame is deep too,
%                              otherwise double
%            width             read, and written once the new frame is computed: frame
%                              width, complex-plane units
%            zoom_rect_frac    read: zoom rectangle as a fraction of the frame, also the
%                              zoom factor
%            resolution        read: frame size [width height], pixels
%            depth_levels      read: how far past the shallowest escape to keep
%                              iterating, iterations
%            colour_mode       read: 'smooth' or 'layered' (FRAME_VALUES)
%            computation_mode  read: 'cpu' or 'gpu'
%            max_search_depth  read: hard cap on the search for the frame's shallowest
%                              escape, step index, or empty for generate_frame's default
%            dock              read: the dock's axes, or empty (POINT_OVER_DOCK)
% Output
%   none; the new frame is stored in state and drawn in its axes
%
% See also EXPLORER_STATE, EXPLORE_MOUSE_MOVE, GENERATE_FRAME, COMPLEX_AT_PIXEL,
%          SHOW_FRAME, USE_PERTURBATION, CENTER_PARTS, FRAME_VALUES, POINT_OVER_DOCK

    if point_over_dock(state)
        return  % a click on the dock, not on the frame
    end
    frame_axes = state.frame_axes;
    pixel_coords = get(frame_axes, 'CurrentPoint');
    pixel_coords = pixel_coords(1, [1, 2]);
    resolution = state.resolution;
    min_depth = [];  % no guess; generate_frame takes empty as omitted
    % the guess needs the frame on screen, which show_frame stores, at this resolution
    if strcmp(state.computation_mode, 'gpu') && isequal(size(state.depth_map), flip(resolution))
        % the zoom rectangle's window around the click, cut to the frame at its edges
        top_left = max(round(pixel_coords - state.zoom_rect_frac * resolution / 2), 1);
        bottom_right = min(round(pixel_coords + state.zoom_rect_frac * resolution / 2), ...
            resolution);
        depth_sub = state.depth_map(top_left(2):bottom_right(2), ...
            top_left(1):bottom_right(1));
        min_depth = min(exp(depth_sub(:)) - 1, [], 'omitnan');  % depth_map is log scaled
    end
    center = complex_at_pixel(pixel_coords, state.center, state.width, resolution);
    width = state.width;
    fig = ancestor(frame_axes, 'figure');
    if strcmp(get(fig, 'SelectionType'), 'normal')
        width = state.zoom_rect_frac * width;
        if ~(width >= 1e-290)
            width = state.width;
            warning('explore_click:too_deep', ['Width %g is the deepest zoom: a ' ...
                'frame narrower than 1e-290 would underflow double. Recentred only.'], ...
                width);
        end
    elseif strcmp(get(fig, 'SelectionType'), 'alt')
        width = width / state.zoom_rect_frac;
    end
    % text only while the frame needs its digits: zooming back out returns to double
    % (B3.1)
    if ~use_perturbation(center, width, resolution)
        [~, center] = center_parts(center);
    end
    % the frame first, and the new view written only once it is computed, so a compute
    % that fails or is stopped leaves the view with the frame on screen (B2.39)
    frame = frame_values(width, center, resolution, state.depth_levels, ...
        state.colour_mode, state.computation_mode, min_depth, state.max_search_depth);
    state.center = center;
    state.width = width;
    show_frame(state, frame);
end
