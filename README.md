# Mandelbrot Explorer

[![CI](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/abhranildas/mandelbrot-explorer/actions/workflows/ci.yml)

An interactive Mandelbrot set explorer for MATLAB. Click to zoom, switch colormaps and colour scales on the fly, compute on the CPU or the GPU, and render smooth zoom movies into any point you like.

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
| `center` | `-0.84 + 0.224i` | frame centre on the complex plane |
| `width` | `5` | frame width on the complex plane |
| `resolution` | `[1100 600]` | frame size in pixels, `[width height]` |
| `depth_levels` | `50` | iterations kept past the frame's shallowest escape (colour detail) |
| `zoom_rect_frac` | `0.1` | zoom factor of one click, and the size of the zoom rectangle |
| `log_colour` | `1` | `1` for a log colour scale (*bright*), `0` for a linear one (*smooth*) |
| `cmap_name` | `'hot'` | Jet, HSV, Hot, Cool, Spring, Summer, Autumn, Winter, Gray, Bone, Copper, Pink or Lines |
| `computation_mode` | `'gpu'` if a usable GPU is found, else `'cpu'` | `'cpu'` or `'gpu'` |
| `max_search_depth` | `[]` | hard cap on the escape search; empty for the built-in 10⁴ |
| `movie_seconds` | `[]` | a movie's length, at 30 frames per second; empty for 1 s per decade of zoom (at least 2 s) |
| `movie_file` | `''` | where Make Movie saves; empty asks with a save dialog |
| `screenshot_folder` | `'screenshots'` | where the camera button saves PNGs; a relative folder is taken from the current folder |

Each call opens its own window with its own state, so several explorers can run side by side.

## Controls

![The explorer at launch](docs/images/launch.png)

**Exploring** (the default)

- Move the mouse over the frame: a zoom rectangle follows the pointer, and *Position* shows the complex coordinate under it.
- **Left click** zooms in on the rectangle; **right click** zooms out by the same factor.
- **Colours**: *bright* (log scale) or *smooth* (linear).
- **Resolution**, **Colormap**, **Color Levels** and **Max Depth** change the view in place; a colormap change recolours without recomputing.
- **GPU** switches between CPU and GPU computation. Both give the same frame. It starts ticked whenever a usable GPU is found; launch with `computation_mode = 'cpu'` to start on the CPU.
- The **camera** button (bottom left) saves the frame as shown, at frame resolution and without the controls, as the next `screenshot_NNN.png` in `screenshots/` (made if missing; nothing is ever overwritten) and prints its path.

**Zoom movies**

- Zoom in to where the movie should end, then press the **movie-camera** button (bottom left, highlighted blue while pressed) to show the movie settings; press it again to go back to exploring. While it is pressed, clicks do not zoom.
- The movie starts from the whole set (width 5) and zooms into the current view. *Center* takes the zoom target (it starts at the current view's centre) and *Seconds* the length, which starts at 1 s per decade of zoom (at least 2 s); clear the box to go back to that.
- **Make Movie** renders the movie, colouring each frame as exploring would, and saves it as `.mp4` (or `.avi` where MPEG-4 is unavailable); its tooltip shows the zoom range. The view on screen is left as it was.

<p>
<img src="docs/images/seahorse.png" alt="Seahorse valley, hot colormap" width="49%">
<img src="docs/images/minibrot.png" alt="Mini-Mandelbrots on the real axis, jet colormap" width="49%">
</p>

*Left: Seahorse Valley at width 2×10⁻³. Right: mini-Mandelbrots on the real axis near −1.7497, width 4×10⁻⁵, jet colormap.*

## Requirements

- **MATLAB R2019b or later** (the `name = value` call syntax shown above needs R2021a; on older releases use `mandelbrot_gui('center', c, 'width', w)`).
- **No toolbox is required.** Optional ones add speed or depth:

| Toolbox | Adds | Without it |
|---|---|---|
| Parallel Computing Toolbox | GPU computation (`computation_mode = 'gpu'`), and movies rendered on a parallel pool | the GPU box is greyed out and everything runs on the CPU; movie frames render one after another |
| [Advanpix Multiprecision Computing Toolbox](https://www.advanpix.com/) (commercial) | frames narrower than 10⁻¹¹, computed in multiprecision | below 10⁻¹¹ the explorer warns once and carries on in double precision, so very deep frames turn blocky |

## How it works

Each frame is an escape-time image: every pixel's point *c* is iterated as *z ← z² + c* from *z = 0* until *|z|* exceeds 2. To keep deep zooms fast and well coloured, the explorer first finds the frame's shallowest escape and then iterates only `depth_levels` steps beyond it; pixels still bounded after that are drawn black as interior. Pixels that fall into an exact cycle are retired early, so frames that are mostly interior come back quickly. The CPU and GPU paths produce identical depth maps.

## Development

```matlab
buildtool          % Code Analyzer check, then the unit tests in tests/
buildtool test     % tests only
```

`buildtool` needs R2023b or later. The test suite covers the compute core, the colouring, the movie writer and the GUI controls; GPU tests are skipped when no GPU is available. CI runs both tasks on every push.

## Licence

[MIT](LICENSE) © 2017 Abhranil Das and Alicia Downard. This repository, [abhranildas/mandelbrot-explorer](https://github.com/abhranildas/mandelbrot-explorer), is the project's canonical home; [adownard/Mandelbrot](https://github.com/adownard/Mandelbrot) holds an earlier copy.
