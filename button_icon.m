function cdata = button_icon(name, colour, background, plate)
% BUTTON_ICON  A thin-stroke, anti-aliased outline icon for a button: house, cameras, full screen.
%   cdata = button_icon(name, colour, background)
%   cdata = button_icon(name, colour, background, plate)
%
%   The glyph is drawn from vector geometry, line segments, circles and rounded
%   rectangles, on a 24-unit grid, scaled so that the grid is 18 pixels across, centred
%   in a 24-pixel square image, with a stroke 2 units wide, 1.5 pixels, and round joins
%   and ends. It is sampled 8 by 8 times a pixel, each sample inside the stroke or
%   not, and the samples averaged, so a pixel's coverage, its alpha, is the fraction of
%   it the stroke covers, from 0 to 1 in steps of 1/64: an anti-aliased edge. Each
%   pixel is then the colour mixed with the background by that alpha. No image file or
%   toolbox is needed. With a plate colour, the glyph is drawn on a plate of that
%   colour, a square with corners rounded to 5 pixels, anti-aliased the same way, that
%   fills the image, the background showing only at its corners: the look of a pressed
%   toggle button. 'home' is a house, a roof and walls in one outline with a door;
%   'camera' a still camera, a rounded body with a hump on top and a round lens;
%   'movie' a video camera, a rounded body with a triangle to its right;
%   'full_screen' four corner brackets at the corners of the square, pointing out, to
%   enter full screen; and 'exit_full_screen' the same four corners turned inward,
%   their points towards the middle, to leave it.
%
% Inputs
%   name        'home', 'camera', 'movie', 'full_screen' or 'exit_full_screen'
%   colour      the glyph's colour, RGB in [0, 1]
%   background  the colour around it, RGB in [0, 1]
%   plate       optional, default none: the colour of a rounded plate behind the glyph,
%               RGB in [0, 1]
% Output
%   cdata       24-by-24-by-3 RGB in [0, 1], a uicontrol's CData
%
% See also MANDELBROT_GUI, FLAT_BUTTON, PANEL_THEME

    pixels = 24;  % the image's width and height
    samples = 8;  % per pixel, across and down
    glyph = 18;  % pixels the 24-unit grid spans
    half_stroke = 1;  % units: a stroke 2 units, 1.5 pixels wide
    % each sample's place on the grid, y down, the grid centred in the image
    at = ((1:pixels * samples) - 0.5) / samples;  % pixels
    at = (at - pixels / 2) * 24 / glyph + 12;  % units
    [x, y] = meshgrid(at);
    switch name
        case 'home'
            d = min(polyline_distance(x, y, [3, 10; 12, 3; 21, 10; 21, 21; 3, 21; 3, 10]), ...
                polyline_distance(x, y, [9.5, 21; 9.5, 14.5; 14.5, 14.5; 14.5, 21]));
        case 'camera'
            d = min(cat(3, rounded_box_distance(x, y, [2, 7.5, 22, 20.5], 2.5), ...
                polyline_distance(x, y, [7.5, 7.5; 9.5, 4.5; 14.5, 4.5; 16.5, 7.5]), ...
                abs(hypot(x - 12, y - 14) - 3.5)), [], 3);
        case 'movie'
            d = min(rounded_box_distance(x, y, [2, 6, 15.5, 18], 2.5), ...
                polyline_distance(x, y, [15.5, 10; 22, 6.5; 22, 17.5; 15.5, 14]));
        case 'full_screen'
            % a bracket at each corner, its point at the corner, its arms along the edges
            d = min(cat(3, ...
                polyline_distance(x, y, corner_bracket([2.5, 2.5], [1, 1])), ...
                polyline_distance(x, y, corner_bracket([21.5, 2.5], [-1, 1])), ...
                polyline_distance(x, y, corner_bracket([21.5, 21.5], [-1, -1])), ...
                polyline_distance(x, y, corner_bracket([2.5, 21.5], [1, -1]))), [], 3);
        case 'exit_full_screen'
            % a bracket in each corner, its point towards the middle, its arms outward
            d = min(cat(3, ...
                polyline_distance(x, y, corner_bracket([9.5, 9.5], [-1, -1])), ...
                polyline_distance(x, y, corner_bracket([14.5, 9.5], [1, -1])), ...
                polyline_distance(x, y, corner_bracket([14.5, 14.5], [1, 1])), ...
                polyline_distance(x, y, corner_bracket([9.5, 14.5], [-1, 1]))), [], 3);
        otherwise
            error('button_icon:unknown', 'No icon is called %s.', name);
    end
    coverage = @(inside) squeeze(mean(mean(reshape(double(inside), samples, pixels, ...
        samples, pixels), 1), 3));
    alpha = coverage(d <= half_stroke);
    cdata = zeros(pixels, pixels, 3);
    for k = 1:3
        cdata(:, :, k) = background(k);
    end
    if nargin > 3
        % the plate, in pixels: a rounded square filling the image
        [px, py] = meshgrid(((1:pixels * samples) - 0.5) / samples);
        on_plate = coverage(rounded_box_distance(px, py, [0, 0, pixels, pixels], 5, ...
            true) <= 0);
        cdata = cdata + on_plate .* (reshape(plate, 1, 1, 3) - cdata);
    end
    cdata = cdata + alpha .* (reshape(colour, 1, 1, 3) - cdata);
end

function points = corner_bracket(corner, arms)
% CORNER_BRACKET  The vertices of an L-shaped bracket, n-by-2 units: its point at corner,
%   [x y], its two arms 6 units long, across in the direction arms(1), 1 or -1, and down
%   in the direction arms(2), the point rounded to a radius of 2 units, so the stroke
%   meets the pixel grid at many angles and is anti-aliased all along its bend.
    arm = 6;
    radius = 2;
    turn = linspace(0, pi / 2, 9)';
    bend = corner + radius * arms - radius * [arms(1) * sin(turn), arms(2) * cos(turn)];
    points = [corner + [arms(1) * arm, 0]; bend; corner + [0, arms(2) * arm]];
end

function d = polyline_distance(x, y, points)
% POLYLINE_DISTANCE  Each point's distance to a polyline, its vertices points, n-by-2.
    d = inf(size(x));
    for k = 1:size(points, 1) - 1
        a = points(k, :);
        ab = points(k + 1, :) - a;
        t = min(max(((x - a(1)) * ab(1) + (y - a(2)) * ab(2)) / (ab * ab'), 0), 1);
        d = min(d, hypot(x - a(1) - t * ab(1), y - a(2) - t * ab(2)));
    end
end

function d = rounded_box_distance(x, y, box, radius, signed)
% ROUNDED_BOX_DISTANCE  Each point's distance to the outline of a rounded rectangle,
%   box [left top right bottom], its corners rounded to radius; with signed true, the
%   signed distance instead, negative inside.
    centre = [box(1) + box(3), box(2) + box(4)] / 2;
    inner = [box(3) - box(1), box(4) - box(2)] / 2 - radius;
    qx = abs(x - centre(1)) - inner(1);
    qy = abs(y - centre(2)) - inner(2);
    d = hypot(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - radius;
    if nargin < 5 || ~signed
        d = abs(d);
    end
end
