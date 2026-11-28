function short = gpu_short_name(name)
% GPU_SHORT_NAME  A GPU's name without its vendor and brand prefixes, for a short label.
%   short = gpu_short_name(name)
%
%   Drops, from the front of name, every leading word that only names the maker or the
%   consumer brand: NVIDIA, GeForce, AMD, ATI, Radeon and Intel, in any case, each
%   followed by spaces, and the marks (R) and (TM) anywhere, so 'NVIDIA GeForce RTX
%   4080' gives 'RTX 4080', 'NVIDIA RTX A6000' 'RTX A6000' and 'AMD Radeon RX 9070 XT'
%   'RX 9070 XT'. A line name that tells the cards apart is kept: 'Quadro RTX 5000',
%   'Tesla V100-SXM2-16GB', 'Arc A770'. If nothing would be left, name is returned
%   trimmed. MANDELBROT_GUI labels its GPU checkbox 'GPU: ' and this.
%
% Inputs
%   name   the GPU's name, as gpuDevice().Name gives it, char or a string scalar
% Output
%   short  the name without those prefixes, char
%
% See also MANDELBROT_GUI

    full_name = strtrim(char(name));
    short = strtrim(regexprep(full_name, '\((R|TM)\)', '', 'ignorecase'));
    prefixes = '^(NVIDIA|GeForce|AMD|ATI|Radeon|Intel)\s+';
    shorter = regexprep(short, prefixes, '', 'ignorecase');
    while ~strcmp(shorter, short)
        short = shorter;
        shorter = regexprep(short, prefixes, '', 'ignorecase');
    end
    if isempty(short)
        short = full_name;
    end
end
