function mandelbrot_gui
% MANDELBROT_GUI  Mandelbrot set explorer in a figure with a control panel.
%   mandelbrot_gui
%
%   Sets the parameters at the top of the function as globals, builds a hidden black
%   figure resolution pixels in size whose axes fill it, adds a row of controls along its
%   bottom edge, shows it centred on the screen and, in 'explore' mode, draws the first
%   frame at initial_width with show_frame, which makes left and right clicks zoom in and
%   out (explore_click) and keeps the centre readout current (explore_mouse_move). The
%   figure's WindowStyle is set to 'normal' on the figure itself, so that it keeps its
%   size even when the root default WindowStyle is 'docked'; the root defaults are left
%   alone.
%
%   The controls, and what their nested callbacks below do as written:
%     Explore / Movie    set_app_mode switches app_mode. Explore turns the two centre
%                        boxes back into readouts, hides every control Movie shows, so
%                        the controls are as they were at launch (B2.23), and redraws
%                        the current view, at the width and centre it had, so the zoom
%                        rectangle follows the pointer and clicks zoom again from where
%                        they left off (B2.15); if GO! was pressed, that centre is the
%                        movie's. Movie turns them into edit boxes, sets x_center and
%                        y_center to the current centre and shows them in full in the
%                        boxes, swaps the 'Position:' label for 'Set Center:', shows GO!,
%                        the '10^' label and the zoom-level and movie-time boxes, all
%                        hidden in explore mode (set_movie_controls), and redraws the
%                        current frame, which leaves no zoom rectangle and no mouse
%                        callback, so a click does not zoom (SHOW_FRAME). A number typed
%                        in a box and entered is stored in x_center or y_center by
%                        enter_x_callback or enter_y_callback if it is a finite real
%                        number; anything else is refused with a warning
%                        (mandelbrot_gui:invalid_center), and the box goes back to the
%                        stored value.
%     GO!                go_button_callback renders a movie zooming in on
%                        complex(x_center, y_center) (a part that is empty or not a
%                        finite real number is taken from center), from the view's width
%                        down by the zoom-level and over the movie-time settings below:
%                        round(movie_seconds * 30) frames, the first width wide, each one
%                        after it the same fraction of the one before, the last
%                        10^zoom_exponent times narrower than the first (MOVIE_WIDTHS).
%                        It renders them in a parfor loop and writes them to movie.mp4
%                        in the current folder at 30 frames per second. Without the
%                        Parallel Computing Toolbox the parfor loop still runs, one frame
%                        after another in the client.
%     Colours            set_color_mode sets log_colour from the selected button, 1 (log
%                        scale) for bright and 0 for smooth, and redraws the current
%                        frame. The two buttons sit side by side in the top half of the
%                        group, clear of the controls drawn over its bottom half.
%     resolution menu    set_resolution sets resolution, [width height] in pixels, to the
%                        chosen entry, shown as WxH: 1920x1080, 1280x720, 1100x600 (the
%                        launch resolution, selected at launch), 858x480, 480x360 or
%                        352x240. It sets zoom_rect_size to match, resizes the figure so
%                        that the frame is shown one screen pixel per frame pixel, and
%                        redraws the view at the same centre and width, the frame's extent
%                        across; its extent down follows the new aspect ratio. The window
%                        keeps its top-left corner, and is moved only as far as it takes to
%                        lie on the screen clear of the taskbar.
%                        The two button groups keep their pixel size from then on, as the
%                        other controls do. A frame narrower than the control row (1089
%                        pixels as laid out) is centred in a figure that wide, on black,
%                        so every control stays on the figure. A frame the screen cannot
%                        hold, such as 1920x1080 on a 1920x1080 screen, is still computed
%                        at full size, which GO! renders the movie at, but is shown scaled
%                        down to fit, its aspect ratio kept, with the warning
%                        mandelbrot_gui:frame_exceeds_screen. An entry outside the list,
%                        which only code can make, is refused with the warning
%                        mandelbrot_gui:invalid_resolution.
%     colormap menu      set_color_map sets the escapes' colormap, the figure's 'cmap_name'
%                        (below), to the chosen entry, lower-cased, and redraws the frame on
%                        screen from depth_map without recomputing it. Every draw then
%                        colours the escapes with ESCAPE_COLORMAP(cmap_name, n), n from
%                        COLOUR_SCALE, and the movie with the cmap that draw installs. The
%                        interior stays black whatever the map: gray and copper, which
%                        start at black, lose that first row, and no offered map has a
%                        black row anywhere else. Hot, the colouring before the menu
%                        worked, is selected at launch.
%     colour levels      enter_color_levels sets depth_levels, how many steps past the
%                        frame's shallowest escape to keep iterating, to the number typed,
%                        a positive integer, and redraws the current view.
%     max depth          enter_max_depth sets the figure's 'max_search_depth', the hard cap
%                        on the search for the frame's shallowest escape (GENERATE_FRAME),
%                        to the number typed, a positive integer, or to empty, which means
%                        GENERATE_FRAME's default, and redraws the current view. Every
%                        draw, click and movie frame passes it to GENERATE_FRAME. The box
%                        starts empty, at the default.
%     zoom level, movie time (movie mode)
%                        set_zoom_level and set_movie_time store the number typed, a
%                        positive number, in the figure's 'zoom_exponent' (the movie's
%                        whole zoom, a power of ten: the box follows the label '10^') and
%                        'movie_seconds' (its length, seconds), which GO! reads. They
%                        start at 0.5 and 2: 60 frames, each about 0.981 times the width
%                        of the one before, a zoom of about a quarter of a decade a
%                        second. A movie time must give GO! at least 2 frames, so it must
%                        be 0.05 s or more. Each frame costs about as much as a redraw,
%                        and GO! holds every frame in memory until it writes the movie,
%                        so a long movie is slow and can run out of memory (B2.29).
%     GPU checkbox       set_gpu_mode sets computation_mode to 'gpu' when ticked and to
%                        'cpu' when cleared, and redraws the current view if the mode
%                        changed. Both modes draw the same frame. Ticked while canUseGPU()
%                        is false, it clears itself, warns (mandelbrot_gui:no_gpu) and
%                        stays on the CPU. When there is no usable GPU at launch the
%                        checkbox is disabled, greyed out, with a tooltip saying why.
%
%   A number typed in the colour-levels, max-depth, zoom-level or movie-time box that
%   breaks the box's rule is refused, as a bad movie centre is: the setting keeps its
%   previous value, the box is reset to show it, and a warning says what was ignored,
%   with the identifier mandelbrot_gui:invalid_color_levels, :invalid_max_depth,
%   :invalid_zoom_level or :invalid_movie_time. The colormap menu likewise refuses an
%   entry outside its list (mandelbrot_gui:invalid_colormap), which only code can make.
%
% Inputs
%   none
% Output
%   none; the explorer runs in a new figure, and GO! writes movie.mp4
% Globals
%   resolution        written: frame size [width height], pixels, [1100 600] at start; the
%                     resolution menu writes it
%   center            written: frame centre, complex-plane units; GO! sets the movie centre
%   location          written: equal to center at start; read on switching to explore mode,
%                     for the real-part readout
%   width             written: frame width, complex-plane units, initial_width at start;
%                     kept on a switch of mode; read by GO!, as the movie's first width
%   depth_levels      written: how far past the shallowest escape to keep iterating,
%                     iterations, 50 at start; the colour-levels box writes it
%   cmap              written: hot(depth_levels), n-by-3 RGB, the escapes' colormap
%                     (the interior is drawn black); show_frame replaces it on every draw
%   depth_map         read by the colormap menu: the frame on screen, which show_frame
%                     stores
%   log_colour        written: logical; if true, depths are coloured on a log scale
%   computation_mode  written: 'cpu' or 'gpu', 'cpu' at start; the GPU checkbox writes it
%   zoom_rect_frac    written: zoom rectangle as a fraction of the frame, also the zoom
%                     factor
%   zoom_rect_size    written: zoom rectangle size [width height], pixels, zoom_rect_frac *
%                     resolution; the resolution menu updates it
%   app_mode          written: 'explore' or 'movie'
%   show_x_center     written: handle of the box showing the real part of location
%   show_y_center     written: handle of the box showing the imaginary part of location
%   x_center          written on switching to movie mode, by enter_x_callback and by GO!;
%                     read by GO!: real part of the movie centre, complex-plane units
%   y_center          written on switching to movie mode, by enter_y_callback and by GO!;
%                     read by GO!: imaginary part of the movie centre, complex-plane units
% Figure application data (setappdata(fig, name, value) on the app's figure)
%   The settings below live on the app's own figure, not in globals, so that they apply
%   to this figure only: show_frame and explore_click read them from the figure they
%   draw in, and a figure without them, such as MANDELBROT's, gets the defaults.
%   cmap_name         name of the escapes' colormap function, char, 'hot' at start; read
%                     by show_frame
%   max_search_depth  hard cap on the search for a frame's shallowest escape, step index,
%                     or empty for GENERATE_FRAME's default, empty at start; read by every
%                     draw here, by GO! and by explore_click
%   zoom_exponent     the movie's whole zoom, as a power of ten, from its first frame to
%                     its last, 0.5 at start; read by GO!
%   movie_seconds     the movie's length, seconds, 2 at start; read by GO!
%
% See also MANDELBROT, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          FORMAT_COORDINATE, ESCAPE_COLORMAP, COLOUR_SCALE, MOVIE_WIDTHS

    %%% Turn off default figure menu properties %%%
    % Mandelbrot set explorer
    % set(0,'DefaultFigureWindowStyle','normal');

    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center x_center y_center ...
        depth_map

    % overall parameters:
    resolution = [1100, 600];  % in pixels
    center = -0.840018751752590 + 0.224304941677271i;  % physical location of frame center
    location = center;
    depth_levels = 50;  % adaptive number of depth levels
    log_colour = 1;  % logarithmic colour map
    cmap = hot(depth_levels);  % colour map for the escapes; interior is black
    initial_width = 5;  % initial frame width on complex plane
    app_mode = 'explore';  % 'explore' or 'movie'
    computation_mode = 'cpu';  % 'cpu' or 'gpu'
    zoom_rect_frac = .1;  % frame fraction occupied by magnifying rectangle
    movie_frame_rate = 30;  % GO!'s movie, frames per second

    % WindowStyle must come before Position, which cannot be set on a docked figure
    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Color', 'k', ...
        'Position', [0, 0, resolution(1), resolution(2)], 'Color', 'k', ...
        'MenuBar', 'none', 'NumberTitle', 'off');
    set(gca, 'position', [0, 0, 1, 1]);

    % the settings that live on this figure (see the header)
    setappdata(fig, 'cmap_name', 'hot');
    setappdata(fig, 'max_search_depth', []);  % empty: generate_frame's default
    setappdata(fig, 'zoom_exponent', 0.5);  % 10^0.5 in all, first frame to last
    setappdata(fig, 'movie_seconds', 2);  % 60 frames at 30 fps

    % Create radio buttons in the button group.
    mode_group = uibuttongroup(fig, ...
        'Title', '', 'BackgroundColor', 'black', ...
        'ForegroundColor', 'none', 'FontWeight', 'bold', ...
        'Position', [0, 0, .15, .15], ...
        'SelectionChangedFcn', @set_app_mode);
    explore_mode = uicontrol(mode_group, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'Explore', 'ForegroundColor', 'white', ...
        'Position', [5, 10, 70, 15], 'FontWeight', 'bold');

    movie_mode = uicontrol(mode_group, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'Movie', 'ForegroundColor', 'white', ...
        'Position', [80, 10, 70, 15], 'FontWeight', 'bold');

    color_mode = uibuttongroup(fig, ...
        'Title', 'Colours', 'BackgroundColor', 'black', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Position', [.15, 0, .15, .15], ...
        'SelectionChangedFcn', @set_color_mode);
    % side by side in the group's top half, in pixels from the group's inner corner: the
    % figure's '10^', 'Position:' and readout controls are drawn over its bottom half
    color_mode_bright = uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'bright', 'ForegroundColor', 'white', ...
        'Position', [5, 55, 70, 15], 'FontWeight', 'bold');

    color_mode_smooth = uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'smooth', 'ForegroundColor', 'white', ...
        'Position', [80, 55, 70, 15], 'FontWeight', 'bold');

    % the two centre boxes are wide enough for the longest text FORMAT_COORDINATE writes
    % at 17 significant digits, such as '-0.00012345678901234567' or
    % '-1.2345678901234568e-05', 137 pixels in the default font (B2.26)
    show_x_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [288, 10, 145, 15]);

    show_y_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [469, 10, 145, 15]);

    current_center_text = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [280, 35, 70, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Position:');

    plus_i_text = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [436, 10, 30, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '+  i');

    set_center_text = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [280, 35, 80, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Set Center:');

    zoom_level_text = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [170, 10, 20, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '10^ ');

    % like every edit box here, these keep the default colours, black text on a box the
    % system draws white; a black background hid their text (B2.24)
    zoom_level = uicontrol(fig, ...
        'Style', 'edit', 'Position', [195, 10, 30, 15], ...
        'String', setting_string(getappdata(fig, 'zoom_exponent')), ...
        'Visible', 'off', 'Callback', @set_zoom_level);

    movie_time = uicontrol(fig, ...
        'Style', 'edit', 'Position', [235, 10, 30, 15], ...
        'String', setting_string(getappdata(fig, 'movie_seconds')), ...
        'Visible', 'off', 'Callback', @set_movie_time);

    % the resolution menu's entries, [width height] pixels, one per row, shown as WxH;
    % the launch resolution is one of them, and is selected at launch
    resolution_list = [1920, 1080; 1280, 720; 1100, 600; 858, 480; 480, 360; 352, 240];
    resolution_input = uicontrol(fig, ...
        'Style', 'popupmenu', ...
        'Position', [620, 10, 70, 15], ...
        'String', compose('%dx%d', resolution_list), ...
        'Value', find(ismember(resolution_list, resolution, 'rows')), ...
        'Callback', @set_resolution);

    resolution_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [600, 30, 80, 15], ...
        'String', 'Set Resolution:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    cmap_list = {'Jet', 'HSV', 'Hot', 'Cool', 'Spring', 'Summer', 'Autumn', ...
        'Winter', 'Gray', 'Bone', 'Copper', 'Pink', 'Lines'}';

    color_map = uicontrol(fig, ...
        'Style', 'popup', 'String', cmap_list, ...
        'Value', find(strcmpi(cmap_list, getappdata(fig, 'cmap_name'))), ...
        'Position', [700, 10, 120, 15], ...
        'Callback', @set_color_map);

    color_map_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [680, 30, 80, 15], ...
        'String', 'Set Colormap:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    color_levels = uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [830, 10, 70, 15], ...
        'String', setting_string(depth_levels), ...
        'Callback', @enter_color_levels);

    color_levels_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [820, 30, 80, 15], ...
        'String', 'Set Color Levels:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    max_depth_input = uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [910, 10, 70, 15], ...
        'String', setting_string(getappdata(fig, 'max_search_depth')), ...
        'TooltipString', 'Hard cap on the search for the first escape; empty for the default', ...
        'Callback', @enter_max_depth);

    max_depth_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [900, 30, 80, 15], ...
        'String', 'Set Max Depth:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    gpu_mode = uicontrol(fig, ...
        'Style', 'checkbox', 'Position', [1040, 10, 50, 15], ...
        'String', 'GPU', 'BackgroundColor', 'Black', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Value', double(strcmp(computation_mode, 'gpu')), ...
        'Visible', 'on', 'Callback', @set_gpu_mode);
    if ~canUseGPU()
        set(gpu_mode, 'Enable', 'off', ...
            'TooltipString', 'No usable GPU (canUseGPU() is false)');
    end

    go_button = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'pushbutton', ...
        'Position', [990, 10, 40, 30], 'String', 'GO!', ...
        'Callback', @go_button_callback);

    % Initialize the UI.
    % Change units to normalized so components resize automatically.
    fig.Units = 'normalized';
    mode_group.Units = 'normalized';
    % color_mode.Units = 'normalized';
    % plus_i_text.Units='normalized';
    % movie_mode.Units = 'normalized';
    % explore_mode.Units = 'normalized';
    % show_x_center.Units = 'normalized';
    % show_y_center.Units = 'normalized';
    % current_center_text.Units = 'normalized';
    % set_center_text.Units = 'normalized';
    % enter_x.Units = 'normalized';
    % enter_y.Units = 'normalized';
    % go_button.Units = 'normalized';
    % resolution_input.Units = 'normalized';
    % color_map.Units = 'normalized';
    % color_levels.Units = 'normalized';
    % color_levels_text.Units = 'normalized';
    % max_depth_input.Units = 'normalized';
    % max_depth_text.Units = 'normalized';
    % resolution_text.Units = 'normalized';
    % color_map_text.Units = 'normalized';
    % zoom_level.Units = 'normalized';
    % zoom_level_text.Units = 'normalized';
    % movie_time.Units = 'normalized';
    % gpu_mode.Units = 'normalized';

    % Assign a name to appear in the window title.
    fig.Name = 'Preliminary Mandelbrot App';

    % Move the window to the center of the screen.
    movegui(fig, 'center')

    % Make the window visible.
    fig.Visible = 'on';

    % Draw the first frame.
    if strcmp(app_mode, 'explore')
        zoom_rect_size = zoom_rect_frac * resolution;
        width = initial_width;
        draw_current_frame()
    end

    %%%%%% Program the Functionality of Features %%%%%%

    % Arguments of every nested callback below:
    %   src      handle of the control whose callback fired (for a uibuttongroup's
    %            SelectionChangedFcn, the button group itself)
    %   event    event data; for SelectionChangedFcn a structure with the fields
    %              EventName  'SelectionChanged' (read only)
    %              OldValue   handle of the previously selected object, or empty
    %              NewValue   handle of the currently selected object
    %   handles  never supplied: a callback set as a function handle is called with src
    %            and event only, and none of these callbacks reads it

    % Radio Button Functionality
    % Explore / Movie buttons: switch app_mode, rearrange the controls, and redraw.
    function set_app_mode(src, event, handles)
        % Determine the selected data set.
        % Set current data to the selected data set.
        switch get(event.NewValue, 'String')
            case 'Explore'
                app_mode = 'explore';
                set_movie_controls(false)
                show_x_center.String = format_coordinate(real(location), ...
                    width / max(resolution(1) - 1, 1));
                %%%%%% mandelbrot.m code %%%%%%
                zoom_rect_size = zoom_rect_frac * resolution;
                draw_current_frame()  % the same view: width and centre are kept (B2.15)
            case 'Movie'
                app_mode = 'movie';
                set_movie_controls(true)
                % the movie centre starts as the view's, shown in full in the boxes
                x_center = real(center);
                y_center = imag(center);
                set(show_x_center, 'String', format_coordinate(x_center));
                set(show_y_center, 'String', format_coordinate(y_center));
                %%%%%% mandelbrot.m code %%%%%%
                draw_current_frame()
        end
    end

    % Show the movie controls and make the centre boxes editable (in_movie true), or hide
    % them and turn the boxes back into readouts (false), leaving the controls as they
    % are at launch (B2.23). The movie-only controls are the 'Set Center:' label, GO!,
    % the '10^' label and the zoom-level and movie-time boxes; 'Position:' is shown only
    % in explore mode.
    function set_movie_controls(in_movie)
        movie_only = [set_center_text, go_button, zoom_level_text, zoom_level, movie_time];
        if in_movie
            set(movie_only, 'Visible', 'on');
            current_center_text.Visible = 'off';
            set(uicontrol(show_x_center), 'Style', 'edit', 'Callback', @enter_x_callback);
            set(uicontrol(show_y_center), 'Style', 'edit', 'Callback', @enter_y_callback);
        else
            set(movie_only, 'Visible', 'off');
            current_center_text.Visible = 'on';
            set(uicontrol(show_x_center), 'Style', 'text', 'Callback', '');
            set(uicontrol(show_y_center), 'Style', 'text', 'Callback', '');
        end
    end

    % GO! button: render the zoom movie towards the movie centre and write movie.mp4.
    function go_button_callback(src, event, handles)
        % A part that is missing or not a finite real number falls back to the view's.
        if ~is_center_part(x_center)
            x_center = real(center);
        end
        if ~is_center_part(y_center)
            y_center = imag(center);
        end
        center = complex(x_center, y_center);
        % from the view's width, by the zoom-level and movie-time settings
        widths = movie_widths(width, getappdata(fig, 'zoom_exponent'), ...
            getappdata(fig, 'movie_seconds'), movie_frame_rate);

        search_cap = getappdata(fig, 'max_search_depth');  % read once, outside parfor

        video = VideoWriter('movie', 'MPEG-4');
        video.FrameRate = movie_frame_rate;
        open(video);
        tic
        parfor zoom_iter = 1:numel(widths)
            frames(zoom_iter) = im2frame(depth_to_rgb(generate_frame( ...
                widths(zoom_iter), center, resolution, depth_levels, ...
                log_colour, computation_mode, [], search_cap), cmap));
        end
        toc;
        writeVideo(video, frames)
        close(video);
    end

    % Centre real-part box, movie mode: store the typed value in x_center, if it is valid.
    function enter_x_callback(src, event, handles)
        x_center = read_center_part(src, x_center, 'real');
    end

    % Centre imaginary-part box, movie mode: store the typed value in y_center, if valid.
    function enter_y_callback(src, event, handles)
        y_center = read_center_part(src, y_center, 'imaginary');
    end

    % Colours buttons: set log_colour from the selected button's label, and redraw.
    function set_color_mode(src, event, handles)
        get_color_mode = get(event.NewValue, 'String');
        if strcmp(get_color_mode, 'bright')
            log_colour = 1;
        elseif strcmp(get_color_mode, 'smooth')
            log_colour = 0;
        end
        draw_current_frame()
    end

    % Zoom-level box, movie mode: store the movie's whole zoom, a power of ten, if valid.
    function set_zoom_level(src, event, handles)
        setappdata(fig, 'zoom_exponent', read_setting(src, ...
            getappdata(fig, 'zoom_exponent'), @is_positive_number, false, ...
            'mandelbrot_gui:invalid_zoom_level', ...
            'the zoom level, a power of ten, must be a finite positive number'));
    end

    % Movie-time box, movie mode: store the movie's length in seconds, if valid: it must
    % give GO! at least 2 frames.
    function set_movie_time(src, event, handles)
        setappdata(fig, 'movie_seconds', read_setting(src, ...
            getappdata(fig, 'movie_seconds'), ...
            @(value) is_positive_number(value) && round(value * movie_frame_rate) >= 2, ...
            false, 'mandelbrot_gui:invalid_movie_time', ...
            sprintf(['the movie time, in seconds, must be a finite number giving at ', ...
            'least 2 frames at %d per second, %g s or more'], movie_frame_rate, ...
            1.5 / movie_frame_rate)));
    end

    % Colormap menu: set the escapes' colormap from the chosen entry, and recolour.
    function set_color_map(src, event, handles)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= numel(cmap_list))
            previous = find(strcmpi(cmap_list, getappdata(fig, 'cmap_name')));
            set(src, 'Value', previous);
            warning('mandelbrot_gui:invalid_colormap', ...
                'Ignored menu entry %s: there are %d colormaps; kept %s.', ...
                mat2str(choice), numel(cmap_list), cmap_list{previous});
            return
        end
        setappdata(fig, 'cmap_name', lower(cmap_list{choice}));
        if ~isempty(depth_map)
            % the same frame, recoloured; show_frame reads cmap_name from the figure
            set(groot, 'CurrentFigure', fig);
            show_frame(depth_map)
        end
    end

    % Colour-levels box: set depth_levels to the typed value, if valid, and redraw.
    function enter_color_levels(src, event, handles)
        [depth_levels, accepted] = read_setting(src, depth_levels, @is_positive_integer, ...
            false, 'mandelbrot_gui:invalid_color_levels', ...
            'the colour levels must be a positive integer, iterations');
        if accepted
            draw_current_frame()
        end
    end

    % Max-depth box: set the hard search cap to the typed value, if valid, and redraw.
    function enter_max_depth(src, event, handles)
        [cap, accepted] = read_setting(src, getappdata(fig, 'max_search_depth'), ...
            @is_positive_integer, true, 'mandelbrot_gui:invalid_max_depth', ...
            'the max depth must be a positive integer, or empty for the default');
        setappdata(fig, 'max_search_depth', cap);
        if accepted
            draw_current_frame()
        end
    end

    % GPU checkbox: compute on the GPU when ticked and a GPU is usable, and redraw.
    function set_gpu_mode(src, event, handles)
        previous_mode = computation_mode;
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
        if ~strcmp(computation_mode, previous_mode)
            draw_current_frame()
        end
    end

    % Every redraw of the current view: generate the frame from the current settings,
    % with this figure's search cap, and draw it in this figure.
    function draw_current_frame()
        set(groot, 'CurrentFigure', fig);
        show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
            computation_mode, [], getappdata(fig, 'max_search_depth')))
    end

    % Resolution menu: set resolution from the chosen entry, refit the figure, and redraw.
    function set_resolution(src, event, handles)
        choice = get(src, 'Value');
        if ~(is_positive_integer(choice) && choice <= size(resolution_list, 1))
            previous = find(ismember(resolution_list, resolution, 'rows'));
            if ~isempty(previous)
                set(src, 'Value', previous);
            end
            warning('mandelbrot_gui:invalid_resolution', ...
                'Ignored menu entry %s: there are %d resolutions; kept %dx%d.', ...
                mat2str(choice), size(resolution_list, 1), resolution(1), resolution(2));
            return
        end
        resolution = resolution_list(choice, :);
        zoom_rect_size = zoom_rect_frac * resolution;
        fit_figure_to_frame()
        draw_current_frame()  % the same centre and width, at the new resolution
    end

    % Resize the figure, and place the axes in it, so that the frame is shown one screen
    % pixel per frame pixel, centred, in a figure at least as wide and tall as the controls.
    % The window keeps its top-left corner where the screen allows, and is moved only as
    % far as it takes to lie wholly on the screen's work area (SCREEN_WORK_AREA), so the
    % control row along its bottom stays in view. If the work area cannot hold the frame,
    % the frame is shown scaled down to fit, its aspect ratio kept, and a warning says so.
    function fit_figure_to_frame()
        % the two button groups keep their pixel size, as the other controls do
        set([mode_group, color_mode], 'Units', 'pixels');
        children = allchild(fig);
        controls = children(ismember(get(children, 'Type'), {'uicontrol', 'uibuttongroup'}));
        control_extent = [0, 0];  % right and top edges of the controls, figure pixels
        for control = controls'
            box = getpixelposition(control);
            control_extent = max(control_extent, box(1:2) + box(3:4) - 1);
        end

        fig.Units = 'pixels';
        window = fig.Position;  % inside the window's borders and title bar
        outer = fig.OuterPosition;
        border_low = window(1:2) - outer(1:2);  % left border, bottom border
        border_high = outer(1:2) + outer(3:4) - window(1:2) - window(3:4);  % right, top
        screen = screen_work_area();
        room = screen(3:4) - border_low - border_high;  % the largest inside that fits
        scale = min([1, room ./ resolution]);
        figure_size = max(round(scale * resolution), control_extent);
        corner = [window(1), window(2) + window(4) - figure_size(2)];  % same top-left
        lowest = screen(1:2) + border_low;
        highest = screen(1:2) + screen(3:4) - border_high - figure_size;
        fig.Position = [max(min(corner, highest), lowest), figure_size];
        drawnow
        window = fig.Position;  % what the window system allowed
        scale = min([scale, window(3:4) ./ resolution]);
        shown = min(round(scale * resolution), window(3:4));

        frame_axes = fig.CurrentAxes;
        frame_axes.Units = 'pixels';
        frame_axes.Position = [floor((window(3:4) - shown) / 2) + 1, shown];
        frame_axes.Units = 'normalized';
        fig.Units = 'normalized';
        if any(shown < resolution)
            warning('mandelbrot_gui:frame_exceeds_screen', ...
                ['The %dx%d frame does not fit on the screen: it is computed at %dx%d ', ...
                'and shown scaled down to %dx%d.'], resolution(1), resolution(2), ...
                resolution(1), resolution(2), shown(1), shown(2));
        end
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

function area = screen_work_area()
% SCREEN_WORK_AREA  The part of the primary screen a window may cover, in figure pixels.
%   area = screen_work_area()
%
%   Java's maximum window bounds, which leave out the taskbar, converted to MATLAB's
%   screen coordinates and cut to groot's ScreenSize. Where Java cannot be asked, it is
%   the whole of ScreenSize, taskbar included. Only the primary screen is considered.
%
% Inputs
%   none
% Output
%   area  [left bottom width height], pixels, from the screen's bottom-left corner, 1-based

    area = get(groot, 'ScreenSize');
    try
        bounds = java.awt.GraphicsEnvironment.getLocalGraphicsEnvironment() ...
            .getMaximumWindowBounds();
        % Java measures from the top-left corner, y down; MATLAB from the bottom-left, y up
        work = [bounds.x + 1, area(4) - bounds.y - bounds.height + 1, bounds.width, ...
            bounds.height];
        low = max(work(1:2), area(1:2));
        high = min(work(1:2) + work(3:4), area(1:2) + area(3:4));
        if all(high > low)
            area = [low, high - low];
        end
    catch
        % no Java: keep ScreenSize
    end
end
