function deep = use_perturbation(center, width, resolution)
% USE_PERTURBATION  Whether a frame is too deep for double and is computed by perturbation.
%   deep = use_perturbation(center, width, resolution)
%
%   The one place that decides how GENERATE_FRAME computes a frame, and whether
%   COMPLEX_AT_PIXEL and EXPLORE_CLICK keep the centre as decimal text. A double
%   resolves about eps * abs(c) near c, so a frame whose pixels are only a few
%   thousand of those steps apart, iterated thousands of times, comes out blocky and
%   streaked. True when the frame's smaller pixel spacing is below
%
%     1e4 * eps * max(abs(center), 1)
%
%   about 2.2e-12 near the main features of the set, a width of about 2.4e-9 at 1100
%   pixels across; the floor of 1 is there because the iteration's values reach a size
%   of about 1 whatever the centre, and round at that size. Measured at 220x120 pixels
%   against a brute-force iteration in fixed point, the direct path already gets a few
%   pixels in 100000 wrong at a spacing of 4.5e-12 (width 1e-9), up to 0.08% at 4.5e-13,
%   and 0.4% to 2% at 4.5e-14, while perturbation got every pixel checked right. Such
%   a frame is computed by perturbation (PERTURBATION_FRAME, REFERENCE_ORBIT); every
%   other frame by the direct path, exactly as before there was a deep path. The spacing
%   is FRAME_GRID's: width / (resolution(1) - 1) across and height / (resolution(2) - 1)
%   down, with height = width * resolution(2) / resolution(1); a frame one pixel wide or
%   tall takes its whole width or height in that direction.
%
% Inputs
%   center      frame centre, complex-plane units, in any form CENTER_PARTS takes
%   width       frame width, complex-plane units, positive
%   resolution  frame size [width height], pixels
% Output
%   deep  logical scalar; true to compute the frame by perturbation
%
% See also GENERATE_FRAME, PERTURBATION_FRAME, COMPLEX_AT_PIXEL, EXPLORE_CLICK,
%          FRAME_SPACING

    [~, value] = center_parts(center);
    deep = frame_spacing(width, resolution) < 1e4 * eps * max(abs(value), 1);
end
