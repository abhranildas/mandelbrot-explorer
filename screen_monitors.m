function [monitors, work_areas] = screen_monitors()
% SCREEN_MONITORS  Each monitor's rectangle and work area, in the root's pixels.
%   [monitors, work_areas] = screen_monitors()
%
%   monitors is groot's MonitorPositions, one row per monitor, the primary first.
%   work_areas has one row for each: the part of that monitor a window may cover, with
%   the taskbar (or dock, or menu bar) left out. It comes from Java: each screen
%   device's bounds less its insets (java.awt.Toolkit's getScreenInsets), converted to
%   the root's coordinates, which run from the primary monitor's bottom-left corner, y
%   up, 1-based, where Java's run from its top-left corner, y down, 0-based. A device is
%   matched to the monitor whose rectangle its converted bounds overlap most, and its
%   work area is cut to that rectangle. Java's units are converted by the ratio of the
%   primary monitor's width in the root's pixels to its width in Java's, which is 1 at a
%   display scale of 100%; at a higher scale this assumes one scale for every monitor,
%   and was not checked on a scaled display (B3.10). A monitor no Java device matches,
%   or every monitor where Java cannot be asked, gets its whole rectangle less a
%   taskbar allowance of 48 pixels along its bottom, the height of the Windows 11
%   taskbar at 100%.
%
%   SCREEN_WORK_AREA picks the row for a window; this is kept apart from it so that a
%   test can stand in for the monitors.
%
% Inputs
%   none
% Outputs
%   monitors    n-by-4 [left bottom width height] of each monitor, pixels, root
%               coordinates, the primary first (groot's MonitorPositions)
%   work_areas  n-by-4 [left bottom width height] of each monitor's work area, pixels,
%               root coordinates, row k inside monitors(k, :)
%
% See also SCREEN_WORK_AREA, MANDELBROT_GUI

    monitors = get(groot, 'MonitorPositions');
    taskbar = 48;  % pixels, the allowance where Java gives no work area
    work_areas = monitors + [0, taskbar, 0, -taskbar];
    try
        environment = java.awt.GraphicsEnvironment.getLocalGraphicsEnvironment();
        devices = environment.getScreenDevices();
        toolkit = java.awt.Toolkit.getDefaultToolkit();
        primary = environment.getDefaultScreenDevice().getDefaultConfiguration() ...
            .getBounds();
        scale = monitors(1, 3) / primary.width;  % root pixels per Java unit
        top = monitors(1, 2) + monitors(1, 4);  % the primary's top edge, Java's y = 0
        best = zeros(size(monitors, 1), 1);  % overlap of the device matched to each
        for k = 1:numel(devices)
            configuration = devices(k).getDefaultConfiguration();
            bounds = configuration.getBounds();
            insets = toolkit.getScreenInsets(configuration);
            screen = scale * [bounds.x, bounds.y, bounds.width, bounds.height];
            work = scale * [bounds.x + insets.left, bounds.y + insets.top, ...
                bounds.width - insets.left - insets.right, ...
                bounds.height - insets.top - insets.bottom];
            screen = [screen(1) + 1, top - screen(2) - screen(4), screen(3:4)];
            work = [work(1) + 1, top - work(2) - work(4), work(3:4)];
            [overlap, match] = max(overlap_area(screen, monitors));
            if overlap > best(match)
                best(match) = overlap;
                work_areas(match, :) = intersect_rectangles(work, monitors(match, :));
            end
        end
    catch
        % no Java: every monitor keeps the taskbar allowance
    end
end

function areas = overlap_area(rectangle, rectangles)
% OVERLAP_AREA  Area of the overlap of rectangle with each row of rectangles, pixels^2.
%   [left bottom width height] each.
    low = max(rectangle(1:2), rectangles(:, 1:2));
    high = min(rectangle(1:2) + rectangle(3:4), rectangles(:, 1:2) + rectangles(:, 3:4));
    areas = prod(max(high - low, 0), 2);
end

function overlap = intersect_rectangles(a, b)
% INTERSECT_RECTANGLES  The overlap of rectangles a and b, [left bottom width height];
%   b if they do not overlap.
    low = max(a(1:2), b(1:2));
    high = min(a(1:2) + a(3:4), b(1:2) + b(3:4));
    if all(high > low)
        overlap = [low, high - low];
    else
        overlap = b;
    end
end
