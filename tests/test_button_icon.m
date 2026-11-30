classdef test_button_icon < mandelbrot_test_case
% TEST_BUTTON_ICON  Unit tests for BUTTON_ICON, the panel's thin-stroke button icons.
%   results = runtests('tests/test_button_icon.m')
%
%   Each icon, home, camera, movie, full_screen and exit_full_screen, is a 24-by-24 RGB
%   image whose every pixel is the glyph's colour mixed with the background's by one
%   coverage, alpha, the same in each channel; it is anti-aliased, with many pixels of
%   partial coverage, more than of full, as a 1.5-pixel stroke has; and its glyph is about
%   18 pixels across, centred, with a margin of background all round. With a plate colour,
%   the glyph is drawn on a rounded plate of that colour, the background left only at its
%   corners. The five glyphs differ, and an unknown name errors. The full-screen glyphs
%   are four diagonal arrows, one to each corner: each is the same under a flip across or
%   down and a quarter turn, with its middle clear, where the shafts stay apart;
%   full_screen's heads, at the corners, cover more of them, and exit_full_screen's, near
%   the middle, more of the square round the middle. The buttons that show them are tested
%   in TEST_MANDELBROT.
%
% See also BUTTON_ICON, MANDELBROT, PANEL_THEME, MANDELBROT_TEST_CASE

    properties (TestParameter)
        name = {'home', 'camera', 'movie', 'full_screen', 'exit_full_screen'}
    end

    methods (Test)
        function icon_is_a_blend_of_two_colours(test_case, name)
            theme = panel_theme();
            cdata = button_icon(name, theme.icon, theme.panel);
            test_case.verifySize(cdata, [24, 24, 3]);
            alpha = icon_alpha(cdata, theme.icon, theme.panel);
            test_case.verifyEqual(alpha(:, :, 2), alpha(:, :, 1), 'AbsTol', 1e-12);
            test_case.verifyEqual(alpha(:, :, 3), alpha(:, :, 1), 'AbsTol', 1e-12);
            test_case.verifyGreaterThanOrEqual(min(alpha(:)), -1e-12);
            test_case.verifyLessThanOrEqual(max(alpha(:)), 1 + 1e-12);
        end

        function icon_is_anti_aliased(test_case, name)
            theme = panel_theme();
            alpha = icon_alpha(button_icon(name, theme.icon, theme.panel), theme.icon, ...
                theme.panel);
            alpha = alpha(:, :, 1);
            partial = alpha > 0.02 & alpha < 0.98;
            test_case.verifyGreaterThan(nnz(partial), 30, 'pixels of partial coverage');
            test_case.verifyGreaterThan(numel(unique(round(alpha(partial) * 64))), 8, ...
                'many levels of coverage, not two');
            test_case.verifyGreaterThan(nnz(partial), nnz(alpha >= 0.98), ...
                'a thin stroke: more edge than solid');
        end

        function glyph_is_about_18_pixels_and_centred(test_case, name)
            theme = panel_theme();
            alpha = icon_alpha(button_icon(name, theme.icon, theme.panel), theme.icon, ...
                theme.panel);
            covered = alpha(:, :, 1) > 0.02;
            rows = find(any(covered, 2));
            columns = find(any(covered, 1));
            extent = max(rows(end) - rows(1), columns(end) - columns(1)) + 1;
            test_case.verifyGreaterThanOrEqual(extent, 16, 'glyph size');
            test_case.verifyLessThanOrEqual(extent, 20, 'glyph size');
            test_case.verifyGreaterThanOrEqual(min(rows(1), columns(1)), 2, 'a margin');
            test_case.verifyLessThanOrEqual(max(rows(end), columns(end)), 23, 'a margin');
            test_case.verifyLessThanOrEqual(abs(columns(1) + columns(end) - 25), 2, ...
                'centred across');
        end

        function plate_fills_all_but_the_corners(test_case, name)
            theme = panel_theme();
            cdata = button_icon(name, [1, 1, 1], theme.panel, theme.accent);
            test_case.verifySize(cdata, [24, 24, 3]);
            corner = squeeze(cdata(1, 1, :))';
            test_case.verifyEqual(corner, theme.panel, 'AbsTol', 1e-12, 'a rounded corner');
            edge = squeeze(cdata(12, 1, :))';
            test_case.verifyEqual(edge, theme.accent, 'AbsTol', 1e-12, 'the plate''s edge');
            test_case.verifyEqual(squeeze(cdata(1, 12, :))', theme.accent, 'AbsTol', 1e-12);
            test_case.verifyNotEqual(cdata, button_icon(name, [1, 1, 1], theme.accent), ...
                'not the square of the plate''s colour');
        end

        function full_screen_arrows_point_out_and_in(test_case)
            theme = panel_theme();
            names = {'full_screen', 'exit_full_screen'};
            corners = zeros(1, 2);
            middles = zeros(1, 2);
            for k = 1:2
                alpha = icon_alpha(button_icon(names{k}, theme.icon, theme.panel), ...
                    theme.icon, theme.panel);
                alpha = alpha(:, :, 1);
                test_case.verifyEqual(rot90(alpha, 2), alpha, 'AbsTol', 1e-12, names{k});
                test_case.verifyEqual(alpha', fliplr(flipud(alpha))', 'AbsTol', 1e-12, ...
                    names{k});
                test_case.verifyLessThan(max(alpha([12, 13], [12, 13]) .* [1, 0; 0, 1], [], 'all'), ...
                    0.02, [names{k}, ': the middle clear across the arrows']);
                test_case.verifyLessThan(max(alpha(1:6, 1:6), [], 'all'), 0.02, ...
                    [names{k}, ': the top-left corner clear: two arrows, not four']);
                corner = alpha(1:7, 18:24);  % the top-right corner's arrow, as each is
                corners(k) = sum(corner(:));
                middle = alpha(8:12, 13:17);  % the top-right quarter of the middle
                middles(k) = sum(middle(:));
            end
            test_case.verifyGreaterThan(corners(1), corners(2), 'heads at the corners');
            test_case.verifyGreaterThan(middles(2), middles(1), 'heads near the middle');
        end

        function glyphs_differ_and_unknown_errors(test_case)
            theme = panel_theme();
            names = {'home', 'camera', 'movie', 'full_screen', 'exit_full_screen'};
            icons = cellfun(@(name) button_icon(name, theme.icon, theme.panel), names, ...
                'UniformOutput', false);
            for a = 1:numel(icons)
                for b = a + 1:numel(icons)
                    test_case.verifyNotEqual(icons{a}, icons{b}, ...
                        sprintf('%s and %s', names{a}, names{b}));
                end
            end
            test_case.verifyError(@() button_icon('star', theme.icon, theme.panel), ...
                'button_icon:unknown');
        end
    end
end

function alpha = icon_alpha(cdata, colour, background)
% ICON_ALPHA  Each pixel's coverage in each channel, from its colour, colour over background.
    alpha = (cdata - reshape(background, 1, 1, 3)) ./ reshape(colour - background, 1, 1, 3);
end
