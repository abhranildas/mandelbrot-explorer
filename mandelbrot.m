function mandelbrot(options)
% MANDELBROT  Mandelbrot set explorer in a figure with a control panel.
%   mandelbrot
%   mandelbrot(name, value, ...)
%   mandelbrot(name = value, ...)
%
%   Sets the window's state, a new EXPLORER_STATE (below), from the inputs, each of
%   which defaults to the launch value it had before it was an input (O2.4), except
%   computation_mode, which defaults to the GPU whenever one is usable, builds a
%   hidden charcoal figure, the frame's axes filling it, resolution pixels in size, with
%   a dock of controls floating over its bottom (the layout is below), shows it
%   centred on the screen and, in 'explore' mode, draws the first frame, width wide at
%   center, with show_frame, which makes left and right clicks zoom in and out
%   (explore_click), a drag with the left button held pan the view, the pointer a
%   closed hand while it does (explore_press), and the zoom rectangle on the pointer
%   (explore_mouse_move), and the scroll wheel zooms about the pointer (scroll wheel,
%   below). Every
%   control starts at the input it sets. The figure's WindowStyle is set to 'normal' on
%   the figure itself, so that it keeps its size even when the root default WindowStyle
%   is 'docked'; the root defaults are left alone. Each call opens a window of its own,
%   with a state of its own, so two windows can be open at once, and neither a click
%   nor a setting in one changes the other.
%
%   A user needs no inputs: mandelbrot alone opens the whole set, and everything the
%   inputs set can be set, or reached, from the window's controls (the zoom menu, the
%   clicks, the scroll wheel and the home button take the place of the zoom_rect_frac,
%   center and width inputs). The inputs are kept for the tests and for scripts, and the
%   README no longer lists them. The name = value form needs R2021a or later; the name,
%   value form, and the arguments block that checks the inputs, R2019b or later.
%
%   The controls, and what their nested callbacks below do as written:
%     home               a flat button with a house icon (BUTTON_ICON, FLAT_BUTTON),
%                        tooltip 'Whole set'; go_home goes back to the whole set, the
%                        center and width inputs' defaults (WHOLE_SET_CENTER,
%                        WHOLE_SET_WIDTH), the centre a double even if it was decimal
%                        text, and redraws. It is bright and works in both modes, its
%                        icon the light grey of the other icons: in movie mode it first
%                        leaves movie mode, releasing the Zoom Movie button and putting
%                        the controls back exactly as releasing it does (set_app_mode),
%                        and then goes to the whole set. It was inactive in movie mode,
%                        its icon dimmed, and before that disabled, which draws a flat
%                        button as a grey square.
%     full screen        a flat button with an icon of two arrows pointing out to the
%                        corners, its tooltip saying what it does; toggle_full_screen puts
%                        the window in full screen (its WindowState 'fullscreen'), and the
%                        icon turns to two arrows pointing in from the corners, tooltip
%                        'Leave full screen (Esc)'
%                        (show_full_screen_button). The frame then fills the screen, the
%                        dock over its bottom, computed at that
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
%                        cmap, in 8 bits by IM2FRAME), without the dock, in the
%                        screenshot_folder input, by default the folder screenshots in
%                        the current folder when it is pressed, made if it does not
%                        exist. Each image is numbered one past the highest
%                        screenshot_NNN.png already there, screenshot_001.png in an
%                        empty folder, so none is ever overwritten, and its full path is
%                        printed.
%     Zoom Movie         a flat toggle button with a movie-camera icon, released at
%                        launch; set_app_mode switches app_mode, and shows the button
%                        pressed, white on the accent blue, or released, light grey on
%                        its dark tile (show_toggle_state). Pressed, it switches
%                        to movie mode: it shows Make Movie and the movie-time box with
%                        its 'Seconds' caption, both hidden in explore mode, just right
%                        of the button, hides the zoom menu and its caption, since a
%                        click does not zoom, lays the dock out again for the mode
%                        (Layout, below), gives Make Movie a tooltip that gives the
%                        movie's range (set_movie_controls), shows the automatic movie
%                        length in the movie-time box if movie_seconds is empty, and
%                        redraws the current frame, which leaves no zoom rectangle and
%                        no mouse-move callback, and a click does not zoom, though a
%                        drag still pans, so the movie can be aimed (SHOW_FRAME).
%                        Released again, or by the home button, it switches back to
%                        explore mode: it hides every control movie mode shows and shows
%                        the zoom menu again, lays the dock out as it was, so the
%                        controls are as they were at launch (B2.23), and redraws the
%                        current view, at the width and centre it had, so the zoom
%                        rectangle follows the pointer and clicks zoom again from where
%                        they left off (B2.15); Make Movie does not change the view
%                        (B2.28). Either way the frame on screen is redrawn from
%                        depth_map, as the colourmap menu does, without computing it
%                        again (S3.6). It replaced a pair of Explore / Movie radio
%                        buttons. Movie mode also showed two centre boxes, the movie's
%                        centre in full, which could be typed in; they went, with the
%                        position boxes of explore mode (below), since the view's centre
%                        says where the movie goes.
%     Make Movie         make_movie_callback renders a movie zooming in on the view's
%                        centre, center, to every digit a deep view's centre has
%                        (CENTER_PARTS), from the whole set to the view: its first frame
%                        is movie_start_width wide, 5, the whole set, or the launch width
%                        if that is wider, and its last is as wide as the view, so it
%                        zooms 10^z times, z = log10(movie_start_width / width) decades,
%                        over the movie time below, however small the zoom. The view,
%                        center and width, is read when Make Movie is pressed. It leaves
%                        center, width and the frame on screen as they were, so the
%                        view is unchanged (B2.28): round(seconds * 30) frames, each one after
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
%                        view no narrower than movie_start_width, such as the whole set,
%                        gives no zoom: Make Movie then shows a note over the frame,
%                        'Zoom in first: the movie zooms from the whole set to the
%                        current view', in the launch hint's look, for 4 s
%                        (show_note), prints that no movie was written, and neither
%                        asks where to save nor renders anything; it warned
%                        (mandelbrot:no_zoom) before.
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
%     position boxes     gone: two boxes under a 'Position' caption, the real and the
%                        imaginary part, showed the coordinate under the pointer, or the
%                        view's centre with the pointer off the frame, and went where a
%                        coordinate typed in them said; with them went the pause of the
%                        readout while one was typed in, FORMAT_COORDINATE, which wrote
%                        it, and the state's location, the coordinate under the pointer.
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
%                        (FRAME_VALUES), and redraws the current frame; it has no
%                        caption of its own, beside the colourmap menu under its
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
%                        The figure is laid out as at launch (below): the frame filling
%                        it, the dock laid out again for the frame's width, so the
%                        figure is the frame, the dock wrapping onto more lines for a
%                        narrow one, and a frame narrower than the dock's widest item is
%                        centred across a figure as wide as that item, on the panel's
%                        charcoal, so every control stays on the figure. A
%                        frame the screen cannot hold, such as 1920x1080 on a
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
%     colourmap menu     captioned 'Colours'; set_color_map sets the escapes' colormap,
%                        the state's cmap_name
%                        (below), to the chosen entry, lower-cased, and redraws the
%                        frame on screen from depth_map without recomputing it. Every
%                        draw then colours the escapes with ESCAPE_COLORMAP(cmap_name,
%                        n), n from COLOUR_SCALE of the frame drawn, and Make Movie
%                        colours each movie frame the same way, from its own
%                        COLOUR_SCALE. The interior stays black whatever the map: gray
%                        and copper, which start at black, lose that first row, and no
%                        offered map has a black row anywhere else. The cmap_name input
%                        is selected at launch: by default Ember. Its entries are the
%                        explorer's own multi-colour palettes first, Lagoon, Ember,
%                        Aurora, Opal (which cycles three times) and Frost
%                        (PALETTE_COLORMAP), then MATLAB's Jet, HSV, Spring, Gray and
%                        Copper (COLORMAP_NAMES).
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
%                        just right of Make Movie, its caption 'Seconds' left of it (it
%                        had a 'Seconds:' label to its left, then a small 's' label to
%                        its right, under Make Movie, then the caption above it). Empty, the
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
%                        It has no caption: its label says what it does, 'Use GPU',
%                        with a usable GPU's short name after it in brackets
%                        (GPU_SHORT_NAME of gpuDevice().Name, read once at launch),
%                        such as 'Use GPU (RTX 4080)', its full name in the tooltip;
%                        without one, or if gpuDevice errors, just 'Use GPU'
%                        (GPU_CHECKBOX_TEXT). A name too long for 170 pixels is cut
%                        short with an ellipsis inside the brackets.
%     scale bar          not a control: a light line with a tick at each end, in a small
%                        axes of its own at the right end of the dock, with the distance
%                        it stands for above it, 1, 2 or 5 times a power of ten, such as
%                        0.2 or 5x10^-22 (in TeX, a multiplication sign and a
%                        superscript), the longest such distance whose bar on screen is
%                        no longer than 100 pixels, so it is 40 to 100 long
%                        (SCALE_BAR_LENGTH). It measures the frame as shown, so a frame
%                        scaled down to fit the screen has a shorter screen pixel's worth
%                        of plane. SHOW_FRAME redraws it on every draw (SHOW_SCALE_BAR),
%                        so it follows clicks, the home button, the scroll wheel, a
%                        resolution change and a switch of mode, at any depth, down to a width of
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
%                        and drawn with the zoom rectangle at the pointer. A
%                        notch off the frame, or in movie mode, where a click does not
%                        zoom either, does nothing.
%     launch hint        not a control: at launch, 'Scroll down or left-click to zoom in,
%                        scroll up or right-click to zoom out, drag to pan', white on a
%                        semi-transparent charcoal box, over the frame near its top,
%                        centred, on three lines, broken after each comma, on a frame
%                        too narrow for one (show_launch_hint). It is not a dialog and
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
%   refused: the setting keeps its previous value, the box is reset to show it, and a
%   warning says what was ignored, with the identifier mandelbrot:invalid_color_levels or
%   :invalid_movie_time. The colourmap menu likewise refuses an entry outside its list
%   (mandelbrot:invalid_colormap), which only code can make.
%
%   Each control that recomputes the frame (the home button, the colour-mode menu, the
%   resolution menu, the colour-levels box and the GPU checkbox), a click (EXPLORE_CLICK)
%   and the scroll wheel, computes the new frame before it writes anything to the state.
%   If the compute fails or is stopped with Ctrl+C, every setting keeps its previous
%   value, the window keeps its size, depth_map and the frame on screen stay as they were,
%   and the control is set back to show the state's setting, so what the window shows is
%   always the frame of its state's view, and the next click, switch of mode or Make Movie
%   reads that view (B2.39).
%
%   Layout and look, in figure pixels (B2.27). The frame fills the window, resolution
%   pixels, one screen pixel per frame pixel, and the controls float over its bottom on
%   a dock (or sit below it, where the dock would cover more than a third of its
%   height, as on a narrow frame where the dock wraps onto three or four lines,
%   352x240 or a frame resized by hand to 320x180, DOCK_BELOW): a plate of the panel's charcoal, 78% opaque, so the frame shows through it,
%   its top corners rounded and its bottom ones square, sitting on the window's bottom
%   edge, centred across it, as wide as its controls need with 8 pixels of padding each
%   side, so it is narrower than a wide window (at 1100x600 one line, about 1010 pixels
%   in movie mode and 920 in explore mode), and 36 pixels tall per line. The window is
%   as wide and as tall as the frame (with the dock below it, as tall as both), so there
%   is no bar beside or below it, unless the frame is narrower than the dock's widest
%   item with its padding, about 200 pixels, the movie controls, when the
%   window is that wide, the frame centred across it. uicontrols cannot be
%   transparent, so the plate is a patch in an axes of its own laid over the frame's
%   axes, and the captions are text in it; each control is a dark tile on the plate.
%   A click or a notch of the wheel on the plate, between its controls, does nothing
%   (POINT_OVER_DOCK): the dock is not the frame. lay_out_row places the dock's items
%   left to right, 6 pixels apart within a group and 17 between groups, with a thin
%   rule, 1 by 20 pixels, in the middle of the gap; a line holds the window's width
%   less 16 pixels of margin each side, and an item that would pass that starts a new
%   line, its whole group with it if the group fits there, so 858x480 takes two lines
%   and 480x360 three; on more than one line the scale bar goes to the right end of the
%   last. The dock is laid out for the current mode, so it grows with the movie controls,
%   while the frame never moves. The groups, left to right: the buttons, home, full
%   screen, screenshot and Zoom Movie, all four together at the left, and, in movie
%   mode, the movie controls just right of Zoom Movie, Make Movie and then the
%   movie-time box; the zoom menu, in explore mode; the colours, the colourmap menu,
%   the colour-mode menu and the colour-levels box; the computation, the resolution
%   menu and the GPU checkbox, as wide as its label needs, up to 170; and the scale
%   bar's axes, 104 by 30. The menus, boxes and checkbox are 24 pixels tall, from 6 up
%   in their line, and the four icon buttons 24 square, from 6 up, each a thin-stroke
%   icon (BUTTON_ICON). A box or menu has its caption left of it, 5 pixels from it,
%   level with its middle (ROW_CAPTION): 'Zoom x' (with a multiplication sign),
%   'Colours' on the colourmap menu, 'Levels', 'Resolution' and 'Seconds'; the
%   colour-mode menu, beside the colourmap menu, has none, and the GPU checkbox's label
%   says what it is. The captions were above the controls, on lines 50 pixels tall,
%   and the colourmap menu's was 'Colourmap', the colour-mode menu's 'Colours'. Each
%   menu is as wide as its widest entry with its arrow (MENU_WIDTH), and the
%   colour-levels box and the movie-time box 44 and 40 pixels.
%   The look (PANEL_THEME): the plate the panel's charcoal, #1b1b1f, which is the
%   figure's colour too; every control is in one font, Segoe UI 9 where the system has
%   it, else MATLAB's default (UI_FONT), at a normal weight, each caption in it in a
%   light grey; edit boxes, menus, the checkbox and the icon buttons are flat dark
%   tiles, #2a2a2f, with light text, menus keeping the system's own arrow; the buttons
%   are flat (FLAT_BUTTON), the pressed Zoom Movie button and Make Movie in an accent
%   blue. It replaced a panel below the frame, along the window's whole width, and
%   before that black with bold white labels, white boxes, grey menus, bevelled
%   buttons, a bordered Colours radio group and lines 56 pixels tall. The panel is
%   still made of classic uicontrols in a figure, not of App Designer components in a
%   uifigure: those would restyle more freely, but every control, its callbacks, the
%   layout, the tests and the frame's drawing are built on figure and uicontrol, and a
%   uifigure draws the frame's image more slowly. Classic uicontrols on Windows leave
%   some styling to the system: a button given a colour is drawn with a raised border,
%   which FLAT_BUTTON clips away, and a menu's arrow keeps its light box.
%   Every edit box, every menu and each of the buttons has a tooltip saying what it sets
%   or does (B2.34). Every button and box is at least as wide and as tall as its text's
%   Extent, a checkbox with 16 pixels more for its glyph, and each menu at least as
%   wide as its widest entry's Extent with 19 pixels more for its arrow (B2.32); and no
%   two visible controls or captions overlap, in either mode. Every position is fixed in
%   pixels, so the dock keeps its size whatever the frame's. An earlier version made the
%   controls scale with the window, by putting each in normalized units; they are now
%   fixed in pixels, and the window is sized to the frame, because the frame is shown
%   one screen pixel per frame pixel and each control is sized to its text, whose font
%   does not scale.
%
%   Resizing by hand. The window's edges and corners can be dragged (it was not
%   resizable, B2.37, while nothing laid it out again). Each step of a drag calls
%   window_resized, which restarts a 0.3 s timer; once the window has kept its size
%   that long, settle_window_size compares its inside with the size the layout last
%   gave it, so a size the code set is not taken for a drag, and fit_frame_to_window
%   makes the frame the window's inside, the dock over it (or its height less the
%   dock's, DOCK_BELOW), at least 320x180, and no bigger than the monitor's work area
%   holds. The view keeps its centre,
%   text and every digit at a deep view, and its width, across the frame, and is
%   computed at the new resolution first; only then are resolution and zoom_rect_size
%   written, the resolution menu set to the new size, the window laid out as by the
%   resolution menu, and the frame and scale bar drawn. Until then the old frame is
%   stretched with the window. A compute that fails leaves every setting as it was, puts
%   the window back to its frame's size and warns (mandelbrot:resize_failed). Movie
%   mode, the screenshot button and Make Movie all use the new resolution. Full screen
%   takes the same path: entering it resizes the window, and its frame is the whole
%   screen, the work area's taskbar not counting, laid out without moving the window,
%   which the window system holds.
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
%                     PALETTE_COLORMAP, then MATLAB's Jet, HSV, Spring, Gray and
%                     Copper); default 'ember'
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
%   and pass it to show_frame, explore_press and explore_mouse_move, which install the
%   mouse callbacks with it; no global variable is used (O2.2). At launch:
%   resolution        the input; the resolution menu and a resize by hand write it
%   center            the input, double or decimal text (above); clicks, the scroll
%                     wheel and the home button write it; read by Make Movie, as the
%                     centre it zooms in on, and never written by it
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
%   frame_axes        the axes the frame fills the window with
%   scale_bar         the scale bar's axes, at the right end of the dock
%   dock              the dock's axes, which POINT_OVER_DOCK reads
%   movie_seconds     the input; the movie-time box writes it, and Make Movie reads it,
%                     empty for automatic
%   movie_file        the input; Make Movie reads it, and asks where to save if it is
%                     empty
%   screenshot_folder the input; the screenshot button reads it
%
% See also EXPLORER_STATE, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          ESCAPE_COLORMAP, COLOUR_SCALE, MOVIE_WIDTHS, WRITE_MOVIE,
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
        options.cmap_name {must_be_colormap_name} = 'ember'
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
    frame_axes = axes(fig, 'Units', 'pixels');  % filling the window, under the dock
    state.frame_axes = frame_axes;  % where show_frame draws, and the clicks are read

    % The dock: the controls float over the bottom of the frame on a semi-transparent
    % charcoal plate on the window's bottom edge, its top corners rounded, so the frame shows through it. uicontrols cannot be
    % transparent, so the plate is a patch, FaceAlpha 0.78, in an axes of its own laid over
    % the frame axes (made after them, so drawn above them), as big as the dock, whose
    % data units are figure pixels; the captions are text in it, transparent too.
    % lay_out_row places and sizes it. It takes no click itself (HitTest off, PickableParts
    % none): EXPLORE_CLICK ignores a click over it (POINT_OVER_DOCK). Its handle is
    % hidden, and the frame's axes made current again, as for the scale bar's.
    dock_axes = axes(fig, 'Units', 'pixels', 'Position', [1, 1, 10, 10], ...
        'XLim', [1, 11], 'YLim', [1, 11], 'Visible', 'off', 'HitTest', 'off', ...
        'PickableParts', 'none', 'HandleVisibility', 'off', 'Tag', 'dock_axes');
    dock_plate = patch(dock_axes, NaN, NaN, theme.panel, 'FaceAlpha', 0.78, ...
        'EdgeColor', [1, 1, 1], 'EdgeAlpha', 0.12, 'HitTest', 'off', ...
        'PickableParts', 'none', 'Clipping', 'off', 'Tag', 'dock_plate');
    fig.CurrentAxes = frame_axes;
    state.dock = dock_axes;
    setappdata(fig, 'explorer_state', state);  % the window's state, kept with it

    % the settings the controls below set, from the inputs (see the header)
    state.cmap_name = lower(char(options.cmap_name));  % by default 'ember'
    state.max_search_depth = double(options.max_search_depth);  % empty: the default
    state.movie_seconds = double(options.movie_seconds);  % by default empty: automatic
    state.movie_start_width = max(5, initial_width);  % the movie's first frame: the set
    state.screenshot_folder = char(options.screenshot_folder);  % by default 'screenshots'
    state.movie_file = char(options.movie_file);  % by default '': Make Movie asks where (O2.7)

    % The control panel, in figure pixels (see the header for the layout and its look).
    % Every control is drawn in one font, Segoe UI 9 where the system has it (UI_FONT),
    % light text on a flat dark field (PANEL_THEME), set once as the figure's uicontrol
    % defaults: each control is a dark tile on the dock's translucent plate. Each control
    % is 24 pixels tall, from 6 up in its line of the dock, and each caption, grey text
    % on the plate, left of the control it names, level with its middle (ROW_CAPTION);
    % each is as wide as its text needs, measured here from its Extent (B2.27). Only
    % their sizes are set here: where each goes, across and on which line, is set by
    % lay_out_row, below.
    set(fig, 'DefaultUicontrolFontName', ui_font(), 'DefaultUicontrolFontSize', 9, ...
        'DefaultUicontrolBackgroundColor', theme.field, ...
        'DefaultUicontrolForegroundColor', theme.text);

    % The home, full-screen, screenshot and Zoom Movie buttons, 24 pixels square, each a
    % thin-stroke, anti-aliased icon, an 18-pixel glyph (BUTTON_ICON), on a flat button
    % (FLAT_BUTTON), which clips away the raised border a coloured button is drawn with,
    % so only the icon on its dark tile shows. The home button goes back to the
    % whole set (go_home), in either mode, leaving movie mode first. The Zoom Movie toggle
    % button switches to movie mode when pressed, and back to explore mode when released
    % (set_app_mode); show_toggle_state draws it white on a rounded plate of the accent
    % blue while pressed. The full-screen button puts the window in full screen and back
    % (toggle_full_screen), its icon two arrows pointing out to the corners, or in from
    % them while in full screen (show_full_screen_button).
    [~, home_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', ...
        'CData', button_icon('home', theme.icon, theme.field), ...
        'TooltipString', 'Whole set', 'Callback', @go_home);

    [full_screen_button, full_screen_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', 'Callback', @toggle_full_screen);
    show_full_screen_button()  % its icon and tooltip
    windowed_resolution = [];  % the frame's size before full screen, to go back to
    known_borders = [];  % the window's borders, [left bottom right top], pixels
    outer_is_stale = false;  % true once the window has left full screen (window_room)

    [~, camera_holder] = flat_button(fig, [24, 24], ...
        'Style', 'pushbutton', 'String', '', ...
        'CData', button_icon('camera', theme.icon, theme.field), ...
        'TooltipString', 'Save screenshot', 'Callback', @save_screenshot);

    [zoom_movie_button, zoom_movie_holder] = flat_button(fig, [24, 24], ...
        'Style', 'togglebutton', 'String', '', 'Value', 0, ...
        'TooltipString', 'Zoom movie', 'Callback', @set_app_mode);
    show_toggle_state(zoom_movie_button)

    % The movie controls (movie mode), laid out together just right of the Zoom Movie
    % button: Make Movie, a flat button in the accent blue, and the movie-time box right
    % of it, with the caption 'Seconds' left of the box, as every box has one; the box
    % also has a tooltip saying what it sets (B2.34). The box had a 'Seconds:' label to
    % its left, then a small 's' label to its right, then the caption above it.
    movie_time_label = row_caption(dock_axes, 'Seconds');
    movie_time_label.Visible = 'off';
    movie_time = uicontrol(fig, ...
        'Style', 'edit', 'Position', [1, 6, 40, 24], 'BackgroundColor', theme.field, ...
        'String', setting_string(state.movie_seconds), ...
        'TooltipString', sprintf(['The movie''s length in seconds, at %d frames per ', ...
        'second: %g s or more, for at least 2 frames; empty for automatic, 1 s per ', ...
        'decade of zoom, at least 2 s'], movie_frame_rate, 1.5 / movie_frame_rate), ...
        'Visible', 'off', 'Callback', @set_movie_time);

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
    % wide as its widest entry with the 19 pixels for the arrow (B2.32), such as '33.33';
    % its caption is 'Zoom x' (a multiplication sign, char(215)). It is shown in explore
    % mode only: in movie mode a click does not zoom.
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
    zoom_label = row_caption(dock_axes, ['Zoom ', char(215)]);
    zoom_menu.Position(3) = menu_width(zoom_menu);

    % the colourmap menu, as wide as its widest entry, with the 19 pixels for
    % the arrow (B2.32), captioned 'Colours': it chooses them
    cmap_list = colormap_names();  % the menu's entries, which cmap_name must be one of
    cmap_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'String', cmap_list, 'BackgroundColor', theme.field, ...
        'Value', find(strcmpi(cmap_list, state.cmap_name)), ...
        'Position', [1, 6, 94, 24], 'TooltipString', 'Colourmap of the escapes', ...
        'Callback', @set_color_map);
    cmap_menu.Position(3) = menu_width(cmap_menu);
    cmap_label = row_caption(dock_axes, 'Colours');

    % The colour-mode menu, Smooth or Layered (COLOUR_MODES), with no caption of its own:
    % it sits just right of the colourmap menu, under its 'Colours'. The entry of the
    % colour_mode input is selected at launch.
    colour_list = colour_modes();
    colour_mode_menu = uicontrol(fig, ...
        'Style', 'popupmenu', 'String', colour_list, 'BackgroundColor', theme.field, ...
        'Value', find(strcmpi(colour_list, state.colour_mode)), ...
        'Position', [1, 6, 60, 24], 'TooltipString', ['Smooth: continuous colours, ', ...
        'without contours. Layered: a band of one colour for each escape step. Both ', ...
        'on a log scale, log(depth + 1)'], 'Callback', @set_color_mode);
    colour_mode_menu.Position(3) = menu_width(colour_mode_menu);

    % the colour-levels box, 44 pixels wide
    levels_label = row_caption(dock_axes, 'Levels');
    levels_box = uicontrol(fig, ...
        'Style', 'edit', 'BackgroundColor', theme.field, ...
        'Position', [1, 6, 44, 24], ...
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
    resolution_label = row_caption(dock_axes, 'Resolution');

    % The GPU checkbox, with no caption: its label 'Use GPU', and a usable GPU's short
    % name (GPU_SHORT_NAME) after it in brackets, with its full name in the tooltip
    % (GPU_CHECKBOX_TEXT); as wide as its text with 18 pixels for the glyph, at most
    % 170, a name too long for that cut short with an ellipsis inside the brackets
    [gpu_label, gpu_tip, gpu_name] = gpu_checkbox_text();
    gpu_mode = uicontrol(fig, ...
        'Style', 'checkbox', 'Position', [1, 6, 60, 24], 'String', gpu_label, ...
        'Value', double(strcmp(state.computation_mode, 'gpu')), ...
        'TooltipString', gpu_tip, 'Visible', 'on', 'Callback', @set_gpu_mode);
    while gpu_mode.Extent(3) + 18 > 170 && numel(gpu_name) > 1
        gpu_name = strtrim(gpu_name(1:end - 1));
        gpu_mode.String = sprintf('Use GPU (%s%s)', gpu_name, char(8230));
    end
    gpu_mode.Position(3) = ceil(gpu_mode.Extent(3)) + 18;
    if ~canUseGPU()
        set(gpu_mode, 'Enable', 'off', ...
            'TooltipString', 'No usable GPU (canUseGPU() is false)');
    end

    % The scale bar (SHOW_SCALE_BAR), at the right end of the dock: a light line with a
    % tick at each end, up to 100 pixels long, and the distance it stands for written
    % above it, in an axes of its own, 104 by 30 pixels, whose data units are its pixels,
    % made after the dock's axes, so drawn above them. show_frame redraws it on every
    % draw. Its handle is hidden, and the frame's axes made current again, so the
    % frame's axes stay the figure's current axes.
    scale_axes = axes(fig, 'Units', 'pixels', 'Position', [1, 3, 104, 30], ...
        'XLim', [0, 104], 'YLim', [0, 30], 'Visible', 'off', ...
        'HitTest', 'off', 'PickableParts', 'none', 'HandleVisibility', 'off');
    line(scale_axes, NaN, NaN, 'Color', theme.text, 'LineWidth', 1, ...
        'Tag', 'scale_bar_line', 'HitTest', 'off');
    text(scale_axes, 52, 28, '', 'Color', theme.text, 'FontName', ui_font(), ...
        'FontSize', 8, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
        'Interpreter', 'tex', 'Tag', 'scale_bar_label', 'HitTest', 'off');
    fig.CurrentAxes = frame_axes;
    state.scale_bar = scale_axes;

    % The dock's thin rules, in PANEL_THEME's rule colour, 1 by 20 pixels: one between
    % each group of the dock and the next, which lay_out_row places, and hides at the
    % start of a line.
    rule = @(tag) uipanel(fig, 'Units', 'pixels', 'Position', [1, 8, 1, 20], ...
        'BorderType', 'none', 'BackgroundColor', theme.rule, 'Tag', tag);
    group_rules = [rule('panel_group_rule'), rule('panel_group_rule'), ...
        rule('panel_group_rule'), rule('panel_group_rule')];

    % The dock's items, left to right, each a group of controls laid out together: the
    % controls, each one's offset [across up] in pixels from the item's left edge and its
    % line's bottom (a caption's is its left end and middle), the modes each is shown
    % in, and the rule before the item if it starts a group (lay_out_row). Each caption
    % is left of its control, 5 pixels from it. The groups: the buttons, all four
    % together at the left (home, full screen, screenshot and Zoom Movie), with, in movie
    % mode, the movie controls just right of them, an item of their own, so the widest
    % item, and the narrowest window, stays small; the zoom menu, in explore mode; the
    % colours (colourmap, colour mode and colour levels); the computation (resolution and
    % GPU); and the scale bar, at the right end.
    both = {'explore', 'movie'};
    caption_room = @(label) label.UserData + 5;  % a caption and its gap, pixels
    time_across = make_movie_holder.Position(3) + 8;
    row_items = [ ...
        row_item([home_holder, full_screen_holder, camera_holder, zoom_movie_holder], ...
        [0, 6; 24 + 6, 6; 2 * (24 + 6), 6; 3 * (24 + 6), 6], both), ...
        row_item([make_movie_holder, movie_time_label, movie_time], [0, 6; ...
        time_across, 18; time_across + caption_room(movie_time_label), 6], {'movie'}), ...
        row_item([zoom_label, zoom_menu], [0, 18; caption_room(zoom_label), 6], ...
        {'explore'}, group_rules(1)), ...
        row_item([cmap_label, cmap_menu], [0, 18; caption_room(cmap_label), 6], both, ...
        group_rules(2)), ...
        row_item(colour_mode_menu, [0, 6], both), ...
        row_item([levels_label, levels_box], [0, 18; caption_room(levels_label), 6], ...
        both), ...
        row_item([resolution_label, resolution_menu], ...
        [0, 18; caption_room(resolution_label), 6], both, group_rules(3)), ...
        row_item(gpu_mode, [0, 6], both), ...
        row_item(scale_axes, [0, 3], both, group_rules(4))];
    layout_width = state.resolution(1);  % the frame width the dock was last laid out for

    % Escape leaves full screen (escape_full_screen) wherever the keyboard focus is but in
    % an edit box, where Escape abandons the typing: it is the figure's KeyPressFcn, for a
    % focus on the frame, and that of every control that is not an edit box or a caption,
    % for a focus on a button, menu or checkbox.
    keyed = findall(fig, 'Type', 'uicontrol', '-not', 'Style', 'edit', '-not', ...
        'Style', 'text');
    set([fig; keyed], 'KeyPressFcn', @escape_full_screen);

    % The figure is the frame, the dock floating over its bottom, or below it where the
    % dock would cover more than a third of it (DOCK_BELOW), as wide as the frame or, for
    % a frame narrower than the dock's widest item, as that item; the axes show the
    % frame centred across, one screen pixel per frame pixel (B2.27).
    row_extent = lay_out_row(state.resolution(1));
    below = dock_below(row_extent(2), state.resolution(2));
    fig.Position(3:4) = [row_extent(1), state.resolution(2) + below];
    laid_out_size = fig.Position(3:4);  % not a resize by hand (settle_window_size)
    frame_axes.Position = [floor((fig.Position(3) - state.resolution(1)) / 2) + 1, ...
        below + 1, state.resolution];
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

    % A launch resolution too big for the screen is fitted as a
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
    % zoom out, drag to pan' in white, in the panel's font, on a semi-transparent box of
    % the panel's charcoal, centred across the frame near its top, in the frame's own
    % axes, on one line, or on three, broken after each comma, if one line and its box
    % are wider than the frame, as at 600x400 and below. It is not a dialog: it takes no
    % click (HitTest off, PickableParts none), so a click on it zooms as anywhere on the
    % frame. It goes after 5 s (a single-shot timer) or on the first mouse press in the
    % window (a WindowMousePress listener) or notch of the scroll wheel over the frame
    % (scroll_wheel), whichever comes first, and with any redraw,
    % whose IMAGESC clears the axes. Being drawn over the frame, not in it, it is never
    % in a screenshot, drawn from depth_map, nor in a movie frame, computed afresh.
    function show_launch_hint()
        show_note({'Scroll down or left-click to zoom in,', ...
            'scroll up or right-click to zoom out,', 'drag to pan'}, 5, 'launch_hint')
    end

    % A note over the frame, in the launch hint's look (above), its text the parts of
    % lines joined by spaces on one line, or each part on a line of its own if one line
    % and its box are wider than the frame; it goes after seconds, on the next mouse press
    % in the window, with a notch of the wheel or with a redraw, as the launch hint does,
    % and replaces any note or hint still shown. Its patch and text are tagged tag.
    function show_note(lines, seconds, tag)
        hide_launch_hint()
        if ~isempty(hint_timer) && isvalid(hint_timer)
            delete(hint_timer)
        end
        shown = getpixelposition(frame_axes);
        per_pixel = state.resolution(1) / shown(3);  % frame pixels per screen pixel
        across = (state.resolution(1) + 1) / 2;
        box = patch(frame_axes, NaN(1, 4), NaN(1, 4), theme.panel, 'FaceAlpha', 0.75, ...
            'EdgeColor', 'none', 'HitTest', 'off', 'PickableParts', 'none', ...
            'Clipping', 'on', 'Tag', tag);
        words = text(frame_axes, across, 0.5 + 36 * per_pixel, strjoin(lines, ' '), ...
            'Color', 'white', ...
            'FontName', ui_font(), 'FontSize', 12, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', 'HitTest', 'off', 'PickableParts', 'none', ...
            'Clipping', 'on', 'Tag', tag);
        extent = words.Extent;  % data units, the frame's pixels
        pad = 10 * per_pixel;
        if extent(3) + 2 * pad > state.resolution(1)  % too wide for the frame
            words.String = lines;
            extent = words.Extent;
        end
        x = extent(1) + [-pad, extent(3) + pad];
        % centred on the text, which is centred on its Position: the axes run down,
        % so Extent's own bottom need not be the box's
        half = abs(extent(4)) / 2 + 0.6 * pad;
        % lines that would reach above the frame are moved down until they are 8 pixels
        % below its top
        lowest = 0.5 + 8 * per_pixel + half;
        if words.Position(2) < lowest
            words.Position(2) = lowest;
        end
        y = words.Position(2) + [-1, 1] * half;
        set(box, 'XData', x([1, 2, 2, 1]), 'YData', y([1, 1, 2, 2]));
        launch_hint = [box, words];
        hint_listener = addlistener(fig, 'WindowMousePress', @(~, ~) hide_launch_hint());
        hint_timer = timer('StartDelay', seconds, 'ExecutionMode', 'singleShot', ...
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
    % window's inside, the dock floating over it, or its height less the dock's where
    % the dock would cover more than a third of it (DOCK_BELOW), at least smallest_frame
    % and at most what the monitor's work area holds, at the view's centre and width;
    % the window is then laid out for it, as by the resolution menu, and the menu shows
    % the new size (show_frame_at). In full screen the frame takes the whole screen, the
    % taskbar not counting.
    function fit_frame_to_window(inside)
        hide_launch_hint()
        if is_full_screen()
            inside = round(inside);
        else
            inside = min(round(inside), window_room());
        end
        row = lay_out_row(max(smallest_frame(1), inside(1)), false);
        show_frame_at(max(smallest_frame, inside - [0, dock_below(row(2), inside(2))]))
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
    % settled the frame takes the screen, the dock over it, by the path a resize by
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

    % The full-screen button's icon and tooltip, for the window as it is: two arrows
    % pointing out to the corners, to enter full screen, or pointing in, to leave it.
    function show_full_screen_button()
        if is_full_screen()
            set(full_screen_button, 'CData', button_icon('exit_full_screen', ...
                theme.icon, theme.field), 'TooltipString', 'Leave full screen (Esc)');
        else
            set(full_screen_button, 'CData', button_icon('full_screen', theme.icon, ...
                theme.field), 'TooltipString', ['Full screen: the frame fills the ', ...
                'screen; Esc leaves it']);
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
    % once when it fires. A notch off the frame or over the dock (POINT_OVER_DOCK), or
    % in movie mode, where a click does not zoom either, counts for nothing, as do the
    % notches of a frame of another size.
    function scroll_wheel(~, event)
        if ~strcmp(state.app_mode, 'explore') || isempty(state.depth_map) || ...
                point_over_dock(state)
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
    % frame is computed, and drawn with the zoom rectangle at the pointer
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
            draw_with_settings(struct('center', {center}, 'width', width))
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

    % Show the movie controls (in_movie true), or hide them (false), leaving the controls
    % as they are at launch (B2.23). The movie-only controls are Make Movie, the
    % movie-time box and its 'Seconds' caption; the zoom menu and its caption are shown
    % only in explore mode. The row is then laid out again for the mode (lay_out_row), at
    % the same size. In movie mode Make Movie's tooltip gives the movie's range, and the
    % movie-time box the automatic length if movie_seconds is empty; back in explore
    % mode both are as at launch.
    function set_movie_controls(in_movie)
        movie_only = [make_movie_holder, make_movie_button, movie_time_label, movie_time];
        explore_only = [zoom_menu, zoom_label];
        if in_movie
            set(movie_only, 'Visible', 'on');
            set(explore_only, 'Visible', 'off');
            zoom_exponent = log10(state.movie_start_width / state.width);
            set(make_movie_button, 'TooltipString', sprintf(['%s. This view: from ', ...
                'width %g to %g, %.3g decades'], make_movie_tip, ...
                state.movie_start_width, state.width, zoom_exponent));
            show_movie_seconds()
        else
            set(movie_only, 'Visible', 'off');
            set(make_movie_button, 'TooltipString', make_movie_tip);
            set(movie_time, 'String', setting_string(state.movie_seconds));
            set(explore_only, 'Visible', 'on');
        end
        lay_out_row(layout_width);
    end

    % Make Movie button: render the zoom movie towards the movie centre and write it
    % where the save dialog or the movie_file input says, .mp4, or .avi without ffmpeg
    % (MOVIE_PROFILE), with a waitbar that can stop it (O2.7), and print the file's path.
    function make_movie_callback(~, ~)
        % the view's centre, every digit, as decimal text; the view is left alone (B2.28)
        movie_center = center_parts(state.center);
        % from the whole set down to the view's width, over the movie time
        zoom_exponent = log10(state.movie_start_width / state.width);
        if ~(zoom_exponent > 0)  % at the whole set: nothing to zoom, nothing asked
            show_note({'Zoom in first: the movie zooms from the whole set', ...
                'to the current view'}, 4, 'movie_note')
            fprintf('Make Movie: zoom in first; no movie written.\n');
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

    % Move the zoom rectangle, in explore mode, to the pointer at its current size
    % (EXPLORE_MOUSE_MOVE), as a mouse move would.
    function show_zoom_rect()
        if strcmp(state.app_mode, 'explore') && isscalar(state.zoom_rect) && ...
                isgraphics(state.zoom_rect)
            explore_mouse_move(state)
        end
    end

    % Home button: go back to the whole set, the default launch centre and width, the
    % centre as a double, written only once the frame is computed (B2.39). In movie
    % mode it first leaves it, as releasing the Zoom Movie button does (set_app_mode),
    % so the whole set is drawn in explore mode, with its zoom rectangle.
    function go_home(~, ~)
        if get(zoom_movie_button, 'Value')
            set(zoom_movie_button, 'Value', 0);
            set_app_mode(zoom_movie_button)
        end
        draw_with_settings(struct('center', whole_set_center(), 'width', ...
            whole_set_width()))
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
        show_zoom_rect()  % at its new size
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
    % accent blue while it is pressed, light grey on its dark tile while it is
    % released.
    function show_toggle_state(button)
        if get(button, 'Value')
            set(button, 'CData', button_icon('movie', [1, 1, 1], theme.field, theme.accent), ...
                'BackgroundColor', theme.accent, 'ForegroundColor', [1, 1, 1]);
        else
            set(button, 'CData', button_icon('movie', theme.icon, theme.field), ...
                'BackgroundColor', theme.field, 'ForegroundColor', theme.text);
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
    % the home button and the scroll wheel change the centre and the width together
    % (B2.39). Without show_control, nothing is called if the compute fails: the window
    % is as it was.
    function draw_with_settings(changes, show_control)
        if nargin < 2
            show_control = [];
        end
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
    % pixel per frame pixel, filling the figure's height, the dock over its bottom, and
    % centred across a figure at least as wide as the dock, as at launch (B2.27).
    % The window keeps its top-left corner where the screen allows, and is moved only as
    % far as it takes to lie wholly on the work area (SCREEN_WORK_AREA) of the monitor
    % that holds it, the one it overlaps most, so the dock along its bottom stays in
    % view and a window on a second monitor stays there (B3.10). If the work area cannot
    % hold the frame, it is shown scaled down to fit, its aspect ratio kept, and a
    % warning says so.
    % The axes are placed from the figure size asked for, never from a size read back
    % after the resize (B2.33). The first figure MATLAB shows in a session is sized with
    % assumed borders, and once the window system has drawn it, MATLAB keeps its outer
    % edge and reads its inside up to 8 by 5 pixels smaller for a moment before giving it
    % the size asked for again. A size read back then would leave the frame that much too
    % small, and warn that it does not fit.
    function fit_figure_to_frame()
        if is_full_screen()
            % the window is the screen: the frame filling it, centred, the dock over it
            window = getpixelposition(fig);
            laid_out_size = window(3:4);
            lay_out_row(window(3));
            frame_axes.Units = 'normalized';
            frame_axes.Position = [floor((window(3:4) - state.resolution) / 2), ...
                state.resolution] ./ [window(3:4), window(3:4)];
            return
        end

        [room, window, screen, border_low, border_high] = window_room();
        fig.Units = 'pixels';
        % the largest frame that fits inside the borders, the dock laid out for it, and
        % below it if it would cover too much of it (DOCK_BELOW), leaving less room
        fitted = @(dock_height) round(min([1, (room - [0, dock_height]) ./ ...
            state.resolution]) * state.resolution);
        shown = fitted(0);
        row = lay_out_row(shown(1));  % the figure's width, and the dock's height
        below = dock_below(row(2), shown(2));
        for pass = 1:3  % a frame scaled down to make room is narrower: lay it out again
            if below == 0 || isequal(fitted(below), shown)
                break
            end
            shown = fitted(below);
            row = lay_out_row(shown(1));
            below = dock_below(row(2), shown(2));
        end
        figure_size = [row(1), shown(2) + below];
        corner = [window(1), window(2) + window(4) - figure_size(2)];  % same top-left
        lowest = screen(1:2) + border_low;
        highest = screen(1:2) + screen(3:4) - border_high - figure_size;
        laid_out_size = figure_size;  % before the resize, which calls window_resized
        fig.Position = [max(min(corner, highest), lowest), figure_size];

        % centred across, above the dock if it is below, as fractions of the figure
        frame_axes.Units = 'normalized';
        frame_axes.Position = [floor((figure_size(1) - shown(1)) / 2), below, shown] ...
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

    % True if the window as laid out at launch, its frame and borders, fits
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

    % Lay the dock out for a frame frame_width pixels wide on screen, and return [width
    % height], the figure's width and the dock's height in the mode whose dock is
    % taller, in pixels (B2.27). The figure is as wide as the
    % frame, or as the dock's widest item with its padding if that is wider.
    % The items go left to right, in the order of row_items, each showing the controls
    % of the mode (the movie controls in movie mode, the zoom menu in explore mode): 6
    % pixels apart within a group, and 17 apart between one group and the next, with
    % the group's rule in the middle of those 17. A line holds at most the figure's
    % width less the dock's margins, 8 pixels each side, and its padding, 8 more (or,
    % on a figure too narrow for that to hold the widest item, less the padding only);
    % an item that would pass that starts a new line below, its whole group with it if
    % the group then fits on that line, and a rule at the start of a line is hidden. On
    % a dock of several lines the scale bar goes to the right end of the last, and if it
    % would be alone there, the group before it goes down with it, where both fit
    % (FLOW_ITEMS). The dock is as wide as its widest line with its padding, centred
    % across the figure, sitting on its bottom edge, its lines 36 pixels tall: a
    % semi-transparent plate (dock_plate), its top corners rounded, whose axes, dock_axes, are set to
    % its box, their data units figure pixels, so the captions in them sit by their
    % controls. It is laid out for the current mode, so it grows with the movie
    % controls; a control hidden in the current mode is placed where the other mode
    % shows it. The frame width is kept in layout_width for a switch of mode. With
    % apply false, nothing is placed or kept: only the extent is returned.
    function extent = lay_out_row(frame_width, apply)
        if nargin < 2 || apply
            layout_width = frame_width;
        end
        margin = 8;  % the dock's distance from the window's sides
        pad = 8;  % the dock's padding, either side
        gap = 6;
        group_gap = 17;
        line_height = 36;
        modes = {'explore', 'movie'};
        n_items = numel(row_items);
        widths = zeros(n_items, 2);  % each item's width in each mode, 0 if not shown
        for m = 1:2
            widths(:, m) = arrayfun(@(item) item_width(item, modes{m}), row_items);
        end
        % the figure, as wide as the frame or as the widest item with the dock's padding;
        % a line, as wide as the figure less the dock's margins and padding, or, if
        % that cannot hold the widest item, less the padding only
        figure_width = max([frame_width, max(widths(:)) + 2 * pad]);
        room = max(figure_width - 2 * (margin + pad), max(widths(:)));
        % for each mode, each item's [left line first], left from the dock's padding,
        % first true if it starts its line; NaN if not shown
        places = cell(1, 2);
        lines = [1, 1];
        content = [0, 0];  % each mode's widest line
        starts = arrayfun(@(item) ~isempty(item.rule), row_items);
        for m = 1:2
            [place, lines(m)] = flow_items(widths(:, m), starts, room, gap, group_gap, []);
            % the scale bar, last, alone on the last line: the group before it goes down
            % with it, if both fit there, so neither line is left nearly empty
            group = find(starts(1:end - 1) & widths(1:end - 1, m)' > 0, 1, 'last');
            if lines(m) > 1 && place(n_items, 3) && ~isempty(group) && ~place(group, 3)
                [balanced, n_lines] = flow_items(widths(:, m), starts, room, gap, ...
                    group_gap, group);
                if n_lines == lines(m)
                    place = balanced;
                end
            end
            content(m) = max(place(:, 1) + widths(:, m), [], 'omitnan');
            % the scale bar, last, at the dock's right end on a dock of several lines
            if lines(m) > 1 && ~isnan(place(n_items, 1))
                place(n_items, 1) = content(m) - widths(n_items, m);
            end
            places{m} = place;
        end
        % each mode's dock, [left bottom width height], in figure pixels
        docks = zeros(2, 4);
        for m = 1:2
            dock_width = content(m) + 2 * pad;
            docks(m, :) = [floor((figure_width - dock_width) / 2) + 1, 1, ...
                dock_width, lines(m) * line_height];
        end
        current = 1 + strcmp(state.app_mode, 'movie');
        % the taller mode's dock, so whether it goes below the frame is the same in both
        extent = [figure_width, max(docks(:, 4))];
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
                bottom = docks(m, 2) + (lines(m) - places{m}(k, 2)) * line_height;
                item.controls(c).Position(1:2) = [docks(m, 1) + pad + places{m}(k, 1), ...
                    bottom] + item.offsets(c, :);
            end
            if ~isempty(item.rule)
                place = places{current}(k, :);
                dock = docks(current, :);
                shown = ~isnan(place(1)) && ~place(3);
                if shown
                    item.rule.Position = [dock(1) + pad + place(1) - ceil(group_gap / 2), ...
                        dock(2) + (lines(current) - place(2)) * line_height + 8, 1, 20];
                else  % hidden, at the dock's left end
                    item.rule.Position = [dock(1), dock(2) + 8, 1, 20];
                end
                item.rule.Visible = on_off{1 + shown};
            end
        end
        dock = docks(current, :);
        set(dock_axes, 'Position', dock, 'XLim', dock(1) + [0, dock(3)], ...
            'YLim', dock(2) + [0, dock(4)]);
        [x, y] = rounded_outline(dock, 10);
        set(dock_plate, 'XData', x, 'YData', y);
    end
end

function [place, n_lines] = flow_items(widths, starts, room, gap, group_gap, breaks)
% FLOW_ITEMS  Place the dock's items left to right on lines at most room pixels wide.
%   [place, n_lines] = flow_items(widths, starts, room, gap, group_gap, breaks)
%
%   Items gap pixels apart, group_gap where an item starts a group; an item that would
%   pass room starts a new line, its whole group with it if the group was not already
%   first on its line and fits on one, so a group stays together; an item in breaks
%   starts a new line whatever the room. An item 0 wide is not shown, and not placed.
%
% Inputs
%   widths     n-by-1, each item's width in pixels, 0 if not shown
%   starts     1-by-n logical, true for an item that starts a group
%   room       the widest a line may be, pixels
%   gap        pixels between items of a group
%   group_gap  pixels between groups
%   breaks     indices of items that must start a line, or empty
% Outputs
%   place      n-by-3 [left line first]: left from the line's start, pixels, its line,
%              from 1, and first true if it starts its line; NaN rows for items not
%              shown
%   n_lines    the number of lines
%
% See also MANDELBROT

    n_items = numel(widths);
    place = nan(n_items, 3);
    shown = find(widths > 0)';
    n_lines = 1;
    next = 0;  % the line's width so far
    group_first = 1;  % the index in shown of the current group's first item
    i = 1;
    while i <= numel(shown)
        k = shown(i);
        if starts(k)
            group_first = i;
        end
        left = 0;
        first = true;
        if next > 0  % not the first on its line
            left = next + gap + (group_gap - gap) * starts(k);
            first = false;
            if ismember(k, breaks)
                n_lines = n_lines + 1;
                left = 0;
                first = true;
            elseif left + widths(k) > room
                group = shown(group_first:i);
                span = sum(widths(group)) + gap * (numel(group) - 1);
                if group_first < i && ~place(shown(group_first), 3) && span <= room
                    n_lines = n_lines + 1;
                    next = 0;
                    i = group_first;
                    continue
                end
                n_lines = n_lines + 1;
                left = 0;
                first = true;
            end
        end
        place(k, :) = [left, n_lines, first];
        next = left + widths(k);
        i = i + 1;
    end
end

function below = dock_below(dock_height, frame_height)
% DOCK_BELOW  How far below the frame the dock goes: 0, floating over it, unless it
%   would cover more than a third of the frame's height, as on a narrow frame where it
%   wraps onto several lines, when it goes below it, its whole height.
%   below = dock_below(dock_height, frame_height)
%
% Inputs
%   dock_height   the dock's height, pixels (MANDELBROT's lay_out_row)
%   frame_height  the frame's height on screen, pixels
% Output
%   below         pixels the window has below the frame: 0 or dock_height
%
% See also MANDELBROT

    below = dock_height * (dock_height > frame_height / 3);
end

function width = item_width(item, mode)
% ITEM_WIDTH  How wide a row item is in a mode: the right edge of its rightmost control shown.
%   width = item_width(item, mode)
%
%   A caption, text in the dock's axes (ROW_CAPTION), is as wide as its UserData says.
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
            control = item.controls(c);
            if isa(control, 'matlab.graphics.primitive.Text')
                across = control.UserData;
            else
                across = control.Position(3);
            end
            width = max(width, item.offsets(c, 1) + across);
        end
    end
end

function item = row_item(controls, offsets, modes, rule)
% ROW_ITEM  One item of the dock: controls MANDELBROT's lay_out_row places together.
%   item = row_item(controls, offsets, modes)
%   item = row_item(controls, offsets, modes, rule)
%
% Inputs
%   controls  1-by-n graphics handles, uicontrols, uipanels holding a flat button
%             (FLAT_BUTTON) or an axes, each in pixels, its width and height already set,
%             or captions (ROW_CAPTION), text in the dock's axes
%   offsets   n-by-2 [across up], pixels: each control's lower-left corner from the
%             item's left edge and its line's bottom, or a caption's left end and middle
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

function label = row_caption(dock_axes, words)
% ROW_CAPTION  A caption of the dock: grey text on its plate, left of the control it names.
%   label = row_caption(dock_axes, words)
%
%   Text in the dock's axes, so the plate shows through around it, as no uicontrol's
%   background can: in the panel's font at 9 points, in PANEL_THEME's caption grey,
%   its Position its left end and middle, in figure pixels, the dock axes' data units;
%   MANDELBROT's lay_out_row places it, level with the middle of the control it names,
%   left of it. Its UserData is its width in pixels, its text's Extent rounded up,
%   measured here, while the axes' data units are pixels (B2.32). It takes no click.
%
% Inputs
%   dock_axes  the dock's axes, whose data units are figure pixels
%   words      the caption, char
% Output
%   label      handle of the text
%
% See also MANDELBROT, PANEL_THEME

    theme = panel_theme();
    label = text(dock_axes, 1, 1, words, 'Color', theme.caption, 'FontName', ui_font(), ...
        'FontSize', 9, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', ...
        'Margin', 1, 'Clipping', 'off', 'HitTest', 'off', 'PickableParts', 'none', ...
        'Tag', 'row_caption');
    label.UserData = ceil(label.Extent(3));
end

function [x, y] = rounded_outline(box, radius)
% ROUNDED_OUTLINE  A rectangle's outline, its top corners rounded, as patch vertices.
%   [x, y] = rounded_outline(box, radius)
%
%   The dock's plate: its top corners rounded, its bottom ones square, as it sits on
%   the window's bottom edge.
%
% Inputs
%   box     [left bottom width height], in the units of the axes it is drawn in
%   radius  the top corners' radius, in those units, at most half the shorter side
% Outputs
%   x, y    1-by-n vertices, anticlockwise from the right edge's top
%
% See also MANDELBROT

    radius = min(radius, min(box(3:4)) / 2);
    arc = linspace(0, pi / 2, 9);
    left = box(1) + radius;
    right = box(1) + box(3) - radius;
    top = box(2) + box(4) - radius;
    x = [right + radius * cos(arc), left + radius * cos(arc + pi / 2), box(1), ...
        box(1) + box(3)];
    y = [top + radius * sin(arc), top + radius * sin(arc + pi / 2), box(2), box(2)];
end

function [button, holder] = flat_button(fig, holder_size, varargin)
% FLAT_BUTTON  A push or toggle button drawn flat, its border clipped away by a holder.
%   [button, holder] = flat_button(fig, holder_size, name, value, ...)
%
%   A button given a BackgroundColor is drawn in that colour, but with a raised border
%   2 pixels wide, light on a dark background, which looks dated. So the button is put
%   in a holder, a borderless uipanel of the field colour, and made 2 pixels bigger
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
        'BorderType', 'none', 'BackgroundColor', theme.field);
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
%   show_control  function handle, no inputs: sets the control from the state; or
%                 empty, for none to set
% Output
%   none

    for name = fieldnames(changes)'
        if ~isequal(state.(name{1}), changes.(name{1}))
            if ~isempty(show_control)
                show_control()
            end
            return
        end
    end
end

function [value, accepted] = read_setting(box, previous, is_valid, allow_empty, ...
    warning_id, rule)
% READ_SETTING  The number typed in a settings box, or the previous one if it is not valid.
%   [value, accepted] = read_setting(box, previous, is_valid, allow_empty, warning_id, rule)
%
%   Reads the box's String with str2double. A number that is_valid accepts is returned as
%   it is; so is an empty box, as [], if allow_empty. Anything else is refused: the box is
%   reset to previous, written by SETTING_STRING, a warning with the identifier warning_id
%   says what was ignored and why, and previous is returned.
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
%   names  10-by-1 cell array of char

    names = [palette_colormap(); {'Jet'; 'HSV'; 'Spring'; 'Gray'; 'Copper'}];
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

function [label, tip, name] = gpu_checkbox_text()
% GPU_CHECKBOX_TEXT  The GPU checkbox's label and tooltip, naming the GPU if there is one.
%   [label, tip, name] = gpu_checkbox_text()
%
%   The label says what the checkbox does, 'Use GPU', and with a usable GPU
%   (canUseGPU()) its short name follows in brackets (GPU_SHORT_NAME of
%   gpuDevice().Name), such as 'Use GPU (RTX 4080)', the tooltip giving the full name.
%   Without one the tooltip is empty, which MANDELBROT replaces with one saying why the
%   checkbox is disabled; if gpuDevice errors, the label is plain 'Use GPU' and the
%   tooltip says what ticking it does.
%
% Inputs
%   none
% Outputs
%   label  the checkbox's String, char
%   tip    its TooltipString, char
%   name   the short name in the label's brackets, char, '' if there is none

    label = 'Use GPU';
    tip = '';
    name = '';
    if ~canUseGPU()
        return
    end
    tip = 'Compute on the GPU when ticked, on the CPU when cleared';
    try
        device = gpuDevice();
        full_name = char(device.Name);
        name = gpu_short_name(full_name);
        label = sprintf('Use GPU (%s)', name);
        tip = sprintf('%s: compute on it when ticked, on the CPU when cleared', full_name);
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
