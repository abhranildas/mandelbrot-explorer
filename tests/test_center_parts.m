classdef test_center_parts < mandelbrot_test_case
% TEST_CENTER_PARTS  Unit tests for CENTER_PARTS, the centre as decimal text and as a double.
%   results = runtests('tests/test_center_parts.m')
%
%   A numeric centre must come back as value unchanged, with parts that read back as
%   it; text must come back digit for digit, in every form CENTER_PARTS takes: a 1-by-2
%   string or cell array, or one text 'a + bi' with or without either part, spaces or
%   an exponent; anything else must be refused with center_parts:invalid. The launch
%   input center takes the same forms (MANDELBROT_GUI), and a deep start keeps them.
%
% See also CENTER_PARTS, MANDELBROT_GUI, MANDELBROT_TEST_CASE

    methods (Test)
        function number_comes_back_unchanged(test_case)
            for center = {-0.743643887037151 + 0.131825904205330i, -0.5, 0.25i, ...
                    single(0.1)}
                [parts, value] = center_parts(center{1});
                label = sprintf('%s %s', class(center{1}), num2str(center{1}));
                test_case.verifyClass(value, 'double', label);
                test_case.verifyEqual(value, double(center{1}), label);
                test_case.verifyClass(parts, 'string', label);
                test_case.verifySize(parts, [1, 2], label);
                test_case.verifyEqual(str2double(parts), [real(value), imag(value)], label);
            end
        end

        function text_keeps_every_digit(test_case)
            re = '-0.7436438870371587047521915061147741234567';
            im = '0.1318259042053119704931320563851393';
            % {center, expected parts}
            cases = {
                string({re, im}), {re, im}
                {re, im}, {re, im}
                [re, ' + ', im, 'i'], {re, im}
                string([re, '+', im, 'j']), {re, im}
                [re, ' - ', im(1:end), 'i'], [re, "-" + im]
                '0.25', ["0.25", "0"]
                '2i', ["0", "2"]
                '-i', ["0", "-1"]
                '+1.5e-30 - .5i', ["1.5e-30", "-.5"]
                '1e+5+2E-3i', ["1e+5", "2E-3"]};
            for k = 1:size(cases, 1)
                [parts, value] = center_parts(cases{k, 1});
                label = sprintf('case %d', k);
                test_case.verifyEqual(parts, string(cases{k, 2}), label);
                test_case.verifyEqual(value, str2double(parts(1)) + 1i * ...
                    str2double(parts(2)), label);
            end
            [~, value] = center_parts('0.25');
            test_case.verifyTrue(isreal(value), 'real when the imaginary part is 0');
        end

        function bad_centre_is_refused(test_case)
            for center = {'abc', '', '1 + 2', '1+2i+3i', 'Inf', 'NaN + 1i', '1e400', ...
                    ["1", "2", "3"], {1, 2}, [1, 2], Inf, NaN, struct()}
                test_case.verifyError(@() center_parts(center{1}), 'center_parts:invalid', ...
                    sprintf('a %s', class(center{1})));
            end
        end

        function launch_takes_a_text_centre(test_case)
            % a deep start keeps the text, every digit; a shallow one is rounded to double
            text = "-0.743643887037158704752191506114774 + 0.131825904205311970493132056385139i";
            launches = {1e-25, 'string'; 1e-3, 'double'};
            for k = 1:size(launches, 1)
                mandelbrot_gui(center = text, width = launches{k, 1}, ...
                    resolution = [40, 30], computation_mode = 'cpu', ...
                    max_search_depth = 2000);
                fig = gcf;
                test_case.addTeardown(@close, fig);
                state = getappdata(fig, 'explorer_state');
                label = sprintf('width %g', launches{k, 1});
                test_case.verifyClass(state.center, launches{k, 2}, label);
                if isstring(state.center)
                    test_case.verifyEqual(state.center, center_parts(text), label);
                end
                [~, expected] = center_parts(text);
                [~, value] = center_parts(state.center);
                test_case.verifyEqual(value, expected, label);
            end
            test_case.verifyError(@() mandelbrot_gui(center = '1 + 2'), ...
                'center_parts:invalid', 'a bad text centre is refused');
        end
    end
end
