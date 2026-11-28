function area = screen_work_area(window, monitors, work_areas)
% SCREEN_WORK_AREA  The work area of the monitor that holds a window, in the root's pixels.
%   area = screen_work_area(window)
%   area = screen_work_area(window, monitors, work_areas)
%
%   The part of a monitor a window may cover, its taskbar left out, for the monitor that
%   holds window: the one whose rectangle window overlaps most, as Windows itself
%   chooses, the first of equals; if window overlaps none, the one nearest its centre;
%   if window is empty, the primary. Each monitor's rectangle and work area come from
%   SCREEN_MONITORS unless given. MANDELBROT_GUI fits its window to this area, so a
%   window on a second monitor is fitted to that monitor and stays on it (B3.10), where
%   it was once fitted to the primary monitor and moved there.
%
% Inputs
%   window      [left bottom width height] of the window, pixels, root coordinates, as a
%               figure's OuterPosition in pixels gives it; or empty for the primary
%   monitors    optional, n-by-4 [left bottom width height] of each monitor, pixels,
%               root coordinates, the primary first; by default from SCREEN_MONITORS
%   work_areas  optional, n-by-4, each monitor's work area, in the same form; by
%               default from SCREEN_MONITORS
% Output
%   area  [left bottom width height] of the work area, pixels, root coordinates, from
%         the primary monitor's bottom-left corner, 1-based
%
% See also SCREEN_MONITORS, MANDELBROT_GUI

    if nargin < 2
        [monitors, work_areas] = screen_monitors();
    end
    index = 1;  % the primary
    if ~isempty(window)
        low = max(window(1:2), monitors(:, 1:2));
        high = min(window(1:2) + window(3:4), monitors(:, 1:2) + monitors(:, 3:4));
        overlap = prod(max(high - low, 0), 2);
        if any(overlap > 0)
            [~, index] = max(overlap);
        else
            % how far the window's centre lies outside each monitor, pixels
            centre = window(1:2) + window(3:4) / 2;
            outside = max(max(monitors(:, 1:2) - centre, centre - monitors(:, 1:2) ...
                - monitors(:, 3:4)), 0);
            [~, index] = min(sum(outside.^2, 2));
        end
    end
    area = work_areas(index, :);
end
