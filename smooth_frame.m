function value_map = smooth_frame(width, center, resolution, depth_levels, log_colour, ...
    computation_mode, varargin)
% SMOOTH_FRAME  Continuous escape-depth map of a frame, for colouring without bands.
%   value_map = smooth_frame(width, center, resolution, depth_levels, log_colour, ...
%       computation_mode)
%   value_map = smooth_frame(..., min_depth, max_search_depth, reference)
%
%   GENERATE_FRAME's second output, the frame's continuous escape depths (SMOOTH_DEPTH),
%   on its own, so that it can be used in an expression as GENERATE_FRAME's first
%   output can: MANDELBROT_GUI and EXPLORE_CLICK draw it, and Make Movie colours it
%   (FRAME_RGB). It takes GENERATE_FRAME's inputs, in the same order and with the same
%   defaults, and the frame is computed the same way, on the same path; see
%   GENERATE_FRAME for which pixels it holds and how its colour range stays steady from
%   frame to frame of a zoom.
%
% Inputs
%   width, center, resolution, depth_levels, log_colour, computation_mode, and the
%   optional min_depth, max_search_depth and reference: as GENERATE_FRAME's
% Output
%   value_map  resolution(2)-by-resolution(1) array of continuous escape depths,
%              iterations, or log(depth + 1) if log_colour; NaN for the interior and
%              for escapes past the frame's colour range
%
% See also GENERATE_FRAME, SMOOTH_DEPTH, FRAME_RGB, SHOW_FRAME

    [~, value_map] = generate_frame(width, center, resolution, depth_levels, ...
        log_colour, computation_mode, varargin{:});
end
