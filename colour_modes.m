function names = colour_modes()
% COLOUR_MODES  The colour modes, as MANDELBROT_GUI's Colours menu shows them.
%   names = colour_modes()
%
%   'Smooth' colours each frame by its continuous escape depths, without contours, and
%   'Layered' by its integer depths, a band of one colour per escape step; both on a
%   log scale, log(depth + 1) (FRAME_VALUES). Lower-cased, each is a colour_mode that
%   FRAME_VALUES and FRAME_RGB take, and MANDELBROT_GUI's colour_mode input must be one
%   of them, in any case. Smooth, first, is the default.
%
% Inputs
%   none
% Output
%   names  2-by-1 cell array of char, {'Smooth'; 'Layered'}
%
% See also FRAME_VALUES, MANDELBROT_GUI

    names = {'Smooth'; 'Layered'};
end
