classdef test_palette_colormap < mandelbrot_test_case
% TEST_PALETTE_COLORMAP  Unit tests for PALETTE_COLORMAP, the explorer's own palettes.
%   results = runtests('tests/test_palette_colormap.m')
%
%   With no inputs it names the five palettes. Each palette, at any length, is that many
%   rows of RGB in [0, 1], with no NaN; starts at its first stop and, unless it cycles,
%   ends at its last; runs smoothly, no two neighbouring rows of a long map far apart;
%   is never black, nor drawn black in 8 bits, its darkest row well clear of the
%   interior; and passes through ESCAPE_COLORMAP unchanged, in any case. A cycled
%   palette repeats itself, a cycle apart, its seam continuous. An unknown name errors.
%   The colormap menu offering them is tested in TEST_MANDELBROT_GUI.
%
% See also PALETTE_COLORMAP, ESCAPE_COLORMAP, MANDELBROT_TEST_CASE

    methods (Test)
        function names_the_five_palettes(test_case)
            test_case.verifyEqual(palette_colormap(), ...
                {'Lagoon'; 'Ember'; 'Aurora'; 'Opal'; 'Frost'});
        end

        function maps_are_rgb_rows_of_the_length_asked(test_case)
            for name = palette_colormap()'
                for n = [1, 2, 3, 50, 683, 4096]
                    cmap = palette_colormap(name{1}, n);
                    label = sprintf('%s(%d)', name{1}, n);
                    test_case.verifySize(cmap, [n, 3], label);
                    test_case.verifyFalse(any(isnan(cmap(:))), [label, ': NaN']);
                    test_case.verifyGreaterThanOrEqual(min(cmap(:)), 0, label);
                    test_case.verifyLessThanOrEqual(max(cmap(:)), 1, label);
                end
            end
        end

        function never_black_and_well_clear_of_the_interior(test_case)
            for name = palette_colormap()'
                cmap = palette_colormap(name{1}, 4096);
                test_case.verifyGreaterThanOrEqual(min(max(cmap, [], 2)), 40 / 255, ...
                    [name{1}, ': its darkest row''s brightest channel']);
                for n = 1:300
                    test_case.verifyFalse(any(all(floor(255 * ...
                        palette_colormap(name{1}, n)) == 0, 2)), ...
                        sprintf('%s(%d): a row drawn black', name{1}, n));
                end
            end
        end

        function runs_smoothly_from_stop_to_stop(test_case)
            for name = palette_colormap()'
                cmap = palette_colormap(name{1}, 4096);
                test_case.verifyLessThan(max(abs(diff(cmap)), [], 'all'), 0.01, ...
                    [name{1}, ': neighbouring rows of 4096 far apart']);
                ends = palette_colormap(name{1}, 2);
                test_case.verifyEqual(cmap([1, end], :), ends, 'AbsTol', 1e-12, ...
                    [name{1}, ': its ends, at any length']);
                test_case.verifyGreaterThan(max(abs(diff(cmap)), [], 'all'), 0, ...
                    [name{1}, ': a ramp, not one colour']);
            end
        end

        function a_cycled_palette_repeats_itself(test_case)
            % Opal runs through its stops three times: rows a cycle apart are the same
            % colour, and it ends where it started
            cmap = palette_colormap('Opal', 301);  % rows 1, 101, 201 and 301 start cycles
            test_case.verifyEqual(cmap(1:100, :), cmap(101:200, :), 'AbsTol', 1e-12);
            test_case.verifyEqual(cmap(1:100, :), cmap(201:300, :), 'AbsTol', 1e-12);
            test_case.verifyEqual(cmap(end, :), cmap(1, :), 'AbsTol', 1e-12, ...
                'its last row is its first');
            seam = palette_colormap('Opal', 4096);
            test_case.verifyLessThan(max(abs(diff(seam)), [], 'all'), 0.01, ...
                'no jump at a seam');
            lagoon = palette_colormap('Lagoon', 301);
            test_case.verifyGreaterThan(max(abs(lagoon(1, :) - lagoon(end, :))), 0.5, ...
                'an uncycled palette runs from dark to light');
        end

        function escape_colormap_takes_them_unchanged(test_case)
            for name = palette_colormap()'
                for n = [1, 190, 4096]
                    test_case.verifyEqual(escape_colormap(lower(name{1}), n), ...
                        palette_colormap(name{1}, n), sprintf('%s(%d)', name{1}, n));
                end
                test_case.verifyEqual(escape_colormap(upper(name{1}), 20), ...
                    palette_colormap(name{1}, 20), [name{1}, ': in any case']);
            end
        end

        function an_unknown_name_errors(test_case)
            test_case.verifyError(@() palette_colormap('Sepia', 10), ...
                'palette_colormap:unknown');
        end
    end
end
