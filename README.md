# Mandelbrot Explorer

An interactive Mandelbrot set explorer for MATLAB: click to explore, deep zoom, GPU acceleration, save images and zoom movies.

<p>
<img src="docs/images/zoom2.gif" alt="A zoom movie made with the explorer" width="49%">
<img src="docs/images/zoom.gif" alt="Another zoom movie made with the explorer" width="49%">
</p>

## Getting started

1. Get the code: `git clone https://github.com/abhranildas/mandelbrot-explorer.git` (or **Code → Download ZIP** and unzip).
2. In MATLAB (R2019b or later), open the folder and run `mandelbrot`.

Optional:
Parallel Computing Toolbox for GPU speed.
[ffmpeg](https://ffmpeg.org) (for crisp movies) is downloaded automatically on first launch; or install it yourself with `winget install Gyan.FFmpeg`, `brew install ffmpeg` or `sudo apt install ffmpeg`.

![The explorer](docs/images/launch.png)

<p>
<img src="docs/images/seahorse.png" alt="Seahorse Valley" width="49%">
<img src="docs/images/minibrot.png" alt="Mini-Mandelbrots on the real axis" width="49%">
</p>

![A spiral at width 10⁻⁶⁰](docs/images/deep.png)

License: [MIT](LICENSE) © 2017 Abhranil Das and Alicia Downard
