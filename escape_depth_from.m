function [depth, z_re, z_im, saved_re, saved_im] = escape_depth_from(x, y, z_re, z_im, ...
    saved_re, saved_im, depth, first, last)
% ESCAPE_DEPTH_FROM  Mandelbrot iteration of one point, resumable from a given value and step.
%   [depth, z_re, z_im, saved_re, saved_im] = escape_depth_from(x, y, z_re, z_im, ...
%       saved_re, saved_im, depth, first, last)
%
%   The one definition of the step loop. For the point c = x + i*y, whose value after
%   step index first - 1 is z_re + i*z_im (0 when first is 0), runs step indices first
%   through last, each z = z * z + c, and returns the step index at which abs(z) first
%   exceeds 2, or NaN, with the value it stopped at. Step 0 tests z = c, as the CPU
%   path of GENERATE_FRAME counts. The test is abs(z) > 2, its square root taken only
%   where |z|^2 > 3.99, which every value with abs(z) > 2 meets with a wide margin: the
%   same test, done faster (S2.1). A point already escaped (depth not NaN) is returned
%   as it is. Scalar operations only, so that it can run per pixel as a GPU arrayfun
%   kernel; for that reason z is complex from the start, as GPU arrayfun will not let a
%   variable change from real to complex inside the kernel. GENERATE_FRAME's GPU path
%   runs it in passes, each resuming every pixel where the last stopped, so no pass
%   repeats an earlier one's steps (S3.4); ESCAPE_DEPTH runs it once from z = 0.
%
%   Like GENERATE_FRAME's CPU path (S3.5), it retires a point whose value comes back
%   exactly to one it held at an earlier step: that point repeats those steps forever
%   and never escapes, so its depth is NaN whatever the cap, and retiring it changes no
%   depth. The value is saved after the step indices 127, 255, 511, ... (Brent's
%   method), or the first check after each, in saved_re + i*saved_im, NaN until the
%   first save and carried between calls like z, and compared once every check_every
%   steps, since a check every step costs up to 28% on frames that never cycle (S3.7).
%   A retired point is returned with depth NaN and z_re NaN, which later calls return
%   as it is.
%
% Inputs
%   x         real part of c, complex-plane units
%   y         imaginary part of c, complex-plane units
%   z_re      real part of the value after step index first - 1 (0 when first is 0), or
%             NaN for a point already retired as cycling
%   z_im      imaginary part of that value
%   saved_re  real part of the value saved for the cycle check, NaN if none yet
%   saved_im  imaginary part of the saved value, NaN if none yet
%   depth     the point's escape depth so far, iterations: NaN if not yet escaped
%   first     first step index to run, iterations, a nonnegative integer
%   last      last step index to run, iterations (so at most last - first + 1 steps)
% Outputs
%   depth     index of the step at which |z| first exceeded 2, counting from 0,
%             iterations; NaN if the point had not escaped by step index last, or
%             cycles
%   z_re      real part of the value it stopped at; NaN if the point was retired
%   z_im      imaginary part of that value
%   saved_re  real part of the saved value, for the next call
%   saved_im  imaginary part of the saved value
%
% See also ESCAPE_DEPTH, GENERATE_FRAME

%   Split out of GENERATE_FRAME, where it was a local copy of ESCAPE_DEPTH's loop, so
%   that the loop is written once (O3.11).

    if ~isnan(depth) || isnan(z_re)
        return
    end
    check_every = 32;
    save_at = 127;  % the next step index after which z is saved
    while save_at < first
        save_at = 2 * save_at + 1;
    end
    c = complex(x, y);
    z = complex(z_re, z_im);  % complex from the start, for GPU arrayfun
    cycles = false;
    iter = first;
    while iter <= last
        stop = min(iter + check_every - 1, last);
        while iter <= stop
            z = z * z + c;
            if real(z) * real(z) + imag(z) * imag(z) > 3.99 && abs(z) > 2
                depth = iter;
                break
            end
            iter = iter + 1;
        end
        if ~isnan(depth)
            break
        end
        % z is the value after step index stop; NaN, before the first save, equals nothing
        if real(z) == saved_re && imag(z) == saved_im
            cycles = true;
            break
        end
        if stop >= save_at
            saved_re = real(z);
            saved_im = imag(z);
            save_at = 2 * save_at + 1;
        end
    end
    z_re = real(z);
    z_im = imag(z);
    if cycles
        z_re = nan;
    end
end
