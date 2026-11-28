function reference = reference_orbit(center, spacing, n_steps, engine)
% REFERENCE_ORBIT  Orbit of a frame's centre, iterated in arbitrary precision.
%   reference = reference_orbit(center, spacing, n_steps)
%   reference = reference_orbit(center, spacing, n_steps, engine)
%
%   The high-precision half of perturbation theory (PERTURBATION_FRAME): iterates
%   Z = Z^2 + C from Z = 0 at the centre C, at the precision the frame's pixel spacing
%   needs, for step indices 0 to n_steps - 1, or until |Z| exceeds 2, and keeps each Z
%   rounded to double, which is all the per-pixel iteration needs of it, since |Z| is
%   at most 2 until it escapes. The arithmetic is binary fixed point on Java's
%   java.math.BigInteger, which is part of every MATLAB with Java: each part of Z is an
%   integer times 2^-bits, with
%
%     bits = max(ceil(log2(1 / spacing)), 0) + 64
%
%   so one rounding unit, 2^-bits, is about 2^-64 of a pixel spacing. Each step
%   multiplies exactly and truncates once per part (shiftRight), so the orbit is
%   accurate to about that over the steps a frame needs; C is read from the centre's
%   decimal text (CENTER_PARTS) through java.math.BigDecimal, truncated to bits.
%
%   Each Java call from MATLAB costs microseconds, more than the arithmetic, so the
%   loop runs inside Java where it can: as a small JavaScript function in the JVM's
%   Nashorn script engine, which ships with Java 8, MATLAB's default Java through
%   R2024a at least, about 4 us a step at 400 bits. Where Nashorn is missing (Java 15 or
%   later), the same loop runs in MATLAB, calling BigInteger once per operation, about
%   150 us a step, with the identical integer arithmetic and so the identical orbit;
%   that is about 40 times slower, and it warns once per session
%   (reference_orbit:slow_engine). MATLAB run with -nojvm has no Java and cannot
%   compute deep frames.
%
% Inputs
%   center   frame centre, complex-plane units, in any form CENTER_PARTS takes; decimal
%            text keeps every digit
%   spacing  the frame's smaller pixel spacing, complex-plane units, positive
%   n_steps  most steps to run, step indices 0 to n_steps - 1, a positive integer
%   engine   optional: 'script' (default; falls back to 'matlab' without Nashorn) or
%            'matlab', the loop in MATLAB, for tests
% Output
%   reference  struct:
%                center   1-by-2 string, the centre's parts as CENTER_PARTS gives them
%                bits     fractional bits of the fixed-point arithmetic
%                z        (M + 1)-by-1 complex double, z(n + 1) = Z_n, from Z_0 = 0 to
%                         the last value computed, Z_M, M <= n_steps
%                escaped  true if |Z_M| > 2, which ended the orbit before n_steps
%
% See also PERTURBATION_FRAME, GENERATE_FRAME, CENTER_PARTS

    persistent script warned
    if nargin < 4
        engine = 'script';
    end
    parts = center_parts(center);
    bits = max(ceil(log2(1 / spacing)), 0) + 64;
    n_steps = double(n_steps);

    scale = java.math.BigDecimal(java.math.BigInteger.ONE.shiftLeft(bits));
    c_re = java.math.BigDecimal(char(parts(1))).multiply(scale).toBigInteger();
    c_im = java.math.BigDecimal(char(parts(2))).multiply(scale).toBigInteger();

    if strcmp(engine, 'script') && isempty(script)
        script = nashorn_orbit();
    end
    if strcmp(engine, 'script') && ~isequal(script, false)
        values = double(script.invokeFunction('orbit', {c_re, c_im, int32(bits), ...
            int32(n_steps)}));
        values = reshape(values, 2, []);
        z = complex(values(1, :), values(2, :)).';
    else
        if strcmp(engine, 'script') && isempty(warned)
            warned = true;
            warning('reference_orbit:slow_engine', ['Java''s Nashorn script engine is ' ...
                'not available, so deep-zoom reference orbits are computed by calling ' ...
                'Java from MATLAB, about 40 times slower. Shown once per session.']);
        end
        z = matlab_orbit(c_re, c_im, bits, n_steps);
    end
    z = [0; z];
    reference = struct('center', parts, 'bits', bits, 'z', z, ...
        'escaped', real(z(end))^2 + imag(z(end))^2 > 4);
end

function script = nashorn_orbit()
% NASHORN_ORBIT  The Nashorn engine holding the orbit function, or false if there is none.
%   The function returns the values as one double[], real and imaginary parts in turn.
    script = false;
    try
        script = javax.script.ScriptEngineManager().getEngineByName('nashorn');
    catch
        return  % no Java
    end
    if isempty(script)
        script = false;
        return
    end
    script.eval(strjoin({
        'function orbit(c_re, c_im, bits, n_steps) {'
        '  var x = java.math.BigInteger.ZERO, y = x;'
        '  var out = Java.to(new Array(2 * n_steps), "double[]");'
        '  var k = 0;'
        '  while (k < n_steps) {'
        '    var x2 = x.multiply(x), y2 = y.multiply(y), xy = x.multiply(y);'
        '    x = x2.subtract(y2).shiftRight(bits).add(c_re);'
        '    y = xy.shiftRight(bits - 1).add(c_im);'
        '    var a = to_double(x, bits), b = to_double(y, bits);'
        '    out[2 * k] = a; out[2 * k + 1] = b; k++;'
        '    if (a * a + b * b > 4) break;'
        '  }'
        '  return java.util.Arrays.copyOf(out, 2 * k);'
        '}'
        'function to_double(v, bits) {'
        '  var shift = Math.max(v.bitLength() - 60, 0);'
        '  return java.lang.Math.scalb(v.shiftRight(shift).doubleValue(), shift - bits);'
        '}'}, newline));
end

function z = matlab_orbit(x, y, bits, n_steps)
% MATLAB_ORBIT  The orbit loop of NASHORN_ORBIT, in MATLAB, with the same arithmetic.
    c_re = x;
    c_im = y;
    x = java.math.BigInteger.ZERO;
    y = x;
    z = zeros(n_steps, 1);
    for k = 1:n_steps
        x_squared = x.multiply(x);
        y_squared = y.multiply(y);
        xy = x.multiply(y);
        x = x_squared.subtract(y_squared).shiftRight(bits).add(c_re);
        y = xy.shiftRight(bits - 1).add(c_im);
        z(k) = complex(to_double(x, bits), to_double(y, bits));
        if real(z(k))^2 + imag(z(k))^2 > 4
            z = z(1:k);
            return
        end
    end
end

function value = to_double(v, bits)
% TO_DOUBLE  v * 2^-bits as a double, from v's leading 60 bits, as NASHORN_ORBIT does.
    shift = max(v.bitLength() - 60, 0);
    value = pow2(v.shiftRight(shift).doubleValue(), shift - bits);
end
