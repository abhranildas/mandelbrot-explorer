function theme = panel_theme()
% PANEL_THEME  The control panel's colours: a dark charcoal panel with flat dark fields.
%   theme = panel_theme()
%
%   One place for the colours MANDELBROT draws its control panel in. Every text
%   colour keeps a WCAG contrast of at least 4.5:1 with the background it is drawn on
%   (B2.24): text on a field 11:1, a caption on the panel 8.6:1, white on the accent
%   5:1. The panel is now the dock's plate, 78% opaque over the frame, so a caption is
%   lighter than it was, 0.72 grey rather than 0.58, to stay readable over a bright
%   frame. The grey of the max-depth box's automatic cap went with the box, and the
%   dimmed grey of the home button's icon in movie mode went when it became active there.
%
% Inputs
%   none
% Output
%   theme  scalar struct, each field an RGB triplet in [0, 1]:
%            panel      the dock's plate and the figure's background, charcoal #1b1b1f
%            field      a control's tile: an edit box's, menu's, checkbox's or icon
%                       button's background, #2a2a2f
%            text       text in a field, and a checkbox's, near white
%            caption    a caption left of a control, on the dock's plate, light grey
%            icon       an icon on a released button, light grey
%            accent     a pressed toggle button's background, and Make Movie's, blue
%            rule       the thin lines between the dock's groups
%
% See also MANDELBROT, BUTTON_ICON

    theme = struct( ...
        'panel', [27, 27, 31] / 255, ...
        'field', [42, 42, 47] / 255, ...
        'text', [0.90, 0.90, 0.92], ...
        'caption', [0.72, 0.72, 0.76], ...
        'icon', [0.88, 0.88, 0.90], ...
        'accent', [0.16, 0.42, 0.82], ...
        'rule', [0.24, 0.24, 0.27]);
end
