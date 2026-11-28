function depth = escape_depth(x, y, max_depth, log_colour)
% ESCAPE_DEPTH  Escape depth of one point under the Mandelbrot iteration.
%   depth = escape_depth(x, y, max_depth, log_colour)
%
%   Counts the steps before the complex value c = x + i*y jumps outside the circle of
%   radius two on the complex plane. Each step maps z = z^2 + c, starting from z = 0,
%   so step 0 tests z = c, exactly as the CPU path in GENERATE_FRAME counts: the same
%   point gets the same step index on both paths. The steps are those of
%   ESCAPE_DEPTH_FROM, run once from z = 0 over step indices 0 to max_depth; that
%   resumable kernel is the one definition of the loop, which GENERATE_FRAME's GPU path
%   runs in passes (S3.4, O3.11). Like it, this runs per pixel as a GPU arrayfun
%   kernel, and a point whose value comes back exactly to an earlier one, which never
%   escapes, is stopped early, its depth NaN as at any cap (S3.7).
%
% Inputs
%   x           real part of c, complex-plane units
%   y           imaginary part of c, complex-plane units
%   max_depth   last step index tried, iterations (so at most max_depth + 1 steps)
%   log_colour  logical; if true, return log(depth + 1) instead of depth
% Output
%   depth  index of the step at which |z| first exceeded 2, counting from 0,
%          iterations; log(depth + 1) if log_colour; NaN if the point had not
%          escaped after max_depth + 1 steps
%
% See also ESCAPE_DEPTH_FROM, GENERATE_FRAME

%   Abhranil Das and Alicia Downard, August 2017. Began as an adaptation of a MathWorks
%   GPU demo; all it still shares with that demo is the Mandelbrot iteration itself.

    % from z = 0, nothing saved yet, not yet escaped
    depth = escape_depth_from(x, y, 0, 0, nan, nan, nan, 0, max_depth);
    if log_colour
        depth = log(depth + 1);
    end
end
