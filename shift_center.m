function center = shift_center(center, shift, width, resolution)
% SHIFT_CENTER  A frame centre moved by a complex-plane offset, keeping a deep centre's digits.
%   center = shift_center(center, shift, width, resolution)
%
%   The centre plus shift, for a new frame width wide at resolution. The new centre is
%   decimal text, a 1-by-2 string (CENTER_PARTS), every digit kept, while the new
%   frame is deep (USE_PERTURBATION), and a double otherwise (B3.1). Where it is text,
%   or the centre given was, the sum is formed as COMPLEX_AT_PIXEL forms a deep point:
%   the centre's decimal value, or a double centre's exact binary value, plus the
%   shift's, added exactly in java.math.BigDecimal and rounded to 4 decimals past the
%   new frame's pixel spacing (FRAME_SPACING), a ten-thousandth of a pixel or finer. A
%   double centre on a frame that stays shallow is added in double. ZOOM_ABOUT_PIXEL
%   and EXPLORE_PRESS's drag both move the centre with it. Everything comes in as an
%   argument, and nothing else is read or written.
%
% Inputs
%   center      frame centre, complex-plane units: a complex scalar, or decimal text in
%               any form CENTER_PARTS takes
%   shift       [real imag] offset to add, complex-plane units, doubles
%   width       the new frame's width, complex-plane units, positive
%   resolution  frame size [width height], pixels
% Output
%   center      the new centre: a complex double, or for a deep new frame a 1-by-2
%               string, its parts as decimal text
%
% See also ZOOM_ABOUT_PIXEL, EXPLORE_PRESS, COMPLEX_AT_PIXEL, CENTER_PARTS,
%          USE_PERTURBATION, FRAME_SPACING

    [parts, value] = center_parts(center);
    moved = value + complex(shift(1), shift(2));
    deep = use_perturbation(moved, width, resolution);
    if isnumeric(center) && ~deep
        center = moved;
        return
    end
    if isnumeric(center)
        exact = {java.math.BigDecimal(real(value)), java.math.BigDecimal(imag(value))};
    else
        exact = {java.math.BigDecimal(char(parts(1))), java.math.BigDecimal(char(parts(2)))};
    end
    decimals = ceil(-log10(frame_spacing(width, resolution))) + 4;
    center = [add_shift(exact{1}, shift(1), decimals), ...
        add_shift(exact{2}, shift(2), decimals)];
    if ~deep
        [~, center] = center_parts(center);  % a shallow frame computes from a double
    end
end

function text = add_shift(part, shift, decimals)
% ADD_SHIFT  part + shift, exactly, rounded to decimals places, as plain decimal text.
%   text = add_shift(part, shift, decimals)
%
% Inputs
%   part      java.math.BigDecimal
%   shift     double
%   decimals  number of decimal places to keep
% Output
%   text      string scalar, no exponent, no trailing zeros

    total = part.add(java.math.BigDecimal(shift));
    total = total.setScale(decimals, java.math.RoundingMode.HALF_EVEN).stripTrailingZeros();
    text = string(total.toPlainString());
end
