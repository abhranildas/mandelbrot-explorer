function depth = escape_depth(x, y, max_depth, log_colour)
% ESCAPE_DEPTH  Escape depth of one point under the Mandelbrot iteration.
%   depth = escape_depth(x, y, max_depth, log_colour)
%
%   Counts the steps before the complex value c = x + i*y jumps outside the circle of
%   radius two on the complex plane. Each step maps z = z^2 + c, starting from z = c.
%   The CPU path in GENERATE_FRAME starts from z = 0 instead, so for most points this
%   kernel reports one iteration fewer than the CPU path does (bug B1.1, still open).
%   Scalar operations only, so that GENERATE_FRAME can run it per pixel as a GPU
%   arrayfun kernel.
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

%   Abhranil Das and Alicia Downer, August 2017. Began as an adaptation of a MathWorks
%   GPU demo; all it still shares with that demo is the Mandelbrot iteration itself.

    c = complex(x, y);
    z = c;  % not 0: see B1.1 above
    depth = nan;  % stays NaN if the point never escapes
    iter = 0;
    while iter <= max_depth
        z = z * z + c;
        if abs(z) > 2
            depth = iter;
            break
        end
        iter = iter + 1;
    end
    if log_colour
        depth = log(depth + 1);
    end
end
