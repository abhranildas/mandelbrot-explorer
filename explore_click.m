function explore_click()
% EXPLORE_CLICK  Window-button-down callback: recentre on the clicked point, zoom, redraw.
%   explore_click()
%
%   Takes the clicked pixel from the current axes, makes its complex-plane coordinate the
%   new frame centre, and scales the frame width by zoom_rect_frac on a normal (left)
%   click (zoom in) or divides it by zoom_rect_frac on an alt (right) click (zoom out).
%   Any other click type recentres without changing the width. The frame is then
%   regenerated and drawn with show_frame. In gpu mode it first takes min_depth as the
%   shallowest escape depth inside depth_map, the frame on screen, which show_frame
%   stores at every draw, over a window the size of the zoom rectangle around the
%   click, cut to the frame where it would cross an edge (undoing log_colour first if
%   set; depth_map is in the current colour mode, since set_color_mode redraws),
%   ignoring the interior's NaN pixels. It is NaN if the window holds no escape, which
%   generate_frame accepts, since min_depth only sets its GPU path's first guess. If
%   depth_map is not resolution in size (empty, or a frame of another size, B2.10),
%   there is no guess: min_depth stays empty, which generate_frame takes as omitted. In
%   cpu mode min_depth stays empty too; the CPU path does not use it (B2.2). The
%   frame's hard search cap is the current figure's application data
%   'max_search_depth', which MANDELBROT_GUI's max-depth box sets on its own figure;
%   where it is not set or empty, as on a figure the GUI did not make, generate_frame's
%   default applies. A click on a frame narrower than 1e-11, with Advanpix installed, gives an
%   mp centre (COMPLEX_AT_PIXEL), and center keeps it, with every digit, while the
%   frame stays below 1e-11; once the new width is 1e-11 or wider, center is turned
%   back to double, so the view computes in double again, as before it went deep
%   (B3.1). A centre from a wider frame stays double even when the zoom takes the
%   width below 1e-11, since mp would add no digits to it; GENERATE_FRAME and
%   COMPLEX_AT_PIXEL convert their own copies.
%
% Inputs
%   none
% Output
%   none; the new frame is stored in the globals below and drawn in the current figure
% Globals
%   depth_map         read, gpu mode only: the frame on screen, escape depths, iterations
%                     (or log(depth + 1) if log_colour), NaN for the interior; show_frame
%                     then writes the new frame there
%   center            written: clicked point, complex-plane units; mp below a width of
%                     1e-11 if the click was on such a frame and Advanpix is installed,
%                     otherwise double
%   width             read and written: frame width, complex-plane units
%   zoom_rect_frac    read: zoom rectangle as a fraction of the frame, also the zoom factor
%   resolution        read: frame size [width height], pixels
%   depth_levels      read: how far past the shallowest escape to keep iterating, iterations
%   log_colour        read: logical; if true, depths are log(depth + 1)
%   computation_mode  read: 'cpu' or 'gpu'
% Figure application data (getappdata(gcf, name))
%   max_search_depth  read: hard cap on the search for the frame's shallowest escape,
%                     step index, or empty for generate_frame's default
%
% See also EXPLORE_MOUSE_MOVE, GENERATE_FRAME, PIXEL_TO_COMPLEX, SHOW_FRAME,
%          USE_MULTIPRECISION

    global depth_map center width zoom_rect_frac resolution depth_levels log_colour ...
        computation_mode
    pixel_coords = get(gca, 'CurrentPoint');
    pixel_coords = pixel_coords(1, [1, 2]);
    min_depth = [];  % no guess; generate_frame takes empty as omitted
    % the guess needs the frame on screen, which show_frame stores, at this resolution
    if strcmp(computation_mode, 'gpu') && isequal(size(depth_map), flip(resolution))
        % the zoom rectangle's window around the click, cut to the frame at its edges
        top_left = max(round(pixel_coords - zoom_rect_frac * resolution / 2), 1);
        bottom_right = min(round(pixel_coords + zoom_rect_frac * resolution / 2), resolution);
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
    % mp only while the frame needs its digits: zooming back out returns to double (B3.1)
    if ~use_multiprecision(width)
        center = double(center);
    end
    show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
        computation_mode, min_depth, getappdata(gcf, 'max_search_depth')));
end
