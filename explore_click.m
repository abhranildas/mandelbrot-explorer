function explore_click()
% EXPLORE_CLICK  Window-button-down callback: recentre on the clicked point, zoom, redraw.
%   explore_click()
%
%   Takes the clicked pixel from the current axes, makes its complex-plane coordinate the
%   new frame centre, and scales the frame width by zoom_rect_frac on a normal (left)
%   click (zoom in) or divides it by zoom_rect_frac on an alt (right) click (zoom out).
%   Any other click type recentres without changing the width. The frame is then
%   regenerated and drawn with show_frame. In gpu mode it first takes min_depth as the
%   shallowest escape depth inside the current depth_map, over a window the size of the
%   zoom rectangle around the click (undoing log_colour first if set), ignoring the
%   interior's NaN pixels; it is NaN if the window holds no escape, which generate_frame
%   accepts, since min_depth only sets its GPU path's first guess. In cpu mode min_depth
%   stays empty, which generate_frame takes as omitted; its CPU path does not use it.
%
% Inputs
%   none
% Output
%   none; the new frame is stored in the globals below and drawn in the current figure
% Globals
%   depth_map         read: previous frame, gpu mode only; written: the new frame, escape
%                     depths, iterations (or log(depth + 1) if log_colour), NaN for the
%                     interior
%   center            written: clicked point, complex-plane units
%   width             read and written: frame width, complex-plane units
%   zoom_rect_frac    read: zoom rectangle as a fraction of the frame, also the zoom factor
%   resolution        read: frame size [width height], pixels
%   depth_levels      read: how far past the shallowest escape to keep iterating, iterations
%   log_colour        read: logical; if true, depths are log(depth + 1)
%   computation_mode  read: 'cpu' or 'gpu'
%
% See also EXPLORE_MOUSE_MOVE, GENERATE_FRAME, PIXEL_TO_COMPLEX, SHOW_FRAME

    global depth_map center width zoom_rect_frac resolution depth_levels log_colour ...
        computation_mode
    pixel_coords = get(gca, 'CurrentPoint');
    pixel_coords = pixel_coords(1, [1, 2]);
    min_depth = [];  % no guess; generate_frame takes empty as omitted
    if strcmp(computation_mode, 'gpu')
        top_left = round(pixel_coords - zoom_rect_frac * resolution / 2);
        bottom_right = round(pixel_coords + zoom_rect_frac * resolution / 2);
        depth_sub = depth_map(top_left(2):bottom_right(2), top_left(1):bottom_right(1));
        if log_colour
            min_depth = min(exp(depth_sub(:)) - 1, [], 'omitnan');
        else
            min_depth = min(depth_sub(:), [], 'omitnan');
        end
    end
    center = pixel_to_complex(pixel_coords);
    if strcmp(get(gcf, 'SelectionType'), 'normal')
        width = zoom_rect_frac * width;
    elseif strcmp(get(gcf, 'SelectionType'), 'alt')
        width = width / zoom_rect_frac;
    end
    depth_map = generate_frame(width, center, resolution, depth_levels, log_colour, ...
        computation_mode, min_depth);
    show_frame(depth_map);
end
