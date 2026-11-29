function value_map = frame_values(width, center, resolution, depth_levels, colour_mode, ...
    computation_mode, varargin)
% FRAME_VALUES  The values a frame is coloured by, in a colour mode: smooth or layered.
%   value_map = frame_values(width, center, resolution, depth_levels, colour_mode, ...
%       computation_mode)
%   value_map = frame_values(..., min_depth, max_search_depth, reference)
%
%   The frame's escape depths on a log scale, log(depth + 1), as GENERATE_FRAME returns
%   them with log_colour on, in one of the two colour modes of MANDELBROT_GUI's Colours
%   menu. 'smooth' gives the continuous depths, GENERATE_FRAME's second output
%   (SMOOTH_DEPTH), so the colours run without contours; 'layered' gives the integer
%   depths, its first output, so each escape step is a band of one colour, as the
%   explorer coloured every frame before the continuous depths. In either mode the
%   values are coloured through a colormap stretched over the frame's range of them
%   (SHOW_FRAME, DEPTH_TO_RGB). In 'layered' mode GENERATE_FRAME is called with one
%   output, so the continuous depths are not computed. MANDELBROT_GUI and EXPLORE_CLICK
%   draw it, and Make Movie colours it (FRAME_RGB). It takes GENERATE_FRAME's other
%   inputs, in the same order and with the same defaults, and the frame is computed
%   the same way, on the same path; see GENERATE_FRAME for which pixels each map holds
%   and how the smooth map's colour range stays steady from frame to frame of a zoom.
%
% Inputs
%   width, center, resolution, depth_levels, computation_mode, and the optional
%   min_depth, max_search_depth and reference: as GENERATE_FRAME's
%   colour_mode  'smooth' or 'layered', char or string (COLOUR_MODES)
% Output
%   value_map  resolution(2)-by-resolution(1) array of log(depth + 1), the depth
%              continuous ('smooth', log(max(nu, 0) + 1)) or an integer ('layered');
%              NaN for the interior, and for escapes past the frame's colour range
%
% See also GENERATE_FRAME, SMOOTH_DEPTH, FRAME_RGB, SHOW_FRAME, COLOUR_MODES

    if strcmp(colour_mode, 'layered')
        value_map = generate_frame(width, center, resolution, depth_levels, true, ...
            computation_mode, varargin{:});
    elseif strcmp(colour_mode, 'smooth')
        [~, value_map] = generate_frame(width, center, resolution, depth_levels, true, ...
            computation_mode, varargin{:});
    else
        error('frame_values:invalid_colour_mode', ...
            'colour_mode must be ''smooth'' or ''layered''.');
    end
end
