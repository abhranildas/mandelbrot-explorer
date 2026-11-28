function depth = escape_depth(x, y, max_depth, log_colour)
% ESCAPE_DEPTH  Escape depth of one point under the Mandelbrot iteration.
%   depth = escape_depth(x, y, max_depth, log_colour)
%
%   Counts the steps before the complex value c = x + i*y jumps outside the circle of
%   radius two on the complex plane. Each step maps z = z^2 + c, starting from z = 0,
%   so step 0 tests z = c, exactly as the CPU path in GENERATE_FRAME counts: the same
%   point gets the same step index on both paths. Scalar operations only, so that it
%   can run per pixel as a GPU arrayfun kernel. For that reason z starts as
%   complex(0, 0) rather than 0: GPU arrayfun will not let a variable change from real
%   to complex inside the kernel. GENERATE_FRAME's GPU path runs the same steps through
%   its local ESCAPE_DEPTH_FROM, a copy that can resume from a given value and step, so
%   that its doubling passes need not start again from z = 0 (S3.4), and that retires
%   a point whose value repeats exactly, which never escapes (S3.7).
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
% See also GENERATE_FRAME

%   Abhranil Das and Alicia Downard, August 2017. Began as an adaptation of a MathWorks
%   GPU demo; all it still shares with that demo is the Mandelbrot iteration itself.

    c = complex(x, y);
    z = complex(0, 0);  % complex from the start, for GPU arrayfun
    depth = nan;  % stays NaN if the point never escapes
    iter = 0;
    while iter <= max_depth
        z = z * z + c;
        % abs(z) > 2, its square root taken only where |z|^2 > 3.99, which every
        % value with abs(z) > 2 meets with a wide margin: the same test, done faster
        if real(z) * real(z) + imag(z) * imag(z) > 3.99 && abs(z) > 2
            depth = iter;
            break
        end
        iter = iter + 1;
    end
    if log_colour
        depth = log(depth + 1);
    end
end
