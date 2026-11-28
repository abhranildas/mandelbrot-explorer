% MANDELBROT  Mandelbrot set explorer, script version.
%   mandelbrot
%
%   Sets the parameters below as globals, opens a figure resolution pixels in size with
%   axes filling it and, depending on app_mode, either draws the first frame for
%   interactive exploring or renders a zoom movie. In 'explore' mode it draws the frame
%   at initial_width with show_frame, which installs explore_click (left click zooms in
%   by zoom_rect_frac, right click zooms out) and explore_mouse_move as the figure's mouse
%   callbacks. In 'movie' mode it hides the figure and, with WRITE_MOVIE, renders n_zooms
%   frames in parfor loops, each zoom_frac times the width of the one before, starting
%   from initial_width, and writes them to movie.mp4 in the current folder at 30 frames
%   per second, a block of frames at a time, so the movie is never in memory whole
%   (B2.29), and prints the file's full path; where VideoWriter has no MPEG-4 profile, as
%   on Linux, the file is movie.avi, Motion JPEG, with a warning (MOVIE_PROFILE, B3.2).
%   Each frame is coloured on its own, as show_frame would draw it in explore mode:
%   with depth_to_rgb through escape_colormap('hot', n), n from COLOUR_SCALE, one row
%   per escape depth, none drawn black, and the interior black. It prints the
%   elapsed time at the end, and opens a waitbar that is never advanced. Without the
%   Parallel Computing Toolbox the parfor loops still run, one frame after another in
%   the client. Every frame after the first is narrower than 1e-11, so without the
%   Advanpix toolbox it is computed in double and pixelates, with one warning per
%   parfor worker (USE_MULTIPRECISION).
%
%   The figure sets its own window style, undocked, and turns off its own menu bar, so
%   it keeps its size under a docked default and the root graphics defaults are left
%   alone.
%
%   The script runs in the caller's workspace, the base workspace when it is run from the
%   prompt, and leaves the variables it finds there alone (B2.30). Its ten globals are
%   declared there, so a caller's variable with one of their names is taken over, with
%   MATLAB's warning that its value may have changed, and the globals keep their values
%   from one run to the next. Its other variables, initial_width and, in movie mode,
%   zoom_frac, n_zooms, progress_bar, colour_frame, render_frame and movie_file, stay in
%   the caller's workspace afterwards; each is assigned before it is read, so no run
%   uses an earlier run's values. As in any script, a caller's variable named like a
%   function the script calls, such as figure or colour_scale, would shadow that
%   function.
%
% Parameters, set at the top of the script
%   resolution        figure and frame size [width height], pixels
%   center            initial frame centre, complex scalar, complex-plane units
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   log_colour        logical; if true, depths are coloured on a log scale
%   initial_width     initial frame width, complex-plane units
%   app_mode          'explore' or 'movie'
%   computation_mode  'cpu' or 'gpu'
%   zoom_rect_frac    zoom rectangle as a fraction of the frame, also the zoom factor
%   zoom_frac         movie only: width of each frame relative to the one before
%   n_zooms           movie only: number of frames
% Inputs
%   none
% Output
%   none; the frame is drawn in a new figure, or the movie written to movie.mp4, or to
%   movie.avi without MPEG-4
% Globals
%   every parameter above except initial_width, zoom_frac and n_zooms: written
%   location         written: equal to center
%   width            written, explore mode: initial_width
%   zoom_rect_size   written, explore mode: zoom rectangle size [width height], pixels
%   (show_frame also writes the globals cmap and depth_map in explore mode; the script
%   reads neither, and explore_click reads depth_map)
%
% See also MANDELBROT_GUI, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE,
%          WRITE_MOVIE, MOVIE_PROFILE

global center location width resolution depth_levels log_colour app_mode ...
    computation_mode zoom_rect_frac zoom_rect_size

% overall parameters:
resolution = [500, 500];  % in pixels
center = -0.840018751752592 + 0.224304941677260i;  % physical location of frame center
location = center;
depth_levels = 50;  % adaptive number of depth levels
log_colour = 1;  % logarithmic colour map
initial_width = 1e-11;  % initial frame width on complex plane
app_mode = 'explore';  % 'explore' or 'movie'
computation_mode = 'cpu';  % 'cpu' or 'gpu'
zoom_rect_frac = .2;  % frame fraction occupied by magnifying rectangle

% WindowStyle must come before Position, which cannot be set on a docked figure
figure('WindowStyle', 'normal', 'MenuBar', 'none', ...
    'Position', [100, 100, resolution(1), resolution(2)], 'Pointer', 'crosshair')
set(gca, 'position', [0, 0, 1, 1]);

if strcmp(app_mode, 'explore')
    zoom_rect_size = zoom_rect_frac * resolution;
    width = initial_width;
    show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, ...
        computation_mode))

elseif strcmp(app_mode, 'movie')
    set(gcf, 'visible', 'off');
    % zoom parameters:
    zoom_frac = 10^(-15 / 1800);
    n_zooms = 50;

    progress_bar = waitbar(0, 'Creating movie...');
    % frame zoom_iter, coloured as show_frame colours it in explore mode: hot through
    % escape_colormap, n rows from colour_scale, one row per escape depth, none drawn
    % black, and the interior black (depth_to_rgb's default)
    colour_frame = @(frame) depth_to_rgb(frame, escape_colormap('hot', colour_scale(frame)));
    render_frame = @(zoom_iter) colour_frame(generate_frame( ...
        zoom_frac^(zoom_iter - 1) * initial_width, center, resolution, depth_levels, ...
        log_colour, computation_mode));
    % T5, left for O2.7: the progress lines that sat in the frame loop, which is now in
    % write_movie (B2.29)
    %disp(frames_written)
    %waitbar(frames_written/n_zooms)
    tic
    movie_file = write_movie('movie', 30, n_zooms, render_frame);  % written in blocks
    toc  % no semicolon on purpose: prints the elapsed time
    fprintf('Movie written to %s\n', movie_file);  % .mp4, or .avi without MPEG-4
    close(progress_bar)
end
