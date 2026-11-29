function rgb = keyframe_frame(keys, plan, k, depth_levels, colour_mode, cmap_name)
% KEYFRAME_FRAME  A zoom movie's frame k, cut from its keyframes and coloured as FRAME_RGB would.
%   rgb = keyframe_frame(keys, plan, k, depth_levels, colour_mode, cmap_name)
%
%   Frame k of KEYFRAME_PLAN's plan is cut from keyframe base(k), with the next keyframe,
%   denser on the frame, laid over the middle, where it covers it, and the one after
%   that faded in over the second half of the way to the next keyframe (phase(k) from
%   1/2 to 1), so that every pixel's colour moves smoothly from frame to frame, and
%   frame k is the same whichever side of a keyframe's width it falls. Over the middle
%   of a keyframe the next one has weight 1, falling smoothly (a smoothstep) to 0 at
%   its edge, over the outer tenth of its half-width, a band that narrows to nothing as
%   the frame narrows to that keyframe's width, when it covers the whole frame; the
%   keyframe faded in weighs its own band times its fade. Each frame pixel is the mean
%   colour over its footprint, the square of plane it covers, of each keyframe's
%   samples, each taken as a cell of the plane (AREA_MEAN), as FRAME_RGB colours a frame:
%   the samples are coloured first, then averaged. Interior points, NaN, are black, so a
%   pixel on the edge of the set blends its escapes' colours with black as there. The
%   base keyframe gives the frame 2 to 4 times density samples a pixel, across and down
%   (KEYFRAME_PLAN); the next one would give 4 to 8 times, and the one after 8 to 16,
%   more than a pixel needs, so of those every second and every fourth sample is taken,
%   across and down, which keeps every layer at 2 to 4 times density and cuts the work.
%
%   The colours are FRAME_RGB's colours of the frame at its own width: from its samples,
%   those under any of its pixels, in each keyframe used, which give its least
%   continuous depth nu_min and its least integer depth m, the cut of GENERATE_FRAME is
%   taken: a sample past min(nu_min + depth_levels, m + depth_levels + 1.5) is NaN in
%   'smooth' mode, and one past m + depth_levels - 1 in 'layered' mode. The values,
%   log(max(nu, 0) + 1) or log(depth + 1), are coloured as DEPTH_TO_RGB colours them,
%   stretched from their least to their most over the frame's samples, through
%   ESCAPE_COLORMAP(cmap_name, n), n from COLOUR_SCALE of the frame's values: of the
%   integer depths that occur under the frame in any layer, or of the base keyframe's
%   continuous ones under it, every fourth one across and down. So the colour limits
%   move with the frame, as they do frame by frame, and a keyframe's own wider range
%   does not show.
%
%   The keyframes' arrays may be gpuArrays, and the frame is then made on the GPU, in
%   about 0.07 s at 1100x600 on an RTX 4080.
%
% Inputs
%   keys          struct array of the keyframes the frame needs, base(k) to base(k) + 2
%                 or the last, in any order, with more allowed: level, the keyframe's
%                 number in the plan; nu and depth, its continuous and integer escape
%                 depths, key_resolution(2)-by-key_resolution(1), NaN for the interior
%                 and past its own cut (RENDER_KEYFRAME)
%   plan          struct from KEYFRAME_PLAN
%   k             frame number
%   depth_levels  how far past the shallowest escape to colour, iterations
%   colour_mode   'smooth' or 'layered' (FRAME_VALUES)
%   cmap_name     name of the escapes' colormap function, char (ESCAPE_COLORMAP)
% Output
%   rgb  resolution(2)-by-resolution(1)-by-3 truecolor image, double in [0, 1], on the
%        CPU, ready for IM2FRAME
%
% See also KEYFRAME_PLAN, RENDER_KEYFRAME, KEYFRAME_RENDERER, FRAME_RGB, DEPTH_TO_RGB,
%          COLOUR_SCALE

    band = 0.1;  % the width of a keyframe's blend band, a fraction of its half-width
    width = plan.frame_widths(k);
    base = plan.base(k);
    n_keys = numel(plan.key_widths);
    fade = smooth_step((plan.phase(k) - 1 / 2) * 2);  % 0 to 1 over the second half
    layers = struct('level', base, 'band', 0, 'weight', 1, 'step', 1);
    if base < n_keys
        layers(2) = struct('level', base + 1, 'band', band * (1 - fade), 'weight', 1, ...
            'step', 2);
    end
    if base + 1 < n_keys && fade > 0
        % every other sample across and down: still 4 or more a pixel
        layers(3) = struct('level', base + 2, 'band', band, 'weight', fade, 'step', 4);
    end

    % each layer's crop of its keyframe, and the frame pixels it covers
    for i = 1:numel(layers)
        key = keys([keys.level] == layers(i).level);
        layers(i).cut = crop_layer(plan, key, width, layers(i).level, i == 1, ...
            layers(i).step);
    end

    % the frame's cut, from the least depths of its samples, and the depths it is
    % coloured by: the continuous ones in 'smooth' mode, the integer ones in 'layered'
    nu_min = Inf;
    least = Inf;
    for i = 1:numel(layers)
        nu_min = min(nu_min, masked_min(layers(i).cut.nu, layers(i).cut.pen));
        least = min(least, masked_min(layers(i).cut.depth, layers(i).cut.pen));
    end
    if strcmp(colour_mode, 'layered')
        field = 'depth';
        lowest = least;
        cut_at = max(least, ceil(least + depth_levels) - 1);
    else
        field = 'nu';
        lowest = nu_min;
        cut_at = min(nu_min + depth_levels, least + depth_levels + 1.5);
    end
    highest = -Inf;  % the deepest depth within the cut
    for i = 1:numel(layers)
        depths = layers(i).cut.(field) - layers(i).cut.pen{1} - layers(i).cut.pen{2}';
        depths(~(depths <= cut_at)) = -Inf;
        highest = max(highest, gather(max(depths, [], 'all')));
    end
    % the values coloured are log(max(depth, 0) + 1), stretched from low to high
    low = log(max(lowest, 0) + 1);
    high = log(max(highest, 0) + 1);
    n_colours = colour_rows(layers, field, cut_at, least);
    cmap = single([escape_colormap(cmap_name, n_colours); 0, 0, 0]);  % then the interior
    if isa(layers(1).cut.nu, 'gpuArray')
        cmap = gpuArray(cmap);
    end
    scale = 0;  % rows per unit of value
    if high > low
        scale = (n_colours - 1) / (high - low);
    end

    % colour each layer's samples, average them over each pixel, and lay them in order
    cut = layers(1).cut;
    rgb = area_mean(colour_samples(cut.(field), cut_at, low, scale, cmap), ...
        cut.row_edges, cut.col_edges);
    for i = 2:numel(layers)
        cut = layers(i).cut;
        layer = area_mean(colour_samples(cut.(field), cut_at, low, scale, cmap), ...
            cut.row_edges, cut.col_edges);
        alpha = layers(i).weight * blend_weight(plan, width, layers(i).level, ...
            layers(i).band, cut.rows, cut.cols);
        rgb(cut.rows, cut.cols, :) = rgb(cut.rows, cut.cols, :) .* (1 - alpha) + ...
            layer .* alpha;
    end
    rgb = min(max(double(gather(rgb)), 0), 1);  % single sums can stray past 1 by a hair
end

function cut = crop_layer(plan, key, width, level, whole, step)
% CROP_LAYER  The samples of a keyframe under a frame's pixels, and where those pixels lie.
%   The frame's pixel footprints' edges are put in the keyframe's cell coordinates,
%   0 at the outer edge of its first cell and n at that of its last, n cells; the
%   pixels kept are, for the base layer (whole), all of them, and otherwise those whose
%   centres lie inside the keyframe's width, where it is blended in. With step 2,
%   every other sample of the keyframe is taken, across and down, the first and last
%   among them (key_resolution is odd), so the grid spans the same width.
    resolution = plan.resolution;
    n = (plan.key_resolution - 1) / step + 1;
    nu = key.nu(1:step:end, 1:step:end);
    depth = key.depth(1:step:end, 1:step:end);
    key_width = plan.key_widths(level);
    % frame pixel spacing over keyframe sample spacing, across and down (FRAME_GRID)
    across = (width / (resolution(1) - 1)) / (plan.key_extent * key_width / (n(1) - 1));
    frame_height = width * resolution(2) / resolution(1);
    grid_height = plan.key_extent * key_width * n(2) / n(1);
    down = (frame_height / (resolution(2) - 1)) / (grid_height / (n(2) - 1));
    col_edges = n(1) / 2 + ((0:resolution(1)) - resolution(1) / 2) * across;
    row_edges = n(2) / 2 + ((0:resolution(2))' - resolution(2) / 2) * down;
    if whole
        cols = 1:resolution(1);
        rows = 1:resolution(2);
    else
        % pixel centres within the keyframe's half-width, across and down
        reach = key_width / width * (resolution - 1) / 2;
        cols = find(abs((1:resolution(1)) - (resolution(1) + 1) / 2) < reach(1));
        rows = find(abs((1:resolution(2)) - (resolution(2) + 1) / 2) < reach(2));
    end
    col_edges = min(max(col_edges(cols(1):cols(end) + 1), 0), n(1));
    row_edges = min(max(row_edges(rows(1):rows(end) + 1), 0), n(2));
    % the cells those edges cross
    first_col = floor(col_edges(1)) + 1;
    last_col = max(ceil(col_edges(end)), first_col);
    first_row = floor(row_edges(1)) + 1;
    last_row = max(ceil(row_edges(end)), first_row);
    first_col = min(first_col, n(1));
    first_row = min(first_row, n(2));
    % the crop is widened to a multiple of 64 samples, so that frame after frame its
    % size, and the size of every array made from it, recurs, and the GPU reuses their
    % memory rather than allocating it anew; outside, pen is Inf, to leave its samples
    % out of the frame's least and most values
    [crop_rows, row_pen] = widened(first_row, last_row, n(2));
    [crop_cols, col_pen] = widened(first_col, last_col, n(1));
    if isa(nu, 'gpuArray')
        row_pen = gpuArray(row_pen);
        col_pen = gpuArray(col_pen);
    end
    cut = struct('rows', rows, 'cols', cols, ...
        'row_edges', row_edges - (crop_rows(1) - 1), ...
        'col_edges', col_edges - (crop_cols(1) - 1), ...
        'nu', nu(crop_rows, crop_cols), 'depth', depth(crop_rows, crop_cols), ...
        'pen', {{row_pen, col_pen}});
end

function [range, pen] = widened(first, last, n)
% WIDENED  The range first:last widened about itself to a multiple of 64 within 1:n, and
%   pen, 0 over first:last and Inf over the rest of it, a column.
    quantum = 64;
    span = min(ceil((last - first + 1) / quantum) * quantum, n);
    start = max(1, min(first - floor((span - (last - first + 1)) / 2), n - span + 1));
    range = start:start + span - 1;
    pen = inf(span, 1);
    pen(first - start + 1:last - start + 1) = 0;
end

function colours = colour_samples(depths, cut_at, low, scale, cmap)
% COLOUR_SAMPLES  Colour a layer's depths as DEPTH_TO_RGB colours their values, with the
%   frame's cut and limits: the value log(max(depth, 0) + 1) at row round((value - low)
%   * scale + 1) of cmap, kept within its escape rows, and a depth past cut_at, or NaN,
%   the last row, the interior's. On the GPU in one kernel (ARRAYFUN).
    n_colours = size(cmap, 1) - 1;
    if isa(depths, 'gpuArray')
        index = arrayfun(@sample_row, depths, cut_at, low, scale, n_colours);
    else
        index = min(max(round((log(max(depths, 0) + 1) - low) * scale + 1), 1), n_colours);
        index(~(depths <= cut_at)) = n_colours + 1;
    end
    colours = reshape(cmap(index(:), :), [size(depths), 3]);
end

function row = sample_row(depth, cut_at, low, scale, n_colours)
% SAMPLE_ROW  COLOUR_SAMPLES' row for one depth, for ARRAYFUN.
    if depth <= cut_at
        row = min(max(round((log(max(depth, 0) + 1) - low) * scale + 1), 1), n_colours);
    else
        row = n_colours + 1;
    end
end

function alpha = blend_weight(plan, width, level, band, rows, cols)
% BLEND_WEIGHT  A keyframe's weight over the frame's pixels rows and cols: 1 inside, a
%   smoothstep down to 0 at its edge over band of its half-width, by the larger of a
%   pixel's distances from the centre across and down (the keyframe's shape).
    resolution = plan.resolution;
    scale = width / plan.key_widths(level) * 2 ./ (resolution - 1);
    across = abs(cols - (resolution(1) + 1) / 2) * scale(1);
    down = abs(rows' - (resolution(2) + 1) / 2) * scale(2);
    distance = max(across, down);  % 1 on the keyframe's edge
    if band > 0
        alpha = smooth_step((1 - distance) / band);
    else
        alpha = double(distance < 1);
    end
end

function y = smooth_step(x)
% SMOOTH_STEP  0 below 0, 1 above 1, and 3x^2 - 2x^3 between.
    x = min(max(x, 0), 1);
    y = x .^ 2 .* (3 - 2 * x);
end

function means = area_mean(samples, row_edges, col_edges)
% AREA_MEAN  The mean of piecewise-constant samples over each of a grid of rectangles.
%   Sample (i, j) is the constant value of cell [i - 1, i] by [j - 1, j]; rectangle
%   (p, q) spans row_edges(p) to row_edges(p + 1) and col_edges(q) to col_edges(q + 1),
%   within the samples. Its mean is the integral over it over its area, from the
%   samples' cumulative sums, read between cell edges linearly, which is exact.
    means = mean_along(samples, row_edges(:), 1);
    means = mean_along(means, col_edges(:), 2);
end

function means = mean_along(samples, edges, dim)
% MEAN_ALONG  AREA_MEAN along one dimension, dim 1 or 2.
    if dim == 2
        samples = permute(samples, [2, 1, 3]);
    end
    n = size(samples, 1);
    sums = cumsum(samples, 1);
    sums = [zeros(1, size(sums, 2), size(sums, 3), 'like', sums); sums];
    edges = min(max(edges, 0), n);
    cell_index = min(floor(edges), n - 1);
    fraction = edges - cell_index;
    integral = sums(cell_index + 1, :, :) .* (1 - fraction) + ...
        sums(cell_index + 2, :, :) .* fraction;
    lengths = diff(edges);
    lengths(lengths <= 0) = Inf;  % outside the samples: 0, given weight 0
    means = diff(integral, 1, 1) ./ lengths;
    if dim == 2
        means = permute(means, [2, 1, 3]);
    end
end

function least = masked_min(map, pen)
% MASKED_MIN  The least of map over the crop's own rows and columns, pen's zeros, on the
%   CPU; NaN ignored.
    least = gather(min(map + pen{1} + pen{2}', [], 'all'));
end

function n_colours = colour_rows(layers, field, cut_at, least)
% COLOUR_ROWS  COLOUR_SCALE's colormap length for the frame's values. A layered frame's
%   values are its integer depths' logs, and its length rests on which depths occur, the
%   deepest two above all, which a sparser sample can miss, so they are counted in every
%   layer, under the frame; a continuous frame's values are spread so finely that the
%   base layer, which spans the whole frame, every fourth sample across and down, at
%   least one every two pixels, gives the same length, its most, 4096.
    if ~isfinite(least)
        n_colours = 1;  % nothing escapes: every sample is the interior's
    elseif strcmp(field, 'depth')
        depths = least:cut_at;
        found = false(size(depths));
        for i = 1:numel(layers)
            pen = layers(i).cut.pen;
            counts = histcounts(layers(i).cut.depth + pen{1} + pen{2}', ...
                [depths - 0.5, depths(end) + 0.5]);
            found = found | gather(counts) > 0;
        end
        n_colours = colour_scale(log(depths(found) + 1));
    else
        pen = layers(1).cut.pen;
        nu = layers(1).cut.nu(1:4:end, 1:4:end) + pen{1}(1:4:end) + pen{2}(1:4:end)';
        nu(~(nu <= cut_at)) = nan;
        n_colours = gather(colour_scale(log(max(nu, 0) + 1)));
    end
end
