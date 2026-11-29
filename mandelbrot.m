function mandelbrot(options)
% MANDELBROT  Mandelbrot set explorer in a figure with a control panel.
%   mandelbrot
%   mandelbrot(name, value, ...)
%   mandelbrot(name = value, ...)
%
%   Sets the window's state, a new EXPLORER_STATE (below), from the inputs, each of
%   which defaults to the launch value it had before it was an input (O2.4), except
%   computation_mode, which defaults to the GPU whenever one is usable, builds a
%   hidden charcoal figure with a row of controls along its bottom edge and the frame's
%   axes above the row, resolution pixels in size (the layout is below), shows it
%   centred on the screen and, in 'explore' mode, draws the first frame, width wide at
%   center, with show_frame, which makes left and right clicks zoom in and out
%   (explore_click) and keeps the centre readout current (explore_mouse_move), and the
%   scroll wheel zooms about the pointer (scroll wheel, below). Every
%   control starts at the input it sets. The figure's WindowStyle is set to 'normal' on
%   the figure itself, so that it keeps its size even when the root default WindowStyle
%   is 'docked'; the root defaults are left alone. Each call opens a window of its own,
%   with a state of its own, so two windows can be open at once, and neither a click
%   nor a setting in one changes the other.
%
%   A user needs no inputs: mandelbrot alone opens the whole set, and everything
%   the inputs set can be set, or reached, from the window's controls (the zoom menu,
%   the centre boxes and the home button take the place of the zoom_rect_frac, center
%   and width inputs). The inputs are kept for the tests and for scripts, and the README
%   no longer lists them. The name = value form needs R2021a or later; the name, value
%   form, and the arguments block that checks the inputs, R2019b or later.
%
%   The controls, and what their nested callbacks below do as written:
%     home               a flat button with a house icon (BUTTON_ICON, FLAT_BUTTON),
%                        tooltip 'Whole set'; go_home goes back to the whole set, the
%                        center and width inputs' defaults (WHOLE_SET_CENTER,
%                        WHOLE_SET_WIDTH), the centre a double even if it was decimal
%                        text, and redraws. In movie mode, where the view is the movie's
%                        last frame and a click does not move it either, it is inactive
%                        and its icon dimmed (it was disabled, which draws a flat button
%                        as a grey square).
%     full screen        a flat button with an icon of four corners pointing out, its
%                        tooltip saying what it does; toggle_full_screen puts the window in
%                        full screen (its WindowState 'fullscreen'), and the icon turns
%                        to four corners pointing in, tooltip 'Leave full screen (Esc)'
%                        (show_full_screen_button). The frame then fills the screen's
%                        width, and its height less the control row's, computed at that
%                        size by the path a resize by hand takes (Resizing by hand,
%                        below), so the resolution menu shows the new size, a custom
%                        entry, and the scale bar measures it; the movie, a screenshot
%                        and a supersampled movie frame are made at it. Pressed again,
%                        or Escape pressed anywhere in the window but an edit box,
%                        where Escape abandons the typing as before (escape_full_screen),
%                        it puts the window back where and as big as it was, and the
%                        frame back to the size it had, computed first. A resolution
%                        menu entry chosen in full screen leaves it, for a window of
%                        that size. It works in both modes.
%     screenshot         a flat button with a camera icon; save_screenshot
%                        saves the frame on screen as a PNG image, at frame resolution,
%                        coloured exactly as it is drawn (DEPTH_TO_RGB with the state's
%                        cmap, in 8 bits by IM2FRAME), without the control row, in the
%                        screenshot_folder input, by default the folder screenshots in
%                        the current folder when it is pressed, made if it does not
%                        exist. Each image is numbered one past the highest
%                        screenshot_NNN.png already there, screenshot_001.png in an
%                        empty folder, so none is ever overwritten, and its full path is
%                        printed.
%     Zoom Movie         a flat toggle button with a movie-camera icon, released at
%                        launch; set_app_mode switches app_mode, and shows the button
%                        pressed, white on the accent blue, or released, light grey on
%                        the panel's charcoal (show_toggle_state). Pressed, it switches
%                        to movie mode: it turns the two centre boxes into the movie
%                        centre's boxes, makes the home button inactive, sets x_center
%                        and y_center to the current centre and shows them in full in
%                        the boxes, swaps the 'Position' caption for 'Center', shows
%                        Make Movie and the movie-time box with its 'Seconds' caption,
%                        all hidden in explore mode, just right of the button, hides the
%                        zoom menu and its caption, since a click does not zoom, lays the
%                        row out again for the mode (Layout, below), gives the centre
%                        boxes tooltips and Make Movie one that gives the movie's range
%                        (set_movie_controls), shows the automatic movie length in the
%                        movie-time box if movie_seconds is empty, and redraws the
%                        current frame, which leaves no zoom rectangle and no mouse
%                        callback, so a click does not zoom (SHOW_FRAME). The boxes
%                        show the centre as decimal text, every digit a deep view's
%                        centre has (CENTER_PARTS). A number typed in a box and entered
%                        is stored in x_center or y_center, as the text typed, every
%                        digit kept, by enter_x_callback or enter_y_callback if it is
%                        one finite decimal number, such as -0.74364388703715 or
%                        1.5e-30; anything else is refused with a warning
%                        (mandelbrot:invalid_center), and the box goes back to the
%                        stored value. Released again, it switches back to explore mode:
%                        it turns the centre boxes back into readouts that go where a
%                        coordinate typed in them says (centre boxes, below), makes
%                        the home button work again, hides every
%                        control movie mode shows and shows the zoom menu again, lays
%                        the row out as it was, so the controls are as they were at
%                        launch (B2.23), and redraws the current view, at the width and
%                        centre it had, so the zoom rectangle follows the pointer and
%                        clicks zoom again from where they left off (B2.15); Make Movie
%                        does not change the view (B2.28). Either way the frame on
%                        screen is redrawn from depth_map, as the colourmap menu does,
%                        without computing it again (S3.6). It replaced a pair of
%                        Explore / Movie radio buttons.
%     Make Movie         make_movie_callback renders a movie zooming in on
%                        x_center + i y_center, to every digit typed (a part that is
%                        empty or not a decimal number is taken from center), from the
%                        whole set to
%                        the view: its first frame is movie_start_width wide, 5, the
%                        whole set, or the launch width if that is wider, and its last
%                        is as wide as the view, so it zooms 10^z times, z =
%                        log10(movie_start_width / width) decades, over the movie time
%                        below. The movie centre is Make Movie's own: it leaves center,
%                        width and the frame on screen as they were, so the view is
%                        unchanged (B2.28): round(seconds * 30) frames, each one after
%                        the first the same fraction of the one before (MOVIE_WIDTHS).
%                        The frames are not computed one by one: keyframes are, one
%                        each time the width halves, at 4 times the frame's pixels
%                        across and down on the GPU, 2 on the CPU, and every frame is
%                        cut from them, sampled at least as densely as MOVIE_SUPERSAMPLING's
%                        supersampling of a frame computed directly, and
%                        coloured as that frame (KEYFRAME_PLAN, KEYFRAME_FRAME,
%                        KEYFRAME_RENDERER); a 90 s movie then computes about as many
%                        keyframes as it zooms by factors of 2, not 2700 frames. Where
%                        its last keyframe is deep (USE_PERTURBATION), the centre's
%                        orbit is computed once, at that keyframe's precision and
%                        search cap (REFERENCE_ORBIT), and every deep keyframe uses it,
%                        rather than each computing its own. A
%                        view no narrower than movie_start_width gives no zoom: Make
%                        Movie then warns (mandelbrot:no_zoom) and writes nothing.
%                        Before the whole-set start, the movie zoomed from the view's
%                        width by a zoom-level box, 10^zoom_exponent, so a movie made at
%                        a deep view was only its last short stretch. Each frame is
%                        coloured as explore mode would show it, with
%                        ESCAPE_COLORMAP(cmap_name, n), n from COLOUR_SCALE of that
%                        frame (B3.8). Make Movie first asks where to save the movie,
%                        with a save dialog (UIPUTFILE) that offers movie.mp4 in the
%                        current folder, and writes nothing if it is cancelled; launched
%                        with a movie_file, it writes there instead, without asking
%                        (O2.7). The extension is always the profile's: one typed is
%                        replaced. WRITE_MOVIE renders the frames in the client, in order,
%                        keyframes on the GPU there too, and on the CPU in parfor
%                        loops, and writes them at 30 frames per second, a block at a
%                        time, so a long movie never has to fit in memory whole (B2.29).
%                        It encodes them as H.264 with ffmpeg, where an ffmpeg with
%                        libx264 is found (FIND_FFMPEG), for crisp frames; without one,
%                        the movie is Motion JPEG at Quality 100, .avi, with a notice
%                        once a session that ffmpeg gives better movies (MOVIE_PROFILE),
%                        and the dialog offers movie.avi. A waitbar (MOVIE_WAITBAR) shows
%                        how many frames are written, after each block; its Cancel
%                        button stops the movie once the block being rendered is
%                        written, and the file keeps the frames written up to there, as
%                        after an error (B2.29). The waitbar is closed when Make Movie
%                        ends, finished, stopped or failed. Make Movie prints the full
%                        path of the file it wrote, and says so if the movie was stopped
%                        short. Without the Parallel Computing Toolbox the parfor loops
%                        still run, one keyframe after another in the client.
%     centre boxes       the two boxes under the 'Position' caption, the real and the
%     (explore mode)     imaginary part, edit boxes. As readouts (EXPLORE_MOUSE_MOVE) they show
%                        the coordinate under the pointer while it is over the frame,
%                        and the view's centre while it is anywhere else in the window,
%                        such as on its way to a box, each to the pixel (a readout too
%                        long for its box at a deep zoom is cut to fit and given in full
%                        in the box's tooltip, B3.11). A coordinate typed in one and
%                        entered goes there (go_to_x, go_to_y, go_to_part): the view is
%                        recentred on it, the other part and the width kept, and
%                        redrawn. Any finite decimal number is taken, every digit kept
%                        as text while the new frame is deep (USE_PERTURBATION), as a
%                        click keeps its point, and rounded to double otherwise (B3.1);
%                        anything else is refused with the warning
%                        mandelbrot:invalid_center, the view unchanged and the box
%                        showing the readout again. Typing is never overwritten: a key
%                        pressed in a box sets its readout_paused flag (pause_readout),
%                        and EXPLORE_MOUSE_MOVE leaves a paused box alone until the
%                        entry is taken or refused, or Tab or Escape is pressed. Their
%                        tooltips say what they show and 'Type a coordinate and press
%                        Enter to go there'.
%     zoom menu          set_zoom_factor sets zoom_rect_frac to 1 / the chosen entry,
%                        the zoom factor of a click, 2, 4, 10 (the default launch
%                        fraction, 0.1) or 100, and the launch zoom_rect_frac, which is
%                        selected at launch and, if it is not one of these, is added as
%                        an entry of its own, 1 / zoom_rect_frac to 4 significant
%                        digits, in order. It sets zoom_rect_size to match, and in
%                        explore mode redraws the zoom rectangle at its new size at once
%                        (EXPLORE_MOUSE_MOVE); nothing is recomputed. An entry outside
%                        the list, which only code can make, is refused with the
%                        warning mandelbrot:invalid_zoom.
%     colour-mode menu   set_color_mode sets colour_mode from the chosen entry
%                        (COLOUR_MODES), 'smooth', continuous depths, coloured without
%                        contours, or 'layered', integer depths, a band of one colour
%                        for each escape step, both on a log scale, log(depth + 1)
%                        (FRAME_VALUES), and redraws the current frame; its caption is
%                        'Colours'. The entry of the colour_mode input is selected at
%                        launch. An entry outside the list, which only code can make,
%                        is refused with the warning mandelbrot:invalid_colour_mode.
%                        It replaced a menu of a log scale (Bright) and a linear one
%                        (Smooth), and before that a bordered group of two radio
%                        buttons.
%     resolution menu    set_resolution sets resolution, [width height] in pixels, to the
%                        chosen entry, shown as WxH: 1920x1080, 1280x720, 1100x600 (the
%                        default launch resolution), 858x480, 480x360 or 352x240, and the
%                        launch resolution, which is selected at launch and, if it is not
%                        one of these, is added as an entry of its own, in order of width
%                        and then height, largest first. The menu is as wide as its widest
%                        entry needs, so every entry is drawn whole. It sets
%                        zoom_rect_size to match, resizes the figure so
%                        that the frame is shown one screen pixel per frame pixel, and
%                        redraws the view at the same centre and width, the frame's extent
%                        across; its extent down follows the new aspect ratio. The window
%                        keeps its top-left corner, and is moved only as far as it takes to
%                        lie on its monitor, the one it overlaps most, clear of the taskbar
%                        (B3.10).
%                        The figure is laid out as at launch (below): the frame above
%                        the control row, laid out again for the frame's width, so the
%                        figure is as wide as the frame, its controls wrapping onto more
%                        lines for a narrow one, and a frame narrower than the row's
%                        widest item is centred across a figure as wide as that item, on
%                        the panel's charcoal, so every control stays on the figure. A
%                        frame the screen cannot hold with the row below it, such as 1920x1080 on a
%                        1920x1080 screen, is still computed at full size, which Make
%                        Movie renders the movie at, but is shown scaled down to fit,
%                        its aspect ratio kept, with the warning
%                        mandelbrot:frame_exceeds_screen; a launch resolution too
%                        big for the screen is shown the same way. An entry outside the
%                        list, which only code can make, is refused with the warning
%                        mandelbrot:invalid_resolution. The menu always shows the
%                        frame's size: after a resize by hand (below) its entry if it
%                        is one, or else one custom entry, such as 1234x567, in order,
%                        which replaces the custom entry before it, the launch
%                        resolution's or an earlier resize's.
%     colourmap menu      set_color_map sets the escapes' colormap, the state's cmap_name
%                        (below), to the chosen entry, lower-cased, and redraws the
%                        frame on screen from depth_map without recomputing it. Every
%                        draw then colours the escapes with ESCAPE_COLORMAP(cmap_name,
%                        n), n from COLOUR_SCALE of the frame drawn, and Make Movie
%                        colours each movie frame the same way, from its own
%                        COLOUR_SCALE. The interior stays black whatever the map: gray
%                        and copper, which start at black, lose that first row, and no
%                        offered map has a black row anywhere else. The cmap_name input
%                        is selected at launch: by default Hot, the colouring before the
%                        menu worked. Its entries are the explorer's own multi-colour
%                        palettes first, Lagoon, Ember, Aurora, Opal (which cycles three
%                        times) and Frost (PALETTE_COLORMAP), then MATLAB's 13 maps
%                        (COLORMAP_NAMES).
%     colour levels      enter_color_levels sets depth_levels, how many steps past the
%                        frame's shallowest escape to keep iterating, to the number typed,
%                        a positive integer, and redraws the current view. The box starts
%                        at the depth_levels input. There was a max-depth box beside it,
%                        the hard cap on the search for the frame's first escape; it is
%                        gone, since the automatic cap, DEFAULT_SEARCH_DEPTH(width),
%                        changes nothing on screen unless a frame has no escape below it,
%                        which then draws all black. The search is automatic; the
%                        max_search_depth input still sets a fixed cap (Inputs).
%     movie time (movie mode)
%                        set_movie_time stores the number typed, in seconds, in the
%                        state's movie_seconds, which Make Movie reads; the box sits
%                        just right of Make Movie, under its caption 'Seconds' (it had
%                        a 'Seconds:' label to its left, and then a small 's' label to
%                        its right, under Make Movie). Empty, the
%                        default, is automatic: 1
%                        s per decade of zoom, rounded to 0.1 s, and at least 2 s
%                        (AUTOMATIC_MOVIE_SECONDS), so a movie into a view 10^-7 as wide
%                        as the set lasts 7 s; in movie mode the box then shows that
%                        length, and an empty entry goes back to it. A typed time must
%                        give Make Movie at least 2 frames, so it must be 0.05 s or
%                        more. The box starts at the movie_seconds input, and its
%                        tooltip says what it sets (B2.34). Each frame costs about as
%                        much as a redraw, so a long movie is slow; it is written a
%                        block of frames at a time, so its length does not limit it by
%                        memory (B2.29).
%     GPU checkbox       set_gpu_mode sets computation_mode to 'gpu' when ticked and to
%                        'cpu' when cleared, and redraws the current view if the mode
%                        changed. Both modes draw the same frame, deep frames included
%                        (PERTURBATION_FRAME). It starts ticked when the GUI launches on
%                        the GPU, which by default it does whenever canUseGPU() is true;
%                        a computation_mode input of 'cpu' launches it cleared. Ticked
%                        while canUseGPU() is false, it clears itself, warns
%                        (mandelbrot:no_gpu) and stays on the CPU. When there is no
%                        usable GPU at launch the checkbox is disabled, greyed out, with a
%                        tooltip saying why, and a computation_mode input of 'gpu' gives
%                        the same warning and launches on the CPU, the checkbox cleared.
%                        Its caption is 'GPU', and with a usable GPU its label names
%                        it, its short name (GPU_SHORT_NAME of gpuDevice().Name, read
%                        once at launch), such as 'RTX 4080', its full name in the
%                        tooltip; without one the label is 'None', and if gpuDevice
%                        errors, 'Use' (GPU_CHECKBOX_TEXT). A label too long for 96
%                        pixels, wider than 'RX 9070 XT', is cut short with an ellipsis
%                        (SHORTEN_TO_FIT). The label was 'GPU: ' and the name, with no
%                        caption.
%     scale bar          not a control: a light line with a tick at each end, in a small
%                        axes of its own at the right end of the row, with the distance
%                        it stands for above it, 1, 2 or 5 times a power of ten, such as
%                        0.2 or 5x10^-22 (in TeX, a multiplication sign and a
%                        superscript), the longest such distance whose bar on screen is
%                        no longer than 100 pixels, so it is 40 to 100 long
%                        (SCALE_BAR_LENGTH). It measures the frame as shown, so a frame
%                        scaled down to fit the screen has a shorter screen pixel's worth
%                        of plane. SHOW_FRAME redraws it on every draw (SHOW_SCALE_BAR),
%                        so it follows clicks, the home button, a go-to, a resolution
%                        change and a switch of mode, at any depth, down to a width of
%                        1e-290.
%     scroll wheel       not a control: a notch of the wheel down over the frame zooms
%                        in by the zoom menu's factor, as a left click does, and a notch
%                        up zooms out by it, as a right click does, but about the point
%                        under the pointer, which stays under it, rather than recentring
%                        on it (scroll_wheel, zoom_by_scroll, ZOOM_ABOUT_PIXEL). The
%                        notches of a burst, those turned within 0.15 s of its first,
%                        are zoomed at once, by the factor to their number's power, one
%                        frame computed for them all. A zoom stops at a width of 1e-290,
%                        the deepest GENERATE_FRAME computes, and at the whole set's,
%                        5, or the view's if that is wider; one already there does
%                        nothing. A deep view's centre stays decimal text, every digit,
%                        the pointer's offset, a double, added to it exactly, as a click
%                        adds it. The new view is computed before it is written (below),
%                        and drawn with the zoom rectangle and readouts at the pointer. A
%                        notch off the frame, or in movie mode, where a click does not
%                        zoom either, does nothing.
%     launch hint        not a control: at launch, 'Scroll down or left-click to zoom in,
%                        scroll up or right-click to zoom out', white on a
%                        semi-transparent charcoal box, over the frame near its top,
%                        centred, on two lines, broken after the comma, on a frame too
%                        narrow for one (show_launch_hint). It is not a dialog and
%                        takes no click, so the window can be used at once; it goes
%                        after 5 s or on the first mouse press in the window or notch of
%                        the wheel over the frame, whichever comes first, and with any
%                        redraw. It is drawn over the frame,
%                        not into it, so no screenshot or movie frame holds it. The
%                        launch_hint input, false, leaves it out, as the tests do.
%     ffmpeg install     not a control: a launch that finds no ffmpeg with H.264
%                        (FIND_FFMPEG) starts INSTALL_FFMPEG, which downloads a static
%                        build into FFMPEG_FOLDER in the background, by an external
%                        curl, checks its SHA-256 and that it encodes H.264, while the
%                        window is used as ever. The window's title says 'Installing
%                        ffmpeg for crisp movies...' meanwhile, and then 'ffmpeg ready',
%                        or 'ffmpeg download failed; movies will use AVI', for a few
%                        seconds, the reason printed (start_ffmpeg_install). Make Movie
%                        pressed meanwhile writes Motion JPEG AVI, and says the next
%                        movie will be H.264. A launch after an install that failed
%                        tries again; once one is installed, FIND_FFMPEG finds it and
%                        none is started. Only one install runs at a time. The
%                        install_ffmpeg input, false, starts none, as the tests do; it
%                        is false by default under matlab -batch or with no display.
%
%   A number typed in the colour-levels or movie-time box that breaks the box's rule is
%   refused, as a bad movie centre is: the setting keeps its previous value, the box is
%   reset to show it, and a warning says what was ignored, with the identifier
%   mandelbrot:invalid_color_levels or :invalid_movie_time. The colourmap menu
%   likewise refuses an entry outside its list (mandelbrot:invalid_colormap), which
%   only code can make.
%
%   Each control that recomputes the frame (the home button, the centre boxes in explore
%   mode, the colour-mode menu, the resolution menu, the colour-levels box and the GPU
%   checkbox), a click (EXPLORE_CLICK) and the scroll wheel, computes the new frame
%   before it writes anything to the state. If
%   the compute fails or is stopped with Ctrl+C, every setting keeps its previous value,
%   the window keeps its size, depth_map and the frame on screen stay as they were, and
%   the control is set back to show the state's setting, so what the window shows is
%   always the frame of its state's view, and the next click, readout, switch of mode or
%   Make Movie reads that view (B2.39).
%
%   Layout and look, in figure pixels (B2.27). The controls fill a panel along the
%   bottom of the figure, one or more lines 50 pixels tall, and the frame's axes sit
%   above it, resolution pixels in size, so no control covers the frame: the figure is
%   resolution(2) + 50 pixels tall for a single line, and as wide as the frame, so
%   there is no bar beside it, unless the frame is narrower than the row's widest item
%   with its margins, the two centre boxes, 264 pixels, and 6 each side, when it is
%   centred across a figure that wide. lay_out_row places the row's items left to
%   right, 6 pixels in from either edge, 6 pixels apart within a group and 21 between
%   groups (13 until the icons shrank and the GPU checkbox took a caption), and an item
%   that would pass the right margin starts a new line below, so at 1100x600 and wider
%   the row is one line in both modes, its items reaching 838 pixels in explore mode and
%   930 in movie mode with 'RTX 4080', left of the scale bar at 991, while 858x480 takes
%   two lines and 480x360 and 352x240 three or more. The row has as many lines as the
%   mode that needs more, so a switch of mode moves controls but not the frame; a frame
%   scaled down to fit the screen is laid out for its width on screen.
%   The groups, left to right: the view, the home button, the two centre boxes, 120
%   pixels each, sized for the readouts rather than for full precision, with '+ i'
%   between them, and in explore mode the zoom menu; the colours, the colourmap menu,
%   the colour-mode menu and the colour-levels box; the computation, the resolution
%   menu and the GPU checkbox, as wide as its label needs, up to 96; the output, the
%   full-screen, screenshot and Zoom Movie buttons and, in movie mode, the movie
%   controls just right of Zoom Movie, Make Movie and then the movie-time box (the
%   full-screen button comes first, so that it stays put in both modes and the movie
%   controls stay beside the button that shows them);
%   and the scale bar's axes, 104 by 38, at the right margin on the last line, or on a
%   line of its own if that line has no room. A thin rule, 1 pixel wide, stands in the
%   middle of the gap between one group and the next on a line, and is hidden at the
%   start of a line; another runs along the panel's top edge, between it and the frame.
%   The menus, boxes and checkbox are 24 pixels tall, from 6 up in their line, and the
%   four icon buttons 24 square, from 6 up, each a thin-stroke icon (BUTTON_ICON). Each
%   box and menu has a caption above it, 19 pixels tall, from 30 up, as wide as its text
%   (ROW_CAPTION): 'Position' or 'Center', 'Zoom x' (with a multiplication sign),
%   'Colourmap', 'Colours', 'Levels', 'Resolution', 'GPU' and 'Seconds'; each menu is
%   as wide as its widest entry with its arrow (MENU_WIDTH), and the colour-levels box
%   as its caption, at least 44. The scale bar's
%   line is level with the controls' middle, and its distance written above it.
%   The look (PANEL_THEME): the panel and the figure are charcoal, #1b1b1f, rather than
%   black; every control is in one font, Segoe UI 9 where the system has it, else
%   MATLAB's default (UI_FONT), at a normal weight, and each caption in it at 8 points,
%   in a muted grey; edit boxes and menus are flat dark fields, #2a2a2f, with light
%   text, menus keeping the system's own arrow; and the buttons are flat (FLAT_BUTTON),
%   an icon on the charcoal, the pressed Zoom Movie button and Make Movie in an accent
%   blue. It replaced black with bold white labels, white boxes, grey menus,
%   bevelled buttons, a bordered Colours radio group and lines 56 pixels tall. The
%   panel is still made of classic uicontrols in a figure, not of App Designer components in a
%   uifigure: those would restyle more freely, but every control, its callbacks, the
%   layout, the tests and the frame's drawing are built on figure and uicontrol, and a
%   uifigure draws the frame's image more slowly. Classic uicontrols on Windows leave
%   some styling to the system: a button given a colour is drawn with a raised border,
%   which FLAT_BUTTON clips away, and a menu's arrow keeps its light box.
%   Every edit box, every menu and each of the buttons has a tooltip saying what it
%   sets or does, the centre boxes in both modes (B2.34). Every caption, button and box
%   is at least as wide and as tall as its text's Extent, a checkbox with 16 pixels
%   more for its glyph, and each menu at least as wide as its widest entry's Extent
%   with 19 pixels more for its arrow (B2.32), except a centre box in movie mode, an
%   edit box that holds the centre in full, every digit, and scrolls it if it is wider
%   (a readout too long for its box is cut to fit, B3.11); and no two visible controls
%   overlap, in either mode. Every position is fixed in pixels, so the row keeps its
%   size whatever the frame's. An earlier version made the controls scale with the
%   window, by putting each in normalized units; they are now fixed in pixels, and the
%   window is sized to the frame, because the frame is shown one screen pixel per frame
%   pixel and each control is sized to its text, whose font does not scale.
%
%   Resizing by hand. The window's edges and corners can be dragged (it was not
%   resizable, B2.37, while nothing laid it out again). Each step of a drag calls
%   window_resized, which restarts a 0.3 s timer; once the window has kept its size
%   that long, settle_window_size compares its inside with the size the layout last
%   gave it, so a size the code set is not taken for a drag, and fit_frame_to_window
%   makes the frame the figure's width, and its height less the control row's for that
%   width (on as many 50-pixel lines as lay_out_row needs), at least 320x180, and no
%   bigger than the monitor's work area holds with the row. The view keeps its centre,
%   text and every digit at a deep view, and its width, across the frame, and is
%   computed at the new resolution first; only then are resolution and zoom_rect_size
%   written, the resolution menu set to the new size, the window laid out as by the
%   resolution menu, and the frame and scale bar drawn. Until then the old frame is
%   stretched with the window. A compute that fails leaves every setting as it was, puts
%   the window back to its frame's size and warns (mandelbrot:resize_failed). Movie
%   mode, the screenshot button and Make Movie all use the new resolution. Full screen
%   takes the same path: entering it resizes the window, and its frame is the
%   screen's width, and its height less the row's, the work area's taskbar not
%   counting, laid out without moving the window, which the window system holds.
%
% Inputs
%   Name-value arguments, all optional, checked by the arguments block below; each name
%   is the EXPLORER_STATE property it sets at launch. Names match in any case and may
%   be shortened to any unambiguous start (MATLAB's own rule), so Center or Res works.
%   A value that breaks its rule is refused with an error before any window opens, the
%   arguments block's "Invalid value for '<name>' argument." followed by the rule.
%   None is needed to use the explorer (above): they are for the tests and scripts.
%   center            frame centre, complex-plane units: a finite numeric scalar, real
%                     or complex, or, for a deep start, decimal text with more digits
%                     than a double holds, in any form CENTER_PARTS takes, such as
%                     '-0.743643887037151 + 0.131825904205330i'; default
%                     -0.840018751752590 + 0.224304941677271i. Text is kept as text,
%                     every digit, if the launch frame is deep (USE_PERTURBATION), and
%                     otherwise rounded to double, as EXPLORE_CLICK keeps a centre
%   width             frame width, complex-plane units: a finite positive real scalar,
%                     1e-290 or more; default 5. A deep frame is computed by
%                     perturbation (GENERATE_FRAME)
%   resolution        frame size [width height], pixels: two positive integers, a row or
%                     a column; default [1100 600]. Any size: one not on the resolution
%                     menu is added to it (above)
%   depth_levels      how far past the frame's shallowest escape to keep iterating,
%                     iterations: a positive integer; default 50
%   zoom_rect_frac    zoom rectangle as a fraction of the frame, which is also the zoom
%                     factor of a click: a real number strictly between 0 and 1; default
%                     0.1
%   colour_mode       'smooth' for continuous colours or 'layered' for a band per escape
%                     step, in any case (COLOUR_MODES); default 'smooth'. It replaced
%                     log_colour: the linear colour scale is gone, both modes are log
%   cmap_name         the escapes' colormap: one of the colourmap menu's names, in any
%                     case (the explorer's own Lagoon, Ember, Aurora, Opal and Frost,
%                     PALETTE_COLORMAP, then MATLAB's Jet, HSV, Hot, Cool, Spring,
%                     Summer, Autumn, Winter, Gray, Bone, Copper, Pink and Lines);
%                     default 'hot'
%   computation_mode  'cpu' or 'gpu', in any case; default 'gpu' if canUseGPU() is
%                     true, else 'cpu'. 'gpu' without a usable GPU warns
%                     (mandelbrot:no_gpu) and launches on the CPU
%   max_search_depth  hard cap on the search for the frame's shallowest escape, step
%                     index: a positive integer, or empty for GENERATE_FRAME's default,
%                     DEFAULT_SEARCH_DEPTH; default empty. No control shows or sets it
%                     (the max-depth box is gone, above): it is for the tests and
%                     scripts
%   movie_seconds     Make Movie's movie length, seconds: a finite number giving at
%                     least 2 frames at 30 per second, 0.05 or more, or empty for
%                     automatic, 1 s per decade of zoom and at least 2 s; default empty.
%                     The zoom_exponent input, the movie's zoom, went with the
%                     zoom-level box: the movie now zooms from the whole set to the view
%   movie_file        where Make Movie writes its movie, without asking: a file name or
%                     path, text, its extension replaced by the profile's (.mp4, or .avi
%                     without ffmpeg), a relative one taken from the current folder when
%                     Make Movie is pressed; default '', which makes Make Movie ask with
%                     a save dialog
%   screenshot_folder where the screenshot button saves its images: a folder name or
%                     path, text, a relative one taken from the current folder when the
%                     button is pressed; default 'screenshots', so fullfile(pwd,
%                     'screenshots') at the time of the click
%   launch_hint       whether to show the launch hint (above): true or false, 1 or 0;
%                     default true. The tests launch without it, so no timer is left to
%                     fire in the middle of one
%   install_ffmpeg    whether a launch with no ffmpeg found downloads one (above): true
%                     or false, 1 or 0; default true when MATLAB runs for a person, not
%                     under matlab -batch and with a display (INTERACTIVE_SESSION)
%   Text values may be char or string. Each value is stored as double, or as lower-case
%   char for colour_mode, cmap_name and computation_mode, as char for movie_file and
%   screenshot_folder, and center as above. The launch
%   mode, always explore, Zoom Movie released, and Make Movie's frame rate, 30 per
%   second, are not inputs.
% Output
%   none; the explorer runs in a new figure, and Make Movie writes a movie, .mp4, or .avi
%   without ffmpeg, where the save dialog or the movie_file input says
% State
%   The window's state is one EXPLORER_STATE, a handle object made at launch and kept as
%   the figure's application data 'explorer_state', so getappdata(fig, 'explorer_state')
%   returns it. The nested callbacks below share it through this function's workspace,
%   and pass it to show_frame, explore_click and explore_mouse_move, which install the
%   mouse callbacks with it; no global variable is used (O2.2). At launch:
%   resolution        the input; the resolution menu and a resize by hand write it
%   center            the input, double or decimal text (above); the home button and
%                     the centre boxes in explore mode write it; read by Make Movie,
%                     as the default for a movie centre part not typed, and never
%                     written by it
%   location          equal to center
%   width             the input; the home button writes it; kept on a switch of mode;
%                     read by Make Movie, as the movie's last width
%   movie_start_width max(5, the width input): Make Movie's first width, the whole set
%   depth_levels      the input; the colour-levels box writes it
%   cmap              hot(depth_levels), the escapes' colormap (the interior is drawn
%                     black); show_frame replaces it on every draw, the first one
%                     included
%   depth_map         read by the colourmap menu and the Zoom Movie button: the
%                     frame on screen, which show_frame stores, always the frame of
%                     the view's settings (B2.39)
%   colour_mode       the input; the colour-mode menu writes it
%   computation_mode  the input, or 'cpu' if it is 'gpu' and no GPU is usable; the GPU
%                     checkbox writes it
%   max_search_depth  the input; every draw here, Make Movie and explore_click read it,
%                     and nothing writes it
%   cmap_name         the input; the colourmap menu writes it, and show_frame and Make
%                     Movie read it
%   zoom_rect_frac    the input; the zoom menu writes it
%   zoom_rect_size    zoom_rect_frac * resolution; the zoom and resolution menus and a
%                     resize by hand update it
%   app_mode          'explore'; the Zoom Movie button writes it
%   frame_axes        the axes above the control row
%   scale_bar         the scale bar's axes, at the right end of the row
%   show_x_center     the box showing the real part of location
%   show_y_center     the box showing the imaginary part of location
%   readout_paused    [false false]; a key pressed in a centre box sets its flag, and
%                     its entry, Tab, Escape or a switch of mode clears it
%   x_center          written on switching to movie mode, by enter_x_callback and by
%                     Make Movie; read by Make Movie; decimal text, char
%   y_center          written on switching to movie mode, by enter_y_callback and by
%                     Make Movie; read by Make Movie; decimal text, char
%   movie_seconds     the input; the movie-time box writes it, and Make Movie reads it,
%                     empty for automatic
%   movie_file        the input; Make Movie reads it, and asks where to save if it is
%                     empty
%   screenshot_folder the input; the screenshot button reads it
%
% See also EXPLORER_STATE, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          FORMAT_COORDINATE, ESCAPE_COLORMAP, COLOUR_SCALE, MOVIE_WIDTHS, WRITE_MOVIE,
%          MOVIE_PROFILE, MOVIE_WAITBAR, SCREEN_WORK_AREA, DEPTH_TO_RGB, SHOW_SCALE_BAR,
%          SCALE_BAR_LENGTH

    % the launch view and settings (see the header's Inputs); each default is the value
    % the GUI launched with before these were inputs (O2.4), except computation_mode's,
    % the GPU whenever one is usable
    arguments
        options.center {must_be_center} = whole_set_center()
        options.width (1, 1) {mustBeNumeric, mustBeReal, mustBeFinite, ...
            mustBeGreaterThanOrEqual(options.width, 1e-290)} = whole_set_width()
        options.resolution (1, 2) {mustBeNumeric, mustBeReal, mustBeInteger, ...
            mustBePositive} = [1100, 600]
        options.depth_levels (1, 1) {mustBeNumeric, mustBeReal, mustBeInteger, ...
            mustBePositive} = 50
        options.zoom_rect_frac (1, 1) {mustBeNumeric, mustBeReal, ...
            mustBeGreaterThan(options.zoom_rect_frac, 0), ...
            mustBeLessThan(options.zoom_rect_frac, 1)} = 0.1
        options.colour_mode {must_be_colour_mode} = 'smooth'
        options.cmap_name {must_be_colormap_name} = 'hot'
        options.computation_mode {must_be_computation_mode} = default_computation_mode()
        options.max_search_depth {must_be_search_cap} = []
        options.movie_seconds {must_be_movie_time} = []
        options.movie_file {mustBeTextScalar} = ''
        options.screenshot_folder {mustBeTextScalar} = 'screenshots'
        options.launch_hint (1, 1) {mustBeNumericOrLogical, ...
            mustBeMember(options.launch_hint, [0, 1])} = true
        options.install_ffmpeg (1, 1) {mustBeNumericOrLogical, ...
            mustBeMember(options.install_ffmpeg, [0, 1])} = interactive_session()
    end

    % this window's state, shared by every callback below and every helper they call
    % (see the header); one per window, so two windows never share a view (O2.2)
    state = explorer_state();

    % overall parameters, from the inputs:
    state.resolution = double(options.resolution);  % in pixels
    initial_width = double(options.width);  % initial frame width on complex plane
    % frame centre: text, every digit, only where the frame needs them, as explore_click
    [center_text, state.center] = center_parts(options.center);
    if ~isnumeric(options.center) && use_perturbation(center_text, initial_width, ...
            state.resolution)
        state.center = center_text;
    end
    state.location = state.center;
    state.depth_levels = double(options.depth_levels);  % adaptive number of depth levels
    state.colour_mode = lower(char(options.colour_mode));  % 'smooth' or 'layered'
    state.cmap = hot(state.depth_levels);  % colour map for the escapes; interior is black
    state.app_mode = 'explore';  % 'explore' or 'movie'
    state.computation_mode = lower(char(options.computation_mode));  % 'cpu' or 'gpu'
    if strcmp(state.computation_mode, 'gpu') && ~canUseGPU()
        % as the GPU checkbox does when ticked without a usable GPU
        warning('mandelbrot:no_gpu', ...
            'No usable GPU (canUseGPU() is false); staying on the CPU.');
        state.computation_mode = 'cpu';
    end
    state.zoom_rect_frac = double(options.zoom_rect_frac);  % zoom rectangle, frame fraction
    movie_frame_rate = frames_per_second();  % Make Movie's movie, frames per second
    theme = panel_theme();  % the control panel's colours

    % the launch hint's text and box, the timer that hides it and the listener that
    % hides it on a click (show_launch_hint), none until it is shown
    launch_hint = gobjects(0);
    hint_timer = [];
    hint_listener = [];
    status_timer = [];  % puts the window's title back after an ffmpeg status (show_status)
    % A resize by hand: each SizeChangedFcn (window_resized) restarts this timer, and
    % only once the window has kept its size for 0.3 s does it fire, and the view is
    % computed at the new size (settle_window_size), not on every step of a drag.
    % laid_out_size is the window's inside, pixels, as the layout last set it, so a
    % size the code set itself is not taken for a resize by hand.
    resize_timer = timer('StartDelay', 0.3, 'ExecutionMode', 'singleShot', ...
        'Tag', 'mandelbrot_resize', 'TimerFcn', @(~, ~) settle_window_size());
    laid_out_size = [];
    smallest_frame = [320, 180];  % the smallest frame a resize by hand gives, pixels
    % The scroll wheel: each notch over the frame (scroll_wheel) adds to scroll_notches,
    % down positive, and the first of a burst starts this timer, so the notches turned
    % in its 0.15 s are zoomed at once, one frame computed for them all, about the point
    % under the pointer, scroll_pixel, of the frame scroll_resolution in size
    % (zoom_by_scroll).
    scroll_timer = timer('StartDelay', 0.15, 'ExecutionMode', 'singleShot', ...
        'Tag', 'mandelbrot_scroll', 'TimerFcn', @(~, ~) zoom_by_scroll());
    scroll_notches = 0;
    scroll_pixel = [];
    scroll_resolution = [];

    % WindowStyle must come before Position, which cannot be set on a docked figure. An
    % earlier version set this as a root default, DefaultFigureWindowStyle; it is now set
    % on the app's own figure, so the session's defaults are untouched (B2.12). The window
    % can be resized by hand: window_resized and the resize timer lay it out again for
    % the new size, as the resolution menu does (header, Resizing by hand).
    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Color', theme.panel, ...
        'Position', [0, 0, state.resolution(1), state.resolution(2)], ...
        'MenuBar', 'none', 'NumberTitle', 'off', 'Resize', 'on', ...
        'SizeChangedFcn', @window_resized, 'WindowScrollWheelFcn', @scroll_wheel, ...
        'DeleteFcn', @(~, ~) delete_timers());
    setappdata(fig, 'resize_timer', resize_timer);  % for the tests, to await a resize
    setappdata(fig, 'scroll_timer', scroll_timer);  % and a zoom by the scroll wheel
    frame_axes = axes(fig, 'Units', 'pixels');  % placed above the control row, below
    state.frame_axes = frame_axes;  % where show_frame draws, and the clicks are read
    setappdata(fig, 'explorer_state', state);  % the window's state, kept with it

    % the settings the controls below set, from the inputs (see the header)
    state.cmap_name = lower(char(options.cmap_name));  % by default 'hot'
    state.max_search_depth = double(options.max_search_depth);  % empty: the default
    state.movie_seconds = double(options.movie_seconds);  % by default empty: automatic
    state.movie_start_width = max(5, initial_width);  % the movie's first frame: the set
    state.screenshot_folder = char(options.screenshot_folder);  % by default 'screenshots'
    state.movie_file = char(options.movie_file);  % by default '': Make Movie asks where (O2.7)

    % The control panel, in figure pixels (see the header for the layout and its look).
    % Every control is drawn in one font, Segoe UI 9 where the system has it (UI_FONT),
    % light text on the panel's charcoal (PANEL_THEME), set once as the figure's
    % uicontrol defaults; edit boxes and menus are flat dark fields. Each control is 24
    % pixels tall, from 6 up in its line of the row, and each caption, small and grey,
    % as tall as its text's Extent, 19, from 30 up, above the control it names; each is
    % as wide as its text needs, measured here from its Extent (B2.27). Only their sizes
    % are set here: where each goes, across and on which line, is set by lay_out_row,
    % below.
    set(fig, 'DefaultUicontrolFontName', ui_font(), 'DefaultUicontrolFontSize', 9, ...
        'DefaultUicontrolBackgroundColor', theme.panel, ...
        'DefaultUicontrolForegroundColor', theme.text);

    % The home, full-screen, screenshot and Zoom Movie buttons, 24 pixels square, each a
    % thin-stroke, anti-aliased icon, an 18-pixel glyph (BUTTON_ICON), on a flat button
    % (FLAT_BUTTON), which clips away the raised border a coloured button is drawn with,
    % so only the icon on the panel's charcoal shows. The home button goes back to the
    % whole set (go_home); in movie mode, where the view is the movie's last frame and
    % clicks do not move it either, it is inactive and its icon dimmed
    % (set_movie_controls). The Zoom Movie toggle button switches to movie mode when
    % pressed, and back to explore mode when released (set_app_mode); show_toggle_state
    % draws it white on a rounded plate of the accent blue while pressed. The full-screen
    % button puts the window in full screen and back (toggle_full_screen), its icon
    % four corners pointing out, or in while in full screen (show_full_screen_button).
    [home_button, home_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', ...
        'CData', button_icon('home', theme.icon, theme.panel), ...
        'TooltipString', 'Whole set', 'Callback', @go_home);

    [full_screen_button, full_screen_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', 'Callback', @toggle_full_screen);
    show_full_screen_button()  % its icon and tooltip
    windowed_resolution = [];  % the frame's size before full screen, to go back to
    known_borders = [];  % the window's borders, [left bottom right top], pixels
    outer_is_stale = false;  % true once the window has left full screen (window_room)

    [~, camera_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', ...
        'CData', button_icon('camera', theme.icon, theme.panel), ...
        'TooltipString', 'Save screenshot', 'Callback', @save_screenshot);

    [zoom_movie_button, zoom_movie_holder] = flat_button(fig, [24, 24], ...
        'Style', 'togglebutton', 'String', '', 'Value', 0, ...
        'TooltipString', 'Zoom movie', 'Callback', @set_app_mode);
    show_toggle_state(zoom_movie_button)

    % the centre boxes' tooltips in explore mode, [real imaginary]
    explore_tips = {['Real part of the pointer''s position over the frame, or of the ', ...
        'view''s centre elsewhere. Type a coordinate and press Enter to go there'], ...
        ['Imaginary part of the pointer''s position over the frame, or of the view''s ', ...
        'centre elsewhere. Type a coordinate and press Enter to go there']};

    % The two centre boxes are 120 pixels wide, sized for the readouts explore mode
    % writes rather than for full precision: every readout down to a frame width of
    % 1e-12 at every resolution entry, at most 19 characters such as
    % '-0.8400187517525900', 114 pixels in Segoe UI 9. A longer readout, of a deeper
    % zoom, is cut to fit by explore_mouse_move, in full in the box's tooltip (B3.11).
    % They were 145 wide, enough for any '%.17g' text (B2.26). They are edit boxes in
    % both modes. In explore mode they are the readout, and a coordinate typed in one
    % and entered goes there (go_to_x, go_to_y); a key pressed in one pauses its
    % readout until the entry is taken or refused, or Tab or Escape is pressed
    % (pause_readout), so typing is never overwritten. Their tooltip, kept as UserData
    % for explore_mouse_move, says so. In movie mode they hold the movie centre in full,
    % as decimal text; a text wider than the box scrolls in it.
    show_x_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'edit', 'UserData', explore_tips{1}, ...
        'TooltipString', explore_tips{1}, 'Callback', @go_to_x, ...
        'KeyPressFcn', @(~, event) pause_readout(1, event), ...
        'BackgroundColor', theme.field, 'Position', [1, 6, 120, 24]);

    show_y_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'edit', 'UserData', explore_tips{2}, ...
        'TooltipString', explore_tips{2}, 'Callback', @go_to_y, ...
        'KeyPressFcn', @(~, event) pause_readout(2, event), ...
        'BackgroundColor', theme.field, 'Position', [1, 6, 120, 24]);
    % the readouts explore_mouse_move writes, through the state
    state.show_x_center = show_x_center;
    state.show_y_center = show_y_center;

    current_center_text = row_caption(fig, 'Position');
    set_center_text = row_caption(fig, 'Center');
    set_center_text.Visible = 'off';
    % '+ i' between the boxes, in the captions' grey at the controls' size, centred on
    % the boxes' line
    plus_i_text = uicontrol(fig, 'Style', 'text', 'String', '+ i', ...
        'ForegroundColor', theme.caption, 'Position', [1, 6, 10, 20]);
    plus_i_text.Position(3:4) = ceil(plus_i_text.Extent(3:4));
    plus_i_bottom = 6 + floor((24 - plus_i_text.Position(4)) / 2);

    % The movie controls (movie mode), laid out together just right of the Zoom Movie
    % button: Make Movie, a flat button in the accent blue, and the movie-time box right
    % of it, with the caption 'Seconds' above the box, as every box has one; the box
    % also has a tooltip saying what it sets (B2.34). The box had a 'Seconds:' label to
    % its left, and then a small 's' label to its right, under Make Movie.
    movie_time_label = row_caption(fig, 'Seconds');
    movie_time_label.Visible = 'off';
    movie_time = uicontrol(fig, ...
        'Style', 'edit', 'Position', [1, 6, 40, 24], 'BackgroundColor', theme.field, ...
        'String', setting_string(state.movie_seconds), ...
        'TooltipString', sprintf(['The movie''s length in seconds, at %d frames per ', ...
        'second: %g s or more, for at least 2 frames; empty for automatic, 1 s per ', ...
        'decade of zoom, at least 2 s'], movie_frame_rate, 1.5 / movie_frame_rate), ...
        'Visible', 'off', 'Callback', @set_movie_time);
    movie_time.Position(3) = max(movie_time.Position(3), movie_time_label.Position(3));

    % Make Movie, as wide as its text with a 10-pixel margin each side; its tooltip
    % gives the movie's range too in movie mode (set_movie_controls)
    make_movie_tip = ['Render the zoom movie, from the whole set to the view, and ', ...
        'save it: asks where, offering movie.mp4 in the current folder (movie.avi ', ...
        'where ffmpeg is not installed)'];
    [make_movie_button, make_movie_holder] = flat_button(fig, [80, 24], ...
        'Style', 'pushbutton', 'String', 'Make Movie', ...
        'BackgroundColor', theme.accent, 'ForegroundColor', [1, 1, 1], ...
        'TooltipString', make_movie_tip, 'Callback', @make_movie_callback);
    make_movie_holder.Position(3) = ceil(make_movie_button.Extent(3)) + 14;
    make_movie_button.Position(3) = make_movie_holder.Position(3) + 4;
    set([make_movie_holder, make_movie_button], 'Visible', 'off');

    % The zoom menu's entries, as fractions of the frame, zoom_rect_frac, largest first,
    % shown as the zoom factor, 1 / zoom_rect_frac: 2, 4, 10 and 100, and the launch
    % fraction, if it is not one of them, as an entry of its own, in order. It is as
    % wide as its widest entry with the 19 pixels for the arrow (B2.32), such as '33.33',
    % and at least as wide as its caption, 'Zoom x' (a multiplication sign, char(215)).
    % It is shown in explore mode only: in movie mode a click does not zoom.
    zoom_list = 1 ./ [2, 4, 10, 100];
    if ~any(zoom_list == state.zoom_rect_frac)
        zoom_list = sort([zoom_list, state.zoom_rect_frac], 'descend');
    end
    zoom_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'BackgroundColor', theme.field, ...
        'Position', [1, 6, 56, 24], ...
        'String', compose('%.4g', 1 ./ zoom_list'), ...
        'Value', find(zoom_list == state.zoom_rect_frac), ...
        'TooltipString', ['Zoom factor of a click: a left click zooms in this many ', ...
        'times, onto the rectangle, and a right click out'], ...
        'Callback', @set_zoom_factor);
    zoom_label = row_caption(fig, ['Zoom ', char(215)]);
    zoom_menu.Position(3) = max(menu_width(zoom_menu), zoom_label.Position(3));

    % the colourmap menu, as wide as its widest entry, with the 19 pixels for
    % the arrow (B2.32)
    cmap_list = colormap_names();  % the menu's entries, which cmap_name must be one of
    cmap_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'String', cmap_list, 'BackgroundColor', theme.field, ...
        'Value', find(strcmpi(cmap_list, state.cmap_name)), ...
        'Position', [1, 6, 94, 24], 'TooltipString', 'Colourmap of the escapes', ...
        'Callback', @set_color_map);
    cmap_menu.Position(3) = menu_width(cmap_menu);
    cmap_label = row_caption(fig, 'Colourmap');

    % The colour-mode menu, Smooth or Layered (COLOUR_MODES); the entry of the
    % colour_mode input is selected at launch.
    colour_list = colour_modes();
    colour_mode_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'String', colour_list, 'BackgroundColor', theme.field, ...
        'Value', find(strcmpi(colour_list, state.colour_mode)), ...
        'Position', [1, 6, 60, 24], 'TooltipString', ['Smooth: continuous colours, ', ...
        'without contours. Layered: a band of one colour for each escape step. Both ', ...
        'on a log scale, log(depth + 1)'], 'Callback', @set_color_mode);
    colour_mode_menu.Position(3) = menu_width(colour_mode_menu);
    colour_mode_label = row_caption(fig, 'Colours');

    % the colour-levels box is as wide as its caption, and at least 44 pixels
    levels_label = row_caption(fig, 'Levels');
    levels_box = uicontrol(fig, ...
        'Style', 'edit', 'BackgroundColor', theme.field, ...
        'Position', [1, 6, max(44, levels_label.Position(3)), 24], ...
        'String', setting_string(state.depth_levels), ...
        'TooltipString', ['Steps past the frame''s shallowest escape to keep iterating, ', ...
        'a positive integer; a point not escaped by then is drawn black, as interior'], ...
        'Callback', @enter_color_levels);

    % the resolution menu's entries, [width height] pixels, one per row, shown as WxH;
    % the launch resolution is one of them, and is selected at launch. A menu draws its
    % entry whole only with 19 pixels beside it for the arrow (B2.32), so the menu is
    % as wide as its widest entry and those 19, and a launch entry such as '10000x9999'
    % widens it
    preset_resolutions = [1920, 1080; 1280, 720; 1100, 600; 858, 480; 480, 360; 352, 240];
    resolution_list = preset_resolutions;
    if ~ismember(state.resolution, resolution_list, 'rows')
        % a launch resolution not on the list is an entry of its own, in order (O2.4),
        % until a resize by hand to another size not on it replaces it
        resolution_list = sortrows([resolution_list; state.resolution], [-1, -2]);
    end
    resolution_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'BackgroundColor', theme.field, ...
        'Position', [1, 6, 88, 24], ...
        'String', compose('%dx%d', resolution_list), ...
        'Value', find(ismember(resolution_list, state.resolution, 'rows')), ...
        'TooltipString', 'Frame size in pixels; the window can also be resized by hand', ...
        'Callback', @set_resolution);
    resolution_menu.Position(3) = menu_width(resolution_menu);
    resolution_label = row_caption(fig, 'Resolution');

    % The GPU checkbox, captioned 'GPU' as the boxes and menus are: its label the GPU's
    % short name (GPU_SHORT_NAME), with its full name in the tooltip, or 'None' without
    % one (GPU_CHECKBOX_TEXT); as wide as its text with 18 pixels for the glyph, at least
    % 44 and at most 96, a name too long for that cut short with an ellipsis
    % (SHORTEN_TO_FIT), 'RX 9070 XT' still whole
    gpu_caption = row_caption(fig, 'GPU');
    [gpu_label, gpu_tip] = gpu_checkbox_text();
    gpu_mode = uicontrol(fig, ...
        'Style', 'checkbox', 'Position', [1, 6, 44, 24], 'String', gpu_label, ...
        'Value', double(strcmp(state.computation_mode, 'gpu')), ...
        'TooltipString', gpu_tip, 'Visible', 'on', 'Callback', @set_gpu_mode);
    gpu_mode.Position(3) = max(44, shorten_to_fit(gpu_mode, 18, 96));
    if ~canUseGPU()
        set(gpu_mode, 'Enable', 'off', ...
            'TooltipString', 'No usable GPU (canUseGPU() is false)');
    end

    % The scale bar (SHOW_SCALE_BAR), at the right end of the row: a light line with a
    % tick at each end, up to 100 pixels long, level with the middle of the controls,
    % and the distance it stands for written above it, in an axes of its own, 104 by 38
    % pixels, whose data units are its pixels. show_frame redraws it on every draw. Its
    % handle is hidden, and the frame's axes made current again, so the frame's axes
    % stay the figure's current axes.
    scale_axes = axes(fig, 'Units', 'pixels', 'Position', [1, 8, 104, 38], ...
        'XLim', [0, 104], 'YLim', [0, 38], 'Visible', 'off', ...
        'HitTest', 'off', 'PickableParts', 'none', 'HandleVisibility', 'off');
    line(scale_axes, NaN, NaN, 'Color', theme.text, 'LineWidth', 1, ...
        'Tag', 'scale_bar_line', 'HitTest', 'off');
    text(scale_axes, 52, 36, '', 'Color', theme.text, 'FontName', ui_font(), ...
        'FontSize', 8, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
        'Interpreter', 'tex', 'Tag', 'scale_bar_label', 'HitTest', 'off');
    fig.CurrentAxes = frame_axes;
    state.scale_bar = scale_axes;

    % The panel's thin rules, in PANEL_THEME's rule colour: one along its top edge,
    % between it and the frame, and one between each group of the row and the next,
    % which lay_out_row places, and hides at the start of a line.
    rule = @(tag) uipanel(fig, 'Units', 'pixels', 'Position', [1, 8, 1, 36], ...
        'BorderType', 'none', 'BackgroundColor', theme.rule, 'Tag', tag);
    top_rule = rule('panel_top_rule');
    group_rules = [rule('panel_group_rule'), rule('panel_group_rule'), ...
        rule('panel_group_rule')];

    % The row's items, left to right, each a group of controls laid out together: the
    % controls, each one's offset [across up] in pixels from the item's left edge and
    % its line's bottom, the modes each is shown in, and the rule before the item if it
    % starts a group (lay_out_row). The groups: the view (home, the centre boxes and,
    % in explore mode, the zoom menu); the colours (colormap, colour mode and colour
    % levels); the computation (resolution and GPU); and the output (the full-screen,
    % screenshot and Zoom Movie buttons and, in movie mode, the movie controls just
    % right of Zoom Movie). The scale bar comes last, and goes to the right end of the
    % row.
    both = {'explore', 'movie'};
    plus_across = show_x_center.Position(3) + 3;
    y_across = plus_across + plus_i_text.Position(3) + 3;
    make_movie_across = 3 * (24 + 6);
    time_across = make_movie_across + make_movie_holder.Position(3) + 6;
    row_items = [ ...
        row_item(home_holder, [0, 6], both), ...
        row_item([show_x_center, current_center_text, set_center_text, plus_i_text, ...
        show_y_center], [0, 6; 0, 30; 0, 30; plus_across, plus_i_bottom; y_across, 6], ...
        both), ...
        row_item([zoom_menu, zoom_label], [0, 6; 0, 30], {'explore'}), ...
        row_item([cmap_menu, cmap_label], [0, 6; 0, 30], both, group_rules(1)), ...
        row_item([colour_mode_menu, colour_mode_label], [0, 6; 0, 30], both), ...
        row_item([levels_box, levels_label], [0, 6; 0, 30], both), ...
        row_item([resolution_menu, resolution_label], [0, 6; 0, 30], both, ...
        group_rules(2)), ...
        row_item([gpu_mode, gpu_caption], [0, 6; 0, 30], both), ...
        row_item([full_screen_holder, camera_holder, zoom_movie_holder, ...
        make_movie_holder, movie_time, movie_time_label], [0, 6; 24 + 6, 6; ...
        2 * (24 + 6), 6; make_movie_across, 6; time_across, 6; time_across, 30], ...
        {both, both, both, {'movie'}, {'movie'}, {'movie'}}, group_rules(3)), ...
        row_item(scale_axes, [0, 8], both)];
    layout_width = state.resolution(1);  % the frame width the row was last laid out for

    % Escape leaves full screen (escape_full_screen) wherever the keyboard focus is but
    % in an edit box, where Escape abandons the typing (pause_readout): it is the
    % figure's KeyPressFcn, for a focus on the frame, and that of every control that is
    % not an edit box or a caption, for a focus on a button, menu or checkbox.
    keyed = findall(fig, 'Type', 'uicontrol', '-not', 'Style', 'edit', '-not', ...
        'Style', 'text');
    set([fig; keyed], 'KeyPressFcn', @escape_full_screen);

    % The figure is the frame with the control row below it, as wide as the wider of the
    % two, and the axes show the frame above the row, centred across, one screen pixel
    % per frame pixel (B2.27).
    row_extent = lay_out_row(state.resolution(1));
    fig.Position(3:4) = [row_extent(1), state.resolution(2) + row_extent(2)];
    laid_out_size = fig.Position(3:4);  % not a resize by hand (settle_window_size)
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
        laid_out_size = asked(3:4);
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
    if options.launch_hint
        show_launch_hint()
    end
    % No ffmpeg with H.264: download one in the background (INSTALL_FFMPEG); a launch
    % after one that failed tries again, and once one is installed none is started.
    if options.install_ffmpeg && isempty(find_ffmpeg())
        start_ffmpeg_install()
    end

    %%%%%% Program the Functionality of Features %%%%%%

    % Arguments of every nested callback below:
    %   src      handle of the control whose callback fired
    %   event    event data, empty for a uicontrol's Callback; a KeyPressFcn's is the
    %            key data, with the fields Key, Character and Modifier
    %   A callback that does not read src or event takes ~ in its place; each callback is
    %   called with these two arguments only.

    % The launch hint: 'Scroll down or left-click to zoom in, scroll up or right-click to
    % zoom out' in white, in the panel's font, on a semi-transparent box of the panel's
    % charcoal, centred across the frame near its top, in the frame's own axes, on one
    % line, or on two, broken after the comma, if one line and its box are wider than
    % the frame, as at 480x360 and below. It is not a dialog: it takes no
    % click (HitTest off, PickableParts none), so a click on it zooms as anywhere on the
    % frame. It goes after 5 s (a single-shot timer) or on the first mouse press in the
    % window (a WindowMousePress listener) or notch of the scroll wheel over the frame
    % (scroll_wheel), whichever comes first, and with any redraw,
    % whose IMAGESC clears the axes. Being drawn over the frame, not in it, it is never
    % in a screenshot, drawn from depth_map, nor in a movie frame, computed afresh.
    function show_launch_hint()
        shown = getpixelposition(frame_axes);
        per_pixel = state.resolution(1) / shown(3);  % frame pixels per screen pixel
        across = (state.resolution(1) + 1) / 2;
        box = patch(frame_axes, NaN(1, 4), NaN(1, 4), theme.panel, 'FaceAlpha', 0.75, ...
            'EdgeColor', 'none', 'HitTest', 'off', 'PickableParts', 'none', ...
            'Clipping', 'on', 'Tag', 'launch_hint');
        words = text(frame_axes, across, 0.5 + 36 * per_pixel, ...
            ['Scroll down or left-click to zoom in, scroll up or right-click to zoom ', ...
            'out'], 'Color', 'white', ...
            'FontName', ui_font(), 'FontSize', 12, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', 'HitTest', 'off', 'PickableParts', 'none', ...
            'Clipping', 'on', 'Tag', 'launch_hint');
        extent = words.Extent;  % data units, the frame's pixels
        pad = 10 * per_pixel;
        if extent(3) + 2 * pad > state.resolution(1)  % too wide for the frame
            words.String = {'Scroll down or left-click to zoom in,', ...
                'scroll up or right-click to zoom out'};
            extent = words.Extent;
        end
        x = extent(1) + [-pad, extent(3) + pad];
        % centred on the text, which is centred on its Position: the axes run down,
        % so Extent's own bottom need not be the box's
        y = words.Position(2) + [-1, 1] * (abs(extent(4)) / 2 + 0.6 * pad);
        set(box, 'XData', x([1, 2, 2, 1]), 'YData', y([1, 1, 2, 2]));
        launch_hint = [box, words];
        hint_listener = addlistener(fig, 'WindowMousePress', @(~, ~) hide_launch_hint());
        hint_timer = timer('StartDelay', 5, 'ExecutionMode', 'singleShot', ...
            'Tag', 'mandelbrot_hint', 'TimerFcn', @(~, ~) hide_launch_hint());
        start(hint_timer)
    end

    % The window's timers, deleted with it, so none is left running or waiting.
    function delete_timers()
        for window_timer = {hint_timer, resize_timer, status_timer, scroll_timer}
            if ~isempty(window_timer{1}) && isvalid(window_timer{1})
                stop(window_timer{1})
                delete(window_timer{1})
            end
        end
    end

    % The figure's SizeChangedFcn: (re)start the timer that settles a resize, so the
    % view is computed once the window has kept its size for 0.3 s.
    function window_resized(~, ~)
        if isvalid(resize_timer)
            stop(resize_timer)
            start(resize_timer)
        end
    end

    % The resize timer: if the window's inside is not the size the layout last gave
    % it, it was resized by hand, or put in full screen, and the frame takes the new
    % size (fit_frame_to_window). A compute that fails is reported with the warning
    % mandelbrot:resize_failed, since a timer callback has no caller to raise it to.
    function settle_window_size()
        if ~isgraphics(fig) || isempty(state.depth_map) || isempty(laid_out_size)
            return
        end
        show_full_screen_button()  % as the window is, whatever put it there
        window = getpixelposition(fig);
        if all(abs(window(3:4) - laid_out_size) < 0.5)
            return
        end
        try
            fit_frame_to_window(window(3:4))
        catch failure
            warning('mandelbrot:resize_failed', ...
                'The view was not redrawn at the new window size, which is undone: %s', ...
                failure.message);
        end
    end

    % A window resized by hand to inside [width height] pixels: the frame takes the
    % figure's width, and its height less the control row's for that width, at least
    % smallest_frame and at most what the monitor's work area holds with the row, at
    % the view's centre and width; the window is then laid out for it, as by the
    % resolution menu, and the menu shows the new size (show_frame_at). In full screen
    % the frame takes the whole screen's width, and its height less the row's, the
    % taskbar not counting.
    function fit_frame_to_window(inside)
        hide_launch_hint()
        if is_full_screen()
            inside = round(inside);
        else
            inside = min(round(inside), window_room());
        end
        frame_width = max(smallest_frame(1), inside(1));
        row = lay_out_row(frame_width, false);
        show_frame_at([frame_width, max(smallest_frame(2), inside(2) - row(2))])
    end

    % Show the view at resolution, [width height] pixels, at its centre and width, the
    % window laid out for it (fit_figure_to_frame) and the resolution menu showing it
    % (show_resolution_entry). The frame is computed first, and only then is anything
    % written: if the compute fails or is stopped, the settings stay as they were and
    % the window is put back to the size of its frame (B2.39). A frame of the size on
    % screen is not computed again: only the window is put right.
    function show_frame_at(resolution)
        if isequal(resolution, state.resolution)
            fit_figure_to_frame()
            return
        end
        in_step = onCleanup(@() show_unless_set(state, struct('resolution', ...
            resolution), @fit_figure_to_frame));
        frame = view_frame(struct('resolution', resolution));  % the same centre and width
        state.resolution = resolution;
        state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
        show_resolution_entry()
        fit_figure_to_frame()
        show_frame(state, frame)
    end

    % Full-screen button: put the window in full screen, or take it out.
    function toggle_full_screen(~, ~)
        if is_full_screen()
            leave_full_screen()
        else
            enter_full_screen()
        end
    end

    % Put the window in full screen (its WindowState), keeping the frame's size to go
    % back to. The window system resizes it, which calls window_resized, and once it has
    % settled the frame takes the screen, less the control row, by the path a resize by
    % hand takes (settle_window_size); the resize timer is started here too, in case
    % the window system calls no SizeChangedFcn.
    function enter_full_screen()
        hide_launch_hint()
        window_room();  % the window's borders, measured while they can be (known_borders)
        windowed_resolution = state.resolution;
        fig.WindowState = 'fullscreen';
        show_full_screen_button()
        window_resized()
    end

    % Take the window out of full screen: the window system puts it back where and as
    % big as it was, and the frame goes back to the size it had (show_frame_at),
    % computed first, as for any change of size.
    function leave_full_screen()
        resolution = windowed_resolution;
        if isempty(resolution)
            resolution = state.resolution;  % put in full screen some other way
        end
        leave_full_screen_only()
        show_frame_at(resolution)
    end

    % Take the window out of full screen and forget the frame's size before it, with
    % nothing redrawn: the resolution menu then sizes the window itself.
    function leave_full_screen_only()
        windowed_resolution = [];
        if is_full_screen()
            fig.WindowState = 'normal';
            outer_is_stale = true;  % its OuterPosition is left at the screen's (window_room)
            drawnow  % the window back at its size, before it is laid out again
        end
        show_full_screen_button()
    end

    % The figure's and the controls' KeyPressFcn: Escape leaves full screen.
    function escape_full_screen(~, event)
        if strcmp(event.Key, 'escape') && is_full_screen()
            leave_full_screen()
        end
    end

    % True while the window is in full screen.
    function full = is_full_screen()
        full = strcmp(fig.WindowState, 'fullscreen');
    end

    % The full-screen button's icon and tooltip, for the window as it is: four corners
    % pointing out, to enter full screen, or pointing in, to leave it.
    function show_full_screen_button()
        if is_full_screen()
            set(full_screen_button, 'CData', button_icon('exit_full_screen', ...
                theme.icon, theme.panel), 'TooltipString', 'Leave full screen (Esc)');
        else
            set(full_screen_button, 'CData', button_icon('full_screen', theme.icon, ...
                theme.panel), 'TooltipString', ['Full screen: the frame fills the ', ...
                'screen above the panel; Esc leaves it']);
        end
    end

    % The resolution menu shows the state's resolution: its entry if it is on the menu,
    % or else one custom entry, WxH, in order, which replaces the custom entry before
    % it, the launch resolution or an earlier size by hand; the menu widens if the new
    % entry needs it.
    function show_resolution_entry()
        if ~ismember(state.resolution, resolution_list, 'rows')
            resolution_list = sortrows([preset_resolutions; state.resolution], [-1, -2]);
            set(resolution_menu, 'Value', 1, 'String', compose('%dx%d', resolution_list));
            resolution_menu.Position(3) = max(resolution_menu.Position(3), ...
                menu_width(resolution_menu));
        end
        resolution_menu.Value = find(ismember(resolution_list, state.resolution, 'rows'));
    end

    % Start downloading ffmpeg in the background, and say so in the window's title;
    % if none was started, because one is already running, from another window, the
    % title is put back, unless it says why.
    function start_ffmpeg_install()
        show_status(['Installing ffmpeg for crisp movies', char(8230)], 0)
        installing = fig.Name;
        if ~install_ffmpeg(@ffmpeg_install_ended) && strcmp(fig.Name, installing)
            show_name()
        end
    end

    % INSTALL_FFMPEG's on_done: say in the window's title, for a few seconds, whether
    % ffmpeg is ready, and print why it is not.
    function ffmpeg_install_ended(ffmpeg, message)
        if isempty(ffmpeg)
            fprintf('ffmpeg was not installed, so movies are Motion JPEG AVI: %s\n', ...
                message);
            show_status('ffmpeg download failed; movies will use AVI', 10)
        else
            fprintf('ffmpeg installed for crisp H.264 movies: %s\n', ffmpeg);
            show_status('ffmpeg ready', 4)
        end
    end

    % Show a status after the window's name in its title bar, out of the way of the
    % frame and the controls; after seconds, unless 0, the title is put back.
    function show_status(text, seconds)
        if ~isgraphics(fig)
            return
        end
        fig.Name = ['Mandelbrot Explorer ', char(8212), ' ', text];
        if ~isempty(status_timer) && isvalid(status_timer)
            stop(status_timer)
            delete(status_timer)
        end
        status_timer = [];
        if seconds > 0
            status_timer = timer('StartDelay', seconds, 'ExecutionMode', 'singleShot', ...
                'Tag', 'mandelbrot_status', 'TimerFcn', @(~, ~) show_name());
            start(status_timer)
        end
    end

    % The window's title without a status.
    function show_name()
        if isgraphics(fig)
            fig.Name = 'Mandelbrot Explorer';
        end
    end

    % The figure's WindowScrollWheelFcn: a notch of the wheel over the frame, in explore
    % mode, counts towards a zoom about the point under the pointer, event's
    % VerticalScrollCount notches, positive for down, in, and negative for up, out. The
    % first notch of a burst starts scroll_timer, and zoom_by_scroll zooms them all at
    % once when it fires. A notch off the frame, or in movie mode, where a click does
    % not zoom either, counts for nothing, as do the notches of a frame of another size.
    function scroll_wheel(~, event)
        if ~strcmp(state.app_mode, 'explore') || isempty(state.depth_map)
            return
        end
        pixel = frame_axes.CurrentPoint(1, 1:2);  % the frame's pixels, as a click's
        if any(pixel < 0.5 | pixel > state.resolution + 0.5)
            return
        end
        hide_launch_hint()
        if ~isequal(scroll_resolution, state.resolution)
            scroll_notches = 0;
        end
        scroll_notches = scroll_notches + event.VerticalScrollCount;
        scroll_pixel = pixel;
        scroll_resolution = state.resolution;
        if isvalid(scroll_timer) && strcmp(scroll_timer.Running, 'off')
            start(scroll_timer)
        end
    end

    % The scroll timer: zoom by the notches turned since it started, each by the zoom
    % menu's factor, as a click does, in for a notch down and out for one up, about the
    % point under the pointer at the last notch, which stays under it
    % (ZOOM_ABOUT_PIXEL), rather than recentring on it as a click does. The width stays
    % between 1e-290, the deepest GENERATE_FRAME computes, and the whole set's width,
    % or the view's if that is wider: a zoom past either goes as far as it, and one
    % already there is refused quietly. A deep view keeps its centre as decimal text,
    % every digit, while the new frame is deep. The new view is written only once its
    % frame is computed, and drawn with the zoom rectangle and readouts at the pointer
    % (B2.39); a compute that fails leaves the window as it was, with the warning
    % mandelbrot:zoom_failed, since a timer callback has no caller to raise it to.
    function zoom_by_scroll()
        notches = scroll_notches;
        scroll_notches = 0;
        if ~isgraphics(fig) || notches == 0 || ~strcmp(state.app_mode, 'explore') || ...
                ~isequal(scroll_resolution, state.resolution)
            return
        end
        width = state.width * state.zoom_rect_frac ^ notches;
        if notches > 0
            width = max(width, 1e-290);
        else
            width = min(width, max(whole_set_width(), state.width));
        end
        if width == state.width
            return
        end
        try
            center = zoom_about_pixel(scroll_pixel, state.center, state.width, ...
                state.resolution, width / state.width);
            draw_with_settings(struct('center', {center}, 'width', width), @show_readouts)
        catch failure
            warning('mandelbrot:zoom_failed', 'The view was not zoomed: %s', ...
                failure.message);
        end
    end

    % Hide the launch hint, if it is still shown, and stop what would hide it.
    function hide_launch_hint()
        delete(launch_hint(isgraphics(launch_hint)))
        launch_hint = gobjects(0);
        delete(hint_listener)
        hint_listener = [];
        if ~isempty(hint_timer) && isvalid(hint_timer)
            stop(hint_timer)
        end
    end

    % Zoom Movie toggle button: switch app_mode, to movie mode when it is pressed (Value
    % 1) and back to explore mode when it is released (Value 0), rearrange the controls,
    % and redraw.
    function set_app_mode(src, ~)
        show_toggle_state(src)
        if get(src, 'Value')
            state.app_mode = 'movie';
            set_movie_controls(true)
            % the movie centre starts as the view's, shown in full in the boxes
            parts = center_parts(state.center);
            state.x_center = char(parts(1));
            state.y_center = char(parts(2));
            set(show_x_center, 'String', state.x_center);
            set(show_y_center, 'String', state.y_center);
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

    % Show the movie controls and make the centre boxes hold the movie centre (in_movie
    % true), or hide them and turn the boxes back into readouts that go where a
    % coordinate typed in them says (false), leaving the controls as they are at launch
    % (B2.23). The movie-only controls are the 'Center' caption, Make Movie, the
    % movie-time box and its 'Seconds' caption; 'Position' and the zoom menu and its
    % caption are shown only in explore mode, and the home button works only there: in
    % movie mode it is inactive, its icon dimmed, rather than disabled, which would draw
    % it as a grey square. The row is then laid out again for the mode (lay_out_row), at
    % the same size. Either way the centre boxes have a tooltip saying what they set
    % (B2.34), and neither box's readout is paused. In movie mode Make Movie's tooltip
    % gives the movie's range, and the movie-time box the automatic length if
    % movie_seconds is empty; back in explore mode both are as at launch.
    function set_movie_controls(in_movie)
        movie_only = [set_center_text, make_movie_holder, make_movie_button, ...
            movie_time_label, movie_time];
        explore_only = [current_center_text, zoom_menu, zoom_label];
        if in_movie
            set(movie_only, 'Visible', 'on');
            set(explore_only, 'Visible', 'off');
            zoom_exponent = log10(state.movie_start_width / state.width);
            set(make_movie_button, 'TooltipString', sprintf(['%s. This view: from ', ...
                'width %g to %g, %.3g decades'], make_movie_tip, ...
                state.movie_start_width, state.width, zoom_exponent));
            show_movie_seconds()
            % the view stays the movie's last frame
            set(home_button, 'Enable', 'inactive', ...
                'CData', button_icon('home', theme.dimmed, theme.panel));
            state.readout_paused = [false, false];
            set(uicontrol(show_x_center), 'Style', 'edit', 'Callback', @enter_x_callback, ...
                'TooltipString', ['Real part of the movie''s centre, which Make Movie ', ...
                'zooms in on, complex-plane units']);
            set(uicontrol(show_y_center), 'Style', 'edit', 'Callback', @enter_y_callback, ...
                'TooltipString', ['Imaginary part of the movie''s centre, which ', ...
                'Make Movie zooms in on, complex-plane units']);
        else
            set(movie_only, 'Visible', 'off');
            set(make_movie_button, 'TooltipString', make_movie_tip);
            set(movie_time, 'String', setting_string(state.movie_seconds));
            set(explore_only, 'Visible', 'on');
            set(home_button, 'Enable', 'on', ...
                'CData', button_icon('home', theme.icon, theme.panel));
            state.readout_paused = [false, false];
            set(uicontrol(show_x_center), 'Style', 'edit', 'Callback', @go_to_x, ...
                'TooltipString', explore_tips{1});
            set(uicontrol(show_y_center), 'Style', 'edit', 'Callback', @go_to_y, ...
                'TooltipString', explore_tips{2});
        end
        lay_out_row(layout_width);
    end

    % Make Movie button: render the zoom movie towards the movie centre and write it
    % where the save dialog or the movie_file input says, .mp4, or .avi without ffmpeg
    % (MOVIE_PROFILE), with a waitbar that can stop it (O2.7), and print the file's path.
    function make_movie_callback(~, ~)
        % A part that is missing or not a decimal number falls back to the view's.
        view_parts = center_parts(state.center);
        if ~is_center_part(state.x_center)
            state.x_center = char(view_parts(1));
        end
        if ~is_center_part(state.y_center)
            state.y_center = char(view_parts(2));
        end
        % the movie's own centre, every digit: the view's center is left alone (B2.28)
        movie_center = string({state.x_center, state.y_center});
        % from the whole set down to the view's width, over the movie time
        zoom_exponent = log10(state.movie_start_width / state.width);
        if ~(zoom_exponent > 0)
            warning('mandelbrot:no_zoom', ['The view is %g wide, no narrower than ', ...
                'the movie''s first frame, %g wide, the whole set: zoom in first. No ', ...
                'movie written.'], state.width, state.movie_start_width);
            return
        end
        if ~isempty(timerfindall('Tag', 'install_ffmpeg'))
            fprintf(['ffmpeg is still downloading, so this movie is Motion JPEG AVI; ', ...
                'the next will be H.264.\n']);
        end
        movie_seconds = state.movie_seconds;
        if isempty(movie_seconds)
            movie_seconds = automatic_movie_seconds(zoom_exponent);
        end
        widths = movie_widths(state.movie_start_width, zoom_exponent, movie_seconds, ...
            movie_frame_rate);

        % keyframes, every frame cut from them at MOVIE_SUPERSAMPLING's samples a pixel
        % or more (KEYFRAME_PLAN)
        plan = keyframe_plan(widths, state.resolution, ...
            movie_supersampling(state.computation_mode));
        render_frame = movie_frame_renderer(plan, movie_center, state.depth_levels, ...
            state.colour_mode, state.computation_mode, state.max_search_depth, ...
            state.cmap_name);

        % H.264 by ffmpeg, or Motion JPEG AVI with a notice (MOVIE_PROFILE)
        [profile, extension] = movie_profile();
        file_name = movie_file_name(state.movie_file, profile, extension);  % asks if need be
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
            n_frames, render_frame, [], profile, progress, true);  % in order, in the client
        toc;
        if frames_written < n_frames
            fprintf('Movie stopped after %d of %d frames, written to %s\n', ...
                frames_written, n_frames, movie_file);
        else
            fprintf('Movie written to %s\n', movie_file);  % .mp4, or .avi without ffmpeg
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

    % Centre real-part box, explore mode: go to the typed real part, if it is valid,
    % keeping the view's imaginary part and width.
    function go_to_x(src, ~)
        go_to_part(src, 1)
    end

    % Centre imaginary-part box, explore mode: go to the typed imaginary part, if valid.
    function go_to_y(src, ~)
        go_to_part(src, 2)
    end

    % Go to the coordinate typed in a centre box, part 1 (real) or 2 (imaginary), at the
    % view's width, its other part kept. The typed text is one finite decimal number,
    % every digit kept while the new frame is deep (USE_PERTURBATION), as a click keeps
    % its point, and rounded to double otherwise (B3.1). The new centre is written only
    % once its frame is computed, and if the compute fails, the boxes show the readout
    % again (B2.39). Anything else is refused with the warning
    % mandelbrot:invalid_center, and the box shows the readout again.
    function go_to_part(box, part)
        state.readout_paused(part) = false;
        typed = strtrim(char(get(box, 'String')));
        if ~is_center_part(typed)
            show_readouts()
            names = {'real', 'imaginary'};
            warning('mandelbrot:invalid_center', ['Ignored "%s": the %s part of a ', ...
                'place to go must be a finite decimal number; the view is unchanged.'], ...
                typed, names{part});
            return
        end
        parts = center_parts(state.center);
        parts(part) = regexprep(typed, '^\+', '');
        center = parts;
        if ~use_perturbation(parts, state.width, state.resolution)
            [~, center] = center_parts(parts);
        end
        draw_with_settings(struct('center', {center}), @show_readouts)
    end

    % A key pressed in centre box part (1 real, 2 imaginary), explore mode: pause its
    % readout while it is typed in, so a mouse move does not overwrite the typing; Tab
    % and Escape, which leave or abandon the typing, end the pause. Enter ends it in
    % go_to_part, called next.
    function pause_readout(part, event)
        state.readout_paused(part) = ~any(strcmp(event.Key, {'tab', 'escape'}));
    end

    % The centre boxes' readouts, explore mode, written again as the pointer is: its
    % coordinate if it is over the frame, the view's centre if not (EXPLORE_MOUSE_MOVE).
    function show_readouts()
        if strcmp(state.app_mode, 'explore') && isscalar(state.zoom_rect) && ...
                isgraphics(state.zoom_rect)
            explore_mouse_move(state)
        end
    end

    % Home button, explore mode: go back to the whole set, the default launch centre
    % and width, the centre as a double, written only once the frame is computed (B2.39).
    function go_home(~, ~)
        draw_with_settings(struct('center', whole_set_center(), 'width', ...
            whole_set_width()), @show_readouts)
    end

    % Zoom menu: set zoom_rect_frac to the chosen entry's fraction, 1 / the factor shown,
    % and the zoom rectangle's size to match; in explore mode the rectangle is redrawn at
    % its new size at once. Nothing is recomputed.
    function set_zoom_factor(src, ~)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= numel(zoom_list))
            previous = find(zoom_list == state.zoom_rect_frac);
            set(src, 'Value', previous);
            warning('mandelbrot:invalid_zoom', ...
                'Ignored menu entry %s: there are %d zoom factors; kept %s.', ...
                mat2str(choice), numel(zoom_list), src.String{previous});
            return
        end
        state.zoom_rect_frac = zoom_list(choice);
        state.zoom_rect_size = state.zoom_rect_frac * state.resolution;
        show_readouts()  % moves the rectangle too, at its new size
    end

    % Colour-mode menu: set colour_mode from the chosen entry, 'smooth' or 'layered',
    % and redraw. An entry outside the menu, which only code can make, is refused with a
    % warning, as the other menus refuse one.
    function set_color_mode(src, ~)
        choice = get(src, 'Value');
        shown = @() find(strcmpi(colour_list, state.colour_mode));
        if ~(is_positive_integer(choice) && choice <= numel(colour_list))
            set(src, 'Value', shown());
            warning('mandelbrot:invalid_colour_mode', ...
                'Ignored menu entry %s: there are %d colour modes; kept %s.', ...
                mat2str(choice), numel(colour_list), colour_list{src.Value});
            return
        end
        draw_with_setting('colour_mode', lower(colour_list{choice}), ...
            @() set(src, 'Value', shown()));
    end

    % Movie-time box, movie mode: store the movie's length in seconds, if valid: it must
    % give Make Movie at least 2 frames; empty is automatic, and shows its length again.
    function set_movie_time(src, ~)
        state.movie_seconds = read_setting(src, state.movie_seconds, ...
            @(value) is_positive_number(value) && round(value * movie_frame_rate) >= 2, ...
            true, 'mandelbrot:invalid_movie_time', ...
            sprintf(['the movie time, in seconds, must be a finite number giving at ', ...
            'least 2 frames at %d per second, %g s or more, or empty for automatic'], ...
            movie_frame_rate, 1.5 / movie_frame_rate));
        show_movie_seconds()
    end

    % The movie-time box, movie mode: the automatic length for this view if
    % movie_seconds is empty, which the box shows as a number.
    function show_movie_seconds()
        if isempty(state.movie_seconds)
            set(movie_time, 'String', setting_string(automatic_movie_seconds( ...
                log10(state.movie_start_width / state.width))));
        end
    end

    % The Zoom Movie toggle button's look: its icon white on a rounded plate of the
    % accent blue while it is pressed, light grey on the panel's charcoal while it is
    % released.
    function show_toggle_state(button)
        if get(button, 'Value')
            set(button, 'CData', button_icon('movie', [1, 1, 1], theme.panel, theme.accent), ...
                'BackgroundColor', theme.accent, 'ForegroundColor', [1, 1, 1]);
        else
            set(button, 'CData', button_icon('movie', theme.icon, theme.panel), ...
                'BackgroundColor', theme.panel, 'ForegroundColor', theme.text);
        end
    end

    % Screenshot button: save the frame on screen, as it is coloured, as the next
    % numbered PNG in the screenshot folder, and print its path.
    function save_screenshot(~, ~)
        if isempty(state.depth_map)
            fprintf('No frame on screen yet: no screenshot saved.\n');
            return
        end
        file_name = next_screenshot_file(state.screenshot_folder);
        % in 8 bits as IM2FRAME makes them, as the screen and a movie frame show them
        shot = im2frame(depth_to_rgb(state.depth_map, state.cmap));
        imwrite(shot.cdata, file_name);
        fprintf('Screenshot saved to %s\n', file_name);
    end

    % Colourmap menu: set the escapes' colormap from the chosen entry, and recolour.
    function set_color_map(src, ~)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= numel(cmap_list))
            previous = find(strcmpi(cmap_list, state.cmap_name));
            set(src, 'Value', previous);
            warning('mandelbrot:invalid_colormap', ...
                'Ignored menu entry %s: there are %d colourmaps; kept %s.', ...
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
            @is_positive_integer, false, 'mandelbrot:invalid_color_levels', ...
            'the colour levels must be a positive integer, iterations');
        if accepted
            draw_with_setting('depth_levels', depth_levels, ...
                @() set(src, 'String', setting_string(state.depth_levels)));
        end
    end

    % GPU checkbox: compute on the GPU when ticked and a GPU is usable, and redraw.
    function set_gpu_mode(src, ~)
        if get(src, 'Value') && ~canUseGPU()
            set(src, 'Value', 0);
            warning('mandelbrot:no_gpu', ...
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
        draw_with_settings(struct(name, {value}), show_control)
    end

    % draw_with_setting for several settings at once, each field of the scalar struct
    % changes a setting and its value, all written only once the frame is computed:
    % the home button and the go-to boxes change the centre, and the home button the
    % width with it (B2.39).
    function draw_with_settings(changes, show_control)
        in_step = onCleanup(@() show_unless_set(state, changes, show_control));
        frame = view_frame(changes);
        for name = fieldnames(changes)'
            state.(name{1}) = changes.(name{1});
        end
        show_frame(state, frame)
    end

    % The current view's frame, from this window's state, search cap included; if
    % changes, a scalar struct of settings, is given, with each of its fields taken
    % instead of the state's setting, which is only read.
    function frame = view_frame(changes)
        settings = struct('width', state.width, 'center', state.center, ...
            'resolution', state.resolution, 'depth_levels', state.depth_levels, ...
            'colour_mode', state.colour_mode, ...
            'computation_mode', state.computation_mode, ...
            'max_search_depth', state.max_search_depth);
        if nargin > 0
            for name = fieldnames(changes)'
                settings.(name{1}) = changes.(name{1});
            end
        end
        % log depths, continuous or integer as the colour mode says (FRAME_VALUES)
        frame = frame_values(settings.width, settings.center, settings.resolution, ...
            settings.depth_levels, settings.colour_mode, settings.computation_mode, [], ...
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
            warning('mandelbrot:invalid_resolution', ...
                'Ignored menu entry %s: there are %d resolutions; kept %dx%d.', ...
                mat2str(choice), size(resolution_list, 1), state.resolution(1), ...
                state.resolution(2));
            return
        end
        resolution = resolution_list(choice, :);
        % As in draw_with_setting: the frame first, then the settings and the window, so a
        % compute that fails or is stopped leaves them all as they were, and puts the menu
        % back on the state's entry (B2.39).
        in_step = onCleanup(@() show_unless_set(state, struct('resolution', resolution), ...
            @() set(src, 'Value', find(ismember(resolution_list, state.resolution, 'rows')))));
        frame = view_frame(struct('resolution', resolution));  % the same centre and width
        leave_full_screen_only()  % an entry is a window of that size, not full screen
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
        row = lay_out_row(state.resolution(1));  % the figure's width, the row's height
        if is_full_screen()
            % the window is the screen: the frame above the row, centred across
            window = getpixelposition(fig);
            laid_out_size = window(3:4);
            frame_axes.Units = 'normalized';
            frame_axes.Position = [floor((window(3) - state.resolution(1)) / 2), row(2), ...
                state.resolution] ./ [window(3:4), window(3:4)];
            return
        end

        [room, window, screen, border_low, border_high] = window_room();
        fig.Units = 'pixels';
        % the largest frame that fits, above the row, inside the borders
        fitted = @(row_height) round(min([1, (room - [0, row_height]) ./ ...
            state.resolution]) * state.resolution);
        shown = fitted(row(2));
        % A frame scaled down is narrower, so its row may need more lines, which leave
        % less room for the frame: lay the row out again for it until the two agree.
        for pass = 1:3
            if isequal(shown, state.resolution)
                break
            end
            row = lay_out_row(shown(1));
            again = fitted(row(2));
            if isequal(again, shown)
                break
            end
            shown = again;
        end
        figure_size = [row(1), shown(2) + row(2)];
        corner = [window(1), window(2) + window(4) - figure_size(2)];  % same top-left
        lowest = screen(1:2) + border_low;
        highest = screen(1:2) + screen(3:4) - border_high - figure_size;
        laid_out_size = figure_size;  % before the resize, which calls window_resized
        fig.Position = [max(min(corner, highest), lowest), figure_size];

        % centred across, directly above the row, as fractions of the figure asked for
        frame_axes.Units = 'normalized';
        frame_axes.Position = [floor((figure_size(1) - shown(1)) / 2), row(2), shown] ...
            ./ [figure_size, figure_size];
        fig.Units = 'normalized';
        if any(shown < state.resolution)
            warning('mandelbrot:frame_exceeds_screen', ...
                ['The %dx%d frame does not fit on the screen: it is computed at %dx%d ', ...
                'and shown scaled down to %dx%d.'], state.resolution(1), state.resolution(2), ...
                state.resolution(1), state.resolution(2), shown(1), shown(2));
        end
    end

    % The largest inside, [width height] pixels, the window can have on the work area
    % (SCREEN_WORK_AREA) of the monitor that holds it, the one it overlaps most (B3.10),
    % with its borders and title bar, measured once the window system has drawn them;
    % and the window's inside, [left bottom width height], the work area, and its
    % borders, [left bottom] and [right top], all in pixels. Once a window has been in
    % full screen, R2024a leaves its OuterPosition at the screen's, so from then on the
    % borders are those last measured before (outer_is_stale, known_borders).
    function [room, window, screen, border_low, border_high] = window_room()
        drawnow  % a window just shown takes on its real borders before they are measured
        units = fig.Units;
        fig.Units = 'pixels';
        window = fig.Position;  % inside the window's borders and title bar
        outer = fig.OuterPosition;
        fig.Units = units;
        if outer_is_stale && ~isempty(known_borders)
            outer = [window(1:2) - known_borders(1:2), ...
                window(3:4) + known_borders(1:2) + known_borders(3:4)];
        end
        border_low = window(1:2) - outer(1:2);  % left border, bottom border
        border_high = outer(1:2) + outer(3:4) - window(1:2) - window(3:4);  % right, top
        if ~outer_is_stale && ~is_full_screen()
            known_borders = [border_low, border_high];
        end
        screen = screen_work_area(outer);  % of the monitor that holds the window (B3.10)
        room = screen(3:4) - border_low - border_high;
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

    % Lay the control row out for a frame frame_width pixels wide on screen, and return
    % [width height], the figure's width and the row's height, in pixels (B2.27). The
    % figure is as wide as the frame, or as the widest item of the row (row_items) with
    % its margins if that is wider. The items go left to right, from 6 pixels in from
    % the left edge, in the order of row_items, each showing the controls of the mode
    % (the movie controls in movie mode, the zoom menu in explore mode): 6 pixels apart
    % within a group, and 21 apart between one group and the next, with the group's
    % rule in the middle of those 21. An item that would come nearer than 6 pixels to
    % the figure's right edge starts a new line below, so the row wraps rather than
    % widen the figure, and a rule at the start of a line is hidden. The scale bar goes
    % 6 pixels in from the right edge, on the last line, or on a line of its own if the
    % last has no room. Each line is 50 pixels tall, and the row has as many as the
    % mode that needs more, in either mode, so a switch of mode moves controls but never
    % the frame; the top rule runs along the row's top edge, across the figure. A
    % control hidden in the current mode is placed where the other mode shows it. The
    % frame width is kept in layout_width for a switch of mode. With apply false,
    % nothing is placed or kept: only the extent is returned, for a resize by hand to
    % measure the row before its frame is computed.
    function extent = lay_out_row(frame_width, apply)
        if nargin < 2 || apply
            layout_width = frame_width;
        end
        margin = 6;
        gap = 6;
        group_gap = 21;
        line_height = 50;
        modes = {'explore', 'movie'};
        n_items = numel(row_items);
        widths = zeros(n_items, 2);  % each item's width in each mode, 0 if not shown
        for m = 1:2
            widths(:, m) = arrayfun(@(item) item_width(item, modes{m}), row_items);
        end
        figure_width = max([frame_width, max(widths(:)) + 2 * margin]);
        right = figure_width - margin;  % the rightmost pixel an item may cover
        places = cell(1, 2);  % for each mode, each item's [left line], NaN if not shown
        lines = [1, 1];
        for m = 1:2
            place = nan(n_items, 2);
            next = 1 + margin;  % the first pixel past the line's last item
            for k = find(widths(:, m) > 0)'
                if k == n_items  % the scale bar, at the right end
                    if right - widths(k, m) + 1 < next + gap
                        lines(m) = lines(m) + 1;
                    end
                    place(k, :) = [right - widths(k, m) + 1, lines(m)];
                    continue
                end
                left = next;
                if next > 1 + margin  % not the first on its line
                    left = next + gap + (group_gap - gap) * ~isempty(row_items(k).rule);
                    if left + widths(k, m) - 1 > right
                        lines(m) = lines(m) + 1;
                        left = 1 + margin;
                    end
                end
                place(k, :) = [left, lines(m)];
                next = left + widths(k, m);
            end
            places{m} = place;
        end
        current = 1 + strcmp(state.app_mode, 'movie');
        n_lines = max(lines);
        extent = [figure_width, n_lines * line_height];
        if nargin > 1 && ~apply
            return
        end
        on_off = {'off', 'on'};
        for k = 1:n_items
            item = row_items(k);
            for c = 1:numel(item.controls)
                % where the current mode shows the control, or else where the other does
                m = current;
                if ~any(strcmp(item.modes{c}, modes{m}))
                    m = 3 - m;
                end
                bottom = (n_lines - places{m}(k, 2)) * line_height;
                item.controls(c).Position(1:2) = [places{m}(k, 1), bottom] + ...
                    item.offsets(c, :);
            end
            if ~isempty(item.rule)
                place = places{current}(k, :);
                shown = ~isnan(place(1)) && place(1) > 1 + margin;
                if shown
                    item.rule.Position = [place(1) - ceil(group_gap / 2), ...
                        (n_lines - place(2)) * line_height + 8, 1, 36];
                else  % hidden, at the left margin, so it stays on the figure
                    item.rule.Position = [1, 8, 1, 36];
                end
                item.rule.Visible = on_off{1 + shown};
            end
        end
        top_rule.Position = [1, n_lines * line_height, figure_width, 1];
    end
end

function width = item_width(item, mode)
% ITEM_WIDTH  How wide a row item is in a mode: the right edge of its rightmost control shown.
%   width = item_width(item, mode)
%
% Inputs
%   item   a row item, ROW_ITEM's struct
%   mode   'explore' or 'movie'
% Output
%   width  pixels, 0 if the item shows no control in that mode
%
% See also ROW_ITEM

    width = 0;
    for c = 1:numel(item.controls)
        if any(strcmp(item.modes{c}, mode))
            width = max(width, item.offsets(c, 1) + item.controls(c).Position(3));
        end
    end
end

function item = row_item(controls, offsets, modes, rule)
% ROW_ITEM  One item of the control row: controls MANDELBROT's lay_out_row places together.
%   item = row_item(controls, offsets, modes)
%   item = row_item(controls, offsets, modes, rule)
%
% Inputs
%   controls  1-by-n graphics handles, uicontrols, uipanels holding a flat button
%             (FLAT_BUTTON) or an axes, each in pixels, its width and height already set
%   offsets   n-by-2 [across up], pixels: each control's lower-left corner from the
%             item's left edge and its line's bottom
%   modes     the modes the controls are shown in: one cell array of 'explore' and
%             'movie' for them all, or a 1-by-n cell array of such, one per control
%   rule      optional: the uipanel of the rule before the item, if it starts a group;
%             default none
% Output
%   item      scalar struct with the fields controls, offsets, modes (one cell array
%             per control) and rule
%
% See also ITEM_WIDTH

    if ~iscell(modes{1})
        modes = repmat({modes}, 1, numel(controls));
    end
    if nargin < 4
        rule = gobjects(0);
    end
    item = struct('controls', controls, 'offsets', offsets, 'modes', {modes}, ...
        'rule', rule);
end

function label = row_caption(fig, text)
% ROW_CAPTION  A caption of the control row: small grey text, as big as its text.
%   label = row_caption(fig, text)
%
%   In the figure's font at 8 points, in PANEL_THEME's caption grey on the panel, left
%   aligned, and as wide and as tall as its Extent (B2.32), 19 pixels;
%   MANDELBROT's lay_out_row places it, above the control it names.
%
% Inputs
%   fig    the figure
%   text   the caption, char
% Output
%   label  handle of the text uicontrol
%
% See also MANDELBROT, PANEL_THEME

    theme = panel_theme();
    label = uicontrol(fig, ...
        'Style', 'text', 'String', text, 'ForegroundColor', theme.caption, ...
        'FontSize', 8, 'HorizontalAlignment', 'left', 'Position', [1, 30, 10, 19]);
    label.Position(3:4) = ceil(label.Extent(3:4));
end

function [button, holder] = flat_button(fig, holder_size, varargin)
% FLAT_BUTTON  A push or toggle button drawn flat, its border clipped away by a holder.
%   [button, holder] = flat_button(fig, holder_size, name, value, ...)
%
%   A button given a BackgroundColor is drawn in that colour, but with a raised border
%   2 pixels wide, light on a dark background, which looks dated. So the button is put
%   in a holder, a borderless uipanel of the panel's colour, and made 2 pixels bigger
%   than it on every side: a panel clips what of its children lies outside it, so only
%   the button's face shows, its colour and its icon (CData), centred, or its text. A
%   24-pixel icon on a 24-pixel holder shows whole. The holder is what is placed and
%   shown or hidden; a change of the button's size must be made to both.
%
% Inputs
%   fig          the figure
%   holder_size  [width height] of the holder, the button as seen, pixels
%   name, value  the button's properties, as for UICONTROL: its Style, String or CData,
%                TooltipString, Callback and any colours
% Output
%   button       handle of the uicontrol
%   holder       handle of its uipanel
%
% See also MANDELBROT, PANEL_THEME

    theme = panel_theme();
    holder = uipanel(fig, 'Units', 'pixels', 'Position', [1, 1, holder_size], ...
        'BorderType', 'none', 'BackgroundColor', theme.panel);
    button = uicontrol(holder, varargin{:}, 'Units', 'pixels', ...
        'Position', [-1, -1, holder_size + 4]);
end

function name = ui_font()
% UI_FONT  The control panel's one font: Segoe UI where the system has it, else the default.
%   name = ui_font()
%
%   Segoe UI is the Windows interface font; where it is missing, as on most Linux and
%   macOS systems, the panel keeps MATLAB's default uicontrol font. The answer is kept
%   for the session, since listing the system's fonts takes a moment.
%
% Inputs
%   none
% Output
%   name  the font's name, char
%
% See also MANDELBROT

    persistent font
    if isempty(font)
        font = 'Segoe UI';
        if ~any(strcmpi(listfonts, font))
            font = char(get(groot, 'DefaultUicontrolFontName'));
        end
    end
    name = font;
end

function width = menu_width(menu)
% MENU_WIDTH  The narrowest width that draws every entry of a popup menu whole, in pixels.
%   width = menu_width(menu)
%
%   The widest entry's Extent, each entry measured with a hidden text control in the
%   menu's font, since a menu's own Extent need not say which entry it measured, and
%   19 pixels more for the arrow and the margins: in R2024a's default font a menu
%   narrower than that draws the entry cut short with '...' (B2.32).
%
% Inputs
%   menu   handle of a popup-menu uicontrol
% Output
%   width  pixels
%
% See also MANDELBROT

    probe = uicontrol(menu.Parent, 'Style', 'text', 'Visible', 'off', 'Units', 'pixels', ...
        'FontName', menu.FontName, 'FontUnits', menu.FontUnits, ...
        'FontSize', menu.FontSize, 'FontWeight', menu.FontWeight, ...
        'FontAngle', menu.FontAngle);
    widest = 0;
    for entry = cellstr(menu.String)'
        probe.String = entry{1};
        widest = max(widest, probe.Extent(3));
    end
    delete(probe)
    width = ceil(widest) + 19;
end

function width = shorten_to_fit(control, glyph, widest)
% SHORTEN_TO_FIT  Cut a control's text short, with an ellipsis, until it fits a width.
%   width = shorten_to_fit(control, glyph, widest)
%
%   While the control's text Extent with glyph pixels more is wider than widest, its
%   String loses its last character and ends in an ellipsis, char(8230), instead; the
%   String is left whole if it fits. Its tooltip should give it whole.
%
% Inputs
%   control  handle of a uicontrol with a one-line String
%   glyph    pixels beside the text, such as a checkbox's glyph
%   widest   the widest the control may be, pixels
% Output
%   width    the width the control's text needs now, its Extent and glyph, pixels
%
% See also MANDELBROT

    text = char(control.String);
    while control.Extent(3) + glyph > widest && numel(text) > 1
        text = strtrim(text(1:end - 1));
        control.String = [text, char(8230)];
    end
    width = ceil(control.Extent(3)) + glyph;
end

function render_frame = movie_frame_renderer(plan, movie_center, depth_levels, ...
    colour_mode, computation_mode, search_cap, cmap_name)
% MOVIE_FRAME_RENDERER  Make Movie's frame k, cut from keyframes, as a function of k.
%   render_frame = movie_frame_renderer(plan, movie_center, depth_levels, colour_mode, ...
%       computation_mode, search_cap, cmap_name)
%
%   Frame k is KEYFRAME_FRAME's frame k of plan at movie_center, cut from the plan's
%   keyframes, coloured in colour_mode as SHOW_FRAME would show that frame, by
%   ESCAPE_COLORMAP(cmap_name, n) with n from COLOUR_SCALE of the frame, whatever frame
%   was on screen when Make Movie was pressed (B2.25, B3.8). KEYFRAME_RENDERER computes
%   the keyframes as the frames need them and holds them, so the handle is called in
%   the client, frame after frame (WRITE_MOVIE's in_client). It is made here, in a local
%   function rather than in Make Movie's nested callback, so that it holds only these
%   values, copied when it is made, and not the GUI's workspace or its EXPLORER_STATE
%   (O2.2). On the GPU the keyframes are computed in the client one at a time, since
%   one keyframe keeps the GPU busy and parfor workers sharing it only queue for it; on
%   the CPU they are computed a pool's worth at a time, in a parfor loop, one keyframe
%   a worker, with only plain values sent (B2.29). The deep keyframes share one orbit
%   of the centre (MOVIE_REFERENCE), so none computes its own.
%
% Inputs
%   plan              struct from KEYFRAME_PLAN, for the movie's frame widths
%   movie_center      the movie's centre, complex-plane units, a complex scalar or
%                     decimal text (CENTER_PARTS)
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   colour_mode       'smooth' or 'layered' (FRAME_VALUES)
%   computation_mode  'cpu' or 'gpu'
%   search_cap        hard cap on the search for the shallowest escape, step index, or
%                     empty for the default
%   cmap_name         name of the escapes' colormap function, char (ESCAPE_COLORMAP)
% Output
%   render_frame      function handle, k -> the RGB image of frame k, resolution(2) by
%                     resolution(1) by 3

    batch = 1;  % keyframes computed at once
    if ~strcmp(computation_mode, 'gpu') && ~isempty(ver('parallel')) && ...
            license('test', 'Distrib_Computing_Toolbox')
        pool = gcp();
        if ~isempty(pool)
            batch = pool.NumWorkers;
        end
    end
    render_frame = keyframe_renderer(plan, movie_center, depth_levels, colour_mode, ...
        computation_mode, search_cap, cmap_name, movie_reference(plan, movie_center, ...
        depth_levels, search_cap), batch);
end

function reference = movie_reference(plan, movie_center, depth_levels, search_cap)
% MOVIE_REFERENCE  One orbit of the movie centre for all of Make Movie's deep keyframes.
%   reference = movie_reference(plan, movie_center, depth_levels, search_cap)
%
%   The movie's keyframes all share its centre, so their deep ones can share its orbit.
%   It is computed here, once, in the client, for the movie's last, narrowest keyframe:
%   with the most bits any keyframe needs, and for the most steps, since the default
%   search cap only grows as the width shrinks (DEFAULT_SEARCH_DEPTH). GENERATE_FRAME
%   then uses it for every deep keyframe, each of which needs no more (its FITS_FRAME).
%   Empty if the last keyframe is not deep, since then none is. A keyframe is computed
%   for its continuous depths, two levels past the levels it asks for (GENERATE_FRAME),
%   and asks for depth_levels and some more (RENDER_KEYFRAME), as many as its frames'
%   shallowest escapes lie past its own; the orbit runs 4 * depth_levels further, which
%   is far more than a keyframe has needed, and a keyframe needing more still computes
%   its own.
%
% Inputs
%   plan          struct from KEYFRAME_PLAN
%   movie_center  the movie's centre, complex-plane units, a complex scalar or decimal
%                 text (CENTER_PARTS)
%   depth_levels  how far past the shallowest escape to keep iterating, iterations
%   search_cap    hard cap on the search for the shallowest escape, step index, or
%                 empty for the default
% Output
%   reference     struct from REFERENCE_ORBIT, or empty

    last_width = plan.key_extent * plan.key_widths(end);
    resolution = plan.key_resolution;
    reference = [];
    if ~use_perturbation(movie_center, last_width, resolution)
        return
    end
    if isempty(search_cap)
        search_cap = default_search_depth(plan.key_widths(end));
    end
    reference = reference_orbit(movie_center, frame_spacing(last_width, resolution), ...
        search_cap + 5 * depth_levels + 3);
end

function file_name = movie_file_name(movie_file, profile, extension)
% MOVIE_FILE_NAME  Where Make Movie writes its movie, without an extension, asking if need be.
%   file_name = movie_file_name(movie_file, profile, extension)
%
%   With movie_file given, it is used as it is, without asking. Otherwise a save dialog
%   (UIPUTFILE) asks for the file, offering movie and the profile's extension in the
%   current folder, the file Make Movie always wrote before it asked (O2.7); it asks
%   before overwriting a file that exists. Cancelling the dialog gives ''. Either way
%   the extension is dropped, since VideoWriter adds the profile's own to a name without
%   one, and WRITE_MOVIE adds it after any other, giving movie.mov.mp4 for movie.mov.
%
% Inputs
%   movie_file  where to write, char, any extension; '' to ask
%   profile     the profile the movie is written with (MOVIE_PROFILE), char
%   extension   its file extension, '.mp4' or '.avi', char
% Output
%   file_name   path without an extension, char, as WRITE_MOVIE takes it; '' if the
%               dialog was cancelled

    if isempty(movie_file)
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

function seconds = automatic_movie_seconds(zoom_exponent)
% AUTOMATIC_MOVIE_SECONDS  The movie's length when movie_seconds is empty: 1 s per decade.
%   seconds = automatic_movie_seconds(zoom_exponent)
%
%   One second per decade of zoom, rounded to 0.1 s, and never less than 2 s, so a
%   shallow movie still has 60 frames to move through.
%
% Inputs
%   zoom_exponent  the movie's whole zoom, decades; any real number
% Output
%   seconds        the movie's length, seconds, 2 or more

    seconds = max(2, round(zoom_exponent, 1));
end

function file_name = next_screenshot_file(folder)
% NEXT_SCREENSHOT_FILE  The next screenshot file in folder: one past the highest number.
%   file_name = next_screenshot_file(folder)
%
%   Makes folder if it does not exist, a relative one taken from the current folder,
%   and returns screenshot_NNN.png there, NNN one more than the highest number of a
%   screenshot_<digits>.png already in it, 001 if there is none, at least three digits
%   wide. A file of that name is never there, so a screenshot never overwrites one.
%
% Inputs
%   folder     where screenshots are saved, char: a path, absolute or relative
% Output
%   file_name  full path of the file to write, char

    if ~isfolder(folder)
        mkdir(folder);
    end
    listing = dir(folder);
    folder = listing(1).folder;  % absolute, wherever it was given from
    numbers = regexp({listing.name}, '^screenshot_(\d+)\.png$', 'tokens', 'once', ...
        'ignorecase');
    numbers = str2double([numbers{:}]);
    next = max([0, numbers]) + 1;
    file_name = fullfile(folder, sprintf('screenshot_%03d.png', next));
    while isfile(file_name)
        next = next + 1;
        file_name = fullfile(folder, sprintf('screenshot_%03d.png', next));
    end
end

function show_unless_set(state, changes, show_control)
% SHOW_UNLESS_SET  Call show_control unless state holds every setting in changes (B2.39).
%   show_unless_set(state, changes, show_control)
%
%   Called through onCleanup when a redraw that was to write changes to state ends,
%   finished, failed or stopped with Ctrl+C. If any setting does not hold its value,
%   the redraw did not get as far as writing them, and show_control is called to make
%   the control that asked for them show the state's values again.
%
% Inputs
%   state         the window's EXPLORER_STATE
%   changes       scalar struct: each field an EXPLORER_STATE property name, holding
%                 the value the redraw was to write
%   show_control  function handle, no inputs: sets the control from the state
% Output
%   none

    for name = fieldnames(changes)'
        if ~isequal(state.(name{1}), changes.(name{1}))
            show_control()
            return
        end
    end
end

function value = read_center_part(box, previous, part_name)
% READ_CENTER_PART  The number typed in a centre box, or the previous one if it is not valid.
%   value = read_center_part(box, previous, part_name)
%
%   Reads the box's String. One finite decimal number, such as -0.74364388703715 or
%   1.5e-30, spaces around it allowed, is returned as the text typed, trimmed, so every
%   digit is kept, however many a deep zoom needs (CENTER_PARTS). Anything else (other
%   text, an empty box, Inf, NaN, a complex number) is refused: the box is reset to
%   previous, a warning with the identifier mandelbrot:invalid_center says what
%   was ignored, and previous is returned.
%
% Inputs
%   box        handle of the edit box that was typed in
%   previous   the stored part before this entry, decimal text, complex-plane units
%   part_name  'real' or 'imaginary', for the warning
% Output
%   value      the part to store, decimal text, char, complex-plane units

    typed = get(box, 'String');
    value = strtrim(char(typed));
    if ~is_center_part(value)
        value = previous;
        set(box, 'String', value);
        warning('mandelbrot:invalid_center', ...
            'Ignored "%s": the centre''s %s part must be a finite decimal number; kept %s.', ...
            typed, part_name, value);
    end
end

function valid = is_center_part(value)
% IS_CENTER_PART  True if value can be one part of the movie centre.
%   valid = is_center_part(value)
%
% Inputs
%   value  anything
% Output
%   valid  true if value is text holding one finite decimal number (CENTER_PARTS)

    valid = is_text(value);
    if valid
        try
            center_parts({char(value), '0'});
        catch
            valid = false;
        end
    end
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
% COLORMAP_NAMES  The colourmap menu's entries, as it shows them, which cmap_name must be one of.
%   names = colormap_names()
%
%   First the explorer's own palettes, multi-colour maps made for the fractal
%   (PALETTE_COLORMAP), then MATLAB's colormap functions. ESCAPE_COLORMAP takes each
%   name, lower-cased.
%
% Inputs
%   none
% Output
%   names  18-by-1 cell array of char

    names = [palette_colormap(); {'Jet'; 'HSV'; 'Hot'; 'Cool'; 'Spring'; 'Summer'; ...
        'Autumn'; 'Winter'; 'Gray'; 'Bone'; 'Copper'; 'Pink'; 'Lines'}];
end

function center = whole_set_center()
% WHOLE_SET_CENTER  The centre of the whole-set view: the center input's default.
%   center = whole_set_center()
%
%   The launch centre, and where the home button goes back to, with WHOLE_SET_WIDTH.
%
% Inputs
%   none
% Output
%   center  -0.840018751752590 + 0.224304941677271i, complex double
%
% See also MANDELBROT

    center = -0.840018751752590 + 0.224304941677271i;
end

function width = whole_set_width()
% WHOLE_SET_WIDTH  The width of the whole-set view: the width input's default, 5.
%   width = whole_set_width()
%
% Inputs
%   none
% Output
%   width  5, complex-plane units
%
% See also MANDELBROT

    width = 5;
end

function [label, tip] = gpu_checkbox_text()
% GPU_CHECKBOX_TEXT  The GPU checkbox's label and tooltip, naming the GPU if there is one.
%   [label, tip] = gpu_checkbox_text()
%
%   The checkbox's caption, 'GPU', says what it is, so its label names the device: with
%   a usable GPU (canUseGPU()), its short name (GPU_SHORT_NAME of gpuDevice().Name),
%   such as 'RTX 4080', and the tooltip gives the full name. Without one the label is
%   'None', with an empty tooltip, which MANDELBROT replaces with one saying why the
%   checkbox is disabled; if gpuDevice errors, it is 'Use', and the tooltip says what
%   ticking it does.
%
% Inputs
%   none
% Output
%   label  the checkbox's String, char
%   tip    its TooltipString, char

    label = 'None';
    tip = '';
    if ~canUseGPU()
        return
    end
    label = 'Use';
    tip = 'Compute on the GPU when ticked, on the CPU when cleared';
    try
        device = gpuDevice();
        name = char(device.Name);
        label = gpu_short_name(name);
        tip = sprintf('%s: compute on it when ticked, on the CPU when cleared', name);
    catch
        % keep the plain label: the checkbox works without the name
    end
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

function must_be_center(value)
% MUST_BE_CENTER  Error unless value can be the center input.
%   must_be_center(value)
%
%   A finite number, real or complex, or decimal text in any form CENTER_PARTS takes.
%   A validator for the arguments block of MANDELBROT, which prefixes its message
%   with the argument's name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier center_parts:invalid

    center_parts(value);
end

function must_be_colour_mode(value)
% MUST_BE_COLOUR_MODE  Error unless value can be the colour_mode input: smooth or layered.
%   must_be_colour_mode(value)
%
%   A validator for the arguments block of MANDELBROT, which prefixes its message
%   with the argument's name.
%
% Inputs
%   value  anything; 'smooth' or 'layered', char or a string scalar, in any case, to pass
% Output
%   none; errors with the identifier mandelbrot:invalid_colour_mode, which the
%   colour-mode menu also warns with when it refuses an entry

    if ~(is_text(value) && any(strcmpi(colour_modes(), value)))
        error('mandelbrot:invalid_colour_mode', ['Value must be ''smooth'', for ', ...
            'continuous colours, or ''layered'', for a band per escape step.']);
    end
end

function must_be_colormap_name(value)
% MUST_BE_COLORMAP_NAME  Error unless value names an entry of the colourmap menu, in any case.
%   must_be_colormap_name(value)
%
%   A validator for the arguments block of MANDELBROT, which prefixes its message
%   with the argument's name.
%
% Inputs
%   value  anything; char or a string scalar to pass
% Output
%   none; errors with the identifier mandelbrot:invalid_colormap, which the colormap
%   menu also warns with when it refuses an entry

    names = colormap_names();
    if ~(is_text(value) && any(strcmpi(names, value)))
        error('mandelbrot:invalid_colormap', ...
            'Value must be one of the colourmap menu''s names, in any case: %s.', ...
            strjoin(names, ', '));
    end
end

function must_be_computation_mode(value)
% MUST_BE_COMPUTATION_MODE  Error unless value is 'cpu' or 'gpu', in any case.
%   must_be_computation_mode(value)
%
%   A validator for the arguments block of MANDELBROT, which prefixes its message
%   with the argument's name. Whether a GPU is usable is not checked here: the GUI
%   warns and launches on the CPU if not.
%
% Inputs
%   value  anything; char or a string scalar to pass
% Output
%   none; errors with the identifier mandelbrot:invalid_computation_mode

    if ~(is_text(value) && any(strcmpi({'cpu', 'gpu'}, value)))
        error('mandelbrot:invalid_computation_mode', 'Value must be ''cpu'' or ''gpu''.');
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
%   A positive integer, or empty for GENERATE_FRAME's default. A validator for the
%   arguments block of MANDELBROT, which prefixes its message with the argument's
%   name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier mandelbrot:invalid_max_depth, which the
%   max-depth box, now gone, warned with when it refused an entry

    if ~((isnumeric(value) && isempty(value)) || is_positive_integer(value))
        error('mandelbrot:invalid_max_depth', ['Value must be a positive integer, ', ...
            'step index, or empty for the default.']);
    end
end

function must_be_movie_time(value)
% MUST_BE_MOVIE_TIME  Error unless value can be the movie_seconds input.
%   must_be_movie_time(value)
%
%   The movie-time box's rule: a finite number of seconds giving Make Movie at least 2
%   frames, or empty for automatic. A validator for the arguments block of
%   MANDELBROT, which prefixes its message with the argument's name.
%
% Inputs
%   value  anything
% Output
%   none; errors with the identifier mandelbrot:invalid_movie_time, which the
%   movie-time box also warns with when it refuses an entry

    rate = frames_per_second();
    if ~((isnumeric(value) && isempty(value)) || ...
            (is_positive_number(value) && round(value * rate) >= 2))
        error('mandelbrot:invalid_movie_time', ['Value must be a finite number of ', ...
            'seconds giving at least 2 frames at %d per second, %g or more, or empty ', ...
            'for automatic.'], rate, 1.5 / rate);
    end
end

function interactive = interactive_session()
% INTERACTIVE_SESSION  True if MATLAB runs for a person: not matlab -batch, and a display.
%   interactive = interactive_session()
%
%   The install_ffmpeg input's default, so a test run or a script run with -batch, or
%   a MATLAB with no display, never starts a download by itself.
%
% Inputs
%   none
% Output
%   interactive  logical scalar

    interactive = ~batchStartupOptionUsed && ~isequal(get(groot, 'ScreenSize'), [1, 1, 1, 1]);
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
