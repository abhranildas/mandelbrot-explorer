classdef test_screen_work_area < mandelbrot_test_case
% TEST_SCREEN_WORK_AREA  Unit tests for SCREEN_WORK_AREA and SCREEN_MONITORS.
%   results = runtests('tests/test_screen_work_area.m')
%
%   The work area is the one of the monitor a window overlaps most, of the nearest
%   monitor if it overlaps none, and of the primary for no window, tested on two and
%   three stand-in monitors, beside, left of and above the primary (B3.10). On the real
%   screen, SCREEN_MONITORS gives a row per MonitorPositions row, each work area inside
%   its monitor, and, with one monitor, the work area the primary-only rule gave before
%   B3.10: Java's maximum window bounds cut to ScreenSize, so a single screen is fitted
%   exactly as before. MANDELBROT_GUI's use of it is tested by TEST_MANDELBROT_GUI.
%
% See also SCREEN_WORK_AREA, SCREEN_MONITORS, TEST_MANDELBROT_GUI, MANDELBROT_TEST_CASE

    properties (Constant)
        % a 1920x1080 primary with a 48-pixel taskbar, a 1280x1024 monitor to its right
        % and a 1024x768 one to its left and above, without taskbars
        monitors = [1, 1, 1920, 1080; 1921, 1, 1280, 1024; -1023, 500, 1024, 768]
        work_areas = [1, 49, 1920, 1032; 1921, 1, 1280, 1024; -1023, 500, 1024, 768]
    end

    methods (Test)
        function window_takes_its_monitors_work_area(test_case)
            % {window, monitor expected}
            cases = {
                [100, 100, 800, 600], 1        % on the primary
                [2000, 100, 800, 600], 2       % on the right-hand monitor
                [1800, 100, 800, 600], 2       % across both, mostly on the right
                [1500, 100, 800, 600], 1       % across both, mostly on the primary
                [-600, 700, 400, 300], 3       % on the left-hand, upper monitor
                [-200, 600, 800, 600], 1       % across it and the primary, mostly the primary
                };
            for k = 1:size(cases, 1)
                [window, expected] = cases{k, :};
                test_case.verifyEqual(screen_work_area(window, test_case.monitors, ...
                    test_case.work_areas), test_case.work_areas(expected, :), ...
                    sprintf('window %s', mat2str(window)));
            end
        end

        function window_off_every_monitor_takes_the_nearest(test_case)
            cases = {
                [3500, 100, 200, 200], 2       % right of the right-hand monitor
                [500, -900, 200, 200], 1       % below the primary
                [-1500, 1400, 200, 200], 3     % up and left
                };
            for k = 1:size(cases, 1)
                [window, expected] = cases{k, :};
                test_case.verifyEqual(screen_work_area(window, test_case.monitors, ...
                    test_case.work_areas), test_case.work_areas(expected, :), ...
                    sprintf('window %s', mat2str(window)));
            end
        end

        function no_window_takes_the_primary(test_case)
            test_case.verifyEqual(screen_work_area([], test_case.monitors, ...
                test_case.work_areas), test_case.work_areas(1, :));
        end

        function equal_overlaps_take_the_first(test_case)
            % a window across the primary and the right-hand monitor, half on each
            window = [1921 - 400, 100, 800, 600];
            test_case.verifyEqual(screen_work_area(window, test_case.monitors, ...
                test_case.work_areas), test_case.work_areas(1, :));
        end

        function real_monitors_have_work_areas_inside_them(test_case)
            [screens, areas] = screen_monitors();
            test_case.verifyEqual(screens, get(groot, 'MonitorPositions'));
            test_case.verifySize(areas, size(screens));
            test_case.verifyGreaterThan(areas(:, 3:4), 0, 'work areas have a size');
            test_case.verifyGreaterThanOrEqual(areas(:, 1:2), screens(:, 1:2));
            test_case.verifyLessThanOrEqual(areas(:, 1:2) + areas(:, 3:4), ...
                screens(:, 1:2) + screens(:, 3:4));
        end

        function single_screen_as_before(test_case)
            % one monitor: the work area of the rule before B3.10, wherever the window is
            test_case.assumeEqual(size(get(groot, 'MonitorPositions'), 1), 1, ...
                'More than one monitor: the primary-only rule does not apply.');
            expected = primary_work_area();
            screen = get(groot, 'ScreenSize');
            for window = {[], [100, 100, 800, 600], [screen(3) - 100, 50, 800, 600], ...
                    [screen(3) + 500, 50, 800, 600]}
                test_case.verifyEqual(screen_work_area(window{1}), expected, ...
                    sprintf('window %s', mat2str(window{1})));
            end
        end
    end
end

function area = primary_work_area()
% PRIMARY_WORK_AREA  The work area MANDELBROT_GUI used before B3.10: Java's maximum window
%   bounds, converted to the root's coordinates and cut to ScreenSize, or the whole of
%   ScreenSize where Java cannot be asked.
    area = get(groot, 'ScreenSize');
    try
        bounds = java.awt.GraphicsEnvironment.getLocalGraphicsEnvironment() ...
            .getMaximumWindowBounds();
        work = [bounds.x + 1, area(4) - bounds.y - bounds.height + 1, bounds.width, ...
            bounds.height];
        low = max(work(1:2), area(1:2));
        high = min(work(1:2) + work(3:4), area(1:2) + area(3:4));
        if all(high > low)
            area = [low, high - low];
        end
    catch
        % no Java: keep ScreenSize
    end
end
