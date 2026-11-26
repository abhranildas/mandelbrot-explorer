% MANDELBROT  Mandelbrot set explorer, script version.
%   mandelbrot
%
%   Sets the parameters below as globals, opens a figure resolution pixels in size with
%   axes filling it and, depending on app_mode, either draws the first frame for
%   interactive exploring or renders a zoom movie. In 'explore' mode it draws the frame
%   at initial_width with show_frame, which installs explore_click (left click zooms in
%   by zoom_rect_frac, right click zooms out) and explore_mouse_move as the figure's mouse
%   callbacks. In 'movie' mode it hides the figure, renders n_zooms frames in a parfor
%   loop, each zoom_frac times the width of the one before, starting from initial_width,
%   colours them with depth_to_rgb using the global cmap, and writes them to movie.mp4
%   in the current folder at 30 frames per second. It prints the elapsed time at the
%   end, and opens a waitbar that is never advanced. Without the Parallel Computing
%   Toolbox the parfor loop still runs, one frame after another in the client.
%
%   As written, both modes pass max_depth to generate_frame where it expects log_colour,
%   so every later argument lands one slot late (computation_mode receives log_colour)
%   and the call fails. In 'movie' mode cmap is never set either, since only show_frame
%   sets it. The script changes two root graphics defaults (DefaultFigureWindowStyle,
%   DefaultFigureMenu) for the rest of the MATLAB session, and its clear variables does
%   not clear globals.
%
% Parameters, set at the top of the script
%   resolution        figure and frame size [width height], pixels
%   center            initial frame centre, complex scalar, complex-plane units
%   depth_levels      how far past the shallowest escape to keep iterating, iterations
%   max_depth         iteration cap, iterations; generate_frame takes no such argument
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
%   none; the frame is drawn in a new figure, or the movie written to movie.mp4
% Globals
%   every parameter above except initial_width, zoom_frac and n_zooms: written
%   location         written: equal to center
%   width            written, explore mode: initial_width
%   zoom_rect_size   written, explore mode: zoom rectangle size [width height], pixels
%   cmap             read, movie mode: colormap, n-by-3 RGB
%
% See also MANDELBROT_GUI, GENERATE_FRAME, SHOW_FRAME, EXPLORE_CLICK, EXPLORE_MOUSE_MOVE

set(0, 'DefaultFigureWindowStyle', 'normal');
set(0, 'DefaultFigureMenu', 'none');
clear variables

global center location width resolution depth_levels max_depth cmap log_colour app_mode ...
    computation_mode zoom_rect_frac zoom_rect_size

% overall parameters:
resolution = [500, 500];  % in pixels
center = -0.840018751752592 + 0.224304941677260i;  % physical location of frame center
location = center;
depth_levels = 50;  % adaptive number of depth levels
max_depth = 1000;  % max # of iterations
log_colour = 1;  % logarithmic colour map
initial_width = 1e-11;  % initial frame width on complex plane
app_mode = 'explore';  % 'explore' or 'movie'
computation_mode = 'cpu';  % 'cpu' or 'gpu'
zoom_rect_frac = .2;  % frame fraction occupied by magnifying rectangle

figure('Position', [100, 100, resolution(1), resolution(2)], 'Pointer', 'crosshair')
set(gca, 'position', [0, 0, 1, 1]);

if strcmp(app_mode, 'explore')
    zoom_rect_size = zoom_rect_frac * resolution;
    width = initial_width;
    show_frame(generate_frame(width, center, resolution, depth_levels, max_depth, log_colour, ...
        computation_mode))

elseif strcmp(app_mode, 'movie')
    set(gcf, 'visible', 'off');
    % zoom parameters:
    zoom_frac = 10^(-15 / 1800);
    n_zooms = 50;

    video = VideoWriter('movie', 'MPEG-4');
    video.FrameRate = 30;
    open(video);
    progress_bar = waitbar(0, 'Creating movie...');
    tic
    parfor zoom_iter = 1:n_zooms
        frames(zoom_iter) = im2frame(depth_to_rgb(generate_frame( ...
            zoom_frac^(zoom_iter - 1) * initial_width, center, resolution, depth_levels, ...
            max_depth, log_colour, computation_mode), cmap));
        %disp(frames_written)
        %waitbar(frames_written/n_zooms)
    end
    toc  % no semicolon on purpose: prints the elapsed time
    writeVideo(video, frames)
    close(video);
    close(progress_bar)
end
