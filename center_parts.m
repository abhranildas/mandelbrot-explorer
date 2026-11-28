function [parts, value] = center_parts(center)
% CENTER_PARTS  A frame centre as decimal text, every digit kept, and as a double.
%   [parts, value] = center_parts(center)
%
%   The one place that reads a centre in any of the forms the explorer takes. A deep
%   zoom needs more digits than a double holds, so a centre can be held as text: its
%   real and imaginary parts as decimal strings, which keep every digit, and which
%   survive a parfor loop, unlike a Java object. The forms are:
%     a finite numeric scalar, real or complex: each part is written with '%.17g',
%       which reads back as the same double
%     a 1-by-2 string array or cell array of char, the real part then the imaginary,
%       each a decimal number such as '-0.7436438870371519', '1.5e-30' or '.5'
%     one text, char or string, such as '-0.74364388703715 + 0.1318259042053i',
%       '0.25', '2i' or '-1.25-.5j': a real part, an imaginary part ending in i or j,
%       or both, spaces anywhere
%   Anything else, or text that is not a finite decimal number, is refused with the
%   error center_parts:invalid. A leading plus sign is dropped; nothing else in the
%   text is changed, so a centre held as text comes back as it is. A numeric centre
%   comes back as value unchanged, class double, so the direct path computes exactly
%   the frame it computed before centres could be text. value is the
%   nearest double to each part, for what does not need the digits: the direct path
%   of GENERATE_FRAME, the frame size checks, the zoom rectangle.
%
% Inputs
%   center  frame centre, complex-plane units, in one of the forms above
% Outputs
%   parts  1-by-2 string, the real and imaginary parts as decimal text
%   value  double, the centre rounded to double, real or complex as center is
%
% See also GENERATE_FRAME, COMPLEX_AT_PIXEL, REFERENCE_ORBIT, FORMAT_COORDINATE

    if isnumeric(center) && isscalar(center)
        value = double(center);
        parts = string(compose('%.17g', [real(value), imag(value)]));
        if ~all(isfinite([real(value), imag(value)]))
            refuse(center);
        end
        return
    end
    if (isstring(center) || iscellstr(center)) && numel(center) == 2
        parts = reshape(strtrim(string(center)), 1, 2);
    elseif (ischar(center) && (isrow(center) || isempty(center))) || ...
            (isstring(center) && isscalar(center))
        parts = split_complex(char(center));
    else
        refuse(center);
    end
    parts = regexprep(parts, '^\+', '');
    if ~all(is_decimal(parts))
        refuse(center);
    end
    numbers = str2double(parts);
    if ~all(isfinite(numbers))
        refuse(center);
    end
    value = numbers(1) + 1i * numbers(2);  % real when the imaginary part is 0
end

function parts = split_complex(text)
% SPLIT_COMPLEX  Real and imaginary parts of one text 'a + bi', as a 1-by-2 string.
%   An imaginary part is the term ending in i or j, from the last sign that does not
%   follow an exponent's e; a missing part is '0', and a bare 'i' or '-i' is 1 or -1.
    text = regexprep(text, '\s', '');
    parts = ["", "0"];
    if isempty(text) || ~any(text(end) == 'ij')
        parts(1) = text;
        return
    end
    body = text(1:end - 1);
    signs = regexp(body, '(?<![eE])[+-]');
    signs = signs(signs > 1);
    if isempty(signs)
        split = 1;
        parts(1) = "0";
    else
        split = signs(end);
        parts(1) = body(1:split - 1);
    end
    imaginary = body(split:end);
    if any(strcmp(imaginary, {'', '+', '-'}))
        imaginary = [imaginary, '1'];
    end
    parts(2) = imaginary;
end

function tf = is_decimal(parts)
% IS_DECIMAL  True for each text that is one decimal number, sign and exponent allowed.
    tf = ~cellfun('isempty', regexp(cellstr(parts), ...
        '^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$', 'once'));
end

function refuse(center)
% REFUSE  Error for a centre in none of the accepted forms.
    error('center_parts:invalid', ['A centre must be a finite number, real or ' ...
        'complex, or its real and imaginary parts as decimal text, such as ' ...
        '''-0.743643887037151 + 0.131825904205330i'' or ["-0.7436" "0.1318"]; got %s.'], ...
        class(center));
end
