function show_scale_bar(state)
% SHOW_SCALE_BAR  Draw a window's scale bar for the view on screen: a round length and its label.
%   show_scale_bar(state)
%
%   The scale bar is a white line with a tick at each end, in a small axes of its own in
%   the control row (MANDELBROT_GUI), the axes' data units its pixels, with the
%   distance it stands for written above it. Its length is SCALE_BAR_LENGTH's round
%   distance, 1, 2 or 5 times a power of ten, for the frame as it is shown on screen: a
%   frame pixel is width / (resolution(1) - 1) across, the spacing of FRAME_GRID, and
%   the frame's resolution(1) pixels are shown across the frame axes' width in screen
%   pixels, which is less than resolution(1) when the frame is scaled down to fit the
%   screen. The bar is at most as long as the axes is wide, less 4 pixels for its ends,
%   and so at least 2 / 5 as long, and centred across it. The distance is also kept as
%   the axes' UserData. Only the width is read, so a deep view, its centre decimal text,
%   is no different. SHOW_FRAME calls this on every draw.
%
%   A state with no scale bar, as in a figure the GUI did not make, or whose handle is
%   no longer valid, is skipped.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            scale_bar   read: handle of the scale bar's axes, holding a line tagged
%                        'scale_bar_line' and a text tagged 'scale_bar_label', or empty
%            frame_axes  read: the axes the frame is drawn in
%            width       read: frame width, complex-plane units
%            resolution  read: frame size [width height], pixels
% Output
%   none; the line, the text and the axes' UserData are set
%
% See also SCALE_BAR_LENGTH, SHOW_FRAME, MANDELBROT_GUI, EXPLORER_STATE

    bar_axes = state.scale_bar;
    if isempty(bar_axes) || ~isgraphics(bar_axes)
        return
    end
    shown = getpixelposition(state.frame_axes);  % the frame on screen, pixels
    across = state.resolution(1);
    units_per_pixel = state.width / max(across - 1, 1) * across / shown(3);
    room = getpixelposition(bar_axes);
    ends = 4;  % pixels kept clear at the ends, for the ticks' line width
    [value, pixels, label] = scale_bar_length(units_per_pixel, room(3) - ends);
    left = (room(3) - pixels) / 2;
    right = left + pixels;
    level = 10;  % the bar's height in the axes, pixels from its bottom
    tick = 4;  % each tick's reach above and below the bar, pixels
    set(findall(bar_axes, 'Tag', 'scale_bar_line'), ...
        'XData', [left, left, NaN, left, right, NaN, right, right], ...
        'YData', [level - tick, level + tick, NaN, level, level, NaN, level - tick, ...
        level + tick]);
    set(findall(bar_axes, 'Tag', 'scale_bar_label'), 'String', label, ...
        'Position', [room(3) / 2, room(4) - 2, 0]);
    bar_axes.UserData = value;
end
