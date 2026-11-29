function frame = dither_frame(rgb, k)
% DITHER_FRAME  A movie frame's colours rounded to 8 bits with a fine, frame-varying dither.
%   frame = dither_frame(rgb, k)
%
%   A movie frame is computed in continuous colour, and rounding it to 8 bits turns a
%   slow gradient, such as a dark background shading by a fraction of a level across
%   many pixels, into flat bands a level apart, which H.264 then flattens further, most
%   of all in dark areas. Adding noise of about a level before rounding (dither) turns
%   the bands into a fine grain whose local average is the true colour, which the eye
%   averages back into a smooth gradient. The noise is triangular, the difference of
%   two uniform numbers in (-1/2, 1/2), so within (-1, 1) of a level, the least
%   amplitude that leaves the rounding error independent of the colour; it is the same
%   in the three channels, so that it is grain in brightness, which yuv420p keeps at
%   full resolution, and not in colour, which it halves. Each pixel is therefore within
%   one level of plain rounding, round(255 * rgb), and the colours are clipped to 0 to
%   255. The noise comes from a random stream seeded with k, so a frame is the same
%   every time it is made, wherever it is made, on a parfor worker or in the client,
%   and changes from frame to frame, so that it reads as grain rather than as a fixed
%   pattern laid over the movie. An 8-bit frame, uint8, is returned as it is.
%
% Inputs
%   rgb  height-by-width-by-3 truecolor image, double or single in [0, 1], or uint8
%   k    frame number, a non-negative integer: the seed of the frame's noise
% Output
%   frame  height-by-width-by-3 uint8 image
%
% See also WRITE_MOVIE, KEYFRAME_FRAME, FRAME_RGB

    if isa(rgb, 'uint8')
        frame = rgb;
        return
    end
    stream = RandStream('threefry4x64_20', 'Seed', k);
    [height, width, ~] = size(rgb);
    noise = rand(stream, height, width) - rand(stream, height, width);
    frame = uint8(min(max(round(255 * double(rgb) + noise), 0), 255));
end
