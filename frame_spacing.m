function spacing = frame_spacing(width, resolution)
% FRAME_SPACING  The smaller of a frame's two pixel spacings.
%   spacing = frame_spacing(width, resolution)
%
%   The distance between neighbouring pixel centres as FRAME_GRID lays them out, width
%   / (resolution(1) - 1) across and height / (resolution(2) - 1) down, with height =
%   width * resolution(2) / resolution(1), whichever is smaller; a frame one pixel wide
%   or tall takes its whole width or height in that direction. It sets the precision
%   of a deep frame (USE_PERTURBATION, REFERENCE_ORBIT) and of a deep centre
%   (COMPLEX_AT_PIXEL).
%
% Inputs
%   width       frame width, complex-plane units
%   resolution  frame size [width height], pixels
% Output
%   spacing  smaller pixel spacing, complex-plane units
%
% See also FRAME_GRID, USE_PERTURBATION, REFERENCE_ORBIT, COMPLEX_AT_PIXEL

    height = width * resolution(2) / resolution(1);
    spacing = min([width, height] ./ max(resolution - 1, 1));
end
