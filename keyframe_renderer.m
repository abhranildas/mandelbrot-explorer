function render_frame = keyframe_renderer(plan, movie_center, depth_levels, colour_mode, ...
    computation_mode, search_cap, cmap_name, reference, batch)
% KEYFRAME_RENDERER  Make Movie's frame k, cut from keyframes, as a function of k.
%   render_frame = keyframe_renderer(plan, movie_center, depth_levels, colour_mode, ...
%       computation_mode, search_cap, cmap_name, reference, batch)
%
%   Returns a function that makes frame k of KEYFRAME_PLAN's plan, KEYFRAME_FRAME's
%   frame, computing the keyframes it needs (RENDER_KEYFRAME) when first asked for
%   them, and keeping them, and those after them, until a frame no longer needs them:
%   a frame needs its base keyframe and the two after it. Called for frames 1, 2, 3,
%   ... in turn, as WRITE_MOVIE calls it in the client, it computes each keyframe once,
%   and holds at most batch + 2 of them; called in any other order it still gives the
%   same frames, computing a keyframe again if need be. When a keyframe is missing it
%   computes it and the batch - 1 after it, in a parfor loop if batch is more than 1,
%   as on the CPU, where each worker computes one; on the GPU, which one keyframe fills,
%   batch is 1 and they are computed in the client. Each keyframe is computed for as
%   many levels past depth_levels as the last one needed, half as many again and two
%   more, at least 4, which RENDER_KEYFRAME raises if that is too few. The function
%   holds its keyframes between calls, so it must be called in the client, not on
%   parfor workers; until its first call it holds plain values only.
%
% Inputs
%   plan              struct from KEYFRAME_PLAN
%   movie_center      the movie's centre, a complex scalar or decimal text (CENTER_PARTS)
%   depth_levels      how far past a frame's shallowest escape to colour, iterations
%   colour_mode       'smooth' or 'layered' (FRAME_VALUES)
%   computation_mode  'cpu' or 'gpu'
%   search_cap        hard cap on the search for the shallowest escape, step index, or
%                     empty for RENDER_KEYFRAME's default
%   cmap_name         name of the escapes' colormap function, char (ESCAPE_COLORMAP)
%   reference         the centre's orbit for the deep keyframes (REFERENCE_ORBIT), or
%                     empty to have each deep keyframe compute it
%   batch             keyframes computed at once when one is missing, a positive integer
% Output
%   render_frame      function handle, k -> the RGB image of frame k, resolution(2) by
%                     resolution(1) by 3, double in [0, 1]
%
% See also KEYFRAME_PLAN, KEYFRAME_FRAME, RENDER_KEYFRAME, WRITE_MOVIE, MANDELBROT

    keys = [];  % the keyframes held, a struct array from RENDER_KEYFRAME once there are any
    rise = 0;  % the levels the last keyframe computed needed past depth_levels
    n_keys = numel(plan.key_widths);
    render_frame = @frame;

    function rgb = frame(k)
        needed = plan.base(k):min(plan.base(k) + 2, n_keys);
        if ~isempty(keys)
            keys = keys([keys.level] >= needed(1));  % no later frame needs the others
        end
        held = [];
        if ~isempty(keys)
            held = [keys.level];
        end
        missing = setdiff(needed, held);
        if ~isempty(missing)
            levels = missing(1):min(missing(1) + batch - 1, n_keys);
            levels = setdiff(union(levels, missing), held);
            compute(levels);
        end
        rgb = keyframe_frame(keys, plan, k, depth_levels, colour_mode, cmap_name);
    end

    function compute(levels)
        guess = max(4, ceil(1.5 * rise) + 2);
        if isscalar(levels) || batch == 1
            for level = levels
                key = render_keyframe(plan, level, movie_center, depth_levels, guess, ...
                    computation_mode, search_cap, reference);
                keys = [keys, key];  %#ok<AGROW> one keyframe at a time
                rise = key.rise;
                guess = max(4, ceil(1.5 * rise) + 2);
            end
            return
        end
        computed = render_batch(plan, levels, movie_center, depth_levels, guess, ...
            computation_mode, search_cap, reference);
        keys = [keys, computed{:}];
        rise = computed{end}.rise;
    end
end

function computed = render_batch(plan, levels, movie_center, depth_levels, guess, ...
    computation_mode, search_cap, reference)
% RENDER_BATCH  RENDER_KEYFRAME for each of levels, in a parfor loop: a cell array of keys.
%   A local function, not a nested one, so that the parfor loop sends the workers these
%   plain values only.
    computed = cell(1, numel(levels));
    parfor i = 1:numel(levels)
        computed{i} = render_keyframe(plan, levels(i), movie_center, depth_levels, ...
            guess, computation_mode, search_cap, reference);
    end
end
