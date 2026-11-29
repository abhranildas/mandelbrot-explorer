function [sub_width, sub_resolution] = supersampled_frame(width, resolution, factor)
% SUPERSAMPLED_FRAME  The finer frame whose factor-by-factor blocks average to a frame's pixels.
%   [sub_width, sub_resolution] = supersampled_frame(width, resolution, factor)
%
%   A frame of resolution pixels and width, about its centre, is computed at
%   factor * resolution pixels instead, and each factor-by-factor block of those
%   averaged into one pixel (FRAME_RGB), which blurs away detail finer than a pixel
%   instead of sampling it at one point, where it flickers from frame to frame of a
%   zoom. FRAME_GRID puts the first and last column of a frame on its edges, so the
%   finer frame is a little wider than the frame, by (factor - 1) / factor of a pixel:
%   then its columns, factor to a pixel, lie evenly about each pixel's centre, at
%   offsets of (j - (factor + 1) / 2) / factor of a pixel, j = 1 to factor. Its height
%   follows from its width, as every frame's does, which puts its rows within a tenth
%   of a fine row of that layout at 600 rows. factor 1 gives the frame itself.
%
% Inputs
%   width       frame width, complex-plane units
%   resolution  frame size [width height], pixels
%   factor      samples per pixel across and down, a positive integer
% Outputs
%   sub_width       width of the finer frame, complex-plane units
%   sub_resolution  its size, factor * resolution, pixels
%
% See also FRAME_RGB, FRAME_GRID, FRAME_SPACING

    sub_resolution = factor * resolution;
    sub_width = width * (factor * resolution(1) - 1) / (factor * max(resolution(1) - 1, 1));
end
