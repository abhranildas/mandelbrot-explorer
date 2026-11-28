function mandelbrot_gui(options)
% MANDELBROT_GUI  Mandelbrot set explorer in a figure with a control panel.
%   mandelbrot_gui
%   mandelbrot_gui(name, value, ...)
%   mandelbrot_gui(name = value, ...)
%
%   Sets the window's state, a new EXPLORER_STATE (below), from the inputs, each of
%   which defaults to the launch value it had before it was an input (O2.4), except
%   computation_mode, which defaults to the GPU whenever one is usable, builds a
%   hidden black figure with a row of controls along its bottom edge and the frame's
%   axes above the row, resolution pixels in size (the layout is below), shows it
%   centred on the screen and, in 'explore' mode, draws the first frame, width wide at
%   center, with show_frame, which makes left and right clicks zoom in and out
%   (explore_click) and keeps the centre readout current (explore_mouse_move). Every
%   control starts at the input it sets. The figure's WindowStyle is set to 'normal' on
%   the figure itself, so that it keeps its size even when the root default WindowStyle
%   is 'docked'; the root defaults are left alone. Each call opens a window of its own,
%   with a state of its own, so two windows can be open at once, and neither a click
%   nor a setting in one changes the other.
%
%   For example, to open where the deleted script mandelbrot.m opened, 500x500 at width
%   1e-11, with a zoom rectangle a fifth of the frame:
%     mandelbrot_gui(center = -0.840018751752592 + 0.224304941677260i, width = 1e-11, ...
%         resolution = [500, 500], zoom_rect_frac = 0.2)
%   The name = value form needs R2021a or later; the name, value form, and the
%   arguments block that checks the inputs, R2019b or later.
%
%   The controls, and what their nested callbacks below do as written:
%     Zoom Movie         a toggle button, released at launch; set_app_mode switches
%                        app_mode. Pressed, it switches to movie mode: it turns the two
%                        centre boxes into edit boxes, sets x_center and y_center to the
%                        current centre and shows them in full in the boxes, swaps the
%                        'Position:' label for 'Center:', shows Make Movie, the 'Zoom:',
%                        '10^' and 'Seconds:' labels and the zoom-level and movie-time
%                        boxes, all hidden in explore mode, and gives the centre boxes
%                        tooltips (set_movie_controls), and redraws the current frame,
%                        which leaves no zoom rectangle and no mouse callback, so a click
%                        does not zoom (SHOW_FRAME). A number typed in a box and entered
%                        is stored in x_center or y_center by enter_x_callback or
%                        enter_y_callback if it is a finite real number; anything else is
%                        refused with a warning (mandelbrot_gui:invalid_center), and the
%                        box goes back to the stored value. Released again, it switches
%                        back to explore mode: it turns the centre boxes back into
%                        readouts (a readout too long for its box at a deep zoom is cut
%                        to fit and given in full in the box's tooltip,
%                        EXPLORE_MOUSE_MOVE, B3.11), hides every control movie mode
%                        shows, so the controls are as they were at launch (B2.23), and
%                        redraws the current view, at the width and centre it had, so the
%                        zoom rectangle follows the pointer and clicks zoom again from
%                        where they left off (B2.15); Make Movie does not change the view
%                        (B2.28). Either way the frame on screen is redrawn from
%                        depth_map, as the colormap menu does, without computing it again
%                        (S3.6). It replaced a pair of Explore / Movie radio buttons.
%     Make Movie         make_movie_callback renders a movie zooming in on
%                        complex(x_center, y_center) (a part that is empty or not a
%                        finite real number is taken from center), from the view's width
%                        down by the zoom-level and over the movie-time settings below.
%                        The movie centre is Make Movie's own: it leaves center, width
%                        and the frame on screen as they were, so the view is unchanged
%                        (B2.28): round(movie_seconds * 30) frames, the first width
%                        wide, each one after it the same fraction of the one before,
%                        the last 10^zoom_exponent times narrower than the first
%                        (MOVIE_WIDTHS). Each frame is coloured as explore mode would
%                        show it, with ESCAPE_COLORMAP(cmap_name, n), n from
%                        COLOUR_SCALE of that frame (B3.8). Make Movie first asks where
%                        to save the movie, with a save dialog (UIPUTFILE) that offers
%                        movie.mp4 in the current folder, and writes nothing if it is
%                        cancelled; launched with a movie_file, it writes there instead,
%                        without asking (O2.7). The extension is always the profile's:
%                        one typed is replaced. WRITE_MOVIE renders the frames in parfor
%                        loops and writes them at 30 frames per second, a block of
%                        frames at a time, so a long movie never has to fit in memory
%                        whole (B2.29). Where VideoWriter has no MPEG-4 profile, as on
%                        Linux, the movie is Motion JPEG, .avi, with a warning
%                        (MOVIE_PROFILE, B3.2), and the dialog offers movie.avi. A
%                        waitbar (MOVIE_WAITBAR) shows how many frames are written,
%                        after each block; its Cancel button stops the movie once the
%                        block being rendered is written, and the file keeps the frames
%                        written up to there, as after an error (B2.29). The waitbar is
%                        closed when Make Movie ends, finished, stopped or failed. Make
%                        Movie prints the full path of the file it wrote, and says so if
%                        the movie was stopped short. Without the Parallel Computing
%                        Toolbox the parfor loops still run, one frame after another in
%                        the client.
%     Colours            set_color_mode sets log_colour from the selected button, 1 (log
%                        scale) for bright and 0 for smooth, and redraws the current
%                        frame. The button of the log_colour input is selected at launch.
%     resolution menu    set_resolution sets resolution, [width height] in pixels, to the
%                        chosen entry, shown as WxH: 1920x1080, 1280x720, 1100x600 (the
%                        default launch resolution), 858x480, 480x360 or 352x240, and the
%                        launch resolution, which is selected at launch and, if it is not
%                        one of these, is added as an entry of its own, in order of width
%                        and then height, largest first. Entries of up to 10 characters,
%                        such as 10000x9999, fit the menu whole; a longer one is drawn cut
%                        short. It sets zoom_rect_size to match, resizes the figure so
%                        that the frame is shown one screen pixel per frame pixel, and
%                        redraws the view at the same centre and width, the frame's extent
%                        across; its extent down follows the new aspect ratio. The window
%                        keeps its top-left corner, and is moved only as far as it takes to
%                        lie on its monitor, the one it overlaps most, clear of the taskbar
%                        (B3.10).
%                        The figure is laid out as at launch (below): the frame above
%                        the control row, which keeps its size, and a frame narrower
%                        than the row is centred across a figure as wide as the row, on
%                        black, so every control stays on the figure. A frame the screen
%                        cannot hold with the row below it, such as 1920x1080 on a
%                        1920x1080 screen, is still computed at full size, which Make
%                        Movie renders the movie at, but is shown scaled down to fit,
%                        its aspect ratio kept, with the warning
%                        mandelbrot_gui:frame_exceeds_screen; a launch resolution too
%                        big for the screen is shown the same way. An entry outside the
%                        list, which only code can make, is refused with the warning
%                        mandelbrot_gui:invalid_resolution.
%     colormap menu      set_color_map sets the escapes' colormap, the state's cmap_name
%                        (below), to the chosen entry, lower-cased, and redraws the
%                        frame on screen from depth_map without recomputing it. Every
%                        draw then colours the escapes with ESCAPE_COLORMAP(cmap_name,
%                        n), n from COLOUR_SCALE of the frame drawn, and Make Movie
%                        colours each movie frame the same way, from its own
%                        COLOUR_SCALE. The interior stays black whatever the map: gray
%                        and copper, which start at black, lose that first row, and no
%                        offered map has a black row anywhere else. The cmap_name input
%                        is selected at launch: by default Hot, the colouring before the
%                        menu worked.
%     colour levels      enter_color_levels sets depth_levels, how many steps past the
%                        frame's shallowest escape to keep iterating, to the number typed,
%                        a positive integer, and redraws the current view. The box starts
%                        at the depth_levels input.
%     max depth         enter_max_depth sets the state's max_search_depth, the hard cap
%                        on the search for the frame's shallowest escape (GENERATE_FRAME),
%                        to the number typed, a positive integer, or to empty, which means
%                        GENERATE_FRAME's default, and redraws the current view. Every
%                        draw, click and movie frame passes it to GENERATE_FRAME. The box
%                        starts at the max_search_depth input, by default empty.
%     zoom level, movie time (movie mode)
%                        set_zoom_level and set_movie_time store the number typed, a
%                        positive number, in the state's zoom_exponent (the movie's
%                        whole zoom, a power of ten: the box sits under the label
%                        'Zoom:' and follows the label '10^') and movie_seconds (its
%                        length, seconds: the box sits under the label 'Seconds:'),
%                        which Make Movie reads. They start at the inputs of the same
%                        names, by default 0.5 and 2: 60 frames, each about 0.981 times
%                        the width of the one before, a zoom of about a quarter of a
%                        decade a second. A movie time must give Make Movie at least 2
%                        frames, so it must be 0.05 s or more. Each box's tooltip says
%                        what it sets (B2.34). Each frame costs about as much as a
%                        redraw, so a long movie is slow; it is written a block of
%                        frames at a time, so its length does not limit it by memory
%                        (B2.29).
%     GPU checkbox       set_gpu_mode sets computation_mode to 'gpu' when ticked and to
%                        'cpu' when cleared, and redraws the current view if the mode
%                        changed. Both modes draw the same frame; a frame computed in
%                        Advanpix mp is drawn on the CPU in either, with one warning per
%                        session, since the GPU computes in double only (B3.4), and
%                        the box stays ticked. It starts ticked when the GUI launches on
%                        the GPU, which by default it does whenever canUseGPU() is true;
%                        a computation_mode input of 'cpu' launches it cleared. Ticked
%                        while canUseGPU() is false, it clears itself, warns
%                        (mandelbrot_gui:no_gpu) and stays on the CPU. When there is no
%                        usable GPU at launch the checkbox is disabled, greyed out, with a
%                        tooltip saying why, and a computation_mode input of 'gpu' gives
%                        the same warning and launches on the CPU, the checkbox cleared.
%
%   A number typed in the colour-levels, max-depth, zoom-level or movie-time box that
%   breaks the box's rule is refused, as a bad movie centre is: the setting keeps its
%   previous value, the box is reset to show it, and a warning says what was ignored,
%   with the identifier mandelbrot_gui:invalid_color_levels, :invalid_max_depth,
%   :invalid_zoom_level or :invalid_movie_time. The colormap menu likewise refuses an
%   entry outside its list (mandelbrot_gui:invalid_colormap), which only code can make.
%
%   Each control that recomputes the frame (the Colours buttons, the resolution menu,
%   the colour-levels and max-depth boxes and the GPU checkbox), and a click
%   (EXPLORE_CLICK), computes the new frame before it writes anything to the state. If
%   the compute fails or is stopped with Ctrl+C, every setting keeps its previous value,
%   the window keeps its size, depth_map and the frame on screen stay as they were, and
%   the control is set back to show the state's setting, so what the window shows is
%   always the frame of its state's view, and the next click, readout, switch of mode or
%   Make Movie reads that view (B2.39).
%
%   Layout, in figure pixels (B2.27). The controls fill a strip 56 pixels tall along the
%   bottom of the figure, and the frame's axes sit above it, resolution pixels in size,
%   so no control covers the frame: the figure is resolution(2) + 56 pixels tall, and as
%   wide as the wider of the frame and the row, 1046 pixels, with the frame centred
%   across it. Left to right, 6 to 8 pixels apart: the Zoom Movie toggle button, 76 by
%   42, and the Colours group, 76 by 56, its two buttons one above the other; the '10^'
%   label and the zoom-level and movie-time boxes (movie mode); the two centre boxes,
%   120 pixels each, sized for the readouts rather than for full precision, with the '+
%   i' label between them; the resolution menu, the colormap menu, the colour-levels box
%   and the max-depth box; Make Movie (movie mode); and the GPU checkbox. The controls
%   are 20 pixels tall, from 8 up, and the two buttons, Zoom Movie and Make Movie, 42 by
%   76, each wide enough for its bold text. The 'Position:' or 'Center:' label sits
%   above the real-part box, 'Zoom:' above the '10^' label, 'Seconds:' above the
%   movie-time box (movie mode), and each menu's or box's label, 'Resolution:',
%   'Colormap:', 'Color Levels:' or 'Max Depth:', above it, 19 pixels tall, from 31 up.
%   Every edit box, each colour button, Zoom Movie and Make Movie has a tooltip saying
%   what it sets or does; the centre boxes only in movie mode, where they are edit boxes
%   (B2.34). Every label, button and box is at least as wide and as tall as its text's
%   Extent, a radio button or checkbox with 16 pixels more for its glyph, and each menu
%   at least as wide as its widest entry's Extent with 19 pixels more for its arrow
%   (B2.32), except a centre box in movie mode, an edit box that holds the centre in
%   full, '%.17g', and scrolls it if it is wider (a readout too long for its box is cut
%   to fit, B3.11); and no two visible controls overlap, in either mode. Every position
%   is fixed in pixels, so the row keeps its size whatever the frame's. An earlier
%   version made the controls scale with the window, by putting each in normalized
%   units; they are now fixed in pixels, and the window is sized to the frame, because
%   the frame is shown one screen pixel per frame pixel and each control is sized to its
%   text, whose font does not scale. So the window cannot be resized by hand (its Resize
%   property is 'off', B2.37), which would stretch the frame and slide it under the row
%   with nothing to lay it out again; the resolution menu is the way to change its size.
%
% Inputs
%   Name-value arguments, all optional, checked by the arguments block below; each name
%   is the EXPLORER_STATE property it sets at launch. Names match in any case and may
%   be shortened to any unambiguous start (MATLAB's own rule), so Center or Res works.
%   A value that breaks its rule is refused with an error before any window opens, the
%   arguments block's "Invalid value for '<name>' argument." followed by the rule.
%   center            frame centre, complex-plane units: a finite numeric scalar, real
%                     or complex; default -0.840018751752590 + 0.224304941677271i
%   width             frame width, complex-plane units: a finite positive real scalar;
%                     default 5. Below 1e-11 the frame is computed in Advanpix mp
%                     (GENERATE_FRAME); the centre is taken in double either way
%   resolution        frame size [width height], pixels: two positive integers, a row or
%                     a column; default [1100 600]. Any size: one not on the resolution
%                     menu is added to it (above)
%   depth_levels      how far past the frame's shallowest escape to keep iterating,
%                     iterations: a positive integer; default 50
%   zoom_rect_frac    zoom rectangle as a fraction of the frame, which is also the zoom
%                     factor of a click: a real number strictly between 0 and 1; default
%                     0.1
%   log_colour        1 or true for a log colour scale (bright), 0 or false for a linear
%                     one (smooth); default 1
%   cmap_name         the escapes' colormap: one of the colormap menu's names, in any
%                     case (Jet, HSV, Hot, Cool, Spring, Summer, Autumn, Winter, Gray,
%                     Bone, Copper, Pink, Lines); default 'hot'
%   computation_mode  'cpu' or 'gpu', in any case; default 'gpu' if canUseGPU() is
%                     true, else 'cpu'. 'gpu' without a usable GPU warns
%                     (mandelbrot_gui:no_gpu) and launches on the CPU
%   max_search_depth  hard cap on the search for the frame's shallowest escape, step
%                     index: a positive integer, or empty for GENERATE_FRAME's default;
%                     default empty
%   zoom_exponent     Make Movie's whole zoom, first frame to last, as a power of ten: a
%                     finite positive real number; default 0.5
%   movie_seconds     Make Movie's movie length, seconds: a finite number giving at
%                     least 2 frames at 30 per second, 0.05 or more; default 2
%   movie_file        where Make Movie writes its movie, without asking: a file name or
%                     path, text, its extension replaced by the profile's (.mp4, or .avi
%                     without MPEG-4), a relative one taken from the current folder when
%                     Make Movie is pressed; default '', which makes Make Movie ask with
%                     a save dialog
%   Text values may be char or string. Each value is stored as double, or as lower-case
%   char for cmap_name and computation_mode, and as char for movie_file. The launch
%   mode, always explore, Zoom Movie released, and Make Movie's frame rate, 30 per
%   second, are not inputs.
% Output
%   none; the explorer runs in a new figure, and Make Movie writes a movie, .mp4, or .avi
%   without MPEG-4, where the save dialog or the movie_file input says
% State
%   The window's state is one EXPLORER_STATE, a handle object made at launch and kept as
%   the figure's application data 'explorer_state', so getappdata(fig, 'explorer_state')
%   returns it. The nested callbacks below share it through this function's workspace,
%   and pass it to show_frame, explore_click and explore_mouse_move, which install the
%   mouse callbacks with it; no global variable is used (O2.2). At launch:
%   resolution        the input; the resolution menu writes it
%   center            the input; read by Make Movie, as the default for a movie centre
%                     part not typed, and never written by it
%   location          equal to center; read on switching to explore mode, for the
%                     real-part readout
%   width             the input; kept on a switch of mode; read by Make Movie, as the
%                     movie's first width
%   depth_levels      the input; the colour-levels box writes it
%   cmap              hot(depth_levels), the escapes' colormap (the interior is drawn
%                     black); show_frame replaces it on every draw, the first one
%                     included
%   depth_map         read by the colormap menu and the Zoom Movie button: the
%                     frame on screen, which show_frame stores, always the frame of
%                     the view's settings (B2.39)
%   log_colour        the input; the Colours buttons write it
%   computation_mode  the input, or 'cpu' if it is 'gpu' and no GPU is usable; the GPU
%                     checkbox writes it
%   max_search_depth  the input; the max-depth box writes it, and every draw here, Make
%                     Movie and explore_click read it
%   cmap_name         the input; the colormap menu writes it, and show_frame and Make
%                     Movie read it
%   zoom_rect_frac    the input
%   zoom_rect_size    zoom_rect_frac * resolution; the resolution menu updates it
%   app_mode          'explore'; the Zoom Movie button writes it
%   frame_axes        the axes above the control row
%   show_x_center     the box showing the real part of location
%   show_y_center     the box showing the imaginary part of location
%   x_center          written on switching to movie mode, by enter_x_callback and by
%                     Make Movie; read by Make Movie
%   y_center          written on switching to movie mode, by enter_y_callback and by
%                     Make Movie; read by Make Movie
%   zoom_exponent     the input; the zoom-level box writes it, and Make Movie reads it
%   movie_seconds     the input; the movie-time box writes it, and Make Movie reads it
%   movie_file        the input; Make Movie reads it, and asks where to save if it is
%                     empty
%
% See also EXPLORER_STATE, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          FORMAT_COORDINATE, ESCAPE_COLORMAP, COLOUR_SCALE, MOVIE_WIDTHS, WRITE_MOVIE,
%          MOVIE_PROFILE, MOVIE_WAITBAR, SCREEN_WORK_AREA

    % the launch view and settings (see the header's Inputs); each default is the value
    % the GUI launched with before these were inputs (O2.4), except computation_mode's,
    % the GPU whenever one is usable
    arguments
        options.center (1, 1) {mustBeNumeric, mustBeFinite} = ...
            -0.840018751752590 + 0.224304941677271i
        options.width (1, 1) {mustBeNumeric, mustBeReal, mustBeFinite, mustBePositive} = 5
        options.resolution (1, 2) {mustBeNumeric, mustBeReal, mustBeInteger, ...
            mustBePositive} = [1100, 600]
        options.depth_levels (1, 1) {mustBeNumeric, mustBeReal, mustBeInteger, ...
            mustBePositive} = 50
        options.zoom_rect_frac (1, 1) {mustBeNumeric, mustBeReal, ...
            mustBeGreaterThan(options.zoom_rect_frac, 0), ...
            mustBeLessThan(options.zoom_rect_frac, 1)} = 0.1
        options.log_colour (1, 1) {must_be_log_colour} = 1
        options.cmap_name {must_be_colormap_name} = 'hot'
        options.computation_mode {must_be_computation_mode} = default_computation_mode()
        options.max_search_depth {must_be_search_cap} = []
        options.zoom_exponent (1, 1) {mustBeNumeric, mustBeReal, mustBeFinite, ...
            mustBePositive} = 0.5
        options.movie_seconds (1, 1) {must_be_movie_time} = 2
        options.movie_file {mustBeTextScalar} = ''
    end

    % this window's state, shared by every callback below and every helper they call
    % (see the header); one per window, so two windows never share a view (O2.2)
    state = explorer_state();

    % overall parameters, from the inputs:
    state.resolution = double(options.resolution);  % in pixels
    state.center = double(options.center);  % frame centre
    state.location = state.center;
    state.depth_levels = double(options.depth_levels);  % adaptive number of depth levels
    state.log_colour = double(options.log_colour);  % 1: logarithmic colour map
    state.cmap = hot(state.depth_levels);  % colour map for the escapes; interior is black
    initial_width = double(options.width);  % initial frame width on complex plane
    state.app_mode = 'explore';  % 'explore' or 'movie'
    state.computation_mode = lower(char(options.computation_mode));  % 'cpu' or 'gpu'
    if strcmp(state.computation_mode, 'gpu') && ~canUseGPU()
        % as the GPU checkbox does when ticked without a usable GPU
        warning('mandelbrot_gui:no_gpu', ...
            'No usable GPU (canUseGPU() is false); staying on the CPU.');
        state.computation_mode = 'cpu';
    end
    state.zoom_rect_frac = double(options.zoom_rect_frac);  % zoom rectangle, frame fraction
    movie_frame_rate = frames_per_second();  % Make Movie's movie, frames per second

    % WindowStyle must come before Position, which cannot be set on a docked figure. An
    % earlier version set this as a root default, DefaultFigureWindowStyle; it is now set
    % on the app's own figure, so the session's defaults are untouched (B2.12). The window
    % cannot be resized by hand, since nothing would lay it out again; the resolution
    % menu sets its size, which Resize 'off' does not stop code from doing (B2.37).
    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Color', 'k', ...
        'Position', [0, 0, state.resolution(1), state.resolution(2)], ...
        'MenuBar', 'none', 'NumberTitle', 'off', 'Resize', 'off');
    frame_axes = axes(fig, 'Units', 'pixels');  % placed above the control row, below
    state.frame_axes = frame_axes;  % where show_frame draws, and the clicks are read
    setappdata(fig, 'explorer_state', state);  % the window's state, kept with it

    % the settings the controls below set, from the inputs (see the header)
    state.cmap_name = lower(char(options.cmap_name));  % by default 'hot'
    state.max_search_depth = double(options.max_search_depth);  % empty: the default
    state.zoom_exponent = double(options.zoom_exponent);  % by default 10^0.5 in all
    state.movie_seconds = double(options.movie_seconds);  % by default 60 frames at 30 fps
    state.movie_file = char(options.movie_file);  % by default '': Make Movie asks where (O2.7)

    % The control row, in figure pixels (see the header for the layout). Each control is
    % 20 pixels tall, from 8 up, and each label 19, the height of its text, from 31 up,
    % above the control it names; each is as wide as its text needs (B2.27).

    % The Zoom Movie toggle button, at the left end of the row, where a pair of Explore /
    % Movie radio buttons was: pressed, it switches to movie mode, and released, back to
    % explore mode (set_app_mode). As tall as Make Movie, and as wide as the Colours
    % group; 'Zoom Movie' is 72 pixels wide in bold.
    uicontrol(fig, ...
        'Style', 'togglebutton', 'String', 'Zoom Movie', 'Value', 0, ...
        'Position', [1, 8, 76, 42], 'FontWeight', 'bold', ...
        'TooltipString', ['Show the zoom movie''s settings, its centre, zoom and ', ...
        'length, and Make Movie; press again to go back to exploring'], ...
        'Callback', @set_app_mode);

    color_mode = uibuttongroup(fig, ...
        'Title', 'Colours', 'BackgroundColor', 'black', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Units', 'pixels', 'Position', [83, 1, 76, 56], ...
        'SelectionChangedFcn', @set_color_mode);
    % One above the other, in pixels from the group's inner lower-left corner, 1 and 21
    % up. The group's inner area is 43 pixels tall until the window is drawn, and 39 once
    % its title is drawn, so the buttons, 19 tall with 1 between, fill exactly the 39
    % (B2.36).
    uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'bright', 'ForegroundColor', 'white', ...
        'Position', [4, 21, 66, 19], 'FontWeight', 'bold', ...
        'TooltipString', 'Log colour scale: colours spaced by log(depth + 1)');

    color_mode_smooth = uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'smooth', 'ForegroundColor', 'white', ...
        'Position', [4, 1, 66, 19], 'FontWeight', 'bold', ...
        'TooltipString', 'Linear colour scale: colours spaced by escape depth');
    if ~state.log_colour
        % the launch colour mode; setting SelectedObject calls no callback
        color_mode.SelectedObject = color_mode_smooth;
    end

    % The two centre boxes are 120 pixels wide, sized for the readouts explore mode
    % writes rather than for full precision: every readout down to a frame width of
    % 1e-12, past the double-precision limit of 1e-11, at every resolution entry, at most
    % 19 characters such as '-0.8400187517525900', 113 pixels in the default font, and
    % every double readout of a part of magnitude 1/16 or more at any zoom, such as
    % '-0.33191198118970400', 119. A longer readout, of a part nearer zero at a deeper
    % zoom or in mp, is cut to fit by explore_mouse_move, in full in the box's tooltip
    % (B3.11). They were 145 wide, enough for any '%.17g' text (B2.26). In movie mode,
    % as edit boxes, they hold the centre in full, '%.17g', which reads back as the same
    % double; a text wider than the box scrolls in it.
    show_x_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [289, 8, 120, 20]);

    show_y_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [439, 8, 120, 20]);
    % the readouts explore_mouse_move writes, through the state
    state.show_x_center = show_x_center;
    state.show_y_center = show_y_center;

    current_center_text = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [289, 31, 53, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Position:');

    uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [412, 8, 24, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '+  i');

    set_center_text = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [289, 31, 46, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Center:');

    % the movie boxes' labels (movie mode): 'Zoom:' above the '10^' label and the
    % zoom-level box, 'Seconds:' above the movie-time box; each box also has a tooltip
    % saying what it sets (B2.34)
    zoom_level_label = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [165, 31, 40, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Zoom:');

    movie_time_label = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [227, 31, 56, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Seconds:');

    zoom_level_text = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [165, 8, 26, 19], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '10^ ');

    % like every edit box here, these keep the default colours, black text on a box the
    % system draws white; a black background hid their text (B2.24)
    zoom_level = uicontrol(fig, ...
        'Style', 'edit', 'Position', [193, 8, 30, 20], ...
        'String', setting_string(state.zoom_exponent), ...
        'TooltipString', ['The movie''s whole zoom, a power of ten: its last frame is ', ...
        '10^value times narrower than its first, which is as wide as the view'], ...
        'Visible', 'off', 'Callback', @set_zoom_level);

    movie_time = uicontrol(fig, ...
        'Style', 'edit', 'Position', [227, 8, 30, 20], ...
        'String', setting_string(state.movie_seconds), ...
        'TooltipString', sprintf(['The movie''s length in seconds, at %d frames per ', ...
        'second: %g s or more, for at least 2 frames'], movie_frame_rate, ...
        1.5 / movie_frame_rate), ...
        'Visible', 'off', 'Callback', @set_movie_time);

    % the resolution menu's entries, [width height] pixels, one per row, shown as WxH;
    % the launch resolution is one of them, and is selected at launch. The menu is 88
    % pixels wide: a menu draws its entry whole only with 19 pixels beside it for the
    % arrow, and '1920x1080' is 58 wide in the default font (B2.32), '10000x9999' 64
    resolution_list = [1920, 1080; 1280, 720; 1100, 600; 858, 480; 480, 360; 352, 240];
    if ~ismember(state.resolution, resolution_list, 'rows')
        % a launch resolution not on the list is an entry of its own, in order (O2.4)
        resolution_list = sortrows([resolution_list; state.resolution], [-1, -2]);
    end
    uicontrol(fig, ...
        'Style', 'popupmenu', ...
        'Position', [567, 8, 88, 20], ...
        'String', compose('%dx%d', resolution_list), ...
        'Value', find(ismember(resolution_list, state.resolution, 'rows')), ...
        'Callback', @set_resolution);

    uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [567, 31, 67, 19], ...
        'String', 'Resolution:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    cmap_list = colormap_names();  % the menu's entries, which cmap_name must be one of

    % 94 pixels, wider than its label and than its widest entry, 'Summer', with the 19
    % pixels for the arrow, 62 (B2.32); it gave 26 to the movie boxes' labels (B2.34)
    uicontrol(fig, ...
        'Style', 'popup', 'String', cmap_list, ...
        'Value', find(strcmpi(cmap_list, state.cmap_name)), ...
        'Position', [661, 8, 94, 20], ...
        'Callback', @set_color_map);

    uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [661, 31, 62, 19], ...
        'String', 'Colormap:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [761, 8, 70, 20], ...
        'String', setting_string(state.depth_levels), ...
        'TooltipString', ['Steps past the frame''s shallowest escape to keep iterating, ', ...
        'a positive integer; a point not escaped by then is drawn black, as interior'], ...
        'Callback', @enter_color_levels);

    uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [761, 31, 78, 19], ...
        'String', 'Color Levels:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [845, 8, 70, 20], ...
        'String', setting_string(state.max_search_depth), ...
        'TooltipString', 'Hard cap on the search for the first escape; empty for the default', ...
        'Callback', @enter_max_depth);

    uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [845, 31, 70, 19], ...
        'String', 'Max Depth:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    gpu_mode = uicontrol(fig, ...
        'Style', 'checkbox', 'Position', [1003, 8, 44, 20], ...
        'String', 'GPU', 'BackgroundColor', 'Black', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Value', double(strcmp(state.computation_mode, 'gpu')), ...
        'Visible', 'on', 'Callback', @set_gpu_mode);
    if ~canUseGPU()
        set(gpu_mode, 'Enable', 'off', ...
            'TooltipString', 'No usable GPU (canUseGPU() is false)');
    end

    % 'Make Movie' is 70 pixels wide in bold; 76, as wide as Zoom Movie
    make_movie_button = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'pushbutton', ...
        'Position', [921, 8, 76, 42], 'String', 'Make Movie', 'FontWeight', 'bold', ...
        'TooltipString', ['Render the zoom movie and save it: asks where, offering ', ...
        'movie.mp4 in the current folder (movie.avi where MPEG-4 is not available)'], ...
        'Callback', @make_movie_callback);

    % The figure is the frame with the control row below it, as wide as the wider of the
    % two, and the axes show the frame above the row, centred across, one screen pixel
    % per frame pixel (B2.27).
    row_extent = control_extent();
    fig.Position(3:4) = [max(state.resolution(1), row_extent(1)), ...
        state.resolution(2) + row_extent(2)];
    frame_axes.Position = [floor((fig.Position(3) - state.resolution(1)) / 2) + 1, ...
        row_extent(2) + 1, state.resolution];
    frame_axes.Units = 'normalized';

    % Initialize the UI. The figure's own units are normalized, as fit_figure_to_frame
    % and launch_fits_screen leave them; the controls stay in pixels (header, Layout).
    fig.Units = 'normalized';

    % Assign a name to appear in the window title.
    fig.Name = 'Mandelbrot Explorer';

    % Move the window to the center of the screen.
    movegui(fig, 'center')
    fits_screen = launch_fits_screen();

    % Make the window visible, and let the window system draw it.
    asked = getpixelposition(fig);  % the window as laid out above, pixels
    fig.Visible = 'on';
    drawnow

    % A launch resolution too big for the screen, with the row below it, is fitted as a
    % resolution menu entry is: shown scaled down, with a warning (O2.4). One that fits,
    % the default included, keeps the layout above. The first window MATLAB shows in a
    % session is sized with assumed borders, 3 pixels at the sides and bottom and 29 at
    % the top where this window system draws 8, 8 and 31, and once drawn it sometimes
    % keeps that outer edge, reading its inside 10 by 7 pixels smaller, for good (B2.38).
    % So a window drawn at any other size is given the position asked for again, once.
    drawn = getpixelposition(fig);
    if ~fits_screen
        fit_figure_to_frame()
    elseif any(abs(drawn(3:4) - asked(3:4)) > 0.5)
        fig.Units = 'pixels';
        fig.Position = asked;
        fig.Units = 'normalized';
    end

    % Draw the first frame.
    if strcmp(state.app_mode, 'explore')
        state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
        state.width = initial_width;
        draw_current_frame()
    end

    %%%%%% Program the Functionality of Features %%%%%%

    % Arguments of every nested callback below:
    %   src      handle of the control whose callback fired (for the Colours group's
    %            SelectionChangedFcn, the button group itself)
    %   event    event data; for SelectionChangedFcn a structure with the fields
    %              EventName  'SelectionChanged' (read only)
    %              OldValue   handle of the previously selected object, or empty
    %              NewValue   handle of the currently selected object
    %   A callback that does not read src or event takes ~ in its place; each callback is
    %   called with these two arguments only.

    % Zoom Movie toggle button: switch app_mode, to movie mode when it is pressed (Value
    % 1) and back to explore mode when it is released (Value 0), rearrange the controls,
    % and redraw.
    function set_app_mode(src, ~)
        if get(src, 'Value')
            state.app_mode = 'movie';
            set_movie_controls(true)
            % the movie centre starts as the view's, shown in full in the boxes
            state.x_center = real(state.center);
            state.y_center = imag(state.center);
            set(show_x_center, 'String', format_coordinate(state.x_center));
            set(show_y_center, 'String', format_coordinate(state.y_center));
            redraw_frame_on_screen()
        else
            state.app_mode = 'explore';
            set_movie_controls(false)
            state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
            redraw_frame_on_screen()  % the same view: width and centre are kept (B2.15)
        end
    end

    % A switch of mode: draw the frame on screen again, so that show_frame swaps the
    % mouse callbacks and the zoom rectangle for the new mode. The view's settings have
    % not changed, so that frame is depth_map, and it is not computed again (S3.6); only
    % if no frame has been drawn yet is one generated. Every setting is written only once
    % its frame is computed (B2.39), so depth_map is the view's frame even after a redraw
    % that failed or was stopped.
    function redraw_frame_on_screen()
        if isempty(state.depth_map)
            draw_current_frame()
        else
            show_frame(state, state.depth_map)
        end
    end

    % Show the movie controls and make the centre boxes editable (in_movie true), or hide
    % them and turn the boxes back into readouts (false), leaving the controls as they
    % are at launch (B2.23). The movie-only controls are the 'Center:' label, Make Movie,
    % the 'Zoom:', '10^' and 'Seconds:' labels and the zoom-level and movie-time boxes;
    % 'Position:' is shown only in explore mode. As edit boxes the centre boxes have a
    % tooltip saying what they set; as readouts, under 'Position:', none (B2.34).
    function set_movie_controls(in_movie)
        movie_only = [set_center_text, make_movie_button, zoom_level_label, ...
            zoom_level_text, ...
            zoom_level, movie_time_label, movie_time];
        if in_movie
            set(movie_only, 'Visible', 'on');
            current_center_text.Visible = 'off';
            set(uicontrol(show_x_center), 'Style', 'edit', 'Callback', @enter_x_callback, ...
                'TooltipString', ['Real part of the movie''s centre, which Make Movie ', ...
                'zooms in on, complex-plane units']);
            set(uicontrol(show_y_center), 'Style', 'edit', 'Callback', @enter_y_callback, ...
                'TooltipString', ['Imaginary part of the movie''s centre, which ', ...
                'Make Movie zooms in on, complex-plane units']);
        else
            set(movie_only, 'Visible', 'off');
            current_center_text.Visible = 'on';
            set(uicontrol(show_x_center), 'Style', 'text', 'Callback', '', ...
                'TooltipString', '');
            set(uicontrol(show_y_center), 'Style', 'text', 'Callback', '', ...
                'TooltipString', '');
        end
    end

    % Make Movie button: render the zoom movie towards the movie centre and write it
    % where the save dialog or the movie_file input says, .mp4, or .avi without MPEG-4
    % (B3.2), with a waitbar that can stop it (O2.7), and print the file's path.
    function make_movie_callback(~, ~)
        % A part that is missing or not a finite real number falls back to the view's.
        if ~is_center_part(state.x_center)
            state.x_center = real(state.center);
        end
        if ~is_center_part(state.y_center)
            state.y_center = imag(state.center);
        end
        % the movie's own centre: the view's center is left alone (B2.28)
        movie_center = complex(state.x_center, state.y_center);
        % from the view's width, by the zoom-level and movie-time settings
        widths = movie_widths(state.width, state.zoom_exponent, ...
            state.movie_seconds, movie_frame_rate);

        render_frame = movie_frame_renderer(widths, movie_center, state.resolution, ...
            state.depth_levels, state.log_colour, state.computation_mode, ...
            state.max_search_depth, state.cmap_name);

        profile = movie_profile();  % MPEG-4, or Motion JPEG AVI with a warning (B3.2)
        file_name = movie_file_name(state.movie_file, profile);  % asks if not given
        if isempty(file_name)
            fprintf('Make Movie cancelled: no movie written.\n');
            return
        end
        n_frames = numel(widths);
        [~, short_name] = fileparts(file_name);
        [progress, progress_bar] = movie_waitbar(n_frames, ['Make Movie: ', ...
            short_name]);
        closer = onCleanup(@() delete(progress_bar));  % finished, stopped or failed alike

        tic
        [movie_file, frames_written] = write_movie(file_name, movie_frame_rate, ...
            n_frames, render_frame, [], profile, progress);
        toc;
        if frames_written < n_frames
            fprintf('Movie stopped after %d of %d frames, written to %s\n', ...
                frames_written, n_frames, movie_file);
        else
            fprintf('Movie written to %s\n', movie_file);  % .mp4, or .avi without MPEG-4
        end
    end

    % Centre real-part box, movie mode: store the typed value in x_center, if it is valid.
    function enter_x_callback(src, ~)
        state.x_center = read_center_part(src, state.x_center, 'real');
    end

    % Centre imaginary-part box, movie mode: store the typed value in y_center, if valid.
    function enter_y_callback(src, ~)
        state.y_center = read_center_part(src, state.y_center, 'imaginary');
    end

    % Colours buttons: set log_colour from the selected button's label, and redraw.
    function set_color_mode(src, event)
        get_color_mode = get(event.NewValue, 'String');
        log_colour = state.log_colour;
        if strcmp(get_color_mode, 'bright')
            log_colour = 1;
        elseif strcmp(get_color_mode, 'smooth')
            log_colour = 0;
        end
        draw_with_setting('log_colour', log_colour, @() select_colour_button(src));
    end

    % Select the Colours button of the state's log_colour, bright for 1 and smooth for 0;
    % setting SelectedObject calls no callback.
    function select_colour_button(group)
        labels = {'smooth', 'bright'};
        group.SelectedObject = findall(group, 'Style', 'radiobutton', ...
            'String', labels{1 + logical(state.log_colour)});
    end

    % Zoom-level box, movie mode: store the movie's whole zoom, a power of ten, if valid.
    function set_zoom_level(src, ~)
        state.zoom_exponent = read_setting(src, state.zoom_exponent, ...
            @is_positive_number, false, 'mandelbrot_gui:invalid_zoom_level', ...
            'the zoom level, a power of ten, must be a finite positive number');
    end

    % Movie-time box, movie mode: store the movie's length in seconds, if valid: it must
    % give Make Movie at least 2 frames.
    function set_movie_time(src, ~)
        state.movie_seconds = read_setting(src, state.movie_seconds, ...
            @(value) is_positive_number(value) && round(value * movie_frame_rate) >= 2, ...
            false, 'mandelbrot_gui:invalid_movie_time', ...
            sprintf(['the movie time, in seconds, must be a finite number giving at ', ...
            'least 2 frames at %d per second, %g s or more'], movie_frame_rate, ...
            1.5 / movie_frame_rate));
    end

    % Colormap menu: set the escapes' colormap from the chosen entry, and recolour.
    function set_color_map(src, ~)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= numel(cmap_list))
            previous = find(strcmpi(cmap_list, state.cmap_name));
            set(src, 'Value', previous);
            warning('mandelbrot_gui:invalid_colormap', ...
                'Ignored menu entry %s: there are %d colormaps; kept %s.', ...
                mat2str(choice), numel(cmap_list), cmap_list{previous});
            return
        end
        state.cmap_name = lower(cmap_list{choice});
        if ~isempty(state.depth_map)
            % the same frame, recoloured; show_frame reads cmap_name from the state
            show_frame(state, state.depth_map)
        end
    end

    % Colour-levels box: set depth_levels to the typed value, if valid, and redraw.
    function enter_color_levels(src, ~)
        [depth_levels, accepted] = read_setting(src, state.depth_levels, ...
            @is_positive_integer, false, 'mandelbrot_gui:invalid_color_levels', ...
            'the colour levels must be a positive integer, iterations');
        if accepted
            draw_with_setting('depth_levels', depth_levels, ...
                @() set(src, 'String', setting_string(state.depth_levels)));
        end
    end

    % Max-depth box: set the hard search cap to the typed value, if valid, and redraw.
    function enter_max_depth(src, ~)
        [cap, accepted] = read_setting(src, state.max_search_depth, ...
            @is_positive_integer, true, 'mandelbrot_gui:invalid_max_depth', ...
            'the max depth must be a positive integer, or empty for the default');
        if accepted
            draw_with_setting('max_search_depth', cap, ...
                @() set(src, 'String', setting_string(state.max_search_depth)));
        end
    end

    % GPU checkbox: compute on the GPU when ticked and a GPU is usable, and redraw.
    function set_gpu_mode(src, ~)
        if get(src, 'Value') && ~canUseGPU()
            set(src, 'Value', 0);
            warning('mandelbrot_gui:no_gpu', ...
                'No usable GPU (canUseGPU() is false); staying on the CPU.');
        end
        if get(src, 'Value')
            computation_mode = 'gpu';
        else
            computation_mode = 'cpu';
        end
        if ~strcmp(computation_mode, state.computation_mode)
            draw_with_setting('computation_mode', computation_mode, ...
                @() set(src, 'Value', strcmp(state.computation_mode, 'gpu')));
        end
    end

    % A redraw of the current view with its settings as they are: generate the frame from
    % this window's state and draw it in this window, whichever figure is current.
    function draw_current_frame()
        show_frame(state, view_frame())
    end

    % A redraw of the current view with one setting, name, changed to value. The frame is
    % generated first, and the setting is written to the state only once it is, just
    % before show_frame draws it, so a compute that fails or is stopped with Ctrl+C leaves
    % the setting, depth_map and the frame on screen as they were, still in step (B2.39).
    % In that case only, show_control is then called, to make the control that asked for
    % the change show the state's setting again.
    function draw_with_setting(name, value, show_control)
        in_step = onCleanup(@() show_unless_set(state, name, value, show_control));
        frame = view_frame(name, value);
        state.(name) = value;
        show_frame(state, frame)
    end

    % The current view's frame, from this window's state, search cap included; if name
    % is given, with that setting taken as value instead of the state's, which is only
    % read.
    function frame = view_frame(name, value)
        settings = struct('width', state.width, 'center', state.center, ...
            'resolution', state.resolution, 'depth_levels', state.depth_levels, ...
            'log_colour', state.log_colour, 'computation_mode', state.computation_mode, ...
            'max_search_depth', state.max_search_depth);
        if nargin > 0
            settings.(name) = value;
        end
        frame = generate_frame(settings.width, settings.center, settings.resolution, ...
            settings.depth_levels, settings.log_colour, settings.computation_mode, [], ...
            settings.max_search_depth);
    end

    % Resolution menu: set resolution from the chosen entry, refit the figure, and redraw.
    function set_resolution(src, ~)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= size(resolution_list, 1))
            previous = find(ismember(resolution_list, state.resolution, 'rows'));
            if ~isempty(previous)
                set(src, 'Value', previous);
            end
            warning('mandelbrot_gui:invalid_resolution', ...
                'Ignored menu entry %s: there are %d resolutions; kept %dx%d.', ...
                mat2str(choice), size(resolution_list, 1), state.resolution(1), ...
                state.resolution(2));
            return
        end
        resolution = resolution_list(choice, :);
        % As in draw_with_setting: the frame first, then the settings and the window, so a
        % compute that fails or is stopped leaves them all as they were, and puts the menu
        % back on the state's entry (B2.39).
        in_step = onCleanup(@() show_unless_set(state, 'resolution', resolution, ...
            @() set(src, 'Value', find(ismember(resolution_list, state.resolution, 'rows')))));
        frame = view_frame('resolution', resolution);  % the same centre and width
        state.resolution = resolution;
        state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
        fit_figure_to_frame()
        show_frame(state, frame)
    end

    % Resize the figure, and place the axes in it, so that the frame is shown one screen
    % pixel per frame pixel, above the control row and centred across a figure at least
    % as wide as the row, as at launch (B2.27).
    % The window keeps its top-left corner where the screen allows, and is moved only as
    % far as it takes to lie wholly on the work area (SCREEN_WORK_AREA) of the monitor
    % that holds it, the one it overlaps most, so the control row along its bottom stays
    % in view and a window on a second monitor stays there (B3.10). If the work area
    % cannot hold the frame and the row, the frame is shown scaled down to fit above the
    % row, its aspect ratio kept, and a warning says so.
    % The axes are placed from the figure size asked for, never from a size read back
    % after the resize (B2.33). The first figure MATLAB shows in a session is sized with
    % assumed borders, and once the window system has drawn it, MATLAB keeps its outer
    % edge and reads its inside up to 8 by 5 pixels smaller for a moment before giving it
    % the size asked for again. A size read back then would leave the frame that much too
    % small, and warn that it does not fit.
    function fit_figure_to_frame()
        row = control_extent();  % width and height of the control row, pixels

        drawnow  % a window just shown takes on its real borders before they are measured
        fig.Units = 'pixels';
        window = fig.Position;  % inside the window's borders and title bar
        outer = fig.OuterPosition;
        border_low = window(1:2) - outer(1:2);  % left border, bottom border
        border_high = outer(1:2) + outer(3:4) - window(1:2) - window(3:4);  % right, top
        screen = screen_work_area(outer);  % of the monitor that holds the window (B3.10)
        % the largest frame that fits, above the row, inside the borders
        room = screen(3:4) - border_low - border_high - [0, row(2)];
        shown = round(min([1, room ./ state.resolution]) * state.resolution);
        figure_size = [max(shown(1), row(1)), shown(2) + row(2)];
        corner = [window(1), window(2) + window(4) - figure_size(2)];  % same top-left
        lowest = screen(1:2) + border_low;
        highest = screen(1:2) + screen(3:4) - border_high - figure_size;
        fig.Position = [max(min(corner, highest), lowest), figure_size];

        % centred across, directly above the row, as fractions of the figure asked for
        frame_axes.Units = 'normalized';
        frame_axes.Position = [floor((figure_size(1) - shown(1)) / 2), row(2), shown] ...
            ./ [figure_size, figure_size];
        fig.Units = 'normalized';
        if any(shown < state.resolution)
            warning('mandelbrot_gui:frame_exceeds_screen', ...
                ['The %dx%d frame does not fit on the screen: it is computed at %dx%d ', ...
                'and shown scaled down to %dx%d.'], state.resolution(1), state.resolution(2), ...
                state.resolution(1), state.resolution(2), shown(1), shown(2));
        end
    end

    % True if the window as laid out at launch, its frame, control row and borders, fits
    % on the work area (SCREEN_WORK_AREA) of the monitor that holds it. The borders are
    % those MATLAB assumes for a window not yet drawn; fit_figure_to_frame, called when
    % this is false, measures them again once the window is shown.
    function fits = launch_fits_screen()
        fig.Units = 'pixels';
        outer = fig.OuterPosition;  % the figure asked for, with its borders and title bar
        fig.Units = 'normalized';
        screen = screen_work_area(outer);
        fits = all(outer(3:4) <= screen(3:4));
    end

    % The control row's size, [width height] in pixels: the right and top edges of the
    % figure's controls and button groups, hidden ones included, in figure pixels.
    function extent = control_extent()
        children = allchild(fig);
        controls = children(ismember(get(children, 'Type'), {'uicontrol', 'uibuttongroup'}));
        extent = [0, 0];
        for control = controls'
            box = getpixelposition(control);
            extent = max(extent, box(1:2) + box(3:4) - 1);
        end
    end
end

function render_frame = movie_frame_renderer(widths, movie_center, resolution, ...
    depth_levels, log_colour, computation_mode, search_cap, cmap_name)
% MOVIE_FRAME_RENDERER  Make Movie's frame k, as a function of k, for WRITE_MOVIE's parfor loops.
%   render_frame = movie_frame_renderer(widths, movie_center, resolution, depth_levels, ...
%       log_colour, computation_mode, search_cap, cmap_name)
%
%   Frame k is GENERATE_FRAME's frame of width widths(k) at movie_center, coloured as
%   SHOW_FRAME would show it: by DEPTH_TO_RGB with ESCAPE_COLORMAP(cmap_name, n), n from
%   COLOUR_SCALE of that frame, so each distinct escape depth of every frame has a row
%   of its own, and the movie frame is pixel for pixel the frame explore mode draws,
%   whatever frame was on screen when Make Movie was pressed (B2.25, B3.8). The handle
%   is made here, in a local function rather than in Make Movie's nested callback, so
%   that it holds only these values, copied when it is made, plain numbers and a char,
%   and not the GUI's workspace or its EXPLORER_STATE, which would otherwise go to every
%   parfor worker with it (B2.29, O2.2).
%
% Inputs
%   widths            1-by-n_frames frame widths, complex-plane units (MOVIE_WIDTHS)
%   movie_center      the movie's centre, complex scalar, complex-plane units
%   resolution        frame size [width height], pixels
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are coloured on a log scale
%   computation_mode  'cpu' or 'gpu'
%   search_cap        hard cap on the search for the shallowest escape, step index, or
%                     empty for GENERATE_FRAME's default
%   cmap_name         name of the escapes' colormap function, char (ESCAPE_COLORMAP)
% Output
%   render_frame      function handle, k -> the RGB image of frame k, resolution(2) by
%                     resolution(1) by 3

    colour = @(frame) depth_to_rgb(frame, escape_colormap(cmap_name, colour_scale(frame)));
    render_frame = @(k) colour(generate_frame(widths(k), movie_center, resolution, ...
        depth_levels, log_colour, computation_mode, [], search_cap));
end

function file_name = movie_file_name(movie_file, profile)
% MOVIE_FILE_NAME  Where Make Movie writes its movie, without an extension, asking if need be.
%   file_name = movie_file_name(movie_file, profile)
%
%   With movie_file given, it is used as it is, without asking. Otherwise a save dialog
%   (UIPUTFILE) asks for the file, offering movie and the profile's extension in the
%   current folder, the file Make Movie always wrote before it asked (O2.7); it asks
%   before overwriting a file that exists. Cancelling the dialog gives ''. Either way
%   the extension is dropped, since VideoWriter adds the profile's own to a name without
%   one and would add it after any other, giving movie.mov.mp4 for movie.mov.
%
% Inputs
%   movie_file  where to write, char, any extension; '' to ask
%   profile     the VideoWriter profile the movie is written with, char
% Output
%   file_name   path without an extension, char, as WRITE_MOVIE takes it; '' if the
%               dialog was cancelled

    if isempty(movie_file)
        profiles = VideoWriter.getProfiles();
        extension = profiles(strcmp({profiles.Name}, profile)).FileExtensions{1};
        [name, folder] = uiputfile({['*', extension], sprintf('%s (*%s)', profile, ...
            extension)}, 'Save the movie as', fullfile(pwd, ['movie', extension]));
        if isequal(name, 0)
            file_name = '';
            return
        end
        movie_file = fullfile(folder, name);
    end
    [folder, name] = fileparts(movie_file);
    file_name = fullfile(folder, name);
end

function show_unless_set(state, name, value, show_control)
% SHOW_UNLESS_SET  Call show_control unless a setting in state holds value (B2.39).
%   show_unless_set(state, name, value, show_control)
%
%   Called through onCleanup when a redraw that was to set state.(name) to value ends,
%   finished, failed or stopped with Ctrl+C. If the setting does not hold value, the
%   redraw did not get as far as writing it, and show_control is called to make the
%   control that asked for it show the state's value again.
%
% Inputs
%   state         the window's EXPLORER_STATE
%   name          the setting, an EXPLORER_STATE property name, char
%   value         the value the redraw was to write
%   show_control  function handle, no inputs: sets the control from the state
% Output
%   none

    if ~isequal(state.(name), value)
        show_control()
    end
end

function value = read_center_part(box, previous, part_name)
% READ_CENTER_PART  The number typed in a centre box, or the previous one if it is not valid.
%   value = read_center_part(box, previous, part_name)
%
%   Reads the box's String with str2double. A finite real number is returned as it is.
%   Anything else (text, an empty box, Inf, NaN, a complex number) is refused: the box
%   is reset to previous, written in full by FORMAT_COORDINATE ('%.17g'), a warning
%   with the identifier mandelbrot_gui:invalid_center says what was ignored, and
%   previous is returned.
%
% Inputs
%   box        handle of the edit box that was typed in
%   previous   the stored part before this entry, complex-plane units
%   part_name  'real' or 'imaginary', for the warning
% Output
%   value      the part to store, complex-plane units

    typed = get(box, 'String');
    value = str2double(typed);
    if ~is_center_part(value)
        value = previous;
        set(box, 'String', format_coordinate(value));
        warning('mandelbrot_gui:invalid_center', ...
            'Ignored "%s": the centre''s %s part must be a finite real number; kept %s.', ...
            typed, part_name, format_coordinate(value));
    end
end

function valid = is_center_part(value)
% IS_CENTER_PART  True if value can be one part of the movie centre.
%   valid = is_center_part(value)
%
% Inputs
%   value  anything
% Output
%   valid  true if value is a finite, real, numeric scalar

    valid = isnumeric(value) && isscalar(value) && isreal(value) && isfinite(value);
end

function [value, accepted] = read_setting(box, previous, is_valid, allow_empty, ...
    warning_id, rule)
% READ_SETTING  The number typed in a settings box, or the previous one if it is not valid.
%   [value, accepted] = read_setting(box, previous, is_valid, allow_empty, warning_id, rule)
%
%   Reads the box's String with str2double, as READ_CENTER_PART reads a centre box. A
%   number that is_valid accepts is returned as it is; so is an empty box, as [], if
%   allow_empty. Anything else is refused: the box is reset to previous, written by
%   SETTING_STRING, a warning with the identifier warning_id says what was ignored and
%   why, and previous is returned.
%
% Inputs
%   box          handle of the edit box that was typed in
%   previous     the setting before this entry, a number, or [] for a default
%   is_valid     function handle: true for a number the setting can take
%   allow_empty  logical; if true, an empty or blank box is accepted, as []
%   warning_id   identifier of the warning for a refused entry, char
%   rule         what the setting must be, char, for the warning
% Output
%   value     the setting to store, a number, or [] for the default
%   accepted  true if the typed entry was taken, false if it was refused

    typed = strtrim(char(get(box, 'String')));
    if allow_empty && isempty(typed)
        value = [];
        accepted = true;
    else
        value = str2double(typed);
        accepted = is_valid(value);
    end
    if ~accepted
        value = previous;
        set(box, 'String', setting_string(value));
        if isempty(value)
            kept = 'the default';
        else
            kept = setting_string(value);
        end
        warning(warning_id, 'Ignored "%s": %s; kept %s.', typed, rule, kept);
    end
end

function text = setting_string(value)
% SETTING_STRING  How a settings box shows its value: up to 15 significant digits, '' if empty.
%   text = setting_string(value)
%
% Inputs
%   value  a real number, or [] for a default
% Output
%   text   char; '' for []

    if isempty(value)
        text = '';
    else
        text = num2str(value, 15);
    end
end

function valid = is_positive_integer(value)
% IS_POSITIVE_INTEGER  True if value is a finite, real, numeric scalar integer of at least 1.
%   valid = is_positive_integer(value)
%
% Inputs
%   value  anything
% Output
%   valid  logical scalar

    valid = is_positive_number(value) && value == round(value);
end

function valid = is_positive_number(value)
% IS_POSITIVE_NUMBER  True if value is a finite, real, numeric scalar greater than 0.
%   valid = is_positive_number(value)
%
% Inputs
%   value  anything
% Output
%   valid  logical scalar

    valid = isnumeric(value) && isscalar(value) && isreal(value) && isfinite(value) ...
        && value > 0;
end

function names = colormap_names()
% COLORMAP_NAMES  The colormap menu's entries, as it shows them, which cmap_name must be one of.
%   names = colormap_names()
%
%   Each name, lower-cased, is a colormap function that ESCAPE_COLORMAP calls.
%
% Inputs
%   none
% Output
%   names  13-by-1 cell array of char

    names = {'Jet', 'HSV', 'Hot', 'Cool', 'Spring', 'Summer', 'Autumn', ...
        'Winter', 'Gray', 'Bone', 'Copper', 'Pink', 'Lines'}';
end

function rate = frames_per_second()
% FRAMES_PER_SECOND  Make Movie's movie frame rate, frames per second: 30.
%   rate = frames_per_second()
%
%   Kept in one place for Make Movie, the movie-time box and the movie_seconds input's
%   check.
%
% Inputs
%   none
% Output
%   rate  30, frames per second

    rate = 30;
end

function must_be_log_colour(value)
% MUST_BE_LOG_COLOUR  Error unless value can be the log_colour input: 0, 1, false or true.
%   must_be_log_colour(value)
%
%   A validator for the arguments block of MANDELBROT_GUI, which prefixes its message
%   with the argument's name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier mandelbrot_gui:invalid_log_colour

    if ~((isnumeric(value) || islogical(value)) && isscalar(value) ...
            && (value == 0 || value == 1))
        error('mandelbrot_gui:invalid_log_colour', ['Value must be 1 or true, for a ', ...
            'log colour scale (bright), or 0 or false, for a linear one (smooth).']);
    end
end

function must_be_colormap_name(value)
% MUST_BE_COLORMAP_NAME  Error unless value names an entry of the colormap menu, in any case.
%   must_be_colormap_name(value)
%
%   A validator for the arguments block of MANDELBROT_GUI, which prefixes its message
%   with the argument's name.
%
% Inputs
%   value  anything; char or a string scalar to pass
% Output
%   none; errors with the identifier mandelbrot_gui:invalid_colormap, which the colormap
%   menu also warns with when it refuses an entry

    names = colormap_names();
    if ~(is_text(value) && any(strcmpi(names, value)))
        error('mandelbrot_gui:invalid_colormap', ...
            'Value must be one of the colormap menu''s names, in any case: %s.', ...
            strjoin(names, ', '));
    end
end

function must_be_computation_mode(value)
% MUST_BE_COMPUTATION_MODE  Error unless value is 'cpu' or 'gpu', in any case.
%   must_be_computation_mode(value)
%
%   A validator for the arguments block of MANDELBROT_GUI, which prefixes its message
%   with the argument's name. Whether a GPU is usable is not checked here: the GUI
%   warns and launches on the CPU if not.
%
% Inputs
%   value  anything; char or a string scalar to pass
% Output
%   none; errors with the identifier mandelbrot_gui:invalid_computation_mode

    if ~(is_text(value) && any(strcmpi({'cpu', 'gpu'}, value)))
        error('mandelbrot_gui:invalid_computation_mode', 'Value must be ''cpu'' or ''gpu''.');
    end
end

function mode = default_computation_mode()
% DEFAULT_COMPUTATION_MODE  The computation_mode input's default: 'gpu' if a GPU is usable.
%   mode = default_computation_mode()
%
%   'gpu' when canUseGPU() is true and 'cpu' otherwise, so the GUI computes on the GPU
%   whenever it can, unless it is launched with computation_mode 'cpu'.
%
% Inputs
%   none
% Output
%   mode  'gpu' or 'cpu', char

    if canUseGPU()
        mode = 'gpu';
    else
        mode = 'cpu';
    end
end

function must_be_search_cap(value)
% MUST_BE_SEARCH_CAP  Error unless value can be the max_search_depth input.
%   must_be_search_cap(value)
%
%   The max-depth box's rule: a positive integer, or empty for GENERATE_FRAME's
%   default. A validator for the arguments block of MANDELBROT_GUI, which prefixes its
%   message with the argument's name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier mandelbrot_gui:invalid_max_depth, which the
%   max-depth box also warns with when it refuses an entry

    if ~((isnumeric(value) && isempty(value)) || is_positive_integer(value))
        error('mandelbrot_gui:invalid_max_depth', ['Value must be a positive integer, ', ...
            'step index, or empty for the default.']);
    end
end

function must_be_movie_time(value)
% MUST_BE_MOVIE_TIME  Error unless value can be the movie_seconds input.
%   must_be_movie_time(value)
%
%   The movie-time box's rule: a finite number of seconds giving Make Movie at least 2
%   frames. A validator for the arguments block of MANDELBROT_GUI, which prefixes its
%   message with the argument's name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier mandelbrot_gui:invalid_movie_time, which the
%   movie-time box also warns with when it refuses an entry

    rate = frames_per_second();
    if ~(is_positive_number(value) && round(value * rate) >= 2)
        error('mandelbrot_gui:invalid_movie_time', ['Value must be a finite number of ', ...
            'seconds giving at least 2 frames at %d per second, %g or more.'], rate, ...
            1.5 / rate);
    end
end

function valid = is_text(value)
% IS_TEXT  True if value is a char row vector or a string scalar.
%   valid = is_text(value)
%
% Inputs
%   value  anything
% Output
%   valid  logical scalar

    valid = (ischar(value) && isrow(value)) || (isstring(value) && isscalar(value));
end
