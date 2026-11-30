function [cdata, hotspot] = grab_pointer()
% GRAB_POINTER  A closed hand, holding the frame: the pointer while the view is dragged.
%   [cdata, hotspot] = grab_pointer()
%
%   A 16-by-16 custom pointer for a figure's PointerShapeCData, a fist seen from the
%   back, its knuckles along the top: a black outline, filled white, the rest
%   transparent. EXPLORE_PRESS shows it while a press on the frame drags the view.
%
% Inputs
%   none
% Outputs
%   cdata    16-by-16 double: 1 black, 2 white, NaN transparent
%   hotspot  [row column] of the pointer's active pixel, the middle of the palm
%
% See also EXPLORE_PRESS

    shape = [
        '................'
        '................'
        '................'
        '................'
        '....##.##.##....'
        '...#oo#oo#oo##..'
        '...#oooooooo#o#.'
        '....#ooooooooo#.'
        '...##ooooooooo#.'
        '..#ooooooooooo#.'
        '..#ooooooooooo#.'
        '...#ooooooooo#..'
        '....#ooooooo#...'
        '.....#oooooo#...'
        '.....#oooooo#...'
        '.....########...'];
    cdata = NaN(size(shape));
    cdata(shape == '#') = 1;
    cdata(shape == 'o') = 2;
    hotspot = [9, 9];
end
