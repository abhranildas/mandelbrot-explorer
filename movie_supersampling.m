function factor = movie_supersampling(computation_mode)
% MOVIE_SUPERSAMPLING  Samples per pixel, across and down, of Make Movie's frames.
%   factor = movie_supersampling(computation_mode)
%
%   Make Movie computes each frame at factor-by-factor samples per pixel and averages
%   them (FRAME_RGB), which keeps fine detail from flickering from frame to frame, at
%   about factor^2 times the work of the frame itself. On the GPU it is 2, 4 samples a
%   pixel: on a 12.7-decade zoom into Seahorse Valley at 1100x600, the frame-to-frame
%   difference left once the zoom is undone fell from 4.4 8-bit levels with 1 sample
%   (continuous colouring alone; 6.1 with integer depths) to 3.7 with 4 samples, and
%   only to 3.5 with 9, at twice the time again. On the CPU, where a deep frame can
%   take a minute, it is 1, the frame itself. Change it here to trade time for
%   steadiness.
%
% Inputs
%   computation_mode  'cpu' or 'gpu', as the movie is computed
% Output
%   factor  samples per pixel across and down, a positive integer
%
% See also FRAME_RGB, SUPERSAMPLED_FRAME, MANDELBROT_GUI

    if strcmp(computation_mode, 'gpu')
        factor = 2;
    else
        factor = 1;
    end
end
