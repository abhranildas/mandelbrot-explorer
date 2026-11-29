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
%   be, keep the value they have then. The steps after the escape are elementwise
%   array operations, which run on gpuArrays too; GENERATE_FRAME and PERTURBATION_FRAME
%   run them on the CPU on every path, the GPU's escape values gathered first, which
%   gives the GPU paths the CPU paths' nu to the bit.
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
