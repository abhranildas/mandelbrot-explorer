function theme = panel_theme()
% PANEL_THEME  The control panel's colours: a dark charcoal panel with flat dark fields.
%   theme = panel_theme()
%
%   One place for the colours MANDELBROT_GUI draws its control panel in, and
%   SHOW_MAX_DEPTH its max-depth box. Every text colour keeps a WCAG contrast of at least
%   4.5:1 with the background it is drawn on (B2.24): text on a field 11:1, the
%   automatic max depth's grey on a field 5:1, a caption on the panel 5.6:1, white on
%   the accent 5:1.
%
% Inputs
%   none
% Output
%   theme  scalar struct, each field an RGB triplet in [0, 1]:
%            panel      the panel's background and the figure's, charcoal #1b1b1f
%            field      an edit box's or menu's background, #2a2a2f
%            text       text in a field, and a checkbox's, near white
%            automatic  an automatic value shown in a field, grey (SHOW_MAX_DEPTH)
%            caption    a caption above a control, and the '+ i' between the centre
%                       boxes, muted grey
%            icon       an icon on a released button, light grey
%            dimmed     an icon on a button that does nothing in this mode
%            accent     a pressed toggle button's background, and Make Movie's, blue
%            rule       the thin lines between groups and along the panel's top edge
%
% See also MANDELBROT_GUI, SHOW_MAX_DEPTH

    theme = struct( ...
        'panel', [27, 27, 31] / 255, ...
        'field', [42, 42, 47] / 255, ...
        'text', [0.90, 0.90, 0.92], ...
        'automatic', [0.60, 0.60, 0.64], ...
        'caption', [0.58, 0.58, 0.63], ...
        'icon', [0.88, 0.88, 0.90], ...
        'dimmed', [0.36, 0.36, 0.40], ...
        'accent', [0.16, 0.42, 0.82], ...
        'rule', [0.24, 0.24, 0.27]);
end
