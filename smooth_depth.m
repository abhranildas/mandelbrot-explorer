function nu = smooth_depth(x, y, z_re, z_im, depth)
% SMOOTH_DEPTH  Continuous escape depth of escaped points, from the value they escaped at.
%   nu = smooth_depth(x, y, z_re, z_im, depth)
%
%   The integer escape depth n jumps by one across each contour where |z| first exceeds 2
%   one step later, which colours a frame in bands. The normalised iteration count
%
%     nu = k + 1 - log2(log2|z_k|)
%
%   does not: each point that escaped at step index n, with value z_n = z_re + i*z_im,
%   is iterated on, z = z^2 + c with c = x + i*y, until |z| exceeds 2^16, at step index
%   k (k = n if it already does), and nu is taken from that value. While |z| is that
%   large, z^2 + c is z^2 to about 2^-32 of its size, so one step more doubles log2|z|
%   and lowers log2(log2|z|) by exactly 1, and nu is continuous, to that accuracy, in c
%   and across the contours of both n and k: it is the escape depth with the fraction
%   the contours lose. For points that escape cleanly, nu is within about half a step of
%   n + 1 - log2(log2|z_n|), from n - 0.45 (for |c| up to 2.5) to n + 1; a point that
%   crept past 2 slowly, near c = -2, can have nu several steps above n. Points
%   still at or below 2^16 after 100 more steps, which only such creeping points could
%   be, keep the value they have then. On the CPU the steps after the escape are
%   elementwise array operations; given gpuArrays, they run per pixel in one GPU
%   arrayfun kernel, PIXEL_DEPTH, the same steps, whose nu can differ from the CPU's by
%   a rounding step, as the GPU may fuse a multiply and an add. GENERATE_FRAME's direct
%   GPU path gathers its escape values first, and gives the CPU path's nu to the bit;
%   PERTURBATION_FRAME's GPU path, which a movie's keyframes take, keeps them on the
%   GPU, which spares the CPU about a quarter of a keyframe's time.
%
% Inputs
%   x      real part of c, complex-plane units, the size of depth
%   y      imaginary part of c, the size of depth
%   z_re   real part of each point's value at its escape step, the size of depth
%   z_im   imaginary part of that value
%   depth  escape step index n, iterations, NaN for points that did not escape
% Output
%   nu     continuous escape depth, iterations, the size of depth, NaN where depth is
%
% See also GENERATE_FRAME, PERTURBATION_FRAME, ESCAPE_DEPTH_FROM

    bailout_squared = 2 ^ 32;  % |z| > 2^16
    max_extra_steps = 100;
    if isa(z_re, 'gpuArray')  % per pixel, in one kernel, the same steps as below
        nu = arrayfun(@pixel_depth, x, y, z_re, z_im, depth, bailout_squared, ...
            max_extra_steps);
        return
    end
    escaped = ~isnan(depth);
    x = x(escaped);
    y = y(escaped);
    z_re = z_re(escaped);
    z_im = z_im(escaped);
    extra = zeros(size(z_re), 'like', z_re);
    for step = 1:max_extra_steps
        active = z_re .* z_re + z_im .* z_im <= bailout_squared;
        if ~any(active)
            break
        end
        new_re = z_re .* z_re - z_im .* z_im + x;
        new_im = 2 * z_re .* z_im + y;
        z_re(active) = new_re(active);
        z_im(active) = new_im(active);
        extra = extra + active;
    end
    nu = nan(size(depth), 'like', depth);
    nu(escaped) = depth(escaped) + extra + 1 - log2(0.5 * log2(z_re .* z_re + z_im .* z_im));
end

function nu = pixel_depth(x, y, z_re, z_im, depth, bailout_squared, max_extra_steps)
% PIXEL_DEPTH  One pixel's SMOOTH_DEPTH, for a GPU arrayfun kernel.
    nu = depth;  % NaN for a point that did not escape
    if isnan(depth)
        return
    end
    extra = 0;
    for step = 1:max_extra_steps
        if ~(z_re * z_re + z_im * z_im <= bailout_squared)
            break
        end
        new_re = z_re * z_re - z_im * z_im + x;
        z_im = 2 * z_re * z_im + y;
        z_re = new_re;
        extra = extra + 1;
    end
    nu = depth + extra + 1 - log2(0.5 * log2(z_re * z_re + z_im * z_im));
end
