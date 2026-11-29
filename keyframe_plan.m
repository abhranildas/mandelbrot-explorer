function plan = keyframe_plan(widths, resolution, density, ratio)
% KEYFRAME_PLAN  The keyframes a zoom movie's frames are cut from, and which frame uses which.
%   plan = keyframe_plan(widths, resolution, density)
%   plan = keyframe_plan(widths, resolution, density, ratio)
%
%   A zoom movie's frames share one centre and narrow geometrically (MOVIE_WIDTHS), so
%   a frame shows the middle of every wider frame, magnified. Instead of computing
%   every frame, Make Movie computes keyframes, one each time the width falls by ratio,
%   2 by default, each at more pixels than a frame, and cuts every frame from them
%   (KEYFRAME_FRAME), the standard way of rendering fractal zoom videos. Keyframe l is
%   key_widths(l) wide in the frame's aspect: key_widths(1) is the first frame's
%   width, each one after it ratio times narrower, and the last is the last frame's
%   width, however much narrower than the one before it that is, so the movie ends on
%   exactly its target view, as it starts on exactly its first. Keyframes are
%   computed on a grid of key_resolution points, the same for all of them, that spans
%   key_extent * key_widths(l), a little more than the keyframe's width, so that the
%   footprint of every pixel of a frame key_widths(l) wide, half a pixel past its
%   centre at the edge, lies inside the keyframe's sample cells. Its samples are
%   ratio * density times closer together than that frame's pixels, across and down.
%
%   Frame k is cut from keyframe base(k), the narrowest one at least as wide as the
%   frame, so the keyframe covers the frame, at at least density samples per pixel
%   across and down, since the frame is less than ratio times narrower than that
%   keyframe: density 2 is as dense as the 2-by-2 supersampling of a directly computed
%   frame (MOVIE_SUPERSAMPLING). The next keyframe, ratio times narrower and so ratio
%   times denser on the frame, is laid over the middle of the frame, and phase(k), from
%   0 for a frame as wide as its base keyframe to 1 for one as wide as the next, says
%   how far the frame is along to the next keyframe, which KEYFRAME_FRAME uses to fade
%   one keyframe into the next, so that a frame never jumps when its base keyframe
%   changes. A frame exactly as wide as a keyframe takes that keyframe as its base.
%
% Inputs
%   widths      1-by-n_frames frame widths, complex-plane units, narrowing (MOVIE_WIDTHS)
%   resolution  frame size [width height], pixels, each at least 2
%   density     least samples per frame pixel, across and down, a positive integer
%   ratio       optional, default 2: how much narrower each keyframe is than the one
%               before it, more than 1
% Output
%   plan  struct:
%         frame_widths    widths, as given
%         resolution      resolution, as given
%         key_widths      1-by-n_keys keyframe widths, complex-plane units, widest first
%         key_extent      width of the computed grid over the keyframe's width, a bit
%                         more than 1
%         key_resolution  [width height] of every keyframe's grid, points
%         base            1-by-n_frames keyframe number each frame is cut from
%         phase           1-by-n_frames, in [0, 1): how far the frame is along from its
%                         base keyframe's width to the next keyframe's, on a log scale;
%                         0 when the base keyframe is the last
%         density         density, as given
%         ratio           ratio, as given
%
% See also KEYFRAME_FRAME, KEYFRAME_RENDERER, MOVIE_WIDTHS, FRAME_GRID

    if nargin < 4
        ratio = 2;
    end
    if ~(isvector(widths) && all(widths > 0) && all(diff(widths) < 0)) || ...
            ~(numel(resolution) == 2 && all(resolution >= 2)) || ~(density > 0) || ...
            ~(ratio > 1)
        error('keyframe_plan:invalid_input', ['widths must narrow, resolution be at ', ...
            'least 2 by 2, density be positive and ratio more than 1.']);
    end
    widths = reshape(widths, 1, []);
    first = widths(1);
    last = widths(end);
    % widest first, a ratio apart, down to the last frame's width; one keyframe only
    % a hair wider than the last frame is left out
    n_geometric = floor(log(first / last) / log(ratio) * (1 - 1e-12)) + 1;
    key_widths = [first * ratio .^ -(0:n_geometric - 1), last];

    % the grid of a keyframe of width 1: points 1 / (ratio * density) of a frame pixel
    % apart, one more than a multiple of 4, so one lies at the centre and every second
    % or fourth one makes a grid of the same width (KEYFRAME_FRAME), past the frame's
    % edge pixels' footprints, half a pixel beyond their centres
    samples = ratio * density;  % samples per pixel of a frame as wide as the keyframe
    pixel = 1 / (resolution(1) - 1);  % across, in keyframe widths
    step = pixel / samples;
    n_x = 4 * ceil(((1 + pixel) / step - 1) / 4) + 1;  % cells reach half a pixel out
    key_extent = step * (n_x - 1);
    % down: the frame's height, resolution(2) / resolution(1) keyframe widths, and its
    % rows' spacing; FRAME_GRID makes the grid key_extent * n_y / n_x tall
    height = resolution(2) / resolution(1);
    row = height / (resolution(2) - 1);
    n_y = 1;
    while true
        n_y = n_y + 4;
        grid_height = key_extent * n_y / n_x;
        row_step = grid_height / (n_y - 1);
        if row_step <= row / samples && grid_height / 2 + row_step / 2 >= (height + row) / 2
            break
        end
    end

    % each frame's base keyframe: the narrowest at least as wide as it
    n_frames = numel(widths);
    base = zeros(1, n_frames);
    phase = zeros(1, n_frames);
    for k = 1:n_frames
        base(k) = find(key_widths >= widths(k) * (1 - 1e-12), 1, 'last');
        if base(k) < numel(key_widths)
            phase(k) = log(key_widths(base(k)) / widths(k)) / ...
                log(key_widths(base(k)) / key_widths(base(k) + 1));
        end
    end
    phase = max(phase, 0);
    plan = struct('frame_widths', widths, 'resolution', double(resolution), ...
        'key_widths', key_widths, 'key_extent', key_extent, ...
        'key_resolution', [n_x, n_y], 'base', base, 'phase', phase, ...
        'density', density, 'ratio', ratio);
end
