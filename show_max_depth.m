function show_max_depth(state)
% SHOW_MAX_DEPTH  Show a window's search cap in its max-depth box: light if fixed, grey if auto.
%   show_max_depth(state)
%
%   With max_search_depth set, the box shows it in the near white every edit box's text
%   is drawn in (PANEL_THEME's text), and its tooltip says it is fixed and how to make
%   it automatic again. With max_search_depth empty, automatic, the box shows the cap
%   GENERATE_FRAME uses for the view, DEFAULT_SEARCH_DEPTH(width), in grey (PANEL_THEME's
%   automatic), and its tooltip says it is automatic and grows as the view zooms in;
%   before this the box was left blank, which looked broken. The grey number is not a
%   setting: the state keeps max_search_depth empty, and the box's UserData, a struct,
%   keeps the text shown in its field automatic ('' if the cap is fixed) and false in
%   its field edited, so MANDELBROT_GUI's enter_max_depth can tell the grey number
%   entered unchanged, which keeps the cap automatic, from a number typed (its
%   mark_max_depth_typed sets edited). The box is the panel's dark field colour, and
%   both text colours keep a contrast of at least 4.5:1 with it (B2.24); before the
%   panel was dark the box was white, the fixed cap black and the automatic one a darker
%   grey. SHOW_FRAME calls this on every draw, so the grey number follows each zoom.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            max_depth_box     read: the box, or empty for none, when nothing is done
%            max_search_depth  read: the cap, step index, or empty for automatic
%            width             read: frame width, complex-plane units
% Output
%   none
%
% See also MANDELBROT_GUI, SHOW_FRAME, DEFAULT_SEARCH_DEPTH, PANEL_THEME

    box = state.max_depth_box;
    if isempty(box) || ~isgraphics(box)
        return
    end
    theme = panel_theme();
    if isempty(state.max_search_depth)
        cap = default_search_depth(state.width);
        text = sprintf('%d', cap);
        set(box, 'String', text, 'ForegroundColor', theme.automatic, ...
            'TooltipString', sprintf(['Hard cap on the search for the first escape: ', ...
            'automatic, %d at this zoom, growing as you zoom in (10000 down to width ', ...
            '1e-10, then 1000 more per decade). Type a positive integer to fix it'], cap));
    else
        text = '';
        set(box, 'String', sprintf('%d', state.max_search_depth), ...
            'ForegroundColor', theme.text, ...
            'TooltipString', ['Hard cap on the search for the first escape: fixed. ', ...
            'Clear the box to make it automatic again, growing as you zoom in']);
    end
    set(box, 'BackgroundColor', theme.field, 'UserData', ...
        struct('automatic', text, 'edited', false));
end
