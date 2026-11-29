function key = render_keyframe(plan, level, movie_center, depth_levels, extra_levels, ...
    computation_mode, search_cap, reference)
% RENDER_KEYFRAME  Compute one keyframe of a zoom movie: its continuous and integer depths.
%   key = render_keyframe(plan, level, movie_center, depth_levels, extra_levels, ...
%       computation_mode, search_cap, reference)
%
%   Keyframe level of KEYFRAME_PLAN's plan is GENERATE_FRAME's frame of the movie
%   centre, key_extent * key_widths(level) wide, at key_resolution points, with both
%   its maps, the integer depths and the continuous ones, nu, not log-scaled, for
%   KEYFRAME_FRAME to cut each frame's colours from. It is computed for depth_levels
%   + extra_levels levels, past its own shallowest escape, since the frames cut from it
%   are narrower and their shallowest escapes deeper: a frame colours depth_levels
%   levels past its own (GENERATE_FRAME's cut), and the keyframe must hold them. The
%   narrowest frame whose base it is (KEYFRAME_PLAN) is wider than the next keyframe,
%   and so holds the keyframe's samples within that width, whose least depths bound the
%   frame's; if they are more than extra_levels past the keyframe's own, in nu or in
%   the integer depth, the keyframe is computed again with enough. If nothing within
%   that width escapes in the levels computed, more are computed, up to 8 *
%   depth_levels more, past which it is taken as the interior. So that the keyframe
%   is seldom computed twice, a probe an eighth as fine across and down, about a
%   sixtieth of the work, is computed first, the same way, and the keyframe then for
%   the levels the probe needed and 2 more, its least depth passed to GENERATE_FRAME as
%   the guess at the keyframe's (min_depth), which spares the GPU path its search; a
%   keyframe whose probe would be under 16 points across or down has none. The search
%   cap, if empty, is DEFAULT_SEARCH_DEPTH of that narrowest frame, the most any frame
%   cut from it would have.
%
% Inputs
%   plan              struct from KEYFRAME_PLAN
%   level             keyframe number in the plan
%   movie_center      the movie's centre, a complex scalar or decimal text (CENTER_PARTS)
%   depth_levels      how far past a frame's shallowest escape to colour, iterations
%   extra_levels      levels to compute past that, a first guess, non-negative
%   computation_mode  'cpu' or 'gpu'
%   search_cap        hard cap on the search for the shallowest escape, step index, or
%                     empty for the default above
%   reference         the centre's orbit for a deep keyframe (REFERENCE_ORBIT), or empty
% Output
%   key  struct: level; nu and depth, key_resolution(2)-by-key_resolution(1) arrays of
%        the continuous and integer depths, NaN for the interior and past the
%        keyframe's own cut, gpuArrays on the GPU; extra_levels, the levels computed
%        past depth_levels; rise, the most the narrowest frame's least depths can lie
%        past the keyframe's
%
% See also KEYFRAME_PLAN, KEYFRAME_FRAME, KEYFRAME_RENDERER, GENERATE_FRAME

    n_keys = numel(plan.key_widths);
    inner_width = plan.key_widths(min(level + 1, n_keys));  % the narrowest frame's width
    if isempty(search_cap)
        search_cap = default_search_depth(inner_width);
    end
    width = plan.key_extent * plan.key_widths(level);
    resolution = plan.key_resolution;
    inner = inner_width / plan.key_widths(level) / plan.key_extent;  % of the keyframe
    extra_levels = max(ceil(extra_levels), 0);
    most_levels = 8 * depth_levels + extra_levels;  % past this, an empty middle is interior
    % first a probe, an eighth as fine across and down, a sixtieth of the work, for the
    % levels needed and the least depth, which spares the keyframe a second computation
    % and GENERATE_FRAME's search for its first escape
    least = [];
    probe = ceil((resolution - 1) / 8) + 1;
    if all(probe >= 16)
        probe = probe + 1 - mod(probe, 2);  % odd, as the keyframe's, so a point is central
        [extra_levels, least] = enough_levels(width, movie_center, probe, inner, ...
            depth_levels, extra_levels, most_levels, computation_mode, [], search_cap, ...
            reference);
        extra_levels = extra_levels + 2;  % the probe misses the keyframe's least depths
    end
    [extra_levels, ~, depth, nu, rise] = enough_levels(width, movie_center, resolution, ...
        inner, depth_levels, extra_levels, most_levels, computation_mode, least, ...
        search_cap, reference);
    if strcmp(computation_mode, 'gpu') && canUseGPU()
        nu = gpuArray(nu);
        depth = gpuArray(depth);
    end
    key = struct('level', level, 'nu', nu, 'depth', depth, 'extra_levels', extra_levels, ...
        'rise', rise);
end

function [extra_levels, least, depth, nu, rise] = enough_levels(width, movie_center, ...
    resolution, inner, depth_levels, extra_levels, most_levels, computation_mode, ...
    least, search_cap, reference)
% ENOUGH_LEVELS  Compute a keyframe's maps, again with more levels until they are enough.
%   The samples within inner of the keyframe's width about its centre are the narrowest
%   frame's; rise is how far their least depths, continuous and integer, lie past the
%   keyframe's, and the maps are computed until extra_levels is at least that, or
%   most_levels. least is the keyframe's least integer depth, a guess at it on input.
    cols = abs((1:resolution(1)) - (resolution(1) + 1) / 2) <= inner * (resolution(1) - 1) / 2;
    rows = abs((1:resolution(2)) - (resolution(2) + 1) / 2) <= inner * (resolution(2) - 1) / 2;
    while true
        [depth, nu] = generate_frame(width, movie_center, resolution, ...
            depth_levels + extra_levels, false, computation_mode, least, search_cap, ...
            reference);
        least = min(depth(:));
        inner_nu = nu(rows, cols);
        inner_depth = depth(rows, cols);
        if all(isnan(inner_nu), 'all') && any(~isnan(nu), 'all') && ...
                extra_levels < most_levels
            % nothing in the middle escapes within the levels computed: it escapes past
            % them, or not at all, inside the set; compute more to tell
            rise = 2 * extra_levels + depth_levels;
        else
            rise = max([min(inner_nu(:)) - min(nu(:)), ...
                min(inner_depth(:)) - least, 0]);
        end
        if ~(rise > extra_levels)
            break
        end
        extra_levels = min(ceil(rise) + 2, most_levels);
    end
end
