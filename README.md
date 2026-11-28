# Mandelbrot Explorer

[![CI](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml)

An interactive Mandelbrot set explorer for MATLAB. Click to zoom, as deep as 10⁻²⁹⁰ without pixelation, switch colormaps and colour scales on the fly, compute on the CPU or the GPU, and render smooth zoom movies into any point you like.

![A zoom movie made with the explorer's Make Movie button](docs/images/zoom.gif)

*Zoom movie from the explorer itself: 10⁵× into a chain of mini-Mandelbrots on the real axis near −1.7497, rendered by Make Movie and converted to GIF.*

## Getting started

```matlab
mandelbrot_gui
```

That opens the explorer on the whole set at 1100×600. Every launch setting is an optional name-value argument:

```matlab
mandelbrot_gui(center = -0.743643887037151 + 0.131825904205330i, width = 2e-3, ...
    cmap_name = 'jet', computation_mode = 'gpu')
```

| Argument | Default | What it sets |
|---|---|---|
| `center` | `-0.84 + 0.224i` | frame centre on the complex plane: a number, or decimal text such as `'-0.7438498582320433156048255779 + 0.1319230660129372528840914044i'` for a deep start with more digits than a double holds |
| `width` | `5` | frame width on the complex plane, down to 10⁻²⁹⁰ |
| `resolution` | `[1100 600]` | frame size in pixels, `[width height]` |
| `depth_levels` | `50` | iterations kept past the frame's shallowest escape (colour detail) |
| `zoom_rect_frac` | `0.1` | zoom factor of one click, and the size of the zoom rectangle |
| `log_colour` | `1` | `1` for a log colour scale (*bright*), `0` for a linear one (*smooth*) |
| `cmap_name` | `'hot'` | Jet, HSV, Hot, Cool, Spring, Summer, Autumn, Winter, Gray, Bone, Copper, Pink or Lines |
| `computation_mode` | `'gpu'` if a usable GPU is found, else `'cpu'` | `'cpu'` or `'gpu'` |
| `max_search_depth` | `[]` | hard cap on the escape search; empty for the built-in 10⁴, which grows by 10³ per decade of zoom below a width of 10⁻¹⁰ |
| `movie_seconds` | `[]` | a movie's length, at 30 frames per second; empty for 1 s per decade of zoom (at least 2 s) |
| `movie_file` | `''` | where Make Movie saves; empty asks with a save dialog |
| `screenshot_folder` | `'screenshots'` | where the camera button saves PNGs; a relative folder is taken from the current folder |

Each call opens its own window with its own state, so several explorers can run side by side.

## Controls

![The explorer at launch](docs/images/launch.png)

**Exploring** (the default)

- Move the mouse over the frame: a zoom rectangle follows the pointer, and *Position* shows the complex coordinate under it, to the pixel at any depth (a readout too long for its box is cut short, with every digit in its tooltip).
- **Left click** zooms in on the rectangle; **right click** zooms out by the same factor.
- **Colours**: *bright* (log scale) or *smooth* (linear).
- **Resolution**, **Colormap**, **Color Levels** and **Max Depth** change the view in place; a colormap change recolours without recomputing.
- **GPU** switches between CPU and GPU computation. Both give the same frame. It starts ticked whenever a usable GPU is found; launch with `computation_mode = 'cpu'` to start on the CPU.
- The **camera** button (bottom left) saves the frame as shown, at frame resolution and without the controls, as the next `screenshot_NNN.png` in `screenshots/` (made if missing; nothing is ever overwritten) and prints its path.

**Zoom movies**

- Zoom in to where the movie should end, then press the **movie-camera** button (bottom left, highlighted blue while pressed) to show the movie settings; press it again to go back to exploring. While it is pressed, clicks do not zoom.
- The movie starts from the whole set (width 5) and zooms into the current view. *Center* takes the zoom target (it starts at the current view's centre, every digit of it; type as many digits as a deep target needs) and *Seconds* the length, which starts at 1 s per decade of zoom (at least 2 s); clear the box to go back to that.
- **Make Movie** renders the movie, colouring each frame as exploring would, and saves it as `.mp4` (or `.avi` where MPEG-4 is unavailable); its tooltip shows the zoom range. The view on screen is left as it was.

<p>
<img src="docs/images/seahorse.png" alt="Seahorse valley, hot colormap" width="49%">
<img src="docs/images/minibrot.png" alt="Mini-Mandelbrots on the real axis, jet colormap" width="49%">
</p>

*Left: Seahorse Valley at width 2×10⁻³. Right: mini-Mandelbrots on the real axis near −1.7497, width 4×10⁻⁵, jet colormap.*

## Requirements

- **MATLAB R2019b or later** (the `name = value` call syntax shown above needs R2021a; on older releases use `mandelbrot_gui('center', c, 'width', w)`).
- **No toolbox is required**, deep zoom included. An optional one adds speed:

| Toolbox | Adds | Without it |
|---|---|---|
| Parallel Computing Toolbox | GPU computation (`computation_mode = 'gpu'`), and movies rendered on a parallel pool | the GPU box is greyed out and everything runs on the CPU; movie frames render one after another |

Deep zoom uses the Java that ships inside MATLAB, so it does not run under `matlab -nojvm`; where Java's Nashorn script engine is missing (Java 15 or later, which MATLAB does not use by default) its reference orbits are about 40 times slower.

## How it works

Each frame is an escape-time image: every pixel's point *c* is iterated as *z ← z² + c* from *z = 0* until *|z|* exceeds 2. To keep deep zooms fast and well coloured, the explorer first finds the frame's shallowest escape and then iterates only `depth_levels` steps beyond it; pixels still bounded after that are drawn black as interior. Pixels that fall into an exact cycle are retired early, so frames that are mostly interior come back quickly. The CPU and GPU paths produce identical depth maps.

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
