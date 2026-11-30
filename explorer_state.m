classdef explorer_state < handle
% EXPLORER_STATE  The state of one explorer window: its view, its settings, what it shows.
%   state = explorer_state()
%
%   One handle object per window, made by MANDELBROT when it builds its figure and
%   kept there as the figure's application data 'explorer_state', so that
%   getappdata(fig, 'explorer_state') returns it. The GUI's nested callbacks share it
%   through the GUI's workspace, and SHOW_FRAME, EXPLORE_CLICK and EXPLORE_MOUSE_MOVE
%   take it as an argument, so every one of them reads and writes the same object, and
%   a change made through it is seen by all of them at once. Two windows have two
%   objects, so nothing one window does reaches the other, and nothing outlives the
%   window or carries over to the next launch. A state made here holds the defaults
%   below, empty where no default is given; MANDELBROT sets every property it uses
%   at launch, and a test may build a state of its own for a figure the GUI did not
%   make.
%
%   Before O2.2 these were global variables shared by every window, and cmap_name,
%   max_search_depth, the movie's zoom and movie_seconds were the figure's application
%   data (B2.13). The pointer's location, the position boxes that showed it, their
%   readout_paused flags and the movie centre typed in them, x_center and y_center, went
%   with the boxes: the movie zooms in on the view's centre.
%
% Properties
%   The view
%   center            frame centre, complex-plane units: a complex double, or, while the
%                     frame is deep (USE_PERTURBATION), its parts as decimal text, a
%                     1-by-2 string with every digit (CENTER_PARTS, EXPLORE_CLICK, B3.1)
%   width             frame width, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the frame's shallowest escape to keep iterating,
%                     iterations
%   colour_mode       'smooth' (default), continuous depths, or 'layered', integer ones,
%                     each a band; both log(depth + 1), on a log scale (FRAME_VALUES)
%   computation_mode  'cpu' (default) or 'gpu'
%   max_search_depth  hard cap on the search for the frame's shallowest escape, step
%                     index, or empty (default) for GENERATE_FRAME's default
%   cmap_name         name of the escapes' colormap function, char, 'ember' by default
%   zoom_rect_frac    zoom rectangle as a fraction of the frame, also the zoom factor;
%                     MANDELBROT's zoom menu sets it to 1 / its entry
%   zoom_rect_size    zoom rectangle size [width height], pixels, zoom_rect_frac *
%                     resolution
%   app_mode          'explore' (default) or 'movie'
%   What the window shows, written by SHOW_FRAME
%   depth_map         the frame on screen: escape depths, log(depth + 1), continuous or
%                     integer as colour_mode says (FRAME_VALUES), NaN for the interior;
%                     empty before the first draw
%   cmap              the colormap installed for the escapes, n-by-3 RGB
%   zoom_rect         handle of the zoom rectangle, a rectangle object, explore mode
%                     only; in movie mode the deleted handle of the last one, or empty
%   The window's graphics, set when it is built
%   frame_axes        handle of the axes the frame is drawn in
%   scale_bar         handle of the scale bar's axes on the dock, which
%                     SHOW_SCALE_BAR redraws on every draw, or empty (default) for none
%   dock              handle of the dock's axes, the plate the controls float on over
%                     the frame's bottom, whose box POINT_OVER_DOCK reads, so a click on
%                     it does not zoom; empty (default) for none
%   The movie, read by Make Movie, which zooms in on the view's centre
%   movie_start_width the movie's first width, complex-plane units: the whole set, 5, or
%                     the launch width if wider; its last is the view's width
%   movie_seconds     the movie's length, seconds, or empty (default) for automatic, 1 s
%                     per decade of zoom and at least 2 s
%   movie_file        where the movie is written, char, its extension replaced by the
%                     profile's; '' (default) to ask with a save dialog each time (O2.7)
%   The screenshots
%   screenshot_folder where the screenshot button saves its images, char; 'screenshots'
%                     (default), relative to the current folder when it is pressed
%
% See also MANDELBROT, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE, GENERATE_FRAME

    properties
        center
        width
        resolution
        depth_levels
        colour_mode = 'smooth'
        computation_mode = 'cpu'
        max_search_depth = []
        cmap_name = 'ember'
        zoom_rect_frac
        zoom_rect_size
        app_mode = 'explore'
        depth_map = []
        cmap
        zoom_rect = []
        frame_axes
        scale_bar = []
        dock = []
        movie_start_width = 5
        movie_seconds = []
        movie_file = ''
        screenshot_folder = 'screenshots'
    end
end
