function over = point_over_dock(state)
% POINT_OVER_DOCK  True if the pointer is over the window's dock of controls.
%   over = point_over_dock(state)
%
%   MANDELBROT's controls float on a dock, a rounded, semi-transparent plate over the
%   bottom of the frame, drawn in an axes of its own, state.dock, as big as the dock.
%   A press of the mouse on the plate, between or beside its controls, reaches the
%   figure's WindowButtonDownFcn as a press on the frame would, so EXPLORE_CLICK asks
%   this first, and a click on the dock does not zoom. The pointer is the figure's
%   CurrentPoint, the last press or move, read in pixels; the dock is its axes' box,
%   corners included. False if the state has no dock, as for a frame drawn without
%   MANDELBROT's window.
%
% Inputs
%   state  the window's EXPLORER_STATE; reads dock, the dock's axes, or empty
% Output
%   over   logical scalar
%
% See also MANDELBROT, EXPLORE_CLICK, EXPLORER_STATE

    over = false;
    if isempty(state.dock) || ~isgraphics(state.dock)
        return
    end
    fig = ancestor(state.dock, 'figure');
    units = fig.Units;
    fig.Units = 'pixels';
    point = fig.CurrentPoint;
    fig.Units = units;
    box = getpixelposition(state.dock);
    over = point(1) >= box(1) && point(1) <= box(1) + box(3) && ...
        point(2) >= box(2) && point(2) <= box(2) + box(4);
end
