function golden = golden_harness(mode, golden_file)
% GOLDEN_HARNESS  Capture or replay golden outputs for the cleanup checks.
%   golden = golden_harness('capture', golden_file)
%   golden = golden_harness('replay', golden_file)
%
%   Calls the compute core directly, never through the GUI,
%   and either saves the outputs to GOLDEN_FILE ('capture') or reloads it and
%   asserts isequal against a fresh run ('replay'). The repo draws no random
%   numbers, so no seeding is needed.
%
%   Entry points (CLEANUP_TODO.md section 1):
%     generate_frame    CPU path, several fixed frames, log colour on and off
%     escape kernel     CPU arrayfun over a fixed grid
%     pixel -> complex  COMPLEX_AT_PIXEL at a fixed set of pixel coordinates
%     generate_frame    GPU path, only when canUseGPU() is true
%
%   Not covered: the GUI and the explore-mode callbacks, which
%   need a live figure. Their Stage 2 edits are verified by pattern check.
%
% Inputs
%   mode         'capture' or 'replay'
%   golden_file  path to a .mat file to write to / read from
% Output
%   golden  struct of checksums of every entry point's output
%
% See also CANON, CHECK_STAGE1

addpath(fileparts(fileparts(mfilename('fullpath'))));

% Frames that each contain escaping pixels (a frame wholly inside the set
% never terminates on the original code). {center, width, resolution}
frames = {
    -0.5 + 0i,       3,     [60 40]
    -0.75 + 0.1i,    0.05,  [48 48]
    -0.840018751752592 + 0.224304941677260i, 1e-6, [40 30]
    };
depth_levels = 50;

for k = 1:size(frames, 1)
    for log_colour = [0 1]
        d = generate_frame(frames{k, 2}, frames{k, 1}, frames{k, 3}, ...
            depth_levels, log_colour, 'cpu', 0);
        golden.(sprintf('cpu_frame%d_log%d', k, log_colour)) = summarize(d);
    end
end

[x, y] = meshgrid(linspace(-2, 0.5, 30), linspace(-1.2, 1.2, 25));
for log_colour = [0 1]
    d = arrayfun(@(a, b) escape_kernel(a, b, 200, log_colour), x, y);
    golden.(sprintf('kernel_log%d', log_colour)) = summarize(d);
end

golden.pixel_to_complex = pixel_checksum();

if canUseGPU()
    for k = 1:size(frames, 1)
        d = generate_frame(frames{k, 2}, frames{k, 1}, frames{k, 3}, ...
            depth_levels, 1, 'gpu', 0);
        golden.(sprintf('gpu_frame%d', k)) = summarize(d);
    end
else
    warning('golden_harness:noGPU', 'No usable GPU -- GPU entry points skipped.');
end

if strcmp(mode, 'capture')
    save(golden_file, 'golden');
elseif strcmp(mode, 'replay')
    ref = load(golden_file, 'golden');
    names = union(fieldnames(ref.golden), fieldnames(golden));
    bad = {};
    for k = 1:numel(names)
        if ~isfield(ref.golden, names{k}) || ~isfield(golden, names{k}) ...
                || ~isequaln(ref.golden.(names{k}), golden.(names{k}))
            bad{end + 1} = names{k}; %#ok<AGROW>
        end
    end
    assert(isempty(bad), 'golden_harness:mismatch', ...
        'golden output changed in: %s', strjoin(bad, ', '));
    fprintf('golden_harness replay: all %d entries identical\n', numel(names));
else
    error('golden_harness:mode', 'mode must be ''capture'' or ''replay''');
end
end

function s = summarize(d)
% Size, NaN count, and two order-fixed checksums of a numeric array.
d = double(gather(d));
s = [size(d), nnz(isnan(d)), sum(d(:), 'omitnan'), sum(d(:).^2, 'omitnan')];
end

function d = escape_kernel(a, b, max_depth, log_colour)
% Indirection so the kernel's file name is stated in one place.
d = escape_depth(a, b, max_depth, log_colour);
end

function s = pixel_checksum()
% pixel -> complex conversion, by the pure core COMPLEX_AT_PIXEL. Until O2.2 this called
% the wrapper PIXEL_TO_COMPLEX, which read center, width and resolution from globals,
% set here to these values, and returned complex_at_pixel(pixel, center, width,
% resolution); the wrapper is gone, and the core is called with the same inputs, which
% gives bit-identical values. The entry keeps its name, pixel_to_complex, so that the
% golden reference still matches.
center = -0.5 + 0.25i;
width = 3;
resolution = [60 40];
pts = [1 1; 30 20; 60 40; 17 33];
z = zeros(size(pts, 1), 1);
for k = 1:size(pts, 1)
    z(k) = complex_at_pixel(pts(k, :), center, width, resolution);
end
s = [real(z); imag(z)].';
end
