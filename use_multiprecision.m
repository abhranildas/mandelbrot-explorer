function use_mp = use_multiprecision(width)
% USE_MULTIPRECISION  Whether a frame this narrow is computed in Advanpix multiprecision.
%   use_mp = use_multiprecision(width)
%
%   Below a width of 1e-11, GENERATE_FRAME and COMPLEX_AT_PIXEL compute in mp, the
%   class of the Advanpix Multiprecision Computing Toolbox, a commercial toolbox that is
%   not part of MATLAB, and EXPLORE_CLICK keeps
%   an mp centre only while the width is below it. This is the one place that decides
%   whether they do: true when width is below 1e-11 and mp is on the path, false
%   otherwise. mp counts as installed when which('mp') finds it, which covers a classdef
%   or old-style class constructor and a MEX or P-file; exist('mp', 'class') would miss
%   an old-style class until its first object is made.
%   How many digits they compute with is decided by MULTIPRECISION_DIGITS.
%
%   Below 1e-11 without mp, it returns false, so the callers carry on in double, and
%   warns, identifier use_multiprecision:no_advanpix, that the image will pixelate:
%   double resolves about 2e-16 * abs(center), so as the pixel spacing nears that,
%   neighbouring pixels share a value and the frame turns blocky. The warning is given
%   once per MATLAB session, not once per call, since explore mode calls this on every
%   mouse move and a movie once per frame. Each parfor worker keeps its own count, so a
%   movie prints it at most once per worker. clear use_multiprecision resets the count;
%   warning('off', 'use_multiprecision:no_advanpix') silences it.
%
% Inputs
%   width  frame width, complex-plane units
% Output
%   use_mp  logical scalar; true to compute the frame in mp
%
% See also GENERATE_FRAME, COMPLEX_AT_PIXEL, EXPLORE_CLICK, MULTIPRECISION_DIGITS

    persistent warned
    use_mp = false;
    if ~(log10(width) < -11)
        return
    end
    if ~isempty(which('mp'))
        use_mp = true;
    elseif isempty(warned)
        warned = true;
        warning('use_multiprecision:no_advanpix', ...
            ['Width %g is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is ' ...
            'not installed; computing in double precision, so the image will pixelate ' ...
            'at this depth. Shown once per session.'], width);
    end
end
