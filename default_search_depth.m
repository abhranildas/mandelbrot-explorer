function cap = default_search_depth(width)
% DEFAULT_SEARCH_DEPTH  GENERATE_FRAME's default cap on the search for a frame's first escape.
%   cap = default_search_depth(width)
%
%   10000 for a frame 1e-10 wide or wider, as it always was, and 1000 more for each
%   decade narrower: 20000 at 1e-20, 100000 at 1e-100, 290000 at 1e-290. The deeper
%   the zoom, the later the first escapes come, so a fixed cap would leave deep frames
%   all black. The cap only bounds the search: a frame whose first escape is found
%   costs the steps to that escape plus depth_levels whatever the cap, and only a frame
%   with no escape at all, wholly inside the set, runs all the way to it.
%
% Inputs
%   width  frame width, complex-plane units, positive
% Output
%   cap  step index, a positive integer
%
% See also GENERATE_FRAME, MANDELBROT_GUI

    cap = max(1e4, ceil(-1e3 * log10(width)));
end
