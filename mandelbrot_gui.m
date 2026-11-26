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
%                        boxes back into readouts and redraws at initial_width. Movie
%                        turns them into edit boxes, sets x_center and y_center to the
%                        current centre and shows them in full in the boxes, shows GO!,
%                        the zoom-level and movie-time boxes, and redraws the current
%                        frame. A number typed in a box and entered is stored in x_center
%                        or y_center by enter_x_callback or enter_y_callback if it is a
%                        finite real number; anything else is refused with a warning
%                        (mandelbrot_gui:invalid_center), and the box goes back to the
%                        stored value.
%     GO!                go_button_callback renders 50 frames zooming in on
%                        complex(x_center, y_center) from initial_width (a part that is
%                        empty or not a finite real number is taken from center), each
%                        10^(-15/1800) times the width of the one before, in a parfor
%                        loop, and writes them to movie.mp4 in the current folder at 30
%                        frames per second. Without the Parallel Computing Toolbox the
%                        parfor loop still runs, one frame after another in the client.
%     Colours            set_color_mode sets log_colour from the selected button, 1 (log
%                        scale) for bright and 0 for smooth, and redraws the current
%                        frame; both buttons sit at one position outside the group.
%     resolution menu    set_resolution sets resolution, in [height width] order;
%                        nothing is resized or redrawn.
%     GPU checkbox       no callback.
%     zoom level, movie time, colormap, colour levels, max depth
%                        name callbacks that do not exist in this file (set_zoom_level,
%                        set_movie_time, set_color_map, enter_color_levels,
%                        enter_max_depth).
%
% Inputs
%   none
% Output
%   none; the explorer runs in a new figure, and GO! writes movie.mp4
% Globals
%   resolution        written: frame size, pixels, [1100 600] at start; the menu writes
%                     [height width] pairs
%   center            written: frame centre, complex-plane units; GO! sets the movie centre
%   location          written: equal to center at start; read on switching to explore mode,
%                     for the real-part readout
%   width             written: frame width, complex-plane units, initial_width at start
%                     and on every switch to explore mode
%   depth_levels      written: how far past the shallowest escape to keep iterating,
%                     iterations
%   cmap              written: hot(depth_levels), n-by-3 RGB, the escapes' colormap
%                     (the interior is drawn black); show_frame replaces it on every draw
%   log_colour        written: logical; if true, depths are coloured on a log scale
%   computation_mode  written: 'cpu' or 'gpu'
%   zoom_rect_frac    written: zoom rectangle as a fraction of the frame, also the zoom
%                     factor
%   zoom_rect_size    written: zoom rectangle size [width height], pixels
%   app_mode          written: 'explore' or 'movie'
%   show_x_center     written: handle of the box showing the real part of location
%   show_y_center     written: handle of the box showing the imaginary part of location
%   x_center          written on switching to movie mode, by enter_x_callback and by GO!;
%                     read by GO!: real part of the movie centre, complex-plane units
%   y_center          written on switching to movie mode, by enter_y_callback and by GO!;
%                     read by GO!: imaginary part of the movie centre, complex-plane units
%
% See also MANDELBROT, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          FORMAT_COORDINATE

    %%% Turn off default figure menu properties %%%
    % Mandelbrot set explorer
    % set(0,'DefaultFigureWindowStyle','normal');

    global center location width resolution depth_levels cmap log_colour computation_mode ...
        zoom_rect_frac zoom_rect_size app_mode show_x_center show_y_center x_center y_center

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

    % WindowStyle must come before Position, which cannot be set on a docked figure
    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Color', 'k', ...
        'Position', [0, 0, resolution(1), resolution(2)], 'Color', 'k', ...
        'MenuBar', 'none', 'NumberTitle', 'off');
    set(gca, 'position', [0, 0, 1, 1]);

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
    color_mode_bright = uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'bright', 'ForegroundColor', 'white', ...
        'Position', [480, 10, 70, 15]);

    color_mode_smooth = uicontrol(color_mode, ...
        'Style', 'radiobutton', 'BackgroundColor', 'black', ...
        'String', 'smooth', 'ForegroundColor', 'white', ...
        'Position', [480, 10, 70, 15], 'FontWeight', 'bold');

    show_x_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [288, 10, 70, 15]);

    show_y_center = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', ...
        'Position', [400, 10, 70, 15]);

    current_center_text = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [280, 35, 70, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Position:');

    plus_i_text = uicontrol(fig, ...
        'Visible', 'on', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [367, 10, 30, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '+  i');

    set_center_text = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [280, 35, 80, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', 'Set Center:');

    zoom_level_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [170, 10, 20, 15], 'FontWeight', 'bold', ...
        'ForegroundColor', 'white', 'String', '10^ ');

    zoom_level = uicontrol(fig, ...
        'Style', 'edit', 'Position', [195, 10, 30, 15], ...
        'BackgroundColor', 'black', ...
        'Visible', 'off', 'Callback', @set_zoom_level);

    movie_time = uicontrol(fig, ...
        'Style', 'edit', 'Position', [235, 10, 30, 15], ...
        'BackgroundColor', 'black', ...
        'Visible', 'off', 'Callback', @set_movie_time);

    resolution_input = uicontrol(fig, ...
        'Style', 'popupmenu', ...
        'Position', [560, 10, 70, 15], ...
        'String', {'1080x1920', '720x1280', '480x858', '360x480', '240x352'}, ...
        'Callback', @set_resolution);

    resolution_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [540, 30, 80, 15], ...
        'String', 'Set Resolution:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    cmap_list = {'Jet', 'HSV', 'Hot', 'Cool', 'Spring', 'Summer', 'Autumn', ...
        'Winter', 'Gray', 'Bone', 'Copper', 'Pink', 'Lines'}';

    color_map = uicontrol(fig, ...
        'Style', 'popup', 'String', cmap_list, ...
        'Position', [640, 10, 120, 15], ...
        'Callback', @set_color_map);

    color_map_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [620, 30, 80, 15], ...
        'String', 'Set Colormap:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    color_levels = uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [770, 10, 70, 15], ...
        'Callback', @enter_color_levels);

    color_levels_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [760, 30, 80, 15], ...
        'String', 'Set Color Levels:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    max_depth_input = uicontrol(fig, ...
        'Style', 'edit', ...
        'Position', [850, 10, 70, 15], ...
        'Callback', @enter_max_depth);

    max_depth_text = uicontrol(fig, ...
        'Style', 'text', 'BackgroundColor', 'black', ...
        'Position', [840, 30, 80, 15], ...
        'String', 'Set Max Depth:', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold');

    gpu_mode = uicontrol(fig, ...
        'Style', 'checkbox', 'Position', [980, 10, 50, 15], ...
        'String', 'GPU', 'BackgroundColor', 'Black', ...
        'ForegroundColor', 'white', 'FontWeight', 'bold', ...
        'Visible', 'on');

    go_button = uicontrol(fig, ...
        'Visible', 'off', 'Style', 'pushbutton', ...
        'Position', [930, 10, 40, 30], 'String', 'GO!', ...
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
        show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
            computation_mode))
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
                current_center_text.Visible = 'on';
                set(uicontrol(show_x_center), 'Style', 'text');
                set(uicontrol(show_y_center), 'Style', 'text');
                set_center_text.Visible = 'off';
                go_button.Visible = 'off';
                show_x_center.String = format_coordinate(real(location), ...
                    width / max(resolution(1) - 1, 1));
                %%%%%% mandelbrot.m code %%%%%%
                zoom_rect_size = zoom_rect_frac * resolution;
                width = initial_width;
                show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
                    computation_mode))
            case 'Movie'
                app_mode = 'movie';
                set_center_text.Visible = 'on';
                set(uicontrol(show_x_center), 'Style', 'edit');
                set(uicontrol(show_y_center), 'Style', 'edit');
                set(uicontrol(show_x_center), 'Callback', @enter_x_callback);
                set(uicontrol(show_y_center), 'Callback', @enter_y_callback);
                % the movie centre starts as the view's, shown in full in the boxes
                x_center = real(center);
                y_center = imag(center);
                set(show_x_center, 'String', format_coordinate(x_center));
                set(show_y_center, 'String', format_coordinate(y_center));
                go_button.Visible = 'on';
                zoom_level.Visible = 'on';
                movie_time.Visible = 'on';
                current_center_text.Visible = 'off';
                %%%%%% mandelbrot.m code %%%%%%
                show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
                    computation_mode))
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
        % zoom parameters:
        zoom_frac = 10^(-15 / 1800);
        n_zooms = 50;

        video = VideoWriter('movie', 'MPEG-4');
        video.FrameRate = 30;
        open(video);
        tic
        parfor zoom_iter = 1:n_zooms
            frames(zoom_iter) = im2frame(depth_to_rgb(generate_frame( ...
                zoom_frac^(zoom_iter - 1) * initial_width, center, resolution, depth_levels, ...
                log_colour, computation_mode), cmap));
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
        show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
            computation_mode))
    end

%     function @set_zoom_level
%
%     end

%     function @set_movie_time
%
%     end
%
    % Resolution menu: set resolution from the chosen item; nothing is redrawn.
    function set_resolution(src, event, handles)  % TODO: fix default case for resolution
        menu_item = get(src, 'Value');
        switch (menu_item)
            case 1
                resolution = [1080, 1920];
            case 2
                resolution = [720, 1280];
            case 3
                resolution = [480, 858];
            case 4
                resolution = [360, 480];
            case 5
                resolution = [240, 352];
        end
    end
%
%     function set_color_map
%
%     end
%
%     function enter_color_levels
%
%     end
%
%     function enter_max_depth
%
%     end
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
