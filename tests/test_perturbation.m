classdef test_perturbation < mandelbrot_test_case
% TEST_PERTURBATION  Tests for the deep path: PERTURBATION_FRAME and REFERENCE_ORBIT.
%   results = runtests('tests/test_perturbation.m')
%
%   Where double still resolves the pixels, the perturbation map must be the direct
%   path's, pixel for pixel. Far below that, at widths of 1e-20 and 1e-50 about a point
%   on the boundary found by zooming in on it, it must match a brute-force iteration of
%   every pixel on its own in fixed point (REFERENCE_ORBIT of the pixel's exact point,
%   as many bits as the frame needs), with the frame's adaptive cap applied, both for a
%   frame centred on the point and for one centred off it, whose reference orbit ends
%   before most pixels escape, so pixels rebase where it ends. The GPU and CPU paths
%   must agree on a deep frame, and REFERENCE_ORBIT's two engines must give the same
%   orbit. GPU tests need canUseGPU() and are filtered without it.
%
% See also PERTURBATION_FRAME, REFERENCE_ORBIT, GENERATE_FRAME, USE_PERTURBATION,
%          MANDELBROT_TEST_CASE

    properties (Constant)
        % a point on the boundary near Seahorse Valley, found by zooming in on the
        % deepest pixel near the middle of the frame, one decade at a time, to 1e-85
        deep_point = ["-0.74384985823204331560482557791295021689980003346813180" + ...
            "100681747252985114024028298180182061135", "0.13192306601293725288409" + ...
            "140437283942439758718494549796654202228404104966491216014637331261892"]
    end

    methods (Test)
        function agrees_with_direct_path(test_case)
            % at widths double still resolves, pixel for pixel
            frames = {-0.743643887037151 + 0.131825904205330i, 1e-6; ...
                -0.840018751752590 + 0.224304941677271i, 1e-7; -1.7497, 1e-8};
            resolution = [40, 30];
            for k = 1:size(frames, 1)
                [center, width] = frames{k, :};
                test_case.assertFalse(use_perturbation(center, width, resolution));
                direct = generate_frame(width, center, resolution, 50, false, 'cpu', [], ...
                    1e4);
                reference = reference_orbit(center, frame_spacing(width, resolution), ...
                    1e4 + 51);
                test_case.verifyEqual(perturbation_frame(reference, width, resolution, ...
                    50, 'cpu', 0, 1e4), direct, sprintf('frame %d', k));
            end
        end

        function agrees_with_brute_force_when_deep(test_case)
            % {width, offset of the frame centre from deep_point, in frame widths}
            frames = {1e-20, 0; 1e-50, 0; 1e-50, 0.3 - 0.2i};
            resolution = [8, 6];
            [cap, levels] = deal(6000, 30);
            for k = 1:size(frames, 1)
                [width, shift] = frames{k, :};
                center = complex_at_pixel((resolution + 1) / 2 + ...
                    [real(shift), -imag(shift)] .* (resolution - 1), ...
                    test_case.deep_point, width, resolution);
                expected = brute_force(center, width, resolution, cap, levels);
                label = sprintf('width %g, shift %s', width, num2str(shift));
                test_case.assertFalse(all(isnan(expected(:))), [label, ': has escapes']);
                test_case.verifyEqual(generate_frame(width, center, resolution, levels, ...
                    false, 'cpu', [], cap), expected, label);
            end
        end

        function gpu_and_cpu_agree_when_deep(test_case)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            for width = [1e-15, 1e-30, 1e-60]
                frame = {width, test_case.deep_point, [24, 16], 40, true};
                test_case.verifyEqual(generate_frame(frame{:}, 'gpu', 0), ...
                    generate_frame(frame{:}, 'cpu'), sprintf('width %g', width));
            end
        end

        function orbit_engines_agree(test_case)
            % the Nashorn script and the loop in MATLAB do the same integer arithmetic
            for center = {test_case.deep_point, -0.75 + 0.1i}
                script = reference_orbit(center{1}, 1e-40, 400);
                in_matlab = reference_orbit(center{1}, 1e-40, 400, 'matlab');
                test_case.verifyEqual(in_matlab, script);
            end
            escaping = reference_orbit(0.5 + 0.5i, 1e-20, 400);
            test_case.verifyTrue(escaping.escaped, 'a centre outside the set escapes');
            test_case.verifyGreaterThan(abs(escaping.z(end)), 2);
            test_case.verifyLessThan(numel(escaping.z), 401);
        end
    end
end

function depth_map = brute_force(center, width, resolution, cap, levels)
% BRUTE_FORCE  Every pixel iterated on its own in fixed point, with the adaptive cap.
%   Each pixel's point is the centre's text plus its offset, as PERTURBATION_FRAME places
%   it, added exactly; its depth is the step index at which its orbit escapes. Then, as
%   GENERATE_FRAME's rule: with m the shallowest escape, found by step index cap, depths
%   past m + levels - 1 are NaN; none found, all NaN.
    parts = center_parts(center);
    [columns, rows] = deal(resolution(1), resolution(2));
    offset_re = ((1:columns) - (columns + 1) / 2) * width / (columns - 1);
    offset_im = ((rows + 1) / 2 - (1:rows)) * (width * rows / columns) / (rows - 1);
    depth_map = nan(rows, columns);
    for row = 1:rows
        for column = 1:columns
            point = [plus_exact(parts(1), offset_re(column)), ...
                plus_exact(parts(2), offset_im(row))];
            orbit = reference_orbit(point, frame_spacing(width, resolution), cap + levels);
            if orbit.escaped
                depth_map(row, column) = numel(orbit.z) - 2;  % z(1) is Z_0
            end
        end
    end
    shallowest = min(depth_map(:), [], 'omitnan');
    if ~(shallowest <= cap)
        depth_map(:) = nan;
    else
        depth_map(depth_map > max(shallowest, shallowest + levels - 1)) = nan;
    end
end

function text = plus_exact(part, offset)
% PLUS_EXACT  Decimal text part plus the double offset, exactly, as decimal text.
    text = string(java.math.BigDecimal(char(part)).add( ...
        java.math.BigDecimal(offset)).toPlainString());
end
