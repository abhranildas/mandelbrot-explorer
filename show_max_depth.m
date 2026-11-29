function show_max_depth(state)
% SHOW_MAX_DEPTH  Show a window's search cap in its max-depth box: black if fixed, grey if auto.
%   show_max_depth(state)
%
%   With max_search_depth set, the box shows it in black, the colour of every edit box,
%   and its tooltip says it is fixed and how to make it automatic again. With
%   max_search_depth empty, automatic, the box shows the cap GENERATE_FRAME uses for
%   the view, DEFAULT_SEARCH_DEPTH(width), in grey, and its tooltip says it is automatic
%   and grows as the view zooms in; before this the box was left blank, which looked
%   broken. The grey number is not a setting: the state keeps max_search_depth empty,
%   and the box's UserData, a struct, keeps the text shown in its field automatic ('' if
%   the cap is fixed) and false in its field edited, so MANDELBROT_GUI's enter_max_depth
%   can tell the grey number entered unchanged, which keeps the cap automatic, from a
%   number typed (its mark_max_depth_typed sets edited). The box is white, so that both
%   colours keep a contrast of at least 4.5:1 with it (B2.24). SHOW_FRAME calls this on
%   every draw, so the grey number follows each zoom.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            max_depth_box     read: the box, or empty for none, when nothing is done
%            max_search_depth  read: the cap, step index, or empty for automatic
%            width             read: frame width, complex-plane units
% Output
%   none
%
% See also MANDELBROT_GUI, SHOW_FRAME, DEFAULT_SEARCH_DEPTH

    box = state.max_depth_box;
    if isempty(box) || ~isgraphics(box)
        return
    end
    if isempty(state.max_search_depth)
        cap = default_search_depth(state.width);
        text = sprintf('%d', cap);
        set(box, 'String', text, 'ForegroundColor', automatic_colour(), ...
            'TooltipString', sprintf(['Hard cap on the search for the first escape: ', ...
            'automatic, %d at this zoom, growing as you zoom in (10000 down to width ', ...
            '1e-10, then 1000 more per decade). Type a positive integer to fix it'], cap));
    else
        text = '';
        set(box, 'String', sprintf('%d', state.max_search_depth), ...
            'ForegroundColor', [0, 0, 0], ...
            'TooltipString', ['Hard cap on the search for the first escape: fixed. ', ...
            'Clear the box to make it automatic again, growing as you zoom in']);
    end
    set(box, 'BackgroundColor', [1, 1, 1], 'UserData', ...
        struct('automatic', text, 'edited', false));
end

function colour = automatic_colour()
% AUTOMATIC_COLOUR  The grey of an automatic value in a white edit box: RGB 0.45.
%   colour = automatic_colour()
%
%   Light enough to read as not set, dark enough for a contrast of 4.7:1 on white.
%
% Inputs
%   none
% Output
%   colour  1-by-3 RGB in [0, 1]

    colour = [0.45, 0.45, 0.45];
end
