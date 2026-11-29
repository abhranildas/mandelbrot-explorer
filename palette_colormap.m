function cmap = palette_colormap(name, n_colours)
% PALETTE_COLORMAP  One of the explorer's own multi-colour palettes as a colormap, or their names.
%   cmap = palette_colormap(name, n_colours)
%   names = palette_colormap()
%
%   Each palette is a few colours, its stops, spaced evenly from its first end to its
%   last, through which the map runs smoothly: the stops are taken into OKLab, a
%   perceptual colour space in which equal steps look about equally different (Bjorn
%   Ottosson, 2020), joined there by a shape-preserving cubic (PCHIP), which never
%   overshoots a stop, and the map's n_colours rows read off that curve at evenly spaced
%   points and taken back into sRGB. So lightness and hue change steadily between stops,
%   with no muddy middle, as a straight line in RGB can give between two far-apart hues.
%   A palette with cycles above 1 runs through its stops that many times from end to
%   end, its last stop its first again, so the seam between cycles is seamless; that
%   repeats each hue at several depths, which brings out fine structure in a deep zoom,
%   where the frame's depths span many steps.
%
%   None starts or ends at black, the interior's colour (ESCAPE_COLORMAP): every row
%   has a channel of 40/255 or more, so the shallowest escapes stay apart from the
%   interior. With no inputs it returns the palettes' names, as MANDELBROT_GUI's
%   colormap menu shows them; ESCAPE_COLORMAP takes any of them, in any case.
%
%   The palettes:
%     Lagoon  deep ocean: navy, teal, aqua, pale gold, then near white
%     Ember   a sunset: deep purple, crimson, orange, gold, then cream
%     Aurora  northern lights: midnight blue, indigo, green, lime, then pink
%     Opal    a play of colour: blue, cyan, pale gold, rose, violet, three times over
%     Frost   ice: slate blue, periwinkle, pale cyan, pale mint, then white
%
% Inputs
%   name       a palette's name, char or string, in any case
%   n_colours  number of rows, a positive integer
% Output
%   cmap   n_colours-by-3 colormap, RGB in [0, 1]
%   names  with no inputs: the palettes' names, an n-by-1 cell array of char
%
% See also ESCAPE_COLORMAP, MANDELBROT_GUI, INTERP1

    palettes = palette_stops();
    if nargin == 0
        cmap = {palettes.name}';
        return
    end
    palette = palettes(strcmpi({palettes.name}, name));
    if isempty(palette)
        error('palette_colormap:unknown', 'No palette is called %s.', char(name));
    end
    stops = srgb_to_oklab(palette.stops);
    places = linspace(0, 1, size(stops, 1));
    t = (0:n_colours - 1)' / max(n_colours - 1, 1);  % 0 to 1, end to end
    if palette.cycles > 1
        t = t * palette.cycles;
        t = t - floor(t);  % each cycle from its first stop; the last row is the first stop
    end
    cmap = oklab_to_srgb(interp1(places, stops, t, 'pchip'));
end

function palettes = palette_stops()
% PALETTE_STOPS  Every palette: its name, its stops (sRGB, 0 to 255, darkest first) and cycles.
    palettes = struct( ...
        'name', {'Lagoon', 'Ember', 'Aurora', 'Opal', 'Frost'}, ...
        'stops', { ...
        [8, 22, 64; 10, 80, 120; 22, 150, 160; 110, 214, 200; 240, 226, 160; 255, 252, 240], ...
        [40, 10, 72; 120, 16, 80; 200, 36, 60; 244, 110, 30; 255, 196, 64; 255, 244, 214], ...
        [12, 14, 48; 52, 32, 140; 20, 140, 120; 120, 220, 80; 220, 250, 120; ...
        255, 140, 210], ...
        [26, 40, 140; 30, 170, 220; 250, 230, 160; 236, 90, 130; 110, 40, 160; ...
        26, 40, 140], ...
        [28, 36, 78; 78, 96, 170; 140, 160, 230; 170, 220, 245; 205, 245, 230; ...
        252, 254, 255]} ...
        , 'cycles', {1, 1, 1, 3, 1});
    for k = 1:numel(palettes)
        palettes(k).stops = palettes(k).stops / 255;
    end
end

function lab = srgb_to_oklab(rgb)
% SRGB_TO_OKLAB  sRGB rows in [0, 1] to OKLab rows [L a b] (Ottosson's matrices).
    linear = rgb / 12.92;
    curved = rgb > 0.04045;
    linear(curved) = ((rgb(curved) + 0.055) / 1.055) .^ 2.4;
    lms = linear * [0.4122214708, 0.2119034982, 0.0883024619; ...
        0.5363325363, 0.6806995451, 0.2817188376; ...
        0.0514459929, 0.1073969566, 0.6299787005];
    lab = nthroot(lms, 3) * [0.2104542553, 1.9779984951, 0.0259040371; ...
        0.7936177850, -2.4285922050, 0.7827717662; ...
        -0.0040720468, 0.4505937099, -0.8086757660];
end

function rgb = oklab_to_srgb(lab)
% OKLAB_TO_SRGB  OKLab rows [L a b] to sRGB rows, each channel clipped to [0, 1].
    lms = (lab * [1, 1, 1; 0.3963377774, -0.1055613458, -0.0894841775; ...
        0.2158037573, -0.0638541728, -1.2914855480]) .^ 3;
    linear = lms * [4.0767416621, -1.2684380046, -0.0041960863; ...
        -3.3077115913, 2.6097574011, -0.7034186147; ...
        0.2309699292, -0.3413193965, 1.7076147010];
    linear = min(max(linear, 0), 1);
    rgb = 12.92 * linear;
    curved = linear > 0.0031308;
    rgb(curved) = 1.055 * linear(curved) .^ (1 / 2.4) - 0.055;
    rgb = min(max(rgb, 0), 1);
end
