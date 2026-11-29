# Mandelbrot Explorer

[![CI](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml)

An interactive Mandelbrot set explorer for MATLAB. Click to zoom, as deep as 10⁻²⁹⁰ without pixelation, switch colormaps and colour scales on the fly, compute on the CPU or the GPU, and render smooth zoom movies into any point you like.

![A zoom movie made with the explorer's Make Movie button](docs/images/zoom.gif)

*Zoom movie from the explorer itself: from the whole set down to a width of 10⁻³⁰ in Seahorse Valley, a 10³⁰× zoom, rendered by Make Movie and converted to GIF.*

## Getting started

Open this folder in MATLAB and run

```matlab
mandelbrot_gui
```

That opens the explorer on the whole set at 1100×600. Everything else is set from the window itself; each run opens its own window, so several explorers can run side by side.

## Controls

![The explorer at launch](docs/images/launch.png)

**Exploring** (the default)

- Move the mouse over the frame: a zoom rectangle follows the pointer, and *Position* shows the complex coordinate under it, to the pixel at any depth (a readout too long for its box is cut short, with every digit in its tooltip). Move the pointer off the frame and *Position* shows the centre of the view.
- **Left click** zooms in on the rectangle; **right click** zooms out by the same factor.
- **Zoom ×** sets how far one click zooms, 2, 4, 10 (the default) or 100 times; the rectangle changes size to match.
- **Go to a point**: type a real or imaginary part into a *Position* box and press Enter to recentre the view there, keeping its width. Type as many digits as you like; a deep view keeps every one. While you type, the box stops following the pointer (Escape gives it back).
- The **home** button (bottom left, a house) goes back to the whole set.
- The **scale bar** (bottom right) is a round distance in the complex plane, 1, 2 or 5 × 10ᵏ, with its value above it (e.g. *5×10⁻²²* deep in Seahorse Valley); it follows every zoom.
- **Colours**: *bright* (log scale) or *smooth* (linear). Both colour by a continuous escape count, so there are no colour bands.
- **Resolution**, **Colormap**, **Color Levels** and **Max Depth** change the view in place; a colormap change recolours without recomputing. The window is always as wide as the frame; at the smaller resolutions the controls wrap onto two or more lines. *Max Depth* caps the escape search (empty for the built-in cap, which grows as you zoom deeper).
- **GPU** switches between CPU and GPU computation, and names the GPU it found (e.g. *GPU: RTX 4080*). Both give the same frame. It starts ticked whenever a usable GPU is found, and is greyed out when there is none.
- The **camera** button (bottom left) saves the frame as shown, at frame resolution and without the controls, as the next `screenshot_NNN.png` in `screenshots/` in the current folder (made if missing; nothing is ever overwritten) and prints its path.

**Deep zoom**

Keep clicking: the explorer zooms smoothly down to widths of 10⁻²⁹⁰, switching to perturbation theory once a double runs out of digits (see [How it works](#how-it-works)). Deep frames are much faster on the GPU. A coordinate typed into *Position* at a deep view keeps every digit you type.

**Zoom movies**

- Zoom in to where the movie should end, then press the **movie-camera** button (bottom left, highlighted blue while pressed) to show the movie settings, right beside it; press it again to go back to exploring. While it is pressed, clicks do not zoom and the home button is off.
- The movie starts from the whole set (width 5) and zooms into the current view. *Center* takes the zoom target (it starts at the current view's centre, every digit of it; type as many digits as a deep target needs) and *Seconds* the length, which starts at 1 s per decade of zoom (at least 2 s); clear the box to go back to that.
- **Make Movie** asks where to save, renders the movie, colouring each frame as exploring would, and saves it as a crisp H.264 `.mp4` encoded by ffmpeg (or, without ffmpeg, a larger Motion JPEG `.avi`; see Requirements), with a progress bar whose Cancel keeps the frames written so far; its tooltip shows the zoom range. The view on screen is left as it was.

<p>
<img src="docs/images/seahorse.png" alt="Seahorse valley, hot colormap" width="49%">
<img src="docs/images/minibrot.png" alt="Mini-Mandelbrots on the real axis, jet colormap" width="49%">
</p>

*Left: Seahorse Valley at width 2×10⁻³. Right: mini-Mandelbrots on the real axis near −1.7497, width 4×10⁻⁵, jet colormap.*

![A spiral at width 1e-60, computed by perturbation on the GPU](docs/images/deep.png)

*A spiral in Seahorse Valley at width 10⁻⁶⁰, still sharp: computed by perturbation in 0.4 s on the GPU.*

## Requirements

- **MATLAB R2019b or later.**
- **No toolbox is required**, deep zoom included. An optional one adds speed:

| Toolbox | Adds | Without it |
|---|---|---|
| Parallel Computing Toolbox | GPU computation, and movies rendered on a parallel pool | the GPU box is greyed out and everything runs on the CPU; movie frames render one after another |

- **ffmpeg (optional, recommended for movies).** With an ffmpeg that has libx264 on the path or in a usual install folder (found automatically, including a winget install that MATLAB was started before), Make Movie streams its frames to ffmpeg and writes H.264 `.mp4` at near-lossless quality: fine filaments stay sharp, where MATLAB's own MPEG-4 writer blurs and blocks them. Install it with `winget install Gyan.FFmpeg` (Windows), `brew install ffmpeg` (macOS) or `sudo apt install ffmpeg` (Linux). Without it, movies are written as Motion JPEG `.avi` at full quality (sharp, but several times larger), with a one-line notice once a session.

Deep zoom uses the Java that ships inside MATLAB, so it does not run under `matlab -nojvm`; where Java's Nashorn script engine is missing (Java 15 or later, which MATLAB does not use by default) its reference orbits are about 40 times slower.

## How it works

Each frame is an escape-time image: every pixel's point *c* is iterated as *z ← z² + c* from *z = 0* until *|z|* exceeds 2. To keep deep zooms fast and well coloured, the explorer first finds the frame's shallowest escape and then iterates only *Color Levels* steps beyond it; pixels still bounded after that are drawn black as interior. Pixels that fall into an exact cycle are retired early, so frames that are mostly interior come back quickly. The CPU and GPU paths produce identical depth maps.

**Colouring.** An integer escape count colours a frame in bands, one per iteration. The explorer colours by the *normalised iteration count* instead: each escaped pixel is iterated a few steps further, until *|z|* exceeds 2¹⁶, and its count *k* becomes *ν = k + 1 − log₂ log₂|z|*, which is continuous across the bands, on the CPU, the GPU and the perturbation path alike. The colormap is read at 4096 points across the frame's range, finer than its 8-bit steps. The coloured range runs from the frame's smallest *ν* to that plus *Color Levels*, so in a zoom movie it moves smoothly instead of jumping a level at a time. Movie frames are also *supersampled*: computed at 2×2 samples per pixel on the GPU and averaged, so detail finer than a pixel blends instead of flickering from frame to frame.

**Deep zoom.** A double holds about 16 digits, so once neighbouring pixels are closer than a few thousand rounding steps (a width of about 2.4×10⁻⁹ at 1100 pixels across) iterating each pixel in double turns the image blocky and streaked. From there on the explorer uses *perturbation theory*: it iterates only the frame's centre *C* in arbitrary precision (binary fixed point on Java's `BigInteger`, with as many bits as the zoom needs), and every pixel *c = C + δc* in double as its small difference *δ* from that reference orbit, *δ ← (2Z + δ)δ + δc*, which loses nothing to rounding. Where a pixel strays from the reference, or the reference escapes, the pixel is *rebased* onto the start of the orbit (Zhuoran's method), so one reference serves the whole frame without glitches. The deep path runs on the CPU or the GPU and gives the same depth map on both; checked against brute-force high-precision iteration of every pixel, it matches exactly. The view's centre is kept as decimal text, so clicks, the position readout and movie targets keep every digit however deep you go, and a zoom movie computes its reference orbit once for all its frames.

*Limits and speed.* Widths down to 10⁻²⁹⁰ are supported; below that a pixel's offset from the centre would underflow double. The reference orbit costs about 5 µs per iteration at a few hundred digits, a fraction of a second per frame. Deeper frames escape later (near Seahorse Valley, about 800 iterations at 10⁻¹⁵, 3,200 at 10⁻⁶⁰ and 13,500 at 10⁻²⁸⁰), so on an RTX 4080 a 1100×600 frame takes 0.2–0.4 s down to 10⁻⁶⁰, while the CPU path takes 25–95 s; use the GPU for deep zooms. A frame wholly inside the set at a deep zoom runs every iteration up to the search cap, as there is no exact cycle to detect there.

## Development

```matlab
buildtool          % Code Analyzer check, then the unit tests in tests/
buildtool test     % tests only
```

`buildtool` needs R2023b or later. The test suite covers the compute core, the colouring, the movie writer and the GUI controls; GPU tests are skipped when no GPU is available. CI runs both tasks on every push.

## Licence

[MIT](LICENSE) © 2017 Abhranil Das and Alicia Downard. This repository, [abhranildas/mandelbrot-explorer](https://github.com/abhranildas/mandelbrot-explorer), is the project's canonical home; [adownard/Mandelbrot](https://github.com/adownard/Mandelbrot) holds an earlier copy.
