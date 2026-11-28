function explore_mouse_move(state)
% EXPLORE_MOUSE_MOVE  Mouse-move callback: follow the pointer with the zoom rectangle.
%   explore_mouse_move(state)
%
%   Centres the zoom rectangle on the pointer, converts the pointer position to a
%   complex-plane coordinate (COMPLEX_AT_PIXEL, in the frame on screen), stores it in
%   state.location, and shows its real and imaginary parts in the two coordinate boxes of
%   the GUI. The pointer position is the first row's x and y of the 2-by-3 CurrentPoint
%   matrix of state.frame_axes, CurrentPoint(1, 1:2), as in EXPLORE_CLICK, so the
%   imaginary part follows the pointer's y (B2.22). Each part is written by
%   FORMAT_COORDINATE to the precision of the frame's pixel spacing in its direction,
%   width / (resolution(1) - 1) across and height / (resolution(2) - 1) down, the spacing
%   of FRAME_GRID, so neighbouring pixels show different numbers at any zoom (B2.11); a
%   frame one pixel wide or tall takes its whole width or height instead. A text wider
%   than its box, which a deep zoom can give, is written in scientific notation, to
%   the same digit, if that is shorter; if it still does not fit, the box shows as much
%   of it as fits, ending in an ellipsis, and the box's tooltip carries it in full; a
%   text that fits has no tooltip (B3.11). On a deep frame (USE_PERTURBATION)
%   COMPLEX_AT_PIXEL gives the location as decimal text, every digit to a ten-thousandth
%   of a pixel, and each part is written from that text, so neighbouring pixels show
%   different numbers at any depth. The centre is only read, and keeps its form (B3.1).
%
%   The boxes show the pointer's coordinate only while the pointer is on the frame, its
%   axes' data units within half a pixel of the frame's edge pixels. Off the frame, over
%   the control row, say, they show the view's centre instead, written the same way, so
%   a hand on its way to a box to type a coordinate finds the centre there (MANDELBROT_GUI's
%   go-to). location is set from the pointer either way. A box whose readout_paused flag
%   is set, one being typed in, is not written at all, so typing is never overwritten.
%   A box's tooltip is its UserData, if that is text, MANDELBROT_GUI's hint, with the full
%   readout before it when the readout is cut.
%
%   The readout is optional. A box that is empty in state, as in a figure the GUI did not
%   make, or whose handle is no longer valid, is skipped; the zoom rectangle and location
%   are updated either way (B2.5). The boxes are written with set, which does not move
%   the keyboard focus.
%
% Inputs
%   state  the window's EXPLORER_STATE, a handle object:
%            frame_axes      read: the axes the frame is drawn in
%            zoom_rect       read: handle of the zoom rectangle, a rectangle object
%            zoom_rect_size  read: zoom rectangle size [width height], pixels
%            center          read: frame centre, complex-plane units, a complex scalar or
%                            decimal text (CENTER_PARTS)
%            width           read: frame width, complex-plane units
%            resolution      read: frame size [width height], pixels
%            location        written: complex-plane coordinate under the pointer,
%                            complex scalar, or on a deep frame a 1-by-2 string of its
%                            parts as decimal text (COMPLEX_AT_PIXEL)
%            show_x_center   read: handle of the box showing real(location), whose String
%                            and TooltipString are set, or empty for none
%            show_y_center   read: handle of the box showing imag(location), whose String
%                            and TooltipString are set, or empty for none
%            readout_paused  read: 1-by-2 logical; a box whose flag is true is skipped
% Output
%   none
%
% See also EXPLORER_STATE, EXPLORE_CLICK, COMPLEX_AT_PIXEL, SHOW_FRAME, FORMAT_COORDINATE

    zoom_rect_width = state.zoom_rect_size(1);
    zoom_rect_height = state.zoom_rect_size(2);

    coords = get(state.frame_axes, 'CurrentPoint');

    left = coords(1, 1) - zoom_rect_width / 2;
    top = coords(1, 2) - zoom_rect_height / 2;

    set(state.zoom_rect, 'Position', [left, top, zoom_rect_width, zoom_rect_height]);
    width = state.width;
    resolution = state.resolution;
    location = complex_at_pixel(coords(1, 1:2), state.center, width, resolution);
    state.location = location;

    % the readout's precision: one pixel, across and down
    height = width * resolution(2) / resolution(1);
    spacing = [width, height] ./ max(resolution - 1, 1);
    % on the frame, the pointer's coordinate; off it, the view's centre
    pixel = coords(1, 1:2);
    shown = location;
    if any(pixel < 0.5 | pixel > resolution + 0.5)
        shown = state.center;
        if ~isnumeric(shown)
            shown = center_parts(shown);  % text in any form, as its two parts
        end
    end
    if isstring(shown)
        [real_part, imag_part] = deal(shown(1), shown(2));  % a deep frame's text
    else
        [real_part, imag_part] = deal(real(shown), imag(shown));
    end
    paused = [state.readout_paused, false, false];  % [false false] if empty
    if ~paused(1)
        show_readout(state.show_x_center, real_part, spacing(1));
    end
    if ~paused(2)
        show_readout(state.show_y_center, imag_part, spacing(2));
    end
end

function show_readout(box, value, spacing)
% SHOW_READOUT  Put value in the readout box, if there is one, cut to fit if it must be.
%   show_readout(box, value, spacing)
%
%   Writes FORMAT_COORDINATE's fixed-point text, to the pixel, with the box's hint as
%   its tooltip: its UserData if that is text, else none. If its
%   Extent is wider than the box, the scientific-notation text with the same last digit
%   is tried instead, when it is shorter. If that does not fit either, the box shows as
%   much of the text as fits, its last digits replaced by an ellipsis, and the full
%   text, every digit to the pixel, goes in the box's tooltip, above the hint (B3.11).
%   Fitting is measured, not counted, since the width of a character depends on the font.
%
% Inputs
%   box      handle of a uicontrol, or empty; an empty or deleted handle is skipped
%   value    the number to show, complex-plane units, a double or decimal text
%   spacing  pixel spacing in value's direction, complex-plane units, the precision
%            FORMAT_COORDINATE writes value to
% Output
%   none

    if ~(isscalar(box) && isgraphics(box))
        return
    end
    hint = get(box, 'UserData');
    if ~(ischar(hint) || (isstring(hint) && isscalar(hint)))
        hint = '';
    end
    full_text = format_coordinate(value, spacing);
    set(box, 'String', full_text, 'TooltipString', hint);
    if fits(box)
        return
    end
    scientific = format_coordinate(value, spacing, 'scientific');
    if numel(scientific) < numel(full_text)
        full_text = scientific;
        set(box, 'String', full_text);
        if fits(box)
            return
        end
    end
    set(box, 'TooltipString', strtrim(sprintf('%s\n%s', full_text, hint)));
    cut_to_fit(box, full_text);
end

function cut_to_fit(box, full_text)
% CUT_TO_FIT  Show the longest start of full_text that fits box, with an ellipsis.
%   cut_to_fit(box, full_text)
%
%   Keeps the sign, the leading digits and any exponent, and replaces the digits after
%   the ones kept with an ellipsis, char(8230), written ... here: '-0.74364388703715099...',
%   or '1.23456789012345...e-25' when full_text has an exponent. At least one character of
%   the mantissa is kept, even if that does not fit.
%
% Inputs
%   box        handle of a uicontrol whose Extent is wider than its Position with
%              full_text in it
%   full_text  the text that does not fit, char row vector
% Output
%   none

    exponent = regexp(full_text, '[eE][-+]?\d+$', 'match', 'once');
    mantissa = full_text(1:end - numel(exponent));
    shorter = @(n) [mantissa(1:n), char(8230), exponent];
    % a first guess in proportion to the overflow, then a character at a time
    position = get(box, 'Position');
    extent = get(box, 'Extent');
    guess = floor(numel(full_text) * position(3) / extent(3)) - numel(exponent) - 1;
    keep = max(min(guess, numel(mantissa) - 1), 1);
    if fits_text(box, shorter(keep))
        while keep < numel(mantissa) - 1 && fits_text(box, shorter(keep + 1))
            keep = keep + 1;
        end
    else
        while keep > 1
            keep = keep - 1;
            if fits_text(box, shorter(keep))
                break
            end
        end
    end
    set(box, 'String', shorter(keep));
end

function tf = fits_text(box, text)
% FITS_TEXT  True if text fits box's width; leaves text in the box.
    set(box, 'String', text);
    tf = fits(box);
end

function tf = fits(box)
% FITS  True if the box's text is no wider than the box, both in the box's units.
    extent = get(box, 'Extent');
    position = get(box, 'Position');
    tf = extent(3) <= position(3);
end
