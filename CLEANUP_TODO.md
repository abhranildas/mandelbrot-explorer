# Repo-wide cleanup plan

- ✅ done
- ☑️ provisionally done (every 🔴 item done)
- 🚧 in progress
- ⬜ not started

---

## ❓ Waiting on your input

Work continues around each open decision; whatever it blocks stays open until it's answered. Recommendations are ranked, best first.

### Open decisions

Tick one box per decision (change `[ ]` to `[x]`); add a note after "Other:" if none fits.

- **Q7 — B2.35 revisited: the Q6 cap measured worse than doing nothing.** Over 50 frames × 13 maps the cap raised merged depths from 11049 to 12690 (default hot in log colour too); details in 3.4, "B2.35 — colormap length cap (built, measured, not applied)".
  - [ ] **(recommended)** Leave the code as is and close B2.35 as a limit of 8-bit output — today's length already gives the most distinct colours of any rule tested.
  - [ ] Apply the cap anyway — guarantees distinct rows, but more depths merge and `lines` drops to 7 bands.
  - [ ] Pick, per frame, the length that gives its depths the most distinct colours — never worse than today, but adds a search on every draw.
  - [ ] Other: 

### Answered (2026-11-28)

- **Q1** — stay on Google Drive; don't run git on the other PC while work is in progress.
- **Q3** — keep the classic `mandelbrot_gui`, delete `mandelbrot.m` (unblocks O2.1, O2.2, O2.4, O3.1). Done in O2.1.
- **Q4** — MIT licence, copyright "Abhranil Das and Alicia Downard, 2017" (the "Downer" misspelling in `escape_depth.m` is fixed, O1.3).
- **Q5** — `origin` (abhranildas/mandelbrot-explorer) is canonical; a GitHub Actions workflow may be added for it.
- **Q6** — cap each colormap's length at its number of distinct 8-bit colours (B2.35). Built and measured worse than no change; reopened as Q7.
- **End of pass** — fast-forward `master` to `cleanup`, push `master` to `origin`, delete the `cleanup` branch (origin/master is an ancestor, so no force push; if it has moved, stop and ask).

### Q2 — defaults already taken (overrule any; new defaults are added here as rows)

| Decision | Taken (recommended) | Main alternative |
|---|---|---|
| Scope (section 2) | prototypes, tutorial and vendored files excluded, later deleted (O1.1) | clean them too |
| File renames (3.1.1) | `mandelbrot_gui`, `escape_depth`, `explore_mouse_move`, `pixel_to_complex` | other names |
| Global renames | `mode`→`app_mode`, `D`→`depth_map`, `magrect*`→`zoom_rect*`; other 18 kept | rename more, or none |
| Hard iteration cap (B1.2/B2.3) | `max_search_depth` 1e4; an all-interior 1100x600 frame takes 0.35 s CPU, 0.61 s GPU since S3.4/S3.5 (21 s and 1.39 s before) | lower cap: faster, but deep first escapes go all NaN |
| GUI settings storage (B2.13) | colormap, max depth, zoom, movie time as figure appdata, not globals; since O2.2, properties of the window's `explorer_state` | new globals |
| Colormap menu (B2.13) | author's 13 maps, Hot at launch; gray/copper drop their black first row | fewer maps |
| Resolution menu (B2.14, B2.32) | `[width height]`, `WxH` labels, 1100x600 added and selected; menu 88 px | change launch size |
| Oversized frames (B2.14) | computed full size, shown scaled to the work area, with a warning | clamp the resolution |
| Window layout (B2.27, B2.26) | controls in a 56-px strip below the frame; 145-px centre boxes | controls over the frame |
| Window sizing (B2.33) | laid out from the size asked for, not read back from the window | read back and rescale |
| Colours (B1.4, B2.24, B2.25, B2.31) | interior black; colormap sized from the depth range; near-black rows raised one 8-bit step | rank-spaced colour |
| Mode switching (B2.15, B2.23) | Explore keeps your view; `10^` label hidden in Explore | reset to initial view |
| Movie centre (B2.28) | GO! uses its own centre and never moves the view | move view to movie centre |
| Movie settings (B2.16) | starts at the view's width; defaults 0.5 decades over 2 s (60 frames at 30 fps) | 15 decades over 60 s (1800 frames) |
| Movie writing (B2.29) | one shared writer, blocks of 4 frames per worker; partial file kept on error | delete partial file |
| Movie control labels (B2.34) | `Zoom:` above `10^`, `Seconds:` above the time box; colormap menu narrowed 26 px so the row stays 1097 px | wider row |
| Package layout (O3.1) | closed: keep the flat root layout with `tests/` and `tools/` | `+mandel` package |
| Square pixels (O3.6) | closed: keep `frame_grid`'s spacing (<0.1% non-square) | equal spacing; changes every frame |
| Hand-resizing the window (B2.37) | `'Resize','off'`; size changes go through the resolution menu | re-layout and recompute on resize |
| Launch window size (B2.38) | shown and drawn before the first frame is computed; if it reads another size than asked, given the asked position once | check after the first frame is drawn (no early black window, but the frame is drawn squashed, then stretched) |
| Deep-zoom centre (B3.1) | `center` is `mp` after a click on a frame below 1e-11, and `double` again once a zoom reaches 1e-11 or wider | keep `center` `mp` once deep, or always `double` (loses the digits deep zoom needs) |
| Window state (O2.2) | one `explorer_state` handle object per window, kept as the figure's appdata `'explorer_state'` and passed to `show_frame`, `explore_click` and `explore_mouse_move`; the class is snake_case like the repo's test classes; `pixel_to_complex` deleted, callers use `complex_at_pixel` | a struct in `guidata`, copied back after every change; TitleCase `ExplorerState`; keep `pixel_to_complex(state, pixel)` |
| Movies without MPEG-4 (B3.2) | Motion JPEG AVI, `movie.avi`, with a one-line warning; GO! and the script print the path of the file written, MPEG-4 or not | Uncompressed AVI (lossless, much larger), or print the path only on fallback |
| Launch input names (O2.4) | snake_case, each the `explorer_state` property it sets: `center`, `width`, `resolution`, `depth_levels`, `zoom_rect_frac`, `log_colour`, `cmap_name`, `computation_mode`, `max_search_depth`, `zoom_exponent`, `movie_seconds`; MATLAB matches names in any case, so `Center`, `Width` and `Resolution` also work | TitleCase (`Center`, `DepthLevels`, `ZoomFraction`, `Colormap`, …), MATLAB's own convention for name-value names |
| Movie progress and output (O2.7) | progress after each block of frames (`write_movie`'s optional `progress` function), shown in a `waitbar` whose Cancel stops the movie once the block being rendered is written, the partial file kept; GO! asks where to save with `uiputfile`, offering `movie.mp4` (`.avi` without MPEG-4) in the current folder, cancel = no movie, the extension always the profile's; a `movie_file` launch input skips the dialog (tests, scripts) | progress after every frame through a `parallel.pool.DataQueue` (smoother, but needs the toolbox and arrives out of step with the blocks); no dialog, `movie_file` only; remember the last folder chosen |
| Launch inputs (O2.4) | GO!'s zoom and length are inputs too, the launch mode and frame rate are not; any resolution, one not on the menu added as an entry in size order; one too big for the screen fitted as a menu entry is, with the warning; `'gpu'` without a GPU warns and launches on the CPU; the compute helpers get no `arguments` block | menu resolutions only; an error for `'gpu'` without a GPU; `arguments` blocks on the helpers too |
| GPU and multiprecision (B3.4) | a frame computed in `mp` (below 1e-11 with Advanpix, or an `mp` centre or width passed in) is computed on the CPU in gpu mode, with one warning per session; the GPU checkbox stays ticked | refuse gpu mode below 1e-11 (stops deep zooms on the GPU setting), or turn an `mp` centre above 1e-11 back to `double` for the GPU (drops digits the caller passed) |
| Multiprecision digits (B3.9) | `max(34, ceil(log10(scale / spacing)) + 3)`, `spacing` the smaller pixel spacing, `scale` the largest `abs(c)` in the frame but at least 4; set by `generate_frame` and by `complex_at_pixel` | width only, `ceil(-log10(width / (resolution(1) - 1)))` plus guard digits (the item's suggestion, about 0.6 of a digit less); more or fewer guard digits |
| Deep readouts (B3.11) | fixed point to the pixel while it fits the box (measured by `Extent`); else scientific notation to the same digit, if shorter; else the longest start that fits, ending in `…`, with the full text in the box's tooltip; no tooltip when it fits; Movie mode boxes unchanged | right alignment so the last digits stay in view (hides sign and magnitude); the offset from the view centre in scientific notation; a smaller font or a second line |
| Window's monitor (B3.10) | the resolution menu and the launch fit the window to the work area of the monitor it overlaps most (the nearest if none); each monitor's work area from Java's per-device insets, Java's units scaled by the primary's width ratio (one scale for all monitors, untested on a scaled display); where Java gives none, the monitor less 48 px along its bottom | the whole monitor, taskbar included, where Java gives none (the old fallback); or keep fitting to the primary only |
| Failed or stopped redraw (B2.39) | the frame is computed before any setting is written, so a failure leaves the view, settings, window size and frame as they were; the control that asked is set back to show the state's setting | restore the old values in a `try`/`catch` (does not see Ctrl+C), or leave the control showing the value that did not take |

---

<details open>
<summary><h2 style="display:inline; margin:0; font-size:1.15em">0. Status</h2></summary>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">✅ 0.1 · Stage 1 · Style</h3></summary>

<div style="margin-left:1.5em">

**Description.** Comments, header docs, whitespace, operator and bracket spacing, indentation, reflow, blank-line grouping, renames — file-local identifiers to snake_case, plus function and file names repo-wide in their own tranche — and triaging any commented-out code found in each tranche's files (verdict only, nothing deleted). Checked by `isequal` on a canonical AST fingerprint — no execution needed.

**To-do.**

- [x] **0.1.0.** Tooling: `canon`/`check_stage1`/`assert_rename_bijection`, golden-output harness (entry points in section 1), and the scope sign-off in section 2.
- [x] **0.1.1.** Function and file renames, repo-wide — the map in section 3.1.1, verified over every file.
- [x] **0.1.2.** Compute core: `generate_frame.m`, `escape_depth.m`, `pixel_to_complex.m` (93 lines) — sets in-file naming conventions, including the global-variable vocabulary.
- [x] **0.1.3.** Explore-mode callbacks: `explore_click.m`, `explore_mouse_move.m`, `show_frame.m` (52 lines).
- [x] **0.1.4.** User-facing drivers: `mandelbrot.m`, `mandelbrot_gui.m` (400 lines).

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">✅ 0.2 · Stage 2 · Hygiene</h3></summary>

<div style="margin-left:1.5em">

**Description.** Semicolon insertion, preallocation, `find`→logical indexing, deleting a provably unused assignment. Checked by a whitelisted-pattern diff **plus** a runtime golden-output match. A closed list of four: anything bigger is a Speed item (0.5), not a widening of this stage.

**Status.** Only the compute core has a callable entry point; the GUI and callback tranches are pattern-check-only (section 1).

**To-do.**

- [x] **0.2.0.** Extend the golden harness to cover every tranche that has a callable entry point.
- [x] **0.2.1.** Compute core (same files as 0.1.2). Known candidates: the two `mp.Digits(...)` calls in `generate_frame.m`'s variable-precision block carry no `;` (reachable only with Advanpix installed, B2.4).
- [x] **0.2.2.** Explore-mode callbacks (same files as 0.1.3). Known candidates: missing semicolons at `explore_click.m:10` and `:12`.
- [x] **0.2.3.** User-facing drivers (same files as 0.1.4). Known candidates: `frames_written = frames_written + 1` inside both `parfor` loops prints to the console and is never read (`mandelbrot.m:93`, `mandelbrot_gui.m:347`) — an unused assignment, and also the only reduction variable in either loop.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">🚧 0.3 · Stage 3 · Organize</h3></summary>

<div style="margin-left:1.5em">

**Description.** Signature changes, `arguments` blocks, merging duplicate functions, reordering statements, float/RNG-order changes, renaming a config struct field or a frozen `save`/`load` name, acting on the Stage 1 commented-out-code triage — not behaviour-preserving, done after Stage 1/2, and not Bugs (0.4) or Speed (0.5) even if a fix here happens to speed something up. **Rating:** 🔴 clear win, low risk · 🟠 real cost (design decision or wide call-site surface) · 🟡 marginal, defer — a joint call, not a formula. Id `O<tier>.<n>`, a flat sequence sorted by tier then discovery order, never renumbered. **Agent** in brackets: `-mechanical` = `matlab-cleanup-stage3-mechanical` (fix fully specified), `stage3` = `matlab-cleanup-stage3` (design decision or judgment left).

**To-do.**

- [x] 🔴 **O1.1.** [`-mechanical`] Delete the dead and prototype files excluded from scope in section 2 (or move them to `archive/` if their history should stay visible): `simple_gui/` (the MathWorks GUIDE tutorial from 2002/2003, unrelated to this project); `mandelApp.m` + `.fig` and `mandelbrotApp.m` + `.fig` (broken GUIDE prototypes); `createColormapDropdown.m` (a standalone `surf(peaks)` snippet — fold colormap selection into the main app instead); `mandelbrot_parallel_test.m` (a benchmark copied from a MathWorks blog post — delete, or fix and move to `benchmarks/`). Clear win, and it dissolves B2.17–B2.20 and B3.3 outright.
- [x] 🔴 **O1.2.** [`-mechanical`] Remove the leftover `display(get_color_mode)` debug output at `mandelbrot_gui.m:372`, in `set_color_mode`. It is live code rather than commented-out code, so it is not covered by the Stage 1 triage.
- [x] 🔴 **O1.3.** [`-mechanical`] Add a `LICENSE` file for the project, and settle the two pieces of third-party code still in use. **The third-party code is settled** (work log 3.3): `mat2im.m` (File Exchange, Rob Campbell 2009) is deleted, and the two movie loops in `mandelbrot.m` and `mandelbrot_gui.m` now call the project's own `depth_to_rgb.m`, which uses base MATLAB only, is `isequal` to `mat2im` on all 270 non-constant cases tested, and colours a constant frame with the first colormap row, closing B2.9. `escape_depth.m` no longer carries the MathWorks copyright line or the `PARALLELDEMO_GPU_MANDELBROT` reference; its code is unchanged in behaviour, B1.1's `z = c` start included. The golden reference was not recaptured: replay is identical. **The MIT `LICENSE` file is added too (Q4), and the "Downer" misspelling in `escape_depth.m` is corrected to "Downard".**
- [x] 🔴 **O1.4.** [`-mechanical`] Write a README (currently just `# Mandelbrot`): what the explorer does with a screenshot, how to launch it, the controls (left/right click, modes), the minimum MATLAB release, and required vs optional toolboxes (Parallel Computing, Advanpix `mp`) with what degrades without each. How to launch it: `mandelbrot_gui`, the single entry point since O2.1. The user asked (2026-11-28) for it to be illustrated: two or three screenshots of `mandelbrot_gui` (e.g. launch view, a deep zoom at an interesting location with the controls visible, a different colormap) and a GIF of a zoom into an interesting location rendered with the app's own movie feature (GO!) and converted frame by frame to GIF; images in `docs/images/`, GIF kept to a few MB, zoom kept above width 1e-11 (no Advanpix), intermediate `.mp4` not committed. **Done** (2026-11-28): `README.md` covers what the explorer does, launch with the full name-value table, the controls of both modes, requirements (R2019b+, R2021a for `name = value`, R2023b for `buildtool`), the optional Parallel Computing and Advanpix toolboxes with what degrades without each, how it works, development, and the licence. Images in `docs/images/` (2.5 MB in all): three `getframe` screenshots of the live GUI (launch view, Seahorse Valley at width 2e-3 in Hot, mini-Mandelbrots near −1.7497 at width 4e-5 in Jet) and `zoom.gif`, a 10^5 zoom into −1.749721929952 rendered by GO! itself (its callback, with `movie_file` set, 480×360, 8 s, Jet) and converted in MATLAB (VideoReader → every 2nd frame, 360×270, 128-colour `rgb2ind`, 15 fps, 2.25 MB). The `.mp4` was not committed. A first candidate, zooming 10^8 into Seahorse Valley, was dropped because most of its later frames are interior black (checked: a black pixel does not escape in 10^6 steps, and the frame matches the pre-Stage-5 code exactly). The O2.6 leftover is done with it: `.github/workflows/ci.yml` runs `matlab-actions/run-build` (tasks `check test`, R2024a) on every push and pull request, and the README carries its badge.
- [x] 🔴 **O1.5.** [`-mechanical`] Delete the commented-out blocks whose Stage 1 verdict is *superseded* or *scaffolding*, citing each row of section 3.1.4: T1 (`generate_frame.m`, the `%[X,Y]=meshgrid(...mp...)` line), T2 (`explore_click.m`, `%D=D*depth_levels/...`), T3 and T4 (`mandelbrot.m`, `%global location` and `%zoom_iter`), T6, T8, T9, T10 and T12 (`mandelbrot_gui.m`: the old `% global ...` line, the `DefaultFigureMenu`/`clear variables` lines, the colour-mode popup, the `enter_x`/`enter_y` edit boxes, `%zoom_iter`). Comment-only, so `check_stage1` with an empty map must still pass on every touched file. Leave T5, T7, T11, T13 and T14 for O2.8.
- [x] 🟠 **O2.1.** [`stage3`] Pick one GUI approach and one entry point. Today there are three competing ones and none fully works (section 2). GUIDE is deprecated and slated for removal. Options: port `mandelbrot_gui` to a `uifigure`-based app (App Designer `.mlapp`, or programmatic `uifigure` + `uigridlayout`) with a single entry function; or keep classic `figure`/`uicontrol` in one clean function file. Then delete whichever of `mandelbrot.m` / `mandelbrot_gui.m` loses. A real design decision for the user. **Done** (work log 3.3), per Q3: the classic `figure`/`uicontrol` app `mandelbrot_gui` is the single entry point, and `mandelbrot.m` and its test `tests/test_mandelbrot.m` are deleted with `git rm` (the GUIDE prototypes went in O1.1). Every helper the script called is still called by the GUI or `show_frame`, so no other file became unused. What is lost: launching at another centre, width, resolution or zoom-rectangle fraction by editing the script's top (it opened 500x500 at width 1e-11 near -0.84 + 0.22i), now O2.4's to restore as inputs; a movie rendered with no window, now a section 4 entry; and a movie coloured frame by frame, which the GUI's GO! still lacks (B3.8). References to the script, or to O2.1 itself, were fixed in eleven files' headers and comments; T5 went with the file (O2.8). Tests 151 → 150, golden replay identical.
- [x] 🟠 **O2.2.** [`stage3`] Remove the global state. The main files share 23 distinct `global` names (`center`, `width`, `resolution`, `cmap`, `D`, …; Code Analyzer flags GVMIS / PFGV / TLEV). Stale state leaks between runs — `clear variables` at `mandelbrot.m:49` does **not** clear globals — and two windows at once are impossible. Hold the state in one struct or `handle` class and pass it explicitly. Wide call-site surface; shaped by O2.1. Dissolves B3.1. Note from B2.30: the `clear variables` line is gone, so the script now leaves the caller's variables alone; the globals still keep their values from one run to the next, as before. **Since O2.1** the script is deleted and the shape is settled: the globals are now shared by `mandelbrot_gui`, a classic `figure`/`uicontrol` function file, and the files it calls (`show_frame`, `explore_click`, `explore_mouse_move`, `pixel_to_complex`), so the state struct belongs to that one figure. **Done** (work log 3.3): no `global` is left anywhere. Each window's state is one `explorer_state` handle object (new class file, its properties documented there), made by `mandelbrot_gui` at launch, kept as the figure's application data `'explorer_state'`, shared by the nested callbacks through the GUI's workspace and passed explicitly as the first argument of `show_frame(state, frame)`, `explore_click(state)` and `explore_mouse_move(state)`, which draw in `state.frame_axes` and its figure rather than in `gca`/`gcf`. B2.13's four figure appdata settings are properties of the same object. `pixel_to_complex` is deleted; its two callers and the golden harness call `complex_at_pixel` with the state's centre, width and resolution, and the harness's `pixel_to_complex` entry replays bit-identical. A 24-step scripted session (clicks, moves, both modes, colours, colormaps, settings, resolution, GPU) records the same 33 fields before and after; a new test opens two windows and checks that neither changes the other. Code Analyzer 77 → 38 warnings (all 39 GVMIS gone). B3.1 was already fixed in Stage 4, and no open item dissolved.
- [x] 🟠 **O2.3.** [`stage3`] Separate computation from UI: `generate_frame` becomes a pure function (bounds, size, options) → depth array, and pixel↔complex conversion uses the same grid definition from one shared helper (the clean fix for B1.3). Makes the core unit-testable. **Done** (work log 3.3), output-preserving: the frame grid is now defined once, in `frame_grid.m`, which `generate_frame` builds both its CPU and GPU grids from; pixel → complex has a pure core, `complex_at_pixel.m`, and `pixel_to_complex` is a thin global-reading wrapper around it with its signature unchanged. The inverse still uses its own formula, not the grid, and both headers state exactly how the two differ, so B1.3 is a one-statement fix; B2.22 and B3.1 are untouched. Removing the wrapper waits on O2.2, an options struct for `generate_frame` on O2.4. The wrapper went in O2.2. O2.4 left `generate_frame`'s positional arguments as they are (work log 3.3).
- [x] 🟠 **O2.4.** [`stage3`] Turn the configuration into inputs. Resolution, centre, initial width, depth levels and so on are hard-coded in two places with different values (`mandelbrot.m:54-64`, `mandelbrot_gui.m:76-86`). Use one defaults struct or name-value arguments with an `arguments` block (R2019b+). **Since O2.1** only `mandelbrot_gui`'s block is left. With the script went the one way to start somewhere other than the GUI's launch view (1100x600, width 5, `zoom_rect_frac` 0.1): editing its top, which opened 500x500 at width 1e-11 on `-0.840018751752592 + 0.224304941677260i` with `zoom_rect_frac` 0.2. Name-value inputs to `mandelbrot_gui` for `center`, `initial_width`, `resolution` (any size, not just the menu's) and `zoom_rect_frac` would bring that back. **Since O2.2** the block sets properties of the window's `explorer_state` (`state.resolution = [1100, 600];` and so on) rather than globals, so an input only has to overwrite the matching property before the figure is built. **Done** (work log 3.3): `mandelbrot_gui` takes eleven name-value inputs, checked by an `arguments` block, each named for the `explorer_state` property it sets and defaulting to the value the GUI launched with, so `mandelbrot_gui` alone launches exactly as before (a snapshot of the state, every control and the frame is identical to HEAD's): `center`, `width`, `resolution`, `depth_levels`, `zoom_rect_frac`, `log_colour`, `cmap_name`, `computation_mode`, `max_search_depth`, `zoom_exponent` and `movie_seconds`. Every control starts at its input, the Colours buttons included. Any resolution is taken; one not on the menu becomes an entry of its own, and one too big for the screen is shown scaled down with the menu's warning. `'gpu'` without a usable GPU warns and launches on the CPU. A bad value errors before any window opens. The script's start view is back: `mandelbrot_gui(center = -0.840018751752592 + 0.224304941677260i, width = 1e-11, resolution = [500, 500], zoom_rect_frac = 0.2)`. The compute helpers get no `arguments` block. Tests 145 → 150 (one pending on the new B2.36), golden replay identical.
- [x] 🟠 **O2.5.** [`stage3`] Make toolboxes optional and fail gracefully, so the core explorer runs on base MATLAB: Parallel Computing (`parfor`, `gpuArray`) — check `canUseGPU()` / `license('test','Distrib_Computing_Toolbox')` and fall back to `for` and CPU; Advanpix `mp` — optional, see B2.4; Image Processing (`imrect`, `show_frame.m:9`) — replace with a plain `rectangle` whose `'Position'` is updated on mouse move, or `drawrectangle`; Statistics (`nanmin`, "not recommended", `generate_frame.m:33`, `:58`) — `min(x, [], 'all', 'omitnan')`. **Done** (work log 3.3), for Statistics, Image Processing and Parallel Computing; `mp` stays with B2.4. `nanmin` is now `min(depth_map(:), [], 'omitnan')`, exactly equivalent, since in R2024a `nanmin` is only a wrapper around `min`, which omits NaN by default; the `'all'` form was not used because it returns a differently sized empty on an empty input. The zoom rectangle is a base-MATLAB `rectangle` in `imrect`'s colour, moved by setting `Position`; it loses `imrect`'s white underlay, resize handles and dragging, none of which the app used. `parfor` needs no fallback: without the toolbox it runs serially in the client, as documented, and both drivers' help now says so. `generate_frame` warns (`generate_frame:no_gpu`) and takes the CPU path when asked for `'gpu'` while `canUseGPU()` is false. The static product list for the entry points goes from MATLAB + Image Processing + Statistics + Parallel Computing to MATLAB + Parallel Computing, the latter only because `frame_grid` names `gpuArray.linspace`. Golden replay identical. The GUI's GPU checkbox is still B2.13.
- [x] 🟠 **O2.6.** [`stage3`] Add `matlab.unittest` tests for the compute core: known points (`c = 0` and `c = -1` never escape; `c = 1` escapes after a known count; `c = 0.25 + ε` escapes slowly); a frame entirely inside the set returns within the iteration cap (regression test for B2.3); CPU and GPU give identical depth arrays (skip when `~canUseGPU`); pixel → complex → pixel round-trips at the grid points; `generate_frame` works with `double` when `mp` is unavailable. Then a `buildfile.m` (R2022b+) with a `codeIssues` task and a test task, optionally GitHub Actions via `matlab-actions/run-build`. Best after O2.3. **Done** (work log 3.3), apart from GitHub Actions, which waits on Q5. `tests/` holds five test classes (`test_escape_depth`, `test_generate_frame`, `test_frame_grid`, `test_pixel_coordinates`, `test_depth_to_rgb`) on a shared base class `mandelbrot_test_case`, which puts the repo root on the path and provides `pending_bug`. `buildfile.m` has a `check` task (`CodeIssuesTask` over the root `.m` files and `tests/`, failing on errors only; `tools/` left out) and a `test` task (`TestTask`), both default. 55 tests: 47 pass, 8 are pending on an open bug and are reported as Incomplete (filtered), each marked by a `pending_bug` call as its first statement and listed against its bug in 0.4 (B1.1, B1.2, B1.3, B1.4, B2.3, B2.4). No source file changed; golden replay identical.
- [x] 🟠 **O2.7.** [`stage3`] Movie-mode output handling: it writes `movie.mp4` to the current folder with no prompt, and has no progress indicator (the `waitbar` in `mandelbrot.m` is commented out) — report progress from `parfor` with a `parallel.pool.DataQueue`. Note from B2.29: both movies' frame loops are now in `write_movie`, a `parfor` per block of frames, so a progress report belongs there, or between its blocks, and serves both entry points; the two commented-out progress lines of T5 now sit in `mandelbrot.m` just above its `write_movie` call, with a comment saying where the loop went. Note from B3.2: the file is `movie.avi` where `VideoWriter` has no MPEG-4 profile, and both entry points now print the path of the file they wrote; they still write to the current folder without asking. **Since O2.1** GO! is the only movie: `mandelbrot.m`, its unadvanced `waitbar` and the T5 lines are deleted, so this item is T5's TODO, and a progress report is for GO! alone. **Done** (work log 3.3): `write_movie` takes an optional seventh input, a progress function it calls in the client after each block it writes, `progress(frames_written, n_frames)`, which stops the movie there by returning true, and it returns `frames_written` as a second output. A new helper, `movie_waitbar`, opens a `waitbar` with a Cancel button and makes that function: it fills the bar, says how many frames are written, and asks to stop once Cancel is pressed or the window closed. GO! opens it, closes it with an `onCleanup` whether the movie finishes, stops or fails, and on a stop prints how many frames the file holds, which B2.29 keeps. Progress is per block, not per frame through a `DataQueue`, so that it needs no Parallel Computing Toolbox and is deterministic. GO! now asks where to save with `uiputfile`, offering `movie.mp4` (`movie.avi` without MPEG-4) in the current folder; cancelling it writes nothing, and the extension is always the profile's. A new launch input and `explorer_state` property, `movie_file`, skips the dialog; the tests use it, or a stand-in `uiputfile`. The movie's frames are unchanged: decoded, identical to HEAD's. Tests 150 → 160, golden replay identical.
- [x] 🟠 **O2.8.** [`stage3`] Convert the commented-out blocks whose verdict is *alternative* or *unfinished* (section 3.1.4) rather than leave them as dead code: T5 (progress reporting in the movie loop — folds into O2.7); T7 (the root `DefaultFigureWindowStyle` setting — becomes a note beside B2.12's per-figure fix); T11 (the normalized-units layout block — a resizable-layout note or option); T13 and T14 (the missing callback stubs — dissolved once B2.13 implements those callbacks). Each one either becomes a documented option or a prose note in the header; none is simply deleted. Best done after B2.13 and O2.7, which absorb three of the five. **T13 and T14 done in B2.13** (work log 3.4): the five callbacks now exist, so the empty stubs were deleted and the header documents each callback; T5, T7 and T11 remain. **Note from B2.21** (work log 3.4): `mandelbrot.m` no longer sets the root default `WindowStyle` either, so no live code uses T7's session-wide approach; T7's note can say that both entry points set `WindowStyle` on their own figure, ahead of `Position`. **Note from B2.27** (work log 3.4): the live `mode_group.Units = 'normalized';` line beside T11 is gone, since both button groups are now in pixels from launch, so only `fig` is put in normalized units there; the T11 block itself is untouched. A resizable layout would now also have to keep the control strip below the frame. **T5 dissolved by O2.1** (work log 3.3): its two lines were in `mandelbrot.m`, deleted whole per Q3, and the idea they sketched, progress from the movie loop, is already O2.7's text. T7 and T11 remain, both in `mandelbrot_gui`; T7's note now concerns the one entry point, which sets `WindowStyle` on its own figure. **Note from O2.7** (work log 3.3): T5's idea, progress from the movie loop, is now realised, as a waitbar GO! updates after each block of frames, with a Cancel button, so nothing of T5 is left for this item. **Done** (work log 3.3): T7's line, with the two prose headings it was the last thing under, is replaced by a note in the comment above the `figure` call that an earlier version set `WindowStyle` as a root default and it is now set on the app's own figure, so the session's defaults are untouched; T11's 23 lines are replaced by a note in the header's Layout paragraph that an earlier version scaled the controls with the window in normalized units, why the layout is now fixed pixels sized to the frame, and what a window resized by hand does. No resizable layout was added and none was recorded as a feature: a hand-resized window is documented, not laid out again. Comment-only; `check_stage1` 1, golden replay identical.
- [x] 🟡 **O3.1.** [`stage3`] Organize the layout, e.g. one entry-point file + a `+mandel/` package (compute, colour, coords, movie) + `tests/`. Better decided once O2.1–O2.3 have settled. O2.1 and O2.3 have: the entry point is `mandelbrot_gui.m`, and the compute core is split out. O2.2 has too: the window's state is the class `explorer_state`, which a package layout would move with the GUI files. — **closed, not done (orchestrator default, 2026-11-28):** with one entry point and ~15 root files, plus `tests/` and `tools/` already separate, a `+mandel` package would rename every call site for little gain; listed in Q2.
- [x] 🟡 **O3.2.** [`-mechanical`] `.gitignore` additions: `*.avi` (currently only `movie.avi`), `*.mj2`, `*.mat` caches, `slprj/`, `codegen/`, `*.mex*`, `resources/project/` if a MATLAB Project is added.
- [x] 🟡 **O3.3.** [`stage3`] Remotes: there are both `origin` (abhranildas) and `upstream` (adownard). Decide which is canonical and say so in the README. **Done** (2026-11-28), per Q5: the README names `origin` (abhranildas/mandelbrot-explorer) as the canonical home and `upstream` (adownard/Mandelbrot) as an earlier copy. The `upstream` remote is left configured locally.
- [x] 🟡 **O3.4.** [`-mechanical`] The `mandelbrot_gui` window title is still `'Preliminary Mandelbrot App'` (`fig.Name`), from before step 0.1.1 renamed `preliminaryApp`. Retitle it, e.g. `'Mandelbrot Explorer'`. A string-literal change, so not Stage 1; marginal, and best done with O2.1 once the surviving GUI is known. Found in step 0.1.4. Since O2.1 the survivor is known: `mandelbrot_gui`.
- [x] 🟡 **O3.5.** [`-mechanical`] `mandelbrot_gui.m` assigns 15 `uicontrol` handles it never reads (`checkcode` NASGU at lines 99, 104, 114, 119, 153, 163, 178, 184, 193, 198, 204, 209, 215, 220, 226). Either drop the unused left-hand side so each is a bare `uicontrol(...)` call, or leave them as documentation of what each control is; several are named by the commented-out block T11. Not a Stage 2 deletion, since the right-hand side must still run. Marginal, and best done with O2.1 once the surviving GUI is known. Found in step 0.2.3. Since O2.1 the survivor is known: `mandelbrot_gui`. (The NASGU lines have moved since; re-locate them with `checkcode`.)
- [x] 🟡 **O3.6.** [`stage3`] Make the frame's pixels exactly square. `frame_grid` spaces its columns `width / (resolution(1) - 1)` apart but its rows `height / (resolution(2) - 1)`, with `height = width * resolution(2) / resolution(1)`, so unless the resolution is square a pixel is very slightly taller than wide or wider than tall (a factor of about 1.00076 at 1100 by 600), and the image is stretched by under one pixel across the whole frame. Square pixels would mean redefining the height as `width * (resolution(2) - 1) / (resolution(1) - 1)`, or spacing both directions alike. That changes every frame, so it needs a golden recapture, and it changes the row endpoints and spacing that `test_frame_grid/endpoints_on_frame_edges` and `test_frame_grid/even_spacing` pin; `complex_at_pixel`, the inverse since B1.3, must change with it in the same item. Marginal: the distortion is invisible at the app's resolutions. Found in B1.3, from O2.3's note on it. — **closed, not done (orchestrator default, 2026-11-28):** the distortion is under 0.1% and the fix changes every frame and the golden reference; listed in Q2.
- [x] 🟡 **O3.7.** [`-mechanical`] The Explore case of `set_app_mode` in `mandelbrot_gui` writes the real-part readout, `show_x_center.String = format_coordinate(real(location), ...)`, just before `draw_current_frame`, which overwrites it: `show_frame` in explore mode calls `explore_mouse_move`, which rewrites both readouts from the pointer. So the line has no visible effect. Delete it, or keep it only if a later change stops the redraw from refreshing the readouts. Marginal. Found in B2.15, by running it.
- [x] 🟡 **O3.8.** [`-mechanical`] The `figure` call near the top of `mandelbrot_gui` passes `'Color', 'k'` twice, once before `'Position'` and once after it. The second has no effect beyond the first. Delete one. Marginal. Found in B2.24, from reading.
- [x] 🟡 **O3.9.** [`-mechanical`] `mandelbrot_gui`'s nested callbacks declare `(src, event, handles)` and most read neither `src` nor `event`, while `handles` is never supplied (the GUI's own comment above them says so): Code Analyzer gives 25 INUSD warnings, now 25 of the GUI's 38 and of the repo's 38 since O2.2 cleared the GVMIS ones. Replace each unread argument with `~` and drop `handles`, which no caller passes. A signature change, if only in form, so not Stage 1; marginal. Found in O2.2, from the `checkcode` before/after.
- [x] 🟡 **O3.10.** [`-mechanical`] `test_mandelbrot_gui`'s `start_gui` checks the launched figure's size with an exact `verifyEqual`, while its axes check beside it allows `'AbsTol', 1e-6`. Launched at 64 by 48, `getpixelposition` reads the figure's height as 104 less 5.7e-14 pixels, so the check fails on a layout that is right (seen in O2.7, which then launched its cancel test at 200 by 120 instead). Give the size check the same tolerance. Marginal: the GUI is right, and no test launches that small. Found in O2.7, by running it.
- [ ] 🟡 **O3.11.** [`-mechanical`] Since S3.4, the Mandelbrot step loop is written twice: `escape_depth.m` (the one-point kernel the harness and `test_escape_depth` call) and `generate_frame`'s local `escape_depth_from` (the resumable copy the GPU path runs), and `escape_depth` has no caller outside the harness and the tests. GPU `arrayfun` rejects `nargin`, so one kernel cannot take both call forms; it can call a function in its own file, so one definition is possible: `escape_depth` calling a resumable kernel file, or the harness and tests moved to the resumable form. Low value while `cpu_and_gpu_agree` and the escape-depth tests keep the two in step. Found in S3.4.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">☑️ 0.4 · Stage 4 · Bugs</h3></summary>

<div style="margin-left:1.5em">

**Description.** Bugs found anywhere during Stage 1/2/3, fixed here after Organize so a later organizational change can't clobber or duplicate a fix. **Rating:** 🔴 severity 1, silently wrong results on a path that has actually been run · 🟠 severity 2, reachable but not silent — errors out, hangs, or touches only display · 🟡 severity 3, latent, not reachable with the current config but a hazard for plausible future use. Id `B<severity>.<n>`, a flat sequence sorted by severity then discovery order, never renumbered. For this repo the rendered image *is* the result, so a silently wrong image counts as 🔴 while a readout-only error is 🟠. **(verified)** = reproduced in R2024a by running the code headlessly; the rest come from reading it. File:line references are as found, under the original file names. Step 0.1.1 renamed four of those files without moving any line, so each reference still points at the right line of the renamed file: `preliminaryApp.m` (now `mandelbrot_gui.m`), `pctdemo_processMandelbrotElement.m` (now `escape_depth.m`), `show_magrect_and_location.m` (now `explore_mouse_move.m`), `convert_pixel_to_complex_coords.m` (now `pixel_to_complex.m`). Later Stage 1 tranches do move lines, so re-locate by description from then on.

**Status.** Explore mode works from the one entry point, `mandelbrot_gui` (O2.1), on the CPU or the GPU, GO!'s movie renders, and every GUI control has a working callback that takes effect; the golden harness in section 1 deliberately avoids depending on the app.

**To-do.**

- [x] 🔴 **B1.1.** CPU and GPU give different iteration counts (verified: median difference = 1). The GPU kernel starts at `z = z0` (`pctdemo_processMandelbrotElement.m:16`), the CPU path at `z = 0`. Start the GPU kernel at `z = 0` too. Note for the fix: a plain `z = 0;` in `escape_depth` breaks the GPU path, because GPU `arrayfun` will not let `z` change from real to complex (`parallel:gpu:compiler:FunfunUsage`, seen when O2.6 tried it in a scratch copy, and caught by `test_generate_frame/gpu_returns_gathered_frame`); `z = complex(0, 0);` works. Pending tests: `test_escape_depth/one_escapes_at_step_two`; `test_generate_frame/cpu_and_gpu_agree` (with B1.2, which it also needs). **Fixed** (work log 3.4): `escape_depth` now starts at `z = complex(0, 0)`, so both paths give the same step index for every point; `one_escapes_at_step_two` is enabled; `cpu_and_gpu_agree` stays pending, on B1.2 and B3.6.
- [x] 🔴 **B1.2.** The GPU path ignores adaptive depth on the first frame (verified: the depth cap was exactly 50). Its limit is `min_depth + depth_levels`, and `min_depth` is 0 at that point. Pending test: `test_generate_frame/cpu_and_gpu_agree` (B1.1 is fixed; its log-colour cases also need B3.6). Note for the fix, found in B1.1: the two caps are off by one. The CPU loop stops once `depth` reaches the shallowest escape plus `depth_levels`, so the last step index it records is `min + depth_levels - 1`, while the kernel's cap `max_depth = min_depth + depth_levels` records up to index `min_depth + depth_levels`. With `min_depth` set to the CPU frame's minimum minus 1, the non-log maps were bit-identical on all seven frames tried. **Fixed** (work log 3.4): the GPU path now finds the frame's shallowest escape `m` itself, running the kernel with a cap that doubles until some pixel escapes, and then caps the frame at the CPU path's last step index, `m + depth_levels - 1`; it takes the log on the CPU after `gather`. Over 1200 combinations of frame, `depth_levels`, log colour and `min_depth`, the GPU map is `isequaln` to the CPU map. `min_depth` is now optional and only sets the first cap tried. `cpu_and_gpu_agree` is enabled and passes.
- [x] 🔴 **B1.3.** Pixel → complex mapping is off by about half a pixel. `convert_pixel_to_complex_coords.m:7` uses spacing `width/N` and centre `N/2`, but `linspace(left,right,N)` puts pixel 1 at `left` and pixel N at `right`, so the spacing is `width/(N-1)` and the centre `(N+1)/2`. Every click zooms slightly off target. Cleanest fixed via O2.3's shared grid helper. Since O2.3, the grid is defined once in `frame_grid.m` and the inverse lives in `complex_at_pixel.m` (which `pixel_to_complex` now wraps); both headers state the difference, and the fix is the single `offset` statement in `complex_at_pixel`. One decision comes with it: the grid's row spacing is `height/(resolution(2)-1)` with `height = width*resolution(2)/resolution(1)`, not `width/(resolution(1)-1)`, so its pixels are not quite square unless the resolution is (a factor of about 1.00076 at 1100×600). An exact inverse must use the row spacing for the imaginary part; making the pixels square instead means redefining `frame_grid`, which changes every frame and needs a golden recapture. Pending test: `test_pixel_coordinates/core_inverts_frame_grid` (all three frames; it holds under either choice). The square-pixel choice would also change, deliberately, the row endpoints and spacing that `test_frame_grid/endpoints_on_frame_edges` and `test_frame_grid/even_spacing` pin today. **Fixed** (work log 3.4): `complex_at_pixel` is now the inverse of `frame_grid` as it stands, centre at pixel `(resolution + 1) / 2`, spacing `width / (resolution(1) - 1)` across and the grid's own `height / (resolution(2) - 1)` down; `frame_grid` is unchanged, and the square-pixel option is filed as 🟡 O3.6. At every grid point of 330 frames the two agree to within 6 rounding steps of the coordinates, and the centre pixel of an odd-sized frame returns the centre exactly. Before the fix a click landed up to one pixel right of and below the pixel clicked, half a pixel at the centre, none at the bottom-right corner. The three `core_inverts_frame_grid` cases are enabled and pass, with new tests for the centre pixel and for one-pixel-wide or -tall frames; only `pixel_to_complex` moved in the golden reference, which was recaptured.
- [x] 🔴 **B1.4.** Interior points share a colour with the shallowest escaped points. `generate_frame.m:58` assigns NaN (interior) pixels the minimum depth, so both get colour index 1 (black). Keep NaN and render the interior explicitly (`AlphaData` or a separate mask colour). Pending test: `test_generate_frame/interior_pixels_stay_nan`. **Fixed** (work log 3.4): `generate_frame` no longer fills the interior, so its pixels stay NaN on both paths. The interior is drawn black, and the escapes now use `hot(n)`, which has no black row, in place of black followed by `hot(n - 1)`. `show_frame` sizes its colormap from the distinct escape depths and paints the NaN pixels black with a truecolor overlay image, opaque only on them. `depth_to_rgb` takes an optional interior colour, black by default; on NaN-free input it is bit-identical to before. `explore_click`'s `min_depth` hint uses `'omitnan'`, and `generate_frame` treats an empty `min_depth` as omitted. On 88 maps the escaped pixels are unchanged and every new NaN held the old fill. `interior_pixels_stay_nan` is enabled, with a GPU twin and four new `depth_to_rgb` tests. The golden reference was recaptured: only the six `cpu_frame*` and three `gpu_frame*` entries moved, by exactly the fill.
- [x] 🟠 **B2.1.** `mandelbrot.m` calls `generate_frame` with the wrong arguments (verified). It passes `(width, center, resolution, depth_levels, max_depth, log_colour, computation_mode)`; the signature is `(width, center, resolution, depth_levels, log_colour, computation_mode, min_depth)`. So `computation_mode` receives `1`, neither branch runs, and line 58 fails with `Unrecognized function or variable 'D'`. At `mandelbrot.m:29`, `:45`. **Fixed** (work log 3.4): both calls, the explore draw and the movie loop, now pass `(width, center, resolution, depth_levels, log_colour, computation_mode)` and leave out the optional `min_depth`. The script's `max_depth` stays, documented as unused, for B2.3 to wire in or delete. Explore mode now draws its first frame, `isequaln` to a direct `generate_frame` call, and then stops on B2.5; movie mode stops on B2.4 and B2.8.
- [x] 🟠 **B2.2.** Click-to-zoom crashes in CPU mode (verified). `explore_click.m:21` always passes `min_depth`, which is only assigned inside the `if gpu` block (`explore_click.m:5-14`). Explore mode can't zoom at all. Since B1.2, `generate_frame`'s `min_depth` is optional and only a speed hint for the GPU path, so the fix can leave it out of the call in CPU mode (or compute it in both modes); the frame is the same either way. **Fixed** (work log 3.4): `explore_click` now sets `min_depth = []` before the `if gpu` block, so in CPU mode it passes an empty hint, which `generate_frame` takes as omitted (since B1.4). Run headlessly through `mandelbrot_gui`'s own callback, normal clicks divide the width by 10, alt clicks multiply it by 10, the centre moves to the clicked point and the new frame is drawn, in both modes. The GPU run still needs the first frame stored by hand first, which is B2.10. New test class `test_explore_click`: its four CPU tests fail on HEAD with `Unrecognized function or variable 'min_depth'` and pass now.
- [x] 🟠 **B2.3.** Infinite loop when the whole frame is inside the set (verified: never finishes for a 40×40 frame inside the main cardioid). The loop at `generate_frame.m:33` only stops once at least one pixel has escaped. `max_depth` is defined in `mandelbrot.m` but never passed or used. Add a hard iteration cap. Pending test: `test_generate_frame/frame_inside_set_returns`; its `pending_bug` line must stay first until the fix lands, since the call below it never returns today. Note for the fix, from B1.2: the hard cap already exists, as `max_search_depth = 1e4` at the top of `generate_frame`, and only the GPU path uses it so far. It caps the search for the frame's shallowest escape: a frame with no escape by step index `max_search_depth` comes back all NaN, while a frame whose first escape is found still runs on to `m + depth_levels - 1`, even past the cap. For the two paths to stay identical, the CPU loop should stop the same way: keep its `isnan(...)` branch true only while `depth <= max_search_depth`. A 600-by-400 frame wholly inside the set takes 0.53 s on the GPU with this cap; the CPU will be far slower, so the value may want revisiting here, in that one place. The GPU twin of the pending test, `frame_inside_set_returns_on_gpu`, already passes. **Fixed** (work log 3.4): the CPU loop's no-escape branch now holds only while `depth <= max_search_depth`, so on both paths a frame with no escape by step index 10000 comes back all NaN, while a frame with an escape still runs on to `m + depth_levels - 1` and is bit-identical to before. CPU and GPU agree by `isequaln` on 110 frame combinations with escapes, on 1-by-1 frames whose point escapes at step index 9999, 10000, 10001 and 10002 (the last two all NaN on both), and on wholly interior frames. `mandelbrot.m`'s unused `max_depth` is deleted, so the cap is configured in one place, `generate_frame`, whose signature is unchanged. `frame_inside_set_returns` is enabled and returns in 0.04 s, and `cpu_and_gpu_agree` gains three frames: first escape near step 310, first escape at step 9929, and no escape. A 600-by-400 frame wholly inside the set takes 8.5 s on the CPU, filed as 🟡 S3.5.
- [x] 🟠 **B2.4.** Deep zoom crashes without the Advanpix toolbox (verified: `Unable to resolve the name 'mp.Digits'`). Below a width of 1e-11, `generate_frame.m:3-11` and `convert_pixel_to_complex_coords.m:4-6` call `mp`, the commercial Advanpix Multiprecision toolbox, which isn't installed or documented. Options: detect it with `exist('mp','class')` and fall back to `double` with a pixelation warning; or fall back to `vpa` (Symbolic Math, very slow); long term, perturbation theory (see section 4). Pending test: `test_generate_frame/deep_zoom_without_advanpix`. **Fixed** (work log 3.4), with the first option: a new helper, `use_multiprecision(width)`, is now the one place that decides whether a frame goes to `mp`, and `generate_frame`, `complex_at_pixel` and `pixel_to_complex` each call it in place of their own `log10(width) < -11` test. It returns true below 1e-11 when `which('mp')` finds Advanpix, so that path runs exactly as before; without it, it returns false, so the frame stays `double`, and warns once per session, identifier `use_multiprecision:no_advanpix`, that the image will pixelate. The test is enabled, and `test_pixel_coordinates/deep_zoom_without_advanpix` is new. Movie mode in `mandelbrot.m` now gets past this and stops on B2.8.
- [x] 🟠 **B2.5.** The mouse-move readout errors in `mandelbrot.m` (verified for `uicontrol([])`). `show_magrect_and_location.m:13-14` uses the globals `show_x_center` / `show_y_center`, which only `preliminaryApp` creates; in `mandelbrot.m` they're empty, so it errors on every mouse move. Since B2.1 was fixed, this is also where `mandelbrot.m` stops on launch (verified): `show_frame` calls `explore_mouse_move` once itself, right after drawing the first frame, and `uicontrol([])` fails with `First argument must be a valid parent`, so the mouse callbacks are never installed. **Fixed** (work log 3.4): `explore_mouse_move` now writes each box through a local helper, `show_readout`, which skips a box whose global is empty or whose handle is no longer valid, and writes a live one with `set(box, 'String', value)` in place of `set(uicontrol(box), ...)`, which also gave the box the keyboard focus on every move. The zoom rectangle and `location` are updated as before, with or without boxes. `mandelbrot.m` in explore mode now launches fully, follows the pointer and zooms on click; it also runs after a `mandelbrot_gui` closed earlier in the session, whose deleted box handles failed the same way. The GUI's readout strings are unchanged. New test class `test_explore_mouse_move`: its `none` and `deleted` cases fail on HEAD and all three pass now.
- [x] 🟠 **B2.6.** The colour-mode toggle crashes (verified). `preliminaryApp.m:300` calls `get(hObject,'String')` on the *button group*, which has no `String` property — use `eventdata.NewValue.String`. The comparisons are also wrong: `'Bright'`/`'Smooth'` vs the labels `'bright'`/`'smooth'`. **Fixed** (work log 3.4): `set_color_mode` in `mandelbrot_gui.m` now reads the label from `event.NewValue` and compares it with `'bright'` and `'smooth'`, so bright sets `log_colour` to 1 and smooth to 0. It then redraws the current frame at the current width and centre, as `set_app_mode` does on a switch to Movie, so the change shows at once rather than on the next click. Driven headlessly through the group's `SelectionChangedFcn`, each choice sets `log_colour` and draws a frame `isequaln` to a direct `generate_frame` call in that mode. The buttons are still invisible, stacked outside their group (B2.13). New test class `test_mandelbrot_gui`: it errors on HEAD, fails without the redraw, and passes now.
- [x] 🟠 **B2.7.** GO! (movie) crashes if no centre was typed (verified: `linspace: Inputs must be scalars`). `x_center`/`y_center` start empty (`preliminaryApp.m:271`). Default them to the current centre and validate with `isfinite`. **Fixed** (work log 3.4): switching to Movie now sets `x_center` and `y_center` to the view's centre and shows both in full (`'%.17g'`) in the centre boxes. A value typed and entered is stored only if it is a finite real number. Anything else (text, an empty box, `Inf`, `NaN`, `1+2i`) is refused: the box goes back to the stored value and a warning `mandelbrot_gui:invalid_center` says what was ignored. GO! also takes any part that is still empty or invalid from `center`. Driven headlessly on a 3-frame scratch copy: GO! with nothing typed now writes the movie at the view's centre, and a typed `-0.75` + `0.1` i is used. New test `movie_centre_defaults_to_view_and_refuses_bad_input` in `test_mandelbrot_gui`: 22 of its verifications fail on HEAD, and all pass now.
- [x] 🟠 **B2.8.** The movie in `mandelbrot.m` would also fail on `cmap`, which is only set in `show_frame` — never called in movie mode (`mandelbrot.m:45`) — so `mat2im` receives an empty colormap. Verified once B2.1 was fixed, on a scratch copy with `n_zooms = 1`: `depth_to_rgb` (which replaced `mat2im`) fails with `Index in position 1 is invalid`, since an empty colormap gives indices of 0 and below. With the script's own settings the movie also hits B2.4, first or alongside: `initial_width` is `1e-11` and each frame is narrower, so every frame after the first is below the `mp` threshold, and a 3-frame run failed on `mp.Digits`. Since B2.4 was fixed, the same 3-frame run warns that it is computing in `double` and then fails here, on `depth_to_rgb`, alone (verified). **Fixed** (work log 3.4): the movie loop now colours each frame on its own, as `show_frame` would draw it in explore mode: `depth_to_rgb(frame, hot(n))`, `n` being that frame's number of distinct escape depths, with the interior black. The script no longer declares `cmap` global, since nothing in it reads it. On 3-frame scratch copies, at the script's own centre and at a centre with a large interior, every frame written is `isequal` to `im2frame(depth_to_rgb(frame, hot(n)))` of the frame recomputed directly, with every interior pixel `[0 0 0]` and no escape pixel black; `movie.mp4` holds 3 frames of 500 by 500. Choosing one map per frame rather than one for the movie is explained in the log; the GUI's movie still uses one map, filed as 🟡 B3.8.
- [x] 🟠 **B2.9.** `mat2im` divides by zero on a constant image (verified), `max - min = 0` at `mat2im.m:84`. Dissolved by O1.3. **Closed by O1.3:** `mat2im.m` is deleted, and its replacement `depth_to_rgb` colours a frame with no range (every value equal, or every value NaN) with the first colormap row instead of erroring.
- [x] 🟠 **B2.10.** The GPU zoom logic indexes a stale or empty `D`. `explore_click.m:2` reads `global D`, but nothing stores the first frame there, so the first GPU click indexes an empty array; since B2.6, a colour-mode switch also redraws without storing the frame, so afterwards the stored map is in the other colour mode and the GPU hint undoes or skips the log wrongly, which costs only speed (B1.2), and the fix should store the frame at every draw, this one included; and the sub-window `top_left` / `bottom_right` (`explore_click.m:6-8`) isn't clamped, so clicking near an edge goes out of bounds. Verified in B2.2, by running `mandelbrot_gui` headlessly with `computation_mode` set to `'gpu'` in a fresh session: the first click fails at the `depth_sub` statement with `Index in position 1 exceeds array bounds`. Also, the global survives a relaunch, so a later session's first click indexes the previous session's last frame. `test_explore_click/gpu_click_zooms_and_recentres` stored the first frame itself until this was fixed. **Fixed** (work log 3.4): `show_frame` now stores every frame it draws in `depth_map`, so the map is always the frame on screen, in the colour mode it was drawn in, from the first draw of every launch on; and `explore_click` reads the hint only from a map `resolution` in size, over a window clamped to the frame, and otherwise leaves `min_depth` empty, which `generate_frame` takes as omitted. The CPU path is unchanged. Through the real GUI in GPU mode, clicks at the centre, all four corners and all four edges, after both colour switches and after a relaunch each zoom correctly and draw exactly the frame a direct `generate_frame` call gives, and on HEAD every one of those clicks failed; GPU clicks in `mandelbrot.m`, centre and corners, work too. `test_explore_click` has lost its workaround, its fresh-session GPU test now checks that the first frame is stored, and it has 11 new GPU tests (an earlier session, a map of another size or empty, the eight edge points, a colour switch); all 12 GPU tests fail on HEAD and pass now.
- [x] 🟠 **B2.11.** The coordinate readout shows only about 6 significant digits (verified: `"-3.34004"`), useless at deep zoom. `show_magrect_and_location.m:13-14` and `preliminaryApp.m:248` assign a number to `String`, which formats it with `num2str` defaults. Use `sprintf('%.17g', ...)` or a digit count derived from `width`. **Fixed** (work log 3.4): a new `format_coordinate(value, spacing)` writes every coordinate the GUI shows. Given the pixel spacing, it uses fixed point with the fewest decimals whose last digit steps by less than one pixel, `floor(-log10(spacing)) + 1`, never finer than `eps(value)`. Without a spacing it gives `'%.17g'`. `explore_mouse_move` passes the spacing across and down, from `width` and `resolution`. The Explore case of `set_app_mode`, the movie-centre boxes and `read_center_part` call it too. At width 5 the GUI now shows `"-1.989"`, and at 1e-9 `"-0.8400187519823"`, each within 0.09 of a pixel of `location`, where HEAD showed `"-0.840019"`, 2.7e5 pixels off. Such strings do not fit the 70-pixel boxes, which is filed as B2.26.
- [x] 🟠 **B2.12.** Startup side effects in `preliminaryApp`: `colormap(...)` at `preliminaryApp.m:21` runs before `figure` exists and opens a stray empty figure (verified: 2 figures open) — build the colormap with `hot(n)` instead; and the figure position is ignored when the user's default `WindowStyle` is `'docked'` (verified warning) — set `'WindowStyle','normal'` on the figure (`preliminaryApp.m:28`). **Fixed** (work log 3.4): `cmap = hot(depth_levels)`, so the launch opens one figure, and the app's figure is created with `'WindowStyle', 'normal'` ahead of its `Position`, so under this user's `'docked'` root default it is undocked and 1100 by 600 pixels; the root defaults are not touched. `tests/test_mandelbrot_gui.m` no longer sets the root default, and checks all three. T7 is left for O2.8.
- [x] 🟠 **B2.13.** Dead controls in `preliminaryApp` (verified for the colormap menu): the bright/smooth radio buttons both sit at `[480 10 70 15]` inside a button group only ~164 px wide, so they're invisible (`preliminaryApp.m:56-64`, verified); five callbacks point to functions that don't exist — `set_zoom_level` (L113), `set_movie_time` (L118), `set_color_map` (L138), `enter_color_levels` (L149), `enter_max_depth` (L160), their stubs commented out at L309-343; the GPU checkbox has no callback (L168-172), so `computation_mode` can never change (also check `canUseGPU()` before enabling it). Since B2.3 the only iteration cap is `max_search_depth`, a constant inside `generate_frame`; wiring the max-depth box means making it an optional argument of `generate_frame`, after `min_depth`, so that existing calls keep working. **Fixed** (work log 3.4): the colour buttons sit side by side inside their group, both visible and overlapping nothing. The five callbacks are nested functions that validate the typed entry as B2.7 does, keeping the old value, resetting the box and warning with an id of their own. The colormap menu recolours the escapes of the frame on screen with a new helper, `escape_colormap`, which drops the black first row of gray and copper, so the interior stays the only black; Hot is selected at launch. The colour-levels box sets `depth_levels` and redraws. The max-depth box sets the hard cap, empty meaning the default, which `generate_frame` now takes as an optional eighth argument `max_search_depth` (default 10000, so every older call is unchanged) and which every GUI draw, click and movie frame passes; CPU and GPU agree under it. The zoom-level and movie-time boxes store 15 and 60 s, or a typed positive number, for B2.16. The GPU checkbox sets `computation_mode` and redraws, clears itself with a warning when `canUseGPU()` is false, and is disabled at launch without a usable GPU. The four new settings live on the app's figure as application data, not as globals. The T13 and T14 stubs are deleted. Nine new GUI tests and two `generate_frame` tests; golden replay unchanged.
- [x] 🟠 **B2.14.** Resolution menu (`preliminaryApp.m:120-124`, L317-331): entries are `[height width]` (e.g. `[1080 1920]`) but the code treats `resolution` as `[width height]`; the menu shows `1080x1920` while the real resolution is `[1100 600]`; changing it doesn't resize the axes, recompute `magrect_size`, or redraw. **Fixed** (work log 3.4): the menu's entries are now one `[width height]` matrix, 1920x1080, 1280x720, the launch 1100x600 (added, and selected at launch), 858x480, 480x360 and 352x240, and their `WxH` labels are built from it. Choosing one sets `resolution` and `zoom_rect_size`, refits the figure so that the frame is shown one screen pixel per frame pixel, centred in a figure at least as wide as the 1029-pixel control row, and redraws the same centre and width. A frame the screen's work area cannot hold, 1920x1080 here, is shown scaled down to fit, with a warning. Driven headlessly through its callback, every entry draws the frame `generate_frame` gives at the new resolution, and a click afterwards zooms to `complex_at_pixel`'s point at it. New test `resolution_menu_resizes_and_redraws`.
- [x] 🟠 **B2.15.** Mode switching: switching back to Explore resets the zoom to `initial_width` (`preliminaryApp.m:251`); clicking in Movie mode still zooms, because `show_frame.m:14-16` clears `WindowButtonMotionFcn` but leaves `WindowButtonDownFcn` set. **Fixed** (work log 3.4): the Explore case of `set_app_mode` no longer sets `width = initial_width`, so the switch back redraws the view it left, at the same width and centre, with the zoom rectangle following the pointer and clicks zooming again; the centre is the movie's only if GO! moved it (B2.28). `show_frame`'s movie branch now clears `WindowButtonDownFcn` as well as `WindowButtonMotionFcn`, so a click in Movie mode does nothing, and no zoom rectangle is left on the frame there, since `imagesc` deletes the old one and movie mode draws none. `mandelbrot.m` calls `show_frame` only in Explore mode, so it is unchanged. One new GUI test; golden replay unchanged.
- [x] 🟠 **B2.16.** The movie ignores its own settings: `n_zooms`, `zoom_frac` and the start width are hard-coded (`preliminaryApp.m:273-274`), so the `zoom_level` / `movie_time` boxes have no effect. Note from B2.13: both boxes now have validated callbacks, which store their values as application data on the app's figure, `getappdata(fig, 'zoom_exponent')` (the whole zoom, a power of ten, 15 at launch) and `getappdata(fig, 'movie_seconds')` (60 at launch). At 30 frames per second those defaults give `n_zooms = 1800` and `zoom_frac = 10^(-15/1800)`, the step GO! hard-codes, so wiring them in will turn the 50-frame movie into 1800 frames unless the defaults change too. GO! already reads the figure's `max_search_depth` (B2.13). **Fixed** (work log 3.4): GO! now takes its frame widths from a new helper, `movie_widths(start_width, zoom_exponent, movie_seconds, frame_rate)`: `round(movie_seconds * frame_rate)` frames, the first `start_width` wide and each `10^(-zoom_exponent / (n - 1))` times the one before, so the last is `10^zoom_exponent` times narrower; fewer than 2 frames is an error, `movie_widths:too_few_frames`. GO! passes the view's `width`, the two settings and 30 frames per second, a new constant `movie_frame_rate` that also sets the movie's `FrameRate`. The defaults are now 0.5 and 2 s, 60 frames at about the old movie's zoom speed, shown in the boxes (still black on black, B2.24); the movie-time box also refuses a time under 0.05 s. Through the real GUI, at 0.2 s and 1 decade after one click to width 0.5, GO! wrote 6 frames of 1100 by 600 at 30 frames per second, from exactly `0.5 * 10^(-1/5)^(k-1)`, each matching the frame recomputed directly. New test class `test_movie_widths`, and the GUI box test checks the new defaults and refusals. New: 🟠 B2.29, GO! holds every frame in memory.
- [x] 🟠 **B2.17.** `mandelbrotApp` errors on launch (verified): `handles.mode` doesn't exist (`mandelbrotApp.m:57`); `elseif mode==2` calls the built-in `mode`; undefined variables and wrong `show_frame`/`generate_frame` signatures; radio callbacks change `handles` without `guidata`. Moot if O1.1 deletes the file. — closed: file deleted in O1.1, no code change
- [x] 🟠 **B2.18.** `mandelApp` errors on launch (verified): the property name is misspelled `'Positon'` (`mandelApp.m:6-7`); script code sits before a local function wrongly named `mandelbrotApp`; the `OpeningFcn` holds sine-plot/`ginput` test code; `str2double(get(hObject),'String')` has its parentheses in the wrong place (L110, L131); lowercase dot properties like `.visible` (verified error). Moot if O1.1 deletes the file. — closed: file deleted in O1.1, no code change
- [x] 🟠 **B2.19.** `createColormapDropdown.m` calls `rgbconv`, which doesn't exist (verified). Moot if O1.1 deletes the file. — closed: file deleted in O1.1, no code change
- [x] 🟠 **B2.20.** `mandelbrot_parallel_test.m` calls the GPU kernel with 3 arguments where 4 are required (verified crash), and shadows `xlim`/`ylim`. Moot if O1.1 deletes the file. — closed: file deleted in O1.1, no code change
- [x] 🟠 **B2.21.** `mandelbrot.m:2-3` changes root graphics defaults (`DefaultFigureWindowStyle`, `DefaultFigureMenu`), which affect every figure for the rest of the MATLAB session (verified: the `MenuBar` default becomes `'none'`). Set these on the app's own figure instead. **Fixed** (work log 3.4): the two `set(0, ...)` calls are gone, and the script's `figure` call passes `'WindowStyle', 'normal'` and `'MenuBar', 'none'` ahead of its `Position`, so under this user's `'docked'` root default the figure is undocked, menu-less and 500 by 500 pixels in both modes, and `get(0, 'Default')` is the same after a run as before. New test `tests/test_mandelbrot.m` runs the script and checks all of it. Its `clear variables` is filed separately as B2.30.
- [x] 🟠 **B2.22.** The coordinate readout's imaginary part is computed from the wrong number. `explore_mouse_move.m` passes the whole 2-by-3 `CurrentPoint` matrix to `pixel_to_complex`, which reads `pixel_coords(1)` and `pixel_coords(2)` by linear index: that is `coords(1,1)` (x, right) and `coords(2,1)` (the x of the back point), not `coords(1,2)` (y). So `imag(location)` is derived from x, and the readout and the global `location` are wrong; `explore_click.m` passes `pixel_coords(1,[1,2])` correctly, so zooming is unaffected. Display only, hence 🟠 (and only reachable once B2.5 is fixed, in `mandelbrot.m`). Found in step 0.1.3, from reading. **Fixed** (work log 3.4): `explore_mouse_move` passes `coords(1, 1:2)`, the pointer's x and y, so `location` and the imaginary readout follow the pointer's y. `complex_at_pixel` now refuses any `pixel_coords` without exactly two elements with the error `complex_at_pixel:not_two_elements`, before any conversion, so a whole `CurrentPoint` matrix can no longer be read silently as x twice; every caller already passes two. `test_explore_mouse_move` now checks the imaginary part of `location` too, and `test_pixel_coordinates/only_two_elements_are_taken` pins the refusal.
- [x] 🟠 **B2.23.** Switching back from Movie to Explore in `mandelbrot_gui` leaves the movie controls on screen. The Movie case of `set_app_mode` makes the zoom-level and movie-time edit boxes visible, but the Explore case only hides `go_button` and `set_center_text`, never `zoom_level` or `movie_time`. Display only. Found in step 0.1.4, from reading. **Fixed** (work log 3.4): both cases of `set_app_mode` now go through one nested helper, `set_movie_controls(in_movie)`, which shows or hides the movie-only controls together, the `Set Center:` label, GO!, the `10^` label and the two boxes, swaps `Position:` the other way, and sets the centre boxes' `Style` and `Callback`, to `edit` and the enter callbacks or back to `text` and `''`. The Explore case had also left the enter callbacks on the readouts. The `10^` label, a movie control that labels a hidden box, was visible from launch in Explore; it now starts hidden. Through the real GUI, all 22 controls' `Visible`, `Style`, `Callback` and `String` after Movie and back to Explore equal those at launch, readout text included, where HEAD differed in four. New GUI test `explore_after_movie_restores_the_launch_controls`.
- [x] 🟠 **B2.24.** The zoom-level and movie-time edit boxes in `mandelbrot_gui` are black on black: both set `'BackgroundColor', 'black'` and leave `ForegroundColor` at its default, which is black, so typed text cannot be seen. Display only; their callbacks do not exist anyway (B2.13). Found in step 0.1.4, from reading. Since B2.13 their callbacks exist and the boxes start with `15` and `60` in them, which this item still hides. Since B2.16 they start with `0.5` and `2`, which GO! uses, so hiding them now hides what GO! will do. **Fixed** (work log 3.4): both boxes now keep the default colours, black text on a box the system draws white, like the colour-levels, max-depth and centre boxes. Their text now shows. Measured with the WCAG contrast ratio, every visible control in both modes is at 18.38:1 or more, where HEAD's two boxes were 1:1. No other control had the problem.
- [x] 🟠 **B2.25.** Adjacent escape depths can share a colour on screen while colormap rows go unused. `show_frame` gives the colormap one row per distinct escape depth, but `imagesc` bins the range from the smallest depth to the largest linearly, so the bins only line up with the depths when the distinct values are evenly spaced. With gaps in the integer depths, or with log colour, where the values are never evenly spaced, some rows hold two depths and others none. On the 60-by-40 harness frame at width 3, the 38 distinct depths run from 0 to 48: 7 rows hold two depths each, including depths 0 and 1, and 7 rows are unused. `depth_to_rgb`, which rounds into `n` rows over the same range, has the same mismatch. Display only. Either size the colormap from the range (`max - min + 1` rows for integer depths), or map distinct values to rows directly. Found in B1.4, by running it. **Fixed** (work log 3.4): a new helper, `colour_scale(depth_map)`, sizes the colormap from the range: the escape range over the smallest gap between two distinct escape values, rounded up, plus one, so no two distinct values can share a row. For integer depths that is `max - min + 1`; with log colour it is more rows than depths (190 on the harness frame), which keeps log colour log-spaced, as ranking the depths would not. Its second output, colour limits half a row beyond the range, becomes the axes' `CLim` in `show_frame`, which centres `imagesc`'s bins on the rows `depth_to_rgb` rounds to, so the screen and the movie now agree pixel for pixel; on HEAD they did not (1414 of 2400 harness pixels in linear colour). `show_frame` and `mandelbrot.m`'s movie use it; `depth_to_rgb`'s code is unchanged, so its exact agreement with `mat2im` stands. On 8 frames, log colour off and on, no row is shared by two depths in `depth_to_rgb`, nor on screen wherever 8 bits can tell the rows apart, against up to 16 shared rows on HEAD; the interior is black, and every escape depth has a screen colour of its own. Very long maps lose that in 8-bit output, filed as B2.31. The GUI's movie still uses the view's map (B3.8).
- [x] 🟠 **B2.26.** The coordinate readout overflows its boxes at deep zoom. Since B2.11 the readout carries one decimal more for each tenfold zoom, up to 16 decimals. In `mandelbrot_gui` the two boxes are 70 pixels wide, `[288 10 70 15]` and `[400 10 70 15]`, in the default 8-point font. At width 5 the strings need 35 pixels and fit. At width 1e-9 they have 16 characters, such as `"-0.8400187519823"`, and need 95 and 91 pixels (`Extent`). At the 17-digit cap they need about 120. I could not observe headlessly whether the text is then clipped or wrapped onto a hidden second line. Either way the digits that matter most at that depth are the ones lost. Widening the boxes means re-laying out the bottom row: the `+  i` label sits at 367 to 397, the imaginary box ends at 470, the colour buttons start at 480 (B2.13), and the resolution menu at 560. A smaller font, or a second line, are the alternatives. Display only. Found in B2.11, by running it. Since B2.13 the colour buttons sit inside their group, at 172 to 317 across and 57 to 72 up, so nothing sits between 470 and 540 any more; the real-part box, from 288, still runs under the right edge of the `Colours` group at 330 (B2.27). **Fixed** (work log 3.4): both centre boxes are now 145 pixels wide, `[288 10 145 15]` and `[469 10 145 15]`, with the `+  i` label between them at 436, and every control from the resolution menu rightwards moved 60 pixels right, so the row now reaches 1089 pixels, still inside the launch figure's 1100. They hold 23 characters, 137 pixels: the longest `'%.17g'` text with a two-digit exponent, such as `"-0.00012345678901234567"` and `"-1.2345678901234568e-05"`, and every fixed-point readout down to a frame about 1.1e-17 across. Both strings now show whole in Explore and Movie mode, and no two controls overlap that did not before. Below that width the text can still outgrow the boxes (B3.11).
- [x] 🟠 **B2.27.** Parts of `mandelbrot_gui`'s bottom row are hidden. Three labels are 80 pixels wide, too narrow for their text, so each shows only its first words: `Set Resolution:` shows `Set`, `Set Color Levels:` shows `Set Color` and `Set Max Depth:` shows `Set Max` (seen in a `getframe` capture of the launched GUI, R2024a); `Set Colormap:` fits. Separately, the `Colours` button group spans 166 to 330 across and 1 to 90 up, and four figure-level controls lie inside that area and are drawn over the group: the `10^` label (170 to 190), the zoom-level and movie-time boxes (195 to 265, movie mode), the `Position:` and `Set Center:` labels (280 to 360, 35 to 50 up) and the real-part readout (288 to 358). B2.13 placed the colour buttons in the group's top half, clear of all of them. Display only. Fix with B2.26's re-layout of the row. Found in B2.13, by running it. Note from B2.14: the figure is now at least as wide and tall as the controls reach, measured from the controls themselves, so a narrower row would let narrow frames fill their figure; and at 352x240 the row covers the bottom 90 of the frame's 240 rows. Note from B2.23: the `10^` label is now hidden in Explore mode, at launch too, so in Explore only the `Position:` label and the real-part readout are still drawn over the group. Note from B2.26: the real-part readout now runs from 288 to 432, so it still lies under the group from 288 to 330, by the same 645 square pixels; the imaginary-part box runs from 469 to 613 and the `+  i` label from 436 to 465; and the resolution menu, the colormap menu, the colour-levels and max-depth boxes, their four labels, GO! and the GPU checkbox all moved 60 pixels right, so the row reaches 1089 pixels and a frame narrower than that is centred in a figure 1089 wide, where it was 1029. Nothing else moved, and the labels' widths and the controls over the group are as they were. **Fixed** (work log 3.4): the controls now fill a strip 56 pixels tall below the frame instead of lying over it. The figure is the frame's height plus 56, and as wide as the wider of the frame and the row, which is now 1097 pixels; the axes sit above the strip, one screen pixel per frame pixel, at launch and after every resolution entry. Within the strip each control is 20 pixels tall, from 8 up, and each label 19, the height of its text, from 31 up, above the control it names. Each label, button and box is at least as wide as its text's `Extent`, so `Set Resolution:`, `Set Color Levels:`, `Set Max Depth:` and `10^` show whole. The Explore / Movie and `Colours` groups are 76 by 56 each, in pixels from launch, with their buttons one above the other, and the `10^` label and the two movie boxes now have a place of their own between the `Colours` group and the centre boxes. In both modes, at launch and at 352x240 and 1920x1080, no two visible controls overlap and none covers the frame, where HEAD had 2 overlapping pairs in Explore, 5 in Movie, and 7 to 19 controls over the frame. The `Colours` exemption is gone from `centre_boxes_fit_full_precision`, and a new test, `control_row_is_readable_and_clear_of_the_frame`, checks all of this.

- [x] 🟠 **B2.28.** GO! moves the view's centre without redrawing it. `go_button_callback` in `mandelbrot_gui` writes the global `center` as the movie centre, `complex(x_center, y_center)`, and renders the movie, but the frame on screen stays where it was. So after GO! with a typed centre, `center` is no longer the centre of the frame on screen, and the next redraw moves the view there: a colour change, a box or menu entry in Movie mode, or, since B2.15 kept the view's width, the switch back to Explore, which then shows the movie centre at the width the user had (before B2.15, at `initial_width`). Display only. Decide one of two behaviours: GO! keeps the movie centre in a variable of its own and leaves `center` alone, or it redraws at the movie centre once it has set it. Found in B2.15, from reading. **Fixed** (work log 3.4): GO! keeps the movie centre in a local of its own, `movie_center`, which it passes to every `generate_frame` call in its `parfor` loop, and no longer writes `center`. So after GO! the view's `center` and `width` and the frame on screen are as they were, and the switch back to Explore redraws the same view. B2.7's defaulting and B2.16's start width are unchanged. One new GUI test, which presses GO! for a 2-frame movie in a temporary folder; golden replay unchanged.
- [x] 🟠 **B2.29.** GO! holds the whole movie in memory before it writes any of it. `go_button_callback` in `mandelbrot_gui` fills `frames` in its `parfor` loop and calls `writeVideo` once, after the loop, so every frame's RGB image is in the client's memory at once, as well as in transit from the workers: 1100 × 600 × 3 bytes, about 1.98 MB a frame. Since B2.16 the movie-time box sets the frame count, so this is reachable: 60 s at 30 frames per second, the box's launch value before B2.16, is 1800 frames, about 3.6 GB at 1100x600 and 11.2 GB at 1920x1080, and nothing upper-bounds the box. Not silent: it fails with an out-of-memory error, or slows the machine, after minutes of rendering, and writes nothing. Write the frames in blocks, for example a `parfor` over one block of frames at a time, a few per worker, with `writeVideo` after each block, which keeps the order and bounds the memory; O2.7's progress report would fit the same loop. `mandelbrot.m`'s movie has the same shape, at 50 fixed frames. Found in B2.16, by arithmetic, not run. **Fixed** (work log 3.4): both movies now go through one new helper, `write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size)`, which renders the frames in blocks of `chunk_size` consecutive frames, a `parfor` loop per block, and writes each block with `writeVideo` before rendering the next, so memory holds one block, not the movie. The blocks come from a pure helper, `movie_chunks(n_frames, chunk_size)`, and the default block is 4 frames per pool worker, 40 frames with this machine's 10. The writer is closed by an `onCleanup`, so a failed frame leaves a playable file holding the blocks before it. GO! and `mandelbrot.m` each pass a function handle for frame k, the same `generate_frame` and `depth_to_rgb` call as their loop bodies before. Through the real GUI, a 300-frame movie at 1100x600 decodes to the same 300 frames as HEAD's, and raised the process's peak working set by 367 MB where HEAD's raised it by 1314 MB; a 600-frame movie with the fix raised it by 384 MB. The script's 50-frame movie decodes to the same frames as HEAD's too. GO! took 50.0 s for the 300 frames both ways. New test class `test_write_movie`; golden replay unchanged.
- [x] 🟠 **B2.30.** Running `mandelbrot.m` wipes the caller's workspace. The script's first statement is `clear variables`, and a script runs in its caller's workspace, so typing `mandelbrot` at the prompt deletes every variable in the base workspace, with no warning (verified in a function's workspace by B2.5's runner, whose own variables it cleared). It does not even do what it looks meant for, since it leaves the globals alone (O2.2). Removing the line is not enough: the script's own leftovers from an earlier run then survive into the next, among them the movie's `frames`, which the `parfor` loop fills by index, so a shorter movie after a longer one would keep the longer one's last frames (checked in R2024a: a `parfor (k = 1:3, 0)` loop filling a 5-element leftover by index kept elements 4 and 5). A fix clears or resets only the script's own variables, for example `frames` before the loop, or makes the script a function. Moot if O2.1 deletes the script (Q3). Found in B2.21, from reading. Note from B2.29: the script no longer has a `frames` variable, since its movie is now rendered and written by `write_movie`, whose blocks are built afresh on every call, so the stale-frames case above is gone. Every other variable of the script is assigned whole before it is read, none filled by index, so removing the line would no longer carry that hazard; the item stays open for `clear variables` itself, which still clears the caller's workspace. **Fixed** (work log 3.4): the `clear variables` line is deleted, so the script leaves the caller's variables alone. Every variable the script reads is assigned before it is read on every path, so a second run behaves as the first: from the base workspace, a sentinel variable survived four explore runs and three movie runs (HEAD cleared it on the first), the second explore run left the same figure, image, callbacks and globals as the first, and the movies of 6, 6 and 3 frames decoded to the same frames as each other and as HEAD's. A caller's variable with one of the script's ten global names is still taken over, now with MATLAB's `MATLAB:declareGlobalBeforeUse` warning; the header says so. `test_mandelbrot` now checks that its caller's variable survives, and fails on HEAD's script; golden replay unchanged.
- [x] 🟠 **B2.31.** The shallowest escapes can be drawn pure black, the interior's colour, when the colormap is long. `escape_colormap` looks for a black row in double precision, but the screen and `im2frame` hold 8 bits per channel and round down: `im2frame` turns a red of 0.99/255 into 0. So a first row darker than 1/255 in every channel is drawn `[0 0 0]`. Through `escape_colormap`, the first length at which one of the GUI's 13 maps has such a row is 86 for bone, 256 for gray, 319 for copper and 683 for hot; the other nine have none up to 2000 rows (checked in R2024a). From about 256 rows for most of the maps, and from 683 for hot, neighbouring rows also start to share an 8-bit colour, so distinct depths can look alike again (lines repeats its colours at any length). Before B2.25 the colormap had one row per distinct escape depth, at most `depth_levels`, so this needed a colour-levels setting of 86 or more. Since B2.25, log colour asks for more rows, 195 on the GUI's launch view, so bone reaches it at the default 50 levels, and hot at about 140 levels (verified: on the harness frame at 400 levels, its 96 depth-0 pixels are drawn black, on screen and in the movie). Display only, and at the default it is barely visible: the colour that bone's black replaces is `[0 0 1]` in 8 bits. A fix could make `escape_colormap`'s test the 8-bit one, dropping as many leading rows as are black in 8 bits, or cap the length per map. Found in B2.25, by running it. **Fixed** (work log 3.4): a `getframe` experiment showed that a scaled image's colormap on screen and `im2frame` both give a channel `floor(255 * v)`, while a truecolor image on screen rounds, which the app uses only for its black interior overlay. `escape_colormap` now finds each row with `floor(255 * v) == 0` in every channel and raises it, in proportion, until its brightest channel is exactly 1/255, the darkest colour 8 bits can draw in that row's hue: `[1 0 0]` for hot, `[0 0 1]` for bone, in 8 bits. No other row changes, the length stays `n`, and a map with no such row is returned bit for bit as before, so `hot(n)` below 683 rows, and so the default, is unchanged. `mandelbrot.m`'s movie now takes its map from `escape_colormap('hot', n)` rather than `hot(n)`, as `show_frame` does, so it gets the fix too. For all 13 menu maps and every length from 1 to 2000, no row is drawn black any more, against 1318 lengths for hot, 1745 for gray, 1915 for bone and 1682 for copper on HEAD; every map HEAD left clean is `isequal` to HEAD's; and every channel that brightens row by row on HEAD still does in 8 bits. On the harness frame at 400 and 2000 levels in log colour, hot's 96 black depth-0 pixels are now `[1 0 0]` on screen, in the GUI's movie frame and in `mandelbrot.m`'s, with the interior still all black. Neighbouring rows sharing an 8-bit colour, the other half of this item, is not fixed, and is filed as B2.35.
- [x] 🟠 **B2.32.** The resolution menu is too narrow for its own entries. `mandelbrot_gui`'s `resolution_input` popup is 70 pixels wide, and beside its arrow there is room for about six characters, so the launch entry `1100x600` shows as `1100x6...` (seen in `getframe` captures of the launched GUI, R2024a, in both modes, before and after B2.26). Display only. Found in B2.26, by running it. Note from B2.27: the menu now sits at `[591 8 70 20]`, under its label `Set Resolution:`, which is 88 pixels wide, so the menu can widen to 88 without moving anything; it was left at 70, so it still reads `1100x6...`. **Fixed** (work log 3.4): a `getframe` experiment showed that a menu draws its selected entry whole only when it is at least the entry's text `Extent` plus 19 pixels wide, for every entry tried, so the 70-pixel menu cut even the launch entry, 52 pixels of text, short. The resolution menu is now 88 pixels wide, as wide as its label, which leaves 11 pixels to spare beside `1920x1080`, its widest entry at 58; nothing else moves and the row is still 1097 pixels wide. The colormap menu, 120 pixels for `Summer` at 43, already fitted and is unchanged. `verify_row_layout` in `tests/test_mandelbrot_gui.m` now checks every visible menu: its widest entry's `Extent`, measured with a hidden text control in the menu's font, plus 19, must fit its width.
- [x] 🟠 **B2.33.** Choosing 858x480 straight after launch warns that the frame does not fit the screen, though it does. From the launch 1100x600, `set_resolution` to 858x480 warns `mandelbrot_gui:frame_exceeds_screen`, `shown scaled down to 849x475`, on this 1920x1080 screen, and the axes end up 855.7 by 480 pixels, neither one pixel per pixel nor the size the warning gives. It happened in every one of four runs, two on HEAD and two with B2.26's fix (855.3 by 480 there, in the wider figure); 352x240 next, and then 1100x600 again, are shown one pixel per pixel. `test_mandelbrot_gui/resolution_menu_resizes_and_redraws` takes the entries from 1920x1080 down, and accepts a scaled-down frame whenever the warning comes, so it does not see this. Display only; I did not look into the cause. Found in B2.26, by running it. Note from B2.27: in two runs on HEAD and two with B2.27's fix, in one session with the figure visible, 858x480 straight after launch gave no warning and axes of exactly 858 by 480, in figures of 1089 by 480 and 1097 by 536, so it did not reproduce then. **Fixed** (work log 3.4): it comes with the first figure MATLAB shows in a session, which is why it came every time from a fresh process and never later in one. MATLAB sizes that window with assumed borders, 4 pixels at the sides and bottom, and once the window system has drawn it, it keeps the window's outer edge and reads its inside 8 by 5 pixels smaller for a moment, then gives it back the size asked for. `fit_figure_to_frame` read the size back in that moment, after its `drawnow`, took it for what the window system allowed, scaled the frame to 849x475 and warned; the window then took its asked size, and the axes, left in normalized units, stretched with it, to 855.24 by 479.47. It no longer reads the size back: the axes are placed, in normalized units, from the figure size it asked for. A `drawnow` before it measures the borders lets a window just shown take on its real ones; without it, 1920x1080 as a session's first action asks for a window that runs 4 pixels under the taskbar. In fresh processes, 858x480 straight after launch now gives no warning and axes of exactly 858 by 480 in 5 of 5, where HEAD warned in 6 of 6, and 1920x1080 is shown at 1666 by 937 in a window filling the work area, as on HEAD. A new test, `resolution_entry_survives_a_window_still_settling`, makes that moment with a one-shot `SizeChangedFcn` for every entry, and fails on HEAD with the same 855.24 by 479.47.
- [x] 🟠 **B2.34.** In Movie mode nothing says what the movie-time box is. In `mandelbrot_gui` the zoom-level box follows the label `10^`, but the movie-time box beside it, which holds the movie's length in seconds, `2` at launch, has no label and no tooltip, so neither what it sets nor its unit is shown; the zoom-level box has no tooltip either, and `10^` alone does not say that it sets the movie's zoom. Display only. A label, or tooltips on both boxes, would do; since B2.27 the label tier above the two boxes is empty, from 165 to 256 across and 31 to 49 up, so a label there costs no room. Found in B2.27, by running it. **Fixed** (work log 3.4): in Movie mode the label `Zoom:` now sits above the `10^` label and the zoom-level box, and `Seconds:` above the movie-time box, shown and hidden with the other movie controls. `Seconds:` is wider than the empty tier, so the centre boxes, the `+  i` label and the resolution menu move 26 pixels right, and the colormap menu gives up those 26 pixels, 120 to 94, still wider than its label and its widest entry; the row stays 1097 pixels and the launch figure 1100 by 656. Both boxes have a tooltip saying what they set and in what unit, and the same check of every other control gave tooltips to GO! (where the movie is written), to the centre boxes in Movie mode only, to the colour-levels box and to both colour buttons.
- [ ] 🟠 **B2.35.** Two distinct escape depths can share a colour on screen and in the movie when the colormap is longer than its map can tell apart in 8 bits. `colour_scale` gives each distinct depth a row of its own, and in log colour asks for many more rows than there are depths (1095 on the first harness frame at 400 levels), but a map has only so many distinct 8-bit colours (through `escape_colormap` at 5000 rows: gray 255, copper 541, pink 578, bone 600, hot 765, jet 1027), so rows close together floor to the same colour, and the two deepest, closest depths, a row apart, can merge. Verified with B2.31's fix, R2024a: on that frame, gray, bone and copper show 51 colours for 52 depths, and gray at 2000 levels in linear colour, 680 rows, shows 29 colours for 54 depths; hot shows 52 for 52 there, and 54 for 54 at 2000 levels in either colour mode. Display only, and only at non-default maps and colour-level settings well above the default 50. A fix needs a choice that B2.25 deliberately did not make: cap the map's length at what its 8 bits can show and accept that close depths merge, or space the rows by rank rather than by value, which would undo what log colour draws. Found in B2.31, by running it. **Not fixed; Q6's choice needs a second look** (work log 3.4): the cap was built and measured, and on balance it makes this item worse. With it, every row is its own 8-bit colour, but close depths merge into rows. Over 50 test frames and the 13 menu maps, more depths share a colour with the cap than without it: 116 frame-and-map pairs get worse, 64 better and 75 stay the same, and 11049 merged depths become 12690. Bone, copper and pink about double. Hot at 400 levels in log colour goes from 52 colours for 52 depths to 51. Lines drops to 7 rows. Two other readings of "its number of distinct 8-bit colours" are also worse than leaving it as it is. The implementation is kept as a patch, not committed.
- [x] 🟠 **B2.36.** Once the window has been drawn, the Colours group's `bright` button reaches 1 pixel above the group's inner area. In `mandelbrot_gui` the `uibuttongroup` titled `Colours` is at `[83 1 76 56]`, figure pixels. Before the window is first drawn its `InnerPosition` reads `[85 3 72 43]`, and after a `drawnow` on the visible window `[85 3 72 39]`, while `bright` sits at `[4 22 66 19]` inside it, so its top edge is 1 pixel above the inner area's; `smooth` and both Explore / Movie buttons stay inside. The GUI tests that check this, `colour_buttons_sit_inside_their_group` and `verify_frame_fits_figure`, only ever measure a window that has not been drawn, which is why B2.13's and B2.27's checks pass. Display only, and 1 pixel, under the group's title. The two buttons leave the drawn inner area 1 pixel to spare, so a fix needs shorter buttons or a taller group, which B2.27's 56-pixel row constrains. Found in O2.4, whose test of an oversized launch frame is the first to measure a drawn window. The test `colour_buttons_stay_inside_their_group_once_drawn` is pending on it, and `launch_resolution_bigger_than_the_screen_is_fitted` passes `check_buttons` false to `verify_frame_fits_figure`; the fix removes both. **Fixed** (work log 3.4): both groups' buttons now sit 1 and 21 pixels up from the inner corner, not 2 and 22, so the two 19-pixel buttons, 1 apart, fill exactly the drawn 39-pixel inner area; the Explore / Movie buttons moved with them so the two rows still line up. Measured drawn at the default, 352x240 and 1920x1080 launches, every button is inside its group; the pending test runs and passes, and the oversized-launch test checks the buttons again.
- [x] 🟠 **B2.37.** A hand-resized window is not laid out again (found in O2.8, by reading): the control row keeps its pixel size at the bottom left, while the axes (normalized units) stretch with the window, so the frame loses its aspect ratio, is not recomputed at the new size, and a shorter window slides the frame's lower edge under the controls. Default fix (Q2): make the window non-resizable by hand (`'Resize', 'off'`), since the resolution menu is the supported way to change the size; the alternative is a `SizeChangedFcn` that re-lays the window out and recomputes the frame. **Fixed** (work log 3.4): the figure is made with `'Resize', 'off'`, and the header's Layout paragraph says why and that the resolution menu sets the size. Programmatic resizing is unaffected: in fresh processes, every resolution entry tried and an oversized launch give the same window, outer edge, axes and warnings with Resize off as before. `start_gui` checks Resize at every launch, and a new test resizes a drawn window from the menu.
- [x] 🟠 **B2.38.** The session's first launch window can stay smaller than asked, so its frame is not shown one pixel per pixel. Launching `mandelbrot_gui` in a fresh process with its window left visible, the figure read 1092 by 651 pixels in place of 1100 by 656 in 3 of 8 launches at `b7d6fe6` (before B2.37), the axes, in normalized units, 1092 by 595.43 in place of 1100 by 600, and still did 15 seconds later; with B2.37's `'Resize', 'off'`, 1090 by 649 and 1090 by 593.6, in 3 of 8. The other launches gave exactly 1100 by 656. Choosing a resolution entry then lays the window out exactly, since `fit_figure_to_frame` sets the size from what it asks for (B2.33). It looks like B2.33's first-window moment, MATLAB's assumed borders, except that at launch the window is never given back the size asked for, which B2.33's entry assumed it was. Display only: the frame squashed by under 1%. The GUI tests do not see it; `start_gui` reads the figure straight after the launch returns. A fix might lay the launch window out as `fit_figure_to_frame` does, once it is shown and after a `drawnow`. Found in B2.37, by running it. **Fixed** (work log 3.4): B2.33's moment comes with every first window, at launch too: once drawn, it keeps the outer edge MATLAB sized from assumed borders, 3 pixels at the sides and bottom and 29 at the top with Resize off, and reads 10 by 7 pixels smaller. MATLAB then usually gives it back the size asked for, but in some launches never does, and that is this item. The launch now records the window's pixel position before showing it, shows it, calls `drawnow`, and, if the size it reads is not the one asked for, sets the position asked for once more; an oversized launch is refitted by `fit_figure_to_frame` as before. Nothing is read back to lay anything out. In fresh processes HEAD left the launch window 1090 by 649 in 3 of 10 launches; with the fix 22 of 22 were exactly 1100 by 656 with axes of 1100 by 600, 10 of them with a logging `SizeChangedFcn` that saw the window read 1090 by 649 and then be given its size back every time. A new test, `launch_window_drawn_smaller_gets_its_size_back`, makes the window read smaller as it is shown and fails on HEAD with the same 1090 by 649.
- [x] 🟠 **B2.39.** A redraw that fails or is interrupted after its settings are written leaves the window's state ahead of the frame on screen. `explore_click` writes `state.center` and `state.width` before calling `generate_frame`, and the colours, colour-levels, max-depth, GPU and resolution controls write theirs before `draw_current_frame`, so Ctrl+C during a long compute, or an error in it, keeps the new settings with the old frame. Verified with a stand-in `generate_frame` that errors, first on the path: after one click the centre had moved from `-0.840 + 0.224i` to `-1.839 + 0.500i` and the width from 5 to 0.5, the frame on screen unchanged. The readout, the next click and GO!'s default centre then read a view that is not the one shown, so the click zooms on a point other than the one under the pointer, and the colormap menu, and since S3.6 a switch of mode, redraw the old frame as if it were the view's (before S3.6 a switch of mode recomputed, and so happened to bring the two back in line). Reachable; navigation and display only. Fix: compute into locals and write the settings only once the frame is drawn, or put them back on error. Found in S3.6. **Fixed** (work log 3.4): every path that recomputes the frame now computes it first, with the new values, and writes them to the state only once it has it, just before `show_frame` draws it: `explore_click` computes into locals; in `mandelbrot_gui` the Colours buttons, the colour-levels and max-depth boxes and the GPU checkbox go through a new nested `draw_with_setting`, and the resolution menu does the same by hand, refitting the window only after the compute. A compute that fails or is stopped with Ctrl+C so leaves the view, every setting, the window's size, `depth_map` and the frame on screen as they were, and an `onCleanup` puts the control that asked for the change back on the state's setting. Ctrl+C is not caught by `try`/`catch`, which is why the order, and not a restore, does the work. Two new test methods (four tests), run with a stand-in `generate_frame` that errors, fail on HEAD at all 13 of their checks and pass with the fix; behaviour on success unchanged (189 tests pass unchanged, golden replay identical).
- [x] 🟡 **B3.1.** `convert_pixel_to_complex_coords.m:5` overwrites the global `center` with an `mp` value as a hidden side effect, so `center` stays `mp` even after zooming back out past 1e-11. Latent: unreachable while `mp` isn't installed, since `pixel_to_complex` then leaves `center` `double` (B2.4's fallback). Dissolved by O2.2. **Fixed** (work log 3.4), without touching the globals: `pixel_to_complex` no longer writes any global, and its result is still `mp` below 1e-11, since `complex_at_pixel` converts a copy of its own. A second route kept `center` `mp`: `explore_click` stores the click's `mp` result, and nothing turned it back. `explore_click` now keeps that `mp` centre, with every digit, while the new width is below 1e-11, and turns it back to `double` once a zoom takes the width to 1e-11 or wider; a centre from a wider frame stays `double` on the way in, since `mp` would add no digits to it. With a stand-in `mp` on the path, clicks from 3e-11 to 3e-12, 3e-13, 3e-12, 3e-11 and 3e-10 leave `center` `double`, `mp`, `mp`, `double`, `double`, where HEAD left it `mp` from the first click on, through the mouse-move readout that `show_frame` runs after every draw. Without Advanpix nothing changes. Two new tests, both failing on HEAD; golden replay unchanged.
- [x] 🟡 **B3.2.** `VideoWriter('…','MPEG-4')` is not available on Linux. Fall back to `'Motion JPEG AVI'` when the profile isn't available. **Fixed** (work log 3.4): a new helper, `movie_profile`, returns `'MPEG-4'` when `VideoWriter.getProfiles()` lists it and otherwise `'Motion JPEG AVI'`, with the one-line warning `movie_profile:no_mpeg4`. `write_movie` opens its writer with that profile, or with one its caller names in a new optional sixth argument, and now returns the full path of the file it wrote, since VideoWriter adds the profile's extension: `movie.mp4`, or `movie.avi` without MPEG-4. GO! and `mandelbrot.m` print that path after every movie, and GO!'s tooltip and both files' help name `movie.avi`. Where MPEG-4 exists the movies are unchanged: GO!'s and the script's decode to the same frames as HEAD's, and their `mdat` boxes are byte-identical. With a stand-in `movie_profile` that sees no MPEG-4, both write a playable `movie.avi` of the right frames, warn once and print its path. The movie tests no longer skip without MPEG-4: `test_write_movie`'s three movie tests run with the chosen profile and with Motion JPEG AVI, and GO!'s test with either.
- [x] 🟡 **B3.3.** HTML strings in `uicontrol` popups (`createColormapDropdown.m`) rely on Java rendering, which the web-based figures of R2025a+ don't support. Moot if O1.1 deletes the file. — closed: file deleted in O1.1, no code change
- [x] 🟡 **B3.4.** The GPU path cannot take a multiprecision frame. Below a width of 1e-11, `generate_frame` converts `center` and `width` to `mp` before choosing a path, so with `computation_mode = 'gpu'` the frame bounds reach `gpuArray.linspace` (and the `escape_depth` kernel) as `mp` values, which `gpuArray` does not support. Latent: unreachable while `mp` isn't installed, since the frame then stays `double` (B2.4's fallback). Fall back to the CPU path for `mp` frames, or refuse GPU below the threshold. Found in step 0.1.2, from reading. **Fixed** (work log 3.4): in gpu mode, `generate_frame` now takes the CPU path for any frame computed in `mp`, one below 1e-11 with Advanpix installed or one whose `center` or `width` the caller passes as `mp`, and warns once per session, identifier `generate_frame:gpu_multiprecision`. `gpuArray.linspace` refuses any class but `double` and `single` (checked on a stand-in class not derived from `double`). With a stand-in `mp`, HEAD ran the GPU path in both `mp` cases and the fix runs the CPU path, with the same map; a `double` frame stays on the GPU. One new test, failing on HEAD; golden replay unchanged.
- [x] 🟡 **B3.5.** The movie loop in `mandelbrot_gui`'s `go_button_callback` calls `generate_frame` with six arguments, leaving out `min_depth`, so on the GPU path every frame would fail with an undefined `min_depth`. Even with it passed as 0, the deeper frames come back all NaN (B1.2), which `depth_to_rgb` now draws as solid black. Latent: `computation_mode` is hard-coded to `'cpu'` and the GPU checkbox has no callback (B2.13). Pass a `min_depth`, or let the GPU path take the CPU path's adaptive cap. Found in O1.3, from reading. **Closed by B1.2:** the GPU path now takes the CPU path's adaptive cap, and `min_depth` is optional (default 0), so the six-argument GPU calls in `mandelbrot_gui` (the movie loop and the three explore-mode draws) run and give the CPU path's frame; a six-argument GPU call was checked to return a full map with no NaN.
- [x] 🟡 **B3.6.** `test_generate_frame/cpu_and_gpu_agree` compares log-colour maps with exact equality, but `log` on a `gpuArray` differs from the CPU's `log` by up to 1 ulp on the same integers (verified: with identical depths, 582 of 2400 pixels differed by 4.4e-16 on the full-set frame, 1–2 pixels on others). So the test will fail its log-colour cases even after B1.2 is fixed, though the depth maps agree exactly. Latent: the test is pending. Compare the log-colour maps with a tolerance of a few `eps`, or compare `round(exp(map) - 1)`. Found in B1.1, by running it. **Closed by B1.2, no test change:** the GPU path now runs the kernel without log colour, since it needs the raw depths to cap the frame, and takes `log(depth_map + 1)` on the CPU after `gather`, the same statement on the same integers as the CPU path. No GPU `log` is involved any more, so the exact comparison is right, and `cpu_and_gpu_agree` passes with it.
- [x] 🟡 **B3.7.** A frame one pixel wide or tall is drawn off centre. `frame_grid` builds its columns with `linspace(left, right, resolution(1))` and its rows with `linspace(top, bottom, resolution(2))`, and `linspace` returns its end point when asked for one point, so a single column sits on the frame's right edge, `real(center) + width / 2`, and a single row on its bottom edge, not at the centre. Since B1.3, `complex_at_pixel` follows the grid exactly here, mapping every position in that direction to that edge point (pinned by `test_pixel_coordinates/thin_frame_maps_to_its_grid`), so the fix must change both files and that test together. Latent: no configured or menu resolution has a 1 in it. Found in B1.3, from reading `linspace`. **Fixed** (work log 3.4): `frame_grid` sets both bounds of a one-pixel direction to the centre's part before calling `linspace`, so a single column is exactly `real(center)` and a single row `imag(center)`, on the CPU and the GPU alike, and `complex_at_pixel` maps that direction to the centre with an offset of 0. Every frame with no 1 in its resolution is unchanged. Two new tests over four thin frames, the CPU one failing on HEAD, and an added check in `thin_frame_maps_to_its_grid`, failing on HEAD; golden replay unchanged.
- [x] 🟡 **B3.8.** `mandelbrot_gui`'s movie colours every frame with the global `cmap`, the map `show_frame` installed for the frame that was on screen when Movie was chosen (the Movie case of `set_app_mode` redraws it), not with a map sized from each movie frame, as explore mode and, since B2.8, `mandelbrot.m`'s movie do. `depth_to_rgb` still stretches each frame over its own range, so the only difference is the number of rows, and the two agree whenever the view frame and the movie frame have the same number of distinct escape depths. Latent: at the app's 1100 by 600, the view frame had all 50 (`depth_levels`) at every width tried from 5 down to 5e-4, and so did every frame of B2.8's runs at 500 by 500; a smaller frame can have fewer (the 60-by-40 harness frame at width 3 has 38), and would then be coloured with the view's row count. Fix: colour each movie frame as `mandelbrot.m` now does. That would put the expression `hot(max(numel(unique(frame(~isnan(frame)))), 1))` in three places (`show_frame` and both movie loops), which argues for one small helper. Found in B2.8, by reading and running it. Since B2.25 that helper exists: the length is `colour_scale(frame)`, which `show_frame` and `mandelbrot.m` use, so the fix is `depth_to_rgb(frame, escape_colormap(cmap_name, colour_scale(frame)))` per frame. In log colour the length now depends on the frame's shallowest escape (195 rows at the launch view, falling towards `depth_levels` as the zoom deepens), so the view's map and a movie frame's differ in length more often than before. A longer map still gives each depth a row of its own but colours the frame a little differently from explore mode; a shorter one can merge depths. **Note from O2.2:** the global `cmap` is now the window's `explorer_state` property `cmap`, still written by `show_frame` and read by GO!; nothing else about this item changed. **Note from O2.1:** `mandelbrot.m` is deleted, so GO! is the only movie and this item stands for it alone; the per-frame form the script used, `depth_to_rgb(frame, escape_colormap('hot', colour_scale(frame)))`, is the model for the fix, and the expression would now sit in two places, `show_frame` and GO!'s `render_frame`. **Fixed** (work log 3.4): GO!'s renderer now takes `cmap_name` and colours each frame with `depth_to_rgb(frame, escape_colormap(cmap_name, colour_scale(frame)))`, through two anonymous functions that hold only plain values for the `parfor` workers. With a lossless stand-in profile, a three-frame movie at 60 by 40 whose frames need 50 rows against the view's 49 (160, 94 and 80 against 190 in log colour) differed from `show_frame`'s screen in 155 to 1781 of 2400 pixels per frame on HEAD and in none with the fix. One new test, failing on HEAD; `go_leaves_the_view_alone` now colours its expected frames the same way; golden replay unchanged.
- [x] 🟡 **B3.9.** `generate_frame`'s multiprecision is too coarse for the pixels below a width of about 1e-31. It sets `mp.Digits(34)` above 1e-33 and `mp.Digits(ceil(abs(log10(width))) + 3)` below. But neighbouring pixel centres at 1100 columns are `width / 1099` apart, and telling them apart near `|c|` of 1 takes about `-log10(width) + 3` significant digits, before allowing for rounding in the iteration. So from about 1e-31 down the frame is one or two digits short: 35 or 36 needed against 34 just above 1e-33, and one more than the formula gives below it. Neighbouring pixels can then share a value, and the image pixelates. Latent: unreachable while `mp` isn't installed. Size `Digits` from the pixel spacing, `ceil(-log10(width / (resolution(1) - 1)))` plus a few guard digits, and keep 34 as a floor. Found in B2.11, by reading. **Fixed** (work log 3.4): a new function, `multiprecision_digits(center, width, resolution)`, gives `max(34, ceil(log10(scale / spacing)) + 3)`, `spacing` the smaller pixel spacing and `scale` the largest `abs(c)` in the frame but at least 4, the size `z^2 + c` is rounded at, so one rounding unit is a thousandth of a pixel. Both `generate_frame` and `complex_at_pixel` now set `mp.Digits` from it, the second from the frame it is given. Counted in exact decimal arithmetic at 1100 by 600, the old rule merged neighbouring columns at the iteration's rounding unit from 1e-30 down, only 101 of the 1100 distinct from 1e-31, and the new one keeps all 1100 and 600 rows at every width tried; it passes 34 below about 4.4e-28. Five new tests, two failing on HEAD; golden replay unchanged.
- [x] 🟡 **B3.10.** `mandelbrot_gui`'s resolution menu fits the window to the primary screen only. `screen_work_area` takes Java's maximum window bounds, which describe the primary screen, and cuts them to `groot`'s `ScreenSize`, also the primary screen. So a window on a second monitor is moved onto the primary one, and sized for it, when an entry is chosen. Also, at a display scale above 100% I could not check that Java's bounds are in the same units as MATLAB's figure pixels, since this screen is at 96 dpi. If they are not, the cut to `ScreenSize` makes the work area the whole screen, taskbar included, and the bottom of a full-height window, where the controls are, could sit behind the taskbar. Latent on this single screen at 96 dpi. Use the `groot` `MonitorPositions` row that holds the window, and check the scaled case on a scaled display. Found in B2.14, from reading. **Fixed** (work log 3.4): two new functions replace the primary-only rule. `screen_monitors` gives each `MonitorPositions` row a work area from its Java device's bounds less its insets, and `screen_work_area(window)` picks the monitor the window overlaps most (the nearest if none, the primary for none given); the resolution menu and the launch pass the figure's outer position. Where Java gives no work area, a monitor less 48 pixels along its bottom. On this one 96-dpi screen every resolution entry places the window exactly as HEAD did; with a stand-in second monitor the window is fitted to it and stays there, where HEAD moved it to the primary. Seven new tests, the GUI one failing on HEAD; golden replay unchanged. The scaled-display case is still untested: Java's units are taken to differ from MATLAB's by one scale for all monitors, the primary's.
- [x] 🟡 **B3.11.** The centre readouts can still outgrow their boxes below a width of about 1e-17. Since B2.26 the boxes hold 23 characters, 137 pixels in the default font. That is every `'%.17g'` text with a two-digit exponent, which the Movie mode boxes show, and every fixed-point readout with up to 20 decimals, which `format_coordinate` writes for a pixel spacing above 1e-20, a frame more than about 1.1e-17 across (6e-18 for the imaginary part, over 600 rows). Below that, a coordinate within about 1e-4 of zero gets one more decimal for each tenfold zoom, and a typed movie centre under 1e-99 gets a three-digit exponent, 24 characters. Without Advanpix such frames are far past the pixelation width of 1e-11, so the frame itself shows nothing worth reading. With it, `format_coordinate`'s `mp` path follows the spacing alone, so the text grows by a digit for each tenfold zoom with no cap. Latent: the `mp` path is unreachable while Advanpix is not installed. A tooltip with the full text, or right alignment so that the last digits stay in view, are options. Found in B2.26, by reading `format_coordinate`. **Fixed** (work log 3.4): `explore_mouse_move` keeps B2.11's fixed point to the pixel wherever it fits, measured by the box's `Extent`; a text that does not fit is written in scientific notation with the same last digit if that is shorter (`format_coordinate`'s new optional `notation` input), and one that still does not, in practice only on the `mp` path, shows its longest start that fits, ending in an ellipsis, with the full text in the box's tooltip; a readout that fits has no tooltip. In the GUI at 1e-25, near a zero real part, HEAD wrote a 181-pixel text into the 145-pixel box and the fix writes `2.9999697e-21`, 77 pixels; with a stand-in `mp` at 1e-30, a 35-character text that would take 209 pixels is cut to 142 pixels, the tooltip holding it whole. The Movie mode boxes need nothing: any `'%.17g'` text, three-digit exponent included, takes at most 141 pixels. Five new tests, all failing on HEAD; golden replay unchanged.
- [ ] 🟡 **B3.12.** The CPU path tests escape with MATLAB's `abs` and the GPU kernel with the GPU's, and the two round differently for a value within an ulp of `|z| = 2`: of 2 million such values, 1091 (0.05%) pass one test and fail the other (S2.1's measurement, 3.5). A pixel whose value lands there at some step would get a different depth on the two paths, against B1.2's rule that they return the same map. Latent: no frame tried has one (`cpu_and_gpu_agree`, B1.2's 1200 and B2.3's 110 combinations, and Stage 5's 68 + 1120 comparisons all agree), since a value that close to the circle is rare. An exact predicate computed the same way on both, e.g. `real(z)^2 + imag(z)^2 > 4` decided exactly (error-free products) where the rounded sum falls within a few ulps of 4, would close it, at the cost of changing a few boundary pixels against today's CPU map. Found in S2.1.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">🚧 0.5 · Stage 5 · Speed</h3></summary>

<div style="margin-left:1.5em">

**Description.** Optimization candidates found during the survey (section 2) or anywhere in Stage 1–4, never made at the time — done last, once the code is structurally settled and correct, so a bug fix can't dissolve the optimization out from under it. Every item needs a before timing, golden-output equality, and an after timing; **if the speedup isn't worth the diff, the change is reverted and the null result recorded** — that is a completed item, not a failure. **Rating:** 🔴 large win, low risk · 🟠 real cost (moderate gain, or a large one that perturbs float/RNG/`parfor`-reduction order and needs a tolerance decision) · 🟡 small, speculative, or unverified — most items start here. Id `S<tier>.<n>`. Separate axis, **verification status** — Proven, Perturbing, or Unprofiled (**not implementable as recorded, whatever its tier**; the profile either promotes or closes it).

**Status.** The compute core and the UI items (S3.2 a null result, S3.6 done) were measured on 2026-11-28; S3.7 (a GPU cycle check) is still Unprofiled.

**To-do.**

- [x] 🟠 **S2.1.** `generate_frame.m:35` — the escape test `abs(z) > 2` takes a square root on every pixel on every iteration, in what is certainly the hot loop; `real(z).^2 + imag(z).^2 > 4` avoids it. Perturbing: points whose modulus rounds to exactly 2 could flip, so it needs a tolerance decision (likely "identical depth arrays on the golden frames"). Unprofiled. **Done** (3.5): made Proven by a guard band, `abs(z) > 2` taken only where `real(z)^2 + imag(z)^2 > 3.99` (every value with `abs(z) > 2` meets it), so no tolerance decision was needed; CPU 4–45% and GPU 9–48% faster at 1100×600.
- [x] 🟡 **S3.1.** `generate_frame.m` — deleting escaped pixels with `I(I_esc)=[]` reallocates the working arrays on every iteration; compacting every k iterations instead should be output-identical. Unprofiled: profile the loop to see whether reallocation or arithmetic dominates. **Done** (3.5): Proven; escaped values are retired as NaN and deleted every 8 steps; ordinary 1100×600 CPU frames 32–44% faster (0.170 → 0.096 s at the launch view).
- [x] 🟡 **S3.2.** `show_frame.m:9` creates a new `imrect` on every redraw; create the rectangle once and only move it. Affects UI responsiveness, not compute. Unprofiled, and may be dissolved by O2.5 replacing `imrect`. **Since O2.5** the rectangle is a plain `rectangle`, still created on every `show_frame` call, with `imagesc`'s axes reset deleting the old one, so the item stands as recorded. **Closed, null result** (3.5): the rectangle is made once per draw, never per mouse move; keeping it across `imagesc` (prototype, not kept) saved 1–11 ms of a 0.09–0.15 s `show_frame`, at most about 5% of a click's redraw and not perceptible, so nothing was changed.
- [x] 🟡 **S3.3.** `generate_frame.m`, CPU loop — the `while` condition calls `nanmin(depth_map(:))` twice per iteration over the *whole* frame, while the arithmetic only touches the shrinking set of unescaped pixels. Escapes are recorded at a strictly increasing `depth`, so the frame minimum is fixed at the first escape and can be held in a scalar instead. (Since O2.5 the calls are `min(depth_map(:), [], 'omitnan')`, the same computation.) Proven in principle (no float or order change), Unprofiled: whether the full-frame scan matters next to the arithmetic is unmeasured. Found in step 0.1.2. **Done** (3.5): Proven; the shallowest escape is held in a scalar; 1100×600 CPU frames 7–19% faster after S3.1 (0.096 → 0.077 s at the launch view), the interior frame 3%.
- [x] 🟡 **S3.4.** `generate_frame.m`, GPU path — the search for the frame's shallowest escape (B1.2) re-runs `escape_depth` from `z = 0` on every pass while it doubles the cap, so a frame with a deep shallowest escape, or none, pays for the earlier passes again: for a wholly interior frame with `min_depth` 0 and `depth_levels` 50 that is 9 passes, about 2.3 times the steps of one pass at the final cap. Measured at 600×400 on an RTX 4080: 0.53 s for a wholly interior frame, and 0.010 s against 0.005 s for a width-1e-6 frame without and with an exact `min_depth`. A resumable kernel (passing `z` and the step count in and out) or a better first guess would cut it. Proven in principle (each pixel's arithmetic is the same sequence), Unprofiled: on ordinary frames the whole call is milliseconds. Found in B1.2. **Done** (3.5): Proven; each pass resumes every pixel where the last stopped, through a local resumable copy of the kernel; 1100×600 GPU interior frame 1.39 → 0.61 s, width-1e-9 frame 0.039 → 0.019 s.
- [x] 🟡 **S3.5.** `generate_frame.m`, CPU path — a frame with no escape runs every pixel through all 10001 steps of the hard cap (B2.3): 8.5 s for a 600-by-400 frame wholly inside the set (median of 3, R2024a), against 0.53 s on the GPU, and the GUI's 1100-by-600 frame has 2.75 times the pixels. Explore mode freezes for that long on any click that lands deep in the interior. S3.3's two full-frame `min` scans per step are part of the cost. Candidates: mark pixels interior up front with the closed-form main-cardioid and period-2-bulb tests, or detect periodic orbits. Either is Perturbing unless shown exact, since a pixel within rounding of the boundary could be marked interior where the float iteration escapes before the cap. A lower cap (Q2) is the other lever, but it changes deep frames. Unprofiled: how the 8.5 s splits between the arithmetic, the `min` scans and the array compaction (S3.1) is unmeasured. Found in B2.3. **Done** (3.5): Proven, by exact cycle detection, not the cardioid/bulb tests: until the first escape, from step 128, a pixel whose value comes back exactly to a saved one is retired as interior; the 1100×600 interior frame 21.3 → 0.35 s, ordinary frames within +6%.
- [x] 🟡 **S3.6.** `mandelbrot_gui`'s `set_app_mode` recomputes the frame on every switch of mode, through `draw_current_frame`, only so that `show_frame` swaps the mouse callbacks and the zoom rectangle; the view's settings are unchanged, so the frame is the one already on screen, `depth_map`. Redrawing with `show_frame(depth_map)`, as the colormap menu does, would skip the compute, which is up to 8.5 s on the CPU for a frame wholly inside the set (S3.5). Not output-identical in one case: after GO! has moved `center` (B2.28), the switch back to Explore today draws the movie centre, which `depth_map` does not hold, so settle B2.28 first. Unprofiled. Found in B2.15, from reading. Note from B2.28: GO! no longer writes `center`, so that case is gone and the frame on screen is always the view's settings' frame. Note from S3.5: that compute is now 0.35 s at 1100 by 600, so the item's worst case is much smaller. **Done** (3.5): Proven; both cases redraw `depth_map` through a new nested `redraw_frame_on_screen`, computing only if no frame has been drawn; a switch at 1100×600 went from 0.26–0.79 to 0.16–0.25 s on the CPU and from 0.17–0.47 to 0.11–0.17 s on the GPU. After a failed or interrupted redraw it no longer happens to recompute at the new settings (B2.39). Note from B2.39: settings are now written only once their frame is computed, so `depth_map` is the view's frame on every path and the redraw is exact everywhere.
- [ ] 🟡 **S3.7.** `escape_depth_from` (GPU path, since S3.4) — the GPU has no counterpart of S3.5's cycle check, so a wholly interior 1100×600 frame still runs all 10001 steps per pixel, 0.61 s, now slower than the CPU's 0.35 s. A Brent check inside the kernel (save `z` at steps 128, 256, …, compare each step or every few, return NaN on an exact repeat) would be exact for the same reason as S3.5, but adds work to every pixel's every step on the GPU. Proven in principle, Unprofiled. Found in S3.5.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">⬜ 0.6 · Stage 6 · Closing</h3></summary>

<div style="margin-left:1.5em">

**Description.** A single fixed gate, run once 0.1 and 0.2 are done and every 🔴 item in 0.3 through 0.5 is done — not a findings list, so no rating legend and no items beyond the four below. Confirms the whole repo agrees with the plan's record, rather than trusting the sum of the per-item checks. The orchestrator runs all four itself.

**To-do.**

- [ ] **0.6.1.** `check_stage1` re-run across every in-scope file against current HEAD.
- [ ] **0.6.2.** `golden_harness('replay', ...)` clean, end to end.
- [ ] **0.6.3.** Every 🔴 item in 0.3, 0.4, and 0.5 ticked, or explicitly closed with a reason.
- [ ] **0.6.4.** Section 2 re-checked against the repo as it now stands.

</div>

</details>

</details>

---

<details>
<summary><h2 style="display:inline; margin:0; font-size:1.15em">1. How an agent should execute this cleanup plan</h2></summary>

<div style="margin-left:1.5em">

`mtree` parses a `.m` file into MATLAB's own syntax tree, and `tree2str` prints it back in canonical form: comments stripped, whitespace/bracket spacing normalised, missing `end` supplied.

```matlab
canon = @(f) tree2str(mtree(f,'-file'));
```

This gives a fingerprint blind to exactly what stage 1 is allowed to change, sensitive to everything else. Not yet verified on the in-scope files — that is part of 0.1.0.

Reverse-rename check: clean a file (renames, header, reflow), then undo the rename map on the canonical form of the new file and assert it's identical to the canonical form of the old one:

```matlab
c_new = canon(new_file);
for k = 1:size(renames,1)   % renames = {new_name, old_name}
    c_new = regexprep(c_new, ['(?<![A-Za-z0-9_.])' renames{k,1} '(?![A-Za-z0-9_])'], renames{k,2});
end
isequal(canon(old_file), c_new)   % must be true
```

The lookahead `(?![A-Za-z0-9_])` matters: without it a short name (`D`) can wrongly match inside a longer one. The rename map itself must be a bijection with disjoint domain/range — assert this before using it:

```matlab
dom = renames(:,1); ran = renames(:,2);
assert(numel(unique(dom)) == numel(dom));
assert(numel(unique(ran)) == numel(ran));
assert(isempty(intersect(dom, ran)));
```

Caveat: `mtree`/`tree2str` are undocumented MATLAB APIs — pin the MATLAB version (R2024a, 24.1.0.2537033) in commit messages.

**Stage 2's extra requirement: runtime golden output.** The repo has no RNG, so determinism is free. The harness calls `generate_frame` directly on the CPU path (`computation_mode = 'cpu'`) for a few fixed frames that each contain escaping pixels — never a frame entirely inside the set, which hangs (B2.3) — plus `escape_depth` through CPU `arrayfun` on a fixed grid, and reduces each depth array to a size vector and an `'all'` checksum. The GPU path is gated on `canUseGPU()` and the `mp` path on `exist('mp','class')`, warning rather than erroring. Pixel → complex is checked through `complex_at_pixel`, the pure core, called with fixed inputs; until O2.2 the harness set three globals and called the wrapper `pixel_to_complex`, now deleted, and the entry keeps its name. Everything else — `mandelbrot_gui.m`, the explore callbacks, and `mandelbrot.m` until O2.1 deleted it — has no callable entry point that runs without a live figure, and every launch path is currently broken (B2.1–B2.8), so those tranches' Stage 2 edits are verified by pattern check only. **`parfor` finding:** both loops (`mandelbrot.m:88`, `mandelbrot_gui.m:342`) write frames into a sliced output, so worker order can't change any image; their only reduction variable is the integer counter `frames_written`, which is order-independent and slated for deletion in 0.2.3.

Semicolon insertion is stage 2, not stage 1: `tree2str` preserves display-vs-suppress, so the canonical diff is exactly `X` → `X;` — trivially whitelisted, but not invisible.

Speed is its own stage rather than a corner of Organize because the verification differs: an Organize item is reviewed and reasoned about, a Speed item is not done until a stopwatch says it worked. Being last also makes it the one stage that can be dropped entirely without touching anything else.

Stage 3 matters most. The tempting changes are all stage 3 (see section 0.3's list). Every one of them changes output, call sites, or validation behaviour, so none of them belong in the behaviour-preserving pass — keeping them out is what makes that pass's diff skimmable instead of line-by-line. They are the next step of the same overall cleanup, not abandoned.

**All three of Organize, Bugs, and Speed rate their items on the same three-colour scale** — 🔴 highest, 🟠 middle, 🟡 lowest — though what the tier means differs by list: how bad a bug is if left unfixed, versus overall cost/benefit for an organizational item, versus overall risk/benefit for an optimization. See sections 0.3, 0.4, and 0.5 for each list's specific criteria.

When the pass uncovers an *organizational opportunity* — and it will — **record it in 0.3 with its tier emoji and do not make the change**, the same discipline as a bug or an optimization.

When the pass uncovers an *optimization* — and it will — **record it in 0.5 with its tier emoji and do not make it**, however small it looks. The "easy" one spotted mid-tranche is the likeliest way this rule gets broken.

When the pass uncovers a *bug* — and it will — **record it in 0.4 first, marked with its severity emoji**, so the recording survives even before the fix happens; the fix itself comes later, as a stage 4 item. Even a 🔴 waits: the severity sets the fix order within stage 4, it does not pull a fix forward or interrupt the tranche that found it. This applies to the many launch-breaking bugs above too.

Statement reordering is kept out of stage 1/2 even though it looks cosmetic, purely because the check cannot distinguish a safe reorder from an unsafe one — it gets the same individual review as the rest of stage 3.

**Before working section 0.3, check whether section 2 is still current.** If meaningful time has passed since it was measured, or the file set has changed, re-measure it.

**Golden-reference maintenance, Stage 3 and Stage 4.** Run `golden_harness('replay', ...)` after every Stage 3 or Stage 4 item. If the item was meant to be output-preserving and replay still passes, nothing to do. If replay fails, decide which happened before touching the reference: the item was *expected* to change output (a bug fix such as B1.1–B1.4, or an organizational change already flagged as behaviour-changing, such as O1.3) — recapture deliberately and log what changed and by how much — or it was supposed to be output-preserving and something moved that shouldn't have, which is a new bug for section 0.4, not a reason to recapture.

**Stage 6 (Closing), once Stages 1 and 2 are done and every 🔴 item of Stages 3 through 5 is done:** re-run the full check suite end to end (section 0.6's checklist) rather than trusting the sum of the per-item checks.

</div>

</details>

---

<details>
<summary><h2 style="display:inline; margin:0; font-size:1.15em">2. Scope and measurements</h2></summary>

<div style="margin-left:1.5em">

Every number in this section was measured on the repo as it stands, with MATLAB R2024a (24.1.0.2537033), on 2026-11-25. R2025a is also installed; stay on R2024a for every checker run so the `mtree` output stays comparable. Re-measure before trusting any of them after substantial changes. File names here are as measured; step 0.1.1 has since renamed `preliminaryApp.m` (now `mandelbrot_gui.m`), `pctdemo_processMandelbrotElement.m` (now `escape_depth.m`), `show_magrect_and_location.m` (now `explore_mouse_move.m`) and `convert_pixel_to_complex_coords.m` (now `pixel_to_complex.m`), with no line moved, so the file:line references below still hold under the new names.

**What this project is.** A MATLAB Mandelbrot set viewer, written in 2017, with two modes. **Explore**: a full-window image with a "magnifying rectangle" that follows the cursor, plus a live readout of the complex coordinate under it; left-click zooms in to the rectangle (width × `magrect_frac`), right-click zooms out. **Movie**: renders a sequence of zoom frames toward a chosen centre, in parallel with `parfor`, and writes them to `movie.mp4`. Partly-done features: adaptive iteration depth (iterate until `depth_levels` levels past the shallowest escape, instead of a fixed max), log colour mapping, a GPU path (`gpuArray` + `arrayfun`), arbitrary precision for deep zooms below a width of 1e-11 via the Advanpix `mp` toolbox, and a control-panel GUI (resolution, colormap, colour levels, max depth, GPU toggle). **Toolboxes, since O2.5:** the core explorer needs only base MATLAB. The Statistics (`nanmin`) and Image Processing (`imrect`) toolboxes are no longer used; the Parallel Computing Toolbox is optional, since `parfor` runs serially in the client without it and `generate_frame` falls back from `'gpu'` to the CPU with a warning when `canUseGPU()` is false; Advanpix `mp` is optional too: below a width of 1e-11 it is used when installed, and otherwise the frame is computed in `double` with a warning that it will pixelate (B2.4).

**Entry points.** One since O2.1: `mandelbrot_gui` (Q3). The survey found three competing, none fully working (tested in R2024a: Code Analyzer on every file, and each entry point and callback executed headlessly); the GUIDE prototypes were deleted in O1.1 and the script in O2.1. Each row gives the file's state when it was last measured:

| File | Status |
|---|---|
| `mandelbrot.m` | **Deleted in O2.1**; the row is its state at deletion. Original script with globals. **Explore mode works** on the CPU, its default, and since B2.10 on the GPU: since B2.5 it launches, draws the first frame, follows the pointer with the zoom rectangle and zooms on click, with no coordinate readout, since it has no boxes. **Movie mode works** since B2.8: it writes `movie.mp4` to the current folder, each frame coloured as explore mode would draw it; every frame after the first is narrower than 1e-11, so without Advanpix it is computed in `double` and pixelates (B2.4). Since B2.21 the script's figure sets its own window style and menu bar, so it opens undocked and `resolution` pixels in size under a docked root default, and the root graphics defaults are left as they were. Since B2.30 it leaves the caller's variables alone. Since B3.2 its movie is `movie.avi`, Motion JPEG, with a warning, where `VideoWriter` has no MPEG-4 profile, and it prints the movie's path. |
| `preliminaryApp.m` (now `mandelbrot_gui.m`) | **The single entry point since O2.1.** Newest programmatic GUI. **Launches and draws the first frame**, since B2.12 in one undocked figure of its own size, whatever the root default `WindowStyle`, with no stray empty figure. Since B2.2 and B2.10, click-to-zoom works in CPU mode, its default, and in GPU mode, which since B2.13 the GPU checkbox switches to, when `canUseGPU()` allows. Since B2.6 and B2.13, the colour buttons are visible inside their group and set the colour mode and redraw. Since B2.7, GO! renders the movie towards the view's centre, or towards a typed one, and refuses a typed centre that is not a finite real number. Since B2.28, GO! leaves the view alone: its centre, width and frame are the same after GO! as before. Since B2.11, the coordinate readout resolves the pixel under the pointer at any zoom, and since B2.26 both boxes are wide enough for it at full precision, as for the movie centre, and since B2.22 its imaginary part is the pointer's, taken from its y. Since B2.13, the colormap menu recolours the escapes, the colour-levels and max-depth boxes set `depth_levels` and the hard search cap and redraw, and the zoom-level and movie-time boxes store their values; every box refuses an invalid entry with a warning. Since B2.14, the resolution menu sets `resolution` in `[width height]` order from entries labelled `WxH`, shows the launch `1100x600` at launch, and refits the figure and redraws the same view, one screen pixel per frame pixel, or scaled down with a warning where the screen cannot hold the frame. Since B2.33 that holds for the session's first figure too, and since B2.38 for the launch window when it is the session's first. Since B2.15, switching to Movie and back keeps the view, and a click in Movie mode no longer zooms. Since B2.23, switching back to Explore hides every control Movie shows and leaves the controls as they were at launch. Since B2.16, GO! reads those two boxes: it zooms from the view's width by the zoom-level box's power of ten over the movie-time box's seconds, at 30 frames per second, 60 frames at their launch values, 0.5 and 2 s, and since B2.24 the boxes' text shows, black on white like every edit box; since B2.29 it renders and writes the movie a block of frames at a time, so a long movie does not have to fit in memory; since B3.2 it writes `movie.avi`, Motion JPEG, with a warning, where `VideoWriter` has no MPEG-4 profile, as on Linux, and prints the path of the file it wrote; since O2.7 it asks where to save the movie with a save dialog (or writes where the `movie_file` launch input says), and shows a waitbar, updated after each block, whose Cancel stops the movie and keeps the frames written. Since B2.27, the controls fill a strip of their own, 56 pixels tall, below the frame, every label shows its text whole, and no control overlaps another or covers the frame, in either mode and at every resolution entry; since B2.32 both menus are wide enough to show every entry whole. Since B2.34, the two movie boxes are labelled `Zoom:` and `Seconds:`, and every edit box, both colour buttons and GO! have a tooltip saying what they set or do, the centre boxes in Movie mode only. |
| `mandelApp.m` / `mandelbrotApp.m` (+ `.fig`) | **Deleted in O1.1.** GUIDE prototypes. **Both errored on launch** (B2.17, B2.18). |

**Scope, precisely** — proposed, needs sign-off before tranche 0. The repo has 15 `.m` files, 1368 lines. **Excluded** (7 files, 823 lines), each slated for deletion or replacement in O1.1 / O1.3, so polishing them first would be wasted work: `simple_gui/` (2 files, 248 lines — an unrelated MathWorks tutorial); `mandelApp.m` (204) and `mandelbrotApp.m` (143) — broken GUIDE prototypes, and their `.fig` files store callback names as strings inside a binary MAT file, so a Stage 1 rename would break them invisibly to `check_stage1`; `createColormapDropdown.m` (58) and `mandelbrot_parallel_test.m` (76) — standalone snippets; `mat2im.m` (94) — vendored File Exchange code. That leaves **8 files, 545 lines** in scope, all at the repo root: `preliminaryApp.m` 347, `generate_frame.m` 58, `mandelbrot.m` 53, `pctdemo_processMandelbrotElement.m` 28, `explore_click.m` 23, `show_frame.m` 15, `show_magrect_and_location.m` 14, `convert_pixel_to_complex_coords.m` 7. `preliminaryApp.m` alone is 64% of the scope. The six excluded files other than `mat2im.m` (nine with the `.fig` files) were deleted in O1.1. `mat2im.m` was deleted in O1.3 and replaced by the project's own `depth_to_rgb.m` (30 lines, root), so no vendored code remains. O2.6 added `buildfile.m` (35 lines, root) and `tests/` (6 files, 452 lines: five test classes and their base class). O2.1 deleted `mandelbrot.m` (114 lines at the time) and its test, `tests/test_mandelbrot.m` (120).

**What is actually wrong with the files**, measured, not assumed:

- **Lint.** `checkcode`: 122 messages repo-wide, 2 of 15 files clean. In scope: 56 messages, 1 of 8 clean (`pctdemo_processMandelbrotElement.m`); `preliminaryApp.m` carries 38, `mandelbrot.m` 8.
- **Formatting.** No tab-indented file in scope (only `simple_gui/simple_gui.m`). Lines over 100 characters in 4 in-scope files: `mandelbrot.m` (3, worst 172 chars at L45), `preliminaryApp.m` (5, worst 167 at L283), `generate_frame.m` (2, worst 112 at L22), `convert_pixel_to_complex_coords.m` (1, 104 at L7) — mostly long `generate_frame(...)` call chains, which can be broken across `...` continuations in Stage 1.
- **Spacing consistency.** Unspaced assignments (`a=b`) dominate the in-scope code — 123 unspaced against 63 spaced — and five files have no spaced assignment at all (`convert_pixel_to_complex_coords`, `explore_click`, `mandelbrot`, `show_frame`, `show_magrect_and_location`). Every tranche carries real step-2b work.
- **Header docs.** 4 of 8 in-scope files have no comment after the `function` line (`explore_click`, `preliminaryApp`, `show_frame`, `show_magrect_and_location`); `mandelbrot.m` is a script. The others have a one-line comment, not an `Inputs`/`Output` block — except `pctdemo_processMandelbrotElement.m`, which has the MathWorks H1-and-`See also` header. No `Contents.m`.
- **Names, inside files.** The real problem is the 23 `global` names shared across files: `width`, `center`, `resolution`, `show_x_center`, `show_y_center` (4 files each), `mode`, `magrect_size`, `magrect_frac`, `log_colour`, `location`, `depth_levels`, `computation_mode`, `cmap` (3 each), and `D`, `magrect`, `pick_center`, `enter_x`/`enter_y`, `current_center`, `x_center`/`y_center`, `max_depth`, `go_button`. Abbreviations worth expanding: `magrect` → the magnifying rectangle, `D` → the depth array, `cmap`. **Since O2.2 there are no globals:** `git grep -n -w global` finds no declaration in any file, and the 14 names still in use as shared state (`center`, `width`, `resolution`, `depth_levels`, `log_colour`, `computation_mode`, `zoom_rect_frac`, `zoom_rect_size`, `app_mode`, `location`, `cmap`, `depth_map`, `x_center`/`y_center`), the three handles (`zoom_rect`, `show_x_center`/`show_y_center`) and B2.13's four appdata settings are properties of one `explorer_state` object per window; Code Analyzer's GVMIS count went from 39 to 0.
- **Names, of files.** `preliminaryApp.m` is camelCase, says "preliminary" rather than what it is, and its `function` line says `myfunc` (`preliminaryApp.m:12`); `pctdemo_processMandelbrotElement.m` is camelCase and carries the MathWorks demo prefix; `show_magrect_and_location.m` is really the explore-mode mouse-move callback, the sibling of `explore_click.m`; `convert_pixel_to_complex_coords.m` is longer than it needs to be. `generate_frame`, `show_frame`, `explore_click`, `mandelbrot` are fine.
- **Casing census.** Files: 6 of 8 in scope are snake_case, 2 camelCase. Identifiers: in-scope camelCase is small — `hObject` (11, the callback argument), `maxIterations` (2, in the vendored header), `cmapList` (2) — plus external-API names that stay (`gpuArray`, `writeVideo`, `setPosition`).
- **Convention splits.** None beyond the two camelCase files; the in-house code was snake_case from the start.
- **Builtin shadows.** The global `mode` shadows the built-in `mode` (`mandelbrot.m:16`, `preliminaryApp.m:23`, `:242`, `:254`; in excluded `mandelbrotApp.m:67` it calls the builtin by mistake). In excluded files: `xlim`/`ylim` in `mandelbrot_parallel_test.m:4-5`.
- **Commented-out code.** Concentrated in `preliminaryApp.m`, roughly 70 lines in blocks at L1-7 (the old script header), L66-70, L80-88, L185-207 (the `normalized` layout block), L223-228, L309-316 and L332-343 (the missing callback stubs, see B2.13). Smaller: `mandelbrot.m` L22 (`%global location`), L44, L47-48 (`%disp`/`%waitbar` inside `parfor`); `explore_click.m` L22. Rough sizing only; triage happens per tranche in section 3.1.4.
- **Argument validation.** No `arguments` blocks and no `inputParser` anywhere. Adding them is O2.4. **Since O2.4** `mandelbrot_gui` has one, for its name-value launch inputs; no other file has one.
- **Performance shape.** The compute is one function: `generate_frame`'s per-iteration loop over the shrinking set of unescaped pixels (`generate_frame.m:33-48`). Within it: a square root per pixel per iteration in the escape test (S2.1), and array reallocation by deletion every iteration (S3.1). No file I/O in any loop; no `inv`/`pinv`/`det`; no growing arrays beyond `frames(zoom_iter)` inside `parfor`, which is sliced and preallocated by the loop. The movie is already parallel over frames, and the GPU path is already vectorized. UI side: a new `imrect` per redraw (S3.2).
- **Is there any timing data at all?** Only a bare `tic`/`toc` around each movie `parfor` (`mandelbrot.m:42-50`, `preliminaryApp.m:280-286`), printed and never logged. Nobody has measured where the per-frame time goes.

**The style target.** No in-repo file has the full shape (summary, signature, `Inputs`/`Output` with units, `See also`). The closest is `escape_depth.m`'s header (the former `pctdemo_processMandelbrotElement.m`), which tranche 0.1.2 extended to that shape; the exemplar that tranche set for every later one is `generate_frame.m` (findings log, step 2). Units for this repo: widths and centres in complex-plane units, resolution in pixels `[width height]` (the GUI's resolution menu broke this until B2.14), depths in iteration counts, `log_colour` a logical.

</div>

</details>

---

<details>
<summary><h2 style="display:inline; margin:0; font-size:1.15em">3. Stage-by-stage details and work log</h2></summary>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.1 · Stage 1 · Style</h3></summary>

<div style="margin-left:1.5em">

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h4 style="display:inline; margin:0; font-size:0.98em">3.1.1 Renaming: the three zones, and the function/file map</h4></summary>

<div style="margin-left:1.5em">

The rename map is the pass's most valuable artifact and its main divergence risk — build it first, once, repo-wide.

**Casing: snake_case for everything this repo owns** — variables, arguments, functions, scripts, filenames. Not camelCase, not TitleCase. It is a casing rule only: a one-word name stays one word, and nothing is padded or qualified just to look like the convention. Not ours to rename: MATLAB/toolbox builtins and name-value strings (`'WindowButtonMotionFcn'`, `'SelectionChangedFcn'`), external API names (`gpuArray`, `writeVideo`, `setPosition`), and zone-3 frozen names.

1. **File-local variables — free.** Settled in tranche 0.1.2; the conventions are in its findings-log entry (step 2) and bind every later tranche. For the GUI: `hObject` → `src`, `eventdata` → `event`, and `handles` keeps its name (dropping it would be a signature change); `cmapList` → `cmap_list`; loop counters named for what they index.
2. **Cross-file vocabulary — repo-wide, or not at all.**
   - Function and file names: the map below. Checkable, so **Stage 1**, in its own repo-wide tranche run before every other tranche.
   - The `global` names. They are bare identifiers, so `check_stage1` covers them exactly as it covers function names. Applied repo-wide in tranche 0.1.2: `mode` → `app_mode` (builtin shadow), `D` → `depth_map` (not `depth`, which `generate_frame` already uses as its iteration counter, so the map would not be a bijection), `magrect` / `magrect_frac` / `magrect_size` → `zoom_rect` / `zoom_rect_frac` / `zoom_rect_size`, with the locals `magrect_width` / `magrect_height` → `zoom_rect_width` / `zoom_rect_height`. The other 18 globals keep their names, and the global vocabulary is now closed: no later Stage 1 tranche renames a global, because a half-done rename of a global silently creates two variables. Further changes to them belong to O2.2.
   - The config struct: none exists yet (configuration is loose globals); creating one is O2.4. Since O2.2 and O2.4 there is still none: the configuration is `mandelbrot_gui`'s name-value inputs, named for the `explorer_state` properties they set, so there is no struct field to rename.
3. **Serialised variable names — frozen.** None: no `save` or `load` anywhere in the repo. The only derived filename is the `VideoWriter` output `'movie'`, which `.gitignore` matches as `movie.avi` / `*.mp4`; leave the string as is.

**Function and file rename map** (skill step 2a). A file rename *is* the function rename — MATLAB dispatches on the filename — so the `function` line is fixed to agree in the same edit. Renames are done with `git mv`, so history follows. Family rules: explore-mode callbacks share the `explore_` prefix and name the event; functions that return a value are nouns; nothing keeps a vendor demo prefix. Each new name was checked against `which('<new>', '-all')` for a builtin or toolbox collision before the tranche started: all four came back empty in R2024a (findings log, step 1). Applied in step 0.1.1.

| old file | new file | why |
|---|---|---|
| `preliminaryApp.m` (`function myfunc`) | `mandelbrot_gui.m` | camelCase; "preliminary" says nothing; `function` line disagrees with the filename |
| `pctdemo_processMandelbrotElement.m` | `escape_depth.m` | camelCase, MathWorks demo prefix; it returns the escape depth of one point |
| `show_magrect_and_location.m` | `explore_mouse_move.m` | it is the explore-mode mouse-move callback, sibling of `explore_click` |
| `convert_pixel_to_complex_coords.m` | `pixel_to_complex.m` | shorter, equally unambiguous |

**The four sweeps the check cannot do for you**, each answered explicitly in the tranche's findings-log entry:

- Package-qualified call sites (`pkg.fn(...)`): none — the repo has no packages.
- Old names referenced outside `.m` files: this plan; the excluded GUIDE `.fig` files reference their own functions only, not the renamed ones. Re-grep before the tranche.
- Dynamic references (`feval`/`str2func`/`exist`/`which`/`help` with the name as a string): none in scope — every callback is wired with a function handle (`@explore_click`, etc.).
- Case-only renames: none.

**Units are the other half of naming** — see the units line at the end of section 2.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h4 style="display:inline; margin:0; font-size:0.98em">3.1.2 Tranches, sequencing, and model assignment</h4></summary>

<div style="margin-left:1.5em">

The work is concentrated far more than the file count suggests: `mandelbrot_gui.m` is 347 of 545 in-scope lines and carries 38 of the 56 in-scope lint messages, so it gets its own budget late, after the conventions are set on the small compute core.

The **Agent** column is what the orchestrator dispatches to. Tranches run in order, one at a time.

| # | Tranche | Files / lines | Agent | Why |
|---|---|---|---|---|
| 0 | Rename map + `canon`/checker + golden harness | — | `matlab-cleanup-lead` | Every other step trusts this being right |
| 1 | Function and file renames, repo-wide (section 3.1.1) | all files | `matlab-cleanup-lead` | Must land before any header or `See also` names a file. Repo-wide; never parallel with anything |
| 2 | Compute core (0.1.2) | 3 files / 93 | `matlab-cleanup-lead` | Sets in-file naming conventions and the global-variable vocabulary for everything downstream |
| 3 | Explore-mode callbacks (0.1.3) | 3 files / 52 | `matlab-cleanup-mechanical` | Mechanical once tranche 2's vocabulary exists |
| 4 | User-facing drivers (0.1.4) | 2 files / 400 | `matlab-cleanup-lead` | The user-facing entry points, and most of the commented-out code to triage |

**Escalation rule, any tranche:** if `check_stage1` fails and the cause isn't obvious from the diff — stop, don't retry with a bigger prompt, hand that one file to `matlab-cleanup-escalation`. Don't loosen the check instead.

**"Done" checklist for a stage 1 tranche:**

- [ ] `check_stage1(old, new, renames)` true for every file.
- [ ] Every file has a header matching the exemplar's shape: summary, signature, `Inputs`/`Output` with units, `See also`.
- [ ] Every identifier the repo owns is snake_case — no camelCase variable, argument, or filename left except the external-API names listed in section 3.1.1 — and no name padded out just to fit the convention.
- [ ] Each file's `function` line agrees with its filename.
- [ ] Formatting harmonized (skill step 2b): spacing around `=` and binary operators, space after commas, no space inside brackets, 4-space indent, no tabs, no trailing whitespace.
- [ ] No line exceeds 100 characters except documented string-literal exceptions (listed per tranche in section 3.1.3).
- [ ] No `save`/`load` string literal changed (there are none today).
- [ ] Every commented-out block in the tranche's files has a verdict in section 3.1.4, and nothing was deleted or converted on the strength of it.
- [ ] Bugs found are written down with a severity tag and not fixed (section 0.4).
- [ ] Optimizations spotted are written down with a tier tag and not made (section 0.5).

One commit per tranche, each stating the checker result and the MATLAB version. Commit, never push.

**Housekeeping done first:** move the clone off Google Drive (0.1 Status); `CLEANUP_TODO.md` is untracked and should be committed with the tools; `movie.mp4` is ignored and stays out.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h4 style="display:inline; margin:0; font-size:0.98em">3.1.3 Findings log</h4></summary>

<div style="margin-left:1.5em">

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 0 — tooling</h5></summary>

<div style="margin-left:1.5em">

Copied `canon.m`, `check_stage1.m` and `assert_rename_bijection.m` from the skill into `tools/` unchanged apart from their `See also` lines, and wrote `tools/golden_harness.m`. MATLAB R2024a (24.1.0.2537033); GPU an NVIDIA GeForce RTX 4080, so the GPU path is covered too. `canon` parses all 8 in-scope files plus `mandelbrot_parallel_test.m` (the one excluded file that calls an in-scope function). The harness calls `generate_frame` directly on three fixed frames that each contain escaping pixels (full view `[60 40]`; `-0.75+0.1i` width 0.05 `[48 48]`; the deep-zoom centre at width 1e-6 `[40 30]`), CPU with `log_colour` 0 and 1 and GPU with 1; the escape kernel via CPU `arrayfun` over a 30×25 grid with `max_depth` 200; and the pixel→complex conversion at four pixels with the globals set and restored. Each output is reduced to `[size, NaN count, sum, sum of squares]`. Capture took 0.56 s and replayed identically: `golden_harness replay: all 12 entries identical`. The capture already shows B1.2 at work: `gpu_frame3` is `[30 40 1200 0 0]` — every pixel NaN, because the first GPU frame's depth cap is only 50 iterations and nothing escapes that soon at width 1e-6. Baseline for every later tranche: HEAD (the tree is clean apart from the untracked plan, committed here). No commit identity is configured on this machine, so commits pass `-c user.name -c user.email` with the identity of the repo's existing commits, leaving git config untouched.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 1 — function and file renames</h5></summary>

<div style="margin-left:1.5em">

Applied the map in section 3.1.1 exactly as written, with `git mv` so history follows: `preliminaryApp.m` → `mandelbrot_gui.m` (its `function myfunc` line → `function mandelbrot_gui`), `pctdemo_processMandelbrotElement.m` → `escape_depth.m`, `show_magrect_and_location.m` → `explore_mouse_move.m`, `convert_pixel_to_complex_coords.m` → `pixel_to_complex.m`. Collision check first, in R2024a from the repo root: `which(name, '-all')` returned nothing for any of `mandelbrot_gui`, `escape_depth`, `explore_mouse_move`, `pixel_to_complex`, so no name was changed from the map. The same check also showed that `pctdemo_processMandelbrotElement` resolved only to the repo's own copy (no Parallel Computing Toolbox demo of that name is on the path), so the rename cannot have changed which kernel any caller reaches.

The whole edit is 14 changed lines across 9 files: the four `function` lines; call sites in `generate_frame.m` (the `arrayfun` handle), `explore_click.m`, `explore_mouse_move.m`, `show_frame.m` (two, one a handle inside the `WindowButtonMotionFcn` anonymous function), the excluded `mandelbrot_parallel_test.m` (its `arrayfun` handle — the call stays broken with 3 arguments, B2.20, untouched), and `tools/golden_harness.m` (two); plus the H1 line and usage line of `escape_depth.m`'s header comment, which named the old function. Its MathWorks `See also: PARALLELDEMO_GPU_MANDELBROT` line and copyright line were left alone — they cite the upstream demo, not a repo name, and settling them is O1.3. Nothing was reflowed, respaced or re-headed. `README.md` (just `# Mandelbrot`) names no function.

**Decision, binding on later tranches: the reverse map for `mandelbrot_gui` is `{'mandelbrot_gui', 'myfunc'}` only.** The file was named `preliminaryApp` but its function line said `myfunc`, so one new name has two old names, and `assert_rename_bijection` rightly refuses a map with `mandelbrot_gui` on the left twice. No `.m` file anywhere ever called `preliminaryApp` (it was launched by file name from the command line), so the only identifier the check needs to reverse is `myfunc`. Any later check that spans this commit uses the same four rows: `{'mandelbrot_gui','myfunc'; 'escape_depth','pctdemo_processMandelbrotElement'; 'explore_mouse_move','show_magrect_and_location'; 'pixel_to_complex','convert_pixel_to_complex_coords'}`.

**Decision, binding on later tranches: how the plan refers to the old names.** Forward-looking prose — the section 0.1–0.3 to-do items, section 1, and sections 3.1.1, 3.1.2 and 3.2 — now uses the new names. The historical record — the bug list in 0.4 and the survey in section 2 — keeps the names as measured, with one note in each mapping old to new. This tranche moved no line, so every recorded `file:line` still points at the right line of the renamed file; from tranche 0.1.2 on, lines move, and bugs are re-located by description, as 3.4 already says.

**Baseline.** HEAD (`a9d0419`), tree clean before the tranche. Every tracked `.m` file was copied out with `git show HEAD:<path>` into a scratch directory outside the repo before any `git mv`; each renamed file was checked against its pre-move copy under the old path, every other file against its own HEAD copy. All 19 tracked `.m` files were checked, including the 7 excluded from scope and `tools/`. `git mv` plus `sed -i` briefly rewrote the working copies' line endings; they were restored to the LF the index holds, and `git diff -M HEAD --stat` shows exactly 14 insertions and 14 deletions.

Verbatim checker output, MATLAB R2024a (24.1.0.2537033), `run_step1_check` (a scratch driver that calls `assert_rename_bijection` once, then `check_stage1(old, new, renames)` per file; columns are the result, the new path, the baseline path):

```
1     createColormapDropdown.m             <- createColormapDropdown.m
1     escape_depth.m                       <- pctdemo_processMandelbrotElement.m
1     explore_click.m                      <- explore_click.m
1     explore_mouse_move.m                 <- show_magrect_and_location.m
1     generate_frame.m                     <- generate_frame.m
1     mandelApp.m                          <- mandelApp.m
1     mandelbrot.m                         <- mandelbrot.m
1     mandelbrotApp.m                      <- mandelbrotApp.m
1     mandelbrot_gui.m                     <- preliminaryApp.m
1     mandelbrot_parallel_test.m           <- mandelbrot_parallel_test.m
1     mat2im.m                             <- mat2im.m
1     pixel_to_complex.m                   <- convert_pixel_to_complex_coords.m
1     show_frame.m                         <- show_frame.m
1     simple_gui/simple_gui.m              <- simple_gui/simple_gui.m
1     simple_gui/simple_gui2.m             <- simple_gui/simple_gui2.m
1     tools/assert_rename_bijection.m      <- tools/assert_rename_bijection.m
1     tools/canon.m                        <- tools/canon.m
1     tools/check_stage1.m                 <- tools/check_stage1.m
1     tools/golden_harness.m               <- tools/golden_harness.m
check_stage1: 19 of 19 files pass
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

Negative control, to show the check is live: `check_stage1` on `generate_frame.m` against its HEAD copy with an empty rename map returns `0`.

**The four sweeps the check cannot do.** (1) Package-qualified call sites: none — the repo has no `+package` or `@class` directory, so no renamed name is ever preceded by a dot. (2) References outside `.m` files: a grep of every tracked file for each old name finds hits only in this plan, handled as above; `README.md` has none. The three GUIDE `.fig` files are compressed MAT files that grep cannot read, so they were loaded with `load(file, '-mat')` and every char value and function handle in them walked recursively (423, 385 and 72 strings): none contains any old name, and every callback string dispatches to the file's own GUIDE function (`mandelApp(...)`, `mandelbrotApp(...)`, `simple_gui(...)`). Loading `mandelApp.fig` this way fires its stored `CreateFcn` callbacks, which error because `mandelApp.m` is a script — the defect already recorded as B2.18, nothing new. (3) Dynamic references: no old name appears inside a quoted string in any `.m` file; the only `str2func` uses are the GUIDE dispatchers and `createColormapDropdown.m` building colormap names, none touching a renamed function, and there is no `feval`, `exist`, `which` or `help` on one. (4) Case-only renames: none in the map, and no two tracked paths collide case-insensitively.

No commented-out code was triaged here — this tranche's permitted edit excludes it, and each block is triaged by the tranche that owns its file. No new bug, optimization or organizational item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 2 — compute core</h5></summary>

<div style="margin-left:1.5em">

Two parts in one commit. Part A gave `generate_frame.m`, `escape_depth.m` and `pixel_to_complex.m` the full Stage 1 treatment: headers, formatting per skill step 2b, file-local renames, and triage of their one commented-out block. Part B applied the global-variable vocabulary repo-wide, because a global renamed in some files and not others silently becomes two variables. In the five files outside Part A (`explore_click.m`, `explore_mouse_move.m`, `show_frame.m`, `mandelbrot.m`, `mandelbrot_gui.m`) the only edit is those identifier renames: no reflow, header or spacing change, which stay with tranches 0.1.3 and 0.1.4.

**Decision, binding: the global vocabulary.** `mode` → `app_mode` (it shadowed the builtin), `D` → `depth_map`, `magrect` → `zoom_rect`, `magrect_frac` → `zoom_rect_frac`, `magrect_size` → `zoom_rect_size`, and the two locals derived from it in `explore_mouse_move.m`, `magrect_width` / `magrect_height` → `zoom_rect_width` / `zoom_rect_height`. The plan's proposed defaults were taken unchanged: each is snake_case, says what the thing is, and `which(name, '-all')` in R2024a returned nothing for any of them. The other 18 globals keep their names. `cmap` stays because it is MATLAB's own idiom for a colormap (the documentation uses it throughout), not a private abbreviation. `show_x_center` / `show_y_center` hold uicontrol handles rather than coordinates, which the name hides, but every global goes away in O2.2, so a second repo-wide rename now would be churn. Spelling is kept as found, `center` American and `log_colour` British, since harmonizing it would be a repo-wide rename for no gain in clarity. **The global vocabulary is now closed: no later Stage 1 tranche renames a global.** Only bare identifiers changed. Struct fields such as `handles.mode` (in excluded `mandelbrotApp.m`) and string literals were untouched, and `computation_mode` and `get_color_mode` were safe by the word boundary.

**What Part B deliberately left alone.** `mandelbrotApp.m` uses `mode`, but it is excluded and slated for deletion (O1.1), and its `mode` is not this global anyway: `handles.mode` is a struct field, and its bare `mode==2` calls the builtin by mistake (B2.17). It was not edited. `tools/golden_harness.m` has a function argument named `mode`, a local that is not the global, and it was left as it is. The commented-out line `%D=D*depth_levels/max(D(:))+1;` at `explore_click.m:22` still says `D`: commented-out code is not edited before its own tranche triages it, so 0.1.3 judges that line with the old name in place. `D_sub` in `explore_click.m` is a file-local name, not the global, and is 0.1.3's to rename (see below). The renames were applied only to lines that are not wholly comments, and a follow-up grep over all eight in-scope files for a bare `mode`, `magrect*` or `D` finds only that commented line.

**Decision, binding: local names.** snake_case, and the shortest name that is unambiguous in its scope. Standard mathematical names stay single letters: `z` the iterate, `c` the point being tested, `x`/`y` its real and imaginary parts or the 1-D axis vectors. A 2-D `meshgrid` array takes the `_grid` suffix (`x_grid`, `y_grid`, `c_grid`). An array of linear indices takes `_idx` (`pixel_idx`). A logical mask is named for its predicate (`escaped`). `depth` is a single iteration count and `depth_map` the 2-D array of them, everywhere, so `D_sub` in `explore_click.m` becomes `depth_sub` in 0.1.3. Applied here: in `generate_frame.m`, `D` → `depth_map`, `X`/`Y` → `x_grid`/`y_grid`, `C` → `c_grid`, `I` → `pixel_idx`, `I_esc` → `escaped`; in `escape_depth.m`, `x0`/`y0` → `x`/`y` and `z0` → `c`. The kernel's `z0` was never the initial `z`, it was the point `c`, and `z0`/`x0`/`y0` came from the MathWorks demo. With the rename, `z = c;` now reads as exactly what it is, which makes B1.1 visible in the code. `iter`, `width`, `height`, `left`, `right`, `top`, `bottom`, `pixel_coords` and `complex_coords` were already clear and kept. For GUI callbacks (tranche 0.1.4): `hObject` → `src`, `eventdata` → `event`, `handles` kept. The anonymous callbacks in `show_frame.m` (`@(obj,event) ...`) should match: `obj` → `src` in 0.1.3.

**Decision, binding: the header shape, and the exemplar.** **`generate_frame.m` is the exemplar for every later tranche.** It has the fullest header, including a signature continued with `...`. The shape: the comment block starts on the line straight after the `function` line (and its continuation), at column 0. Its lines are, in order: `% NAME  One-line summary.` (upper-case name, two spaces); `%   signature`; `%`; an optional prose paragraph indented `%   `; `%`; `% Inputs`, with names aligned and every entry giving its units (complex-plane units, pixels, iterations) or saying it is a logical or a mode string; `% Output` (`% Outputs` if several); then, for any function that reads or writes a global, a `% Globals` block, one entry per global, marked read and/or written (`pixel_to_complex.m` shows it); `%`; and finally `% See also A, B` in upper case, no colon. A script, or a callback with no arguments, still carries `% Inputs` and `% Output`, saying `none` where that applies. Third-party copyright and modification lines go below the help block, each after a blank line, so that `help` does not print them (`escape_depth.m` shows it). Its MathWorks copyright line, its "Modified by" line and its `PARALLELDEMO_GPU_MANDELBROT` reference were kept; licensing is O1.3. Headers describe what the code does now, including quirks such as uncoloured interior pixels taking the frame minimum; they never describe what it should do. Bugs stay in section 0.4.

**Decision, binding: formatting.** Function bodies are indented 4 spaces below the column-0 help block, and every function file now ends in `end`. `escape_depth.m`, `generate_frame.m` and `pixel_to_complex.m` had none, and a probe confirmed that adding one is canon-neutral. All binary operators are spaced, `*` and `/` included (`width / 2`, `width * resolution(2) / resolution(1)`); only `^`, `.^`, `:`, unary minus and transpose stay tight. Continuation lines take a 4-space hanging indent from the statement's own indent. In a help block, a continued signature takes `%       ` (four more spaces). Prose comments are `% text`. An inline comment sits two spaces after the code. The author's comment wording is kept, trailing colons included. Commented-out code keeps its original `%code` form with no space, so that it stays distinguishable from prose, and is not edited beyond its indentation and trailing whitespace until Stage 3 acts on its verdict. Two canon probes in R2024a settle points later tranches will hit. First, `[1 2 3]` → `[1, 2, 3]` and `x(1,[1 2])` → `x(1, [1, 2])` are canon-neutral, so use commas inside brackets, but watch `[a -b]`, which is two elements and must not become `[a - b]`. Second, **removing redundant parentheses is not canon-neutral** (`if (isnan(a))||(b<2)` → `if isnan(a) || b < 2` fails), so keep every parenthesis the author wrote. That is why `generate_frame.m`'s `while (... || (...))` keeps its outer parentheses.

**Line-length exceptions.** One: `generate_frame.m:52`, 111 characters, the commented-out `%[X,Y]=meshgrid(...)` line (triage row T1). Reflowing it would mean editing the block itself, which waits for Stage 3 to act on its verdict. Every other line in the three files is 100 characters or fewer. The former long lines (the `function` line, the CPU `meshgrid` call, the pixel offset in `pixel_to_complex.m`) were broken with `...`.

**Deliberately left alone in Part A.** `pixel_to_complex.m` reuses its argument `pixel_coords` for the offset from the centre in complex-plane units. Splitting that into a second name would be a real AST change: the reverse-rename check would map both names back to one and could pass an edit that reads a variable before it is assigned. So it stays as it is, with a comment saying so. The shared grid helper in O2.3 removes the line anyway. `min_depth` is unused on the CPU path, and `generate_frame` is called with six arguments from both drivers; the header says so, and nothing changed. The `nanmin` calls (3 `checkcode` messages) and the `global` (1) are O2.5 and O2.2. The missing `;` after both `mp.Digits(...)` calls is Stage 2 and is noted in 0.2.1.

**Commented-out code.** One block in these three files, `generate_frame.m:52` (was L22), triaged as **superseded** in section 3.1.4, row T1. `escape_depth.m`'s `z=z^2+z0` sat in its prose header, not in code, and `pixel_to_complex.m` has none. Nothing was deleted.

**New findings, recorded and not acted on.** 🟡 B3.4: the GPU path cannot take a multiprecision frame (latent behind B2.4). 🟡 S3.3: the CPU loop rescans the whole frame with `nanmin` twice per iteration, though the minimum is fixed from the first escape. Stage 2 candidate: the missing `;` on `mp.Digits`, noted in 0.2.1. No new organizational item.

**Baseline.** HEAD (`d5625eb`), tree clean before the tranche. Every tracked `.m` file was copied out with `git show HEAD:<path>` into a scratch directory outside the repo. All 19 tracked `.m` files were checked, each against its own HEAD copy, with the rename map for that file. The edited files are LF in the working copy, as the index holds. `mandelbrot.m` was CRLF in the working copy before the tranche (`core.autocrlf=true`) and stays CRLF; the edit preserved its bytes apart from the renamed tokens. Each map passed `assert_rename_bijection` inside `check_stage1`. The maps: `generate_frame.m` `{'depth_map','D'; 'x_grid','X'; 'y_grid','Y'; 'c_grid','C'; 'pixel_idx','I'; 'escaped','I_esc'}`; `escape_depth.m` `{'x','x0'; 'y','y0'; 'c','z0'}`; `explore_click.m` `{'depth_map','D'; 'zoom_rect_frac','magrect_frac'}`; `explore_mouse_move.m` `{'zoom_rect','magrect'; 'zoom_rect_size','magrect_size'; 'zoom_rect_width','magrect_width'; 'zoom_rect_height','magrect_height'}`; `show_frame.m` `{'app_mode','mode'; 'zoom_rect','magrect'}`; `mandelbrot.m` and `mandelbrot_gui.m` `{'app_mode','mode'; 'zoom_rect_frac','magrect_frac'; 'zoom_rect_size','magrect_size'}`; every other file `{}`. In every map, no new name occurs anywhere in the old file.

Verbatim checker output, MATLAB R2024a (24.1.0.2537033), `run_step2_check` (a scratch driver that calls `check_stage1(old, new, renames)` per tracked file; columns are the result, the file, the size of its rename map), followed by the golden replay:

```
1     createColormapDropdown.m              0 renames
1     escape_depth.m                        3 renames
1     explore_click.m                       2 renames
1     explore_mouse_move.m                  4 renames
1     generate_frame.m                      6 renames
1     mandelApp.m                           0 renames
1     mandelbrot.m                          3 renames
1     mandelbrotApp.m                       0 renames
1     mandelbrot_gui.m                      3 renames
1     mandelbrot_parallel_test.m            0 renames
1     mat2im.m                              0 renames
1     pixel_to_complex.m                    0 renames
1     show_frame.m                          2 renames
1     simple_gui/simple_gui.m               0 renames
1     simple_gui/simple_gui2.m              0 renames
1     tools/assert_rename_bijection.m       0 renames
1     tools/canon.m                         0 renames
1     tools/check_stage1.m                  0 renames
1     tools/golden_harness.m                0 renames
check_stage1: 19 of 19 files pass
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

Negative controls, to show the check is live: `check_stage1` with an empty rename map returns `0` for both `generate_frame.m` and `mandelbrot_gui.m` against their HEAD copies. `checkcode` message counts, before → after: `generate_frame.m` 3 → 3 (the three `nanmin` messages), `escape_depth.m` 0 → 0, `pixel_to_complex.m` 1 → 1 (the `global`). Stage 1 changes no code, so no message could go away. `help escape_depth` and `help pixel_to_complex` print the new blocks and stop before the copyright lines.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 3 — explore-mode callbacks</h5></summary>

<div style="margin-left:1.5em">

Tranche 0.1.3: `explore_click.m`, `explore_mouse_move.m` and `show_frame.m` got the full Stage 1 treatment, applying the conventions settled in step 2 without changing any of them: headers in the `generate_frame.m` shape (summary, signature, prose, `Inputs` / `Output` saying `none`, a `Globals` block, `See also`), formatting per skill step 2b, file-local renames, and triage of the one commented-out block.

**Renames applied.** `explore_click.m`: `D_sub` → `depth_sub`, as step 2 announced. `show_frame.m`: the anonymous-function parameter `obj` → `src` in both callbacks, to match the GUI convention; `event` was already right. `explore_mouse_move.m` needed none (`coords`, `left`, `top`, `zoom_rect_width`, `zoom_rect_height` are clear and snake_case). No global was renamed. `pixel_coords`, `top_left` and `bottom_right` were kept. The `frame` argument of `show_frame` was kept too: it is a generic one-word name that says what it is, and `depth_map` is a global in the neighbouring files, so reusing it for an argument would blur the two.

**Formatting.** Spacing, 4-space indent and `[0, 0, 0]`-style bracket commas as in step 2; trailing whitespace removed, blank lines kept as block separators. `explore_click.m` ended without a final newline and `explore_mouse_move.m` and `show_frame.m` without a closing `end` for the function; the `end` was added to those two, which step 2 showed to be canon-neutral, and every file now ends in exactly one newline. The long `global` line and the `generate_frame` call in `explore_click.m` were broken with `...` and a 4-space hanging indent. All parentheses were kept. The missing semicolons at the two `min_depth = ...` lines in `explore_click.m` and the one on `explore_mouse_move()` in `show_frame.m` are left as found; they are Stage 2 items. The commented-out line keeps its `%code` form and still says `D`, per the step 2 decision. Files stay LF.

**Line-length exceptions.** None: no line in the three files is over 100 characters.

**Header content, as found.** The headers state current behaviour, including three quirks: in gpu mode `min_depth` is echoed to the command window (the missing semicolons); in cpu mode `explore_click` never assigns `min_depth`, so the `generate_frame` call fails (already B2.2); and `explore_mouse_move` passes the whole 2-by-3 `CurrentPoint` matrix to `pixel_to_complex` (new B2.22). `show_frame` documents that movie mode clears only the mouse-move callback (already B2.15).

**Commented-out code.** One block in these files, `explore_click.m:54`, triaged as **superseded** in section 3.1.4, row T2. `explore_mouse_move.m` and `show_frame.m` have none. Nothing was deleted or edited.

**New findings, recorded and not acted on.** 🟠 B2.22: the mouse-move readout takes the imaginary part from the wrong element of `CurrentPoint`, because the whole matrix is passed to `pixel_to_complex` and indexed linearly (display only; `explore_click` passes the right two elements). No new Stage 2 candidate (the missing semicolons were already in 0.2.2), no optimization, no organizational item.

**Baseline.** HEAD (`c7636e8`), tree clean before the tranche. The three files were copied out with `git show HEAD:<path>` into a scratch directory outside the repo and each checked against its own copy. Rename maps, as `{new, old}`: `explore_click.m` `{'depth_sub','D_sub'}`; `explore_mouse_move.m` empty; `show_frame.m` `{'src','obj'}`. No new name occurs in the old file of its map.

Verbatim checker output, MATLAB R2024a (24.1.0.2537033), from a scratch driver that calls `check_stage1(old, new, renames)` per file (columns are the result, the file, the size of its rename map), then `checkcode` message counts before → after, a negative control, and the golden replay:

```
1     explore_click.m              1 renames
1     explore_mouse_move.m         0 renames
1     show_frame.m                 1 renames
check_stage1: 3 of 3 files pass
checkcode explore_click.m: 3 -> 3
checkcode explore_mouse_move.m: 1 -> 1
checkcode show_frame.m: 2 -> 2
negative control (empty map, explore_click): 0
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

Stage 1 changes no code, so no `checkcode` message could go away. The negative control shows the check is live: with an empty map, the `D_sub` → `depth_sub` edit is caught.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 4 — user-facing drivers</h5></summary>

<div style="margin-left:1.5em">

Tranche 0.1.4, the last Stage 1 tranche: `mandelbrot.m` (a script) and `mandelbrot_gui.m` (a function with nested callbacks) got the full Stage 1 treatment under the conventions of steps 2 and 3: headers in the `generate_frame.m` shape, formatting per skill step 2b, file-local renames, and triage of every commented-out block (twelve, rows T3–T14). No global was renamed and no statement was reordered.

**Headers.** `mandelbrot.m` opens with a script help block: summary, usage line, prose, a `Parameters, set at the top of the script` block giving each parameter's units (it is a script, so these are its real inputs), then `Inputs` / `Output` saying `none`, `Globals`, and `See also`. `mandelbrot_gui.m` has its help block straight after `function mandelbrot_gui`, listing each control and what its nested callback does as written, then `Inputs` / `Output`, a `Globals` block with every global it declares, and `See also`. Both describe current behaviour, quirks included: in the script, the `generate_frame` calls that pass `max_depth` one slot early (B2.1) and the never-set `cmap` in movie mode (B2.8); in the GUI, the stray figure the early `colormap` call opens (B2.12), the colour buttons that cannot work (B2.6, B2.13), the resolution menu's `[height width]` order (B2.14), and the five callbacks that do not exist (B2.13). Each nested callback has a one-line `%` heading just above its `function` line, at the nested function's indent.

**Decision, binding: no comment may precede a function file's `function` line.** A probe in R2024a showed that `help` prints a comment block that comes before the `function` line in place of the help block after it. `mandelbrot_gui.m` began with seven comment lines (T6–T8 and two prose lines), so `help mandelbrot_gui` would have shown commented-out code. They were moved, unchanged apart from a 4-space indent, to the top of the function body, after the help block and a blank line; `help mandelbrot_gui` now prints the help block and stops before them. Moving comments is canon-neutral, and moving a block is not deleting it, so the triage rows give both the new and the old position.

**Decision, binding: a variable whose name reaches the output keeps its name in Stage 1.** `display(x)` prints `x = …` using the variable's name, and so does an assignment without a semicolon, so renaming such a variable changes what the user sees, which `check_stage1` cannot detect. That is why `get_color_mode` in `set_color_mode` (passed to `display`) and `frames_written` (assigned without `;` in both movie loops) keep their names, even though `get_color_mode` names a value like a function. The rename of `get_color_mode`, if wanted, goes with O1.2, which deletes the `display` call.

**Renames, and why.** As `{new, old}`. `mandelbrot.m`: `{'video','v'; 'progress_bar','wb_h'}`. `mandelbrot_gui.m`: `{'src','hObject'; 'event','eventdata'; 'cmap_list','cmapList'; 'mode_group','bg'; 'set_app_mode','bg_selection'; 'go_button_callback','go_button_Callback'; 'enter_x_callback','enter_x_Callback'; 'enter_y_callback','enter_y_Callback'; 'menu_item','get_resolution'; 'video','v'}`. `hObject`, `eventdata` and `cmapList` follow the settled GUI convention; `handles` is kept. `v` → `video` because step 2 keeps single letters for mathematical names only, and the same in both files. `wb_h` → `progress_bar` because `wb` is opaque, and `waitbar` itself would shadow the builtin. `bg` → `mode_group` because the GUI has two button groups and `bg` does not say which; its callback `bg_selection` → `set_app_mode`, which is what it does, and it pairs with `set_color_mode` on the other group. The three `*_Callback` nested functions only lose the capital: they stay named after their control, which keeps them findable next to the five dangling callback names in B2.13. `get_resolution` → `menu_item`, because it holds the chosen menu index, not a resolution. Everything else was kept: the control-handle names (`explore_mode`, `color_mode`, `zoom_level`, `go_button`, …) are clear, and every one of them is shared with the nested callbacks, so each rename would have to be checked across all of them for little gain. Every new name was checked: `which(name, '-all')` in R2024a returned nothing for any of them, none occurs anywhere in the old file (asserted by the check driver), and none collides with a variable of the main function, so no nested callback starts sharing a variable it did not share before.

**Formatting.** 4-space indent throughout: the GUI's main body, its nested functions at 4 and their bodies at 8, `case` indented inside `switch`. Every long `uicontrol(...)` / `uibuttongroup(...)` / `figure(...)` call continues with `, ...` and a 4-space hanging indent, not aligned under the parenthesis. Brackets take commas (`[480, 10, 70, 15]`, `[0, 0, 0; colormap(...)]`); `.2`, `.15` and every parenthesis were kept as written, including `switch (menu_item)`. Inline comments sit two spaces after the code. Repeated blank lines were collapsed to one, trailing whitespace and the tabs in the old GUIDE comment removed, and both files end in exactly one newline (`mandelbrot.m` had none). The two long `global` lines and the `generate_frame(...)` calls (172 and 167 characters before) were broken with `...`. Section markers in the GUI were evened to `%%%%%% text %%%%%%`; the author's comment wording was kept, apart from fixing "Assign the a name" and turning the inline note on `set_resolution` into `% TODO: fix default case for resolution`.

**Prose vs commented-out code.** The GUIDE block that sat above the first-frame `if` (`% hObject handle to the selected object in uibuttongroup1`, `% eventdata structure with the following fields`, …, `% handles structure with handles and user data (see GUIDATA)`) is documentation of callback arguments, not code, so it was classed as prose and not triaged. It was rewritten for the new argument names, and to say what is true here: `handles` is never supplied, because a callback set as a function handle gets only `src` and `event`. It was moved down next to the nested callbacks it describes. Also prose, not triaged: `%%% Turn off default figure menu properties %%%` and `% Mandelbrot set explorer` (headings of the T7/T8 lines), the `%%%%%% mandelbrot.m code %%%%%%` markers, and the old `% Mandelbrot set explorer` first line of `mandelbrot.m`, replaced by its help block. A comparison of every comment line in the old and new files (whitespace ignored) shows that only these prose lines changed; every commented-out code line is still present, byte-for-byte apart from indentation and trailing whitespace.

**Line-length exceptions.** None. The longest line is 98 characters (`mandelbrot_gui.m:311`).

**Deliberately left alone.** Missing semicolons (`figure(...)` in the script, `frames_written = frames_written + 1` in both loops, `tic`, `toc`, `writeVideo`, `movegui`, the `show_frame(...)` calls) are Stage 2; `frames_written` is already in 0.2.3. `display(get_color_mode)` is O1.2. The `'Preliminary Mandelbrot App'` window title is a string literal (new O3.4). The commented-out blocks keep their old spellings (`enter_x_Callback` in T10, `plus_i_text.Units='normalized'` in T11).

**Commented-out code.** Twelve blocks, rows T3–T14 in section 3.1.4: `mandelbrot.m` T3 (superseded), T4 (scaffolding), T5 (unfinished); `mandelbrot_gui.m` T6 (superseded), T7 (alternative), T8 (superseded), T9 (superseded), T10 (superseded), T11 (alternative), T12 (scaffolding), T13 and T14 (unfinished). Nothing was deleted or converted.

**New findings, recorded and not acted on.** 🟠 B2.23: going back from Movie to Explore never hides the zoom-level and movie-time boxes. 🟠 B2.24: those two boxes are black text on black. 🟡 O3.4: the window title still says "Preliminary". No new optimization; no new Stage 2 candidate beyond those already in 0.2.3.

**Baseline.** HEAD (`bf2c5ec`), tree clean before the tranche. Both files were copied out with `git show HEAD:<path>` (LF, as the index holds) into a scratch directory outside the repo, and each was checked against its own copy. `mandelbrot.m` was CRLF in the working copy; it is now written LF, and the index stays LF (`core.autocrlf=true`). The first run of the check failed on `mandelbrot_gui.m`: a diff of the two canonical forms showed only `v` against `video`, because the driver's GUI map lacked the `{'video','v'}` row that the edit had used. With the row added the check passes; nothing in the file changed between the runs.

Verbatim checker output, MATLAB R2024a (24.1.0.2537033), from a scratch driver (`run_step4_check`) that asserts no new name occurs in the old file, then calls `check_stage1(old, new, renames)` per file (columns are the result, the file, the size of its rename map), then `checkcode` message counts before → after, the negative controls, and the golden replay:

```
1     mandelbrot.m         2 renames
1     mandelbrot_gui.m     10 renames
check_stage1: 2 of 2 files pass
checkcode mandelbrot.m: 8 -> 8
checkcode mandelbrot_gui.m: 37 -> 37
negative control (empty map, mandelbrot.m): 0
negative control (empty map, mandelbrot_gui.m): 0
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

Stage 1 changes no code, so no `checkcode` message could go away. (Section 2's 38 for the GUI was measured before step 0.1.2; HEAD had 37 before this tranche.) The negative controls show the check is live: with an empty map, the renames in each file are caught. `help mandelbrot` and `help mandelbrot_gui` print the new help blocks. With this tranche every 0.1 item is ticked, so Stage 1 is done.

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h4 style="display:inline; margin:0; font-size:0.98em">3.1.4 Commented-out code — triage verdicts</h4></summary>

<div style="margin-left:1.5em">

One row per block, added as each stage 1 tranche reaches the file it's in. Filled in by reading the surrounding code, not the git history. Verdicts: *superseded* → delete; *scaffolding* → delete or promote to a real debug flag; *alternative* → keep, but convert into a documented option or a note in the header docs; *unfinished* → keep, rewritten as a prose TODO; *unknown* → leave exactly as is. **Unknown is the default whenever the evidence runs out.** Acting on a verdict is stage 3 (O1.5), never done here.

| block | file:lines | tranche | what the surrounding code says it was for | verdict |
|---|---|---|---|---|
| T1 | `generate_frame.m:52` (was L22), 1 line: `%[X,Y]=meshgrid(linspace(mp(left),mp(right),resolution(1)),linspace(mp(top),mp(bottom),resolution(2)));` | 0.1.2 | The same CPU grid as the live `meshgrid` line directly above it, with every bound wrapped in `mp(...)`. The variable-precision block at the top of the function now converts `center` and `width` to `mp` whenever the width is below 1e-11, so at deep zoom `left`/`right`/`top`/`bottom` are already `mp` and the live line makes exactly the call this one would; above the threshold this line would force multiprecision where `double` suffices. It is the earlier always-`mp` form of the grid, replaced by the conditional conversion. | **superseded** — by the variable-precision block (`if log10(width) < -11 ... end`) at the top of `generate_frame` together with the live `meshgrid` line above it — deleted in O1.5 |
| T2 | `explore_click.m:54`, 1 line: `%D=D*depth_levels/max(D(:))+1;` | 0.1.3 | `D` is the old name of `depth_map`. The line rescales the depths into the range 1 to depth_levels + 1 before drawing. The live code does not need that: `generate_frame` already limits iteration to `depth_levels` past the shallowest escape, and `show_frame` builds a colormap with one row per distinct value in the frame (black first, then `hot`), so the colour index follows the data and no normalisation step is wanted. The line is the earlier, fixed-range way of mapping depths to colours. | **superseded** — by the per-distinct-value colormap in `show_frame` (`colormap([0, 0, 0; colormap(hot(numel(unique(frame(:))) - 1))])`) together with the adaptive cap in `generate_frame` — deleted in O1.5 |
| T3 | `mandelbrot.m:68`, 1 line: `%global location` | 0.1.4 | A second `global` declaration of `location`, just after the figure is made. The live `global` line at the top of the script already declares `location` (and assigns it `center`), so this line would add nothing. | **superseded** — by the live `global center location ...` line at the top of `mandelbrot.m` — deleted in O1.5 |
| T4 | `mandelbrot.m:89`, 1 line: `%zoom_iter` | 0.1.4 | A bare loop index with no semicolon, first line of the `parfor` body: uncommented, it would print each frame's index from the workers. A debug print, not part of the movie logic. | **scaffolding** — deleted in O1.5 |
| T5 | `mandelbrot.m:94-95`, 2 lines: `%disp(frames_written)`, `%waitbar(frames_written/n_zooms)` | 0.1.4 | Progress reporting for the movie loop. The live code creates `progress_bar = waitbar(0, 'Creating movie...')` before the `parfor` and closes it after, but nothing ever advances it; these lines were the attempt, printing the count and moving the bar from inside the loop. Neither can work there: `frames_written` is a `parfor` reduction variable, so its running total is not available inside the loop, and a worker cannot update the client's waitbar. The idea was never completed; O2.7 (`parallel.pool.DataQueue`) is the working form of it. | **unfinished** — fold into O2.7 as its TODO — the block went with `mandelbrot.m`, deleted whole in O2.1 per Q3; O2.7 carries the TODO — realised in O2.7: GO!'s waitbar, updated by `write_movie` after each block of frames (per block rather than through a `DataQueue`, so no toolbox is needed), with a Cancel button |
| T6 | `mandelbrot_gui.m:65` (was L1), 1 line: `% global show_x_center show_y_center current_center pick_center enter_x enter_y go_button;` | 0.1.4 | A `global` declaration of UI handles, from when the callbacks could not see the main function's variables. Now the callbacks are nested functions that share the main workspace, so `go_button` needs no global, and the live `global` line declares `show_x_center` / `show_y_center` (which `explore_mouse_move.m` reads). `current_center`, `pick_center`, `enter_x` and `enter_y` occur nowhere in live code (the last two only in T10). Moved below the help block in this tranche, see the findings log. | **superseded** — by the live `global` line in `mandelbrot_gui` together with nested-function scoping — deleted in O1.5 |
| T7 | `mandelbrot_gui.m:69` (was L5), 1 line: `% set(0,'DefaultFigureWindowStyle','normal');` | 0.1.4 | Copied with T8 from the head of `mandelbrot.m`, under the prose lines `%%% Turn off default figure menu properties %%%` and `% Mandelbrot set explorer` (prose, not code). Its job, forcing an undocked window so the figure's `Position` holds, is done by nothing live in the GUI: B2.12 records that the position is ignored under a docked default, and its fix sets `'WindowStyle', 'normal'` on the app's own figure instead of the root default. | **alternative** — the session-wide way of getting a normal window; superseded once B2.12's per-figure fix lands, until then keep the reason as prose — converted in O2.8: the line and its two prose headings are gone, and the comment above the `figure` call says an earlier version set this as a root default and it is now set on the app's own figure |
| T8 | `mandelbrot_gui.m:70-71` (was L6-7), 2 lines: `% set(0,'DefaultFigureMenu','none');`, `% clear variables` | 0.1.4 | The rest of the `mandelbrot.m` script head. The menu bar is already turned off per figure by `'MenuBar', 'none'` in the live `figure(...)` call, and `clear variables` has nothing to clear at the top of a function, whose workspace starts empty. | **superseded** — by `'MenuBar', 'none'` in the `figure` call, and by function scoping — deleted in O1.5 |
| T9 | `mandelbrot_gui.m:124-128` (was L66-70), 5 lines: `% color_mode =uicontrol(fig,... 'Style','popupmenu' ... 'String',{'Bright','Smooth'}, ... 'Callback',@set_color_mode);` | 0.1.4 | A popup menu version of the colour-mode control. The live code just above it builds the same control as the `color_mode` button group with bright/smooth radio buttons: same variable name, same `@set_color_mode` callback, and the radio buttons kept this popup's `[480 10 70 15]` position, which is why they sit outside their group (B2.13). `set_color_mode` still compares against this popup's capitalised `'Bright'` / `'Smooth'` labels (B2.6). | **superseded** — by the live `color_mode` uibuttongroup and its two radio buttons — deleted in O1.5 |
| T10 | `mandelbrot_gui.m:138-146` (was L80-88), 9 lines: `% enter_x = uicontrol(fig,... 'Style','edit' ...` and `% enter_y = ...`, callbacks `@enter_x_Callback` / `@enter_y_Callback` | 0.1.4 | Separate edit boxes for typing the movie centre, at `[288 10 70 15]` and `[400 10 70 15]`. The live Movie case of `set_app_mode` instead turns the `show_x_center` / `show_y_center` readouts, at those same two positions, into edit boxes and gives them the same two callbacks (now `enter_x_callback` / `enter_y_callback`; the block still spells the old names, since commented-out code is not edited). | **superseded** — by the Movie case of `set_app_mode`, which reuses the readouts as edit boxes — deleted in O1.5 |
| T11 | `mandelbrot_gui.m:241-263` (was L185-207), 23 lines: `% color_mode.Units = 'normalized';` through `% gpu_mode.Units = 'normalized';` | 0.1.4 | The prose above says "Change units to normalized so components resize automatically"; the live code does it only for `fig` and `mode_group`, and these lines would do it for every other control. So the purpose is clear: a layout that scales with the window instead of fixed pixel positions. Why it was switched off is not recoverable. Two lines (`enter_x`, `enter_y`) name controls that exist only in T10, so the block would error if restored as it stands. | **alternative** — the resizable layout; convert to a prose note (or an option) when O2.1 rebuilds the layout — converted in O2.8 to a prose note in the header's Layout paragraph: superseded by B2.27's fixed pixel layout, sized to the frame; the 23 lines are gone |
| T12 | `mandelbrot_gui.m:343` (was L282), 1 line: `%zoom_iter` | 0.1.4 | The same bare loop-index print as T4, in the GUI's copy of the movie loop. | **scaffolding** — deleted in O1.5 |
| T13 | `mandelbrot_gui.m:375-382` (was L309-316), 8 lines: `%     function @set_zoom_level` … `%     function @set_movie_time` … | 0.1.4 | Empty stubs for the callbacks the live `zoom_level` and `movie_time` edit boxes name; neither function exists, so those boxes error when used (B2.13). `function @name` is not even valid syntax. A plan for two callbacks, never written. | **unfinished** — rewrite as a prose TODO, or drop when B2.13 is fixed — dropped in B2.13, which implemented the callbacks |
| T14 | `mandelbrot_gui.m:399-410` (was L332-343), 12 lines: `%     function set_color_map` … `%     function enter_color_levels` … `%     function enter_max_depth` … | 0.1.4 | The same, for the callbacks the live `color_map` popup, `color_levels` box and `max_depth_input` box name (B2.13). Empty bodies. | **unfinished** — rewrite as a prose TODO, or drop when B2.13 is fixed — dropped in B2.13, which implemented the callbacks |

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.2 · Stage 2 · Hygiene</h3></summary>

<div style="margin-left:1.5em">

**Coverage gaps found while extending the golden harness, and their resolutions:**

- `mandelbrot.m`, `mandelbrot_gui.m`, and the explore callbacks have no entry point that runs without a live figure, and every launch path is broken until Stage 4: pattern-check only, no runtime golden check (section 1).

**Per-tranche work log:**

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 1 — compute core</h5></summary>

<div style="margin-left:1.5em">

Tranche 0.2.1: `generate_frame.m`, `escape_depth.m`, `pixel_to_complex.m`. Item 0.2.0 (extend the golden harness to every tranche with a callable entry point) is satisfied by the existing harness, which already covers exactly these three files; the other five files have no entry point that runs without a live figure (section 1), so it needed no change and is ticked here.

**Pattern 1, missing suppressing semicolons: two hits, both fixed.** `generate_frame.m:33` and `:35`, the two `mp.Digits(...)` calls, gained a `;` in front of their trailing comment. Nothing else displays: every other statement in the three files already ends in `;`, and there is no `tic` / `toc` / output-less call. **Pattern 2, `find` to logical indexing: none found.** `find(` occurs in none of the three files; the loop already uses the logical mask `escaped`. **Pattern 3, unpreallocated growth in a loop: none found.** The CPU loop in `generate_frame.m` only shrinks `pixel_idx`, `z` and `c` (`x(escaped) = []`) and writes into the preallocated `depth_map`; `escape_depth.m` is scalar; `pixel_to_complex.m` has no loop. **Pattern 4, unused assignments flagged by `checkcode`: none found.** The messages are the three `NANMIN` at `generate_frame.m:63` (twice) and `:88`, and the `GVMIS` at `pixel_to_complex.m:21`, none an unused-assignment message (`NASGU`); `escape_depth.m` is clean. The unread `min_depth` input on the CPU path is documented in the header and is a signature matter (Stage 3), not an assignment.

**Canonical-diff evidence.** Baseline: HEAD (`a1e7d18`), each file copied out with `git show HEAD:<path>` into a scratch directory outside the repo; `canon(old)` and `canon(new)` were written to files and compared with `diff`. `escape_depth.m` and `pixel_to_complex.m` have identical canonical forms. `generate_frame.m` differs in exactly two lines, each a `;` insertion:

```
4c4
<             mp.Digits( 34 )
---
>             mp.Digits( 34 );
6c6
<             mp.Digits( ceil( abs( log10( width ) ) ) + 3 )
---
>             mp.Digits( ceil( abs( log10( width ) ) ) + 3 );
```

**Golden output.** The harness's frames are all wider than 1e-11, so none reaches the multiprecision block; the two edited lines are verified by the canonical diff above, not by runtime. Everything around them is unchanged. Verbatim, MATLAB R2024a (24.1.0.2537033):

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**New findings.** None; no new bug, optimization or organizational item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 2 — explore-mode callbacks</h5></summary>

<div style="margin-left:1.5em">

Tranche 0.2.2: `explore_click.m`, `explore_mouse_move.m`, `show_frame.m`. None has a callable entry point without a live figure, so this tranche is verified by pattern check and canonical diff only; the golden replay below is a regression guard on the unchanged compute core, not evidence about these files.

**Pattern 1, missing suppressing semicolons: two hits, both fixed.** `explore_click.m:41` and `:43`, the two `min_depth = ...` lines, gained a `;`. `min_depth` is read later (passed to `generate_frame`), so the print was debug output, not the file's only way to show a value. Checked and not targets: `show_frame.m:32`, `explore_mouse_move()` with no `;`, calls a function with no output, so it displays nothing; every other statement in the three files already ends in `;`. Because the print is gone, the `explore_click.m` help block no longer says it "echoes it to the command window" and the sentence was removed (a comment-only edit, invisible to `canon`). **Pattern 2, `find` to logical indexing: none found.** No `find(` in the three files. **Pattern 3, unpreallocated growth in a loop: none found.** None of the files contains a loop. **Pattern 4, unused assignments flagged by `checkcode`: none found.** The messages are one `GVMIS` per file (`explore_click.m:32`, `explore_mouse_move.m:24`, `show_frame.m:24`) and `IMRECT` at `show_frame.m:31`; no `NASGU`, and the two `NOPRT` messages at `explore_click.m:41` and `:43` (3 messages before, 1 after) are exactly pattern 1.

**Canonical-diff evidence.** Baseline: HEAD (`64d0a5d`, the previous tranche's commit), each file copied out with `git show HEAD:<path>` into a scratch directory outside the repo. `explore_mouse_move.m` and `show_frame.m` have identical canonical forms. `explore_click.m` differs in exactly two lines, each a `;` insertion:

```
10c10
<             min_depth = min( exp( depth_sub( : ) ) - 1 )
---
>             min_depth = min( exp( depth_sub( : ) ) - 1 );
12c12
<             min_depth = min( depth_sub( : ) )
---
>             min_depth = min( depth_sub( : ) );
```

**Golden output.** Verbatim, MATLAB R2024a (24.1.0.2537033):

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**New findings.** None.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Step 3 — user-facing drivers</h5></summary>

<div style="margin-left:1.5em">

Tranche 0.2.3: `mandelbrot.m` and `mandelbrot_gui.m`. Neither has a callable entry point without a live figure (and every launch path is broken, B2.1–B2.8), so this tranche is verified by pattern check and canonical diff only; the golden replay below is a regression guard on the unchanged compute core.

**Pattern 4, unused assignments flagged by `checkcode`: one hit, fixed.** `frames_written = 0;` and `frames_written = frames_written + 1` (no `;`) in both movie loops were deleted: `mandelbrot.m:82` and `:93`, `mandelbrot_gui.m:337` and `:347`. In the GUI `checkcode` flagged them: `347: NASGU Value assigned to variable might be unused.` and `347: PFRUS The reduction variable 'frames_written' might not be used after the PARFOR loop.` (37 messages before, 35 after; both gone). In the script `checkcode` is silent, because a script's variables stay in the base workspace, but the variable is never read in live code: its only other mentions are in the commented-out block T5 (`%disp(frames_written)`, `%waitbar(...)`, left alone as an *unfinished* verdict). Deleting both statements also removes the only `parfor` reduction variable in either loop, so both loops now write only sliced output. The `mandelbrot.m` help block said the script "prints frames_written after every frame"; that sentence was trimmed to the elapsed time (comment-only, invisible to `canon`). **Not deleted: 15 other `NASGU` messages in `mandelbrot_gui.m`** (lines 99, 104, 114, 119, 153, 163, 178, 184, 193, 198, 204, 209, 215, 220, 226): the handle variables `explore_mode`, `movie_mode`, `color_mode_bright`, `color_mode_smooth`, `plus_i_text`, `zoom_level_text`, `resolution_input`, `resolution_text`, `color_map`, `color_map_text`, `color_levels`, `color_levels_text`, `max_depth_input`, `max_depth_text`, `gpu_mode`. Their right-hand sides are `uicontrol(...)` calls whose side effect, creating the control, is the point, so removing the assignment would turn `x = uicontrol(...)` into `uicontrol(...)`: a rewrite of the line rather than the deletion of a provably unused statement, outside the whitelist. Several names are also what the commented-out block T11 (verdict *alternative*) refers to. Recorded as 🟡 O3.5, not acted on.

**Pattern 1, missing suppressing semicolons: no suppression needed; one deliberate print documented.** `mandelbrot.m:97` `toc` has no `;` on purpose, since it prints the elapsed time and nothing else does: a comment saying so was added (`toc  % no semicolon on purpose: prints the elapsed time`). Checked and not targets, because none displays anything with no output requested: `figure(...)`, `show_frame(...)` and `show_frame(generate_frame(...))` calls (the function has no output), `tic`, `writeVideo(video, frames)`, `close(progress_bar)`, `movegui`, `open(video)`. The two `frames_written = ...` lines without `;` went with pattern 4. `mandelbrot_gui.m:349` `toc;` already has a `;`, so it suppresses the elapsed time that the script prints; a difference between the two files, noted here and not changed. `display(get_color_mode);` carries a `;` and is O1.2. **Pattern 2, `find` to logical indexing: none found.** No `find(` in either file. **Pattern 3, unpreallocated growth in a loop: none found, with one judged non-target.** `frames(zoom_iter) = im2frame(...)` in both `parfor` loops (`mandelbrot.m:90`, `mandelbrot_gui.m:342`) is a sliced output indexed by the loop variable, the standard `parfor` form that MATLAB itself allocates; `checkcode` raises no `AGROW`; and preallocating it would mean building a struct array with `im2frame`'s field layout by hand, which no runtime check here can verify. No other loop grows an array.

**Canonical-diff evidence.** Baseline: HEAD (`0c6e9a9`, the previous tranche's commit), each file copied out with `git show HEAD:<path>` into a scratch directory outside the repo; `canon(old)` and `canon(new)` compared with `diff`. Every differing line is an unused-assignment deletion; there is no other difference, so the added `toc` comment (invisible to `canon`) and the help-text edit changed nothing:

```
--- mandelbrot
25d24
<     frames_written = 0;
33d31
<         frames_written = frames_written + 1
--- mandelbrot_gui
81d80
<         frames_written = 0;
88d86
<             frames_written = frames_written + 1
```

**Golden output.** Verbatim, MATLAB R2024a (24.1.0.2537033):

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**New findings.** 🟡 O3.5 (see section 0.3). `mandelbrot_gui.m`'s `toc;` suppresses the elapsed time that `mandelbrot.m`'s `toc` prints; not recorded as a bug, as it only affects what is printed to the console. No new bug or optimization.

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.3 · Stage 3 · Organize</h3></summary>

<div style="margin-left:1.5em">

Fills in as each stage 3 item (section 0.3) is actually done. Commented-out code was already triaged in stage 1 (section 3.1.4) — this log only records what was actually deleted or converted as a result, citing the verdict row it acted on.

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O1.1 — delete dead and prototype files</h5></summary>

<div style="margin-left:1.5em">

Item O1.1, done with `git rm`, deleting rather than archiving, since git history keeps the files.

Deleted: `simple_gui/simple_gui.m`, `simple_gui/simple_gui2.m`, `simple_gui/simple_gui.fig`, `mandelApp.m`, `mandelApp.fig`, `mandelbrotApp.m`, `mandelbrotApp.fig`, `createColormapDropdown.m`, `mandelbrot_parallel_test.m`. `mat2im.m` was left alone (O1.3).

Grep before deleting: `git grep -n -I` over every tracked file, excluding this plan and the files being deleted, for each of `simple_gui`, `simple_gui2`, `mandelApp`, `mandelbrotApp`, `createColormapDropdown` and `mandelbrot_parallel_test` returned no hits. Nothing in the nine remaining `.m` files, `tools/`, or `README.md` refers to any deleted function. The only remaining mentions are in this plan.

`checkcode` over the 13 remaining `.m` files (9 at the root, 4 in `tools/`) produced no undefined-function or unresolved-name message.

Closed by the deletion with no code change: B2.17, B2.18, B2.19, B2.20, B3.3.

Golden replay (MATLAB R2024a), verbatim:

```
golden_harness replay: all 12 entries identical
```

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O1.2 — remove debug display</h5></summary>

<div style="margin-left:1.5em">

Item O1.2: deleted the single statement `display(get_color_mode);` from the nested callback `set_color_mode` in `mandelbrot_gui.m`. Nothing else in the callback was touched; its other bugs (B2.6) stay for Stage 4. The file had no help text mentioning the display, so there was nothing to trim.

Canonical diff (`canon` of `git show HEAD:mandelbrot_gui.m` copied outside the repo, versus `canon` of the new file), MATLAB R2024a, verbatim `diff old new`:

```
105d104
<         display( get_color_mode );
```

Golden replay (MATLAB R2024a), verbatim:

```
golden_harness replay: all 12 entries identical
```

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O1.3 — third-party code</h5></summary>

<div style="margin-left:1.5em">

Item O1.3, done. Three changes: `mat2im.m` (File Exchange, Rob Campbell 2009) is replaced by a new project-owned helper `depth_to_rgb.m` at both its call sites and deleted with `git rm`; and `escape_depth.m` no longer carries any MathWorks text. Both were meant to be output-preserving, and the golden reference was not recaptured.

**Call sites, and why the list is exhaustive.** A case-sensitive grep for `mat2im` over every file in the working tree, `.git/` excluded, found it only in `mat2im.m` itself, this plan, and three places in live code: the `parfor` movie loop in `mandelbrot.m`, the `parfor` movie loop in `go_button_callback` in `mandelbrot_gui.m`, and `mandelbrot.m`'s help text, which said the movie frames are coloured "with mat2im". No string reference (`feval`, `str2func`, `exist`) exists, and the excluded ancestral files that once might have called it were deleted in O1.1. All three were changed. After `git rm`, the same grep finds `mat2im` only in this plan, and `which('mat2im')` from the repo root returns nothing. The help paragraph in `mandelbrot.m` was reflowed over its last three lines to stay under 90 columns. Records in section 0.4 that name `mat2im` as found (B2.8, B2.9) were left as written.

**The replacement.** `depth_to_rgb(depth_map, cmap)` takes `low` and `high` as the minimum and maximum of `depth_map(:)`, then computes `idx = round((depth_map - low) / (high - low) * (n_colours - 1) + 1)` and returns `reshape(cmap(idx(:), :), [size(depth_map), 3])`. That is `mat2im`'s two-argument path, its default limits, its order of floating-point operations and its rounding, written as one expression with plain indexing. `ind2rgb` and `rescale` are base MATLAB in R2024a (`toolbox/matlab/images`, `toolbox/matlab/datafun`), but neither was used: `rescale` computes the stretch in a different order, so bit-equality would not be guaranteed. `im2uint8`, which the item text suggested, is in the Image Processing Toolbox (`toolbox/images/images`) and would also have quantised to 256 levels whatever the colormap length. The helper starts with `double(depth_map)`. `mat2im` instead adds 1 to any non-double input, a one-based-index shift that cancels in `depth_map - low`, so the two agree on integer, single and logical inputs too, as tested below. The name was checked first: `which('depth_to_rgb', '-all')` was empty. The header follows the exemplar's shape. `checkcode` reports no message.

**Two deliberate differences from `mat2im`, neither reachable with a valid non-constant input.** First, a frame with no range to stretch — every value equal, or every value NaN, so that `high > low` is false — now gets the first colormap row everywhere. `mat2im` computed 0/0 and failed with "Index in position 1 is invalid". This is what closes B2.9. The first row is black in both callers' colormaps, `[0 0 0; hot(n - 1)]`, the colour `mat2im` gives the frame minimum, so a frame that is all one depth looks like the minimum of a normal frame. An all-NaN frame is not hypothetical: on the GPU path with `min_depth` 0, two of the four test frames (the 1e-6 and 1e-4 wide ones) came back all NaN, because the depth cap is then only `depth_levels` (B1.2). Second, `mat2im` takes the colormap length as `length(cmap)`, which is 3 for a colormap with one or two rows, so it errors on those; the helper uses `size(cmap, 1)`. A NaN pixel in a frame that does have a range is still an error in both, as before. `generate_frame` replaces NaN with the frame minimum, so this cannot arise from it.

**Equivalence evidence.** A test function compared `mat2im`, run from a copy of `git show HEAD:mat2im.m` in a scratch directory outside the repo, against `depth_to_rgb` with `isequal`, also requiring equal class and size. Arrays: uniform and normal random; random plus a 1e6 offset; a range of 1e-12; integer depths 0–50, 0–5000 and 7–9; a two-valued 2-by-2; log depths `log(randi([0, 300]) + 1)`; negative values; a row and a column vector; values on exact half-steps of the colormap index, to exercise `round`'s ties; `uint8`, `int16`, `single` and logical inputs; and real `generate_frame` output, CPU path, at four frames with log colour off and on, plus the two GPU frames that were not all NaN. Colormaps: `[0 0 0; hot(n - 1)]` for n = 3, 4, 16, 50, 51, 100, 256 and 1000, `jet(64)`, and a `single` copy of the 50-row map. Then the edge cases, one at a time. Output, MATLAB R2024a (24.1.0.2537033), verbatim:

```
generate_frame gpu #3 is all NaN (nothing escaped within the cap): moved to edge cases
generate_frame gpu #4 is all NaN (nothing escaped within the cap): moved to edge cases
non-constant inputs: 27 arrays x 10 colormaps = 270 cases, 270 isequal (class and size too)
last array: generate_frame gpu #2 log1
im2frame of last frame: isequal = 1
constant 5                   mat2im: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
                             depth_to_rgb: every pixel = cmap row 1
scalar                       mat2im: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
                             depth_to_rgb: every pixel = cmap row 1
all NaN                      mat2im: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
                             depth_to_rgb: every pixel = cmap row 1
NaN pixel in non-constant    mat2im: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
                             depth_to_rgb: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
all-NaN GPU frame #4         mat2im: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
                             depth_to_rgb: every pixel = cmap row 1
1-row cmap: mat2im error: Index in position 1 exceeds array bounds. Index must not exceed 1.; depth_to_rgb ok, 1 distinct colours
2-row cmap: mat2im error: Index in position 1 exceeds array bounds. Index must not exceed 2.; depth_to_rgb ok, 2 distinct colours
```

**The callers.** The only change in each movie loop is the function name, so `check_stage1` with the one-row map `{'depth_to_rgb', 'mat2im'}` was run on both callers against their HEAD copies. It returned `1` for `mandelbrot.m` and for `mandelbrot_gui.m`, and `0` for `mandelbrot_gui.m` with an empty map, which shows the check was live. The loops still fail before they reach the helper for the reasons already recorded (B2.1–B2.8), so the equivalence test above, not a movie run, is the evidence that the frames would be identical.

**`escape_depth.m`.** Removed from the file: the MathWorks copyright line, `PARALLELDEMO_GPU_MANDELBROT` from `See also`, and the "Modified by" framing. The authorship line below the help block now credits the two authors, August 2017, and says the kernel began as an adaptation of a MathWorks GPU demo and now shares only the Mandelbrot iteration with it. Little code was left to rewrite. The 2017 modification and tranche 0.1.2 had already replaced the demo's body, which started its count at 1, tested `abs(z) <= 2` in the `while` condition and always returned `log(count)`, with this project's own: a NaN default for points that never escape, a 0-based depth, `break` on escape, and an optional log. The three statements still in common, `c = complex(x, y)`, `z = c` and `z * z + c`, are the iteration itself, and `z = c` must stay until B1.1 is fixed in Stage 4. The help text now says plainly that the kernel starts from `z = c`, while the CPU path starts from `z = 0`, so for most points it reports one iteration fewer (B1.1, still open), and an inline comment on `z = c` points there; a second inline comment says that `depth` stays NaN if the point never escapes. **Decision: the `while` loop stays; a `for iter = 0:max_depth` form was considered and rejected**, because it does not behave identically: in R2024a `0:NaN` is the scalar `NaN`, so a NaN `max_depth` would run the body once where the `while` runs it zero times, and `for` over `0:Inf` warns and caps the iteration count. The function's canonical form is unchanged: `canon` of the new file equals `canon` of `git show HEAD:escape_depth.m`, and `check_stage1` with an empty map returns `1`. `checkcode` reports no message, as before. `help escape_depth` prints the new block and stops before the authorship line.

**`checkcode`, before → after:** `escape_depth.m` 0 → 0; `depth_to_rgb.m` new, 0; `mandelbrot.m` 8 → 8; `mandelbrot_gui.m` 35 → 35 (the same GVMIS, PFGV, NASGU and INUSD messages as before). `mat2im.m`'s one message went with the file.

**Golden output.** The harness covers the kernel through `kernel_log0` / `kernel_log1` (CPU `arrayfun`) and `gpu_frame1`–`gpu_frame3` (GPU `arrayfun`, compiled from `escape_depth`). A GPU was available, so all 12 entries ran. Verbatim, MATLAB R2024a:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**Licence (Q4).** Added a standard MIT `LICENSE` at the repo root, with `Copyright (c) 2017 Abhranil Das and Alicia Downard`, and corrected "Alicia Downer" to "Downard" in the authorship comment of `escape_depth.m` (a comment-only change). A case-insensitive `git grep` for `downer` over all tracked files found only that line and the plan's Q4 answer, which was reworded.

**Closed:** B2.9, by the constant-frame behaviour above. **New findings:** 🟡 B3.5 (see section 0.4), the GUI movie loop's missing `min_depth` on the GPU path, found while reading the call sites. The all-NaN GPU frames are an existing consequence of B1.2, not a new bug. No new organizational item or optimization.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O1.5 — delete superseded and scaffolding blocks</h5></summary>

<div style="margin-left:1.5em">

Item O1.5: deleted the commented-out blocks of section 3.1.4 whose verdict is superseded or scaffolding, nine rows in all. Each block was located by its quoted content, not its recorded line number, and each row's verdict was read in the table first; all nine were superseded or scaffolding, so there was no discrepancy to report.

T1 (superseded): the `%[X,Y]=meshgrid(linspace(mp(left),...` line in `generate_frame.m`, 1 line. T2 (superseded): `%D=D*depth_levels/max(D(:))+1;` in `explore_click.m`, 1 line.

T3 (superseded): `%global location` in `mandelbrot.m`, 1 line. T4 (scaffolding): the bare `%zoom_iter` in the `parfor` body of `mandelbrot.m`, 1 line.

T6 (superseded): the `% global show_x_center ... go_button;` line in `mandelbrot_gui.m`, 1 line, plus the blank line after it. T8 (superseded): `% set(0,'DefaultFigureMenu','none');` and `% clear variables`, 2 lines.

T9 (superseded): the 5-line `% color_mode =uicontrol(...)` popup block, plus the blank line after it. T10 (superseded): the 9-line `% enter_x = ...` / `% enter_y = ...` block, plus the blank line after it. T12 (scaffolding): the bare `%zoom_iter` in the GUI's movie loop, 1 line.

Left in place on purpose: T7 (`% set(0,'DefaultFigureWindowStyle','normal');`) is not part of this item, so the two prose lines above it, `%%% Turn off default figure menu properties %%%` and `% Mandelbrot set explorer`, still introduce a live block and were kept. T5, T11, T13 and T14 are untouched, left for O2.8. The blank lines removed were only those that the deletion would otherwise have doubled.

Commented-line count (lines matching `^\s*%`), before and after: `generate_frame.m` 34 to 33 (T1: 1), `explore_click.m` 29 to 28 (T2: 1), `mandelbrot.m` 51 to 49 (T3 + T4: 1 + 1 = 2), `mandelbrot_gui.m` 155 to 137 (T6 + T8 + T9 + T10 + T12: 1 + 2 + 5 + 9 + 1 = 18). Each difference equals the summed size of the deleted blocks; the total is 22 commented lines, and `git diff --stat` shows 25 deletions, the other 3 being the removed blank lines.

`check_stage1(old, new, {})`, old being `git show HEAD:<file>` copied outside the repo, MATLAB R2024a, verbatim:

```
generate_frame:    1
explore_click:    1
mandelbrot:    1
mandelbrot_gui:    1
```

Golden replay, verbatim:

```
golden_harness replay: all 12 entries identical
```

No call-site search was needed: nothing but comments was removed, so no identifier, signature or live statement changed. No new findings.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.1 — one entry point</h5></summary>

<div style="margin-left:1.5em">

Item O2.1, done per Q3: the classic `figure`/`uicontrol` app `mandelbrot_gui` is the single entry point, and `git rm` deleted `mandelbrot.m` (114 lines) and its test, `tests/test_mandelbrot.m` (120 lines, one test). The GUIDE prototypes were already gone (O1.1). No code statement changed anywhere else; the rest of the diff is comments and help text.

**What the script could do that the GUI cannot**, checked by reading both before deleting. Its explore mode was a subset of the GUI's: the same `generate_frame`, `show_frame`, `explore_click` and `explore_mouse_move` calls, in a figure with no controls and no coordinate readout. Three things went with it, and none was rebuilt here.

First, starting anywhere else. The script's view was set by editing its top: it opened 500x500 at width 1e-11 on `-0.840018751752592 + 0.224304941677260i`, with `zoom_rect_frac` 0.2 and `depth_levels` 50. The GUI always opens at 1100x600 and width 5 on `-0.840018751752590 + 0.224304941677271i`, the same point to about 1e-14, with `zoom_rect_frac` 0.1. Clicking reaches widths of 5e-11 or 5e-12 there, not 1e-11; 500x500 is not on the resolution menu, and the zoom fraction has no control. Recorded in O2.4, whose inputs to `mandelbrot_gui` would bring it back.

Second, a movie with no window. Switched to movie mode, the script hid its figure and rendered 50 frames from width 1e-11, each `10^(-15/1800)` times the width of the one before. GO! can render the same widths, 0.40833 decades over 5/3 s, toward a typed centre, but only from the view's width and only in an open GUI. Recorded as a new section 4 entry: a windowless movie function, which `write_movie` over `movie_widths` mostly already is.

Third, per-frame movie colouring. The script coloured each movie frame with its own `colour_scale` length; GO! colours with the view's `cmap`. That is open bug B3.8, whose text now says the script is gone and that its expression is the model for the fix.

**Shared helpers.** Every root `.m` file the script called is still called from live code by the GUI or a file the GUI calls: `colour_scale` and `escape_colormap` by `show_frame`, `depth_to_rgb` and `write_movie` by the GUI, `generate_frame`, `show_frame`, `explore_click` and `explore_mouse_move` by the GUI and each other. Found with `git grep -l -w <name>` for each root file, then the comment-only hits read and excluded. No file became unused, and none was deleted besides the two.

**References fixed**, from `git grep -n -I -i` over every tracked file for `mandelbrot.m`, the bare word `mandelbrot` as a name, `MANDELBROT` in help text, and phrases such as "the script", "both entry points", "both movies". The tracked files are the root `.m` files, `tests/`, `tools/`, `buildfile.m`, `README.md` (a title only, no hit), `.gitignore`, `LICENSE` and this plan; there are no `.mlx` files, launchers or ancestral directories (O1.1). Fixed: `See also` lines in `mandelbrot_gui.m`, `write_movie.m`, `movie_chunks.m` and `tests/mandelbrot_test_case.m`; the defaults fallback in `explore_click.m`, `show_frame.m` and `mandelbrot_gui.m`, which named "MANDELBROT's figure" as the figure without settings and now says a figure the GUI did not make; the empty-readout case in `explore_mouse_move.m` and `tests/test_explore_mouse_move.m`, now "no GUI opened yet in the session"; a comment in `tests/test_escape_colormap.m`; and the help of `tools/golden_harness.m`. In `buildfile.m` the help said the GUI's warnings were for O2.1 and O2.2 to clear; it now names O2.2 and O3.5. The two `%%%%%% mandelbrot.m code %%%%%%` markers in `set_app_mode` were deleted: step 0.1.4 classed them as prose, not commented-out code, and they named a file that no longer exists. Afterwards the same grep finds the script only in this plan. `exist('mandelbrot')` is 0 in MATLAB.

**The fallbacks stay.** The no-settings fallback in `show_frame` and `explore_click` and the empty-readout skip in `explore_mouse_move` were written for the script's figure, but any figure the GUI did not make still reaches them, and `test_explore_mouse_move`'s `none` case and the other tests that draw into their own figures exercise them. Their code is unchanged; only the wording of the example changed.

**Commented-out code.** T5, the two progress lines (*unfinished*, "fold into O2.7 as its TODO"), was in `mandelbrot.m` and went with it. The verdict was not re-judged: the file was deleted whole by the user's decision, and O2.7 already carries the idea. O2.8 and the T5 row of 3.1.4 say so. No other triaged block was in the deleted files.

**Plan items.** None of 0.3, 0.4 or 0.5 existed only because of the script, so none was closed as dissolved; only O2.8's T5 part dissolved. Updated text: O1.4 (how to launch), O2.2, O2.4, O2.7, O2.8, O3.1, O3.4, O3.5, B3.8, the 0.4 Status line, section 1's harness paragraph, section 2's entry points and scope, and the T5 triage row. The 0.3 Status line, which only said that O2.1 waited on Q3, was removed. The 0.3 heading stays 🚧, since O1.4 is still open.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, verbatim summaries:

```
Analysis Summary:
    Total Files: 33
         Errors: 0 (Threshold: 0)
       Warnings: 77 (Threshold: Inf)
** Finished check

Test Summary:
    Total Tests: 150
         Passed: 150
         Failed: 0
     Incomplete: 0
** Finished test
```

Before the item, on HEAD, the same run gave 35 files with 81 warnings and 151 tests, all passed. The drop is exactly the deleted test class, `test_mandelbrot`, which had one test, and the two deleted files, which carried 1 and 3 `global` advisories.

The golden harness never called the script: its only mentions were in its help text, now edited. Replay, verbatim:

```
golden_harness replay: all 12 entries identical
```

GUI smoke test, from a scratch function outside the repo: launch `mandelbrot_gui`, check the frame, and fire a normal click 30% across and 40% down through the figure's `WindowButtonDownFcn`, as `test_mandelbrot_gui` does. Verbatim:

```
new figures: 1, name "Preliminary Mandelbrot App"
first frame: 1100x600, width 5, equal to depth_map: 1, escapes: 583305
after click: width 5 -> 0.5 (x0.1), centre as expected: 1, redrawn frame equals depth_map: 1
zoom_rect_frac 0.1
```

Every edited line is 100 characters or fewer, except `buildfile.m`'s existing 101-character `Description` string, which was not touched. Line endings are LF.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.2 — no more globals</h5></summary>

<div style="margin-left:1.5em">

Item O2.2, done: no `global` statement is left in any tracked file. At HEAD there were 17 distinct global names (`center`, `location`, `width`, `resolution`, `depth_levels`, `cmap`, `log_colour`, `computation_mode`, `zoom_rect_frac`, `zoom_rect_size`, `app_mode`, `show_x_center`, `show_y_center`, `x_center`, `y_center`, `depth_map`, `zoom_rect`), declared in `mandelbrot_gui.m`, `show_frame.m`, `explore_click.m`, `explore_mouse_move.m`, `pixel_to_complex.m`, `tools/golden_harness.m` and six test classes. The change was meant to leave behaviour unchanged for the user and output unchanged for the harness, and the golden reference was not recaptured.

**Design.** Each window's state is one object of a new handle class, `explorer_state` (`explorer_state.m`, root). Its 22 properties are the 17 former globals, B2.13's four figure-appdata settings (`cmap_name`, `max_search_depth`, `zoom_exponent`, `movie_seconds`) and `frame_axes`, the axes the frame is drawn in. Each property is documented there with its units. `mandelbrot_gui` makes the object at launch, sets every property in its parameter block, and keeps it as the figure's application data `'explorer_state'`, so `getappdata(fig, 'explorer_state')` returns it. The nested callbacks share it through the GUI's workspace. `show_frame(state, frame)`, `explore_click(state)` and `explore_mouse_move(state)` take it as their first argument, and `show_frame` installs the mouse callbacks as `@(src, event) explore_mouse_move(state)` and `@(src, event) explore_click(state)`, so each window's callbacks carry that window's state. GO!'s `movie_frame_renderer` still receives plain values copied from the state, so the handle never goes to a `parfor` worker.

**Why a handle class.** Three files and twelve nested callbacks write the state, and a click writes it through two files in turn (`explore_click`, then `show_frame`). A struct in `guidata` would need a get, change and set at every one of those places, and a copy left in the GUI's workspace could silently write back over a helper's change. A handle object is changed in place and its fields are declared in one file. A class name is the one place the skill would allow TitleCase. I used snake_case because the repo's own classes, `mandelbrot_test_case` and every test class, are snake_case, and snake_case is the standing rule; this is recorded as a Q2 default, with `ExplorerState` as the alternative. `which('explorer_state', '-all')` returned nothing in R2024a before the file was made. The defaults the class gives a new object (`computation_mode` `'cpu'`, `cmap_name` `'hot'`, `max_search_depth` empty, `app_mode` `'explore'`, both readouts empty) are the fallbacks the helpers used to apply to a figure without the GUI's appdata or boxes (B2.5, B2.13), so a state that a test builds for its own figure behaves as such a figure did. Everything else starts empty and is set by `mandelbrot_gui`.

**Drawing in the window's own axes.** `show_frame` now draws with `imagesc(frame_axes, ...)`, `colormap(fig, ...)`, `image(frame_axes, ...)`, `axis(frame_axes, 'off')` and `rectangle(frame_axes, ...)`, and sets the mouse callbacks on the figure that holds `state.frame_axes`. `explore_click` and `explore_mouse_move` read `CurrentPoint` from `state.frame_axes`, and `explore_click` reads `SelectionType` from its figure. Before, all of them went through `gca` and `gcf`, which is why `draw_current_frame` and the colormap menu made the GUI's figure current before each redraw (added in B2.13). Both of those `set(groot, 'CurrentFigure', fig)` lines are deleted, since nothing depends on the current figure any more. This is what makes two windows work: a callback fired in one window acts on that window whatever figure is current. The one difference a user could notice is that a redraw from a control no longer makes the GUI's figure the current figure. In normal use the window being clicked is already the current figure, so this shows only when code changes the current figure between clicks.

**`pixel_to_complex` deleted** (`git rm`). It read `center`, `width` and `resolution` from globals and returned `complex_at_pixel(pixel_coords, center, width, resolution)`. Its two callers now make that call themselves with the state's values. The golden harness's `pixel_checksum` now calls `complex_at_pixel` directly, with the same centre (`-0.5 + 0.25i`), width (3), resolution (`[60 40]`) and four points. The entry keeps its name, `pixel_to_complex`, so the reference still matches, and its comment says so. To check the change is bit-for-bit safe, HEAD's wrapper, run from an exported copy of HEAD with its globals set, was compared with the current core on the harness points, both by `isequal` and by `typecast` to `uint64`: `wrapper (HEAD) vs core, harness points: isequal 1, bits true`. `complex_at_pixel`, `format_coordinate`, `frame_grid`, `generate_frame` and `use_multiprecision` named the wrapper in their help or `See also`, and now name `complex_at_pixel` or the callbacks instead.

**Call sites, and why the list is exhaustive.** `git grep -n -w global` over every tracked file outside this plan found declarations in the twelve files above and nowhere else; its other hits were comments in those files and in `complex_at_pixel.m` and `tests/mandelbrot_test_case.m`, each reworded. For each changed signature I ran `git grep -n -w` across every tracked file, plan and README included, for `show_frame`, `explore_click`, `explore_mouse_move` and `pixel_to_complex`. The live callers were `mandelbrot_gui` (two calls to `show_frame`), `explore_click` (`show_frame`), `show_frame` (`explore_mouse_move`, and both callbacks it installs), the golden harness, and four test classes: `test_explore_click`, `test_explore_mouse_move`, `test_colour_scale` and `test_escape_colormap`. Every one now passes the state. A grep for `getappdata`/`setappdata` with each of the four setting names found them in `mandelbrot_gui`, `show_frame`, `explore_click`, `test_mandelbrot_gui` and `test_explore_click`, and all of these now use the state. The only appdata left is `'explorer_state'` itself and `test_mandelbrot_gui`'s own `'asked_position'` (B2.33). No ancestral or excluded directory remains (O1.1), there are no `.mlx` files or launchers, and the README mentions none of these names. Afterwards `git grep -n -w global` outside this plan finds no declaration, only two comments that describe the change (`mandelbrot_gui.m:152`, `tests/test_explore_click.m:106`). The word `globals` is left in three more comments: two that say what the wrapper and the harness did before O2.2 (`tests/test_pixel_coordinates.m:13`, `tools/golden_harness.m:98`), and `write_movie.m:36`, whose general advice that the `parfor` body must not rely on globals still holds. `exist('pixel_to_complex')` is 0.

**Tests.** Every save-and-restore helper went: `restore_globals` in three classes, `restore_show_frame_globals` in two, and `set_frame_globals`, `get_frame_globals` and `restore_frame_globals` in `test_pixel_coordinates`. A test that builds its own figure now makes an `explorer_state`, sets its properties and passes it in. A GUI test reads the state from the launched figure (`start_gui` returns `[fig, state]`, and now also asserts that the figure keeps an `explorer_state`). The figure's teardown takes the state with it, so nothing needs restoring. `test_explore_click`'s "after an earlier session" test now starts from a state holding a stale frame. That case is no longer reachable from a relaunch, but the test still checks that the first draw replaces whatever the state held. In `test_pixel_coordinates`, the two tests of the wrapper alone (`wrapper_matches_core`, `wrapper_leaves_globals_alone`, three parameters each) are deleted with it. The wrapper's half of `only_two_elements_are_taken` and of `deep_zoom_without_advanpix` now calls the core. `wrapper_leaves_global_center_alone_below_threshold` became `mp_below_threshold_leaves_center_alone`, on the core. That a mouse move never converts the window's centre to `mp` is still checked end to end by `test_explore_click/deep_centre_is_mp_only_while_deep`, through the installed callbacks. `use_stand_in_mp`'s help now says to call it before making any figure or state that may hold an `mp` value. **New test** `test_mandelbrot_gui/two_windows_keep_their_own_views` opens two GUI windows. In window A, with B as the current figure, it clicks, moves the pointer, switches to smooth colour and picks Jet. B's centre, width, colour mode, colormap name, `cmap`, `depth_map`, drawn frame, figure colormap, pointer location and readout text must be as they were at launch. It then clicks and moves in B, with A current, and A must be unchanged. Tests 150 → 145.

**Behaviour, before and after.** A scratch function, `scenario.m`, outside the repo, drives `mandelbrot_gui` through 24 steps: launch, mouse moves, normal, alt and extend clicks, Movie, a colour switch in Movie, typed centre and movie boxes, Explore, both colours, two colormaps, colour levels 30, max depth 400 and back to the default, the 480x360 entry with a move and a click there, GPU on, a GPU click, GPU off, and back to 1100x600. After each step it records 33 things: the 18 state values (from globals and appdata on HEAD, from the state now), the figure's and the axes' colormaps and `ColormapMode`, `CLim`, every image's `CData`, `AlphaData` and `CDataMapping`, the zoom rectangle's position and style, the axes' limits, direction and visibility, the figure and axes positions in pixels, whether each mouse callback is set, and every control's style, string, visibility, value, enable state, tooltip and position. HEAD was run from a `git archive` copy, each in its own MATLAB session. Compared field by field with `isequaln`, verbatim:

```
steps: 24 vs 24
launch                       identical (33 fields)
move 70/20                   identical (33 fields)
normal click 30/40           identical (33 fields)
move 20/50                   identical (33 fields)
alt click 60/70              identical (33 fields)
extend click 50/50           identical (33 fields)
Movie                        identical (33 fields)
smooth in Movie              identical (33 fields)
typed centre                 identical (33 fields)
movie boxes                  identical (33 fields)
Explore                      identical (33 fields)
bright                       identical (33 fields)
colormap Jet                 identical (33 fields)
colormap Bone                identical (33 fields)
colour levels 30             identical (33 fields)
max depth 400                identical (33 fields)
max depth default            identical (33 fields)
480x360                      identical (33 fields)
move 40/60 at 480x360        identical (33 fields)
click at 480x360             identical (33 fields)
GPU on                       identical (33 fields)
GPU click                    identical (33 fields)
GPU off                      identical (33 fields)
1100x600                     identical (33 fields)
24 of 24 steps identical in every recorded field
```

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, verbatim summaries:

```
Analysis Summary:
    Total Files: 33
         Errors: 0 (Threshold: 0)
       Warnings: 38 (Threshold: Inf)
** Finished check

Test Summary:
    Total Tests: 145
         Passed: 145
         Failed: 0
     Incomplete: 0
       Duration: 135.2318 seconds testing time.
** Finished test
```

Before the item, on HEAD, the same run gave 33 files, 77 warnings and 150 tests, all passed. Golden replay, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**`checkcode`, before → after**, every tracked `.m` file (`checkcode(file, '-id')`); files not listed had 0 both times: `mandelbrot_gui.m` 39 → 38 (GVMIS 1 → 0; INUSD 25 and NASGU 13 unchanged), `explore_click.m` 1 → 0, `explore_mouse_move.m` 1 → 0, `show_frame.m` 1 → 0, `pixel_to_complex.m` 1 → deleted, `explorer_state.m` new, 0; `tests/test_mandelbrot_gui.m` 17 → 0, `tests/test_explore_click.m` 7 → 0, `tests/test_explore_mouse_move.m` 3 → 0, `tests/test_pixel_coordinates.m` 3 → 0, `tests/test_colour_scale.m` 2 → 0, `tests/test_escape_colormap.m` 2 → 0; `tools/golden_harness.m` 0 → 0 (its `global` carried a `%#ok<GVMIS>`, now gone with the line). In all, 77 → 38, every one of the 39 GVMIS messages gone; what is left is the GUI's unused callback arguments (filed as O3.9) and its unused control handles (O3.5).

**GUI smoke test**, headless, from `smoke_gui.m` in a scratch folder outside the repo, whose subfolder `movie_run` served as GO!'s current folder. It never sets the current figure: every callback is fired directly. Verbatim, but with the scratch folder's path shortened to `<scratch>`:

```
new figures: 1, state class explorer_state, globals in workspace: 0
launch: 1100x600 frame, width 5, depth_map on screen: 1
click: width 5 -> 0.5, redrawn frame equals depth_map: 1
mouse move: readout "-1.7383" + "0.4180" i, location -1.7383354032539551+0.41803691921559188i
Movie: app_mode movie, button-down callback empty: 1
smooth: log_colour 0
bright: log_colour 1
colormap: jet, figure colormap is the state's: 1
resolution: 480x360, frame 480x360
GPU ticked: gpu (canUseGPU 1), frame equals depth_map: 1
GPU cleared: cpu
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 20.184284 seconds.
Movie written to <scratch>\movie_run\movie.mp4
GO!: files written movie.mp4; view kept: 1
movie: 480x360, 2 frames
Explore: app_mode explore, callbacks back: 1
Parallel pool using the 'Processes' profile is shutting down.
cleanup: movie files left 0, pool open 0, globals 0
exist('pixel_to_complex'): 0
```

The scratch movie and the parallel pool GO! opened were deleted by the script. `git status --short --ignored` afterwards lists this item's changes and one ignored file, `movie.mp4`, which is not from this item: it is 0 bytes, dated 2026-11-25 22:01, three days before this item, and was left alone:

```
 M CLEANUP_TODO.md
 M buildfile.m
 M complex_at_pixel.m
 M explore_click.m
 M explore_mouse_move.m
 M format_coordinate.m
 M frame_grid.m
 M generate_frame.m
 M mandelbrot_gui.m
D  pixel_to_complex.m
 M show_frame.m
 M tests/mandelbrot_test_case.m
 M tests/test_colour_scale.m
 M tests/test_escape_colormap.m
 M tests/test_explore_click.m
 M tests/test_explore_mouse_move.m
 M tests/test_mandelbrot_gui.m
 M tests/test_pixel_coordinates.m
 M tools/golden_harness.m
 M use_multiprecision.m
?? explorer_state.m
!! movie.mp4
```

**Plan items.** No open item was dissolved. B3.1, which O2.2's text said it would dissolve, was already fixed in Stage 4. B2.10's stale-frame-after-relaunch case was fixed there too, and with per-window state it can no longer arise at all. Updated text: O2.2 (ticked), O2.3 (a closing note that the wrapper is gone), O2.4 (the parameter block now sets state properties), O3.1, B3.8 (`cmap` is a state property), section 1's harness paragraph, section 2's names bullet, and the Q2 table (a new row for O2.2, and B2.13's row). **New finding:** O3.9 (🟡), the GUI's 25 unused callback arguments, now most of its Code Analyzer warnings. The 0.3 heading stays 🚧, since O1.4 is still open. Every edited line is 100 characters or fewer, except `buildfile.m`'s existing 101-character `Description` string, which was not touched. Line endings are LF.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.3 — separate computation from UI</h5></summary>

<div style="margin-left:1.5em">

Item O2.3, done as far as it goes without the decisions that wait on Q3 and without changing output. Removing the globals is O2.2 and configuration as inputs is O2.4; neither was touched. B1.3 (the half-pixel offset), B2.22 (the whole `CurrentPoint` matrix passed in) and B3.1 (the global `center` overwritten with `mp`) were deliberately left behaving exactly as they do today. Every change was meant to be output-preserving, and the golden reference was not recaptured.

**Design.** Two new files at the root, one per direction. `frame_grid(center, width, resolution, computation_mode)` returns `x`, the real parts of the pixel columns left to right, and `y`, the imaginary parts of the rows top to bottom. Its body is `generate_frame`'s former boundary block (`height`, `left`, `right`, `top`, `bottom`, the same expressions in the same order) followed by the same `linspace` calls, or `gpuArray.linspace` when `computation_mode` is `'gpu'`; the argument is optional, and anything other than `'gpu'` means `linspace`. `generate_frame` now calls it in each branch, `frame_grid(center, width, resolution)` on the CPU path and `frame_grid(center, width, resolution, 'gpu')` on the GPU path, and keeps its own `meshgrid`. The calls stay inside the branches rather than being hoisted above them, so an unrecognised `computation_mode` still fails at the same statement as before. `generate_frame`'s signature is unchanged; it already read no globals. The multiprecision conversion stays in `generate_frame`, before the call, so on that path `frame_grid` receives `mp` values and makes the same calls on them as before.

**The inverse.** `complex_at_pixel(pixel_coords, center, width, resolution)` is the pure core: everything is an argument, and nothing global is read or written. Its offset statement is the old one from `pixel_to_complex`, with its order of operations unchanged, now assigned to `offset` instead of being written back over `pixel_coords` (the reuse that step 2 had to keep for `check_stage1`'s sake). It reads `pixel_coords(1)` and `pixel_coords(2)` by linear index, as before, so B2.22 behaves as today, and its header says so. Below a width of 1e-11 it converts `center` to `mp` in a local copy, as `generate_frame` does. `pixel_to_complex(pixel_coords)` keeps its signature and is now a thin wrapper: it declares the three globals, still overwrites the global `center` with `mp(center)` below 1e-11 (B3.1, now the only thing the wrapper does besides the call), and returns `complex_at_pixel(pixel_coords, center, width, resolution)`. Fixing B3.1 is now a matter of deleting those three lines from the wrapper; removing the wrapper altogether is O2.2.

**How the two directions differ, as now documented in both headers.** `frame_grid` puts column k at `real(center) + (k - (resolution(1) + 1) / 2) * width / (resolution(1) - 1)` and row j at `imag(center) - (j - (resolution(2) + 1) / 2) * height / (resolution(2) - 1)`, up to `linspace`'s rounding, with `height = width * resolution(2) / resolution(1)`. So the frame centre is at pixel `(resolution + 1) / 2`, and the spacing is `width / (resolution(1) - 1)` across but `height / (resolution(2) - 1)` down. `complex_at_pixel` instead puts the centre at pixel `resolution / 2` and uses `width / resolution(1)` in both directions. Both of `frame_grid`'s formulas were checked numerically against its output, with a largest difference of 2.2e-16 on a 60-by-40 frame. On that frame, grid pixel (1, 1) is `-2 + 1.25i`, while `complex_at_pixel([1 1], ...)` gives `-1.95 + 1.2i`; and `complex_at_pixel` at pixel `(resolution + 1) / 2` lands `0.025 - 0.025i` from the centre, half of its 0.05 pixel spacing in each direction. B1.3's fix is therefore one statement, the `offset` line in `complex_at_pixel`. One point in that fix needs a decision, and is appended to B1.3 in section 0.4: the grid's column and row spacings differ slightly unless the resolution is square (for 1100 by 600, by a factor of about 1.00076), so an exact inverse must use the row spacing for the imaginary part, or else the grid itself must be redefined to square pixels, which would change every frame. This was folded into B1.3 rather than filed as a new bug, because the distortion is under one pixel across the whole frame and the decision is the same one.

**Names.** `frame_grid` and `complex_at_pixel` are snake_case and short: the first is the grid of a frame, the second the complex coordinate at a pixel. `which('frame_grid', '-all')` and `which('complex_at_pixel', '-all')` in R2024a both returned nothing before the files were created. Both headers are in the `generate_frame.m` shape. `pixel_to_complex`'s header now points at the core, and the `See also` lines of all four files name the new pair. `generate_frame`'s prose gained one sentence saying that `frame_grid` defines the point each pixel stands for.

**Call sites, and why the list is exhaustive.** `git grep -n -I` over every tracked file for `pixel_to_complex`, `linspace` and `meshgrid` found the two callers of `pixel_to_complex` (`explore_click.m`, which passes `pixel_coords(1, [1, 2])`, and `explore_mouse_move.m`, which passes the whole `coords` matrix), the golden harness's `pixel_checksum`, and the two grid constructions in `generate_frame.m`. The harness's own `meshgrid(linspace(...))` builds the kernel test grid and is not a frame grid. No ancestral or excluded directory remains (O1.1). No caller changed, since `pixel_to_complex` and `generate_frame` kept their signatures.

**Evidence.** The HEAD copies of `generate_frame.m` and `pixel_to_complex.m` were saved as `old_generate_frame.m` and `old_pixel_to_complex.m` in a scratch directory outside the repo, and a scratch test compared them with the new code using full-array `isequal`, not the harness's checksums. Grid: `frame_grid` plus `meshgrid` against the old inline expressions, for 5 centres (including `-0.840018751752592 + 0.224304941677260i` and `-1.7499 + 1e-9i`), 5 widths (3, 0.05, 1e-6, 1e-10, 0.123456789) and 8 resolutions (`[60 40]`, `[48 48]`, `[40 30]`, `[1100 600]`, `[17 91]`, `[2 2]`, `[1 5]`, `[7 1]`), on the CPU and on the GPU, where the result was also checked to be a `gpuArray`. Frames: `generate_frame` old against new on 5 frames, including the non-square `[33 57]` and `[121 80]`, on the CPU and GPU paths, log colour off and on, `min_depth` 0 and 20. Inverse: old `pixel_to_complex` against the new wrapper and against `complex_at_pixel` called directly, for 5 centres, 4 widths and 8 resolutions with 7 points each, including fractional points, points outside the frame, `resolution / 2` and `(resolution + 1) / 2`; then again with a 2-by-3 `CurrentPoint`-shaped matrix, the B2.22 input. Last, the wrapper was checked to leave the global `center` unchanged above a width of 1e-11. The `mp` path was not exercised, because Advanpix is not installed (B2.4). Output, MATLAB R2024a, verbatim:

```
frame_grid vs old inline grid, cpu: 200 of 200 isequal
frame_grid vs old inline grid, gpu: 200 of 200 isequal
generate_frame old vs new (cpu+gpu, log 0/1, min_depth 0/20): 40 of 40 isequaln
pixel_to_complex old vs new wrapper: 1120 of 1120 isequal
pixel_to_complex old vs complex_at_pixel core: 1120 of 1120 isequal
pixel_to_complex old vs new, 2-by-3 CurrentPoint input: 1120 of 1120 isequal
pixel_to_complex leaves global center unchanged above 1e-11: 1
```

**Golden output.** The harness covers `generate_frame` on the CPU and GPU paths, and `pixel_to_complex` through its global-setting `pixel_checksum`; a GPU was available, so all 12 entries ran. The harness was not changed, so it reaches `complex_at_pixel` only through the wrapper; the direct calls are covered by the test above. Verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**`checkcode`, before → after:** `generate_frame.m` 3 → 3 (the same three `nanmin` messages); `pixel_to_complex.m` 1 → 1 (the `global`); `frame_grid.m` new, 0; `complex_at_pixel.m` new, 0. Every line of the four files is 100 characters or fewer.

**Also fixed in this plan:** the O1.3 entry in this log was missing its two closing tags (for its div and its details block), so the O1.5 entry rendered nested inside it. The two closing tags were moved to end O1.3 before O1.5 starts. The tag counts were balanced before and after.

**What is left for later.** `generate_frame` still bundles the escape iteration with the adaptive cap, the `mp` precision switch and the NaN fill, but it is already a pure function of its arguments. Turning its seven positional arguments into an options struct is O2.4, and testing the pair is O2.6, which can now call `frame_grid` and `complex_at_pixel` directly, with no globals. **New findings:** none filed; the grid's unequal row and column spacing was folded into B1.3, as above.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.4 — launch options</h5></summary>

<div style="margin-left:1.5em">

Item O2.4, done: `mandelbrot_gui` takes its launch view and settings as name-value inputs, checked by an `arguments` block. Each input defaults to the value the GUI launched with before, so `mandelbrot_gui` with no inputs launches exactly as it did; a launch snapshot below is identical to HEAD's. This brings back what O2.1 lost with the script, starting somewhere other than the GUI's launch view, and goes further: every setting with a control can be set at launch. Only `mandelbrot_gui.m` and `tests/test_mandelbrot_gui.m` changed. The golden reference was not recaptured.

**The inputs.** Each name is the `explorer_state` property it sets, and each rule is the one its control already applies:

| Input | Rule | Default | Shown at launch by |
|---|---|---|---|
| `center` | finite numeric scalar, real or complex, complex-plane units | `-0.840018751752590 + 0.224304941677271i` | (the frame) |
| `width` | finite positive real scalar, complex-plane units | 5 | (the frame) |
| `resolution` | two positive integers `[width height]`, pixels, row or column | `[1100 600]` | resolution menu |
| `depth_levels` | positive integer, iterations | 50 | colour-levels box |
| `zoom_rect_frac` | real, strictly between 0 and 1 | 0.1 | (the zoom rectangle, and each click's zoom) |
| `log_colour` | 0, 1, `false` or `true` | 1 | Colours buttons |
| `cmap_name` | one of the colormap menu's 13 names, any case | `'hot'` | colormap menu |
| `computation_mode` | `'cpu'` or `'gpu'`, any case | `'cpu'` | GPU checkbox |
| `max_search_depth` | positive integer, step index, or empty for the default | empty | max-depth box |
| `zoom_exponent` | finite positive real, a power of ten | 0.5 | zoom-level box (movie mode) |
| `movie_seconds` | finite, at least 2 frames at 30 per second, so 0.05 or more | 2 | movie-time box (movie mode) |

Numbers are stored as `double`, whatever class they came in (an `int32` depth, a logical `log_colour`), and text, char or string, as lower-case char, so the state holds exactly the classes it held before. The centre is converted to `double` too. A deep start is still possible, since below a width of 1e-11 `generate_frame` converts the centre to `mp` itself, but a centre with more digits than `double` holds cannot be passed in; nothing asked for that. The header's Inputs block documents each input, and its State block now says which properties come from them. Its old line `so state.explorer_state returns it`, which was wrong, now reads `so getappdata(fig, 'explorer_state') returns it`.

**Names.** The repo's identifiers are snake_case, and MATLAB's own name-value names are TitleCase. I used snake_case, with each name equal to the state property it sets, which is also `generate_frame`'s argument name for the seven it shares. A name in a call is then the property a user finds on the state, and the vocabulary stays single. MATLAB matches name-value names in any case and by any unambiguous start, which I checked in R2024a, so `Center`, `Width` and `Resolution` also work, as does `depth`. A TitleCase call to a multi-word name, such as `DepthLevels`, does not. The alternative, TitleCase throughout, is recorded in a Q2 row.

**What is not an input.** The launch mode is not one: the GUI always opens in Explore, and opening in Movie would mean running `set_app_mode`'s control switching before the first draw, which nothing asked for. GO!'s frame rate, 30 per second, is not one either; it has no control, and it is now one local function, `frames_per_second`, shared by GO!, the movie-time box and the `movie_seconds` check. `zoom_rect_size` follows from `zoom_rect_frac` and the resolution. I made GO!'s zoom and length inputs, though only movie mode shows them, because the rule then reads simply: every setting with a control is an input. They cost two lines and reuse their boxes' rules.

**Validation.** Built-in validators are used where their message is already clear (`mustBeNumeric`, `mustBeReal`, `mustBeFinite`, `mustBeInteger`, `mustBePositive`, `mustBeGreaterThan`, `mustBeLessThan`), with size declarations `(1, 1)` and `(1, 2)`. Five rules are the GUI's own, so they are local validators with identifiers of their own: `must_be_log_colour` (`mandelbrot_gui:invalid_log_colour`), `must_be_colormap_name` (`:invalid_colormap`), `must_be_computation_mode` (`:invalid_computation_mode`), `must_be_search_cap` (`:invalid_max_depth`) and `must_be_movie_time` (`:invalid_movie_time`). Three reuse the identifier their control warns with when it refuses an entry, since it is the same rule. Every message has the form `Invalid value for 'width' argument. Value must be positive.`; the block adds the argument's name, and the custom messages begin `Value must be` so they read the same. An unknown name or a name without a value gives `MATLAB:TooManyInputs`, whose message lists the valid names. Every error comes before any window opens. The colormap menu's names moved into a local function, `colormap_names`, which both the menu and the check read, so the two cannot disagree. A column resolution is reshaped to a row by the block's size declaration, which I checked before relying on it. I avoided `mustBeScalarOrEmpty`, which needs R2020b, so the `arguments` block's R2019b is the oldest release this needs; the header says so, and that the `name = value` call form needs R2021a.

**The controls show the inputs.** Since B2.13 and O2.2 the menus, the four boxes and the GPU checkbox were already built from the state, so they show the inputs with no change. The Colours group was not: it always selected its first button, `bright`. It now selects `smooth` when `log_colour` is 0, by setting `SelectedObject`, which runs no callback, and nothing is drawn until the first frame anyway. That makes the `smooth` button's handle read, so Code Analyzer's unused-handle count for the GUI drops by one (O3.5).

**Resolution, any size.** I decided that a launch resolution need not be on the menu. One that is not is added to `resolution_list` as an entry of its own, with `sortrows(..., [-1, -2])`, widest first and then tallest, which is the order the six entries already had, and is selected. This is the same move B2.14 made for 1100x600. The default resolution is on the list, so the default menu is unchanged. The menu is 88 pixels wide (B2.32), and I measured the entries that fit: `10000x9999` is 64 pixels, 83 with the arrow, while `99999x99999` is 70, 89 with it, so is drawn cut short. Entries up to 10 characters fit. I did not cap the resolution; the header gives the limit instead.

**A launch frame bigger than the screen.** Before this item only the menu could ask for a frame the screen cannot hold, and `fit_figure_to_frame` handled it (B2.14). The launch lays the window out one pixel per pixel without asking, so a launch at, say, 2020x1180 on this 1920x1080 screen would have pushed the control row off the screen. A new nested function, `launch_fits_screen`, compares the hidden window's outer size, with the borders MATLAB assumes before a window is drawn, against `screen_work_area`. It runs after `movegui`, before the window is shown. If the window does not fit, `fit_figure_to_frame` runs once the window is shown, exactly as for a menu entry: the frame is computed at full size, shown scaled down with its aspect ratio kept, and `mandelbrot_gui:frame_exceeds_screen` warns. A window that fits keeps the launch layout untouched, so the default launch is unchanged on any screen whose work area holds its 1105 by 690 outer window. On a smaller screen the default launch is now fitted as well, where before its control row fell off the screen. No recorded bug covered that case; it follows from using one rule for every launch.

**GPU.** `computation_mode` `'gpu'` with a usable GPU launches with the checkbox ticked, and draws the CPU frame (tested). Without one, the launch gives the checkbox's own warning, `mandelbrot_gui:no_gpu`, and opens on the CPU, the checkbox cleared and disabled, rather than leaving `generate_frame` to warn on every draw.

**The helpers keep their signatures.** The brief allowed `arguments` blocks on the pure helpers if they were cheap and changed no accepted input. They would change several. `generate_frame` takes `[]` for its optional arguments, and an `mp` centre after a click below 1e-11 (B3.1), which a `(1, 1) double` declaration would silently turn back into `double`. `complex_at_pixel` deliberately takes any two-element `pixel_coords`, a column included, and refuses anything else with its own error, `complex_at_pixel:not_two_elements`, which its tests check (B2.22). An `arguments` block would replace that identifier and message. Their callers are this GUI, the tests and the golden harness, which already pass checked values, so the gain is small. I left every helper as it was, and left O2.3's options struct for `generate_frame` undone; its positional arguments are as they were.

**Call sites, and why the list is exhaustive.** `git grep -n -I -w mandelbrot_gui` over every tracked file outside this plan, with comment lines excluded, finds the `function` line, the warning and error identifiers, and the two launches in `tests/test_mandelbrot_gui.m`, in `start_gui` and `launch_error`. Both are `evalc('mandelbrot_gui(varargin{:})')`; before this item `start_gui` called `mandelbrot_gui;` with no inputs. A grep for `feval`, `str2func`, `exist` or `which` with the name finds nothing. The only tracked files that are not `.m` files are `.gitignore`, `LICENSE`, `README.md`, this plan and `tools/golden_ref.mat`, and `README.md` does not name the GUI. There are no `.mlx` files, launchers or ancestral directories (O1.1), and the golden harness never calls the GUI. The change adds inputs and removes none, so a call with no inputs stays valid wherever it is.

**Tests.** `start_gui` now takes name-value inputs for the launch and returns the identifier of the last warning the launch gave. Its one-pixel-per-pixel layout check is skipped only after `frame_exceeds_screen`, and the launch's output is captured, not printed. `verify_frame_fits_figure` takes an optional `check_buttons`, true by default (B2.36, below). There are four new tests. `launch_defaults_are_the_former_launch_values` checks the eleven defaults and `zoom_rect_size`, and that passing all eleven explicitly gives the same state and frame. `launch_inputs_set_the_view_and_the_controls` launches with every input set away from its default, with TitleCase names for three of them, a column resolution, an `int32` depth, a logical `log_colour` and a string colormap. It checks the stored values and classes, that the frame is `generate_frame`'s for those values, the resolution menu's seven entries in order with `500x500` selected, the colormap menu, the drawn colours, all four boxes, the Colours and mode buttons, the GPU checkbox and the row layout. It then checks that a click zooms by the input's 0.2, and that the menu leaves `500x500` and comes back to it. `launch_resolution_bigger_than_the_screen_is_fitted` launches at the screen's size plus 100 by 100. It checks the warning, the full-size frame, the fitted layout and that the entry comes first in the menu. `launch_inputs_are_checked` gives 29 bad values across all eleven inputs, plus an unknown name and a name without a value. For each it checks the error identifier and that the message begins `Invalid value for '<name>' argument.`, and afterwards that no window opened. The two GPU tests each gain a launch with `'gpu'`, and the one without a GPU checks the warning and the CPU fallback. Tests 145 → 150.

**New finding, B2.36.** The oversized-launch test failed at first on one check: the Colours group's `bright` button was 1 pixel above the group's inner area. It is not this item's doing. Measured on a plain default launch, the group's `InnerPosition` reads `[85 3 72 43]` before the window is first drawn and `[85 3 72 39]` after `drawnow` on the visible window, while `bright`, at `[4 22 66 19]` inside it, does not move. Every GUI test so far measured a window that had never been drawn, since `start_gui` hides it at once. An oversized launch is the first case where `fit_figure_to_frame` draws the window while it is visible. Filed as 🟠 B2.36, display only. A new test, `colour_buttons_stay_inside_their_group_once_drawn`, is pending on it; with its `pending_bug` line removed it failed (`without pending_bug: passed 0, failed 1`). The oversized-launch test passes `check_buttons` false, with a comment naming the bug. Not fixed here.

**The default launch, before and after.** A scratch function outside the repo, `launch_snapshot.m`, launches the GUI and records the new figure count, all 22 state properties and their classes, the figure's name, style, units, pixel position, colormap, colour, menu bar, visibility and mouse callbacks, the axes' units, pixel position, `CLim`, limits, direction and visibility, both images' `CData`, `AlphaData` and `CDataMapping`, the zoom rectangle, every one of the 24 controls' style, string, value, visibility, enable state, tooltip, pixel position, callback and colours, and both button groups' title, selected button, units and position. It ran on a `git archive` copy of HEAD (`ae41b51`) and on the working tree, each in its own MATLAB session, compared with `isequaln`. Verbatim:

```
n_new_figures  true (1)
state          true (22)
state_classes  true (22)
fig            true (10)
axes           true (7)
images         true (2)
rects          true (3)
controls       true (24)
groups         true (2)
launch snapshots identical in every recorded field: true
```

**The script's start view**, the header's example, run from a scratch script. Verbatim:

```
script view: 500x500, width 1e-11, zoom_rect_size [100 100], menu entry 500x500, frame equals generate_frame: 1, escapes 243428
```

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, verbatim summaries:

```
Analysis Summary:
    Total Files: 33
         Errors: 0 (Threshold: 0)
       Warnings: 37 (Threshold: Inf)
** Finished check

test_mandelbrot_gui/colour_buttons_stay_inside_their_group_once_drawn was filtered.
    Test Diagnostic: Pending B2.36: both groups' buttons inside the inner area of a drawn window

Test Summary:
    Total Tests: 150
         Passed: 149
         Failed: 0
     Incomplete: 1
       Duration: 153.0697 seconds testing time.
** Finished test
```

At HEAD, as O2.2's entry records, the same run gave 33 files, 38 warnings and 145 tests, all passed. `checkcode`, before → after: `mandelbrot_gui.m` 38 → 37 (NASGU 13 → 12, the `smooth` handle; INUSD 25 unchanged), `tests/test_mandelbrot_gui.m` 0 → 0. Golden replay, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**Plan items.** Updated: O2.4 (ticked), O2.3 (its options struct is left undone), section 2's argument-validation bullet, the config-struct bullet in 3.1.1, and two Q2 rows, for the names and for the other decisions. New: 🟠 B2.36. The 0.3 heading stays 🚧, since O1.4 is still open, and 0.4 stays ☑️, since B2.36 is 🟠. Every edited line of code is 100 characters or fewer, and line endings are LF.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.5 — optional toolboxes</h5></summary>

<div style="margin-left:1.5em">

Item O2.5, done for three of its four toolboxes: the Statistics and Image Processing toolboxes are no longer used anywhere, and the Parallel Computing Toolbox is optional at run time. Advanpix `mp` is B2.4, in Stage 4, and was not touched; nothing here runs before or changes the `mp` block. The compute changes were meant to be output-preserving, and the golden reference was not recaptured. The zoom rectangle changes slightly in appearance, as described below.

**Products, before and after.** `matlab.codetools.requiredFilesAndProducts` on each driver and callback, and on all six together, MATLAB R2024a, verbatim. Before:

```
mandelbrot.m           products: MATLAB 24.1 | Image Processing Toolbox 24.1 | Statistics and Machine Learning Toolbox 24.1 | Parallel Computing Toolbox 24.1
mandelbrot_gui.m       products: MATLAB 24.1 | Image Processing Toolbox 24.1 | Statistics and Machine Learning Toolbox 24.1 | Parallel Computing Toolbox 24.1
generate_frame.m       products: MATLAB 24.1 | Statistics and Machine Learning Toolbox 24.1 | Parallel Computing Toolbox 24.1
show_frame.m           products: MATLAB 24.1 | Image Processing Toolbox 24.1 | Statistics and Machine Learning Toolbox 24.1 | Parallel Computing Toolbox 24.1
explore_mouse_move.m   products: MATLAB 24.1
explore_click.m        products: MATLAB 24.1 | Image Processing Toolbox 24.1 | Statistics and Machine Learning Toolbox 24.1 | Parallel Computing Toolbox 24.1
ALL entry points: MATLAB | Image Processing Toolbox | Statistics and Machine Learning Toolbox | Parallel Computing Toolbox
```

After:

```
mandelbrot.m           products: MATLAB 24.1 | Parallel Computing Toolbox 24.1
mandelbrot_gui.m       products: MATLAB 24.1 | Parallel Computing Toolbox 24.1
generate_frame.m       products: MATLAB 24.1 | Parallel Computing Toolbox 24.1
show_frame.m           products: MATLAB 24.1 | Parallel Computing Toolbox 24.1
explore_mouse_move.m   products: MATLAB 24.1
explore_click.m        products: MATLAB 24.1 | Parallel Computing Toolbox 24.1
ALL entry points: MATLAB | Parallel Computing Toolbox
```

The analysis is static: it lists what the code names, not what a run needs. The Parallel Computing Toolbox is still listed because `frame_grid.m` names `gpuArray.linspace`; run on single files, `frame_grid.m` lists MATLAB and Parallel Computing, while `escape_depth.m`, `depth_to_rgb.m`, `pixel_to_complex.m` and `complex_at_pixel.m` list MATLAB only. At run time that toolbox is now optional, as shown below. Before the change, `explore_mouse_move.m` alone listed only MATLAB although it called `setPosition`, because that is an `imrect` method and the static analysis cannot resolve it; its Image Processing dependency showed only through `show_frame.m`.

**Statistics: `nanmin`.** The three calls, all in `generate_frame.m` (two in the CPU loop's `while` condition, one in the NaN fill at the end), are now `min(depth_map(:), [], 'omitnan')`. This is exact, not approximate: in R2024a the body of `nanmin.m` is the single statement `[varargout{1:nargout}] = min(varargin{:});`, because `min` already omits NaN by default. `'omitnan'` is written out only so the reader does not have to know that. The form the item suggested, `min(x, [], 'all', 'omitnan')`, was tested and not used. It gives the same value on every non-empty input, but on an empty array its size differs: 0-by-0 for `[]` and 1-by-0 for a 4-by-0 array, where `nanmin(x(:))` gives 0-by-1. Keeping the `(:)` costs nothing and matches on every input. For an all-NaN array all three forms return a 1-by-1 NaN. On an empty input `nanmin` and the `'all'` form raise the same `MATLAB:nonLogicalConditional` when the result reaches `||`, so even a zero-size frame fails in the `while` condition exactly as before. The `while` condition was broken with `...` to stay under 100 characters, and for the same reason the trailing comment on the fill line moved to its own line above it.

Probe of the forms, verbatim (`case` gives the input's size; the columns compare `min(x, [], 'all', 'omitnan')` and then `min(x(:), [], 'omitnan')` against `nanmin(x(:))`):

```
case  1 [3 4]    nanmin=NaN size [1 1] | all,omitnan=NaN size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
case  2 [0 0]    nanmin=zeros(0,1) size [0 1] | all,omitnan=[] size [0 0] isequaln=0 class=1 | (:),omitnan isequaln=1 size [0 1]
        isnan(.)||true: nanmin MATLAB:nonLogicalConditional, all-form MATLAB:nonLogicalConditional
case  3 [0 5]    nanmin=zeros(0,1) size [0 1] | all,omitnan=zeros(0,1) size [0 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [0 1]
case  4 [4 0]    nanmin=zeros(0,1) size [0 1] | all,omitnan=zeros(1,0) size [1 0] isequaln=0 class=1 | (:),omitnan isequaln=1 size [0 1]
case  5 [2 2]    nanmin=1 size [1 1] | all,omitnan=1 size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
case  6 [2 1]    nanmin=NaN size [1 1] | all,omitnan=NaN size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
case  8 [1 2]    nanmin=3 size [1 1] | all,omitnan=3 size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
case  9 [1 3]    nanmin=-Inf size [1 1] | all,omitnan=-Inf size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
case 10 [1 2]    nanmin=0 size [1 1] | all,omitnan=0 size [1 1] isequaln=1 class=1 | (:),omitnan isequaln=1 size [1 1]
        signbit: nanmin 1/a=-Inf, all 1/b=-Inf
```

Cut from the block above, and saying the same thing: case 7 (a scalar NaN), case 11 (`[0 -0]`, where both keep the `+0`), and the `isnan(.)||true` line of every other case (`ok` on non-empty inputs, the same error on the two other empties). Case 8 is a `single` input.

**Image Processing: `imrect`.** `show_frame` now creates the zoom rectangle as `rectangle(gca, 'Position', [0, 0, 0, 0], 'EdgeColor', [72, 72, 248] / 255, 'LineWidth', 0.75)`, and `explore_mouse_move` moves it with `set(zoom_rect, 'Position', ...)` where it called `setPosition`. Both objects take `[x y w h]` with `(x, y)` the corner at the smallest data coordinates, which on an image's reversed y axis is the top left, so `explore_mouse_move`'s arithmetic is unchanged. The colour and width are those of `imrect`'s own edge, read from a live one in R2024a: `getColor` returns `[0.2824 0.2824 0.9725]`, which is `[72 72 248] / 255`, and its four edge lines are 0.75 wide. A zero-size `rectangle` is accepted, as the zero-size `imrect` was. `drawrectangle`, the other option the item named, is also in the Image Processing Toolbox, so it was not an option. Both headers now describe the object.

**What the rectangle loses.** `imrect` drew its blue edge over a white line 2.25 wide, which made it stand out on dark pixels. It also had eight square resize handles, could be dragged and resized, had a context menu, and installed the Image Processing pointer manager on the figure, which changes the pointer shape over the rectangle (the test below shows the `iptPointerManager` app data present before and absent after). The app used none of the interaction: the rectangle is moved on every mouse move, and a click anywhere in the figure reaches `explore_click` through the figure's `WindowButtonDownFcn` either way. The visible differences are that the white underlay and the handles are gone, so on the black interior the thin blue outline is less prominent, and the pointer keeps its normal arrow shape.

**S3.2.** Like the `imrect` before it, the new rectangle is created on every `show_frame` call, and `imagesc`'s reset of the axes deletes the old one: after a second `show_frame` the old handle is invalid and the axes hold one rectangle, the same as with `imrect`. So the replacement neither creates the rectangle once nor changes how many exist, and S3.2 stands as recorded. A note saying so was added to it, and it is left for Stage 5 to re-triage.

**Parallel Computing: `parfor`.** No fallback was added. `parfor` is part of base MATLAB (`toolbox/matlab/lang/parfor.m`), and its R2024a help says: "If there is no parallel pool and parfor is unable to start one, the loop runs in an iteration independent order, but not in parallel, in the client session." Without the toolbox no pool can start, so both movie loops run serially in the client. This machine has the toolbox, so its absence itself could not be tested. What was run is the same client-side path, through the documented `parfor (k = 1:n, 0)`, which per the same help text runs the body "in an iteration independent order but not in parallel": it ran in the client with no pool open, and a `generate_frame` call inside it returned the same frame as a direct call. Both drivers' help now says, in one sentence, that without the toolbox the `parfor` loop runs one frame after another in the client.

**Parallel Computing: `gpuArray`.** The `'gpu'` mode is chosen only through `computation_mode`, hard-coded to `'cpu'` in both drivers, and it is acted on in one place, `generate_frame`'s GPU branch: `frame_grid` is called with `'gpu'` only from there, and `explore_click`'s `'gpu'` branch reads `depth_map` on the CPU and uses no GPU. So the fallback sits in `generate_frame`, just before the branch: if `computation_mode` is `'gpu'` and `canUseGPU()` is false, it warns with identifier `generate_frame:no_gpu` and switches its own copy of `computation_mode` to `'cpu'`. `canUseGPU` is base MATLAB (`toolbox/matlab/parallel/canUseGPU.m`) and returns false when the toolbox is not installed, not licensed, or has no supported device, so it covers the `license('test', ...)` check the item text mentioned. Because of `&&`, `canUseGPU` is never called on the CPU path. The global `computation_mode` is not changed, so `explore_click` still reads `'gpu'` and passes `min_depth`, which the CPU path ignores. The check sits after the `mp` block and does not change B2.4 or B3.4. The warning fires once per frame, so a movie asked for `'gpu'` on a machine with no GPU would print one per frame; the identifier lets a user turn it off. The GUI's GPU checkbox, which should check `canUseGPU()` before offering `'gpu'`, is B2.13 and was not wired.

**Evidence, compute.** The HEAD copies of every root `.m` file were saved with `git show` into a scratch directory outside the repo, and the old `generate_frame` was renamed `old_generate_frame` there. A scratch test compared old and new on five frames (including the deep `1e-6` frame and the non-square `[33 57]` and `[121 80]`), CPU and GPU, log colour off and on, with `min_depth` 0 and 20 on the GPU, using full-array `isequaln`. It then put a scratch `canUseGPU.m` returning false first on the path and called `generate_frame` with `'gpu'` on the same frames, and last ran the `parfor` check above. Output, MATLAB R2024a, verbatim except that the scratch directory is shortened to `<scratch>` and nine of the ten identical warning blocks are cut:

```
generate_frame HEAD vs new (cpu; gpu with min_depth 0/20; log 0/1): 30 of 30 isequaln
canUseGPU now resolves to: <scratch>\nogpu\canUseGPU.m -> 0
[Warning: No usable GPU (canUseGPU() is false); computing the frame on the CPU.]
[> In generate_frame (line 48)
In verify_o25 (line 36)]
fallback: 'gpu' with no GPU equals 'cpu' (and is not a gpuArray): 10 of 10; warned 10 of 10
fallback warning text: No usable GPU (canUseGPU() is false); computing the frame on the CPU.
canUseGPU restored: C:\Program Files\MATLAB\R2024a\toolbox\matlab\parallel\canUseGPU.m -> 1
parfor (k = 1:4, 0) ran in the client: [1 4 9 16]; pool open: 0
generate_frame inside parfor (k = 1:2, 0) equals a direct call: 1
```

**Evidence, the rectangle.** A scratch test opened a hidden figure (`'WindowStyle', 'normal'`) with axes filling it and two text `uicontrol`s as `show_x_center` and `show_y_center`, as `mandelbrot_gui` creates them. It set the globals `resolution = [60, 40]`, `center = -0.5`, `width = 3`, `zoom_rect_frac = 0.2`, `zoom_rect_size = zoom_rect_frac * resolution` and `app_mode = 'explore'`, and called `show_frame` on a real frame, `generate_frame(3, -0.5, [60, 40], 50, 0, 'cpu')`. The axes' `CurrentPoint` is read-only in R2024a ("Unable to set the 'CurrentPoint' property of class ''Axes'' because it is read-only"), so the test sets the figure's `CurrentPoint` instead, which updates the axes' `CurrentPoint` as a real pointer move would. At each of four points it called `explore_mouse_move` and asserted that the rectangle's position equals `[CurrentPoint(1, 1:2) - zoom_rect_size / 2, zoom_rect_size]`, then did the same once more through the installed `WindowButtonMotionFcn`, and redrew. The figure is held to a minimum width wider than 60 pixels, hence the fractional x coordinates. Output for the new code, verbatim:

```
show_frame from: G:\My Drive\coding projects\mandelbrot-explorer\show_frame.m
zoom_rect class: matlab.graphics.primitive.Rectangle
pointer manager installed on figure: 0
position after show_frame (CurrentPoint at its default): [-6 37 12 8]
CurrentPoint [14.328125 21] -> Position [8.32812 17 12 8]            expected [8.32812 17 12 8]            isequal 1 | readout -1.28359, 0.283594
CurrentPoint [0.734375 40]  -> Position [-5.26562 36 12 8]           expected [-5.26562 36 12 8]           isequal 1 | readout -1.96328, 0.963281
CurrentPoint [28.390625 1]  -> Position [22.3906 -3 12 8]            expected [22.3906 -3 12 8]            isequal 1 | readout -0.580469, -0.419531
CurrentPoint [6.359375 34]  -> Position [0.359375 30 12 8]           expected [0.359375 30 12 8]           isequal 1 | readout -1.68203, 0.682031
via WindowButtonMotionFcn, CurrentPoint [21.359375 31]: [15.3594 27 12 8]
after second show_frame: old handle valid 0, new handle valid 1, rectangle-like objects in axes 1
explore_test: all assertions passed
```

The same test run on the HEAD copies, reading the position with `getPosition`, printed the same positions, readouts and redraw line; only the file path and these two lines differed:

```
zoom_rect class: imrect
pointer manager installed on figure: 1
```

**Call sites, and why the list is exhaustive.** `git grep -n -I` over every tracked file, this plan excluded, for `nanmin`, `imrect`, `setPosition`, `gpuArray`, `parfor`, `canUseGPU`, `'gpu'` and the bare global `zoom_rect` found: the three `nanmin` calls in `generate_frame.m`; `imrect` only in `show_frame.m`; `setPosition` only in `explore_mouse_move.m`; `zoom_rect` read or written only in those two files (`zoom_rect_frac` and `zoom_rect_size` are different names); `gpuArray.linspace` only in `frame_grid.m`; the two `parfor` loops in the drivers; `canUseGPU` only in the golden harness; and `'gpu'` as code only in `generate_frame.m`, `frame_grid.m`, `explore_click.m` and the harness, and otherwise only in comments, such as the drivers' `% 'cpu' or 'gpu'`. No string reference to any of them (`feval`, `str2func`, `exist`) exists, and no ancestral or excluded directory remains (O1.1). Afterwards the same grep finds `nanmin` and `setPosition` nowhere, and `imrect` only in the two lines of `show_frame.m`'s help that say what the rectangle replaced. No signature changed, so no caller needed editing.

**`checkcode`, before → after:** `generate_frame.m` 3 → 0 (the three `nanmin` messages); `show_frame.m` 2 → 1 (the `imrect` message goes, the `global` stays); `explore_mouse_move.m` 1 → 1 (the `global`); `mandelbrot.m` 8 → 8; `mandelbrot_gui.m` 35 → 35. The two drivers changed only in their help text, so `check_stage1` with an empty rename map against their HEAD copies returned `1` for both. Every line of the five touched files is 100 characters or fewer.

**Golden output.** The harness covers `generate_frame` on the CPU and GPU paths; a GPU was available, so all 12 entries ran, and the fallback was never taken. Verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**New findings:** none. The per-frame warning and the lost white underlay are consequences of this item, recorded above, not bugs.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.6 — tests and buildfile</h5></summary>

<div style="margin-left:1.5em">

Item O2.6: a `matlab.unittest` suite for the compute core in `tests/`, and a `buildfile.m` at the repo root with a `check` task and a `test` task. GitHub Actions was left out, because which remote it would run on waits on Q5; Q5 now says so. No source file was changed, only new files were added, so no call site could move, and the golden reference was not recaptured.

**Files.** `tests/mandelbrot_test_case.m` (40 lines) is an abstract base class, and every test class derives from it. It does two things. Its `TestClassSetup` puts the repo root on the path with a `PathFixture` for the life of each class. This was found to be needed, not assumed: the first build failed every test with `Undefined function 'depth_to_rgb'`, because the test runner makes `tests/` the current folder while it runs a test folder that is not on the path (a probe printed `pwd` from inside a test), and the repo root had been reachable only as the current folder. It also has the `pending_bug` method, described below. The five test classes are `test_escape_depth.m` (72 lines), `test_generate_frame.m` (129), `test_frame_grid.m` (78), `test_pixel_coordinates.m` (84) and `test_depth_to_rgb.m` (49), one per unit under test. The names are snake_case like the rest of the repo. That includes the class names, which must match their files, so the skill's TitleCase allowance for classes was not used. `which(..., '-all')` returned nothing for `mandelbrot_test_case`. Each header follows the `generate_frame.m` shape as far as a test class allows: a summary line, a `runtests` usage line, prose, and `See also`. `buildfile.m` and the `pending_bug` method also have `Inputs` and `Output` blocks. Every line is 100 characters or fewer, with no tabs and no trailing whitespace.

**Pending tests.** Each test that waits on an open bug is written as it should pass once that bug is fixed. Its first statement is `pending_bug(test_case, '<bug id>', '<what it checks>')`, which calls `assumeFail`, so the test is reported as Incomplete ("Filtered by assumption"), not Failed, and the build passes. To turn a test on, Stage 4 deletes that one line. `grep -n pending_bug tests/*.m` lists them all, and each bug in section 0.4 now ends with "Pending test: ..." naming its tests. The B2.3 test makes its `pending_bug` call before anything else, because the `generate_frame` call below it never returns today. Eight test points from six methods:

| test | bug | checks, once fixed |
|---|---|---|
| `test_escape_depth/one_escapes_at_step_two` | B1.1 | `escape_depth(1, 0, 100, false)` is 2, the CPU path's count (today 1) |
| `test_generate_frame/cpu_and_gpu_agree` | B1.1 and B1.2 | CPU and GPU depth maps are identical on three frames, log colour off and on |
| `test_pixel_coordinates/core_inverts_frame_grid` (3 frames) | B1.3 | `complex_at_pixel` at pixel (k, j) is `frame_grid`'s point for column k, row j |
| `test_generate_frame/interior_pixels_stay_nan` | B1.4 | pixels that never escape (exactly c = -1 and c = 0 here) are NaN in the depth map |
| `test_generate_frame/frame_inside_set_returns` | B2.3 | an 8-by-8 frame around c = -0.1, wholly inside the set, returns |
| `test_generate_frame/deep_zoom_without_advanpix` | B2.4 | at width 1e-12 without `mp`, `generate_frame` returns a `double` map of the right size |

B1.4 was not on the item's list. It was added because the item's rule is that the tests must not treat buggy behaviour as correct, and every honest check of interior pixels in `generate_frame`'s output meets B1.4. Without the pending test, the only choices were to assert today's frame-minimum fill or to say nothing about the interior. B1.4's own text says "keep NaN", so the expectation is not a guess.

**What passes today, and what it deliberately does not claim.** `test_escape_depth` checks the kernel directly. `c = 0` and `c = -1` never escape (cap 1000, log colour off and on). `|c| > 2` escapes on step 0, which holds whether the orbit starts at 0 or at `c`. `c = 1/4 + ε` for ε = 1e-4 and 1e-5 escapes within 10% of `π / √ε` (310 and 989 steps today), later for the smaller ε. The cap stops the count: NaN at cap 250, finite at 400, for a point that escapes near step 310. And `log_colour` gives `log(depth + 1)`. The kernel's count for `c = 1` is the one start-dependent fact, and it is asserted only in the pending B1.1 test, at the CPU convention's value of 2, worked out by hand: from `z = 0`, `z1 = 1`, `z2 = 2` (not above 2), `z3 = 5`, so step index 2, counting from 0. `test_generate_frame` checks the CPU path against a plain per-pixel iteration from `z = 0`, written in the test file, on a 7-by-5 frame above the real axis whose pixels all escape. That fixes the size and orientation too, because the frame is not symmetric top to bottom. It also checks that the grid point exactly at `c = 1` gets depth 2, that a 5-by-4 frame just right of the cusp escapes after 283 to 345 steps, that `log_colour` is `log(depth + 1)`, and, on the GPU, that a gathered `double` map of the right size comes back. `test_frame_grid` checks size, class, orientation (column 1 at the left, row 1 at the top), exact endpoints, even spacing, the default mode, and that the GPU grid is bit-equal to the CPU grid and is a `gpuArray`, over five frames including deep and non-square ones. `test_pixel_coordinates` checks that `pixel_to_complex` gives exactly what `complex_at_pixel` gives for the frame in the globals, at seven pixels per frame, including fractional pixels and pixels outside the frame. It also checks that above a width of 1e-11 the wrapper writes no global. Each test that sets the globals restores their old values at teardown. `test_depth_to_rgb` checks that the minimum maps to the first row and the maximum to the last, that values in equal steps map linearly, that a constant or all-NaN frame takes the first row, and the size and class for `double` and `single` colormaps. None of these asserts B1.3's current half-pixel offset, B1.4's frame-minimum fill, or B2.22's linear indexing of `pixel_coords`. A test asserting that `complex_at_pixel` reads a column vector like a row was written and then removed, because an `arguments` block (O2.4) could reasonably reject that input. `test_frame_grid`'s row endpoints and spacing do pin today's frame height. That is the grid as designed, not a bug, but B1.3's square-pixel option would change it, so B1.3 now says so, and so does the class header.

**Tolerances.** Exact equality everywhere except two spacing comparisons, where the tolerance is `8 * eps(abs(center) + width)`. A tolerance scaled to the width alone, `1e-12 * width`, failed on the 1e-6-wide frame. There `linspace`'s steps differ from `width / (n - 1)` by up to 1.1e-16, a rounding step at the size of the coordinates (about 0.9), which is far above 1e-18.

**Checking that the pending tests test the right thing.** Two scratch copies of the repo were made outside it, with every `pending_bug` line deleted except B2.3's. On the code as it stands, all seven of those test points fail, and so does nothing else (47 passed, 7 failed, plus B2.3 still filtered). The B2.4 test fails with `Unable to resolve the name 'mp.Digits'`. A second copy also got three stand-in fixes. `escape_depth` was started at `z = 0`. The final NaN fill in `generate_frame` was removed. `complex_at_pixel`'s offset was made the exact inverse of `frame_grid`, with centre `(resolution + 1) / 2`, spacing `width / (resolution(1) - 1)` across and `height / (resolution(2) - 1)` down. With those, the B1.1, B1.3 and B1.4 tests passed. `cpu_and_gpu_agree` still failed, because B1.2 was not fixed, and so did B2.4. The stand-in `z = 0;` also broke both GPU tests, with `parallel:gpu:compiler:FunfunUsage`, because GPU `arrayfun` will not let `z` change from real to complex. With `z = complex(0, 0);` the GPU tests passed again (52 passed, 2 failed, B2.4 and `cpu_and_gpu_agree`), and on a 12-by-8 frame the CPU and GPU maps were then identical. B1.2 shows only on deeper frames, which the test also covers. This is a note for the B1.1 fix, now appended to B1.1, not a new bug. The stand-in fixes were throwaway code in the scratch copies, and none of them went into the repo.

**The `check` task, and why `tools/` is out.** `CodeIssuesTask(["*.m", "tests"])` checks the twelve root `.m` files, `buildfile.m` included, and all of `tests/`. Its default thresholds were read from a live task in R2024a, `ErrorThreshold` 0 and `WarningThreshold` Inf, so it fails on any error and only reports warnings. That was kept, because the existing code carries 47 warnings that O2.1 and O2.2 will clear (35 in `mandelbrot_gui.m`), and a warning threshold now would fail the build on known, already-filed issues. The new files add three, all in `test_pixel_coordinates.m`: the `global` declarations in the helpers that set and restore `pixel_to_complex`'s globals. Testing that wrapper needs them, and they go with O2.2. `checkcode` on every other new file returns 0 messages. `tools/` is left out on purpose. It is the cleanup's own scaffolding (`canon`, `check_stage1`, `assert_rename_bijection`, the golden harness), it depends on the undocumented `mtree` API pinned to R2024a, its correctness is shown by its own runs logged in this plan, and it is not part of the explorer. A code-health gate on the product should not fail because of the cleanup's tooling. The built-in task classes need R2023b or later, though `buildfile` itself dates from R2022b; the header says so.

**Build output.** `"C:\Program Files\MATLAB\R2024a\bin\matlab" -batch "buildtool"`, from the repo root. That runs the default tasks, `check` then `test`, the same as `buildtool check test`. Verbatim, except that the eight "was filtered" diagnostic blocks and the progress dots between the two summaries are cut, since the Failure Summary lists the same eight. The build exited with status 0, and testing took 2.6 s:

```
** Starting check
Analysis Summary:
    Total Files: 18
         Errors: 0 (Threshold: 0)
       Warnings: 50 (Threshold: Inf)
** Finished check

** Starting test
Failure Summary:

     Name                                                             Failed  Incomplete  Reason(s)
    ==============================================================================================================
     test_escape_depth/one_escapes_at_step_two                                    X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/cpu_and_gpu_agree                                        X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/interior_pixels_stay_nan                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/frame_inside_set_returns                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix                               X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=whole_set)              X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=deep)                   X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=tall)                   X       Filtered by assumption.


Test Summary:
    Total Tests: 55
         Passed: 47
         Failed: 0
     Incomplete: 8
       Duration: 2.5555 seconds testing time.
                 
** Finished test
```

A GPU was available, so the GPU tests ran. Without one, `assumeTrue(canUseGPU())` filters them too: `test_frame_grid/gpu_matches_cpu` (five frames) and `test_generate_frame/gpu_returns_gathered_frame`.

**Golden output.** No source file changed. Verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**Call sites.** None changed: the item adds files and edits none. The new files call `escape_depth`, `generate_frame`, `frame_grid`, `complex_at_pixel`, `pixel_to_complex` and `depth_to_rgb` with the signatures in their current headers, and the passing run is the evidence that those signatures hold. `git status` before the commit showed only `buildfile.m`, `tests/` and this plan. `buildtool` left no cache folder behind.

**Left for later.** GitHub Actions via `matlab-actions/run-build`, which waits on Q5. A `canUseGPU` stand-in for testing `generate_frame`'s no-GPU fallback inside the suite was not added: O2.5 tested that fallback by shadowing `canUseGPU` on the path, which is too invasive for a shared suite. **New findings:** none filed. The real-to-complex constraint on the GPU kernel is a note on B1.1, not a separate bug.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.7 — movie progress and output path</h5></summary>

<div style="margin-left:1.5em">

Item O2.7, done: GO! asks where to save its movie, shows a waitbar of the frames written while it renders, and can be stopped from that waitbar's Cancel button, keeping the frames written. The frames of the movie are unchanged.

**Still accurate?** I re-located it by name. `go_button_callback` in `mandelbrot_gui` called `write_movie('movie', movie_frame_rate, numel(widths), render_frame)`, so it wrote `movie.mp4` (or `movie.avi` without MPEG-4, B3.2) to whatever folder was current, without asking, and overwrote any file of that name. Nothing reported progress: `write_movie` loops over blocks of frames (B2.29) and said nothing between them, and since O2.1 there is no other movie loop. So both halves of the item were still real.

**Progress: per block, not per frame.** I weighed a `parallel.pool.DataQueue` with `afterEach`, sent once per frame from the `parfor` body, against a report from `write_movie`'s own loop after each block is written. I chose the block. It needs no Parallel Computing Toolbox, since it runs in the client between `parfor` loops, so it behaves the same with a pool, without one and without the toolbox. It is deterministic: exactly one call per block, in order, the last with every frame written, where `afterEach` callbacks arrive when the client gets round to them and can still be pending when the `parfor` returns. And the place where progress is reported is also the only place a stop can take effect, since a `parfor` cannot be left part way. The cost is coarseness: a block is 4 frames per pool worker (B2.29), 40 frames with this machine's 10 workers, so at the launch resolution an update comes about every 7 s (B2.29's run: 300 frames in 50 s). For the movies where progress matters, the long ones, that is many updates: 1800 frames is 45. For the launch default, 60 frames, it is 2, over about 10 s. I left the block size alone, since it is what keeps the workers busy, and Q2 lists the per-frame queue as the alternative.

**`write_movie`.** It takes an optional seventh input, `progress`, a function `(frames_written, n_frames) -> stop`. After each block is written, `write_movie` calls it; if it returns true, no further block is rendered, the loop ends, and the `onCleanup` closes the writer, so the file holds frames 1 to `frames_written`, playable, the policy B2.29 chose for a failed movie. A new second output, `frames_written`, says how many frames the file holds. With no `progress` it behaves exactly as before, and a caller asking for one output sees no change, so the existing calls needed nothing. The header documents both.

**`movie_waitbar`, new.** `[progress, progress_bar] = movie_waitbar(n_frames, window_title)` opens a `waitbar` with a Cancel button, saying `0 of n frames written`, and returns the function `write_movie` takes. Each call fills the bar, says `k of n frames written`, and returns true once Cancel has been pressed, the window closed, or the waitbar deleted. Cancel cannot interrupt the block being rendered, so it greys itself out and reads `Stopping` until the block is written. It is a file of its own rather than a local function of the GUI so that it can be tested headlessly, as it now is. A press of Cancel can be run inside `waitbar`'s own first `drawnow`, before `movie_waitbar` returns; the first version then set the `'canceling'` flag to false and lost that press, which the GUI's cancel test found (below), so the flag is now only ever set, to true, and read as false while unset.

**GO!.** After working out the movie's centre and widths as before, GO! calls `movie_profile` once (warning there without MPEG-4, as before), then works out where to write, then opens the waitbar, registers `onCleanup(@() delete(progress_bar))` so that the waitbar closes whether the movie finishes, is stopped or fails, and calls `write_movie` with the profile and the progress function. It prints `Movie written to <path>` as before, or `Movie stopped after k of n frames, written to <path>` when Cancel stopped it. The scratch runs below show the GUI is still the current figure afterwards, as at HEAD.

**Output path: a save dialog, with a launch input to skip it.** A new local function, `movie_file_name`, asks with `uiputfile`, offering `movie.mp4` (`movie.avi` without MPEG-4) in the current folder, the file GO! wrote before, filtered to the profile's extension; the dialog asks before overwriting. Cancelling it makes GO! print `GO! cancelled: no movie written.` and return before opening any waitbar. Whatever name is chosen, its extension is dropped before it reaches `VideoWriter`, which adds the profile's own: I checked that `VideoWriter('x.avi', 'MPEG-4')` writes `x.avi.mp4`, so without this a name typed with the wrong extension would get two. For tests and scripts there is a non-interactive path: a new launch input, `movie_file`, which is the `explorer_state` property of the same name, the O2.4 pattern. Empty, the default, means ask; text means write there without asking, its extension likewise replaced, a relative path taken from the current folder when GO! is pressed. It is checked by `mustBeTextScalar` and stored as char. I made it a launch input rather than only a property because a script that renders a movie then needs no dialog either. The dialog cannot run headlessly: `uiputfile` under `matlab -batch` waited until the 90 s `timeout` I ran it under killed it. So no test may reach it, and none does: each test that presses GO! launches with `movie_file` or puts a stand-in `uiputfile` first on the path. Q2 has a row for these choices.

**Call sites, and why the list is exhaustive.** `git grep -n -I -e write_movie -e movie_waitbar -e movie_file_name -e uiputfile -e waitbar -e movie_file` over every tracked file but this plan, with `-w` for the shorter names, finds `write_movie` called only by `go_button_callback` and by `tests/test_write_movie.m`, and `movie_waitbar` only by GO! and its new test; every other hit is a header or comment. `write_movie`'s change is additive (an optional last input, a second output), so the tests' existing calls are untouched. `go_button_callback` is still reached only as GO!'s `Callback`. `which('movie_waitbar', '-all')` and `which('movie_file_name', '-all')` were empty before the files were added, so neither shadows anything; `movie_file_name` is local to `mandelbrot_gui.m`. The `movie_file` input adds a property to `explorer_state` and a row to the GUI's launch-input tests (`launch_defaults`, the inputs test, the checked-inputs test). No ancestral or excluded directory remains (O1.1).

**Evidence: GO! at HEAD and now.** A scratch runner, `run_o27`, in a scratch folder outside the repo, ran each case in its own `matlab -batch` process with its own empty run folder as the current folder. For HEAD it put an export of HEAD's tree (`git archive`) first on the path. It opened a pool, launched the GUI at 200 by 120 with `zoom_exponent` 1 and `movie_seconds` 3 (90 frames, so blocks of 40, 40 and 10), switched to Movie, typed `-0.75` and `0.1` as the centre, and pressed GO! through its callback; the working tree's runs also passed `movie_file` as `zoom.mov`, in the run folder, to see the extension replaced. Case `logged` put first on the path a copy of `movie_waitbar.m` whose only change is one `fprintf` of each progress call. Case `cancel` started a timer that presses the waitbar's Cancel, by calling the button's callback, as soon as the button exists. Case `nopool` set the parallel preference `AutoCreate` to false for the run, restored afterwards (checked: 1 before and after), so that there was no pool and the `parfor` loops ran in the client. R2024a, verbatim, the scratch path cut to `<scratch>` (the HEAD run's lines are the same in shape):

```
head: movie.mp4, 90 frames, 200x120, 162930 bytes
new: Movie written to <scratch>\run_new\zoom.mp4
new: current figure after GO! is the GUI: 1
new: waitbars left open: 0
new: zoom.mp4, 90 frames, 200x120, 162930 bytes
logged: progress 40 of 90, stop 0
logged: progress 80 of 90, stop 0
logged: progress 90 of 90, stop 0
logged: waitbars left open: 0
cancel: pressing Cancel
cancel: Movie stopped after 40 of 90 frames, written to <scratch>\run_cancel\zoom.mp4
cancel: current figure after GO! is the GUI: 1
cancel: waitbars left open: 0
cancel: zoom.mp4, 40 frames, 200x120, 95650 bytes
nopool: AutoCreate 1 -> 0
nopool: Movie written to <scratch>\run_nopool\zoom.mp4
nopool: waitbars left open: 0
nopool: zoom.mp4, 90 frames, 200x120, 162930 bytes
nopool: no pool
```

(The `logged:` prefix on the progress lines is added here; the copy printed `progress 40 of 90, stop 0`.) Three progress calls for three blocks; the path given was honoured, `.mov` replaced by `.mp4`; the waitbar was closed every time; with no pool the movie and the waitbar work as with one. The `cancel` case above is the second run: in the first, the timer pressed Cancel inside `waitbar`'s first `drawnow` and `movie_waitbar` then reset the flag, so all 90 frames were written; that is the lost press fixed above.

**Evidence: the frames.** A second scratch function decoded every movie with `VideoReader` and compared it frame by frame with HEAD's, verbatim:

```
run_new/zoom.mp4 vs run_head/movie.mp4: 90 and 90 frames; frames 1 to 90 compared, 90 identical, largest difference 0 grey levels
run_logged/zoom.mp4 vs run_head/movie.mp4: 90 and 90 frames; frames 1 to 90 compared, 90 identical, largest difference 0 grey levels
run_cancel/zoom.mp4 vs run_head/movie.mp4: 40 and 90 frames; frames 1 to 40 compared, 39 identical, largest difference 127 grey levels
run_nopool/zoom.mp4 vs run_head/movie.mp4: 90 and 90 frames; frames 1 to 90 compared, 90 identical, largest difference 0 grey levels
```

Every full movie decodes to exactly HEAD's frames. The stopped movie's one difference is its last frame, frame 40 (mean difference 1.97 grey levels, 38.7% of samples). That is the MPEG-4 encoder ending the stream there, not the stop: a third scratch check wrote a moving pattern with `write_movie`, 10 frames stopped after 6, against a movie of only 6 frames and against the first 6 frames of the full 10, verbatim:

```
MPEG-4: stopped after 6 of 10 vs a 6-frame movie: 6 of 6 frames identical; vs frames 1-6 of the 10-frame movie: identical [true true true true true false]
Motion JPEG AVI: stopped after 6 of 10 vs a 6-frame movie: 6 of 6 frames identical; vs frames 1-6 of the 10-frame movie: identical [true true true true true true]
```

So a stopped movie is exactly the shorter movie the same frames make, and with MPEG-4 the last frame of any movie is encoded unlike the same frame in the middle of a longer one; Motion JPEG, which codes each frame alone, matches throughout. Every scratch movie and folder was deleted afterwards (one temporary folder `rmdir` could not remove while a reader still held it was removed by hand), and each pool closed with its process.

**Tests.** 150 → 160. `test_write_movie`: `progress_is_reported_after_every_block` (blocks of 3 over 10 frames: calls `[3 10; 6 10; 9 10; 10 10]`, 10 frames written, and 10 again with no progress function) and `progress_can_stop_the_movie`, with both profiles (asked to stop from 4 frames: calls `[3 10; 6 10]`, `frames_written` 6, a closed file of frames 1 to 6 in order, deletable). New class `test_movie_waitbar`, five tests: the title, tag and message as progress is reported, returning false; Cancel greys out and relabels, keeps the window, and makes the next call return true; a press before the first report is kept; the close request does the same as Cancel; a deleted waitbar asks to stop without error. How far the bar is filled is not checked, since `waitbar` draws it with a Java component (`hgjavacomponent`), not a patch. `test_mandelbrot_gui`: `go_leaves_the_view_alone` now launches with `movie_file` `zoom.mov` and checks that `zoom.mp4` (or `.avi`) is the one file written and that no waitbar is left; new `go_asks_where_to_save_the_movie` puts a stand-in `uiputfile` first on the path, which records its inputs and returns what the test sets, and checks the dialog's filter and offered file, that cancelling writes nothing and opens no waitbar, and that `clip.mov` chosen in a subfolder is written there as `clip.mp4`; new `go_cancel_keeps_the_frames_written` launches at 200 by 120 with a movie of one block and two frames more, presses Cancel from a timer, and checks the message, a closed file of exactly the first block, and no waitbar left. The GO! tooltip, launch-default, launch-input and checked-input tests gain the new phrase and input. `mandelbrot_test_case` names the new class in its `See also`. To see that the tests can fail, I ran the 11 progress, cancel and GO! tests against three broken copies, put back afterwards (checked with `cmp`), verbatim:

```
MUTANT nobreak: 11 run, 3 failed: test_write_movie/progress_can_stop_the_movie(profile=chosen), test_write_movie/progress_can_stop_the_movie(profile=avi), test_mandelbrot_gui/go_cancel_keeps_the_frames_written
MUTANT reset_flag: 11 run, 1 failed: test_mandelbrot_gui/go_cancel_keeps_the_frames_written
MUTANT no_cleanup: 11 run, 3 failed: test_mandelbrot_gui/go_leaves_the_view_alone, test_mandelbrot_gui/go_asks_where_to_save_the_movie, test_mandelbrot_gui/go_cancel_keeps_the_frames_written
```

`nobreak` drops `write_movie`'s `break`, `reset_flag` puts back the `setappdata(..., 'canceling', false)` that lost an early press, and `no_cleanup` drops GO!'s `onCleanup`, leaving the waitbar open.

**New finding, O3.10.** The cancel test first launched at 64 by 48 and failed in `start_gui`, not in GO!: the figure's height read 104 less 5.7e-14 pixels against an exact check. Filed as O3.10 and not fixed here; the test launches at 200 by 120.

**Checks**, MATLAB R2024a (24.1.0.2537033). `golden_harness` replay, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

The item touches only the movie, which the harness deliberately avoids, so this was expected. `buildtool`, exit status 0, verbatim summaries:

```
** Starting check
Analysis Summary:
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 37 (Threshold: Inf)
** Finished check

test_mandelbrot_gui/colour_buttons_stay_inside_their_group_once_drawn was filtered.
    Test Diagnostic: Pending B2.36: both groups' buttons inside the inner area of a drawn window

Test Summary:
    Total Tests: 160
         Passed: 159
         Failed: 0
     Incomplete: 1
       Duration: 196.8771 seconds testing time.
** Finished test
```

At HEAD, O2.4's entry records 33 files, 37 warnings and 150 tests (one pending on B2.36). `checkcode`, HEAD → now: `mandelbrot_gui.m` 37 → 37, `write_movie.m` 0 → 0, `explorer_state.m` 0 → 0, `tests/test_write_movie.m` 0 → 0, `tests/test_mandelbrot_gui.m` 0 → 0; new `movie_waitbar.m` 0 and `tests/test_movie_waitbar.m` 0. `test_write_movie`'s recorder writes into a `containers.Map`, a handle, which Code Analyzer reads as an unused assignment, so that line carries `%#ok<NASGU>` with the reason. Every touched line is 100 characters or fewer, with LF line endings. `git status --ignored` lists no new movie: the only one is still the empty, ignored `movie.mp4` at the repo root, dated 2026-11-25 22:01, there before this item, unchanged.

**Plan items.** O2.7 ticked. O2.8 and the T5 row of 3.1.4 now say T5's idea, progress from the movie loop, is realised, so nothing of T5 is left. Section 2's GUI row says what GO! now does. Q2 has a row for the choices. O3.10 is new. The 0.3 heading stays 🚧: O1.4 is still open. No bug or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O2.8 — convert the alternative blocks</h5></summary>

<div style="margin-left:1.5em">

Item O2.8: converted the last two commented-out blocks with a convert verdict, T7 and T11, both in `mandelbrot_gui.m`, into prose notes, and removed their dead lines. The other three rows of the item had already gone: T13 and T14 in B2.13, T5 with `mandelbrot.m` in O2.1, its idea realised in O2.7. I found each block by its quoted content, not its recorded line number (T7 was at 283, T11 at 527-549), and read its row in 3.1.4 first. Both verdicts are *alternative*, and both rows already said what each idea had become, so I did not re-judge either.

**T7.** The line `% set(0,'DefaultFigureWindowStyle','normal');` is gone, with the two prose lines above it, `%%% Turn off default figure menu properties %%%` and `% Mandelbrot set explorer`. O1.5 kept those two only because they still headed T7; with T7 gone they headed nothing, and the menu-bar default they named went in O1.5 (T8). The idea is now in the comment above the `figure` call, which already said why `WindowStyle` comes before `Position`. It now adds that an earlier version set this as a root default, `DefaultFigureWindowStyle`, and that it is now set on the app's own figure, so the session's defaults are untouched (B2.12). The header already said the same in its first paragraph, so nothing else needed changing.

**T11, and why it is a note and not a feature.** The idea, controls that scale with the window, is superseded by B2.27's layout. Every control and both button groups are placed in pixels, each sized to its text's `Extent` (B2.32), and the figure is sized to the frame plus the 56-pixel row, so the frame is shown one screen pixel per frame pixel. Normalized controls would shrink with the window while their font does not, so their text would be cut short, the fault B2.27 and B2.32 fixed. So I took the first branch of the item: the 23 lines are gone, and the header's Layout paragraph now says an earlier version made the controls scale with the window in normalized units, and why the layout is now fixed pixels sized to the frame. No section 4 feature was added, since nothing asks for a resizable layout beyond this old block. The prose line above the block, `% Change units to normalized so components resize automatically.`, gave the block's reason and was wrong for the one live line under it, `fig.Units = 'normalized';`, which moves no control. It now says that the figure's own units are normalized, as `fit_figure_to_frame` and `launch_fits_screen` leave them, and that the controls stay in pixels. The live line is unchanged.

**What a window resized by hand does.** I worked this out from the code and did not run it, since that would mean launching the GUI and dragging its edge. No `SizeChangedFcn` or `ResizeFcn` is set anywhere outside `tests/` (`git grep`), and only `set_resolution` calls `fit_figure_to_frame`, so nothing lays the window out again. The controls are in pixels, so the row stays at the bottom left at its size. The axes are in normalized units after the launch, so they stretch with the window: their bottom edge stays at the same fraction of the height, 56 of 656 pixels at the default 1100x600. `show_frame` draws with `imagesc` and `axis off`, with no `axis image`, so the frame stretches with them and loses its aspect ratio, and it is not computed again at the new size. A taller window opens a black gap between the row and the frame. A shorter one brings the frame's lower edge down under the row, where the controls hide it, since a `uicontrol` is always drawn over axes. Clicks and the zoom rectangle still land on the right frame pixel, since both use the axes' `CurrentPoint`, in data units. Choosing a resolution from the menu lays the window out again. The header's Layout paragraph now says this in short. It is a known limit, and the header said before this item that a window resized by hand is not laid out again. So I did not file it as a bug; it is the user's call whether it should be one.

**Comment-line count** (lines matching `^\s*%`), HEAD → now: 583 → 566. Removed: T7 and its two headings, 3; T11 and the two prose lines above it, 25; and the two comment lines rewritten, the Layout paragraph's last line and the line above `figure`, 2; 30 in all. Added: 8 for the Layout paragraph, 3 above `figure` and 2 above `fig.Units`, 13 in all. 583 − 30 + 13 = 566. `git diff --stat` gives 13 insertions and 31 deletions; the one deletion that is not a comment is the blank line after T7.

**Call sites, and why the list is exhaustive.** Nothing but comments changed, so no identifier, signature or live statement did. `git grep -n -I -i` over every tracked file except this plan, for `DefaultFigureWindowStyle`, `resize automatically` and `Units = 'normalized'`, found before the edit only T7, T11 and its prose line, and the live `Units` lines (`fig` and `frame_axes` at launch, in `fit_figure_to_frame` and `launch_fits_screen`), all in `mandelbrot_gui.m`. The one other hit, `fig.Units = 'normalized';  % as mandelbrot_gui leaves it` in `tests/test_explore_click.m`, is still true. After the edit only the live lines are left, and T7's new note, which names `DefaultFigureWindowStyle`. No ancestral or excluded directory remains (O1.1), and the README mentions neither block.

**Checks**, MATLAB R2024a (24.1.0.2537033). `check_stage1(old, new, {})`, old being `git show HEAD:mandelbrot_gui.m` copied outside the repo, verbatim:

```
mandelbrot_gui =

  logical

   1
```

Golden replay, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

`checkcode` on `mandelbrot_gui.m`, HEAD → now: 37 → 37. `buildtool`, the same 35 files, 37 warnings and 160 tests as O2.7's entry records; exit status 0, verbatim summaries:

```
** Starting check
Analysis Summary:
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 37 (Threshold: Inf)
** Finished check

test_mandelbrot_gui/colour_buttons_stay_inside_their_group_once_drawn was filtered.
    Test Diagnostic: Pending B2.36: both groups' buttons inside the inner area of a drawn window

Test Summary:
    Total Tests: 160
         Passed: 159
         Failed: 0
     Incomplete: 1
       Duration: 197.8432 seconds testing time.
** Finished test
```

**Plan items.** O2.8 ticked. The T7 and T11 rows of 3.1.4 say what each became. Every row of the triage table now has its outcome, a deletion, a conversion, or a block that went with its file, and none was *unknown*. The 0.3 heading stays 🚧: O1.4 is still open. No bug, organizational item or optimization was filed; the hand-resize behaviour above is left to the user.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.2 — .gitignore</h5></summary>

<div style="margin-left:1.5em">

Item O3.2, done by extending `.gitignore`, which held `*.asv`, `movie.avi` and `*.mp4`.

Final `.gitignore`: `*.asv`, `*.avi` (replacing `movie.avi`), `*.mp4`, `*.mj2`, `slprj/`, `codegen/`, `*.mex*`, `*.mat` with the exception `!tools/golden_ref.mat`, and `.buildtool/`.

`*.mat` is ignored with an exception rather than skipped, because the only tracked `.mat` is `tools/golden_ref.mat`, the golden reference, and any stray cache or result file should stay out of the tree.

`.buildtool/` is included because R2024a's `buildtool` does write that folder at the repo root, an empty directory tree named for the release (`.buildtool/24.1.0.2537033`), observed after one headless `buildtool` run (55 tests, 47 passed, 0 failed, 8 incomplete by assumption). Git does not show an empty directory, so the entry guards against it holding files later. The earlier note under the test-suite item that `buildtool` left no cache folder was about `git status` output, which cannot see empty directories.

`resources/project/` was skipped, since no MATLAB Project exists in this repo.

Verification: `git status --ignored --short` after the change shows only `M .gitignore` and the ignored `!! movie.mp4`. `git check-ignore -v tools/golden_ref.mat` printed nothing and exited 1, so the reference is not ignored. `git ls-files -ci --exclude-standard` printed nothing, so no tracked file became ignored.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.4 — window title</h5></summary>

<div style="margin-left:1.5em">

Item O3.4: the window title, `fig.Name` in `mandelbrot_gui.m`, changed from `'Preliminary Mandelbrot App'` to `'Mandelbrot Explorer'`.

Still accurate: the old string was at `fig.Name = ...` in `mandelbrot_gui.m`, found by name.

Call sites, and why the list is exhaustive: `git grep -n -I -i preliminary` over every tracked file finds the title nowhere else but this plan, where it appears only in old log entries that record what the code did then, which stay as written. No test, header or README names the title.

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: 160 tests, 159 passed, 0 failed, 1 incomplete (the pending B2.36 test), verbatim summary line `Total Tests: 160 / Passed: 159 / Failed: 0 / Incomplete: 1`. Only a string literal changed, so no golden replay was needed for this item; it is run after the last item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.8 — duplicate figure Color</h5></summary>

<div style="margin-left:1.5em">

Item O3.8: the `figure(...)` call in `mandelbrot_gui` passed `'Color', 'k'` twice, once after `'WindowStyle'` and once after `'Position'`. The second pair, after `'Position'`, was deleted; the first stays.

Still accurate: both pairs were present at HEAD, found by name. Both set the same value, so the figure is the same.

Call sites, and why the list is exhaustive: only a name-value pair in the one `figure` call changed, so no identifier or signature did, and `git grep -n "'Color', 'k'" mandelbrot_gui.m` now shows the figure call once.

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: `Total Tests: 160`, `Passed: 159`, `Failed: 0`, `Incomplete: 1` (the pending B2.36 test), 37 Code Analyzer warnings, as before. No golden replay yet; it is run after the last item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.7 — dead readout write</h5></summary>

<div style="margin-left:1.5em">

Item O3.7: deleted the Explore case's own write to the real-part readout in `set_app_mode`, the two lines `show_x_center.String = format_coordinate(real(state.location), ...` and its spacing argument.

Checked first that it is still dead. After the write the case calls `draw_current_frame`, which calls `show_frame`. In explore mode `show_frame` calls `explore_mouse_move(state)` directly (and installs it as the motion callback). That function reads the pointer from the axes and writes both readouts with `set(box, 'String', ...)` through `state.show_x_center` and `state.show_y_center`, the same handles, so the deleted write was overwritten at once, with the value for the pointer and not the stale `state.location`. Nothing reads the box in between. No later change had altered this.

Call sites, and why the list is exhaustive: only one statement in one callback was deleted. `git grep -n show_x_center` shows every other writer and reader of the box unchanged (the Movie case, the callbacks, `explore_mouse_move`, `explorer_state`).

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: `Total Tests: 160`, `Passed: 159`, `Failed: 0`, `Incomplete: 1` (the pending B2.36 test), 37 warnings, as before. Golden replay is run after the last item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.5 — unused control handles</h5></summary>

<div style="margin-left:1.5em">

Item O3.5: dropped the unused left-hand side from the 12 `uicontrol` handles in `mandelbrot_gui.m` that Code Analyzer still flagged NASGU, so each is now a bare `uicontrol(...)` call. The right-hand sides still run, so every control is created exactly as before.

Current list first, by `checkcode(..., '-id')` at HEAD (the item's line numbers were stale): 12 NASGU, at lines 339, 344, 355, 390, 445, 452, 462, 468, 474, 482, 488 and 495, for `explore_mode`, `movie_mode`, `color_mode_bright`, `plus_i_text`, `resolution_input`, `resolution_text`, `color_map`, `color_map_text`, `color_levels`, `color_levels_text`, `max_depth_input`, `max_depth_text`. Of the 15 the item recorded, three are no longer flagged because the code now reads them: `color_mode_smooth` (it sets the group's `SelectedObject`), `gpu_mode` (the GPU-unavailable branch sets `Enable`) and `zoom_level_text` (the `movie_only` list).

Keep or drop: the rule was to keep a name only if later code or tests read it. `git grep -n -w` over every tracked `.m` file for each of the 12 names finds nothing but the assignment itself; the one-time block T11, which used these names, was converted to prose in O2.8. So all 12 were dropped. Each control's role is still given by its `Style`, `String` and the comment above its row; no behaviour or handle read changed.

Call sites, and why the list is exhaustive: the grep above is the whole repo, with no excluded or ancestral directories left (O1.1); the tests find controls with `findall` by `Type`, `Title` or `Style`, not by these variable names, which are local to the function anyway.

`checkcode` on `mandelbrot_gui.m`, before to after: 37 to 25 messages; NASGU 12 to 0; INUSD 25 to 25 (O3.9's).

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: `Total Tests: 160`, `Passed: 159`, `Failed: 0`, `Incomplete: 1` (the pending B2.36 test), `Warnings: 25 (Threshold: Inf)`. Golden replay is run after the last item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.9 — unused callback arguments</h5></summary>

<div style="margin-left:1.5em">

Item O3.9: replaced the unread callback arguments of `mandelbrot_gui`'s 12 nested callbacks with `~`, and dropped `handles`, which no caller supplies.

The item said 25 INUSD warnings; re-run at HEAD, the count was still 25, at `set_app_mode` (reads `event`; `src`, `handles` unused), `go_button_callback` (all three), `enter_x_callback`, `enter_y_callback`, `set_zoom_level`, `set_movie_time`, `set_color_map`, `enter_color_levels`, `enter_max_depth`, `set_gpu_mode` and `set_resolution` (read `src`; `event`, `handles` unused), and `set_color_mode` (reads `event`). Which argument each flag meant was taken from the warning's column. New signatures: `(~, event)` for `set_app_mode` and `set_color_mode`, `(~, ~)` for `go_button_callback`, `(src, ~)` for the other nine.

Dropping `handles` was the item's own text; the brief said to keep arity, and the item's reasoning prevailed since the GUI's comment above the callbacks already says `handles` is never supplied. Callbacks set as function handles are called with `(src, event)` only. The comment block above the callbacks now says that a callback that does not read an argument takes `~`.

Call sites, and why the list is exhaustive: `git grep -n -E` over every tracked `.m` file for the 12 callback names shows no call of any of them outside their `Callback` or `SelectionChangedFcn` assignments in `mandelbrot_gui.m`; the tests reach them by finding the control, whose callback MATLAB calls with two arguments (`find_control` and the `test_mandelbrot_gui` uses of `set_color_map` and the like are string labels, not calls). The `handles` word appears nowhere else in the repo's code.

`checkcode` on `mandelbrot_gui.m`, before to after: 25 to 0 messages (INUSD 25 to 0); the file is now clean, and the repo's Code Analyzer total is 0. The help text of `buildfile.m`'s `check` task said the GUI still carried warnings, unused control handles (O3.5) and unused callback arguments; that comment-only sentence was removed, as it is no longer true.

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: `Warnings: 0 (Threshold: Inf)`, `Total Tests: 160`, `Passed: 159`, `Failed: 0`, `Incomplete: 1` (the pending B2.36 test). Golden replay is run after the last item.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">O3.10 — figure-size tolerance</h5></summary>

<div style="margin-left:1.5em">

Item O3.10: gave the figure-size check in `tests/test_mandelbrot_gui.m`'s `start_gui` the tolerance its axes check beside it already has, `'AbsTol', 1e-6` (pixels), so a figure height of 104 less 5.7e-14 pixels no longer fails a layout that is right.

Still accurate: the check was an exact `verifyEqual(position(3:4), [...])`, found by name in `start_gui`.

The cancel test was moved to a 200 by 120 launch in O2.7 only because of this; I left it as it is, since the tolerance is the fix for the check and the larger launch is a fine, independent choice for a test that renders two blocks of frames.

Call sites, and why the list is exhaustive: only the one `verifyEqual` in the one helper changed; every test that launches the GUI goes through `start_gui`, and a tolerance can only make a check pass that failed by float noise.

Checks, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0: `Warnings: 0 (Threshold: Inf)`, `Total Tests: 160`, `Passed: 159`, `Failed: 0`, `Incomplete: 1` (the pending B2.36 test). Golden replay, run on the tree after all six items of this batch (O3.4, O3.8, O3.7, O3.5, O3.9, O3.10), verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.4 · Stage 4 · Bugs</h3></summary>

<div style="margin-left:1.5em">

Fixes to the items in section 0.4, done in id order, get logged here — what was wrong, the fix, and how it was verified. Re-locate each bug by description, not by its recorded file:line, since Stage 1 renames will have moved it. If a bug turns out to already be fixed as a side effect of Stage 3 (several are marked "moot if" / "dissolved by"), say so and tick it without a code change. If a severity turns out wrong, re-file it in 0.4 under the correct severity's next `n`.

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B1.1 — GPU orbit start</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** Re-located by description, not by line. The kernel `escape_depth.m` began each orbit at `z = c`, while the CPU path in `generate_frame.m` begins at `z = 0`. Both count the same way: the first update is step 0, and the step at which `|z| > 2` first holds is the recorded depth. So the kernel tested `z2` at step 0 where the CPU path tests `z1 = c`. Every point with `|c| <= 2` came out one step shallower on the GPU, and points with `|c| > 2` came out 0 on both, because both `z1` and `z2` are already outside the circle.

**The fix.** One statement in `escape_depth.m`: `z = c;` became `z = complex(0, 0);`. A plain `z = 0;` would make GPU `arrayfun` refuse the kernel, since `z` would change from real to complex (`parallel:gpu:compiler:FunfunUsage`, per the O2.6 log). The loop and its counter were already the CPU path's: `iter` starts at 0, is checked after each update, and steps up by one. With the new start, the same point now gets the same step index on both paths. The header no longer says B1.1 is open. It now says the kernel starts from `z = 0` like the CPU path, and why `z` is `complex(0, 0)`. The signature is unchanged. It is called in three places, found with a grep for `escape_depth` over every tracked file: `generate_frame.m` (the GPU `arrayfun` handle), `tools/golden_harness.m` (`escape_kernel`) and `tests/test_escape_depth.m`. There is no ancestral or excluded directory left to search, since O1.1 deleted those files.

**What was not changed.** The caps still differ, and that is B1.2, not this item. B1.2's to-do entry now notes that the two caps are also off by one. The CPU path's last recorded step is the frame minimum plus `depth_levels - 1`, but the kernel records up to `max_depth = min_depth + depth_levels`.

**Direct check.** This was a scratch script, outside the repo. Over the harness's 30-by-25 grid with cap 200, the kernel now equals a plain per-point iteration from `z = 0`, written in the script, under `isequaln`. Against a copy of the old kernel, the 54 points with `|c| > 2` are 0 under both. All 509 other escaping points moved by exactly +1. The 187 NaN points are the same set. Then `generate_frame` was run on seven frames, CPU against GPU: the harness's three, the three from `cpu_and_gpu_agree`, and `0.3 + 0.5i`, width 0.2, `[33 21]`. Two GPU caps were tried. With the CPU's own effective cap (`min_depth` = CPU minimum − 1), the non-log maps were bit-identical (`isequal`) on all seven. With a generous cap (`min_depth` = 1e5), the maps agree exactly on every pixel whose GPU depth is within the CPU's range: 2366/2400, 1981/2304, 1084/1200, 96/96, 85/100, 43/48 and 639/693 pixels. The rest are pixels that the CPU's cap stops before they escape. With the call as the harness makes it today (`min_depth` = 0), frames 1 and 4 agree on every pixel and frames 3 and 6 on none, which is B1.2. Under the same cap, the log-colour maps differ from the CPU's by at most 1 ulp (4.4e-16), on 582 of 2400 pixels for frame 1 and 1–2 pixels for the others. The depths underneath are identical (`round(exp(map) - 1)`), and `gather(log(gpuArray(d + 1)))` differs from `log(d + 1)` on the same integers, so this is the GPU's `log`, not the iteration. It is filed as 🟡 B3.6, because it would make `cpu_and_gpu_agree` fail even after B1.2.

**Tests.** The B1.1 test `test_escape_depth/one_escapes_at_step_two` is turned on: its `pending_bug` line is deleted, and so is the "today it is 1" comment. The `test_escape_depth` class header no longer describes the two starts. `test_generate_frame/cpu_and_gpu_agree` stays pending, relabelled from `'B1.1/B1.2'` to `'B1.2/B3.6'`. A scratch copy of the repo with its `pending_bug` line deleted still fails 5 of its 6 frame-and-log cases. Frame 1 without log colour passes. `buildtool` from the repo root, R2024a, the eight "was filtered" blocks cut as in O2.6: `check` reported 18 files, 0 errors (threshold 0) and 50 warnings (threshold Inf), the same as before. `test` then printed:

```
Failure Summary:

     Name                                                             Failed  Incomplete  Reason(s)
    ==============================================================================================================
     test_generate_frame/cpu_and_gpu_agree                                        X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/interior_pixels_stay_nan                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/frame_inside_set_returns                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix                               X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=whole_set)              X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=deep)                   X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=tall)                   X       Filtered by assumption.


Test Summary:
    Total Tests: 55
         Passed: 48
         Failed: 0
     Incomplete: 7
       Duration: 2.5013 seconds testing time.
```

Before the fix the count was 47 passed and 8 incomplete. `checkcode` on `escape_depth.m` and `tests/test_escape_depth.m` returns no messages.

**Golden reference.** This fix was expected to change output. The first replay after the edit failed in exactly the expected entries:

```
golden output changed in: gpu_frame1, gpu_frame2, kernel_log0, kernel_log1
```

All six `cpu_frame*` entries, `pixel_to_complex` and `gpu_frame3` were unchanged. `gpu_frame3` is all NaN both before and after, because B1.2's 50-step cap still stops every pixel at width 1e-6. Recaptured on purpose with `golden_harness('capture','tools/golden_ref.mat')`. It is bit-equal to a capture taken to a scratch file in the same state. A second replay then passed: `golden_harness replay: all 12 entries identical`, 24.1.0.2537033 (R2024a). The entries are `[size, NaN count, sum, sum of squares]`, old → new:

| entry | before | after | moved |
|---|---|---|---|
| `kernel_log0` | `[25 30 187 1785 20295]` | `[25 30 187 2294 24374]` | sum +509, one step for each of the 509 escaping points with `\|c\| <= 2`; NaN count unchanged |
| `kernel_log1` | `[25 30 187 594.298041556 978.134103184]` | `[25 30 187 755.367888328 1298.44778713]` | sum +27% |
| `gpu_frame1` | `[40 60 0 1928.7134767 3238.90825877]` | `[40 60 0 2481.54831672 4293.76120203]` | sum +28.7%; now equal to `cpu_frame1_log1` to the 12 digits shown |
| `gpu_frame2` | `[48 48 0 7424.74894083 23984.3201471]` | `[48 48 0 7512.67013568 24548.6564756]` | sum +1.2%; the remaining gap to `cpu_frame2_log1` (7602.08) is B1.2 |

**New findings.** 🟡 B3.6, filed in 0.4: the log-colour comparison in `cpu_and_gpu_agree` is exact, but GPU and CPU `log` can differ by 1 ulp. A note on the cap's off-by-one was added to B1.2. No organizational or speed item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B1.2 — GPU adaptive depth</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** Re-located by description, not by line. `generate_frame`'s GPU branch called the `escape_depth` kernel with the cap `min_depth + depth_levels`, taking `min_depth` on trust from the caller. The CPU path works its cap out itself: it iterates until the frame's first escape, at step index `m`, and then on until step index `m + depth_levels - 1`, the last one it records. Every caller but `explore_click` passes 0 or nothing, so on any frame whose shallowest escape is deeper than `depth_levels` the GPU map came back all NaN, and even on shallow frames its cap was one step deeper than the CPU's (the off-by-one in B1.2's note). Before the fix, at 600 by 400 around the `mandelbrot_gui` centre: at width 5 the GPU map with `min_depth` 0 differed from the CPU's, and at width 1e-6, where the CPU minimum is 96, it was all NaN.

**Design, and the options weighed.** The definition of correct here is that the GPU map equals the CPU map for the same frame, so the GPU path must find the same `m` and cap at the same step. A coarse pre-pass on a subsample of pixels was ruled out first, because the shallowest pixel need not be in the sample, so agreement could not be exact. Computing `m` with a separate whole-frame `gpuArray` iteration (`z = z.^2 + c` with an `any` test per step) was ruled out because it would be different arithmetic from the kernel's `z * z + c`, so `m` could in principle disagree with the depths the kernel then records. One pass at a generous hard cap, then cutting off everything past `m + depth_levels - 1`, is exact, but makes every interior pixel run to the hard cap on every frame. The chosen design uses the kernel itself, in passes. It runs the kernel with a first cap, and while no pixel has escaped it doubles the cap (`2 * cap + 1`) and runs again, up to the hard cap. The first pass with any escape gives `m` exactly, because a pixel's depth does not depend on the cap as long as the cap reaches it, so every escape at or before the cap is recorded and the smallest recorded one is the frame's. It then computes the CPU path's last step from `m`. If that is past the cap just used, it runs the kernel once more at that step; otherwise it sets every depth past it to NaN. Either way each pixel gets exactly the CPU path's value. A local function `last_step` holds the CPU rule, `max(m, ceil(m + depth_levels) - 1)`. That is `m + depth_levels - 1` for the usual whole `depth_levels`, and it also matches the CPU loop for a `depth_levels` of 0 (where the loop still records step `m`) and for a fractional one.

**Log colour.** The cut-off needs the raw depths, so the kernel is now always called with `log_colour` false, and the GPU path applies `log(depth_map + 1)` to the gathered map on the CPU, the same statement the CPU path uses, on the same integers. That makes the log-colour maps exact as well, and closes B3.6 without touching the test, since no GPU `log` is involved any more. The kernel's own `log_colour` argument is unchanged, and still used by its tests and by the harness's `kernel_log1`.

**`min_depth`, kept and made optional.** The signature is unchanged, but `min_depth` now defaults to 0 when omitted, and it only sets the first cap tried: `last_step(floor(max(min_depth, 0)), depth_levels)`, clamped to the hard cap. It changes how many passes a frame takes, never the map. A guess that is too low costs doubling passes; one that is too high finds `m` in one pass and cuts the rest off; NaN, negative and Inf are all safe. `explore_click` still computes it from the previous frame's zoom window in GPU mode, which is a good guess, so that call was left alone. The CPU-mode crash in the same function is B2.2, which now notes that its fix can simply leave `min_depth` out. The six-argument GPU calls in `mandelbrot_gui` no longer fail, which closes B3.5.

**The hard cap.** A frame wholly inside the set must not hang the GPU path, so the search stops at step index `max_search_depth = 1e4`, a single variable at the top of `generate_frame` where B2.3's CPU fix can use it too. A frame with no escape by then comes back all NaN (the final fill leaves an all-NaN map as it is). A frame whose first escape is found still runs on to `m + depth_levels - 1`, even past the cap. The CPU loop does not use it yet and still never returns on such a frame; B2.3 now says how to use the same variable so that the two paths stay identical, and `generate_frame`'s header says so too. The value 1e4 is a default taken without sign-off, and is listed in Q2. It is a trade-off: a larger cap matters only for frames whose shallowest escape is past 10000 steps, but a wholly interior frame pays for all of it.

**Call sites, and why the list is exhaustive.** `git grep -n -I` over every tracked file, this plan excluded, for `generate_frame`, `min_depth` and `escape_depth`. `generate_frame` is called by `explore_click.m` (seven arguments, `min_depth` set only in GPU mode), `mandelbrot_gui.m` (four calls with six arguments: the first draw, the two mode switches and the movie loop), `mandelbrot.m` (two calls with seven arguments in the wrong order, B2.1; `computation_mode` there gets a number, so neither branch runs and the call still fails at the same statement as before), `tools/golden_harness.m` and `tests/test_generate_frame.m`. `escape_depth`'s signature did not change; its callers are `generate_frame.m`, the harness and `tests/test_escape_depth.m`. No ancestral or excluded directory remains (O1.1). Since the signature only gained a default, no caller needed editing.

**Evidence.** The HEAD copy of `generate_frame.m` was saved, renamed `old_generate_frame`, in a scratch directory outside the repo. A scratch script ran 12 frames: the harness's three, the three from `cpu_and_gpu_agree`, B1.1's `0.3 + 0.5i` frame, the `mandelbrot_gui` start frame at 600 by 400, a width-1e-10 frame, the 5-by-4 frame just right of the cusp (shallowest escape near 283), the all-escaping 7-by-5 test frame, and a non-square frame at width 1e-8 near `-1.7499`. Each ran at five `depth_levels` (50, 20, 1, 0, 7.5), with log colour off and on, and on the GPU with ten `min_depth` values: omitted, 0, the CPU minimum, the minimum minus 1, the minimum plus 37, 1000, NaN, Inf, -5, and the minimum plus 0.5. Each GPU map was compared with the CPU map by `isequaln` on the full array. The script also compared the new CPU path with the old one, and called the GPU path on frames wholly inside the set and with six arguments. Output, MATLAB R2024a, verbatim:

```
new cpu path vs HEAD cpu path: 120 of 120 isequaln
gpu vs cpu (12 frames x 5 depth_levels x log 0/1 x 10 min_depth hints): 1200 of 1200 isequaln
inside-set 8x8 gpu: returned in 0.014 s, size [8 8], all NaN 1
inside-set 600x400 gpu: returned in 0.534 s, size [400 600], all NaN 1
six-argument gpu call: size [60 110], NaN count 0
```

**Timings.** Not a Stage 5 item; recorded so that any slowdown from the passes is on record. 600 by 400, `depth_levels` 50, centre `-0.840018751752590 + 0.224304941677271i`, median of 5 timed calls after one warm-up, NVIDIA GeForce RTX 4080, through `generate_frame` including the `gather`. Before, on HEAD, verbatim:

```
frame 1 (width 5, 600x400): cpu min 0 max 49 | cpu 0.044 s | gpu(min_depth 0) 0.002 s, isequaln cpu 0, all NaN 0 | gpu(min_depth cpu-1) 0.002 s, isequaln cpu 1
frame 2 (width 1e-06, 600x400): cpu min 96 max 145 | cpu 0.247 s | gpu(min_depth 0) 0.004 s, isequaln cpu 0, all NaN 1 | gpu(min_depth cpu-1) 0.005 s, isequaln cpu 1
```

After, verbatim:

```
frame 1 (width 5, 600x400): cpu min 0 | cpu 0.043 s | gpu(min_depth 0) 0.003 s, isequaln cpu 1 | gpu(min_depth = cpu min) 0.002 s, isequaln cpu 1
frame 2 (width 1e-06, 600x400): cpu min 96 | cpu 0.247 s | gpu(min_depth 0) 0.010 s, isequaln cpu 1 | gpu(min_depth = cpu min) 0.005 s, isequaln cpu 1
frame wholly inside the set (-0.1, width 1e-3, 600x400): gpu 0.530 s
```

With a good `min_depth` the time is unchanged: 0.005 s on frame 2, where HEAD needed the CPU minimum minus 1 to be right at all. Without one, frame 2 takes 0.010 s against HEAD's 0.004 s for a wrong answer, for its doubling passes, and is still 25 times faster than the CPU path. A wholly interior frame, which hangs on the CPU path, takes 0.53 s. The recomputation in the doubling passes is filed as 🟡 S3.4.

**Tests.** `test_generate_frame/cpu_and_gpu_agree` is turned on: its `pending_bug(test_case, 'B1.2/B3.6', ...)` line is deleted, and it passes with its exact comparison, log colour included, so B3.6's tolerance was not needed. Two GPU tests were added. `gpu_map_does_not_depend_on_min_depth` checks that the width-1e-6 frame's GPU map equals its CPU map with `min_depth` omitted, 0, 96 (its true minimum), 130 and 1000. `frame_inside_set_returns_on_gpu` is the GPU twin of B2.3's pending test: the same 8-by-8 frame around `c = -0.1` returns, all NaN. The class header now says that only the CPU path hangs on such a frame. `checkcode` returns no messages for `generate_frame.m` or `tests/test_generate_frame.m`, and every line of both is 100 characters or fewer. `buildtool` from the repo root, R2024a, exit status 0, with the six "was filtered" blocks cut as in O2.6: `check` reported 18 files, 0 errors (threshold 0) and 50 warnings (threshold Inf), the same as before. `test` then printed:

```
Failure Summary:

     Name                                                             Failed  Incomplete  Reason(s)
    ==============================================================================================================
     test_generate_frame/interior_pixels_stay_nan                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/frame_inside_set_returns                                 X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix                               X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=whole_set)              X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=deep)                   X       Filtered by assumption.
    --------------------------------------------------------------------------------------------------------------
     test_pixel_coordinates/core_inverts_frame_grid(frame=tall)                   X       Filtered by assumption.


Test Summary:
    Total Tests: 57
         Passed: 51
         Failed: 0
     Incomplete: 6
       Duration: 2.6051 seconds testing time.
```

Before the fix it was 55 tests, 48 passed, 7 incomplete; the difference is `cpu_and_gpu_agree` and the two new tests.

**Golden reference.** This fix was expected to change the GPU entries only. The first replay after the edit, verbatim:

```
golden output changed in: gpu_frame1, gpu_frame2, gpu_frame3
```

The other nine entries (all six `cpu_frame*`, both `kernel_log*` and `pixel_to_complex`) were unchanged. A capture to a scratch file was compared entry by entry with the old reference, and each new GPU entry with its CPU counterpart. Verbatim; entries are `[size, NaN count, sum, sum of squares]`, and the harness calls the GPU path with log colour on and `min_depth` 0:

```
gpu_frame1 old  [40 60 0 2481.54831672 4293.76120203]
gpu_frame1 new  [40 60 0 2481.54831672 4293.76120203]
cpu_frame1_log1      [40 60 0 2481.54831672 4293.76120203]
gpu_frame1 isequal cpu: 1
gpu_frame2 old  [48 48 0 7512.67013568 24548.6564756]
gpu_frame2 new  [48 48 0 7602.08067812 25201.0052897]
cpu_frame2_log1      [48 48 0 7602.08067812 25201.0052897]
gpu_frame2 isequal cpu: 1
gpu_frame3 old  [30 40 1200 0 0]
gpu_frame3 new  [30 40 0 5655.17024376 26667.9562159]
cpu_frame3_log1      [30 40 0 5655.17024376 26667.9562159]
gpu_frame3 isequal cpu: 1
```

`gpu_frame1` moved only in its sum of squares, by 5.5e-12: the GPU `log`'s 1-ulp differences on 582 of its pixels (B3.6) are gone. Its depths were already right, since its shallowest escape is 0 and no pixel escapes exactly at step 50. `gpu_frame2` gained 89.4 in its sum, from the pixels that HEAD's cap of 50 cut off. `gpu_frame3` went from all 1200 pixels NaN to a full map. All three are now `isequal` to their `cpu_frameN_log1` entries. The reference was recaptured on purpose with `golden_harness('capture','tools/golden_ref.mat')`, and is bit-equal to the scratch capture. A second replay then passed:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**What else this closes.** B3.5 and B3.6, ticked in 0.4 as closed by this fix, with no further change. Notes were added to B2.2 (`min_depth` can be left out) and B2.3 (the hard cap's name, and the rule the CPU loop should follow). The 0.4 heading stays 🚧, since B1.3 and B1.4 are still open.

**New findings.** 🟡 S3.4, filed in 0.5: the doubling passes recompute from `z = 0`. No new bug or organizational item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B1.3 — pixel to complex inverse</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** Re-located by name, not by line: the mapping is the `offset` statement in `complex_at_pixel.m`, which `pixel_to_complex` wraps, exactly where O2.3 left it. It put the frame centre at pixel `resolution / 2` and used `width / resolution(1)` complex-plane units per pixel in both directions, as if the frame ran from pixel position 0 to `resolution`. The grid that `generate_frame` draws from, `frame_grid`, puts pixel 1 on the left or top edge and pixel `resolution` on the right or bottom edge, so its centre is at `(resolution + 1) / 2` and its spacing is `width / (resolution(1) - 1)` across and `height / (resolution(2) - 1)` down. A click therefore landed to the right of and below the pixel clicked: by a full pixel at the top-left corner, half a pixel at the centre and not at all at the bottom-right corner. Every zoom recentred slightly off target.

**Which pixel convention the axes use.** `show_frame` draws with `imagesc(frame)` and sets no `XData` or `YData`, so they take their defaults, `[1 resolution(1)]` and `[1 resolution(2)]`: pixel k is centred at data position k, and the image spans 0.5 to `resolution + 0.5`. `imagesc` in this form also sets the axes' `YDir` to `'reverse'`, so y runs downward with row 1 at the top. The axes' `CurrentPoint` is in these data units, so a click on the centre of pixel (k, j) gives `[k j]`. This was checked, not assumed, in R2024a on an invisible figure: for `imagesc(rand(5, 7))`, `XData` was `[1 7]`, `YData` `[1 5]`, `YDir` `reverse`, `XLim` `[0.5 7.5]` and `YLim` `[0.5 5.5]`. No file in the repo sets `XData`, `YData` or `YDir` (a grep over every `.m` file). The header of `complex_at_pixel` now states this convention.

**The fix.** `complex_at_pixel` is now the inverse of `frame_grid` as it stands; `frame_grid`'s code was not changed. With `columns = resolution(1)`, `rows = resolution(2)` and `height = width * rows / columns`, the same height as `frame_grid`'s, the real offset from the centre is `(pixel_coords(1) - (columns + 1) / 2) * width / (columns - 1)` and the imaginary offset is `((rows + 1) / 2 - pixel_coords(2)) * height / (rows - 1)`. The result is `center + complex(real_offset, imag_offset)`. The imaginary part uses the grid's own row spacing, not the column spacing, so the inverse is exact even though the grid's pixels are not quite square unless the resolution is. Making them square would change every frame, so it is filed as 🟡 O3.6 and was not done. Positions between pixels are interpolated linearly, as before, and positions outside the frame extrapolate the same way.

**A frame one pixel wide or tall.** There `columns - 1` or `rows - 1` is 0. `linspace` returns its end point when asked for one point. This was read in R2024a's `linspace.m` and checked for `gpuArray.linspace` too: both give 5 for `(2, 5, 1)`. So `frame_grid` puts a single column on the right edge and a single row on the bottom edge. To stay the inverse, `complex_at_pixel` takes the real offset `width / 2` for a single column and the imaginary offset `-height / 2` for a single row. Every position in that direction then maps to the grid's one point, which is finite, instead of to `0 * Inf`. That the grid puts that point on the edge rather than at the centre is a latent quirk of `frame_grid` itself, filed as 🟡 B3.7; its fix must change both files and the new thin-frame test together.

**Tolerance, decided.** The inverse cannot be bit-equal to `frame_grid` at every grid point. `linspace` computes `left + (k - 1) * (right - left) / (n - 1)`, with exact endpoints and a symmetric formula when `left == -right`, while the inverse works outward from the centre. So the bar is a few rounding steps at the size of the coordinates, `8 * eps(abs(center) + width)`, the tolerance the pending test already used; the worst case measured is 6. At the frame centre the inverse is exact by construction, because both offsets are then exactly 0: a click on the middle pixel of an odd-sized frame recentres on exactly the same point. The header states both.

**The `mp` path, by reading.** Below a width of 1e-11, `complex_at_pixel` still converts `center` to `mp` in its local copy, while `width` and `resolution` stay `double`. So the two offsets are `double`, and the final addition is `mp + complex(double, double)`, the same shape of expression as before the fix. A `double` offset is ample: it is under one frame width and carries a relative precision of 1e-16 of itself, while the precision that matters, the centre's, stays in `mp`. Not run, because Advanpix is not installed (B2.4).

**B2.22 and B3.1, not made worse.** `pixel_coords(1)` and `pixel_coords(2)` are still read as two scalars by linear index. A 2-by-3 `CurrentPoint` matrix passed whole therefore still yields `coords(1,1)` and `coords(2,1)`, and a scalar result. An expression on `pixel_coords(1:2)` was avoided on purpose: on a 2-by-3 matrix it gives a column, which would broadcast against a row of centres into a 2-by-2 result. Checked: for a 2-by-3 input the result equals the result for `[cp(1,1) cp(2,1)]`, and is scalar. The code of `pixel_to_complex` was not touched, so B3.1's global write behaves exactly as before.

**Call sites, and why the list is exhaustive.** No signature changed. `grep -rn -I` over the whole working tree, `.git/` and this plan excluded, for `complex_at_pixel` and `pixel_to_complex`. `complex_at_pixel` is called only by `pixel_to_complex.m` and `tests/test_pixel_coordinates.m`. `pixel_to_complex` is called by `explore_click.m` (with `pixel_coords(1, [1, 2])`), by `explore_mouse_move.m` (with the whole matrix, B2.22), by `tools/golden_harness.m`'s `pixel_checksum`, and by the tests. No ancestral or excluded directory remains (O1.1). Headers that described the old offset were updated, comments only: `frame_grid.m`, whose sentence on how the inverse differs now says that `complex_at_pixel` is its inverse and adds the one-pixel case; `pixel_to_complex.m`, one sentence; `tests/test_pixel_coordinates.m`; and `tests/test_frame_grid.m`, which now points at O3.6 instead of "one way of fixing B1.3". `check_stage1` with an empty rename map, against the HEAD copies, returned 1 for `frame_grid.m`, `pixel_to_complex.m` and `tests/test_frame_grid.m`, so those three changed in comments only. `checkcode` before → after: `complex_at_pixel.m` 0 → 0, `frame_grid.m` 0 → 0, `pixel_to_complex.m` 1 → 1 (the `global`), `tests/test_pixel_coordinates.m` 3 → 3 (the `global`s in its helpers). Every line of the touched files is 100 characters or fewer, with LF line endings.

**Evidence.** A scratch script outside the repo compared the new inverse with `frame_grid` at every grid pixel. It also compared it with the HEAD copy, renamed `old_complex_at_pixel`, at every grid pixel of the frames with both dimensions above 1. The frames: 6 centres (`-0.5`, `-0.5 + 0.25i`, `-0.840018751752592 + 0.224304941677260i`, `-1.7499 + 1e-9i`, `0.3 - 0.2i`, and `0`, which takes `linspace`'s symmetric branch), 5 widths (3, 0.05, 1e-6, 1e-10, 0.123456789) and 11 resolutions (`[60 40]`, `[48 48]`, `[40 30]`, `[1100 600]`, `[17 91]`, `[2 2]`, `[7 5]`, `[1101 601]`, `[1 5]`, `[7 1]`, `[1 1]`). Shifts are new minus old, in grid spacings, x rightward and y downward. Output, MATLAB R2024a, verbatim:

```
grid points checked: 39876120 over 330 frames, non-finite results: 0
largest |new - frame_grid|: 6 x eps(abs(center) + width), 0.00244 grid spacings
new minus old, in grid spacings (x right, y down): x -0.9993 to 0.0000, y -0.9988 to 0.0000
centre pixel of odd frames returns center exactly: 1
2-by-3 input equals [cp(1,1) cp(2,1)]: 1, scalar output: 1
```

The 0.00244 grid spacings is on the width-1e-10 frame at `-1.7499`, where `double` itself resolves only about a thousandth of a pixel. It is 6 rounding steps there, as everywhere.

**Tests.** The three `test_pixel_coordinates/core_inverts_frame_grid` cases are turned on: their `pending_bug(test_case, 'B1.3', ...)` line is deleted. Two test methods were added to the same class. `centre_pixel_is_frame_centre` checks, with exact equality of the real and imaginary parts, that pixel `(resolution + 1) / 2` returns the centre. It runs on three frames odd in both directions: `[7 5]` around `-1.25`, `[33 57]` around `0.3 - 0.2i`, and `[1101 601]` at width 2e-9 around `-0.743643887037151 + 0.131825904205330i`. `thin_frame_maps_to_its_grid` checks, on a `[1 5]` and a `[7 1]` frame, that the corner pixels return `frame_grid`'s points within the tolerance and are finite, and that positions 0.4 and 3 pixels off in the thin direction return the same point. The class header now describes the inverse instead of the pending bug. In a scratch copy of the repo with the HEAD `complex_at_pixel.m`, all eight of these test points fail ("Failed by verification") while the class's six other tests pass, so they do test the fix. `buildtool` from the repo root, R2024a, exit status 0, with the three "was filtered" blocks cut as in O2.6: `check` reported 18 files, 0 errors (threshold 0) and 50 warnings (threshold Inf), the same as before. `test` then printed:

```
Failure Summary:

     Name                                            Failed  Incomplete  Reason(s)
    =============================================================================================
     test_generate_frame/interior_pixels_stay_nan                X       Filtered by assumption.
    ---------------------------------------------------------------------------------------------
     test_generate_frame/frame_inside_set_returns                X       Filtered by assumption.
    ---------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix              X       Filtered by assumption.


Test Summary:
    Total Tests: 62
         Passed: 59
         Failed: 0
     Incomplete: 3
       Duration: 2.6272 seconds testing time.
```

Before the fix it was 57 tests, 51 passed, 6 incomplete. The difference is the three enabled cases and the five new ones.

**Golden reference.** This fix was expected to change `pixel_to_complex` only. The replay before the edit passed, all 12 entries identical. The first replay after it, verbatim:

```
golden output changed in: pixel_to_complex
```

The other eleven entries (the six `cpu_frame*`, the three `gpu_frame*` and the two `kernel_log*`) were unchanged. The entry holds the harness's four pixels `[1 1; 30 20; 60 40; 17 33]` on a 60-by-40 frame of width 3 centred on `-0.5 + 0.25i`, stored as four real parts then four imaginary parts. On that frame the grid spacing is 3/59 = 0.0508 across and 2/39 = 0.0513 down. Old against new, read from the reference before and after the capture, verbatim apart from line wrapping:

```
old        -1.95  -0.5                1     -1.15                1.2   0.25                -0.75  -0.4
new        -2     -0.525423728813559  1     -1.1864406779661     1.25  0.275641025641026   -0.75  -0.391025641025641
new - old  -0.05  -0.0254237288135594 0     -0.0364406779661017  0.05  0.0256410256410257  0      0.00897435897435894
```

In grid spacings, pixel `[1 1]` moved 0.98 left and 0.98 up, so it is now the frame's top-left corner, `-2 + 1.25i`. Pixel `[30 20]`, half a pixel up and left of the centre `[30.5 20.5]`, moved 0.50 left and 0.50 up: the half-pixel offset of the bug. `[60 40]`, the bottom-right corner, did not move. `[17 33]` moved 0.72 left and 0.18 up. Each shift is the linear one the bug predicts, one old pixel `width / resolution(1)` times `(N - k) / (N - 1)` for pixel k of N. The old reference was copied to the scratch directory, and the reference was then recaptured on purpose with `golden_harness('capture','tools/golden_ref.mat')`. A replay then passed:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**What else this touches.** Nothing closes with it. B2.22's note that zooming is unaffected still holds. The 0.4 heading stays 🚧, since B1.4 is still open.

**New findings.** 🟡 O3.6, filed in 0.3: making the grid's pixels exactly square, the option this fix did not take. 🟡 B3.7, filed in 0.4: `frame_grid` puts a single column or row on the frame's edge, not at its centre. No speed item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B1.4 — interior colour</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. The last statement of `generate_frame`, under the comment `% to make adaptive colour levels work:`, set every NaN pixel to the frame's minimum depth: `depth_map(isnan(depth_map)) = min(depth_map(:), [], 'omitnan')`. NaN marks the interior, the pixels that never escaped. Both renderers map the minimum to the first row of their colormap. Both colormaps started with black: `show_frame` used `[0 0 0; hot(n - 1)]`, and `mandelbrot_gui` and the movie loops used the same shape. So the interior and the shallowest escapes were the same black. On the harness's 60-by-40 frame at width 3, 614 interior pixels and the 96 pixels at depth 0 rendered identically.

**Design: the interior colour.** The interior is black, which is the convention and what the app already showed. So that no escape is ever black too, the escapes' colormap is now `hot(n)` instead of black followed by `hot(n - 1)`. `hot(n)` has no black row for any n: its red channel starts at `1 / fix(3n/8)`, and `hot(1)` and `hot(2)` start at white and yellow-white. That was checked in R2024a. The shallowest escape becomes the darkest red, `[0.0714 0 0]` at 38 rows, which renders as `[18 0 0]` in an 8-bit frame. The escapes still use the whole colormap, from its first row to its last.

**`generate_frame`.** The fill statement and its comment are deleted, so interior pixels stay NaN on both paths. The GPU path's NaNs come from `escape_depth` and from its cut-off, and the log keeps them, since `log(NaN + 1)` is NaN. The CPU loop's adaptive rule reads `min(depth_map(:), [], 'omitnan')` inside the loop, before the fill ever ran, so it is unaffected. The GPU path's `shallowest` was already taken with `'omitnan'` before the fill, so it is unaffected too. The header's Output now says that the interior is NaN and that both renderers draw it black. There is one more change, the empty-hint case below.

**`show_frame`.** The colormap is now `hot(max(numel(unique(frame(~interior))), 1))`, sized from the distinct escape depths only. The old `numel(unique(frame(:)))` would have counted each NaN as a distinct value, so an interior-heavy frame would have got a colormap thousands of rows long. The `max(..., 1)` keeps an all-NaN frame from asking for `hot(0)`. `imagesc` is unchanged, and its automatic `CLim` ignores NaN, so the escapes map exactly as before into the new colormap.

**How `show_frame` draws the interior.** The interior is painted by a second image laid over the first, with the low-level call `image('CData', <black truecolor>, 'AlphaData', double(interior))`, which is opaque only on the NaN pixels. Whatever `imagesc` draws for NaN underneath is covered. Two other ways were weighed. `AlphaData` on the frame itself would show whatever is behind it, but `axis off` hides the axes background, so the figure's own colour would show through. That is black in `mandelbrot_gui`, but grey in `mandelbrot.m`'s default figure. Reserving a colormap row for NaN by shifting `CLim` depends on floating-point bin edges. The overlay is explicit, does not depend on the figure, and sets no axes property, because the low-level form of `image` does not call `newplot`. `XData`, `YData`, `XLim`, `YLim` and `YDir` were checked to be as before, so the pixel convention B1.3 relies on is untouched. The next `imagesc` reset deletes the overlay together with the rectangle. The global `cmap` that `show_frame` writes, which the GUI's movie loop reads, is now `hot(n)`.

**`depth_to_rgb`.** It gains an optional third argument, `interior_colour`, default `[0 0 0]`. NaN pixels are given an extra row appended after the colormap, cast to the colormap's class. The escapes' range is taken with `min` and `max`, which ignore NaN, so the escapes are stretched over the whole colormap as if the interior were not there. A frame of escapes with no range still takes the first row, while an all-NaN frame is now all interior colour; before, it took the first row, which happened to be the same black. On NaN-free input nothing changed, so the header's statement of exact agreement with `mat2im` stands. Before the fix, a NaN in a frame that had a range was an error. That case could not arise while `generate_frame` filled the interior, but it would arise now.

**`explore_click` and the empty hint.** Both `min_depth` expressions now pass `'omitnan'`. This changes no value, because `min` omits NaN by default, but the intent is now explicit. When the zoom window holds no escape, the hint is NaN, which `generate_frame` already handled (B1.2). An empty hint, which HEAD would not take, is now treated as omitted, via `nargin < 7 || isempty(min_depth)`. HEAD failed with `Arrays have incompatible sizes of 0 and 6 in dimension 1`. With an empty or NaN hint, the GPU map is now `isequaln` to the CPU map. An empty window cannot be reached today, but B2.10's clamping fix could produce one, so this was cheap insurance.

**`mandelbrot_gui`.** Its startup `cmap = colormap([0, 0, 0; colormap(hot(depth_levels - 1))])` becomes `cmap = colormap(hot(depth_levels))`, so that no escape colormap in the repo starts with black. Nothing reads that value before the first `show_frame` replaces it, so this changes nothing on screen. It still opens B2.12's stray figure, as before. The `Globals` entry for `cmap` was updated to match. `mandelbrot.m` sets no `cmap` (B2.8) and needed no change. Its movie loop calls `depth_to_rgb` with two arguments, so its interior is black.

**Call sites, and why the list is exhaustive.** No signature lost an argument: `depth_to_rgb` gained an optional one, and `generate_frame` and `show_frame` are unchanged. I ran `git grep -n -I` over every tracked file except this plan, for `generate_frame`, `depth_to_rgb`, `show_frame`, `depth_map` and `cmap`. Every consumer of a depth map is in this list:

- `explore_click.m`: the hint and the redraw.
- `mandelbrot.m`: one `show_frame` call and one movie `depth_to_rgb` call. Both still fail first on B2.1.
- `mandelbrot_gui.m`: three `show_frame` calls and the movie `depth_to_rgb` call.
- `tools/golden_harness.m`: its `summarize` already counts NaN and sums with `'omitnan'`.
- `tests/test_generate_frame.m` and `tests/test_depth_to_rgb.m`.

`explore_mouse_move` never reads `depth_map`. The README is one line, and no non-`.m` file names any of these identifiers. No ancestral or excluded directory remains (O1.1).

**Evidence, the maps.** I saved the HEAD copies of `generate_frame`, `depth_to_rgb` and `show_frame` as `old_*` in a scratch directory outside the repo. A scratch script compared old and new over 11 frames: the harness's three, the test frames `[7 5]`, `[12 8]`, `[10 10]`, `[8 6]` and the all-escaping `[7 5]`, the `mandelbrot_gui` start frame at 1100 by 600, a `-0.1` frame at width 2.5, and B1.1's `0.3 + 0.5i` frame. Each ran at `depth_levels` 50 and 20, log colour off and on, on the CPU and the GPU. For each map it required three things: the old map has no NaN, the pixels that the new map does not set to NaN are identical, and every NaN pixel in the new map held the frame minimum, the old fill. The script also re-ran `depth_to_rgb` old against new on NaN-free input. The arrays were the 31 from O1.3's kind of test, including `single`, `uint8` and real old frames. The colormaps were 8, among them `[0 0 0; hot(49)]`, `hot(1)` and `single(hot(16))`. Output, MATLAB R2024a, verbatim:

```
new vs HEAD generate_frame (11 frames x depth_levels 50/20 x log 0/1 x cpu/gpu): 88 of 88 maps: HEAD has no NaN, escaped pixels identical, every new NaN pixel held the HEAD fill (the frame minimum)
  80 of these maps have interior pixels, 672928 interior pixels in all
depth_to_rgb vs HEAD depth_to_rgb, NaN-free inputs (31 arrays x 8 colormaps): 248 of 248 isequal, class too
HEAD depth_to_rgb on the new frame with NaN: error: Index in position 1 is invalid. Array indices must be positive integers or logical values.
new depth_to_rgb, same frame, hot(n): interior pixels all black 1; escaped pixels drawn black: 0 of 1786
```

**Evidence, on screen.** The same script ran both versions of `show_frame` headlessly, in `'movie'` mode, so that no GUI globals are needed. Each ran on the harness's 60-by-40 frame at width 3, in an invisible figure whose colour was set to white, so that a transparent pixel would show white, not black. The figure came out docked (B2.12's warning), and `getframe` of the axes gave 420 by 560. The script sampled `getframe` at the centre of every data pixel. Verbatim, warnings cut:

```
log0 HEAD show_frame on HEAD frame: images 1, colormap rows 38, row 1 [0 0 0], XLim [0.5         60.5], YLim [0.5         40.5], YDir reverse, getframe 420x560
    interior pixel (20,14) renders [0  0  0]; shallowest escape (1,1) renders [0  0  0]
    sampled at all 2400 pixel centres: black 918 = interior 614 + pixels at the shallowest escape 96
log0 new show_frame on new frame: images 2, colormap rows 38, row 1 [0.07143       0       0], XLim [0.5         60.5], YLim [0.5         40.5], YDir reverse, getframe 420x560
    interior pixel (20,14) renders [0  0  0]; shallowest escape (1,1) renders [18   0   0]
    base image: CData NaN count 614 (interior 614), CDataMapping scaled, CLim [0  48] (escape range [0  48])
    overlay: CData [40 60 3] all 0 1, AlphaData == interior 1; colormap == hot(distinct escapes) 1
    sampled at all 2400 pixel centres: black 614, interior 614, black == interior 1
log1 HEAD show_frame on HEAD frame: images 1, colormap rows 38, row 1 [0 0 0], XLim [0.5         60.5], YLim [0.5         40.5], YDir reverse, getframe 420x560
    interior pixel (20,14) renders [0  0  0]; shallowest escape (1,1) renders [0  0  0]
    sampled at all 2400 pixel centres: black 710 = interior 614 + pixels at the shallowest escape 96
log1 new show_frame on new frame: images 2, colormap rows 38, row 1 [0.07143       0       0], XLim [0.5         60.5], YLim [0.5         40.5], YDir reverse, getframe 420x560
    interior pixel (20,14) renders [0  0  0]; shallowest escape (1,1) renders [18   0   0]
    base image: CData NaN count 614 (interior 614), CDataMapping scaled, CLim [0      3.8918] (escape range [0      3.8918])
    overlay: CData [40 60 3] all 0 1, AlphaData == interior 1; colormap == hot(distinct escapes) 1
    sampled at all 2400 pixel centres: black 614, interior 614, black == interior 1
all-NaN 8x8 frame: colormap rows 1, every rendered pixel black 1
24.1.0.2537033 (R2024a)
```

The script's label on the HEAD log-0 line is wrong: 918 is not 614 + 96. The other 208 black pixels are depth 1. With 38 colormap rows across a range of 49 integer depths, `imagesc` bins depths 0 and 1 into the same row. That is a separate display quirk of the colormap sizing, unchanged by this fix (filed as B2.25 below). In the new rendering, depths 0 and 1 still share a row, but that row is dark red, not the interior's black. After the fix, exactly the interior pixels render black, in both colour modes, on a white figure. The axes limits and direction are as before.

**Tests.** `test_generate_frame/interior_pixels_stay_nan` is turned on: its `pending_bug(test_case, 'B1.4', ...)` line is deleted. I added a GPU twin, `interior_pixels_stay_nan_on_gpu`, on the same frame, and the class header now describes both instead of avoiding the interior. In `test_depth_to_rgb`, one existing test pinned the old behaviour. `constant_frame_takes_first_row` expected an all-NaN frame to take the first colormap row. It now covers only the all-`42` frame. The all-NaN case moved to a new test, `all_nan_frame_takes_interior_colour`, which checks black by default and a given blue. Three more tests are new:

- `nan_takes_interior_colour`: on `[3 NaN 11; 15 19 NaN]`, the NaNs take black, or blue when it is passed. The escapes 3, 11 and 19 take rows 1, 3 and 5, as if the NaNs were absent. The escaped pixels do not depend on the interior colour.
- `constant_escapes_take_first_row_beside_interior`.
- `interior_differs_from_shallowest_escape`: on the real `[7 5]` frame from `generate_frame`, coloured with `hot(n)` as the app colours it, `c = -1` and `c = 0` render black. The shallowest escape does not, and no escaped pixel is black.

I ran the new test files in a scratch copy of the HEAD tree. All six new or enabled tests failed, or were cut short by an error ("Failed by verification" or by an exception, for the three-argument call). The other fourteen methods passed or stayed pending, as before.

`buildtool` from the repo root, R2024a, exit status 0, with the "was filtered" blocks cut as in O2.6. `check` reported 18 files, 0 errors (threshold 0) and 50 warnings (threshold Inf), the same as before. `test` then printed:

```
Failure Summary:

     Name                                            Failed  Incomplete  Reason(s)
    =============================================================================================
     test_generate_frame/frame_inside_set_returns                X       Filtered by assumption.
    ---------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix              X       Filtered by assumption.


Test Summary:
    Total Tests: 67
         Passed: 65
         Failed: 0
     Incomplete: 2
       Duration: 2.644 seconds testing time.
```

Before the fix it was 62 tests: 59 passed and 3 incomplete. The difference is the enabled test plus the five new ones. `cpu_and_gpu_agree` and `gpu_map_does_not_depend_on_min_depth` now compare maps that contain NaN, and pass, because `verifyEqual` treats NaNs as equal. `checkcode`, before → after, gave the same messages throughout:

| file | before | after |
|---|---|---|
| `generate_frame.m` | 0 | 0 |
| `depth_to_rgb.m` | 0 | 0 |
| `show_frame.m` | 1 | 1 (the `global`) |
| `explore_click.m` | 1 | 1 (the `global`) |
| `mandelbrot_gui.m` | 35 | 35 |
| both test files | 0 | 0 |

Every line of the touched files is 100 characters or fewer, with LF line endings.

**Golden reference.** This fix was expected to change the frame entries with interior pixels, and no others. The replay before the edit passed, all 12 entries identical. The first replay after it, verbatim:

```
golden output changed in: cpu_frame1_log0, cpu_frame1_log1, cpu_frame2_log0, cpu_frame2_log1, cpu_frame3_log0, cpu_frame3_log1, gpu_frame1, gpu_frame2, gpu_frame3
```

`kernel_log0`, `kernel_log1` and `pixel_to_complex` were unchanged. Entries are `[size, NaN count, sum, sum of squares]`, the sums with `'omitnan'`. Old → new, from the reference and a scratch capture, verbatim apart from spacing:

```
cpu_frame1_log0  old [40 60    0 7764 92328]                         new [40 60  614 7764 92328]
cpu_frame1_log1  old [40 60    0 2481.54831672 4293.76120203]        new [40 60  614 2481.54831672 4293.76120203]
cpu_frame2_log0  old [48 48    0 62074 1833666]                      new [48 48 1431 29161 1076667]
cpu_frame2_log1  old [48 48    0 7602.08067812 25201.0052897]        new [48 48 1431 3054.28564689 10747.867871]
cpu_frame3_log0  old [30 40    0 133395 15059195]                    new [30 40  116 122259 13990139]
cpu_frame3_log1  old [30 40    0 5655.17024376 26667.9562159]        new [30 40  116 5124.50377026 24240.3104736]
gpu_frame1..3    each equal to its cpu_frameN_log1, old and new
```

The script checked that the drop is exactly the fill, the NaN count times the old fill value, and times its square for the sum of squares. Verbatim:

```
cpu_frame1_log0: NaN 614, fill 0, sum drop 0 (NaN x fill 0), sumsq drop 0 (NaN x fill^2 0)
cpu_frame1_log1: NaN 614, fill 0, sum drop 0 (NaN x fill 0), sumsq drop 0 (NaN x fill^2 0)
cpu_frame2_log0: NaN 1431, fill 23, sum drop 32913 (NaN x fill 32913), sumsq drop 756999 (NaN x fill^2 756999)
cpu_frame2_log1: NaN 1431, fill 3.17805383035, sum drop 4547.79503123 (NaN x fill 4547.79503123), sumsq drop 14453.1374186 (NaN x fill^2 14453.1374186)
cpu_frame3_log0: NaN 116, fill 96, sum drop 11136 (NaN x fill 11136), sumsq drop 1069056 (NaN x fill^2 1069056)
cpu_frame3_log1: NaN 116, fill 4.5747109785, sum drop 530.666473506 (NaN x fill 530.666473506), sumsq drop 2427.64574227 (NaN x fill^2 2427.64574227)
```

Frame 1's shallowest escape is 0, so its fill added nothing to the sums, and only its NaN count moved. The old reference was copied to the scratch directory. The reference was then recaptured on purpose with `golden_harness('capture','tools/golden_ref.mat')`, and the capture is bit-equal to the scratch capture. A replay then passed:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**What else this closes.** This was the last open 🔴 item in 0.4, so the 0.4 heading is now ☑️. The 🟠 and 🟡 bugs remain open.

**New findings.** 🟠 B2.25, filed in 0.4: on screen, `show_frame` sizes its colormap by the number of distinct escape depths, while `imagesc` bins their range linearly. So unless the distinct depths are evenly spaced, some adjacent depths share a row while other rows go unused: on the harness frame, 7 of 38 rows hold two depths and 7 hold none. `depth_to_rgb` behaves the same way. No organizational or speed item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.1 — mandelbrot.m arguments</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. Both `generate_frame` calls in `mandelbrot.m`, the explore draw (now line 72) and the movie loop's call inside `parfor` (now lines 87-89), passed `max_depth` in the fifth slot, where the signature takes `log_colour`. Every later argument landed one slot late: `log_colour` got `1000`, and `computation_mode` got `1`. `generate_frame` has an `if strcmp(computation_mode, 'cpu')` / `elseif strcmp(computation_mode, 'gpu')` with no `else`, so neither branch ran. The symptom has moved since the bug was recorded. It used to be `Unrecognized function or variable 'D'` at the interior fill statement, which B1.4 deleted. Now the function returns without assigning its output. Reproduced on HEAD, headlessly, verbatim: `ERROR: MATLAB:unassignedOutputs`, `Output argument "depth_map" (and possibly others) not assigned a value in the execution with "generate_frame" function.`, `at mandelbrot:73`.

**The fix.** Both calls now pass `(width, center, resolution, depth_levels, log_colour, computation_mode)`. `min_depth`, the seventh argument, is left out. Since B1.2 it is optional, defaults to 0, and only sets the first cap the GPU path tries, so it changes how long a frame takes, never the map. That matches the six-argument calls in `mandelbrot_gui.m`. No argument was added to `generate_frame`.

**`max_depth`.** `generate_frame` takes no such argument, and nothing else reads the script's `max_depth`. The only other `max_depth` in the repo is `escape_depth`'s parameter of that name, which is not a global, and the GUI's `max_depth_input` control. I kept the variable and its `global` declaration rather than deleting them. B2.3 owns the hard iteration cap, and since B1.2 that cap already exists as `max_search_depth` inside `generate_frame`. Whether the script's `1000` becomes an input to it, or the variable goes, is B2.3's decision. Deleting the variable here would pre-empt that decision. The variable's inline comment and its line in the header's parameter block now say that it is unused and point to B2.3.

**Header.** The paragraph that described the misplaced argument is gone. Its last sentence, about `cmap` never being set in movie mode, stays, now citing B2.8. The header's other quirks are unchanged: the root graphics defaults (B2.21), the waitbar that never advances, and `clear variables` not clearing globals.

**Call sites, and why the list is exhaustive.** `generate_frame`'s signature did not change, so only the two broken calls needed editing. I ran `git grep -n -I` over every tracked file except this plan, for `generate_frame(` and `max_depth`. `generate_frame` is called by:

- `mandelbrot.m`: the two calls fixed here.
- `mandelbrot_gui.m`: four calls, six arguments each, already in the right order.
- `explore_click.m`: seven arguments, in the right order.
- `tools/golden_harness.m`, `tests/test_generate_frame.m` and `tests/test_depth_to_rgb.m`.

No ancestral or excluded directory remains (O1.1). The README names neither identifier.

**Evidence, explore mode.** A scratch runner outside the repo `cd`s to the repo root and runs `mandelbrot` inside `try`. It then reports every image in the open figure and compares the 2-D one with a direct `generate_frame(1e-11, center, [500, 500], 50, 1, 'cpu')` call, using the script's own settings. Finally it closes every figure and restores the root defaults the script set (B2.21) with `'remove'` for `DefaultFigureWindowStyle`, `DefaultFigureMenu` and `DefaultFigureMenuBar`. Removing `DefaultFigureMenu` alone left `DefaultFigureMenuBar` at `'none'`, so the third call is needed. The width `1e-11` sits exactly on the `mp` threshold: `log10(1e-11) < -11` is false, so the frame is computed in `double`. Output after the fix, MATLAB R2024a, verbatim:

```
ERROR: MATLAB:hgbuiltins:object_creation:InvalidConvenienceArgHandle
  First argument must be a valid parent, such as a Figure or Panel object.
  at explore_mouse_move:35
  at show_frame:52
  at mandelbrot:72
  at run_script_explore:5
1 figure(s) open
  image 1: CData size [500 500 3], class double, NaN count 0
  image 2: CData size [500 500], class double, NaN count 6572
  drawn map isequaln direct generate_frame call: 1; escaped 243428, interior 6572, range [5.22575, 5.45959]
  colormap rows: 50
root defaults restored: WindowStyle=normal MenuBar=figure
```

The first frame is computed and drawn: `generate_frame` returns, and `show_frame` draws the map, its interior overlay and a 50-row colormap. The map is `isequaln` to the direct call. The script still stops right after, on a bug already recorded. `show_frame` calls `explore_mouse_move` once itself, to place the zoom rectangle. That function then calls `uicontrol(show_x_center)` on a global that only `mandelbrot_gui` sets, which is B2.5. So the mouse callbacks are never installed. I added this launch-time effect to B2.5's text, since that item only mentioned mouse moves.

**Evidence, movie mode.** This is recorded, not fixed. I copied the root `.m` files to a scratch directory outside the repo, so that `movie.mp4` and the parallel pool's work stay out of the tree. In the copy only, I set `app_mode = 'movie'` and a small `n_zooms`, and ran it the same way. With `n_zooms = 3`, verbatim:

```
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
ERROR: MATLAB:undefinedVarOrClass
  Unable to resolve the name 'mp.Digits'.
  at generate_frame:55
  at mandelbrot:86
```

This is B2.4. `initial_width` is `1e-11`, exactly at the threshold, and every later frame is narrower, so frames 2 onward need Advanpix `mp`. With `n_zooms = 1`, only the frame at `1e-11` is computed, verbatim:

```
ERROR: MATLAB:badsubscript
  Index in position 1 is invalid. Array indices must be positive integers or logical values.
  at depth_to_rgb:46
  at mandelbrot:86
```

This is B2.8. `generate_frame` returned on the worker, and `depth_to_rgb` then received the never-set, empty `cmap`. With zero colormap rows, its index formula gives 0 and below. No `movie.mp4` was written in either run. `VideoWriter` warned `No video frames were written to this file` when it was cleared. Both failures are recorded in B2.8's text. Neither is fixed here.

**Golden reference and tests.** This fix touches only the script, which the harness does not call, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`. `buildtool` from the repo root, R2024a, exit status 0, with the "was filtered" blocks cut. `check` reported 18 files, 0 errors (threshold 0) and 49 warnings (threshold Inf), one fewer than the 50 after B1.4. `test` then printed:

```
Failure Summary:

     Name                                            Failed  Incomplete  Reason(s)
    =============================================================================================
     test_generate_frame/frame_inside_set_returns                X       Filtered by assumption.
    ---------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix              X       Filtered by assumption.


Test Summary:
    Total Tests: 67
         Passed: 65
         Failed: 0
     Incomplete: 2
       Duration: 1.8698 seconds testing time.
```

That is the same as after B1.4. `checkcode` on `mandelbrot.m` went from 8 messages to 7. The one that went is `Avoid using GLOBAL variable 'max_depth' in a PARFOR loop`, since the movie loop no longer reads it. The other 7 are unchanged: the `global` statement, and six globals used in `parfor`, `cmap` among them. Every line of `mandelbrot.m` is 100 characters or fewer, with LF line endings. No test covers the script, since it has no callable entry point (section 1), so the headless runs above are the evidence.

**What else this closes.** Nothing else. `mandelbrot.m` still fails on launch, now on B2.5 in explore mode and on B2.4 and B2.8 in movie mode, so the 0.4 Status line ("every launch path is broken") still holds. The 0.4 heading stays ☑️, since no 🔴 item is open. Section 2's entry-point table now gives the new failure point.

**New findings.** None. Both new failure points are existing items, B2.4/B2.5/B2.8, and their texts were extended rather than re-filed. No organizational or speed item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.2 — click-to-zoom on the CPU</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. In `explore_click.m`, `min_depth` is assigned only inside the `if strcmp(computation_mode, 'gpu')` block, as the zoom window's shallowest escape, but the closing `generate_frame(..., computation_mode, min_depth)` call always passes it. In CPU mode, which is `mandelbrot_gui`'s default and the only mode its controls can reach (B2.13), every click therefore failed before anything changed on screen. The header already said so. Reproduced on HEAD by driving the GUI's own callback (method below), verbatim: `ERROR: MATLAB:UndefinedFunction`, `Unrecognized function or variable 'min_depth'.`, `at explore_click:55`.

**The fix.** One statement, `min_depth = [];` with the comment `% no guess; generate_frame takes empty as omitted`, placed just before the `if gpu` block. In CPU mode the hint stays empty; in GPU mode the block overwrites it, as before. Since B1.4, `generate_frame` treats an empty `min_depth` as omitted (`nargin < 7 || isempty(min_depth)`), and since B1.2 its CPU path never reads it. So the CPU frame is exactly what a six-argument call gives, which the evidence below checks. Two alternatives were weighed. Leaving `min_depth` out of the call in CPU mode would need two calls or a cell of arguments, for no gain. Computing the hint in both modes would carry B2.10's unclamped window into CPU mode, where it would fail near the edges for a hint the CPU path ignores. GPU mode is unchanged, line for line.

**Header.** The sentence saying that in CPU mode `min_depth` is never assigned, so the call fails, now says that it stays empty, which `generate_frame` takes as omitted, and that its CPU path does not use it. Nothing else in the header changed. Every line is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed: `explore_click` still takes no arguments, and `generate_frame` is untouched. I ran `git grep -n -I` over every tracked file except this plan, for `explore_click` and `min_depth`. `explore_click` is installed in one place, `show_frame.m` (`'WindowButtonDownFcn', @(src, event) explore_click()`), and named in the headers of `mandelbrot_gui.m` and `mandelbrot.m`. The new test calls it through that installed callback. `min_depth` appears only in `explore_click.m`, in `generate_frame.m` (the optional parameter) and in `tests/test_generate_frame.m`. No ancestral or excluded directory remains (O1.1). The README names neither identifier.

**How the click was driven.** A scratch runner outside the repo `cd`s to the repo root, runs `mandelbrot_gui`, and finds the app's figure as the one with a `WindowButtonDownFcn` (B2.12's stray figure has none). It then sets `computation_mode`, and makes three clicks: it sets the figure's `CurrentPoint` and `SelectionType` and calls the installed callback with `(fig, [])`. Two things in the environment had to be handled. First, this user's root default `WindowStyle` is `'docked'`, which ignores the GUI's `Position` (B2.12), so the runner sets the root default to `'normal'` for the run and restores it with `onCleanup`. Second, `mandelbrot_gui` sets the figure's `Units` to `'normalized'` near its end, so `CurrentPoint` is in `[0 1]`, not pixels. With pixel values, the axes point came out as `[330001 -239400]`, which in GPU mode failed at the window's indexing. The clicks are therefore given in normalized units: `[0.27 0.33]` normal, `[0.64 0.75]` alt and `[0.5 0.5]` normal. After each click the runner prints the old and new width, and checks that the new `center` equals `complex_at_pixel` of the axes point under the old frame. It also checks that the 2-D image now drawn is `isequaln` to the global `depth_map` and to a direct six-argument `generate_frame` call at the new width and centre.

**Evidence, CPU mode.** After the fix, R2024a, verbatim:

```
2 figure(s) open, 1 with a button-down callback
mode cpu: before  width 5  center -0.84001875175259+0.224304941677271i  depth_map size [0  0]
  click 1: figure point [0.27 0.33] -> axes point [298.00 402.00]; figure size [1100   600]
click 1 (normal at figure [0.27 0.33], axes [298.0 402.0]): width 5 -> 0.5 (ratio 0.1), center -1.98879036230764-0.237828917785471i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
  click 2: figure point [0.64 0.75] -> axes point [705.00 150.00]; figure size [1100   600]
click 2 (alt at figure [0.64 0.75], axes [705.0 150.0]): width 0.5 -> 5 (ratio 10), center -1.91849918851328-0.169305621382375i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
  click 3: figure point [0.50 0.50] -> axes point [551.00 300.00]; figure size [1100   600]
click 3 (normal at figure [0.50 0.50], axes [551.0 300.0]): width 5 -> 0.5 (ratio 0.1), center -1.91622439324486-0.167029099907189i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
```

A normal click divides the width by 10, an alt click multiplies it by 10, the centre moves to the clicked point, and each new frame is drawn and stored. On HEAD the same run stopped at click 1 with the `min_depth` error quoted above.

**Evidence, GPU mode, and B2.10.** In a fresh session, with `clear global` first, the first GPU click fails on HEAD and after the fix alike, verbatim after the fix:

```
mode gpu: before  width 5  center -0.84001875175259+0.224304941677271i  depth_map size [0  0]
  click 1: figure point [0.27 0.33] -> axes point [297.16 402.35]; figure size [1092   595]
ERROR: MATLAB:badsubscript
  Index in position 1 exceeds array bounds.
  at explore_click:42
```

That is B2.10: nothing stores the first frame in the global `depth_map`, so the GPU block indexes an empty array. It is recorded there and not fixed here. The figure came up at 1092 by 595 in this session, not 1100 by 600; the runner reads the axes point back rather than assuming a size, so this does not affect the check. With the first frame stored in `depth_map` by the runner, as B2.10's fix would do, the GPU run matches the CPU run line for line, verbatim:

```
depth_map seeded with the first frame (B2.10 workaround)
mode gpu: before  width 5  center -0.84001875175259+0.224304941677271i  depth_map size [600  1100]
  click 1: figure point [0.27 0.33] -> axes point [298.00 402.00]; figure size [1100   600]
click 1 (normal at figure [0.27 0.33], axes [298.0 402.0]): width 5 -> 0.5 (ratio 0.1), center -1.98879036230764-0.237828917785471i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
  click 2: figure point [0.64 0.75] -> axes point [705.00 150.00]; figure size [1100   600]
click 2 (alt at figure [0.64 0.75], axes [705.0 150.0]): width 0.5 -> 5 (ratio 10), center -1.91849918851328-0.169305621382375i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
  click 3: figure point [0.50 0.50] -> axes point [551.00 300.00]; figure size [1100   600]
click 3 (normal at figure [0.50 0.50], axes [551.0 300.0]): width 5 -> 0.5 (ratio 0.1), center -1.91622439324486-0.167029099907189i (== complex_at_pixel: 1)
  drawn image [600  1100], isequaln global depth_map: 1, isequaln direct generate_frame: 1
```

That seeded run passed on HEAD too, as expected, since the fix does not touch the GPU block. One more thing turned up: an unseeded GPU run made later in the same session as a CPU run did not fail, because the CPU clicks had left their last frame in the global. So the global survives a relaunch of the GUI, and a first GPU click can index a frame from an earlier session. That is B2.10's "stale" case, and I added it, with the verified error, to B2.10's text.

**The test.** A practical one exists, so I added `tests/test_explore_click.m`, 136 lines. Each test builds the explore state the way `mandelbrot_gui` does, at 60 by 40 pixels: the globals, a hidden figure with `WindowStyle` `'normal'` and axes that fill it, two text boxes for the coordinate readout, the figure's `Units` set to `'normalized'`, and a first frame drawn by `show_frame` in `'explore'` mode. It then clicks through the callback `show_frame` installed, as the runner does. It verifies the new width (to `4 * eps` relative, since `width / 0.1` and `width * 10` differ in the last bit), that `center` is exactly `complex_at_pixel` of the axes point, and that `depth_map` and the one 2-D image drawn equal a direct `generate_frame` call. It also asserts that the click is far enough from the edge that B2.10's unclamped window stays in bounds. Every global the callbacks touch is saved and restored at teardown, and the figure is closed, following `test_pixel_coordinates`. There are five tests: `cpu_click_zooms_and_recentres`, run with `normal`, `alt` and `extend`; `cpu_clicks_in_a_row`, which makes three clicks; and `gpu_click_zooms_and_recentres`, which needs `canUseGPU()` and stores the first frame itself, because of B2.10. With HEAD's `explore_click.m` swapped back in, a backup copy restored afterwards, the four CPU tests failed with `Unrecognized function or variable 'min_depth'.` and the GPU test passed. With the fix all five pass. I also added `TEST_EXPLORE_CLICK` to `mandelbrot_test_case`'s `See also`. The `test` task's description in `buildfile.m` was "Unit tests for the compute core in tests/"; it now reads "Unit tests in tests/: the compute core and click-to-zoom".

**Golden reference and tests.** The harness does not call `explore_click`, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`. `buildtool` from the repo root, R2024a, exit status 0, with the "was filtered" blocks cut. `check` reported 19 files, 0 errors (threshold 0) and 53 warnings (threshold Inf), against 18 files and 49 warnings after B2.1. The four new warnings are all in the new test, one "Global variables are inefficient" per `global` statement, the same warning `test_pixel_coordinates` carries. `explore_click.m` still has its one message, on its own `global` statement. `test` then printed:

```
Failure Summary:

     Name                                            Failed  Incomplete  Reason(s)
    =============================================================================================
     test_generate_frame/frame_inside_set_returns                X       Filtered by assumption.
    ---------------------------------------------------------------------------------------------
     test_generate_frame/deep_zoom_without_advanpix              X       Filtered by assumption.


Test Summary:
    Total Tests: 72
         Passed: 70
         Failed: 0
     Incomplete: 2
       Duration: 9.2905 seconds testing time.
```

That is the 67 tests after B2.1 plus the five new ones, all passing. The longer duration is the new figures; the first test, which draws the first figure of the session, takes about 4 s.

**What else this closes.** Nothing else. Click-to-zoom now works in `mandelbrot_gui` in its default CPU mode, and section 2's entry-point table says so. `mandelbrot.m` still stops on launch, on B2.5, before its callbacks are installed, so the 0.4 Status line still holds. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. The stale-global case, and the verified error for the empty one, went into B2.10's text rather than a new item. No organizational or speed item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.3 — CPU iteration cap</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. In `generate_frame`'s CPU branch, the `while` condition is `isnan(min(depth_map(:), [], 'omitnan')) || depth < min(depth_map(:), [], 'omitnan') + depth_levels`. Its first half stays true for as long as no pixel has escaped, and nothing else bounds it, so on a frame wholly inside the set the loop never ends. Since B1.2 the GPU path stops the same search at `max_search_depth = 1e4`, a variable at the top of `generate_frame`, but the CPU loop did not read it. I did not re-run HEAD on an interior frame, since the call does not return; the bug was verified when it was recorded, and `frame_inside_set_returns` was pending on it.

**The fix.** The condition is now `(isnan(min(...)) && depth <= max_search_depth) || (depth < min(...) + depth_levels)`, the rule B2.3's note prescribed, with a two-line comment saying where the GPU path's search stops. While no pixel has escaped, the loop runs step indices 0 through 10000 and then stops, and the map is left all NaN. Those are exactly the step indices the GPU kernel tries at its last cap, since `escape_depth`'s `max_depth` is the last index it tries and the GPU search's cap is clamped to `max_search_depth`. Once a pixel has escaped, at step index `m`, the first half is false and the second half is unchanged, so the loop runs on to `m + depth_levels - 1` as before, even past the cap, which is what the GPU path's `last_step` gives. On any frame with an escape at or before the cap, the loop runs the same steps as on HEAD: until the first escape, `depth` is at most `m`, so the new clause is true whenever the old one was. Such frames are therefore bit-identical to HEAD, which the evidence below checks. With log colour, an all-NaN map stays all NaN, on both paths.

**`max_depth` in `mandelbrot.m`, deleted.** B2.1 left the script's `max_depth = 1000` in place, documented as unused, for this item to wire in or delete. I deleted it: the assignment, its name in the `global` statement, and its line in the header's parameter block. The cap now lives in one place, `generate_frame`, whose signature is unchanged. Wiring the script's value in would have meant an eighth, optional argument to `generate_frame`, so a second place to set the cap, and the script's value of 1000 would have turned every frame whose first escape lies past step 1000 into an all-NaN frame. Deep zooms reach that: the width-1e-10 frame in B1.2's evidence has its first escape at 181, and the cusp frame in this item's evidence at 9929. No other file declares `global max_depth`, so dropping it from the script's `global` statement changes nothing elsewhere. The only other place a cap could be set is `mandelbrot_gui`'s max-depth edit box, whose callback does not exist (B2.13). I added a sentence to B2.13 saying that wiring it means making the cap an optional argument of `generate_frame` after `min_depth`, so that existing calls keep working. That is B2.13's decision, not this item's.

**Headers.** `generate_frame`'s header no longer says that the CPU path ignores the cap and never returns. It now says that on both paths the search gives up after step index `max_search_depth`, set at the top of the function and the one place the cap is configured; that a frame with no escape by then, such as one wholly inside the set, comes back all NaN; that a frame whose first escape is found still runs on past the cap; and that a wholly interior frame pays for all 10001 steps on every pixel. The comment on `max_search_depth` itself now ends "both paths". `test_generate_frame`'s class header no longer warns against calling the CPU path on an interior frame. Every line of the three edited files is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed, so no caller needed editing. I ran `git grep -n -I` over every tracked file except this plan, for `generate_frame`, `max_depth` and `max_search_depth`. `generate_frame` is called by `mandelbrot.m` (two calls), `mandelbrot_gui.m` (four), `explore_click.m` (one), `tools/golden_harness.m`, `tests/test_generate_frame.m`, `tests/test_explore_click.m` and `tests/test_depth_to_rgb.m`. `max_search_depth` appears only in `generate_frame.m`. After the edit, `max_depth` appears only as `escape_depth`'s parameter, the harness's `escape_kernel` wrapper of it, and `mandelbrot_gui.m`'s `max_depth_input` and `max_depth_text` controls, its commented-out `enter_max_depth` stub and the header line naming that missing callback. None of those is the script's global, and `mandelbrot_gui`'s own `global` statement does not name `max_depth`. No ancestral or excluded directory remains (O1.1). The README names none of these identifiers.

**Evidence.** The HEAD copy of `generate_frame.m` was saved, renamed `old_generate_frame`, in a scratch directory outside the repo. A scratch script ran 11 frames with escapes: the harness's three (the centres and widths of `cpu_and_gpu_agree`'s first three, at the harness's larger sizes), a `0.3 + 0.5i` frame at width 0.2, the `mandelbrot_gui` start frame at 600 by 400, the width-1e-10 frame, the all-escaping 7-by-5 test frame, the width-1e-8 frame near `-1.7499`, and two frames right of the cusp, `0.25 + 1e-6` at width 1e-9 and `0.25 + 1e-7` at width 1e-10, whose first escapes are at 3138 and 9929. Each ran at five `depth_levels` (50, 20, 1, 0, 7.5), with log colour off and on. Each new CPU map was compared with HEAD's CPU map, and each GPU map with the new CPU map, by `isequaln` on the full array. To pin the boundary itself, the script then scanned centres `0.25 + r + 5e-11i` for 1-by-1 frames whose one grid point, at imaginary part 0, escapes under `escape_depth` at step index 9999, 10000, 10001 and 10002, and ran each at `depth_levels` 50 and 0. (Off the real axis, at imaginary part -5e-11, those points are inside the set, which is why the centre carries `5e-11i`.) Last, it ran the 8-by-8 frame around `-0.1` and a 40-by-40 one, both wholly inside the set. Output, MATLAB R2024a, verbatim, from two runs of the script (the first scan used the off-axis centres and found nothing, so the boundary part was re-run with the corrected centres):

```
canUseGPU: 1
frame  1: shallowest escape 0
frame  2: shallowest escape 23
frame  3: shallowest escape 96
frame  4: shallowest escape 6
frame  5: shallowest escape 0
frame  6: shallowest escape 181
frame  7: shallowest escape 310
frame  8: shallowest escape 0
frame  9: shallowest escape 147
frame 10: shallowest escape 3138
frame 11: shallowest escape 9929
new cpu vs HEAD cpu (frames with escapes): 110 of 110 isequaln
gpu vs new cpu (same frames): 110 of 110 isequaln
inside-set 8x8 cpu: 0.067 s, size [8 8], all NaN 1, gpu isequaln 1, log isequaln 1
inside-set 40x40 cpu: 0.268 s, size [40 40], all NaN 1, gpu isequaln 1, log isequaln 1
```

```
1x1 frame, kernel depth  9999, depth_levels 50: cpu  9999, HEAD cpu  9999, gpu  9999, isequaln 1
1x1 frame, kernel depth  9999, depth_levels  0: cpu  9999, HEAD cpu  9999, gpu  9999, isequaln 1
1x1 frame, kernel depth 10000, depth_levels 50: cpu 10000, HEAD cpu 10000, gpu 10000, isequaln 1
1x1 frame, kernel depth 10000, depth_levels  0: cpu 10000, HEAD cpu 10000, gpu 10000, isequaln 1
1x1 frame, kernel depth 10001, depth_levels 50: cpu   NaN, gpu   NaN, isequaln 1
1x1 frame, kernel depth 10001, depth_levels  0: cpu   NaN, gpu   NaN, isequaln 1
1x1 frame, kernel depth 10002, depth_levels 50: cpu   NaN, gpu   NaN, isequaln 1
1x1 frame, kernel depth 10002, depth_levels  0: cpu   NaN, gpu   NaN, isequaln 1
```

A first escape at step index 10000 is found and recorded on both paths, and one at 10001 is not, on either. HEAD was not run on the last two, since it would iterate on to their escape and differ by design. The 1-by-1 frames lean on `frame_grid`'s single-pixel placement (B3.7), which is why they stay in the scratch evidence and out of the test suite.

**Timings.** 600 by 400, `depth_levels` 50, R2024a, through `generate_frame`, the same RTX 4080 as B1.2. The wholly interior frame is `-0.1` at width 1e-3, timed 3 times with no warm-up, since one call takes seconds; the GPU and the two ordinary CPU frames are medians of 3 and 5 timed calls after one warm-up. Verbatim:

```
24.1.0.2537033 (R2024a)
inside-set 600x400 cpu: 8.9 8.4 8.5 s (median 8.5), size [400 600], all NaN 1
inside-set 600x400 gpu: median 0.533 s, isequaln cpu 1
width-5 600x400 cpu: median 0.043 s
width-1e-6 600x400 cpu: median 0.231 s
```

The ordinary frames are unchanged from B1.2's figures (0.043 s and 0.247 s then), as expected, since the new clause is one scalar comparison per step. The interior frame takes 8.5 s on the CPU, 16 times the GPU's 0.53 s. In explore mode that is a freeze of 8.5 s, more at the GUI's own 1100 by 600, on any click deep in the interior, so I filed it as 🟡 S3.5 and added the number to Q2, next to the 1e4 default it depends on. Nothing was optimized here.

**Tests.** `test_generate_frame/frame_inside_set_returns` is enabled: its `pending_bug(test_case, 'B2.3', ...)` line and the comment above it are deleted, and it now also verifies that the frame is all NaN, as its GPU twin does. It takes 0.04 s. `cpu_and_gpu_agree` gains three frames, each run with log colour off and on as the others are: `0.25 + 1e-4` at width 2e-6 (first escape at 310, past `depth_levels`, so the GPU path needs its doubling passes), `0.25 + 1e-7` at width 1e-10 (first escape at 9929, just short of the cap, where the GPU's last search pass is the clamped one), and `-0.1` at width 1e-3 (no escape). A comment above the frame list says so. The comments that tied `frame_inside_set_returns_on_gpu` and `interior_pixels_stay_nan` to B2.3 now drop the reference. `checkcode` returns no messages for `generate_frame.m` or `tests/test_generate_frame.m`; on `mandelbrot.m` it returns the same 7 as after B2.1. `buildtool` from the repo root, R2024a, exit status 0, with the "was filtered" blocks cut. `check` reported 19 files, 0 errors (threshold 0) and 53 warnings (threshold Inf), the same as after B2.2. `test` then printed:

```
Failure Summary:

     Name                                            Failed  Incomplete  Reason(s)
    =============================================================================================
     test_generate_frame/deep_zoom_without_advanpix              X       Filtered by assumption.


Test Summary:
    Total Tests: 72
         Passed: 71
         Failed: 0
     Incomplete: 1
       Duration: 9.7981 seconds testing time.
```

That is B2.2's 72 tests with one fewer incomplete. A separate `runtests('tests/test_generate_frame.m')` gave 0.26 s for the extended `cpu_and_gpu_agree`.

**Golden reference.** No harness frame is wholly inside the set, and every harness frame has an escape well before the cap, so replay was expected to pass unchanged, and it did, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**What else this closes.** Nothing else. Q2 now gives the cost of the 1e4 default on the CPU. B2.13 notes where a configurable cap would go. Section 0.5's Status line now names B2.3's timings beside B1.2's. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟡 S3.5, filed in 0.5: a wholly interior frame costs 8.5 s on the CPU at 600 by 400. No new bug or organizational item was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.4 — running without Advanpix</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. Three functions test `log10(width) < -11` and then call `mp`, the class of the Advanpix Multiprecision Computing Toolbox, which is commercial, not installed here, and not documented anywhere in the repo. `generate_frame` calls `mp.Digits` and converts `center` and `width`; `complex_at_pixel` converts its local `center`; and `pixel_to_complex`, the former `convert_pixel_to_complex_coords`, converts the global `center` in place. The plan named the first and the last, and `complex_at_pixel` was split out of the last in O2.3. Without Advanpix, every one of them fails below a width of 1e-11, the first with `Unable to resolve the name 'mp.Digits'`, as B2.1's movie run and O2.6's scratch check showed. The movie in `mandelbrot.m` reaches it on its second frame, and explore mode would on the first click below the threshold.

**The fix.** I took the plan's first option. A new function, `use_multiprecision(width)`, is now the one place that decides whether a frame goes to `mp`. It returns true only when `log10(width) < -11`, the threshold the three callers used, and `mp` is installed. Below the threshold without `mp`, it returns false and warns, identifier `use_multiprecision:no_advanpix`, that it is computing in `double` and the image will pixelate at this depth. Each of the three callers now reads `if use_multiprecision(width)` where it read `if log10(width) < -11`, and nothing inside their `if` blocks changed. So without Advanpix the frame, the click and the readout stay `double`. The `vpa` option was not taken: it needs the Symbolic Math Toolbox, which is just as optional, and is very slow. Perturbation theory, the long-term answer, stays in section 4.

**How it detects Advanpix.** With `which('mp')`, not `exist('mp', 'class') == 8`. I checked both on stand-in classes in a scratch directory. `exist(name, 'class')` gave 8 for a classdef in a plain file and in an `@` folder, but 0 for an old-style `@` folder class and for a function, since it only knows an old-style class once an object has been made. `exist(name, 'file')` gave 2 for all four, but would also count a folder named `mp`. `which` finds a classdef, an old-style constructor, a MEX file or a P-file, whichever form Advanpix ships in, and never a folder. In this R2024a install, with its toolboxes, `which('mp')` is empty, so nothing else in MATLAB answers to the name. The test that had `exist('mp', 'class') == 8` in its assumption now uses the same check as the helper.

**Once per session, not once per call.** The warning is given the first time and then held back by a persistent flag. A movie calls `generate_frame` once per frame, and explore mode calls `pixel_to_complex` on every mouse move, which with a per-call warning would print a line for each one. `warning('off', id)` alone would not do it, since the user would have to know to type it, and turning the warning off from inside the helper would change the user's warning state for the rest of the session. The persistent flag lives in each MATLAB process, so in a `parfor` movie each worker warns once. The movie run below printed it twice, from the two workers that took frames 2 and 3. `clear use_multiprecision` resets the flag, which is what the tests do, and `warning('off', 'use_multiprecision:no_advanpix')` silences it. The helper's header says all of this.

**The `mp` path, when Advanpix is installed.** I could not run it, since Advanpix is not installed, so I checked it two ways. By reading: when `which('mp')` finds it, `use_multiprecision` returns exactly `log10(width) < -11`, so each caller takes its `if` block on exactly the widths it did before, and the blocks themselves are byte-identical to HEAD. The one assumption is that `which` finds Advanpix wherever MATLAB's own call to `mp` would, which holds for any form on the path. By running: a stand-in `mp` in a scratch directory, a classdef subclass of `double` that logs each construction and each `Digits` call, was put on the path. Then the new code and the HEAD copies of the three files, renamed `old_*`, were run side by side. The logs and outputs matched, and no warning was given, at widths 1e-12, 1e-40, 1e-11 and 3. At 1e-12, `generate_frame` called `Digits(34)` and converted twice. At 1e-40 it called `Digits(43)`. At 1e-11, which is not below the threshold, and at 3, nothing was called. At 1e-13 the global `center` became class `mp` in both copies of `pixel_to_complex`, so B3.1's side effect is kept as it was, and was not fixed. B3.4 is untouched as well. Output, MATLAB R2024a, verbatim:

```
without stub: which('mp') empty 1
fallback map: class double, size [4 6], warning id use_multiprecision:no_advanpix
generate_frame width 1e-12: log new {Digits(34) mp(double) mp(double)} old {Digits(34) mp(double) mp(double)}, same log 1, isequaln 1, warning ''
generate_frame width 1e-40: log new {Digits(43) mp(double) mp(double)} old {Digits(43) mp(double) mp(double)}, same log 1, isequaln 1, warning ''
generate_frame width 1e-11: log new {} old {}, same log 1, isequaln 1, warning ''
generate_frame width 3: log new {} old {}, same log 1, isequaln 1, warning ''
stub map at 1e-12 isequaln fallback map: 1
complex_at_pixel width 1e-13: log new {mp(double)} old {mp(double)}, isequal 1
pixel_to_complex width 1e-13: log new {mp(double) mp(mp)} old {mp(double) mp(mp)}, global center class new mp old mp, isequal 1
complex_at_pixel width 1e-06: log new {} old {}, isequal 1
pixel_to_complex width 1e-06: log new {} old {}, global center class new double old double, isequal 1
24.1.0.2537033 (R2024a)
```

The "fallback map" line ran before the stand-in was put on the path, and its warning text was printed in full. The stand-in computes in `double`, since arithmetic on a subclass of `double` returns `double`, which is why its map equals the fallback map. That shows only that the branch is taken and the calls are made in the same order, not anything about Advanpix's own arithmetic.

**Call sites, and why the list is exhaustive.** No signature changed. I ran `git grep -n -I` over every tracked file except this plan for `log10`, `1e-11`, `mp(` and `mp.Digits`. The only threshold tests were the three replaced, and the only calls to `mp` are inside their `if` blocks. `generate_frame`'s second test, `log10(width) > -33`, is inside its block and chooses the digit count, so it stays. `mandelbrot.m`'s `initial_width = 1e-11` is a parameter, and `frame_grid`'s header mentions `mp` only as an input type. `use_multiprecision` collided with nothing: `which('use_multiprecision', '-all')` was empty before the file was added. No ancestral or excluded directory remains (O1.1).

**Headers.** `use_multiprecision.m` has the exemplar's shape. `generate_frame`, `complex_at_pixel` and `pixel_to_complex` now say that the `mp` path needs Advanpix and that without it they warn once and stay `double`, and their See also lines name the helper. `mandelbrot.m`'s header says that every movie frame after the first is below the threshold, and so pixelates without Advanpix, with one warning per worker. Every line of the edited files is 100 characters or fewer, with LF line endings. `checkcode` gives no messages for `use_multiprecision.m`, `generate_frame.m`, `complex_at_pixel.m` or `tests/test_generate_frame.m`. On `pixel_to_complex.m` and `tests/test_pixel_coordinates.m` it gives only the `global` messages they had before.

**Tests.** `test_generate_frame/deep_zoom_without_advanpix` is enabled: its `pending_bug` line is deleted. It clears `use_multiprecision` first, and again at teardown, so that it does not depend on test order. It then checks that a 6-by-4 frame at width 1e-12 gives the warning, by `verifyWarning`, and comes back as a 4-by-6 `double` map, finite or NaN, with some escapes. A second call must be warning-free. The new `test_pixel_coordinates/deep_zoom_without_advanpix` sets the globals to a 7-by-5 frame at width 1e-13. It checks that `complex_at_pixel` gives the warning, returns a `double`, and returns the centre exactly at the centre pixel. `pixel_to_complex` must then be warning-free, agree with `frame_grid` at the corner to within the suite's tolerance, and leave the global `center` `double`. Both tests are filtered, not failed, when `which('mp')` finds Advanpix. On HEAD both would fail, with `mp.Digits` and `mp` unresolved. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 20
         Errors: 0 (Threshold: 0)
       Warnings: 53 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... ...

Test Summary:
    Total Tests: 73
         Passed: 73
         Failed: 0
     Incomplete: 0
       Duration: 9.5097 seconds testing time.

** Finished test
```

That is B2.3's 72 tests plus the new one, with no test left pending. `check` has one more file, the helper, and the same 53 warnings.

**Movie mode.** This part is recorded, not fixed. I copied the root `.m` files to a scratch directory outside the repo, without `buildfile.m`. In the copy only, I set `app_mode = 'movie'` and `n_zooms = 3`, and ran it inside `try`. Afterwards the runner removed the root defaults `DefaultFigureWindowStyle`, `DefaultFigureMenu` and `DefaultFigureMenuBar`, and shut the pool down. Verbatim, with the warnings' hyperlinked stack lines cut:

```
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Warning: Width 9.62351e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Warning: Width 9.80995e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
ERROR: MATLAB:badsubscript
  Index in position 1 is invalid. Array indices must be positive integers or logical values.
  at depth_to_rgb:46
  at mandelbrot:83
  at run_movie:2
no movie.mp4
root MenuBar default now: figure, WindowStyle default now: normal
Parallel pool using the 'Processes' profile is shutting down.
```

The run now gets past B2.4. Frames 2 and 3 are computed in `double`, each on its own worker, which is why each gives the warning once. It then stops on B2.8 alone, the empty `cmap` reaching `depth_to_rgb`, the same failure the 1-frame run showed in B2.1. No `movie.mp4` was written, and `VideoWriter` warned `No video frames were written to this file` when it was cleared. I added this to B2.8's text.

**Golden reference.** Every harness frame is wider than 1e-11, so `use_multiprecision` returns false without warning on all of them, the same branch as before. Replay was expected to pass unchanged, and it did, verbatim:

```
golden_harness replay: all 12 entries identical
24.1.0.2537033 (R2024a)
```

**What else this closes.** Nothing else. B3.1 and B3.4 stay open and latent. Their texts said they were unreachable because of this crash. They now say it is because the frame stays `double` without `mp`. Section 2 now says that Advanpix is optional. The 0.4 Status line still holds, since B2.5 and B2.8 still stop `mandelbrot.m`. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.5 — readout without the GUI</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. `explore_mouse_move` ended with `set(uicontrol(show_x_center), 'String', real(location))` and the same line for `show_y_center`. Only `mandelbrot_gui` assigns those two globals. `mandelbrot.m` never declares them, so when `explore_mouse_move` declares them `global` they come into being empty, and `uicontrol([])` fails. `show_frame` calls `explore_mouse_move` once itself, right after drawing the first frame and before it installs the two mouse callbacks, so the script stopped there on launch and no mouse move or click ever reached it. Reproduced on HEAD with the runner described below, verbatim:

```
ERROR: MATLAB:hgbuiltins:object_creation:InvalidConvenienceArgHandle
  First argument must be a valid parent, such as a Figure or Panel object.
  at explore_mouse_move:35
  at show_frame:52
  at mandelbrot:72
  at run_script_explore:7
1 figure(s) open
WindowButtonMotionFcn installed: 0, WindowButtonDownFcn installed: 0
  image 1: CData size [500  500    3]
  image 2: CData size [500  500]
show_x_center class double, isempty 1
```

I found a second way in while testing. Once a `mandelbrot_gui` window is closed, the two globals still hold its deleted box handles, since nothing clears globals (O2.2). `uicontrol` on a deleted handle fails as well, with `MATLAB:hg:DeletedObject`, `Cannot set property to a deleted object.` So the script also failed on launch when it ran after the GUI in the same session, on the same line.

**The fix.** The two lines now call a new local function, `show_readout(box, value)`. Its body is `if isscalar(box) && isgraphics(box)`, then `set(box, 'String', value)`. `isgraphics` is false for a deleted handle. `isscalar` comes first because `isgraphics([])` returns an empty array, which `&&` refuses. The zoom rectangle update and `location = pixel_to_complex(coords)` are unchanged and still run first, unconditionally, so the rectangle and the `location` global behave as before in both drivers, with or without boxes. The value is still assigned to `String` as a number, so it still shows about 6 significant digits (B2.11), and the whole `CurrentPoint` matrix is still passed (B2.22). Both stay open.

**Why `set(box, ...)` and not `set(uicontrol(box), ...)`.** With an existing handle, `uicontrol(h)` is the documented syntax for giving `h` the keyboard focus, and it returns `h`. I checked the return value: `isequal(uicontrol(t), t)` is 1. The focus effect is from MathWorks' `uicontrol` reference page, since R2024a's local help text does not mention this form. I could not observe focus headlessly, because a figure in a `-batch` session never has the keyboard. So the old line set `String`, and on the side moved the focus to the box on every mouse move. In explore mode `mandelbrot_gui`'s boxes are text boxes, but two edit boxes sit beside them, the colour-levels and max-depth boxes. If the documented behaviour holds, a mouse move over the image would take the focus away from either of them while the user was typing. Their callbacks do not exist yet (B2.13), so nothing visible breaks today. Since the helper must test the handle anyway, I used `set(box, ...)`, the direct form of what the line means, which has no side effect. It writes the same strings, which the GUI run below shows. `mandelbrot_gui`'s `set_app_mode` uses the same idiom, `set(uicontrol(show_x_center), 'Style', ...)`, but only once per mode switch, not on every move. I left it alone, for O2.1, and filed nothing.

**Header.** `explore_mouse_move`'s header now says that it stores the coordinate in `location`, that the readout is optional, that an empty or no longer valid box global is skipped while the rectangle and `location` are still updated (B2.5), and that the boxes are written with `set`, which does not move the focus. The two box globals are now documented as a handle, or empty for none. The helper has its own short header. Every line of the edited files is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed: `explore_mouse_move` still takes no arguments, and `show_readout` is local to its file. I ran `git grep -n -I` over every tracked file except this plan, for `explore_mouse_move`, `show_x_center`, `show_y_center` and `uicontrol(`. `explore_mouse_move` is called in one place, `show_frame.m`, once directly and once as the installed `WindowButtonMotionFcn`, and named in the headers of `mandelbrot.m`, `mandelbrot_gui.m` and `show_frame.m`. The two globals are assigned only in `mandelbrot_gui.m` and in `tests/test_explore_click.m`, which builds real boxes, as the GUI does. They are read in `explore_mouse_move.m` and in `mandelbrot_gui.m`'s `set_app_mode`, which is not changed. `uicontrol` applied to an existing handle appears only in those two places. No ancestral or excluded directory remains (O1.1). The README names none of these identifiers.

**Evidence, `mandelbrot.m`.** A scratch runner outside the repo `cd`s to the repo root, clears the globals, and runs `mandelbrot` inside `try`. The script's `clear variables` clears the runner's own variables, so the runner keeps its label in the root's application data. It then reports the open figure, its callbacks and images, and drives three mouse moves. Each sets the figure's `CurrentPoint`, in pixels, which is the script figure's unit, and calls the installed `WindowButtonMotionFcn` with `(fig, [])`. After each move it prints the axes point, the zoom rectangle's `Position` and `location`, and checks `location` against `pixel_to_complex` of the axes' `CurrentPoint`. Last it closes every figure and removes the root defaults `DefaultFigureWindowStyle`, `DefaultFigureMenu` and `DefaultFigureMenuBar` that the script set (B2.21). After the fix, MATLAB R2024a, verbatim:

```
mandelbrot.m returned normally
1 figure(s) open
WindowButtonMotionFcn installed: 1, WindowButtonDownFcn installed: 1
  image 1: CData size [500  500    3]
  image 2: CData size [500  500]
show_x_center class double, isempty 1
figure Units pixels, Position [100  100  500  500]
new move 1: figure [120 380] -> axes [120.0 121.0]; zoom_rect [70.0  71.0 100.0 100.0]; location -0.840018751755207+0.224304941679875i; == pixel_to_complex: 1
new move 2: figure [250 250] -> axes [250.0 251.0]; zoom_rect [200.0 201.0 100.0 100.0]; location -0.840018751752602+0.22430494167727i; == pixel_to_complex: 1
new move 3: figure [400 90] -> axes [400.0 411.0]; zoom_rect [350.0 361.0 100.0 100.0]; location -0.840018751749596+0.224304941674264i; == pixel_to_complex: 1
root defaults restored: WindowStyle=normal MenuBar=figure
24.1.0.2537033 (R2024a)
```

The script now returns, with the first frame drawn and both callbacks installed. Each move centres the 100-by-100 rectangle on the pointer, `zoom_rect_frac` 0.2 of the 500-pixel frame, and sets `location`. A second runner launched the script the same way and then clicked through the installed `WindowButtonDownFcn` at the frame centre, an alt click and then a normal one. Verbatim: `alt click: width 1e-11 -> 5e-11` and `normal click: width 5e-11 -> 1e-11`. So explore mode in `mandelbrot.m` now works end to end, on the CPU, its hard-coded default. Its readout is simply absent, since the script has no boxes.

**Evidence, `mandelbrot_gui`.** A third runner launches `mandelbrot_gui` with the root default `WindowStyle` set to `'normal'` for the run, because this user's default is `'docked'` (B2.12), and restores it at the end. It finds the app's figure as the one with a `WindowButtonMotionFcn`. It drives three moves in normalized units, since the GUI leaves its figure `Units` `'normalized'` (B2.2's log), and checks that each box shows `real(location)` and `imag(location)` to 6 significant digits. It then closes the GUI and runs `mandelbrot.m` in the same session, which is the deleted-handle case. I ran it once against a copy of HEAD's root `.m` files in a scratch directory, and once against the repo. Verbatim:

```
HEAD: 2 figure(s) open, 1 with a motion callback; boxes valid 1 1
HEAD: after launch, boxes show "-3.34457" and "1.59249"
HEAD move 1: figure [0.27 0.33] -> axes [298.0 402.0]; zoom_rect [243.0 372.0 110.0  60.0]; boxes "-1.98879" "0.235688"; match real/imag(location) to 6 digits: 1 1
HEAD move 2: figure [0.64 0.75] -> axes [705.0 150.0]; zoom_rect [650.0 120.0 110.0  60.0]; boxes "-0.137107" "-1.6174"; match real/imag(location) to 6 digits: 1 1
HEAD move 3: figure [0.50 0.50] -> axes [551.0 300.0]; zoom_rect [496.0 270.0 110.0  60.0]; boxes "-0.837744" "-0.916232"; match real/imag(location) to 6 digits: 1 1
HEAD: GUI closed; boxes valid 0 0
HEAD: mandelbrot.m after the GUI: ERROR MATLAB:hg:DeletedObject: Cannot set property to a deleted object. (at explore_mouse_move:35)
HEAD: script figure has motion callback 0, button-down callback 0
root defaults after: WindowStyle=docked MenuBar=figure Menu=figure
```

```
new: 2 figure(s) open, 1 with a motion callback; boxes valid 1 1
new: after launch, boxes show "-3.34457" and "1.59249"
new move 1: figure [0.27 0.33] -> axes [298.0 402.0]; zoom_rect [243.0 372.0 110.0  60.0]; boxes "-1.98879" "0.235688"; match real/imag(location) to 6 digits: 1 1
new move 2: figure [0.64 0.75] -> axes [705.0 150.0]; zoom_rect [650.0 120.0 110.0  60.0]; boxes "-0.137107" "-1.6174"; match real/imag(location) to 6 digits: 1 1
new move 3: figure [0.50 0.50] -> axes [551.0 300.0]; zoom_rect [496.0 270.0 110.0  60.0]; boxes "-0.837744" "-0.916232"; match real/imag(location) to 6 digits: 1 1
new: GUI closed; boxes valid 0 0
new: mandelbrot.m after the GUI returned normally
new: script figure has motion callback 1, button-down callback 1
root defaults after: WindowStyle=docked MenuBar=figure Menu=figure
```

The GUI's readout still updates on every move, and its launch strings, rectangle positions and box strings are identical, character for character, before and after the fix. The imaginary readouts are B2.22's wrong values on both, as expected. After the GUI is closed, the script now launches with its callbacks installed, where HEAD failed. The last line of each run shows the root defaults back at this user's own `'docked'` style, with the script's menu settings removed.

**The test.** I added `tests/test_explore_mouse_move.m`, 126 lines, on the pattern of `test_explore_click`. It builds the explore state at 60 by 40 pixels: the globals, a hidden figure with `WindowStyle` `'normal'` and axes filling it, and a first frame drawn by `show_frame` in `'explore'` mode. `show_frame` itself calls `explore_mouse_move`, so the launch path is covered. It has one test, `move_follows_pointer`, run with three values of the parameter `readout`: `none`, with both box globals empty, as in `mandelbrot.m`; `deleted`, with boxes created and then deleted, as after a closed GUI; and `live`, with two text boxes, as in `mandelbrot_gui`. Each makes three moves through the installed `WindowButtonMotionFcn`. Each move must centre the rectangle on the axes point and set `location` to a scalar, whose real part must equal that of `complex_at_pixel` at the axes point. The imaginary part is not checked, since it is B2.22's. With live boxes, they must show `real(location)` and `imag(location)` to a relative `1e-5`, which will still hold when B2.11 adds digits. Every global the callbacks touch is saved and restored at teardown, and the figure is closed. With HEAD's `explore_mouse_move.m` swapped in, from a scratch copy that was copied back afterwards, `none` failed with `First argument must be a valid parent, such as a Figure or Panel object.`, `deleted` with `Cannot set property to a deleted object.`, and `live` passed. With the fix all three pass. I also added `TEST_EXPLORE_MOUSE_MOVE` to `mandelbrot_test_case`'s `See also`. The `test` task's description in `buildfile.m` now reads "Unit tests in tests/: the compute core and the explore callbacks", in place of "... and click-to-zoom".

**Golden reference and tests.** The harness does not call `explore_mouse_move`, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives `explore_mouse_move.m` the same one message as before, on its `global` statement, and the new test three, one per `global` statement, as `test_explore_click` has. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 21
         Errors: 0 (Threshold: 0)
       Warnings: 56 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... ......

Test Summary:
    Total Tests: 76
         Passed: 76
         Failed: 0
     Incomplete: 0
       Duration: 7.7977 seconds testing time.

** Finished test
```

That is B2.4's 73 tests plus the three new ones, all passing. `check` has one more file and three more warnings, all three the new test's `global` statements.

**What else this closes.** Nothing else. B2.22 is now reachable in `mandelbrot.m` too, as its text anticipated, but only through `location`, since the script shows no readout. Section 2's entry-point table now says that `mandelbrot.m`'s explore mode works and its movie mode fails on B2.8. The 0.4 Status line said every launch path was broken. That no longer holds, so it now says that explore mode works on the CPU from both entry points, while the movie in `mandelbrot.m` and several GUI controls still fail. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None. The deleted-handle case is the same bug, reached another way, and is fixed with it. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.6 — colour-mode toggle</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found this by name, not by line number. `set_color_mode` is the `SelectionChangedFcn` of `mandelbrot_gui`'s `Colours` button group. It read `get(src, 'String')`, but in a button group's callback `src` is the group itself, which has no `String` property. So every selection failed before `log_colour` changed. The callback then compared the label with `'Bright'` and `'Smooth'`, which were the labels of the popup menu the radio buttons replaced (triage row T9). The buttons say `'bright'` and `'smooth'`, so even a correct read would have matched neither. Reproduced on HEAD with the runner described below, verbatim:

```
HEAD: 2 figure(s) open, 1 with a button-down callback
HEAD: Colours group has 2 buttons: bright, smooth; selected "bright"; log_colour 1 at launch
HEAD: select "smooth": ERROR MATLAB:hg:InvalidProperty
  Unrecognized property String for class matlab.ui.container.ButtonGroup.
  at mandelbrot_gui/set_color_mode:345
  at run_color_mode:27
HEAD: select "bright": ERROR MATLAB:hg:InvalidProperty
  Unrecognized property String for class matlab.ui.container.ButtonGroup.
  at mandelbrot_gui/set_color_mode:345
  at run_color_mode:27
HEAD: select "smooth": ERROR MATLAB:hg:InvalidProperty
  Unrecognized property String for class matlab.ui.container.ButtonGroup.
  at mandelbrot_gui/set_color_mode:345
  at run_color_mode:27
```

**The fix.** The label is now read with `get(event.NewValue, 'String')`, the same form `set_app_mode` uses on the other button group. The two comparisons now use `'bright'` and `'smooth'`. Bright sets `log_colour` to 1, the log scale, and smooth sets it to 0. At launch the first button, bright, is selected and `log_colour` is 1, so the two agree from the start. The variable name `get_color_mode` and the unused `src` and `handles` were left alone, for O2.1.

**Why it now redraws.** I was asked to decide whether the callback should redraw the current frame. Without a redraw, the change would show only when a new frame was made. In Explore mode that is the next click. In Movie mode, where clicks are not meant to zoom (B2.15), it is not until GO!. So the buttons would seem to do nothing. The code around the callback points the same way. `set_app_mode` redraws after it changes state. On a switch to Movie it redraws the current frame at the current width and centre, with `show_frame(generate_frame(width, center, resolution, depth_levels, log_colour, computation_mode))`. The plan already counts a missing redraw as a bug: B2.14 lists "doesn't redraw" among the resolution menu's faults. So `set_color_mode` now ends with that same statement. In Explore mode `show_frame` puts back the zoom rectangle and the two mouse callbacks, as it does on every draw. In Movie mode it clears the motion callback, as before. I did not file a new item for the redraw, since it is done here.

**What the redraw does not do.** Like `set_app_mode`'s redraws and the first draw at launch, it does not store the frame in the global `depth_map`. Only `explore_click` stores it. So after a switch, the stored map is still the last click's frame, in the other colour mode. In GPU mode, the next click then undoes the log on a map that has none, or skips it on a map that has one. That only changes `min_depth`, the first cap tried. Since B1.2, that changes the speed and not the frame. It is the same gap as B2.10's missing first frame, so I added it to B2.10's text, with a note that its fix should store the frame at every draw. I did not store it here, since that is B2.10's fix.

**Header.** The `Colours` line of `mandelbrot_gui`'s help used to say that `set_color_mode` was meant to set `log_colour` but read a property the group lacks. It now says that it sets `log_colour` from the selected button, 1 for bright and 0 for smooth, and redraws the current frame. The note that both buttons sit at one position outside the group stays, since that is B2.13. The one-line heading above the nested function now reads "set log_colour from the selected button's label, and redraw". Every line of the edited files is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed: `set_color_mode` still takes `(src, event, handles)`. I ran `git grep -n -I` over every tracked file except this plan, for `set_color_mode`, `color_mode_bright`, `color_mode_smooth`, `'Bright'` and `'Smooth'`. `set_color_mode` appears only in `mandelbrot_gui.m`, in three places: its definition, the help line, and `'SelectionChangedFcn', @set_color_mode`, the one place it is installed. The two button handles appear only where they are created. The capitalised labels appear nowhere. No ancestral or excluded directory remains (O1.1). The README names none of these.

**How the buttons were driven.** The buttons are invisible (B2.13), but they exist inside the group, so the callback can be fired directly. A scratch runner outside the repo `cd`s to the repo root and clears the globals. This user's root default `WindowStyle` is `'docked'` (B2.12), so the runner sets it to `'normal'` for the run and restores it with `onCleanup`. It launches `mandelbrot_gui` and finds the app's figure as the one with a `WindowButtonDownFcn`. It then finds the group by its `Title`, `Colours`, and its two radio buttons. For each choice it sets the group's `SelectedObject`, which does not fire the callback, and makes the app's figure current. It then calls `SelectionChangedFcn` with the group and a struct whose `EventName` is `'SelectionChanged'` and whose `OldValue` and `NewValue` are the old and new buttons. It selects smooth, then bright, then smooth. After each choice it prints `log_colour` before and after. It also checks the one 2-D image now in the axes against two direct `generate_frame` calls at the current width and centre, one in the new mode and one in the other. After the fix, R2024a, verbatim:

```
new: 2 figure(s) open, 1 with a button-down callback
new: Colours group has 2 buttons: bright, smooth; selected "bright"; log_colour 1 at launch
new: select "smooth": log_colour 1 -> 0; 2 image(s), drawn 2-D image [600  1100], isequaln direct generate_frame: 1, isequaln other mode: 0; max drawn 49
new: select "bright": log_colour 0 -> 1; 2 image(s), drawn 2-D image [600  1100], isequaln direct generate_frame: 1, isequaln other mode: 0; max drawn 3.912
new: select "smooth": log_colour 1 -> 0; 2 image(s), drawn 2-D image [600  1100], isequaln direct generate_frame: 1, isequaln other mode: 0; max drawn 49
docked
```

Each choice sets `log_colour`, and the frame drawn is exactly the frame in the new mode, not the old one. The largest value drawn is 49 iterations in smooth mode, and `log(49 + 1)` = 3.912 in bright mode. The two images are the depth image and B1.4's black interior layer. The last line shows the root default back at this user's `'docked'`.

**The test.** A practical test exists, so I added `tests/test_mandelbrot_gui.m`, 113 lines, as a home for tests of the GUI's controls. `set_color_mode` is a nested function, so the test cannot build a small state the way `test_explore_click` does. Instead it launches `mandelbrot_gui` itself, at the GUI's own 1100 by 600, and hides the figure straight away. The GUI makes its figure visible itself, so in an interactive session the figure shows for a moment. The root default `WindowStyle` is set to `'normal'` for the launch. The class has one test, `colour_buttons_set_log_colour_and_redraw`. It checks that bright is selected and `log_colour` is 1 at launch. Then it selects smooth, bright and smooth through the group's callback, as the runner does. After each choice, `log_colour` must be 0, 1 and 0 in turn, and the one 2-D image drawn must be `isequaln` to a direct `generate_frame` call. At teardown, every global the GUI writes and the root default are restored, and every figure the launch opened is closed: the GUI's and B2.12's stray one. The test takes about 6 s, most of it the launch. I ran it three ways, each time swapping in a version of `mandelbrot_gui.m` and copying the fixed file back from a scratch copy afterwards. With HEAD's version it errored with `MATLAB:hg:InvalidProperty`, `Unrecognized property String for class matlab.ui.container.ButtonGroup.`, at `set_color_mode` line 345. With the fix but without the redraw, it failed `frame drawn after selecting smooth` twice and passed for bright, whose frame was already drawn at launch. With the fix it passes. I also added `TEST_MANDELBROT_GUI` to `mandelbrot_test_case`'s `See also`. The `test` task's description in `buildfile.m` now reads "Unit tests in tests/: compute core, explore callbacks, GUI controls".

**Golden reference and tests.** The harness does not call the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives `mandelbrot_gui.m` the same number of messages as before. On `set_color_mode` the two unused inputs are now `src` and `handles`, where they were `event` and `handles`. The new test has four messages, one per `global` statement. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 22
         Errors: 0 (Threshold: 0)
       Warnings: 60 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......

Test Summary:
    Total Tests: 77
         Passed: 77
         Failed: 0
     Incomplete: 0
       Duration: 10.2742 seconds testing time.

** Finished test
```

That is B2.5's 76 tests plus the new one, all passing. `check` has one more file and four more warnings, all four from the new test's `global` statements. After that run I shortened the `buildfile.m` description, to keep its line within 100 characters, and ran `buildtool` again to confirm the result is unchanged.

**What else this closes.** Nothing else. The 0.4 Status line no longer lists B2.6 among the GUI controls that fail. Section 2's entry-point table now says that the colour buttons work, though they cannot be seen. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. The stale `depth_map` after a colour switch is B2.10's gap, reached another way, and went into B2.10's text. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.7 — movie centre</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found this by name, not by line number. `go_button_callback` in `mandelbrot_gui.m` began with `center = complex(x_center, y_center)`. The globals `x_center` and `y_center` are written only by `enter_x_callback` and `enter_y_callback`, the callbacks of the two centre boxes in Movie mode, and nothing sets them at launch. So pressing GO! before typing in both boxes gave `complex([], [])`, which is empty. That emptied the global `center`, and the first frame then failed inside `frame_grid`. The callbacks also stored whatever `str2double` returned, so text, an empty box, `Inf` or a complex number went straight into the centre. The boxes did not help: on the switch to Movie they kept the last pointer readout from Explore mode, which is not the centre. The item's file:line reference no longer matched, as expected; the description did.

**How it was driven.** GO! renders 50 frames at 1100 by 600 (B2.16 hard-codes that), in a `parfor` loop, and writes `movie.mp4` to the current folder. So the runner used a scratch copy of `mandelbrot_gui.m` with `n_zooms = 3`, the only difference, put first on the path. It ran with a scratch folder outside the repo as the current folder, so the movie landed there. It also deleted every movie it made, and closed the parallel pool with `delete(gcp('nocreate'))` at the end. As in B2.6, the runner set the root default `WindowStyle` to `'normal'` for the run and restored this user's `'docked'` afterwards. It launched the GUI and hid the figure. It switched to Movie through the mode group's `SelectionChangedFcn`, with a synthetic event, and pressed GO! by calling its `Callback`. It then typed bad values into the boxes, by setting their `String` and calling their `Callback`, and finally typed `-0.75` and `0.1` and pressed GO! again. Each movie was opened with `VideoReader` to count its frames. On HEAD's copy, R2024a, verbatim (three warnings from the runner's own clean-up, about a movie that did not exist, are left out):

```
HEAD: Movie mode; center -0.84001875175259+0.224304941677271i; x_center [], y_center []
HEAD: boxes show "-3.34457" and "1.59249"
HEAD: GO! with no centre typed: ERROR MATLAB:linspace:scalarInputs
  Inputs must be scalars.
  at linspace:22
  at frame_grid:49
  at generate_frame:76
HEAD: center is now size [0  0]
HEAD: no movie.mp4
HEAD: typed "abc" in x: x_center [NaN], y_center [], box now "abc"
HEAD: typed "" in x: x_center [NaN], y_center [], box now ""
HEAD: typed "Inf" in x: x_center [Inf], y_center [], box now "Inf"
HEAD: typed "NaN" in x: x_center [NaN], y_center [], box now "NaN"
HEAD: typed "1+2i" in x: x_center [1+2i], y_center [], box now "1+2i"
HEAD: typed "oops" in y: x_center [1+2i], y_center [NaN], box now "oops"
HEAD: typed "-0.75" in x: x_center [-0.75], y_center [NaN], box now "-0.75"
HEAD: typed "0.1" in y: x_center [-0.75], y_center [0.10000000000000001], box now "0.1"
HEAD: GO! with -0.75 + 0.1i typed: ok
HEAD: movie.mp4 65610 bytes, 3 frames of 1100x600
HEAD: center after GO! -0.75+0.10000000000000001i, equal to complex(-0.75, 0.1): 1
Parallel pool using the 'Processes' profile is shutting down.
docked
```

**The fix, and what I decided.** I was asked to choose how a bad entry is handled, and to document it. There are three parts. First, the Movie case of `set_app_mode` now sets `x_center` and `y_center` to the real and imaginary parts of `center`, the current view's centre, right after it installs the two box callbacks. It writes both into the boxes with `sprintf('%.17g', ...)`, so the boxes show the centre GO! will use, in full. Full precision matters because pressing Enter in an unchanged box re-reads its text. A rounded display would then move the centre slightly. Second, the two box callbacks now call a new local function, `read_center_part(box, previous, part_name)`. It reads the box with `str2double` and keeps the number only if it is a finite real scalar. Anything else is refused. The box is reset to the stored value, the stored value is kept, and a warning with the identifier `mandelbrot_gui:invalid_center` names what was ignored and what was kept. I chose to revert the box rather than leave the bad text in it, so the box always shows what GO! will use. I chose a command-window warning rather than a dialog, since the app already reports to the command window (the `toc` of every movie), and a `warndlg` would open another figure. Third, `go_button_callback` takes any part that is still empty or invalid from `center` before it builds the movie centre. After the first two parts this only matters if the globals are changed from outside the app. One case is a stale `x_center` left by an earlier session, since globals outlive the figure. The test for "finite real number" is a second new local function, `is_center_part`, used in both places. It checks `isnumeric`, `isscalar`, `isreal` and `isfinite`. `isreal` is needed because `str2double('1+2i')` returns a finite complex number, which `complex(x, y)` would then reject. Each switch to Movie starts again from the view's centre, so a centre typed earlier is not kept across a trip to Explore and back. GO! still sets `center` to the movie centre, as before.

**After the fix.** The same runner on a 3-frame copy of the fixed file, R2024a, verbatim (the stack lines printed under each warning are left out):

```
new: Movie mode; center -0.84001875175259+0.224304941677271i; x_center [-0.84001875175259], y_center [0.224304941677271]
new: boxes show "-0.84001875175259" and "0.224304941677271"
new: GO! with no centre typed: ok
new: movie.mp4 64070 bytes, 3 frames of 1100x600
[Warning: Ignored "abc": the centre's real part must be a finite real number; kept -0.84001875175259.]
new: typed "abc" in x: x_center [-0.84001875175259], y_center [0.224304941677271], box now "-0.84001875175259"; warning mandelbrot_gui:invalid_center: Ignored "abc": the centre's real part must be a finite real number; kept -0.84001875175259.
[Warning: Ignored "": the centre's real part must be a finite real number; kept -0.84001875175259.]
new: typed "" in x: x_center [-0.84001875175259], y_center [0.224304941677271], box now "-0.84001875175259"; warning mandelbrot_gui:invalid_center: Ignored "": the centre's real part must be a finite real number; kept -0.84001875175259.
[Warning: Ignored "Inf": the centre's real part must be a finite real number; kept -0.84001875175259.]
new: typed "Inf" in x: x_center [-0.84001875175259], y_center [0.224304941677271], box now "-0.84001875175259"; warning mandelbrot_gui:invalid_center: Ignored "Inf": the centre's real part must be a finite real number; kept -0.84001875175259.
[Warning: Ignored "NaN": the centre's real part must be a finite real number; kept -0.84001875175259.]
new: typed "NaN" in x: x_center [-0.84001875175259], y_center [0.224304941677271], box now "-0.84001875175259"; warning mandelbrot_gui:invalid_center: Ignored "NaN": the centre's real part must be a finite real number; kept -0.84001875175259.
[Warning: Ignored "1+2i": the centre's real part must be a finite real number; kept -0.84001875175259.]
new: typed "1+2i" in x: x_center [-0.84001875175259], y_center [0.224304941677271], box now "-0.84001875175259"; warning mandelbrot_gui:invalid_center: Ignored "1+2i": the centre's real part must be a finite real number; kept -0.84001875175259.
[Warning: Ignored "oops": the centre's imaginary part must be a finite real number; kept 0.224304941677271.]
new: typed "oops" in y: x_center [-0.84001875175259], y_center [0.224304941677271], box now "0.224304941677271"; warning mandelbrot_gui:invalid_center: Ignored "oops": the centre's imaginary part must be a finite real number; kept 0.224304941677271.
new: typed "-0.75" in x: x_center [-0.75], y_center [0.224304941677271], box now "-0.75"
new: typed "0.1" in y: x_center [-0.75], y_center [0.10000000000000001], box now "0.1"
new: GO! with -0.75 + 0.1i typed: ok
new: movie.mp4 65610 bytes, 3 frames of 1100x600
new: center after GO! -0.75+0.10000000000000001i, equal to complex(-0.75, 0.1): 1
Parallel pool using the 'Processes' profile is shutting down.
docked
```

GO! with nothing typed now writes a 3-frame movie. The movie made from the typed centre is the same size as HEAD's from the same centre, 65610 bytes. A second run checked the fallback in GO!. After the switch to Movie it set the globals to `x_center = []` and `y_center = NaN` and pressed GO! again. Verbatim:

```
fallback: GO! with no centre typed: ok
fallback: movie.mp4 64070 bytes, 3 frames of 1100x600
fallback: center after GO! unchanged: 1
fallback: GO! with x_center [] and y_center NaN: ok
fallback: movie.mp4 64070 bytes, 3 frames of 1100x600
fallback: x_center [-0.84001875175259], y_center [0.224304941677271], center unchanged: 1
```

Both movies match the default-centre movie of the first run in size, and `center` is exactly the launch centre after each. After every run the scratch folder was empty, no pool was left (`gcp('nocreate')` printed an empty pool array), and the root default was back at `'docked'`. In the repo, `git status --short --ignored` shows only the edited files and an ignored, 0-byte `movie.mp4` at the root. That file is dated 25 November 22:01, before this work started, and I left it alone.

**Header.** In `mandelbrot_gui`'s help, the Explore / Movie line now says that Movie sets `x_center` and `y_center` to the current centre and shows them in full, and that a typed value is stored only if it is a finite real number, with the warning identifier and the revert. The GO! line says a part that is empty or invalid is taken from `center`. The `center`, `x_center` and `y_center` entries under Globals now list every place that writes them. The two box callbacks' one-line headings say "if it is valid". Each new local function has a header in the exemplar's shape. Every line of the edited files is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed: `enter_x_callback`, `enter_y_callback` and `go_button_callback` still take `(src, event, handles)`. I ran `git grep -n -I` over every tracked file except this plan, for `enter_x_callback`, `enter_y_callback`, `go_button_callback`, `x_center`, `y_center`, `read_center_part`, `is_center_part` and `invalid_center`. The three callbacks appear only in `mandelbrot_gui.m`. Each is installed in one place: `go_button`'s `'Callback'`, and the two `set(..., 'Callback', ...)` calls in the Movie case. `x_center` and `y_center` appear only in `mandelbrot_gui.m` and in `test_mandelbrot_gui`, which saves and restores them. `mandelbrot.m`'s own movie does not use them (its failure is B2.8). `show_x_center` and `show_y_center` are also read by `explore_mouse_move`, which only runs in Explore mode, since `show_frame` clears the mouse-move callback in Movie mode. The two new names appear only where they are defined and called. `which('read_center_part', '-all')` and `which('is_center_part', '-all')` are both empty, so neither shadows anything. No ancestral or excluded directory remains (O1.1), and the README names none of these.

**The test.** `test_mandelbrot_gui` has a second test, `movie_centre_defaults_to_view_and_refuses_bad_input`. It launches the GUI as the first test does, and switches to Movie through the mode group's callback with the existing `select_button` helper. `x_center` and `y_center` must then equal the parts of the launch centre, and each box's text must read back, through `str2double`, as exactly that part. It then enters `'abc'`, `''`, `'Inf'`, `'NaN'` and `'1+2i'` in the real-part box and `'oops'` in the imaginary-part box, through a new helper, `enter_text`. Each must give the `mandelbrot_gui:invalid_center` warning, keep the stored part, and put the box back. Last, `'-0.75'` and `'0.1'` must be stored with no warning. The test does not press GO!, since that would render 50 full-size frames, open a parallel pool and write `movie.mp4` to the current folder. The class header now says so. It takes about 2 s. Run against HEAD's `mandelbrot_gui.m`, swapped in and then restored from a scratch copy (checked with `cmp`), 22 of its verifications fail, all but the two valid entries. Against the fix it passes.

**Golden reference and tests.** The harness does not call the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives `mandelbrot_gui.m` 35 messages, as on HEAD. The two box callbacks still leave `event` and `handles` unused, as before, and the new local functions add none. The test file goes from 4 messages to 5, the new one from the new test's `global` statement. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 22
         Errors: 0 (Threshold: 0)
       Warnings: 61 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... ........

Test Summary:
    Total Tests: 78
         Passed: 78
         Failed: 0
     Incomplete: 0
       Duration: 12.1886 seconds testing time.
                 
** Finished test
```

That is B2.6's 77 tests plus the new one, all passing, and one more `check` warning, the test's `global` statement.

**What else this closes.** Nothing else. B2.16 (the movie's hard-coded settings) and B2.15 (mode switching) are untouched. A click in Movie mode still zooms (B2.15), and it changes `center` but not the movie centre already in the boxes. That is the expected effect of B2.15, since clicks are not meant to zoom there, so I did not file it again. The 0.4 Status line no longer lists B2.7 among the GUI controls that fail. Section 2's entry-point table now says that GO! renders the movie at the view's centre or a typed one. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. On a switch back to Explore, the Explore case resets only the real-part box, to `real(location)`, so the imaginary-part box shows the movie centre's imaginary part until the pointer next moves. That was already true of typed text before this fix, it lasts until the first mouse move, and the mode-switch tidy-up belongs with B2.15 and B2.23, so I did not file it. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.8 — movie colormap</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name. The `parfor` loop in `mandelbrot.m`'s movie branch coloured each frame with `depth_to_rgb(..., cmap)`, reading the global `cmap`. The only writer of that global is `show_frame`, and movie mode never calls it, so `cmap` was always empty there. With zero colormap rows, `depth_to_rgb`'s index formula gives indices of 0 and below, and the first frame failed. The item was still accurate, apart from its reference to `mat2im`, which O1.3 replaced with `depth_to_rgb`.

**The choice: one map per frame.** Explore mode colours a frame in `show_frame`, with `hot(n)`, `n` being the frame's number of distinct escape depths, and the interior painted black (B1.4). The GUI's movie uses one map for every frame: the global `cmap`, which is whatever `show_frame` last installed. Since the Movie case of `set_app_mode` redraws the view, that is the map of the frame on screen when Movie was chosen, which is not a frame of the movie. I chose to colour each movie frame on its own, exactly as `show_frame` would colour it in explore mode, for three reasons. First, the movie is a sequence of explore-mode frames at shrinking widths, so a frame should look the same in the movie as it would on screen. Second, a single map does not give the movie one colour scale anyway: `depth_to_rgb` stretches every frame over its own escape range, so a fixed map only fixes the number of rows, sized for some frame other than the one being coloured. A true shared scale across frames would need a change to `depth_to_rgb`, which is not this bug. Third, the script has no view frame to borrow a map from, so copying the GUI would mean either computing a frame only to size the map, or picking an arbitrary size. The cost is that the GUI's movie still uses one map, so the two entry points agree only when the view frame and each movie frame have the same number of distinct escape depths. In practice that is nearly always: at the app's 1100 by 600 the view frame had all 50 at every width tried from 5 down to 5e-4, and every frame of the runs below had 50 too, so here the per-frame map is `hot(50)`, the same as one fixed map would be. A smaller frame can have fewer (the 60-by-40 harness frame at width 3 has 38). I filed the GUI side as 🟡 B3.8 rather than change `mandelbrot_gui.m` here, to keep this fix to the file the item names.

**The fix.** Inside the `parfor` loop, the frame is now computed into a loop temporary, `frame`, and coloured with `depth_to_rgb(frame, hot(n_escape_depths))`, where `n_escape_depths = max(numel(unique(frame(~isnan(frame)))), 1)`. That is the same expression `show_frame` uses, including the floor of one row for a frame with no escape. The interior takes `depth_to_rgb`'s default interior colour, black, which is what `show_frame`'s overlay paints. Nothing in the script reads `cmap` any more, so I took it out of the script's `global` statement; otherwise Code Analyzer flags it as unused. `show_frame` declares it itself, so explore mode is unaffected (checked below). Both temporaries are new to the script and computed fresh on each iteration, so they are ordinary `parfor` temporaries, and `frames` stays the only sliced output.

**Header.** The movie sentence of `mandelbrot.m`'s help no longer says the frames use the global `cmap`. It says each frame is coloured on its own, as `show_frame` would draw it in explore mode, through `hot(n)` with the interior black. The paragraph saying the movie fails (B2.8) is gone, apart from its last sentence about the root graphics defaults and `clear variables`, which still hold (B2.21). Under Globals, the `cmap` entry is replaced by a note that `show_frame` also writes it in explore mode and the script does not use it. Every line is 100 characters or fewer, with LF line endings.

**How it was driven.** I copied the root `.m` files from HEAD, without `buildfile.m`, into a scratch folder outside the repo. In the copy only, I set `app_mode = 'movie'` and `n_zooms = 3`. A second copy also set `initial_width = 3` and `center = -0.5`, so that the frames have a large interior to check. A runner function put the copy first on the path, made an empty scratch folder the current folder, so `movie.mp4` landed there, and ran the script through a one-line local function, since the script's `clear variables` would otherwise clear the runner's workspace. That local function returned the script's `frames` array, so the frames handed to `writeVideo` could be checked exactly. The runner then opened the movie with `VideoReader`, recomputed each frame with `generate_frame` at the same width, and deleted the movie. Afterwards it removed the root defaults `DefaultFigureWindowStyle`, `DefaultFigureMenu` and `DefaultFigureMenuBar`, which the script sets. It first recorded this user's own `WindowStyle` default, `'docked'`, set at the root, and put it back. The pool was shut down at the end with `delete(gcp('nocreate'))`. On HEAD's copies, R2024a, verbatim (the hyperlinked stack lines under each warning are left out):

```
HEAD: root WindowStyle default before: docked (set at root: 1)
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Warning: Width 9.80995e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Warning: Width 9.62351e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
[Warning: No video frames were written to this file. The file may be invalid.] 
HEAD: ERROR MATLAB:badsubscript
  Index in position 1 is invalid. Array indices must be positive integers or logical values.
  at depth_to_rgb:46
  at mandelbrot:86
  at run_script:66
  at run_b28:12
HEAD: no movie.mp4
HEAD: run folder now holds 0 entries
HEAD: root WindowStyle default after: docked, MenuBar default after: figure
HEAD interior: root WindowStyle default before: docked (set at root: 1)
[Warning: No video frames were written to this file. The file may be invalid.] 
HEAD interior: ERROR MATLAB:badsubscript
  Index in position 1 is invalid. Array indices must be positive integers or logical values.
  at depth_to_rgb:46
  at mandelbrot:86
  at run_script:66
  at run_b28:12
HEAD interior: no movie.mp4
HEAD interior: run folder now holds 0 entries
HEAD interior: root WindowStyle default after: docked, MenuBar default after: figure
```

Both copies stop on B2.8 alone, as B2.4's log recorded, and write no movie.

**After the fix.** The same runner, extended with the exact check of the written frames (which HEAD never reached), on copies of the fixed file, R2024a, verbatim (stack lines left out as before):

```
new: root WindowStyle default before: docked (set at root: 1)
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Warning: Width 9.80995e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Warning: Width 9.62351e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Elapsed time is 20.702672 seconds.
new: mandelbrot ran without error
new: movie.mp4 60876 bytes, 3 frames of 500x500 at 30 fps
new: frame 1 written: 6572 interior px, 243428 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new: frame 1 read back: mean |decoded - written| 1.94 over escapes, 2.10 overall; brightest channel on interior px: mean 19.78, max 167; on the 40 interior px 4 or more px from an escape: max 8; on escape px: mean 77.8
new: frame 2 written: 6562 interior px, 243438 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new: frame 2 read back: mean |decoded - written| 2.09 over escapes, 2.29 overall; brightest channel on interior px: mean 22.74, max 197; on the 46 interior px 4 or more px from an escape: max 4; on escape px: mean 78.0
new: frame 3 written: 6595 interior px, 243405 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new: frame 3 read back: mean |decoded - written| 2.00 over escapes, 2.17 overall; brightest channel on interior px: mean 19.74, max 185; on the 62 interior px 4 or more px from an escape: max 8; on escape px: mean 78.1
new: run folder now holds 0 entries
new: root WindowStyle default after: docked, MenuBar default after: figure
new interior: root WindowStyle default before: docked (set at root: 1)
Elapsed time is 0.323321 seconds.
new interior: mandelbrot ran without error
new interior: movie.mp4 42108 bytes, 3 frames of 500x500 at 30 fps
new interior: frame 1 written: 43988 interior px, 206012 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new interior: frame 1 read back: mean |decoded - written| 2.02 over escapes, 1.78 overall; brightest channel on interior px: mean 1.39, max 80; on the 35654 interior px 4 or more px from an escape: max 17; on escape px: mean 188.4
new interior: frame 2 written: 45646 interior px, 204354 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new interior: frame 2 read back: mean |decoded - written| 2.28 over escapes, 2.01 overall; brightest channel on interior px: mean 1.65, max 129; on the 37096 interior px 4 or more px from an escape: max 18; on escape px: mean 192.6
new interior: frame 3 written: 47456 interior px, 202544 escape px, 50 distinct escape depths; class uint8, isequal to im2frame(depth_to_rgb(frame, hot(n))) 1; interior px all [0 0 0] 1; escape px that are [0 0 0]: 0; isequal to the hot(50) colouring 1
new interior: frame 3 read back: mean |decoded - written| 2.19 over escapes, 1.91 overall; brightest channel on interior px: mean 1.43, max 79; on the 38794 interior px 4 or more px from an escape: max 17; on escape px: mean 196.2
new interior: run folder now holds 0 entries
new interior: root WindowStyle default after: docked, MenuBar default after: figure
Parallel pool using the 'Processes' profile is shutting down.
  0x0 Pool array with no properties.
```

Both copies now write a 3-frame, 500-by-500 movie at 30 frames per second, the script's own resolution and frame rate. Every frame the script wrote is exactly the frame recomputed directly and coloured with `hot(n)`, every interior pixel is `[0 0 0]`, and no escape pixel is black. The "read back" lines are the movie file decoded again. MPEG-4 is lossy, so they differ from what was written by about 2 levels in 255 on average. Near the set's edge the black interior picks up colour from its neighbours, which is why an interior pixel can decode as bright as 197; at least 4 pixels from any escape, the interior decodes at 18 or below. The escapes decode with a mean brightest channel of 78 and 188 to 196, so they are coloured. The pool was gone at the end, the run folder was empty after each run, and the root `WindowStyle` default was `'docked'` again, as before the runs.

**Explore mode.** Since the `global` statement changed, the same session then launched the repo's own `mandelbrot.m`, in its default explore mode, from the empty scratch folder, and restored the root defaults afterwards. Verbatim:

```
explore: app_mode explore; 2 images; frame 500x500; global cmap isequal to hot(distinct escape depths = 50): 1; WindowButtonDownFcn set: 1
explore: run folder now holds 0 entries
explore: root WindowStyle default after: docked, MenuBar default after: figure
```

The first frame is drawn, with `show_frame`'s interior overlay as the second image, `show_frame` still sets the global `cmap` to `hot(n)` for that frame, and the click callback is installed.

**Call sites, and why the list is exhaustive.** No signature changed: `depth_to_rgb`, `generate_frame` and `show_frame` are called as before, and the script has no callers, only a launch by name. I ran `git grep -n -I -w cmap` and `git grep -n -I "hot("` over every tracked file. After the fix, `cmap` appears in `mandelbrot.m` only in the new header note. Elsewhere it appears in `show_frame` (its writer), `mandelbrot_gui.m` (its startup value and its movie loop, B3.8), `depth_to_rgb` (the argument's own name) and the three test classes that save and restore the globals (`test_explore_click`, `test_explore_mouse_move`, `test_mandelbrot_gui`). No test or harness runs `mandelbrot.m`: `git grep -w mandelbrot` finds it, outside the script itself, only in comments of `explore_mouse_move.m`, `mandelbrot_gui.m`, `test_explore_mouse_move` and `tools/golden_harness.m`, which says it does not call the script. No ancestral or excluded directory remains (O1.1).

**Golden reference and tests.** The harness does not run the script, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives `mandelbrot.m` 6 messages, against 7 on HEAD: the warning about the global `cmap` in a `parfor` loop is gone, and the remaining six are the same `global` and globals-in-`parfor` warnings as before. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 22
         Errors: 0 (Threshold: 0)
       Warnings: 60 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... ........

Test Summary:
    Total Tests: 78
         Passed: 78
         Failed: 0
     Incomplete: 0
       Duration: 12.5213 seconds testing time.
                 
** Finished test
```

That is the same 78 tests as after B2.7, all passing, and one `check` warning fewer, the `cmap` one. No test was added: the script has no callable entry point, and a movie test would open a parallel pool and write `movie.mp4` to the current folder, the same reason `test_mandelbrot_gui` does not press GO!.

**What else this closes.** Nothing else. The movie's other problems are untouched: the waitbar that is never advanced and the unprompted `movie.mp4` (O2.7), the root graphics defaults (B2.21), the binning mismatch between `depth_to_rgb` and `imagesc` (B2.25), and the pixelation without Advanpix (B2.4's fallback). The 0.4 Status line no longer says movie mode in `mandelbrot.m` fails. Section 2's entry-point table now says its movie mode works. The 0.4 heading stays ☑️, since no 🔴 item is open. In the repo, `git status --short --ignored` shows only the edited files and the ignored, 0-byte `movie.mp4` at the root, dated 25 November 22:01, which B2.7's log already noted; I left it alone.

**New findings.** 🟡 B3.8: `mandelbrot_gui`'s movie colours every frame with the map of the view frame on screen when Movie was chosen, not per frame as explore mode and now `mandelbrot.m` do. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.10 — GPU zoom hint</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. In GPU mode, `explore_click` takes `min_depth`, the first iteration cap `generate_frame`'s GPU path tries, as the shallowest escape in the global `depth_map` over a window the size of the zoom rectangle around the click. Three things could go wrong there. First, only `explore_click` itself wrote `depth_map`, after its own frame, so the first frame of a session, drawn at launch, was never stored, and nor were the redraws in `set_app_mode` and `set_color_mode`. A fresh session's first GPU click therefore indexed an empty array; and since globals outlive a relaunch, a later session's first click read the previous session's last frame instead. Second, after a colour switch the stored map was still the last click's frame, in the other colour mode, so the `log_colour` test undid a log the map did not have, or skipped one it had. Third, the window, `round(pixel_coords -/+ zoom_rect_frac * resolution / 2)`, was not clamped, so any click within half a zoom rectangle of an edge indexed outside the frame. The second costs only speed, since B1.2 made `min_depth` a hint that never changes the map; the first and third error before anything changes on screen. Reproduced on HEAD through the real GUI (runner below), verbatim for the first click of a fresh session: `ERROR MATLAB:badsubscript: Index in position 1 exceeds array bounds. (at explore_click:42)`.

**The design: `show_frame` stores what it draws, and the hint is defensive.** Every draw in the repo goes through `show_frame`: the GUI's launch draw, both `set_app_mode` redraws, `set_color_mode`'s redraw, `explore_click`'s own redraw and `mandelbrot.m`'s first frame. So the one place that can guarantee the stored map is the frame on screen is `show_frame`, and it now does `depth_map = frame;` before drawing. That fixes the empty and stale cases at their source: every launch draws, and so overwrites whatever an earlier session left. It also fixes the colour-mode case by construction: `depth_map` is always the frame on screen, computed with the `log_colour` in force when it was drawn, and `log_colour` only changes in `set_color_mode`, which redraws, or at the top of the two entry points, before their first draw. So the `log_colour` test in `explore_click` is now always about the map it reads. The alternative, storing the frame at each of the six call sites, was rejected: it is six edits instead of one, and the next draw path anyone adds would reopen the bug. A separate global recording the map's colour mode was also weighed and left out, since the invariant above makes it redundant and it would be one more global for O2.2 to remove. On top of that, `explore_click` is now defensive, because the hint is only a speed hint and should never be able to stop a click. It uses the map only if it is `resolution` in size (`isequal(size(depth_map), flip(resolution))`); otherwise `min_depth` stays empty, which `generate_frame` takes as omitted (B1.4). That covers an empty map, and one of another size, as after the resolution menu changes `resolution` without a redraw (B2.14). And the window is clamped to the frame, `max(..., 1)` at the top left and `min(..., resolution)` at the bottom right, so a click near an edge reads the part of the window that lies inside the frame. If a click were ever more than half a window off the frame, the clamped window would be empty and so would the hint, which again means omitted; that cannot happen with the GUI's axes filling the figure, where an edge click lands at most half a pixel off. The CPU path is untouched: there `min_depth` stays empty, as since B2.2, and the CPU frame is exactly what it was.

**The fix.** `show_frame.m`: `depth_map` joins its `global` statement, and `depth_map = frame;  % the frame on screen, which explore_click reads` is its first statement. `explore_click.m`: the `if` that guards the hint is now `strcmp(computation_mode, 'gpu') && isequal(size(depth_map), flip(resolution))`, under a one-line comment; `top_left` and `bottom_right` are wrapped in `max(..., 1)` and `min(..., resolution)`, under a one-line comment; and the last two statements, `depth_map = generate_frame(...); show_frame(depth_map);`, are now one, `show_frame(generate_frame(...))`, the form every other draw uses, since `show_frame` now does the store. `depth_map` still holds the new frame afterwards, so nothing that reads it changes.

**Headers.** `show_frame`'s help gains a paragraph saying it stores `frame` in `depth_map` in either mode, so that `depth_map` is always the frame on screen, in the colour mode it was drawn in, and its `Globals` list gains `depth_map  written: frame`. In `explore_click`'s help, the sentence on the GPU hint now says that `depth_map` is the frame on screen, stored by `show_frame` at every draw, that the window is cut to the frame where it would cross an edge, that `depth_map` is in the current colour mode since `set_color_mode` redraws, and that a `depth_map` not `resolution` in size gives no guess; its `Globals` entry for `depth_map` now says it is read in GPU mode only and that `show_frame` writes the new frame. `mandelbrot.m`'s note on the globals `show_frame` writes now names `depth_map` as well as `cmap`. Every line of the edited files is 100 characters or fewer, with LF line endings.

**Call sites, and why the list is exhaustive.** No signature changed: `show_frame(frame)` and `explore_click()` take what they took. I ran `git grep -n -I` over every tracked file except this plan for `depth_map`, `show_frame` and `explore_click`. `show_frame` is called in `mandelbrot_gui.m` (4: the launch draw, the two `set_app_mode` cases, `set_color_mode`), `mandelbrot.m` (1, the explore draw), `explore_click.m` (1) and three test classes; those are all the draws there are. `depth_map` as a global is declared in `explore_click.m`, now `show_frame.m`, and the three test classes that call `show_frame`: `test_explore_click`, `test_explore_mouse_move` and `test_mandelbrot_gui` all save `depth_map` at setup and restore it at teardown already, so the new write in `show_frame` leaks out of none of them. Everywhere else `depth_map` is a local of the same name (`generate_frame`, `depth_to_rgb`, their tests). `tools/golden_harness.m` calls none of these. No ancestral or excluded directory remains (O1.1). The README names none of them.

**The test.** `tests/test_explore_click.m` lost its workaround: `gpu_click_zooms_and_recentres` no longer stores the first frame itself. It now checks, through a new local helper `verify_frame_stored`, that `depth_map` equals a direct `generate_frame` call for the current view after the first draw of a fresh session, then clicks twice. Four GPU test methods are new, 11 tests once the edge parameter is expanded. `gpu_first_click_after_an_earlier_session` starts with `depth_map` holding a same-size frame of another view, in the other colour mode, as an earlier session would leave it; `start_explorer` takes it as a new optional third argument, which defaults to empty, a fresh session. The test checks that the first draw replaced it, then clicks. `gpu_click_with_a_map_of_another_size` sets `depth_map` to a 30-by-20 frame after the first draw, clicks, then sets it to empty and clicks again. `gpu_click_at_an_edge` is parameterized over the four corners and four edge midpoints of the figure and makes a normal and an alt click at each. `gpu_click_after_a_colour_switch` does what `set_color_mode` does, setting `log_colour` and redrawing through `show_frame`, checks that `depth_map` is the redrawn frame in the new mode, and clicks; it does this for false, then true. Every click goes through `check_click`, which, as before, checks the new width, that the centre is `complex_at_pixel` of the axes point, and that `depth_map` and the one 2-D image drawn equal a direct `generate_frame` call. Its assertion that a click stays more than three pixels from the edge, there only because of B2.10, is now an assertion that the click is within a pixel of the frame: figure points are whole figure pixels, so a click on the very edge comes back as axes point 0 or `resolution + 1`, half a pixel off the frame, which the first edge run showed by failing the tighter half-pixel bound I tried first. The class now has 16 tests in 197 lines, against 5 in 136. Its header says what the GPU tests check.

**The test, against HEAD.** With HEAD's `explore_click.m` and `show_frame.m` swapped in from scratch copies, and the fixed files copied back afterwards and confirmed byte-identical with `cmp`, every GPU test failed and every CPU test passed, verbatim from a scratch runner that prints each test's first diagnostic:

```
cpu_click_zooms_and_recentres(click=normal)                    passed=1
cpu_click_zooms_and_recentres(click=alt)                       passed=1
cpu_click_zooms_and_recentres(click=extend)                    passed=1
cpu_clicks_in_a_row                                            passed=1
gpu_click_zooms_and_recentres                                  passed=0  VerificationFailed: depth_map after the first draw
gpu_first_click_after_an_earlier_session                       passed=0  VerificationFailed: depth_map after the first draw
gpu_click_with_a_map_of_another_size                           passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=top_left)                            passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=top)                                 passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=top_right)                           passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=left)                                passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=right)                               passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=bottom_left)                         passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=bottom)                              passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=bottom_right)                        passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_after_a_colour_switch                                passed=0  VerificationFailed: depth_map after switching log_colour to 0
```

Several of those edge failures are really the empty map, so to show that each half of the fix is needed on its own, I also ran the class with the fixed `show_frame.m` and HEAD's `explore_click.m`. The storing tests then pass, and the size and edge tests fail on the window alone, verbatim, with the passing lines cut:

```
gpu_click_with_a_map_of_another_size                           passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds.
gpu_click_at_an_edge(edge=top_left)                            passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=top)                                 passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=top_right)                           passed=0  MATLAB:badsubscript: Index in position 1 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=left)                                passed=0  MATLAB:badsubscript: Index in position 2 is invalid. Array indices must be positive integers or logical values.
gpu_click_at_an_edge(edge=right)                               passed=0  MATLAB:badsubscript: Index in position 2 exceeds array bounds. Index must not exceed 60.
gpu_click_at_an_edge(edge=bottom_left)                         passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds. Index must not exceed 40.
gpu_click_at_an_edge(edge=bottom)                              passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds. Index must not exceed 40.
gpu_click_at_an_edge(edge=bottom_right)                        passed=0  MATLAB:badsubscript: Index in position 1 exceeds array bounds. Index must not exceed 40.
```

With the fix, all 16 pass.

**Evidence, the real GUI in GPU mode.** A scratch runner outside the repo `cd`s to the repo root, clears the globals, sets the root default `WindowStyle` to `'normal'` and restores it with `onCleanup` (B2.12), and launches `mandelbrot_gui`, finding the app's figure as the one with a `WindowButtonDownFcn` and hiding it. It checks that `depth_map` is the current frame, then sets `computation_mode` to `'gpu'`, since the checkbox has no callback (B2.13). It clicks, in normalized figure units, at the centre, the four corners and the four edge midpoints, alternating normal and alt clicks after the first; then it selects smooth and bright through the `Colours` group's callback, as B2.6's runner did, clicking after each. Then it closes the figures and launches again without clearing the globals, so that the second launch starts with the first one's last frame in `depth_map`, and clicks once. After each click it checks the width ratio, that the centre is `complex_at_pixel` of the axes point, that the 2-D image drawn is `isequaln` to a direct `generate_frame` call, and that `depth_map` is that image. To show that the hint is really computed, not just always omitted, a conditional breakpoint on `generate_frame`'s first statement prints `min_depth` for every 7-argument call and never stops. After the fix, R2024a, verbatim:

```
fix: launch 1, depth_map before launch [0  0]
fix: after launch, depth_map [600  1100], == current frame (log_colour 1): 1
fix: normal click at figure [0.5 0.5], axes [551 300], log_colour 1
    hint min_depth = 6
    width 5 -> 0.5 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: normal click at figure [0 1], axes [1 1.13687e-13], log_colour 1
    hint min_depth = 7
    width 0.5 -> 0.05 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: alt click at figure [1 1], axes [1101 1.13687e-13], log_colour 1
    hint min_depth = 7
    width 0.05 -> 0.5 (ratio 10), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: normal click at figure [0 0], axes [1 600], log_colour 1
    hint min_depth = 6
    width 0.5 -> 0.05 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: alt click at figure [1 0], axes [1101 600], log_colour 1
    hint min_depth = 7
    width 0.05 -> 0.5 (ratio 10), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: normal click at figure [0.5 1], axes [551 1.13687e-13], log_colour 1
    hint min_depth = 5
    width 0.5 -> 0.05 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: alt click at figure [0.5 0], axes [551 600], log_colour 1
    hint min_depth = 10
    width 0.05 -> 0.5 (ratio 10), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: normal click at figure [0 0.5], axes [1 300], log_colour 1
    hint min_depth = 3
    width 0.5 -> 0.05 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: alt click at figure [1 0.5], axes [1101 300], log_colour 1
    hint min_depth = 3
    width 0.05 -> 0.5 (ratio 10), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: after selecting smooth, depth_map [600  1100], == current frame (log_colour 0): 1
fix: normal click at figure [0.64 0.75], axes [705 150], log_colour 0
    hint min_depth = 3
    width 0.5 -> 0.05 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: after selecting bright, depth_map [600  1100], == current frame (log_colour 1): 1
fix: normal click at figure [0.64 0.75], axes [705 150], log_colour 1
    hint min_depth = 3
    width 0.05 -> 0.005 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: launch 2, depth_map before launch [600  1100]
fix: after launch, depth_map [600  1100], == current frame (log_colour 1): 1
fix: normal click at figure [0.27 0.33], axes [298 402], log_colour 1
    hint min_depth = 0
    width 5 -> 0.5 (ratio 0.1), centre == complex_at_pixel: 1, drawn == direct generate_frame: 1, depth_map == drawn: 1
fix: root DefaultFigureWindowStyle now docked
```

The right-hand edge clicks land at axes x = 1101 and the top ones at y of about 0, half a pixel off the 1100-by-600 frame, which is why the clamp matters even for a click on the frame itself. The same runner on HEAD's two files failed every click: most with `ERROR MATLAB:badsubscript: Index in position 1 exceeds array bounds. (at explore_click:42)`, the top-edge ones with `Index in position 1 is invalid. Array indices must be positive integers or logical values.` It reported `depth_map [0  0]` after both launches and both colour switches. The second HEAD launch starts empty only because no HEAD click ever succeeded; in B2.2's runs, a CPU click had left its frame for a later GPU launch to read. The last line shows the root default back at this user's `'docked'`.

**Evidence, `mandelbrot.m` in GPU mode.** The script draws through `show_frame` too, so I ran it headlessly. The root `WindowStyle` and `Menu` defaults were saved in `groot`'s appdata first, since the script changes both (B2.21). The script then ran as it is, and a scratch function set `computation_mode` to `'gpu'`, clicked at the centre and at three other points, two of them corners, closed the figures and restored the defaults. Verbatim:

```
root defaults before: docked, figure
mandelbrot.m: 1 app figure; depth_map [500  500] after launch, == first frame: 1
mandelbrot.m: click at axes [251 250]: width ratio 0.2, centre ok 1, drawn == generate_frame 1, depth_map == drawn 1
mandelbrot.m: click at axes [1 0]: width ratio 0.2, centre ok 1, drawn == generate_frame 1, depth_map == drawn 1
mandelbrot.m: click at axes [501 500]: width ratio 0.2, centre ok 1, drawn == generate_frame 1, depth_map == drawn 1
mandelbrot.m: click at axes [126 125]: width ratio 0.2, centre ok 1, drawn == generate_frame 1, depth_map == drawn 1
mandelbrot.m: root defaults restored: docked, figure
```

**Golden reference and tests.** The harness does not call `show_frame` or `explore_click`, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives `show_frame.m` and `explore_click.m` one message each, as before, on their `global` statements. `buildtool` from the repo root, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 22
         Errors: 0 (Threshold: 0)
       Warnings: 62 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .........

Test Summary:
    Total Tests: 89
         Passed: 89
         Failed: 0
     Incomplete: 0
       Duration: 13.1537 seconds testing time.

** Finished test
```

That is B2.8's 78 tests plus 11 (16 in `test_explore_click`, against 5), all passing. `check` has two more warnings, both "Global variables are inefficient" in the test class, which has three new `global` statements and lost one.

**What else this closes.** Nothing else. Click-to-zoom now works on the GPU from both entry points, from the first click, at the edges, after a colour switch and after a relaunch; section 2's entry-point table and the 0.4 Status line say so. GPU mode is still reachable only by setting `computation_mode` by hand, since the checkbox has no callback (B2.13). After the resolution menu, the hint is omitted rather than read, which costs one click's speed; the menu's own faults are B2.14. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. In log mode the hint is `exp(log(d + 1)) - 1`, which can come back a rounding error below the integer `d`, and `generate_frame` floors it, so the first cap tried can be one step lower than in linear mode; that changes neither the map nor, measurably, the speed, so it is not worth an item. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.11 — readout precision</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located this by name, not by line. The mouse-move readout is `show_readout` in `explore_mouse_move.m`, B2.5's helper, which ended with `set(box, 'String', value)`. The Explore case of `mandelbrot_gui`'s `set_app_mode` had `show_x_center.String = real(location)`. Both assign a number to a uicontrol's `String`, which MATLAB writes with about 6 significant digits. That is too many at width 5 and far too few at deep zoom. In the GUI, HEAD showed `"-1.98879"` at width 5, where the pixel spacing is 0.0045. At width 1e-9 it showed `"-0.840019"` and `"0.224305"` wherever the pointer was, 2.7e5 and 6.4e4 pixels from `location` (the run is below). To find every other place a coordinate is shown, I ran `git grep -n -I` over the tracked files for `sprintf`, `num2str`, `disp(`, `fprintf`, `'String'`, `.String`, `title(`, `xlabel` and `mat2str`. The other hits are B2.7's movie-centre boxes, `set(show_x_center, 'String', sprintf('%.17g', x_center))` and the same for `y_center`, and `read_center_part`, which resets a refused box with `'%.17g'` and prints that value in its warning. `mandelbrot.m` shows no coordinate. The `%g` in `use_multiprecision`'s warning prints a width, not a coordinate, so I left it.

**The choice.** I chose a digit count from the pixel spacing over `'%.17g'` everywhere. At width 5, `'%.17g'` would show 17 digits, of which 14 lie below one pixel and mean nothing about where the pointer is, in up to 20 characters. The new `format_coordinate(value, spacing)` writes `value` in fixed point with `decimals = floor(-log10(step)) + 1`, or none for a step of 1 or more. That is the fewest decimals whose last digit steps by less than the spacing. So neighbouring pixels always show different numbers, the text is within half a pixel of `value`, and the last digit steps by more than a tenth of a pixel, so no digit is shown that the zoom cannot resolve. I chose fixed point over a count of significant digits because the pixel spacing is an absolute distance. It also keeps a part near 0 from turning into exponent notation, as `%g` would. For a double, the step is never taken finer than `eps(value)`, the gap between doubles next to it. So below the pixelation width of 1e-11 without Advanpix, the text stops at 16 decimals, at most 17 significant digits, which is all a double holds. A result that rounds to zero is written as `0.00`, not `-0.00`, since `sprintf` gives `-0` a minus sign. Called without a spacing, or with one that is not a positive finite number, it returns `'%.17g'`, which reads back with `str2double` as the same double. The movie-centre boxes need that, since the user edits the value and GO! reads it. That is exactly what B2.7 wrote, so their output is unchanged.

**One helper, everywhere.** `format_coordinate.m` is a new root file, 63 lines, with a header in the exemplar's shape. `which('format_coordinate', '-all')` was empty before I created it. `explore_mouse_move` computes the pixel spacing across, `width / (resolution(1) - 1)`, and down, `height / (resolution(2) - 1)`. That is `frame_grid`'s spacing, the one B1.3 made `complex_at_pixel` invert. A frame one pixel wide or tall takes its whole width or height instead. The function now reads the globals `width` and `resolution`, so they are added to its `global` statement and to its header's Globals list. `show_readout(box, value, spacing)` takes the spacing and writes `format_coordinate(value, spacing)`. In `mandelbrot_gui`, the Explore case now writes `format_coordinate(real(location), width / max(resolution(1) - 1, 1))`. The Movie case's two boxes and `read_center_part`'s reset call `format_coordinate(value)`. Its warning now prints that text with `%s` in place of `%.17g`, which gives the same characters. The Explore case's write comes before that case sets `width = initial_width` and redraws. `show_frame` then calls `explore_mouse_move` itself, which rewrites both boxes at once, so that write is only seen if the redraw fails. I kept the line, as the fix was only to route it through the helper, and filed nothing for it. Headers updated: `explore_mouse_move` says how its parts are written, the helper's header and the `read_center_part` header say what `'%.17g'` is for, and `FORMAT_COORDINATE` is in the See also of both callers.

**Advanpix `mp` values.** I could not run this, since Advanpix is not installed, so I reasoned it through. With `mp` installed, `complex_at_pixel` returns an `mp` number below a width of 1e-11, so `real(location)` and `imag(location)` reach the helper as `mp`. B3.1 can also leave the global `center` as `mp`, and so the movie centre too. The helper never hands an `mp` to `sprintf`, `round` or `eps`. It branches on `isa(value, 'double')`. An `mp` object is not a `double`, while B2.4's stand-in, a subclass of `double`, would take the double path. It takes `double()` of the spacing, and of `abs(value)` for the digit count. It writes an `mp` with `num2str(value, significant)`, which the `mp` class overloads to print a given number of digits. That overload is the one assumption, and if it did not hold, the readout would error on every mouse move below 1e-11. For `mp` the precision follows the spacing alone, since `eps` of a double does not apply. Working that through showed that below a width of about 1e-31 the readout asks for one or two more digits than `generate_frame` gives `mp`. The fault there is the frame's precision, not the readout's, so it is filed as 🟡 B3.9.

**Box width.** The boxes are `[288 10 70 15]` and `[400 10 70 15]`, in the default 8-point font. I read each string's `Extent` in the GUI. At width 5 they need 31 to 35 pixels and fit. At width 1e-9 they have 16 characters and need 95 and 91 pixels. At the 17-digit cap they need about 120 (`"-0.84001875175259204"` measures 119). So at deep zoom the strings do not fit, and I could not see headlessly whether the text is then clipped or wrapped. I did not widen the boxes here. Making room means re-laying out the bottom row: the `+  i` label at 367 to 397, the imaginary box ending at 470, the invisible colour buttons at 480 (B2.13) and the resolution menu at 560. That is a layout decision, and it is tied to B2.13's. It is filed as 🟠 B2.26.

**Call sites, and why the list is exhaustive.** `explore_mouse_move()` keeps its signature. `show_readout` is local to its file, and `git grep -n -I show_readout` finds only its two calls and its definition there. `format_coordinate` is called only from `explore_mouse_move.m`, `mandelbrot_gui.m` (five calls) and the new test. `explore_mouse_move` now reads `width` and `resolution`, so I checked what sets them. `git grep` for `show_frame(` shows that it runs only after a `show_frame` call, from `show_frame.m`, both directly and as the installed callback. Every `show_frame` call is in `explore_click.m`, `mandelbrot.m`, `mandelbrot_gui.m`, `tests/test_explore_click.m` or `tests/test_explore_mouse_move.m`. A `git grep` for assignments to the two globals shows that each of those drivers sets both before its first draw, which `pixel_to_complex` already needed. `tests/test_mandelbrot_gui.m` launches `mandelbrot_gui` itself. No ancestral or excluded directory remains (O1.1). The README names none of these identifiers.

**Evidence, the GUI.** A scratch runner outside the repo `cd`s to a code directory and sets the root default `WindowStyle` to `'normal'` for the run. It launches `mandelbrot_gui`, hides its figure, and drives three moves at width 5 through the installed `WindowButtonMotionFcn`. It then sets `width = 1e-9` and redraws with `show_frame(generate_frame(...))`, as a click would, and drives the same three moves. Last it switches to Movie and back to Explore through the button group's callback, closes every figure, and puts back the root default. Each move prints both boxes, `location`, how many pixel spacings each box is from its part, and each string's `Extent` width. I ran it on a scratch copy of HEAD's `.m` files, then on the repo. Each run also printed a Java `NullPointerException` stack trace from `UIComponentManager.doReplaceUIcontrol` while its figures were being deleted. It was identical in both runs, appears to come from the peer update that the boxes' `Style` change queues, and is left out below. MATLAB R2024a, verbatim otherwise:

```
root style before: docked
HEAD: box Position [288 10 70 15] and [400 10 70 15], font 8 points
HEAD width 5, axes [298.0 402.0]: boxes "-1.98879" "0.235688"; location -1.9887903623076402+0.23568754905320058i; |shown - part| / spacing = 7.96e-05, 9.9e-05; text widths 47, 49 px
HEAD width 5, axes [705.0 150.0]: boxes "-0.137107" "-1.6174"; location -0.13710701380900492-1.6174009317481346i; |shown - part| / spacing = 3.04e-06, 0.000205; text widths 53, 41 px
HEAD width 5, axes [551.0 300.0]: boxes "-0.837744" "-0.916232"; location -0.83774395648416411-0.91623231739087274i; |shown - part| / spacing = 9.56e-06, 6.97e-05; text widths 53, 53 px
HEAD: redrew at width 1e-9 in 0.9 s
HEAD width 1e-09, axes [298.0 402.0]: boxes "-0.840019" "0.224305"; location -0.84001875198234432+0.22430494167954751i; |shown - part| / spacing = 2.73e+05, 6.4e+04; text widths 53, 49 px
HEAD width 1e-09, axes [705.0 150.0]: boxes "-0.840019" "0.224305"; location -0.84001875161200767+0.22430494130892983i; |shown - part| / spacing = 2.73e+05, 6.45e+04; text widths 53, 49 px
HEAD width 1e-09, axes [551.0 300.0]: boxes "-0.840019" "0.224305"; location -0.84001875175213503+0.22430494144916355i; |shown - part| / spacing = 2.73e+05, 6.43e+04; text widths 53, 49 px
HEAD: Movie: boxes "-0.84001875175259" "0.224304941677271"; center -0.84001875175259+0.224304941677271i
HEAD: back to Explore (width 5): boxes "-0.837744" "-0.916232"
HEAD: root DefaultFigureWindowStyle after: docked
new: box Position [288 10 70 15] and [400 10 70 15], font 8 points
new width 5, axes [298.0 402.0]: boxes "-1.989" "0.236"; location -1.9887903623076402+0.23568754905320058i; |shown - part| / spacing = 0.0461, 0.0686; text widths 35, 31 px
new width 5, axes [705.0 150.0]: boxes "-0.137" "-1.617"; location -0.13710701380900492-1.6174009317481346i; |shown - part| / spacing = 0.0235, 0.0881; text widths 35, 35 px
new width 5, axes [551.0 300.0]: boxes "-0.838" "-0.916"; location -0.83774395648416411-0.91623231739087274i; |shown - part| / spacing = 0.0563, 0.051; text widths 35, 35 px
new: redrew at width 1e-9 in 0.8 s
new width 1e-09, axes [298.0 402.0]: boxes "-0.8400187519823" "0.2243049416795"; location -0.84001875198234432+0.22430494167954751i; |shown - part| / spacing = 0.0487, 0.0522; text widths 95, 91 px
new width 1e-09, axes [705.0 150.0]: boxes "-0.8400187516120" "0.2243049413089"; location -0.84001875161200767+0.22430494130892983i; |shown - part| / spacing = 0.00842, 0.0328; text widths 95, 91 px
new width 1e-09, axes [551.0 300.0]: boxes "-0.8400187517521" "0.2243049414492"; location -0.84001875175213503+0.22430494144916355i; |shown - part| / spacing = 0.0386, 0.04; text widths 95, 91 px
new: Movie: boxes "-0.84001875175259" "0.224304941677271"; center -0.84001875175259+0.224304941677271i
new: back to Explore (width 5): boxes "-0.838" "-0.916"
new: root DefaultFigureWindowStyle after: docked
24.1.0.2537033 (R2024a)
```

At width 5, with 1100 by 600 pixels, the spacing is 0.0045 both across and down, so the boxes show 3 decimals. At width 1e-9 they show 13, and every box is within 0.09 of a pixel of its part of `location`, where HEAD's were 6.4e4 to 2.7e5 pixels off. The Movie boxes are character for character the same as HEAD's, and the Explore case is overwritten by the redraw, as described above. The imaginary readouts are B2.22's wrong values in both runs, as expected: the fix writes `imag(location)` precisely, but it is still taken from the wrong element. The last line of each run shows the root default back at this user's own `'docked'`.

**The tests.** I extended `tests/test_explore_mouse_move.m`, now 142 lines. A second test parameter, `frame`, runs each of the three `readout` cases at `shallow`, the old frame (centre `-0.5 + 0.1i`, width 3), and at `deep`, the GUI's centre at width 1e-9, so there are six cases. With live boxes, a new local function `verify_readout` checks each box. It must read back with `str2double` to within half a pixel spacing of its part of `location`, with the spacing across or down as `frame_grid` defines it. Its last decimal must step by less than one spacing, and by at least a tenth of one. The check that the old relative `1e-5` made is gone, since it allowed the deep-zoom strings. I also added `tests/test_format_coordinate.m`, 72 lines and five tests: hand-worked strings for eight value and spacing pairs, including both sides of a power of ten and a spacing above 1; 21 neighbouring pixels distinct and within half a spacing, at six spacings; the cap at 17 significant digits; no minus sign on a zero; and `'%.17g'` without a spacing, or with a spacing of 0, -1, `Inf` or `NaN`. The `mp` path has no test. `TEST_FORMAT_COORDINATE` is added to `mandelbrot_test_case`'s See also. I ran the extended `test_explore_mouse_move` in the HEAD scratch copy. The four `none` and `deleted` cases pass and both `live` cases fail. At `shallow` the cause is too many digits: `"-1.28814"` steps by 1e-5, below a tenth of the 0.051 spacing. At `deep` it is too few: `"-0.840019"` against `-0.840018752015302`, which is off by 2.5e-7 at a spacing of 1.7e-11. With the fix all six pass.

**Golden reference and tests.** The harness calls neither callback nor the helper, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` before → after: `explore_mouse_move.m` 1 → 1 (its `global`), `mandelbrot_gui.m` 35 → 35, `tests/test_explore_mouse_move.m` 3 → 3, `tests/mandelbrot_test_case.m` 0 → 0. The new `format_coordinate.m` and `tests/test_format_coordinate.m` have 0. Every line of the touched and new files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 24
         Errors: 0 (Threshold: 0)
       Warnings: 62 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... .......

Test Summary:
    Total Tests: 97
         Passed: 97
         Failed: 0
     Incomplete: 0
       Duration: 14.1322 seconds testing time.
                 
** Finished test
```

That is B2.10's 89 tests plus eight: five in `test_format_coordinate` and three new `deep` cases of `test_explore_mouse_move`, all passing. `check` has two more files and no more warnings.

**What else this closes.** Nothing else. B2.22 stays open: the imaginary readout is now written precisely, but it is still the wrong number. Section 2's entry-point table now says that the readout resolves the pixel at any zoom but overflows its boxes at deep zoom. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟠 B2.26: at deep zoom the readout strings no longer fit the 70-pixel boxes, as measured above. 🟡 B3.9, found by reading: `generate_frame` sets `mp.Digits(34)` above a width of 1e-33 and `ceil(abs(log10(width))) + 3` below it. Telling neighbouring pixels apart at 1100 columns needs about `-log10(width) + 3` digits, and more again for the iteration's own rounding. So from about 1e-31 down, the frame is computed one or two digits short of its pixels. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.12 — GUI startup side effects</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located both parts by name, not by line. In `mandelbrot_gui`, the parameter block set `cmap = colormap(hot(depth_levels))` before the app's `figure` call. `colormap` with an argument sets the colormap of the current figure, and with no figure open it creates one, so every launch left a second, empty figure. The `figure` call that follows sets `'Position', [0, 0, resolution(1), resolution(2)]` but not `WindowStyle`. So under a root default of `'docked'`, this user's own setting, MATLAB refused the position (`Cannot set Position while WindowStyle is 'docked'`), the figure docked at its default size, and `movegui` then warned that it could not set `OuterPosition` either. The header described the stray figure as current behaviour. `tests/test_mandelbrot_gui.m` and every GUI runner since B2.6 worked around the second part by setting the root default `WindowStyle` to `'normal'` for the launch.

**The fix.** `cmap = hot(depth_levels)`, the same n-by-3 matrix that `colormap` returned, now built without touching any figure. The app's `figure` call now passes `'WindowStyle', 'normal'` before `'Position'`, under a one-line comment saying why the order matters. The setting is on the app's own figure. The root defaults are left alone, so other figures in the session keep this user's `'docked'` style. The order does matter: in a scratch session with the root default `'docked'`, `figure('Visible', 'off', 'Position', [0 0 1100 600], 'WindowStyle', 'normal')` still warned and came out at `[680 458 560 420]`, while the same call with `WindowStyle` first came out at `[0 0 1100 600]` with no warning. In the header, the sentence about the stray figure is replaced by one saying that the window style is set on the figure itself, so that it keeps its size under a docked default, and that the root defaults are left alone.

**Did anything rely on the stray figure?** No. The value of `cmap` is unchanged, and `show_frame` replaces it on the first draw anyway (B2.8's log). The first statement after the `figure` call is `set(gca, 'position', [0, 0, 1, 1])`. `figure` makes the new figure current, so that `gca` was already the app's axes, and still is: the run below shows the app's figure holding both images, and no other figure. Nothing between the `colormap` call and the `figure` call uses a figure or axes. `git grep -n -I` over the tracked files for `colormap(`, `gcf` and `gca` finds no other code that runs before the app's figure exists: `colormap(` is now called only in `show_frame.m`, which draws into its caller's figure; the other `gca` and `gcf` calls are in the explore callbacks, in `show_frame`, after `mandelbrot.m`'s own `figure` call, or after a test's own figure. No ancestral or excluded directory remains (O1.1), and the README names none of this.

**T7.** The commented-out `% set(0,'DefaultFigureWindowStyle','normal');` line and its two prose headings stay exactly as they are. Its Stage 1 verdict is *alternative*, and O2.8 converts it into a prose note beside this fix, for which the new comment above the `figure` call is the natural place. That is a conversion, not a trivial delete, so I left it to O2.8.

**Evidence.** A scratch runner outside the repo clears the globals, `cd`s to a code directory, and reports the root default `WindowStyle`. It launches `mandelbrot_gui` and lists every new figure, with its name, window style, pixel position, whether it has a `WindowButtonDownFcn`, and its image count. For the figure with images it checks the 2-D `CData` against a direct `generate_frame` call on the GUI's globals and against `depth_map`. Then it deletes the new figures and reports the root default again. The position is read after `movegui(fig, 'center')`, so its first two numbers are the centred origin and its last two the size. I ran it once on a scratch copy of HEAD's root `.m` files and once on the repo, with this user's root default left at `'docked'`. MATLAB R2024a, verbatim apart from the stack lines under each warning:

```
HEAD: root DefaultFigureWindowStyle before: docked
HEAD: figures before launch: 0
[Warning: Cannot set Position while WindowStyle is 'docked']
[Warning: Cannot set OuterPosition while WindowStyle is 'docked']
HEAD: last warning: [MATLAB:Figure:SetOuterPosition] Cannot set OuterPosition while WindowStyle is 'docked'
HEAD: new figures: 2
HEAD:   figure 1: Name "Preliminary Mandelbrot App", WindowStyle docked, Position (pixels) [680  458  560  420], has WindowButtonDownFcn 1, images 2
HEAD:   first frame: size [600  1100], equals generate_frame 1, equals depth_map 1
HEAD:   figure 2: Name "", WindowStyle docked, Position (pixels) [1     1  1184   548], has WindowButtonDownFcn 0, images 0
HEAD: root DefaultFigureWindowStyle after: docked
fix: root DefaultFigureWindowStyle before: docked
fix: figures before launch: 0
fix: new figures: 1
fix:   figure 1: Name "Preliminary Mandelbrot App", WindowStyle normal, Position (pixels) [411   228  1100   600], has WindowButtonDownFcn 1, images 2
fix:   first frame: size [600  1100], equals generate_frame 1, equals depth_map 1
fix: root DefaultFigureWindowStyle after: docked
```

On HEAD the launch opened two figures, both docked, and the app's came out at the default 560 by 420. With the fix it opens one figure, undocked and 1100 by 600 pixels as `resolution` asks, centred by `movegui` with no warning, and the first frame is drawn and equals `generate_frame`. The two images are the frame and the zoom rectangle's, as before. The root default is `'docked'` before and after.

**The test.** In `tests/test_mandelbrot_gui.m`, `start_gui` no longer saves, sets and restores the root default `WindowStyle`. The GUI does not change it, so there is nothing to restore. The globals are still saved and restored, and every new figure is still closed at teardown. `start_gui` now asserts that the launch opened exactly one figure, and verifies that the app's figure has `WindowStyle` `'normal'` and a pixel size, from `getpixelposition`, equal to `resolution`. Its header no longer mentions the root default or the stray figure, and says what the launch must do instead. With this user's root default left at `'docked'`, R2024a, verbatim:

```
root DefaultFigureWindowStyle: docked
Running test_mandelbrot_gui
..
Done test_mandelbrot_gui
__________

                                       Name                                        Passed    Failed    Incomplete    Duration      Details   
    ___________________________________________________________________________    ______    ______    __________    ________    ____________

    {'test_mandelbrot_gui/colour_buttons_set_log_colour_and_redraw'           }    true      false       false         5.361     {1x1 struct}
    {'test_mandelbrot_gui/movie_centre_defaults_to_view_and_refuses_bad_input'}    true      false       false        2.2065     {1x1 struct}

root DefaultFigureWindowStyle after: docked
```

I also ran it with HEAD's `mandelbrot_gui.m` swapped in, from a scratch copy, and copied the fixed file back afterwards. Both tests failed at the new assertion, `the launch opened one figure (B2.12)`, with `Actual Size: 2 1`: the GUI's figure and `Figure (1)`, the stray one. Both docking warnings were printed.

**Golden reference and tests.** The harness calls neither the GUI nor anything it changed, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` on `mandelbrot_gui.m` gives 35 messages before and after, and the `check` task's total is unchanged at 62. Every line of both touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 24
         Errors: 0 (Threshold: 0)
       Warnings: 62 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... .......

Test Summary:
    Total Tests: 97
         Passed: 97
         Failed: 0
     Incomplete: 0
       Duration: 13.7862 seconds testing time.
                 
** Finished test
```

**What else this closes.** Nothing else. B2.21 stays open: `mandelbrot.m` still sets the root defaults `DefaultFigureWindowStyle` and `DefaultFigureMenu`, and its runners still restore them. Section 2's entry-point table now says the GUI launches in one undocked figure of its own size. The 0.4 heading stays ☑️, since no 🔴 item is open. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.13 — dead GUI controls</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located each part by name, not by line. In `mandelbrot_gui`, the `bright` and `smooth` radio buttons both had `'Position', [480, 10, 70, 15]` inside the `Colours` button group, which is 165 by 90 pixels. A launch put both at figure pixels `[647 12 70 15]`, outside the group's area, which runs from 166 to 330 across, so neither was ever drawn. Five controls named callbacks that existed nowhere: `set_zoom_level`, `set_movie_time`, `set_color_map`, `enter_color_levels` and `enter_max_depth`. `which(name, '-all')` found none of them, and their only trace was the commented-out stubs of rows T13 and T14. The GPU checkbox had no `Callback` at all, so `computation_mode` stayed `'cpu'`. Since B2.3 the hard search cap was a constant inside `generate_frame`, so the max-depth box had nothing to set.

**The buttons.** They now sit side by side at `[5, 55, 70, 15]` and `[80, 55, 70, 15]`, in pixels from the group's inner lower-left corner, which puts them at figure pixels `[172 57 70 15]` and `[247 57 70 15]`. Both are inside the group's inner area, `[168 3 161 77]`. They are in its top half because the bottom half is crowded: four figure-level controls lie inside the group's area and are drawn over it, the `10^` label, the zoom-level and movie-time boxes, the `Position:` and `Set Center:` labels, and the real-part readout. Stacking them in a column would have put `smooth` under the `10^` label. Both buttons are now bold, as the Explore / Movie buttons are; `bright` was the only plain one. The crowding itself, and three control labels that are cut short, are filed as 🟠 B2.27, for B2.26's re-layout of the row.

**Where the new settings live.** Four settings are new: the colormap, the max depth, the zoom level and the movie time. I stored them as application data on the app's figure (`setappdata(fig, ...)`), not as new globals. Two of them are read outside the GUI's file, by `show_frame` and `explore_click`, which can only reach them through a global or through the figure. Globals live for the whole MATLAB session, so a cap or colormap chosen in the GUI would have carried into a later run of `mandelbrot.m`, whose own clicks and draws read the same names. Figure data dies with its figure, and `show_frame` and `explore_click` read it from `gcf`, the figure they draw in. `mandelbrot.m`'s figure has none, so it gets the defaults, and that file needed no change. The other two settings are read only by GO!, a nested function, but they went to the same place for consistency, and so that a test can read them. The existing globals, `depth_levels` and `computation_mode` among them, stay globals; O2.2 is about those.

**Colormap menu.** `set_color_map` takes the chosen entry, lower-cases it, and stores it as the figure's `cmap_name`, and then redraws the frame on screen from the global `depth_map` with `show_frame`. Nothing is recomputed, since the depths do not depend on the colours, so a switch is instant even on a frame that took seconds. `show_frame` now builds its colormap as `escape_colormap(cmap_name, n)`, with `cmap_name` from the figure, or `'hot'` if the figure has none. GO! colours the movie with the global `cmap` that this draw installs, so the movie follows the menu too. The menu keeps the author's 13 maps. At launch it showed `Jet`, the first entry, while the frame was drawn in hot. Its `Value` is now set to the entry matching `cmap_name`, so it shows `Hot`. An entry outside the list can only come from code; it is refused with `mandelbrot_gui:invalid_colormap`, and the menu goes back to the stored map.

**No black escapes.** B1.4 made the interior pure black and requires that no escape colour be pure black. I checked all 13 maps in R2024a for every length from 1 to 300. Only `gray` and `copper` have a black row, and in both it is only the first row, at every length. `bone` and `hot` start dark but not black: at 50 rows their first rows sum to 0.0069 and 0.0556. `jet` and `lines` have no black row. A new helper, `escape_colormap(cmap_name, n_colours)`, builds the map one row longer and drops the first row if it is pure black, so `gray` and `copper` run from their second level to full brightness. Otherwise it returns `cmap_name(n_colours)` exactly. For `hot` that is `hot(n)`, so `show_frame`'s output under the default is unchanged. If a map still had a black row, the helper would error (`escape_colormap:black_row`). Near-black first rows such as `bone`'s are left as they are: the rule is the one B1.4 states, and a darkness threshold would be a matter of taste. `depth_to_rgb`'s header now names the helper. `mandelbrot.m`'s movie still calls `hot(n)` directly, which the helper would return anyway; I left it, as the GUI's movie map is B3.8's business.

**Colour levels.** `enter_color_levels` sets the global `depth_levels`, how many steps past the frame's shallowest escape to keep iterating, to a typed positive integer, and redraws the current view. The box now starts with `50` in it.

**Max depth.** `generate_frame` takes an optional eighth argument, `max_search_depth`, after `min_depth`, as B2.3's note planned. When it is omitted or empty it is 10000, set in one place as before, so every existing call is unchanged. The constant was the only thing the two paths used for the cap, the CPU loop's `depth <= max_search_depth` and the GPU path's three `min`/`>=` uses, so the argument replaces it on both paths with no other change. The header documents the argument and says Inf would never stop on a frame wholly inside the set. `generate_frame` does not validate it; the box does. `enter_max_depth` accepts a positive integer, or an empty box, meaning the default, and redraws. The box starts empty, with a tooltip saying what it is, so the default stays written in one place. Every GUI draw now goes through a new nested `draw_current_frame`, which passes the figure's cap. Before, the launch draw, both `set_app_mode` redraws and `set_color_mode` each spelled out the same `show_frame(generate_frame(...))` call. `explore_click` passes `getappdata(gcf, 'max_search_depth')`. GO! reads it once before its `parfor` loop and passes it to each frame. That is the only change to GO!; its frame count and zoom step are B2.16's.

**Zoom level and movie time.** `set_zoom_level` and `set_movie_time` store a typed finite positive number as the figure's `zoom_exponent` and `movie_seconds`. The zoom-level box follows the label `10^`, so it is read as the movie's whole zoom, a power of ten. The other box is read as the movie's length in seconds. They start at 15 and 60, the values behind GO!'s hard-coded step `10^(-15 / 1800)`: 15 decades over 1800 frames, which is 60 s at its 30 frames per second. The boxes now show those values, though B2.24 still hides them. GO! does not read either yet; B2.16 now has a note saying where they are, and that at these defaults the movie would grow from 50 frames to 1800.

**GPU checkbox.** `set_gpu_mode` sets `computation_mode` to `'gpu'` when the box is ticked and to `'cpu'` when it is cleared, and redraws the view if the mode changed. If the box is ticked while `canUseGPU()` is false, it clears itself, warns with `mandelbrot_gui:no_gpu`, and stays on the CPU. At launch, if `canUseGPU()` is false, the box is disabled, which greys it out, and gets a tooltip saying why. Its `Value` starts from `computation_mode`.

**Refusals.** Every typed setting goes through one new local function, `read_setting`, which follows B2.7's `read_center_part`: `str2double` of the box, and if the rule fails, the old value is kept, the box is reset to show it, and a warning names what was ignored. Each box has its own identifier: `mandelbrot_gui:invalid_color_levels`, `:invalid_max_depth`, `:invalid_zoom_level` and `:invalid_movie_time`. A refused entry does not redraw. Two small local predicates, `is_positive_integer` and `is_positive_number`, hold the rules, and `setting_string` writes a value back into a box, with up to 15 significant digits, or nothing for the default.

**T13 and T14.** The two Stage 1 rows (section 3.1.4) are the commented-out stubs for these five callbacks, verdict *unfinished*, "rewrite as a prose TODO, or drop when B2.13 is fixed". The callbacks now exist and the header documents each one, so I deleted both stub blocks, with the `%` lines between them, and noted it in both rows and in O2.8. O2.8 stays open for T5, T7 and T11. The T11 block, the commented-out `Units = 'normalized'` lines, is untouched.

**Call sites.** Before changing `generate_frame`'s signature, I listed every call with `git grep -n -I -e "generate_frame(" -e "show_frame("` over the tracked files, and grepped for the names as quoted strings and as function handles (`'generate_frame'`, `@generate_frame`, `'show_frame'`, `@show_frame`, `'explore_click'`), which found nothing. No ancestral or excluded directory remains (O1.1). The callers of `generate_frame` are `mandelbrot_gui` (now `draw_current_frame` and GO!), `explore_click`, `mandelbrot.m` (two calls), `tools/golden_harness.m` (two) and the tests. All pass six or seven arguments, which keep their meaning, and only the first three now pass an eighth. `show_frame`'s signature did not change.

**Headers.** `mandelbrot_gui`'s help now describes each control's callback, the refusal rule with its five identifiers, the two globals the controls write, the one it now reads (`depth_map`, added to its `global` line) and a new `Figure application data` block. `generate_frame`, `show_frame` and `explore_click` describe what they take and read. Every line of every touched file is 100 characters or fewer, with LF line endings.

**Evidence, the real GUI.** A scratch runner outside the repo `cd`s to the repo root, clears the globals and launches `mandelbrot_gui`, with this user's root default `WindowStyle` left at `'docked'`. It finds the app's figure as the one with a `WindowButtonDownFcn`. For the layout it reads the group's inner position and each button's figure-pixel position, checks that each lies inside the inner area, and checks `rectint` against the other button and against every other visible control. It saves a `getframe` capture, in which both buttons can be seen, `bright` selected, and the menu showing `Hot`. Then it hides the figure and fires each control's `Callback` as MATLAB would. For the menu it selects every entry and checks `cmap_name`, that the installed `cmap` is `escape_colormap` of that name at the frame's number of distinct escapes, that it has no black row, that the frame is unchanged, and that the interior overlay is black. For each box it types a list of bad entries and then good ones. After each it prints the stored value, the box, the last warning, and how the 2-D image drawn compares with a direct `generate_frame` call. For the max depth it first moves the view to centre `0.25 + 1e-4` and width `2e-6`, just right of the cusp, whose shallowest escape is at step 310, and draws it. Then a cap of 309 should give an all-NaN frame and 310 the default one. It ticks and clears the GPU box at caps 309, 310 and the default, and at the launch view, comparing the GPU frame with the CPU frame. MATLAB R2024a, verbatim:

```
root DefaultFigureWindowStyle: docked
figures: 1
GPU checkbox at launch: Enable on, Value 0, Tooltip ""
Colours group: Position [166 1 165 90], InnerPosition [168 3 161 77] (figure pixels)
  smooth at [247 57 70 15]: inside the inner area 1, overlaps visible figure controls: none
  bright at [172 57 70 15]: inside the inner area 1, overlaps visible figure controls: none
  the two buttons overlap by 0 square pixels
colormap menu at launch: Value 3 = Hot, cmap_name hot
  Jet     cmap_name jet     rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  HSV     cmap_name hsv     rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Hot     cmap_name hot     rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Cool    cmap_name cool    rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Spring  cmap_name spring  rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Summer  cmap_name summer  rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Autumn  cmap_name autumn  rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Winter  cmap_name winter  rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Gray    cmap_name gray    rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Bone    cmap_name bone    rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Copper  cmap_name copper  rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Pink    cmap_name pink    rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Lines   cmap_name lines   rows 50, = escape_colormap 1, black rows 0, frame unchanged 1, interior overlay black 1
  Value 99: Value now 3 (Hot), cmap_name hot, warning [mandelbrot_gui:invalid_colormap] Ignored menu entry 99: there are 13 colormaps; kept Hot.
colour-levels box at launch: "50", depth_levels 50
  "abc": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "abc": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "0": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "0": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "-3": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "-3": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "2.5": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "2.5": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "Inf": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "Inf": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "NaN": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "NaN": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "1+2i": depth_levels 50, box "50", warning [mandelbrot_gui:invalid_color_levels] Ignored "1+2i": the colour levels must be a positive integer, iterations; kept 50., drawn = generate_frame 1
  "30": depth_levels 30, box "30", warning [] , drawn = generate_frame 1
max-depth box at launch: "", max_search_depth [], tooltip "Hard cap on the search for the first escape; empty for the default"
  cusp view (centre 0.25 + 1e-4, width 2e-6): shallowest escape 310
  "abc": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "abc": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "0": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "0": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "-1": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "-1": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "1.5": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "1.5": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "Inf": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "Inf": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "1+i": max_search_depth [], box "", warning [mandelbrot_gui:invalid_max_depth] Ignored "1+i": the max depth must be a positive integer, or empty for the default; kept the default., all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "309": max_search_depth 309, box "309", warning [] , all NaN 1, = default 0, = generate_frame(..., [], cap) 1
  "310": max_search_depth 310, box "310", warning [] , all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "": max_search_depth [], box "", warning [] , all NaN 0, = default 1, = generate_frame(..., [], cap) 1
  "1e4": max_search_depth 10000, box "1e4", warning [] , all NaN 0, = default 1, = generate_frame(..., [], cap) 1
GPU checkbox: Enable on
  cap "309": ticked -> gpu, unticked -> cpu; GPU frame = CPU frame 1, all NaN 1
  cap "310": ticked -> gpu, unticked -> cpu; GPU frame = CPU frame 1, all NaN 0
  cap "": ticked -> gpu, unticked -> cpu; GPU frame = CPU frame 1, all NaN 0
  launch view, width 5: GPU frame = CPU frame 1
movie mode: zoom box "15" visible on, time box "60" visible on, zoom_exponent 15, movie_seconds 60
  zoom "abc": zoom_exponent 15, box "15", warning [mandelbrot_gui:invalid_zoom_level] Ignored "abc": the zoom level, a power of ten, must be a finite positive number; kept 15.
  zoom "0": zoom_exponent 15, box "15", warning [mandelbrot_gui:invalid_zoom_level] Ignored "0": the zoom level, a power of ten, must be a finite positive number; kept 15.
  zoom "-2": zoom_exponent 15, box "15", warning [mandelbrot_gui:invalid_zoom_level] Ignored "-2": the zoom level, a power of ten, must be a finite positive number; kept 15.
  zoom "Inf": zoom_exponent 15, box "15", warning [mandelbrot_gui:invalid_zoom_level] Ignored "Inf": the zoom level, a power of ten, must be a finite positive number; kept 15.
  zoom "": zoom_exponent 15, box "15", warning [mandelbrot_gui:invalid_zoom_level] Ignored "": the zoom level, a power of ten, must be a finite positive number; kept 15.
  zoom "12.5": zoom_exponent 12.5, box "12.5", warning []
  time "x": movie_seconds 60, box "60", warning [mandelbrot_gui:invalid_movie_time] Ignored "x": the movie time, in seconds, must be a finite positive number; kept 60.
  time "0": movie_seconds 60, box "60", warning [mandelbrot_gui:invalid_movie_time] Ignored "0": the movie time, in seconds, must be a finite positive number; kept 60.
  time "-1": movie_seconds 60, box "60", warning [mandelbrot_gui:invalid_movie_time] Ignored "-1": the movie time, in seconds, must be a finite positive number; kept 60.
  time "NaN": movie_seconds 60, box "60", warning [mandelbrot_gui:invalid_movie_time] Ignored "NaN": the movie time, in seconds, must be a finite positive number; kept 60.
  time "": movie_seconds 60, box "60", warning [mandelbrot_gui:invalid_movie_time] Ignored "": the movie time, in seconds, must be a finite positive number; kept 60.
  time "30": movie_seconds 30, box "30", warning []
```

The refused max-depth entries leave the cusp view drawn at the default, which is why they show `= default 1`. With a cap of 309 the frame is all NaN, and with 310 it is the default frame, because a frame whose first escape is found runs on to `310 + depth_levels - 1` past the cap, as B2.3 made both paths do. The GPU frame equals the CPU frame by `isequaln` at every cap.

**Evidence, no GPU.** For the disabled state, the same runner put a scratch folder first on the path, holding a `canUseGPU.m` that returns false. It launched the GUI, then ticked the disabled box and fired its callback anyway, verbatim:

```
shadowed canUseGPU: 0 (C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b213_run\shadow\canUseGPU.m)
root DefaultFigureWindowStyle: docked
figures: 1
GPU checkbox at launch: Enable off, Value 0, Tooltip "No usable GPU (canUseGPU() is false)"
ticked without a GPU: Value 0, computation_mode cpu, warning [mandelbrot_gui:no_gpu] No usable GPU (canUseGPU() is false); staying on the CPU.
```

**The tests.** `tests/test_generate_frame.m` gains `max_search_depth_caps_the_search`: omitted, empty and 10000 give the same map on the cusp frame; a cap at its shallowest escape gives the default map; one step below gives all NaN. Its GPU twin, `max_search_depth_cpu_and_gpu_agree`, compares the two paths by `verifyEqual` on three frames (the cusp, the B1.2 frame `-0.5` and the interior frame `-0.1`), with and without log colour, at caps `[]`, 1, 50, s - 1, s, s + 1 and 10000. `tests/test_mandelbrot_gui.m` gains one test per control. `colour_buttons_sit_inside_their_group` checks that both are visible, inside the inner area and overlapping nothing. `colormap_menu_sets_escape_colours` selects all 13 entries as above, checks `escape_colormap` for every length from 1 to 256 for each map, and checks the refusal. `colour_levels_box_sets_depth_levels_and_redraws` and `max_depth_box_caps_the_search_and_redraws` follow the runner. `zoom_level_and_movie_time_boxes_store_valid_values` checks both boxes in Movie mode. `gpu_checkbox_switches_computation_mode` runs only where `canUseGPU()` is true. `gpu_checkbox_disabled_without_gpu` uses a `TemporaryFolderFixture` and a `PathFixture` to put a false `canUseGPU` first on the path. The `enter_text` helper now takes the expected warning identifier rather than a flag, and `verify_drawn_frame` passes the figure's cap. With this user's root default left at `'docked'`, R2024a, verbatim:

```
Running test_mandelbrot_gui
.........
Done test_mandelbrot_gui
__________

                                       Name                                        Passed    Failed    Incomplete    Duration      Details
    ___________________________________________________________________________    ______    ______    __________    ________    ____________

    {'test_mandelbrot_gui/colour_buttons_set_log_colour_and_redraw'           }    true      false       false         5.387     {1x1 struct}
    {'test_mandelbrot_gui/movie_centre_defaults_to_view_and_refuses_bad_input'}    true      false       false        2.3585     {1x1 struct}
    {'test_mandelbrot_gui/colour_buttons_sit_inside_their_group'              }    true      false       false       0.65332     {1x1 struct}
    {'test_mandelbrot_gui/colormap_menu_sets_escape_colours'                  }    true      false       false        2.0251     {1x1 struct}
    {'test_mandelbrot_gui/colour_levels_box_sets_depth_levels_and_redraws'    }    true      false       false        1.0394     {1x1 struct}
    {'test_mandelbrot_gui/max_depth_box_caps_the_search_and_redraws'          }    true      false       false        3.8617     {1x1 struct}
    {'test_mandelbrot_gui/zoom_level_and_movie_time_boxes_store_valid_values' }    true      false       false        1.2454     {1x1 struct}
    {'test_mandelbrot_gui/gpu_checkbox_switches_computation_mode'             }    true      false       false        1.5996     {1x1 struct}
    {'test_mandelbrot_gui/gpu_checkbox_disabled_without_gpu'                  }    true      false       false       0.84093     {1x1 struct}
```

I also ran both test files against a scratch copy of HEAD's code. Every new test failed or errored: the two `generate_frame` tests with `Too many input arguments`, the max-depth GUI test with `Undefined function 'enter_max_depth'`, the two GPU tests with `no single control calls set_gpu_mode`, and the other four on their verifications. B2.6's colour-button test also errored there, since `verify_drawn_frame` now passes HEAD's `generate_frame` an eighth argument. The movie-centre test passed, as it should.

**Golden reference and tests.** The harness calls `generate_frame` with at most seven arguments, so the cap is the default and its output was expected to be unchanged. It is, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` on `mandelbrot_gui.m` goes from 35 messages to 46. There are 12 more "input argument might be unused" messages, from the six new nested callbacks, which keep the file's `(src, event, handles)` signature, and one fewer "value assigned might be unused", since `gpu_mode` is now read. `tests/test_mandelbrot_gui.m` goes from 5 to 10, all from the `global` line in each new test. `escape_colormap.m`, `generate_frame.m` and `tests/test_generate_frame.m` have none, and `show_frame.m` and `explore_click.m` still have one each. The `check` task's total goes from 62 to 78. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 25
         Errors: 0 (Threshold: 0)
       Warnings: 78 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
......

Test Summary:
    Total Tests: 106
         Passed: 106
         Failed: 0
     Incomplete: 0
       Duration: 23.8823 seconds testing time.

** Finished test

```

**What else this closes.** T13 and T14 of O2.8. GPU mode is now reachable from the GUI, so the notes in B2.2, B2.10 and O2.5 that it could only be set by hand no longer hold; I left those logs as written. B2.16 has a note on where the zoom level and movie time are stored. B2.24 and B2.26 have short notes on what changed under them. Section 2's entry-point table and the 0.4 Status line now say that every control has a working callback. Q2 lists the choices I made: the 13 maps, Hot at launch, the black-row rule, the 15 and 60 s defaults, and figure data rather than globals. New: 🟠 B2.27, the crowded bottom row and its cut-short labels. The 0.4 heading stays ☑️, since no 🔴 item is open. No new organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.14 — resolution menu</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: the `resolution_input` popup in `mandelbrot_gui` and its nested callback `set_resolution`. The menu listed `1080x1920`, `720x1280`, `480x858`, `360x480` and `240x352`, and `set_resolution` stored each pair as written, `[1080, 1920]` and so on, height first. Everything that reads `resolution` takes it as `[width height]`: `frame_grid`, `complex_at_pixel`, `explore_mouse_move`, `explore_click` and the figure's own size. So each entry asked for a portrait frame, 1080 wide and 1920 tall. The menu set no `Value`, so it showed its first entry, `1080x1920`, while the launch frame was 1100 by 600, which was not in the list at all. And the callback only set the global. The figure kept its size, `zoom_rect_size` kept the launch rectangle, and nothing was redrawn. The change showed only at the next click, which drew the portrait frame squeezed into the 1100 by 600 axes. Its `switch` had no `otherwise`, which is what the `% TODO: fix default case for resolution` on its `function` line was about.

**Order and labels.** `resolution` stays `[width height]`, as section 2's units rule says and as every reader takes it. The menu's entries are now one matrix, `resolution_list`, with one `[width height]` row per entry. The labels are built from it with `compose('%dx%d', resolution_list)`, so a label cannot disagree with what it sets. They are written `WxH`, the usual form, and keep the author's `x` with no spaces, which also fits the 70-pixel menu. The five entries are the author's, turned the right way round: 1920x1080, 1280x720, 858x480, 480x360 and 352x240. These are the standard 1080p, 720p, 480p, 360p and 240p video sizes, which suits a menu that also sets the size of the movie GO! writes.

**The launch resolution.** I added 1100x600 as an entry, between 1280x720 and 858x480, rather than changing the launch resolution to one of the five, so the app draws exactly what it drew before at launch. The menu's `Value` is set at launch to the entry that matches `resolution`, with `find(ismember(resolution_list, resolution, 'rows'))`, so it now shows `1100x600`.

**On change.** `set_resolution` sets `resolution` to the chosen row and sets `zoom_rect_size = zoom_rect_frac * resolution`, as the launch and the switch to Explore do. It then refits the figure (below) and redraws with `draw_current_frame`. `center` and `width` are not touched, so the view keeps its centre and its extent across. Its extent down is `width * resolution(2) / resolution(1)`, so it follows the new aspect ratio. In Movie mode the redraw goes through `show_frame` as every draw does, so that mode's callbacks are kept. The redraw also stores the new frame in `depth_map` (B2.10), so a GPU click afterwards gets its zoom hint, which the old callback made it skip. An entry outside the list, which only code can make, is refused as the colormap menu refuses one: the menu goes back to the entry of the current resolution, and a warning, `mandelbrot_gui:invalid_resolution`, says what was ignored. The TODO is gone, since that refusal is the default case it asked for.

**Fitting the figure.** A new nested function, `fit_figure_to_frame`, does the resizing. The figure's `Units` are `'normalized'` after the launch, so it switches them to pixels, works in pixels, and switches them back; it does the same for the axes. It sets the figure's inside, its `Position`, so that the frame is drawn one screen pixel per frame pixel. The axes are set to exactly `resolution` pixels, and `imagesc` fills them. The window keeps its top-left corner where it can, so the title bar does not jump. Three things needed a decision.

**Small frames and the control row.** The controls along the bottom are laid out in fixed pixels, and they reach 1029 pixels across, to the right edge of the GPU checkbox. A figure sized to the frame alone would lose controls. At 858 pixels wide, GO! and the GPU checkbox would be off the figure and the max-depth box cut. At 480 and 352, the resolution menu itself, at 560 to 630, would be off it too, so there would be no way back. So the figure is at least as wide and as tall as the controls reach, measured from the figure's own controls each time, and a narrower frame is centred in it, on the figure's black background. Every control then stays on the figure at every entry. The two button groups, Explore / Movie and Colours, were the other problem. They are in normalized units, so they would shrink with the figure: at 240 pixels tall the Colours group would be 36 pixels high, and its buttons, 55 pixels up, would lie outside it. So `fit_figure_to_frame` first puts both groups in pixel units. They keep their launch size, 165 by 90, from then on, like every other control. The control row still covers the bottom 90 pixels of the frame, as it does at launch. At 352x240 that is over a third of the frame's height; I added a note to B2.27, whose re-layout is the place to weigh it.

**Frames bigger than the screen.** This screen is 1920 by 1080 with a 48-pixel taskbar, and the window adds borders and a title bar, so a 1920x1080 frame cannot be shown one to one here. I measured what happens if the size is simply asked for. The window system cut the inside to 1920 by 1066, or 1061 once visible. My first attempt at keeping the window on screen, `movegui(fig, 'onscreen')`, shrank it to 1912 by 1046 and left its bottom edge 29 pixels below the screen, behind the taskbar, which hid the control row. I chose to allow the entry, since the frame is still computed, and the movie rendered, at full size. It is shown scaled down to fit, with its aspect ratio kept, and a warning, `mandelbrot_gui:frame_exceeds_screen`, gives both sizes. Clamping the resolution itself would defeat the entry's purpose, and leaving the window to the window system hid the controls.

**How it knows what fits.** A new local function, `screen_work_area`, asks Java for the maximum window bounds, which leave out the taskbar. It converts them to MATLAB's bottom-up screen coordinates and cuts them to `groot`'s `ScreenSize`; where Java cannot be asked, it returns `ScreenSize`. `fit_figure_to_frame` takes the window's borders from its own `OuterPosition`, and scales the frame by the largest factor up to 1 that fits in the work area. It moves the window only as far as it takes to lie wholly on the work area. Then it reads the size back after `drawnow`, and if the window system gave less than it asked for, it scales the frame to what it got. Here 1920x1080 is shown at 1765 by 993, in a visible window whose outer frame fills the work area exactly, `[140 49 1781 1032]`. Only the primary screen is considered. At a display scale above 100% I could not check that Java's bounds and MATLAB's pixels agree, since this screen is at 96 dpi. Both are filed as 🟡 B3.10.

**What a click does now.** A click reads the axes' data coordinates (B1.3, B2.2), which `imagesc` sets from the frame, not from the axes' size. So it maps correctly whether the frame is shown one to one, centred in a wider figure, or scaled down. A click on the black margin beside a narrow frame recentres on the complex point that would be there if the frame went on, as a click just past the edge always did. I did not treat that as a bug.

**Call sites, and why the list is exhaustive.** No signature changed; `set_resolution` is the only function whose behaviour did. `git grep -n -I -e set_resolution -e resolution_input` over the tracked files finds its definition, the menu's `Callback`, and the commented-out T11 line `% resolution_input.Units = 'normalized';`, which is untouched. `git grep` for `1080` and for `Set Resolution` finds nothing else in code, and the README does not mention the resolution. `fit_figure_to_frame` and `screen_work_area` are new; `which('screen_work_area', '-all')` was empty before I added it. No ancestral or excluded directory remains (O1.1).

**Headers.** `mandelbrot_gui`'s help now describes the menu as it works: its entries, what a choice does, the small-frame and large-frame cases, and both warnings. Its `Globals` block says that `resolution` is `[width height]`, written by the menu, and that the menu updates `zoom_rect_size`. In `tests/test_explore_click.m`, one comment gave the old menu as a way a map of another size could arise; it now says that was before this fix. Every line of every touched file is 100 characters or fewer, with LF line endings.

**Evidence, the real GUI.** A scratch runner outside the repo `cd`s to the repo root, clears the globals and launches `mandelbrot_gui`, with this user's root default `WindowStyle` left at `'docked'`, and hides the figure. It selects each entry by setting the menu's `Value` and calling its `Callback` as MATLAB would. It prints `resolution`, the pixel positions of the figure and the axes, `zoom_rect_size` and the size of `depth_map`. Then it checks that the label reads as `resolution`, that the axes are `resolution` in size, and that `zoom_rect_size` is `zoom_rect_frac * resolution`. It checks that the drawn 2-D image equals `generate_frame` at the same centre and width and the new resolution, that it is landscape, that the centre and width were kept, and it lists any control lying off the figure. Then it clicks 30% across and 40% down the frame, through `WindowButtonDownFcn` with the figure's `CurrentPoint` set. It checks the new centre against `complex_at_pixel` at the new resolution, the width against a tenth of the old, and the new drawn frame against `generate_frame`, and puts the centre and width back. On HEAD, R2024a, verbatim:

```
root DefaultFigureWindowStyle: docked
ScreenSize: [1 1 1920 1080]
figures opened: 1
menu entries: 1080x1920, 720x1280, 480x858, 360x480, 240x352
launch: menu Value 1 "1080x1920", resolution [1100 600], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [600 1100], centre -0.84001875175259+0.224304941677271i, width 5
entry 1: menu Value 1 "1080x1920", resolution [1080 1920], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [600 1100], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 0, drawn = generate_frame 0, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [331.0 240.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [1920 1080]
entry 2: menu Value 2 "720x1280", resolution [720 1280], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [1920 1080], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 0, drawn = generate_frame 0, drawn landscape 0, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [325.0 766.9]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [1280 720]
entry 3: menu Value 3 "480x858", resolution [480 858], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [1280 720], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 0, drawn = generate_frame 0, drawn landscape 0, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [216.8 511.4]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [858 480]
entry 4: menu Value 4 "360x480", resolution [360 480], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [858 480], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 0, drawn = generate_frame 0, drawn landscape 0, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [144.7 343.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [480 360]
entry 5: menu Value 5 "240x352", resolution [240 352], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [480 360], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 0, drawn = generate_frame 0, drawn landscape 0, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [108.7 192.1]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [352 240]
```

On HEAD the figure stays 1100 by 600 and `zoom_rect_size` stays `[110 60]` at every entry, and the frame drawn is never the one for the new resolution. After entry 1 it is still the launch frame, which is why that row reads landscape. Every click then draws a portrait frame, such as `[1920 1080]`, 1920 rows by 1080 columns, squeezed into the same axes. The `label = resolution` column is true there only because the labels were in the same wrong order as the values. With the fix:

```
root DefaultFigureWindowStyle: docked
ScreenSize: [1 1 1920 1080]
figures opened: 1
menu entries: 1920x1080, 1280x720, 1100x600, 858x480, 480x360, 352x240
launch: menu Value 3 "1100x600", resolution [1100 600], figure [411 228 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [600 1100], centre -0.84001875175259+0.224304941677271i, width 5
[Warning: The 1920x1080 frame does not fit on the screen: it is computed at 1920x1080 and shown scaled down to 1774x998.] 
[> In mandelbrot_gui/fit_figure_to_frame (line 605)
In mandelbrot_gui/set_resolution (line 560)
In run_b214 (line 26)] 
entry 1: menu Value 1 "1920x1080", resolution [1920 1080], figure [143 53 1774 998], axes [1 1 1774 998], zoom_rect_size [192 108], frame size [1080 1920], centre -0.84001875175259+0.224304941677271i, width 5
  warning [mandelbrot_gui:frame_exceeds_screen] The 1920x1080 frame does not fit on the screen: it is computed at 1920x1080 and shown scaled down to 1774x998.
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [576.8 432.8]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [1080 1920]
entry 2: menu Value 2 "1280x720", resolution [1280 720], figure [143 331 1280 720], axes [1 1 1280 720], zoom_rect_size [128 72], frame size [720 1280], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 1, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [385.0 288.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [720 1280]
entry 3: menu Value 3 "1100x600", resolution [1100 600], figure [143 451 1100 600], axes [1 1 1100 600], zoom_rect_size [110 60], frame size [600 1100], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 1, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [331.0 240.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [600 1100]
entry 4: menu Value 4 "858x480", resolution [858 480], figure [143 571 1029 480], axes [86 1 858 480], zoom_rect_size [85.8 48], frame size [480 858], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 0, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [258.0 192.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [480 858]
entry 5: menu Value 5 "480x360", resolution [480 360], figure [143 691 1029 360], axes [275 1 480 360], zoom_rect_size [48 36], frame size [360 480], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 1, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [145.0 145.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [360 480]
entry 6: menu Value 6 "352x240", resolution [352 240], figure [143 811 1029 240], axes [339 1 352 240], zoom_rect_size [35.2 24], frame size [240 352], centre -0.84001875175259+0.224304941677271i, width 5
  label = resolution 1, axes = resolution 1, zoom_rect_size = frac*res 1, drawn = generate_frame 1, drawn landscape 1, centre kept 1, width kept 1, controls off the figure: none
  click at frame pixel [106.0 96.0]: centre = complex_at_pixel 1, width x 0.1 1, drawn = generate_frame 1, frame size [240 352]
```

Every entry now draws the frame `generate_frame` gives at its resolution, keeps the centre and width, updates `zoom_rect_size`, and leaves every control on the figure, and the click afterwards zooms to `complex_at_pixel`'s point. The axes are `resolution` in size at every entry but two. At 1920x1080 they are smaller on purpose, as the warning says. At 858x480 they are 858 by 480 to within the rounding of the normalized units the axes are left in; `mat2str` prints `858`, and the test below checks the size to `1e-6` pixels. The hidden figure's borders differ from a visible one's, so the scaled size differs too. I ran the same steps on a visible figure, and saved a `getframe` capture after each, verbatim:

```
visible launch: Position [411 228 1100 600], OuterPosition [403 220 1116 639]
[Warning: The 1920x1080 frame does not fit on the screen: it is computed at 1920x1080 and shown scaled down to 1765x993.] 
[> In mandelbrot_gui/fit_figure_to_frame (line 605)
In mandelbrot_gui/set_resolution (line 560)
In run_visible (line 16)] 
1920x1080: Position [148 57 1765 993], OuterPosition [140 49 1781 1032], axes [1 1 1765 993]
352x240: Position [148 810 1029 240], OuterPosition [140 802 1045 279], axes [339 1 352 240]
858x480: Position [148 570 1029 480], OuterPosition [140 562 1045 519], axes [86 1 858 480]
1100x600: Position [148 450 1100 600], OuterPosition [140 442 1116 639], axes [1 1 1100 600]
```

In the captures at 858x480 and 352x240 the frame sits centred on black, and every control can be seen, the Explore / Movie and Colours buttons inside their groups, the resolution menu showing the entry chosen.

**The test.** `tests/test_mandelbrot_gui.m` gains `resolution_menu_resizes_and_redraws`. It checks that the launch entry is selected at launch, then selects every entry and the launch entry again. For each, it checks that `resolution` is the label read as `WxH`, with the width first, that `zoom_rect_size` matches, that the centre and width are kept, and that the drawn frame has the new size and equals `generate_frame`. Whether the screen can hold a frame one to one depends on the screen, so the test accepts either outcome. A frame with no warning must fill axes of exactly `resolution` pixels. A frame with a warning must carry `mandelbrot_gui:frame_exceeds_screen` and be smaller, with its aspect ratio kept to within a pixel. Either way the axes must lie in the figure, centred to within a pixel, every control must lie on the figure, and both button groups must be in pixel units with their radio buttons inside them. Then a click, 30% across and 40% down, must recentre on `complex_at_pixel`'s point, divide the width by ten, and draw `generate_frame`'s frame. Last, an entry of 99 must be refused with `mandelbrot_gui:invalid_resolution`. Three new local helpers do this: `fire_capturing_warning` runs the callback inside `evalc`, so the expected screen warning is not printed, and returns the warning's identifier; `verify_frame_fits_figure` checks the layout; `check_click_zooms` checks the click. The file's header says why the test accepts either outcome. Run on its own, R2024a, verbatim:

```
Running test_mandelbrot_gui
..........
Done test_mandelbrot_gui
__________

                                       Name                                        Passed    Failed    Incomplete    Duration      Details   
    ___________________________________________________________________________    ______    ______    __________    ________    ____________

    {'test_mandelbrot_gui/colour_buttons_set_log_colour_and_redraw'           }    true      false       false        5.3139     {1x1 struct}
    {'test_mandelbrot_gui/movie_centre_defaults_to_view_and_refuses_bad_input'}    true      false       false         2.074     {1x1 struct}
    {'test_mandelbrot_gui/colour_buttons_sit_inside_their_group'              }    true      false       false       0.61255     {1x1 struct}
    {'test_mandelbrot_gui/colormap_menu_sets_escape_colours'                  }    true      false       false        1.8724     {1x1 struct}
    {'test_mandelbrot_gui/colour_levels_box_sets_depth_levels_and_redraws'    }    true      false       false       0.98602     {1x1 struct}
    {'test_mandelbrot_gui/max_depth_box_caps_the_search_and_redraws'          }    true      false       false        3.8955     {1x1 struct}
    {'test_mandelbrot_gui/zoom_level_and_movie_time_boxes_store_valid_values' }    true      false       false        1.3677     {1x1 struct}
    {'test_mandelbrot_gui/resolution_menu_resizes_and_redraws'                }    true      false       false        5.8615     {1x1 struct}
    {'test_mandelbrot_gui/gpu_checkbox_switches_computation_mode'             }    true      false       false        1.4972     {1x1 struct}
    {'test_mandelbrot_gui/gpu_checkbox_disabled_without_gpu'                  }    true      false       false       0.83679     {1x1 struct}
```

After that run I added only comments and one `%#ok<NASGU>` pragma to the test file. I also ran the new test against HEAD's code, from a `git archive` copy of HEAD outside the repo with the new test file copied in. It failed by verification on every part of the bug: the launch selection, the menu's revert, the width-first order, `zoom_rect_size`, the axes size, the frame size, the drawn frame, the button groups' units and the buttons inside them at 1080x1920, and the click's landing point.

**Golden reference and tests.** The harness calls neither the GUI nor anything this item changed, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` on `mandelbrot_gui.m` stays at 46 messages. `tests/test_mandelbrot_gui.m` goes from 10 to 13, all from the `global` line in the new test and in two of its helpers; the `evalc` call needed the one pragma, since Code Analyzer cannot see that `callback` is used there. The `check` task's total goes from 78 to 81. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 25
         Errors: 0 (Threshold: 0)
       Warnings: 81 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......

Test Summary:
    Total Tests: 107
         Passed: 107
         Failed: 0
     Incomplete: 0
       Duration: 30.5342 seconds testing time.
                 
** Finished test
```

**What else this closes.** Nothing else. The 0.4 Status line no longer counts the resolution menu among the controls that do not take effect, and section 2's entry-point table and its units line say what the menu now does. Q2 lists the choices I made. B2.27 has a note on the control row at small frames. New: 🟡 B3.10, the primary-screen-only work area and the unchecked scaled display. The 0.4 heading stays ☑️, since no 🔴 item is open. No new organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.15 — mode switching</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located both halves by name, not by line. The first is in the Explore case of `set_app_mode`, the nested callback of `mandelbrot_gui`'s Explore / Movie button group. It set `width = initial_width` before its redraw, so every switch back to Explore threw away the zoom the user had reached and showed the whole set again, at width 5. The centre was kept, so the user came back to the right place at the wrong zoom. The second is in `show_frame`. Its movie branch cleared only `WindowButtonMotionFcn` and left `WindowButtonDownFcn` set to `explore_click`, which the last Explore draw had installed. So in Movie mode a click still zoomed: it changed `center` and `width` and drew the new frame, though the zoom rectangle that shows where a click will land was gone.

**The intended behaviour.** I was asked to decide what the switch back to Explore should do, and chose to keep the current view, its width and its centre. Movie mode does not change the view: it draws the same frame, and since this fix a click there does nothing, so coming back should find the view as it was left. Going back to `initial_width` made Movie mode cost the user their place, and nothing in the code or the item suggested that was wanted; it looks like a line kept from `mandelbrot.m`'s launch code, under the `%%%%%% mandelbrot.m code %%%%%%` marker. So the Explore case now just redraws with `draw_current_frame`, as the Movie case does. It still sets `zoom_rect_size = zoom_rect_frac * resolution`, which is redundant since B2.14 keeps it current, but harmless, so I left it. One case needs saying. GO! writes the global `center` as the movie centre, so after GO! with a typed centre, the view that comes back is the movie centre at the user's width. Before this fix it was the movie centre at `initial_width`, so only the width differs. The frame on screen does not move when GO! sets `center`, which is a separate fault, filed as B2.28 below. Q2 lists the choice.

**Clicks in Movie mode.** `show_frame`'s movie branch now clears `WindowButtonDownFcn` too, so a click in Movie mode calls nothing. Every Movie-mode draw goes through `show_frame`, the switch to Movie, a colour change, the colormap menu and every box and menu that redraws, so none of them can put the click back. The Explore branch installs both callbacks again on the switch back, as it does on every draw. I did not also add a guard to `explore_click`, since with no callback set it is never called.

**The zoom rectangle in Movie mode.** I was asked whether it should be hidden in Movie mode, and whether clearing the motion callback left a stale one on screen. It is already gone, before and after this fix. `imagesc` resets the axes and deletes their children, the old rectangle with them, and the movie branch draws no new one. So Movie mode shows no rectangle, and none is left where the pointer last was; the evidence below counts the rectangles in the axes, 0 in Movie mode on HEAD too. The global `zoom_rect` keeps the deleted handle until the next Explore draw makes a new one. Only `explore_mouse_move` uses it, and only through the motion callback, which Movie mode clears, so nothing reads it there. `show_frame`'s header now says so, and I left the code alone.

**`mandelbrot.m`.** It calls `show_frame` only in its Explore branch, with `app_mode = 'explore'`, and its Movie branch colours the frames with `depth_to_rgb` and never calls `show_frame`. The Explore branch of `show_frame` is unchanged, so the script is unaffected. The two tests that drive `show_frame` directly, `test_explore_click` and `test_explore_mouse_move`, set `app_mode = 'explore'`, and both pass.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I -e WindowButtonDownFcn -e initial_width -e set_app_mode` over the tracked files, excluding this plan, finds `show_frame`'s two lines, which are the only ones that set the button-down callback, and three test files that read it. It finds `initial_width` in `mandelbrot_gui` only at its definition, the launch draw and GO!, now that the Explore case no longer uses it, and in `mandelbrot.m`'s own launch and movie, which are untouched. And it finds `set_app_mode` only at its definition and the button group's `SelectionChangedFcn`. `show_frame` is called from `mandelbrot.m`, `explore_click`, `mandelbrot_gui`'s `draw_current_frame` and `set_color_map`, and the two explore-callback tests; only the movie branch changed, and only the GUI ever sets `app_mode` to `'movie'`. The README does not mention the modes. No ancestral or excluded directory remains (O1.1).

**Headers.** `mandelbrot_gui`'s help now says that Explore redraws the current view, at the width and centre it had, and that Movie leaves no zoom rectangle and no mouse callback, so a click does not zoom. Its `Globals` entry for `width` says it is kept on a switch of mode, not reset. `show_frame`'s help says that movie mode clears both callbacks and draws no rectangle, and why the global `zoom_rect` then holds a deleted handle. Every touched line is 100 characters or fewer, with LF line endings.

**Evidence, the real GUI.** A scratch runner outside the repo `cd`s to the repo root, clears the globals, launches `mandelbrot_gui` and hides its figure. It clicks twice, at the frame's centre and then 52% across and 48% down, through `WindowButtonDownFcn` with the figure's `CurrentPoint` and `SelectionType` set, and records the width, the centre and the drawn 2-D image. It switches to Movie through the mode group's `SelectionChangedFcn`, with a synthetic event, as the B2.7 runner did, and reports both mouse callbacks, the rectangles in the axes and whether the global `zoom_rect` is a live handle. It clicks 30% across and 40% down if there is a button-down callback to fire, and checks that the width, the centre and the drawn image are unchanged. It changes the colour mode twice, a Movie-mode redraw, and reports again. It switches back to Explore and reports the same things, then checks the view against the one before Movie and prints the imaginary-part readout. Last, it moves the pointer to 70% across and 20% down by calling the motion callback, and checks that the rectangle is centred on the pixel under it. It clicks once more and checks the new width, a tenth of the old, and the new centre, `complex_at_pixel`'s point under the click. On HEAD, R2024a, verbatim (a startup warning from this user's own path is left out):

```
launch: width 5, centre -0.84001875175259+0.224304941677271i
after 2 clicks: width 0.050000000000000003, centre -0.82750737777624783+0.22134546375952874i
Movie: WindowButtonDownFcn empty 0, WindowButtonMotionFcn empty 1, rectangles in the axes 0, global zoom_rect live 0
  after a click in Movie: width kept 0, centre kept 0, frame kept 0
Movie, after two colour changes: WindowButtonDownFcn empty 0, WindowButtonMotionFcn empty 1, rectangles in the axes 0, global zoom_rect live 0
Explore: WindowButtonDownFcn empty 0, WindowButtonMotionFcn empty 0, rectangles in the axes 1, global zoom_rect live 1
  width 5, centre -0.83749372900463726+0.2241000547445037i
  view kept: width 0, centre 0, frame = before Movie 0
  imaginary-part box "0.085", imag(location) 0.085232244758162851
  mouse move to pixel [771.0 120.0]: rectangle follows 1
  click at pixel [331.0 240.0]: width x 0.1 1, centre = complex_at_pixel 1
```

On HEAD the click in Movie mode zoomed, changing the width, the centre and the frame, and the switch back to Explore came back at width 5, at the centre that click had moved to. With the fix:

```
launch: width 5, centre -0.84001875175259+0.224304941677271i
after 2 clicks: width 0.050000000000000003, centre -0.82750737777624783+0.22134546375952874i
Movie: WindowButtonDownFcn empty 1, WindowButtonMotionFcn empty 1, rectangles in the axes 0, global zoom_rect live 0
  click in Movie: no button-down callback to fire
  after a click in Movie: width kept 1, centre kept 1, frame kept 1
Movie, after two colour changes: WindowButtonDownFcn empty 1, WindowButtonMotionFcn empty 1, rectangles in the axes 0, global zoom_rect live 0
Explore: WindowButtonDownFcn empty 0, WindowButtonMotionFcn empty 0, rectangles in the axes 1, global zoom_rect live 1
  width 0.050000000000000003, centre -0.82750737777624783+0.22134546375952874i
  view kept: width 1, centre 1, frame = before Movie 1
  imaginary-part box "0.20894", imag(location) 0.20893842171976551
  mouse move to pixel [771.0 120.0]: rectangle follows 1
  click at pixel [331.0 240.0]: width x 0.1 1, centre = complex_at_pixel 1
```

Movie mode now has neither callback, so there is nothing for a click to call, and the view and the frame are untouched. Both callbacks stay clear through two Movie-mode redraws. Back in Explore, the width, centre and frame are exactly those before Movie, both callbacks and one live rectangle are back, the rectangle follows the pointer, and a click zooms from the kept view.

**The test.** `tests/test_mandelbrot_gui.m` gains `mode_switch_keeps_the_view_and_movie_clicks_do_not_zoom`. It launches the GUI and clicks twice with the file's `check_click_zooms` helper, which checks each click's centre, width and frame. It switches to Movie and, there and after selecting smooth and then bright, checks that both mouse callbacks are empty and that the axes hold no rectangle. It checks that the centre, width and frame are unchanged in Movie mode. It switches back to Explore and checks that the centre, width and frame are still those, that both callbacks are set, and that the axes hold one rectangle, the global `zoom_rect`. Then it moves the pointer through the motion callback and checks that the rectangle is centred on it, and clicks once more with `check_click_zooms`. A `drawnow` after the switch back lets the two centre boxes finish turning back into text, which Java does later. Without it, closing the figure at teardown printed a Java `NullPointerException` from `doReplaceUIcontrol`, though the test passed. I ran the new test against HEAD's code, from a `git archive` copy of HEAD outside the repo with the new test file copied in. It failed by verification on exactly the two halves of the bug, verbatim: `Movie, after Movie: button-down callback`, `Movie, after smooth: button-down callback`, `Movie, after bright: button-down callback`, `Explore: width kept` and `Explore: the same frame`.

**Golden reference and tests.** The harness calls neither the GUI nor `show_frame`, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` stays at 46 messages on `mandelbrot_gui.m` and 1 on `show_frame.m`. `tests/test_mandelbrot_gui.m` goes from 13 to 14, from the new test's `global` line, so the `check` task's total goes from 81 to 82. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 25
         Errors: 0 (Threshold: 0)
       Warnings: 82 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
........

Test Summary:
    Total Tests: 108
         Passed: 108
         Failed: 0
     Incomplete: 0
       Duration: 32.1885 seconds testing time.
                 
** Finished test
```

**What else this closes.** Nothing else. B2.23, the zoom-level and movie-time boxes left visible after the switch back, and B2.16, the movie's hard-coded settings, are untouched; the runner did not look at those boxes. Section 2's entry-point table now says that the switch keeps the view and that a click in Movie mode does not zoom. Q2 lists the choice. The 0.4 heading stays ☑️, since no 🔴 item is open. One correction to an earlier log, which I left as written: B2.7's new-findings paragraph says that after the switch back the imaginary-part box shows the movie centre's imaginary part until the pointer next moves. It does not. The redraw goes through `show_frame`'s explore branch, which calls `explore_mouse_move`, and that rewrites both readouts from the pointer; the runner shows the box at `imag(location)`, both before and after this fix.

**New findings, recorded and not acted on.** 🟠 B2.28: GO! sets the global `center` to the movie centre without redrawing, so the next redraw, including the switch back to Explore, moves the view there. 🟡 O3.7: for the same reason as the correction above, the Explore case's own write to the real-part readout is overwritten at once by the redraw. 🟡 S3.6: every switch of mode recomputes a frame that is already on screen, only so that `show_frame` can swap the callbacks. No other new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.16 — movie settings</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: `go_button_callback`, GO!'s nested callback in `mandelbrot_gui`. It set `zoom_frac = 10^(-15 / 1800)` and `n_zooms = 50` itself, and its `parfor` loop made frame `k` `zoom_frac^(k - 1) * initial_width` wide, from the launch width 5. So the two movie boxes, whose callbacks B2.13 wired to the figure's `zoom_exponent` and `movie_seconds`, changed nothing, and neither did the view: after B2.15 kept the view's width across a switch of mode, GO! still started at width 5 wherever the user had zoomed to. Every press rendered the same 50 frames, a zoom of `10^(15 × 49 / 1800)`, about `10^0.41`, in 1.67 s of movie.

**What the settings mean now.** The zoom-level box follows the label `10^`, so I read it, as B2.13 did, as the movie's whole zoom, a power of ten, and the movie-time box as the movie's length in seconds. The movie has `round(movie_seconds × 30)` frames, which is how long it plays at its 30 frames per second. Its first frame is the view's width, the global `width`, the frame on screen when GO! is pressed. B2.15 keeps that width across the switch to Movie, and Movie mode no longer zooms on a click, so the frame on screen in Movie mode is the frame the movie starts from, which is what the user sees and can judge. `initial_width` would have thrown the user's zoom away, as the old Explore switch did. Each frame after the first is the same fraction of the width before, `10^(-zoom_exponent / (n - 1))`, so the last of the `n` frames is exactly `10^zoom_exponent` times narrower than the first: the zoom is counted from the first frame to the last, over `n - 1` steps. The centre is the movie centre B2.7 set up, unchanged, and GO! still writes it to `center` (B2.28, untouched). I kept 30 frames per second, the rate GO! and `mandelbrot.m` already write, since nothing argued for another; it is now one constant, `movie_frame_rate`, beside the other launch parameters, which sets both the frame count and the movie's `FrameRate`, so the two cannot disagree.

**The helper.** The schedule is a new function, `movie_widths(start_width, zoom_exponent, movie_seconds, frame_rate)`, which returns the row of frame widths, first frame first, and nothing else. It is a file of its own, at the root, only so that a test can reach it, since the GUI's local and nested functions cannot be called from outside. It computes `zoom_frac.^(0:n - 1) * start_width`, the same expression, element for element, as the old `zoom_frac^(k - 1) * initial_width`, so with the old factor and start it gives bit-for-bit the old widths. GO! calls it once, before the `parfor`, and the loop runs over `1:numel(widths)` and slices `widths(zoom_iter)`. Nothing else in the loop changed.

**Fewer than 2 frames.** A movie of one frame has no zoom, and `n - 1 = 0` would divide by zero, so I chose to refuse it rather than handle it. The movie-time box now refuses a time that gives fewer than 2 frames at 30 per second, under 0.05 s, the way B2.13's boxes refuse anything else: the setting keeps its value, the box goes back to it, and the existing warning `mandelbrot_gui:invalid_movie_time` says what was ignored and why, `must be a finite number giving at least 2 frames at 30 per second, 0.05 s or more`. Its rule is `is_positive_number(value) && round(value * movie_frame_rate) >= 2`, which repeats the helper's frame count in one place. `movie_widths` itself raises `movie_widths:too_few_frames` for fewer than 2 frames, so a setting stored by code rather than through the box fails loudly at GO! rather than writing a broken movie. The zoom-level box keeps B2.13's rule, any finite positive number, so a movie always zooms in.

**The defaults.** I was asked to choose them. B2.13 started the boxes at 15 and 60 s, the values behind the old step, `10^(-15 / 1800)` per frame at 30 per second. Read as settings, those make 1800 frames, 36 times the old 50. At 1100 by 600 one frame takes 0.2 to 0.7 s on one core here (measured at widths 5 to 0.005), and frames narrower than 1e-11, which 15 decades from any width above 1e-4 reaches, take the `double` fallback and pixelate without Advanpix (B2.4). GO! also holds every frame in memory before it writes any, 1.98 MB a frame, so 1800 frames are about 3.6 GB (filed as B2.29). Reproducing the old movie exactly would mean defaults of about 0.408 decades and 1.667 s, which say nothing to a reader of the boxes. So the boxes now start at 0.5 and 2 s: 60 frames, each `10^(-0.5 / 59)`, about 0.9807, times the one before, where the old step was about 0.9810. That keeps the old movie's zoom speed, a quarter of a decade a second, in round numbers, and costs 60 frames against the old 50, so a default GO! press takes roughly as long as the old one did. The boxes show these values, through `setting_string`, as they showed 15 and 60. They are still black on black (B2.24), so on screen they cannot yet be read; that is B2.24's fix, not this one, and B2.24 now says that what it hides is what GO! will do. Q2 lists the choices.

**Call sites, and why the list is exhaustive.** No existing signature changed: `movie_widths` is new, and `go_button_callback` is still called only as the GO! button's `Callback`. `git grep -n -I --untracked -e initial_width -e n_zooms -e zoom_frac -e movie_widths -e movie_frame_rate -e go_button_callback -e zoom_exponent -e movie_seconds` over the tracked and new files, excluding this plan, finds `zoom_exponent` and `movie_seconds` only in `mandelbrot_gui` (the launch, the two boxes and GO!) and in the GUI test, `movie_widths` only in GO!, its own file and its test, and `initial_width` in `mandelbrot_gui` only at its definition and the launch draw, now that GO! no longer uses it. `n_zooms` and `zoom_frac` remain only in `mandelbrot.m`, whose movie keeps its own fixed 50 frames from `initial_width`, untouched. That script has no boxes, and Q3 is to delete it, so I did not move it onto the helper. `which('movie_widths', '-all')` was empty before the file was added, so the name shadows nothing. The README is a title only. No ancestral or excluded directory remains (O1.1).

**Headers.** `mandelbrot_gui`'s help now says what GO! renders: `round(movie_seconds * 30)` frames from the view's width, the last `10^zoom_exponent` times narrower, through `MOVIE_WIDTHS`. The zoom-level and movie-time entry gives the defaults, 0.5 and 2, what they make, the 0.05 s floor, and the cost of a long movie. The `width` global is read by GO! as the movie's first width, and the two application-data entries are read by GO!, with their new launch values. `MOVIE_WIDTHS` joins its See also. `movie_widths.m` has the exemplar's header shape. The GUI test's header says the frame widths are tested by `TEST_MOVIE_WIDTHS`, and `mandelbrot_test_case`'s See also lists the new class. Every touched line is 100 characters or fewer, with LF line endings.

**Evidence, the real GUI.** A scratch runner outside the repo made an empty scratch folder the current folder, so the movie landed there, put the repo on the path, and set the root default `WindowStyle` to `'normal'` for the run, restoring this user's `'docked'` afterwards. To see the exact width of every frame GO! renders, it also put first on the path a scratch `generate_frame` that calls a verbatim copy of the repo's `generate_frame.m`, saved as `generate_frame_real.m`, and saves each call's width and map to a scratch log folder; the pool's workers inherit the path. It launched `mandelbrot_gui` and hid the figure, clicked once at the frame's centre through `WindowButtonDownFcn`, so the view's width is 0.5, not `initial_width`, and switched to Movie through the mode group's `SelectionChangedFcn`. It printed both boxes and their settings, typed `0.04` into the movie-time box, then `1` and `0.2`, cleared the log and pressed GO! through its `Callback`. It read the movie with `VideoReader` from the scratch folder, sorted the logged widths, compared them with `start × factor^(k-1)` for `factor = 10^(-1/5)`, recomputed each frame with `generate_frame_real` at that width and coloured it with the movie's `cmap`, and compared every recomputed frame with every decoded one by mean absolute difference, since MPEG-4 is lossy. Then it deleted the movie and the log and closed the pool with `delete(gcp('nocreate'))`. With the fix, R2024a, verbatim (a startup warning from this user's own path is left out, and the scratch folder's full path in the first two lines is cut):

```
cwd ...\scratchpad\b216\run; movie.mp4 present before: 0
generate_frame resolves to ...\scratchpad\b216\shadow\generate_frame.m
launch: width 5, centre -0.84001875175259+0.224304941677271i
after a click: width 0.5, centre -0.83774395648416411+0.22658146315245639i
Movie: zoom box "0.5" visible on, time box "2" visible on; appdata zoom_exponent 0.5, movie_seconds 2
default schedule: 60 frames
typed 0.04: mandelbrot_gui:invalid_movie_time: Ignored "0.04": the movie time, in seconds, must be a finite number giving at least 2 frames at 30 per second, 0.05 s or more; kept 2.; movie_seconds 2, box "2"
typed 1 and 0.2: zoom_exponent 1, movie_seconds 0.2
GO!: 21.4 s
movie.mp4: 6 frames, 1100x600, 30 frames per second, 0.2 s
generate_frame calls during GO!: 6
  frame 1: width 0.5, start*factor^(k-1) 0.5, rel. diff 0
  frame 2: width 0.31547867224009662, start*factor^(k-1) 0.31547867224009662, rel. diff 0
  frame 3: width 0.19905358527674863, start*factor^(k-1) 0.19905358527674863, rel. diff 0
  frame 4: width 0.12559432157547901, start*factor^(k-1) 0.12559432157547901, rel. diff 0
  frame 5: width 0.079244659623055672, start*factor^(k-1) 0.079244659623055672, rel. diff 0
  frame 6: width 0.050000000000000003, start*factor^(k-1) 0.050000000000000003, rel. diff 0
logged widths isequal to movie_widths(start, 1, 0.2, 30): 1; last/first 0.10000000000000001 (10^-1 = 0.10000000000000001)
movie centre -0.83774395648416411+0.22658146315245639i, = view centre 1
logged map k isequaln to a direct generate_frame at start*factor^(k-1): [true true true true true true]
mean |recomputed frame k - decoded frame j|, grey levels (rows k, columns j):
    3.3000   38.9000   46.5000   46.3000   59.6000   75.7000
   39.7000    4.4000   42.4000   45.3000   57.1000   76.9000
   45.4000   42.7000    5.2000   37.7000   50.6000   69.7000
   45.9000   45.6000   39.6000    5.0000   45.4000   65.5000
   58.1000   56.9000   51.2000   43.8000    5.5000   55.8000
   73.6000   75.9000   70.3000   64.4000   55.5000    6.4000

decoded frame that best matches recomputed frame k: [1 2 3 4 5 6]
movie.mp4 deleted: 1
Parallel pool using the 'Processes' profile is shutting down.
pool closed: 1
```

GO! rendered exactly 6 frames, `round(0.2 × 30)`, at 1100 by 600, the resolution, at 30 frames per second, starting at the view's width 0.5 and ending at 0.05, a tenth of it. Every width is exactly `0.5 × 10^(-1/5)^(k-1)`, with no rounding difference at all, and the map rendered at each is the one a direct call gives. Each decoded frame is closest to the recomputed frame of the same index, at 3 to 6 grey levels of coding loss, against 38 or more to any other, so the frames are written in order. The `0.04` entry was refused. The 21 s include starting the pool. A first run clicked 30% across and 40% down instead, which put the centre outside the set, where the two narrowest frames are a single colour and match each other equally; the runner was moved to the centre click, and the widths were the same exact powers in that run too.

**The same runner on HEAD.** I ran it on a `git archive` copy of HEAD outside the repo, with only `movie_widths.m` added so that the runner's own two calls to it work; HEAD's GUI does not call it. Verbatim, from the boxes to the third frame (the other 47 frames continue the same step):

```
Movie: zoom box "15" visible on, time box "60" visible on; appdata zoom_exponent 15, movie_seconds 60
default schedule: 1800 frames
typed 0.04: : ; movie_seconds 0.04, box "0.04"
typed 1 and 0.2: zoom_exponent 1, movie_seconds 0.2
GO!: 25.1 s
movie.mp4: 50 frames, 1100x600, 30 frames per second, 1.667 s
generate_frame calls during GO!: 50
  frame 1: width 5, start*factor^(k-1) 0.5, rel. diff 9
  frame 2: width 4.9049735636343863, start*factor^(k-1) 0.47704773817499696, rel. diff 9.3
  frame 3: width 4.811753131990443, start*factor^(k-1) 0.4551490889957609, rel. diff 9.6
```

With 1 decade and 0.2 s typed, and the view at width 0.5, HEAD still wrote 50 frames from width 5, each 0.98101 times the one before, `10^(-15/1800)`, and it took `0.04` s. Afterwards both scratch folders were empty, and `git status --ignored --short` in the repo shows the five changed or new code files and only the `movie.mp4` that was already there: an ignored, empty file dated before this session, which neither run touched, since VideoWriter wrote into the scratch folder.

**The tests.** New class `tests/test_movie_widths.m`, four tests: the frame count is `round(seconds × rate)` for seven settings, among them 2 s (60), 60 s (1800), 0.05 s (2) and 1.7 s at 24 per second (41); the first width is the start, every width is `start × factor^(k-1)` to within 4 `eps`, the last is `start × 10^-zoom`, and consecutive widths share one ratio, for four settings from 3 frames to 1800; two frames are `[5, 0.5]` for one decade; and 0.04 s, 1/30 s, 0.01 s and 0 raise `movie_widths:too_few_frames`. In `test_mandelbrot_gui`, `zoom_level_and_movie_time_boxes_store_valid_values` now expects the launch values 0.5 and 2 in the settings and the boxes, refuses `0.04` and `0.01` in the movie-time box as well as the six entries both boxes refuse, and takes `0.05`. GO! is still not pressed by any test, for the reasons the GUI test's header gives, so the movie itself is covered by the runner above.

**Golden reference and tests.** The harness calls neither the GUI nor the new helper, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` stays at 46 messages on `mandelbrot_gui.m` and 14 on `tests/test_mandelbrot_gui.m`, and gives none on `movie_widths.m` or `tests/test_movie_widths.m`. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 27
         Errors: 0 (Threshold: 0)
       Warnings: 82 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... ..

Test Summary:
    Total Tests: 112
         Passed: 112
         Failed: 0
     Incomplete: 0
       Duration: 32.2358 seconds testing time.
                 
** Finished test
```

That is B2.15's 108 tests and the four new ones, and two more files for the `check` task with no warnings.

**What else this closes.** Nothing else. B2.28 (GO! moves `center` without redrawing), B3.8 (the GUI movie's single colormap, still `cmap`, as the runner's recomputation used) and O2.7 (the unprompted `movie.mp4` and the missing progress report) are untouched, as are B2.23 (the movie boxes left visible in Explore) and B2.24 (their black-on-black text). The 0.4 Status line no longer says the movie settings do not take effect. Section 2's entry-point row now says what GO! reads. Q2 lists the choices. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings, recorded and not acted on.** 🟠 B2.29: GO! keeps every frame in memory until the loop ends and writes the movie in one call, about 1.98 MB a frame at 1100x600, so a long movie, now that the box sets its length, can run out of memory after minutes of rendering, with nothing written; 60 s is about 3.6 GB, and nothing caps the box. Found by arithmetic, not run. No other new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.21 — root graphics defaults</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line. The first two statements of `mandelbrot.m`, after the help block, were `set(0, 'DefaultFigureWindowStyle', 'normal')` and `set(0, 'DefaultFigureMenu', 'none')`. They set root defaults, so every figure made afterwards in the MATLAB session came out undocked and without a menu bar, and this user's own `'docked'` default was overwritten. `DefaultFigureMenu` is stored as `DefaultFigureMenuBar`, so a run added that field to `get(0, 'Default')` and changed the `WindowStyle` field, as the HEAD runs below show. Closing the script's figure did not undo either. The header described this as current behaviour. The runners of the script in B2.1, B2.5, B2.8 and B2.10 had to put the defaults back by hand afterwards.

**The fix.** Both `set(0, ...)` lines are deleted. The script's `figure` call now passes `'WindowStyle', 'normal'` and `'MenuBar', 'none'` ahead of `'Position'`, under the same one-line comment as `mandelbrot_gui`'s figure, saying why the order matters. The order matters because MATLAB refuses `Position` on a docked figure, as B2.12's log shows: with `WindowStyle` after `Position`, the figure would take the docked default first and come out at the default size, with a warning. In the header, the sentence about the two root defaults is replaced by one saying that the figure sets its own window style and menu bar, so that it keeps its size under a docked default, and that the root defaults are left alone. The sentence that `clear variables` does not clear globals stays.

**Did anything rely on the root defaults?** No. Only two figures were ever made under them, and both now set the two properties themselves: the script's own figure, and the movie's waitbar, whose `figure` call in R2024a's `waitbar.m` already passes `'WindowStyle', 'normal'` and `'MenuBar', 'none'`. The explore callbacks and `show_frame` draw into the current figure and make none. `git grep -n -I -i` over every tracked file except this plan, for `DefaultFigure`, `set(0` and `set(groot`, finds only the commented-out T7 line in `mandelbrot_gui.m`, `set(groot, 'CurrentFigure', ...)` calls in the GUI and the tests, and the new test's own setting and restoring. `figure(` occurs outside `tests/` only in the two entry points, and both set `WindowStyle` before `Position` now. No ancestral or excluded directory remains (O1.1), and the README mentions none of this. No signature changed.

**Evidence, explore mode.** A scratch runner outside the repo prints the root defaults and the field names of `get(0, 'Default')`, clears the globals, and runs `mandelbrot` through a one-line local function, since the script's `clear variables` would otherwise clear the runner's workspace. It lists every new figure with its visibility, window style, menu bar, pointer, pixel position, button-down callback and image count. It compares the 2-D image with a direct `generate_frame` call on the script's globals. Then it sets the figure's `CurrentPoint` to `[150 300]` pixels and `SelectionType` to `'alt'`, calls the installed `WindowButtonDownFcn`, and checks the new width, the new centre against `complex_at_pixel`, and the new frame against `generate_frame`. It compares `get(0, 'Default')` with the copy taken before the run, both after the run and after deleting the figure, and finally puts back any default that differs. I ran it once on a scratch copy of HEAD's root `.m` files and once on the repo, with this user's root default left at `'docked'`. MATLAB R2024a, verbatim, apart from a path warning from this user's `startup`:

```
HEAD: root DefaultFigureWindowStyle before: docked
HEAD: root DefaultFigureMenuBar before: figure
HEAD: root Default fields before: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
HEAD: script ran in 2.81 s, app_mode explore
HEAD: last warning: [] 
HEAD: new figures: 1
HEAD:   figure 1: Name "", Visible on, WindowStyle normal, MenuBar none, ToolBar auto, Pointer crosshair, Position (pixels) [100 100 500 500], has WindowButtonDownFcn 1, images 2
HEAD: root DefaultFigureWindowStyle after run: normal
HEAD: root DefaultFigureMenuBar after run: none
HEAD: root Default fields after run: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle, defaultFigureMenuBar
HEAD: get(0, 'Default') unchanged: 0
HEAD: first frame: size [500 500], equals generate_frame 1
HEAD: alt click at axes pixel [150 201]: width 1e-11 -> 5e-11 (x5), centre moved to -0.8400187517546061+0.224304941678252i: 1
HEAD: after click: size [500 500], equals generate_frame 1
HEAD: get(0, 'Default') unchanged after closing: 0
HEAD: root defaults restored: 1 (WindowStyle docked, MenuBar figure)
```

```
fix: root DefaultFigureWindowStyle before: docked
fix: root DefaultFigureMenuBar before: figure
fix: root Default fields before: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
fix: script ran in 2.83 s, app_mode explore
fix: last warning: [] 
fix: new figures: 1
fix:   figure 1: Name "", Visible on, WindowStyle normal, MenuBar none, ToolBar auto, Pointer crosshair, Position (pixels) [100 100 500 500], has WindowButtonDownFcn 1, images 2
fix: root DefaultFigureWindowStyle after run: docked
fix: root DefaultFigureMenuBar after run: figure
fix: root Default fields after run: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
fix: get(0, 'Default') unchanged: 1
fix: first frame: size [500 500], equals generate_frame 1
fix: alt click at axes pixel [150 201]: width 1e-11 -> 5e-11 (x5), centre moved to -0.8400187517546061+0.224304941678252i: 1
fix: after click: size [500 500], equals generate_frame 1
fix: get(0, 'Default') unchanged after closing: 1
fix: root defaults restored: 1 (WindowStyle docked, MenuBar figure)
```

The figure is the same in both: undocked, no menu bar, 500 by 500 pixels at `[100 100]`, crosshair pointer, first frame drawn and equal to `generate_frame`, and an alt click zooms out by 5, `1 / zoom_rect_frac`, about the point clicked. On HEAD the run changed the root `WindowStyle` default to `'normal'` and added a `MenuBar` default of `'none'`, and both outlived the figure. With the fix, `get(0, 'Default')` is identical before the run, after it, and after the figure is closed.

**Evidence, movie mode.** The movie hides its figure, so I checked it too. I copied HEAD's root `.m` files and the fixed ones into two scratch folders outside the repo, and in both copies only set `app_mode = 'movie'` and `n_zooms = 3`. The same runner ran each with an empty scratch folder as the current folder, so `movie.mp4` landed there, in one session, and shut the pool down at the end. For the movie it reports the file's size, frame count and frame size instead of the click. Verbatim, with the warnings' stack lines and the `startup` path warning cut:

```
pool before: 0
HEAD movie: root DefaultFigureWindowStyle before: docked
HEAD movie: root DefaultFigureMenuBar before: figure
HEAD movie: root Default fields before: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Warning: Width 9.62351e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Warning: Width 9.80995e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Elapsed time is 20.500018 seconds.
HEAD movie: script ran in 24.68 s, app_mode movie
HEAD movie: last warning: [] 
HEAD movie: new figures: 1
HEAD movie:   figure 1: Name "", Visible off, WindowStyle normal, MenuBar none, ToolBar auto, Pointer crosshair, Position (pixels) [100 100 500 500], has WindowButtonDownFcn 0, images 0
HEAD movie: root DefaultFigureWindowStyle after run: normal
HEAD movie: root DefaultFigureMenuBar after run: none
HEAD movie: root Default fields after run: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle, defaultFigureMenuBar
HEAD movie: get(0, 'Default') unchanged: 0
HEAD movie: movie.mp4: 60876 bytes, 3 frames, 500x500
HEAD movie: get(0, 'Default') unchanged after closing: 0
HEAD movie: root defaults restored: 1 (WindowStyle docked, MenuBar figure)
fix movie: root DefaultFigureWindowStyle before: docked
fix movie: root DefaultFigureMenuBar before: figure
fix movie: root Default fields before: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
Warning: Width 9.62351e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Warning: Width 9.80995e-12 is below 1e-11, but the Advanpix Multiprecision Toolbox (mp) is not installed; computing in double precision, so the image will pixelate at this depth. Shown once per session.
Elapsed time is 1.641850 seconds.
fix movie: script ran in 2.61 s, app_mode movie
fix movie: last warning: [] 
fix movie: new figures: 1
fix movie:   figure 1: Name "", Visible off, WindowStyle normal, MenuBar none, ToolBar auto, Pointer crosshair, Position (pixels) [100 100 500 500], has WindowButtonDownFcn 0, images 0
fix movie: root DefaultFigureWindowStyle after run: docked
fix movie: root DefaultFigureMenuBar after run: figure
fix movie: root Default fields after run: defaultFigurePosition, defaultFigurePaperPositionMode, defaultFigureWindowStyle
fix movie: get(0, 'Default') unchanged: 1
fix movie: movie.mp4: 60876 bytes, 3 frames, 500x500
fix movie: get(0, 'Default') unchanged after closing: 1
fix movie: root defaults restored: 1 (WindowStyle docked, MenuBar figure)
Parallel pool using the 'Processes' profile is shutting down.
```

The movie's hidden figure is the same in both, the waitbar was closed by the script as before, and the root defaults are untouched with the fix. HEAD's run took longer only because it started the pool. The two movies decode to identical frames, `isequal` on `read(VideoReader(...))`, size `[500 500 3 3]`. The files differ in 6 bytes, which is where the MP4 header keeps its creation time.

**The test.** New `tests/test_mandelbrot.m` runs the script as it stands, in explore mode on the CPU, through a local function, for the same reason as the runner. Before the run it sets the root default `WindowStyle` to `'docked'`, so that the test checks the same thing on a machine whose default is `'normal'`. It verifies that `get(groot, 'Default')` after the run equals the copy taken just before it, that the run opened exactly one figure, undocked, with no menu bar and `resolution` pixels in size, that both mouse callbacks are installed, and that the image and `depth_map` both equal `generate_frame` for the script's settings. Its teardown restores the 13 globals the script and `show_frame` write, closes every new figure, and makes `get(groot, 'Default')` equal to what it was before the test, removing any default the run added. Movie mode is not run, since it would open a parallel pool and write `movie.mp4` to the current folder. `mandelbrot_test_case`'s `See also` now names it. With this user's root default left at `'docked'`, R2024a, verbatim:

```
root DefaultFigureWindowStyle: docked
Running test_mandelbrot
.
Done test_mandelbrot
__________

                                    Name                                    Passed    Failed    Incomplete    Duration      Details   
    ____________________________________________________________________    ______    ______    __________    ________    ____________

    {'test_mandelbrot/explore_figure_is_its_own_and_root_defaults_stay'}    true      false       false        3.2934     {1x1 struct}

root DefaultFigureWindowStyle after: docked, Default unchanged 1
```

I also ran it with HEAD's `mandelbrot.m` written into the repo from `git show`, and copied the fixed file back afterwards. It failed at the new check, `the root graphics defaults are as the script found them (B2.21)`, with `Extra fields in Actual: 'defaultFigureMenuBar'` and `defaultFigureWindowStyle: 'normal'` where `'docked'` was expected. After that failing run the session's defaults were again `docked` and `figure`, and `get(0, 'Default')` equal to its value before the test, so the teardown puts back what HEAD changed.

**Golden reference and tests.** The harness never calls `mandelbrot.m`, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` gives 6 messages on `mandelbrot.m` before and after. The new test file carries 3, the global-variable warning on each of its three `global` lines, as the other test files do, so the `check` task's total goes from 82 to 85. Every line of the three touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 28
         Errors: 0 (Threshold: 0)
       Warnings: 85 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... ...

Test Summary:
    Total Tests: 113
         Passed: 113
         Failed: 0
     Incomplete: 0
       Duration: 33.4073 seconds testing time.
                 
** Finished test
```

That is B2.16's 112 tests and the new one.

**T7.** The commented-out `% set(0,'DefaultFigureWindowStyle','normal');` in `mandelbrot_gui.m` stays exactly as it is, since its *alternative* verdict is O2.8's to act on. It was copied from the head of `mandelbrot.m`, and the live line it copied is now gone, so no code in the repo uses its session-wide approach any more. I added that to O2.8: T7's prose note can now say that both entry points set `WindowStyle` on their own figure.

**What else this closes.** Nothing else. Section 2's entry-point table now says the script's figure sets its own window style and menu bar and leaves the root defaults alone. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings, recorded and not acted on.** 🟠 B2.30: the script's `clear variables` wipes the caller's workspace, the base workspace when it is run from the prompt. It is not inseparable from this fix, so I left it. Removing the line alone would let the script's own leftovers survive into the next run, among them the movie's `frames`, which the `parfor` loop fills by index. A shorter movie after a longer one would then keep the longer one's last frames: in R2024a, a `parfor (k = 1:3, 0)` loop filling a 5-element leftover by index kept elements 4 and 5. No new organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.22 — readout imaginary part</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line, and it was still there. `explore_mouse_move` read the axes' `CurrentPoint`, a 2-by-3 matrix whose first row is the pointer's x, y and z, and passed the whole matrix to `pixel_to_complex`. That hands it to `complex_at_pixel`, which reads `pixel_coords(1)` and `pixel_coords(2)` by linear index, so it got `coords(1,1)` and `coords(2,1)`, the x of the front and of the back point, both the pointer's x. B1.3 kept that linear indexing on purpose, so as not to change this bug's behaviour. So `imag(location)` and the imaginary readout box were computed from the pointer's x, and did not move when the pointer moved up or down. The real part was right. The zoom rectangle used `coords(1, 1)` and `coords(1, 2)` and was right too. `explore_click` already took `pixel_coords(1, [1, 2])`, so zooming was unaffected. The function's header and `complex_at_pixel`'s described the old behaviour, and `test_explore_mouse_move` checked only the real part because of it.

**The fix.** `explore_mouse_move` now calls `pixel_to_complex(coords(1, 1:2))`, as `explore_click` does. Its header now says that the pointer position is `CurrentPoint(1, 1:2)`, so that the imaginary part follows the pointer's y.

**The contract, and why validation.** I also made `complex_at_pixel` refuse a matrix, so that this cannot happen again unnoticed. Its first statement is now a check: if `pixel_coords` does not have exactly two elements, it raises the error `complex_at_pixel:not_two_elements`, whose message names the size it got and says to pass `CurrentPoint(1, 1:2)`. The check comes before the `mp` conversion, so a bad call warns about nothing first. Without it, the next caller to pass a whole `CurrentPoint` would again get a plausible scalar, silently. The test is on the element count only, so `[x y]` and `[x; y]` are both accepted, and the column case behaves as before. Whether to accept only a row, or to validate the other arguments too, is left to O2.4's `arguments` blocks, as O2.6's log already decided for the column case. `pixel_to_complex` passes its argument through unchanged, so it refuses the same inputs with the same error. Its header and `complex_at_pixel`'s now say that `pixel_coords` is `CurrentPoint(1, 1:2)` with exactly two elements, and `complex_at_pixel`'s prose says what is refused and why, in place of the sentence about reading the first column.

**Call sites, and why the list is exhaustive.** The signature did not change, but the new check could break a caller that passed anything other than two elements, so I checked every one. `grep -rn -I` over the whole working tree, `.git/` and this plan excluded, for `complex_at_pixel` and `pixel_to_complex`, which finds identifiers and quoted strings alike. `pixel_to_complex` is called by `explore_click.m` (`pixel_coords(1, [1, 2])`, 1-by-2), `explore_mouse_move.m` (now `coords(1, 1:2)`), `tools/golden_harness.m`'s `pixel_checksum` (`pts(k, :)`, rows of a 4-by-2 matrix) and `tests/test_pixel_coordinates.m` (`pixels(k, :)` of an n-by-2 matrix, `[3, 4]`, and `resolution`). `complex_at_pixel` is called by `pixel_to_complex.m` and by tests only: `test_pixel_coordinates.m` (`pixels(k, :)`, `[col, row]`, `(resolution + 1) / 2`, `position`, all 1-by-2), and `test_explore_click.m`, `test_explore_mouse_move.m` and `test_mandelbrot_gui.m`, each with `pixel`, which is `CurrentPoint(1, 1:2)`. No committed test passed a 2-by-3 shape to show the old behaviour; O2.3's scratch test that did was never committed. Neither name appears in `feval`, `str2func` or any other string. No ancestral or excluded directory remains (O1.1), and the README names neither. The `location` global, which this fix changes, is otherwise read only by `mandelbrot_gui`'s Explore case, for the real-part box, which is unaffected.

**Evidence, the real GUI.** A scratch runner outside the repo launches `mandelbrot_gui` and hides its figure. It then sets the figure's `CurrentPoint` to four points, 70% across and 80% up the frame, 20% across and 30% up, the middle, and 90% across and 10% up, and calls the installed `WindowButtonMotionFcn` each time. At each point it prints the axes pixel, `location`, both box strings, `imag(complex_at_pixel(cp(1, 1:2), ...))`, and the value taken from x, `imag(complex_at_pixel([cp(1,1) cp(2,1)], ...))`. It also prints whether `location` equals `complex_at_pixel(cp(1, 1:2), ...)` exactly, and whether each box is within half a pixel spacing of its part of it. I ran it once before the edit, on HEAD, and once after. MATLAB R2024a, verbatim, apart from a path warning from this user's `startup`:

```
HEAD: launched, resolution [1100 600], width 5, center -0.84001875175259+0.224304941677271i
HEAD: pixel [771.000 120.000]: location 0.1631659616-1.917901766i; boxes "0.163" "-1.918"; imag(complex_at_pixel(cp(1,1:2))) 1.046129, from x -1.917902; location == right 0, real box ok 1, imag box ok 0
HEAD: pixel [221.000 420.000]: location -2.339108834+0.5862718562i; boxes "-2.339" "0.586"; imag(complex_at_pixel(cp(1,1:2))) -0.319784, from x 0.586272; location == right 0, real box ok 1, imag box ok 0
HEAD: pixel [551.000 300.000]: location -0.8377439565-0.9162323174i; boxes "-0.838" "-0.916"; imag(complex_at_pixel(cp(1,1:2))) 0.226581, from x -0.916232; location == right 0, real box ok 1, imag box ok 0
HEAD: pixel [991.000 540.000]: location 1.16407588-2.919571216i; boxes "1.164" "-2.920"; imag(complex_at_pixel(cp(1,1:2))) -0.866149, from x -2.919571; location == right 0, real box ok 1, imag box ok 0
```

```
fix: launched, resolution [1100 600], width 5, center -0.84001875175259+0.224304941677271i
fix: pixel [771.000 120.000]: location 0.1631659616+1.046129194i; boxes "0.163" "1.046"; imag(complex_at_pixel(cp(1,1:2))) 1.046129, from x -1.917902; location == right 1, real box ok 1, imag box ok 1
fix: pixel [221.000 420.000]: location -2.339108834-0.3197836909i; boxes "-2.339" "-0.320"; imag(complex_at_pixel(cp(1,1:2))) -0.319784, from x 0.586272; location == right 1, real box ok 1, imag box ok 1
fix: pixel [551.000 300.000]: location -0.8377439565+0.2265814632i; boxes "-0.838" "0.227"; imag(complex_at_pixel(cp(1,1:2))) 0.226581, from x -0.916232; location == right 1, real box ok 1, imag box ok 1
fix: pixel [991.000 540.000]: location 1.16407588-0.8661488449i; boxes "1.164" "-0.866"; imag(complex_at_pixel(cp(1,1:2))) -0.866149, from x -2.919571; location == right 1, real box ok 1, imag box ok 1
```

On HEAD every imaginary box showed the value taken from x, 0.91 to 2.96 away from the right one, on a frame 2.73 tall, while the real boxes were right. With the fix both boxes are right at all four points, and `location` equals `complex_at_pixel(cp(1, 1:2), ...)` exactly. The real parts and the real boxes are character for character the same in both runs.

**The tests.** In `test_explore_mouse_move`, `check_move` now also verifies `imag(location)` against `complex_at_pixel` at the pointer's pixel, exactly. The header's caveat that the imaginary part is B2.22's is replaced by a sentence saying that both parts must equal it. The live boxes were already checked against `imag(location)`, so they now pin the right number too. In `test_pixel_coordinates`, a new test, `only_two_elements_are_taken`, run on the class's three frames, checks that the core and the wrapper both raise `complex_at_pixel:not_two_elements` for a 2-by-3 `CurrentPoint`-shaped matrix, its 2-by-2 left half, a scalar, an empty array and a 1-by-3 row. It then checks that one pixel further down from `CurrentPoint(1, 1:2)` gives a smaller imaginary part and the same real part. The class header now states the two-element contract. To show that the mouse-move test catches the bug, I ran it on two scratch copies of the repo outside it. With HEAD's `explore_mouse_move.m` and HEAD's `complex_at_pixel.m`, all six cases failed, with 18 verification failures, every one at the new imaginary-part line; for example, `none readout, width 3, pointer at pixel [15 11]` had actual `0.382051282051282` and expected `0.587179487179487`. The real part still passed there. With HEAD's `explore_mouse_move.m` and the new `complex_at_pixel.m`, all six failed with `complex_at_pixel:not_two_elements`, so the check catches the old caller. With the fix all pass.

**Golden reference and checks.** The harness's `pixel_checksum` passes 1-by-2 rows, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `check_stage1` with an empty rename map, against the HEAD copy, returned 1 for `pixel_to_complex.m`, so it changed in comments only. `checkcode` before → after: `explore_mouse_move.m` 1 → 1, `complex_at_pixel.m` 0 → 0, `pixel_to_complex.m` 1 → 1, `tests/test_explore_mouse_move.m` 3 → 3, `tests/test_pixel_coordinates.m` 3 → 3. Every line of the five touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 28
         Errors: 0 (Threshold: 0)
       Warnings: 85 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... ......

Test Summary:
    Total Tests: 116
         Passed: 116
         Failed: 0
     Incomplete: 0
       Duration: 33.1762 seconds testing time.
                 
** Finished test
```

That is B2.21's 113 tests and the new test's three cases.

**What else this closes.** Nothing else. B3.1, the wrapper's write of an `mp` centre to the global, is untouched. Section 2's entry-point table now says that the GUI's imaginary readout is taken from the pointer's y. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. No new organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.23 — movie controls on return to Explore</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found it by name, not by line, and it was still there, slightly larger than recorded. The Movie case of `set_app_mode` in `mandelbrot_gui` made eight changes. It showed the `Set Center:` label, GO! and the zoom-level and movie-time boxes, hid the `Position:` label, and turned both centre boxes into edit boxes with `enter_x_callback` and `enter_y_callback` as their callbacks. The Explore case undid only four of them: it hid GO! and `Set Center:`, showed `Position:`, and set both boxes' `Style` back to `text`. It left the zoom-level and movie-time boxes on screen, as recorded. It also left the two enter callbacks on the readouts, which the plan had not noted. Separately, the `10^` label in front of the zoom-level box was created without `'Visible', 'off'`. So it was on screen from launch in Explore mode, labelling a hidden box, and the Movie case never touched it.

**The fix.** Both cases now call one new nested helper, `set_movie_controls(in_movie)`, so the two directions sit side by side and cannot drift apart again. With `true`, it shows the five movie-only controls together, `[set_center_text, go_button, zoom_level_text, zoom_level, movie_time]`, and hides `Position:`. It also sets each centre box's `Style` to `edit` and its `Callback` to its enter callback. With `false` it does the exact inverse: it hides the same five, shows `Position:`, and sets each box back to `text` with an empty `Callback`, the launch value. The rest of each case is unchanged. Movie still sets the movie centre and writes it into the boxes, and Explore still writes the real-part readout and redraws. The boxes are still reached through `uicontrol(show_x_center)` and `uicontrol(show_y_center)`, as before, because that call also moves keyboard focus and changing focus was not part of this item. It now runs once per box per switch rather than up to twice. The `10^` label is now created with `'Visible', 'off'`, like the other movie-only controls. I judged it a movie control because its only job is to label the zoom-level box, and the header already says that box follows the label; Q2 lists that choice. Nothing was moved, recoloured or resized. The header's Explore / Movie paragraph now says that Explore hides every control Movie shows, and names them.

**Call sites, and why the list is exhaustive.** No signature changed. I ran `grep -rn -I` over the whole working tree, leaving out `.git/` and this plan, for `set_movie_controls`, `zoom_level_text`, `set_center_text`, `current_center_text`, `enter_x_callback`, `enter_y_callback`, `'10^`, `Set Center` and `Position:'`. Apart from the new test, the only hits are in `mandelbrot_gui.m`: its header, its constructors, its commented-out `Units` lines (left as they are) and the new helper. `set_app_mode` is the only code that changes these controls' `Visible`, `Style` or `Callback`; `fit_figure_to_frame`, `show_frame` and the explore callbacks do not touch them. `which('set_movie_controls', '-all')` is empty, so the nested name shadows nothing. No ancestral or excluded directory remains (O1.1), and the README names none of these controls.

**Evidence, the real GUI.** A scratch runner outside the repo launches `mandelbrot_gui`, hides its figure, and collects all 22 `uicontrol`s under it once. It records each one's `Visible`, `Style`, `Callback` (as text) and `String` three times: at launch, after selecting Movie, and after selecting Explore again. Each switch goes through the group's `SelectionChangedFcn` with a synthetic event, as the tests do, followed by a `drawnow`. It prints the three states side by side, keyed by the control's position, and then lists every control whose state after Explore differs from its launch state. MATLAB R2024a output follows, verbatim except for one path warning from this user's `startup`. On HEAD:

```
control            | launch                             | movie                              | explore again                     
[930 10]           | off pushbutton cb=mandelbrot_gui/go_button_callback "GO!" | on pushbutton cb=mandelbrot_gui/go_button_callback "GO!" | off pushbutton cb=mandelbrot_gui/go_button_callback "GO!"
[980 10]           | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU" | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU" | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU"
[840 30]           | on text cb= "Set Max Depth:"       | on text cb= "Set Max Depth:"       | on text cb= "Set Max Depth:"      
[850 10]           | on edit cb=mandelbrot_gui/enter_max_depth "" | on edit cb=mandelbrot_gui/enter_max_depth "" | on edit cb=mandelbrot_gui/enter_max_depth ""
[760 30]           | on text cb= "Set Color Levels:"    | on text cb= "Set Color Levels:"    | on text cb= "Set Color Levels:"   
[770 10]           | on edit cb=mandelbrot_gui/enter_color_levels "50" | on edit cb=mandelbrot_gui/enter_color_levels "50" | on edit cb=mandelbrot_gui/enter_color_levels "50"
[620 30]           | on text cb= "Set Colormap:"        | on text cb= "Set Colormap:"        | on text cb= "Set Colormap:"       
[640 10]           | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}" | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}" | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}"
[540 30]           | on text cb= "Set Resolution:"      | on text cb= "Set Resolution:"      | on text cb= "Set Resolution:"     
[560 10]           | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}" | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}" | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}"
[235 10]           | off edit cb=mandelbrot_gui/set_movie_time "2" | on edit cb=mandelbrot_gui/set_movie_time "2" | on edit cb=mandelbrot_gui/set_movie_time "2"
[195 10]           | off edit cb=mandelbrot_gui/set_zoom_level "0.5" | on edit cb=mandelbrot_gui/set_zoom_level "0.5" | on edit cb=mandelbrot_gui/set_zoom_level "0.5"
[170 10]           | on text cb= "10^ "                 | on text cb= "10^ "                 | on text cb= "10^ "                
[280 35]           | off text cb= "Set Center:"         | on text cb= "Set Center:"          | off text cb= "Set Center:"        
[367 10]           | on text cb= "+  i"                 | on text cb= "+  i"                 | on text cb= "+  i"                
[280 35]           | on text cb= "Position:"            | off text cb= "Position:"           | on text cb= "Position:"           
[400 10]           | on text cb= "-1.144"               | on edit cb=mandelbrot_gui/enter_y_callback "0.224304941677271" | on text cb=mandelbrot_gui/enter_y_callback "-1.144"
[288 10]           | on text cb= "-3.345"               | on edit cb=mandelbrot_gui/enter_x_callback "-0.84001875175259" | on text cb=mandelbrot_gui/enter_x_callback "-3.345"
[80 55]            | on radiobutton cb= "smooth"        | on radiobutton cb= "smooth"        | on radiobutton cb= "smooth"       
[5 55]             | on radiobutton cb= "bright"        | on radiobutton cb= "bright"        | on radiobutton cb= "bright"       
[80 10]            | on radiobutton cb= "Movie"         | on radiobutton cb= "Movie"         | on radiobutton cb= "Movie"        
[5 10]             | on radiobutton cb= "Explore"       | on radiobutton cb= "Explore"       | on radiobutton cb= "Explore"      

launch vs explore-again differences: 4
  [235 10]: launch {off edit cb=mandelbrot_gui/set_movie_time "2"} / again {on edit cb=mandelbrot_gui/set_movie_time "2"}
  [195 10]: launch {off edit cb=mandelbrot_gui/set_zoom_level "0.5"} / again {on edit cb=mandelbrot_gui/set_zoom_level "0.5"}
  [400 10]: launch {on text cb= "-1.144"} / again {on text cb=mandelbrot_gui/enter_y_callback "-1.144"}
  [288 10]: launch {on text cb= "-3.345"} / again {on text cb=mandelbrot_gui/enter_x_callback "-3.345"}
```

With the fix, the same runner:

```
control            | launch                             | movie                              | explore again                     
[930 10]           | off pushbutton cb=mandelbrot_gui/go_button_callback "GO!" | on pushbutton cb=mandelbrot_gui/go_button_callback "GO!" | off pushbutton cb=mandelbrot_gui/go_button_callback "GO!"
[980 10]           | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU" | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU" | on checkbox cb=mandelbrot_gui/set_gpu_mode "GPU"
[840 30]           | on text cb= "Set Max Depth:"       | on text cb= "Set Max Depth:"       | on text cb= "Set Max Depth:"      
[850 10]           | on edit cb=mandelbrot_gui/enter_max_depth "" | on edit cb=mandelbrot_gui/enter_max_depth "" | on edit cb=mandelbrot_gui/enter_max_depth ""
[760 30]           | on text cb= "Set Color Levels:"    | on text cb= "Set Color Levels:"    | on text cb= "Set Color Levels:"   
[770 10]           | on edit cb=mandelbrot_gui/enter_color_levels "50" | on edit cb=mandelbrot_gui/enter_color_levels "50" | on edit cb=mandelbrot_gui/enter_color_levels "50"
[620 30]           | on text cb= "Set Colormap:"        | on text cb= "Set Colormap:"        | on text cb= "Set Colormap:"       
[640 10]           | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}" | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}" | on popupmenu cb=mandelbrot_gui/set_color_map "{13 entries}"
[540 30]           | on text cb= "Set Resolution:"      | on text cb= "Set Resolution:"      | on text cb= "Set Resolution:"     
[560 10]           | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}" | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}" | on popupmenu cb=mandelbrot_gui/set_resolution "{6 entries}"
[235 10]           | off edit cb=mandelbrot_gui/set_movie_time "2" | on edit cb=mandelbrot_gui/set_movie_time "2" | off edit cb=mandelbrot_gui/set_movie_time "2"
[195 10]           | off edit cb=mandelbrot_gui/set_zoom_level "0.5" | on edit cb=mandelbrot_gui/set_zoom_level "0.5" | off edit cb=mandelbrot_gui/set_zoom_level "0.5"
[170 10]           | off text cb= "10^ "                | on text cb= "10^ "                 | off text cb= "10^ "               
[280 35]           | off text cb= "Set Center:"         | on text cb= "Set Center:"          | off text cb= "Set Center:"        
[367 10]           | on text cb= "+  i"                 | on text cb= "+  i"                 | on text cb= "+  i"                
[280 35]           | on text cb= "Position:"            | off text cb= "Position:"           | on text cb= "Position:"           
[400 10]           | on text cb= "-1.144"               | on edit cb=mandelbrot_gui/enter_y_callback "0.224304941677271" | on text cb= "-1.144"              
[288 10]           | on text cb= "-3.345"               | on edit cb=mandelbrot_gui/enter_x_callback "-0.84001875175259" | on text cb= "-3.345"              
[80 55]            | on radiobutton cb= "smooth"        | on radiobutton cb= "smooth"        | on radiobutton cb= "smooth"       
[5 55]             | on radiobutton cb= "bright"        | on radiobutton cb= "bright"        | on radiobutton cb= "bright"       
[80 10]            | on radiobutton cb= "Movie"         | on radiobutton cb= "Movie"         | on radiobutton cb= "Movie"        
[5 10]             | on radiobutton cb= "Explore"       | on radiobutton cb= "Explore"       | on radiobutton cb= "Explore"      

launch vs explore-again differences: 0
```

On HEAD, four controls differed from their launch state after Explore: the two movie boxes were still on screen, and both readouts still had the enter callbacks. HEAD's `10^` label was also on screen, both at launch and after Explore. With the fix, all 22 controls return to their launch state, and the `10^` label is shown only in Movie mode. The only difference I expected was the readouts' text, which follows the pointer and the view. Headless, the pointer stays in the same place and the view is kept (B2.15), so the readouts came back character for character too, `-3.345` and `-1.144`. Movie mode looks the same as on HEAD.

**The test.** A new test in `tests/test_mandelbrot_gui.m`, `explore_after_movie_restores_the_launch_controls`, does what the runner does, through the same `start_gui` and `select_button` helpers. A new local function, `control_states`, records each control's `Visible`, `Style`, `Callback` as text and `String`. The test checks that at launch the five movie-only controls are hidden and `Position:` is shown. It checks that in Movie mode the five are shown, `Position:` is hidden and both centre boxes are edit boxes. After Explore it checks every control's state against launch, one verification per control. It leaves the two readouts' text out of that comparison, since that text follows the pointer, but still compares their `Visible`, `Style` and `Callback`. It finds GO! and the two boxes by their callbacks, with `find_control`, and the three labels by their text. To show that it catches the bug, I put HEAD's `mandelbrot_gui.m` in the repo for one run, then restored the fixed copy and confirmed with `cmp` that it was byte-identical. On HEAD's copy the test failed with five verification failures. One was `launch: the movie-only controls hidden`, caused by the `10^` label. The other four were `Explore after Movie`, for the edit boxes at `[235 10]` and `[195 10]` and the text readouts at `[400 10]` and `[288 10]`. With the fix it passes.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` before → after: `mandelbrot_gui.m` 46 → 45, with no new message. Every line of the two touched code files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 28
         Errors: 0 (Threshold: 0)
       Warnings: 85 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... .......

Test Summary:
    Total Tests: 117
         Passed: 117
         Failed: 0
     Incomplete: 0
       Duration: 35.0501 seconds testing time.
                 
** Finished test
```

That is B2.22's 116 tests and the new one.

**What else this closes.** Nothing else. B2.24 (the boxes' black-on-black text), B2.26 (the readout too narrow for deep zoom) and B2.27 (the cut-short labels and the controls drawn over the `Colours` group) are untouched; nothing was moved or restyled. B2.27 now notes that the `10^` label is hidden in Explore mode, so in Explore it no longer covers the group. Section 2's entry-point table says that switching back to Explore restores the launch controls. Q2 lists the `10^` choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None filed. No new organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.24 — control colours</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found it by name, not by line, and it was still there as recorded. In `mandelbrot_gui`, the zoom-level box (`set_zoom_level`) and the movie-time box (`set_movie_time`) were created with `'BackgroundColor', 'black'` and no `ForegroundColor`, so their text took the default, black. Since B2.16 they start with `0.5` and `2`, the values GO! uses, and those could not be seen. The `getframe` capture below shows two empty black boxes after the `10^` label.

**The fix.** I removed `'BackgroundColor', 'black'` from both boxes, so they keep the default colours: black text on a background that reads `[0.94 0.94 0.94]` and that Windows draws white for an edit box. The other four edit boxes in the app already look that way, with no colours set: the colour-levels box, the max-depth box, and the two centre boxes, which become edit boxes in Movie mode. So does every other input, the two menus and GO!. Only the labels, radio buttons and GPU checkbox are white on black, and those are not edit boxes. So black on white was the choice consistent with the rest of the app; white text on black would have made these two the only dark edit boxes. A two-line comment above the boxes says why they carry no colours. Q2 lists the choice. Nothing was moved or resized, and no other property changed.

**Other controls, and why the check is exhaustive.** No signature changed. I ran `grep -rn -I` over the whole working tree, leaving out `.git/`, for `uicontrol`, `BackgroundColor` and `ForegroundColor`. Outside `mandelbrot_gui.m`, the only hits are three tests that make bare text readouts and a comment in `explore_mouse_move.m`; nothing else in the repo makes or recolours a control. In `mandelbrot_gui.m`, colours are set only where controls are created. No callback sets them later, and `set_movie_controls` changes only `Visible`, `Style` and `Callback`. So the colours at launch are the colours in each mode. No ancestral or excluded directory remains (O1.1). The runner below then reads every visible `uicontrol`'s colours in both modes, including the centre boxes after they turn into edit boxes. It found no other low-contrast control, so only these two boxes were changed. Two cases fall outside a check on properties. The first is the mode group: its `ForegroundColor` is `'none'`, but its title is empty, so it draws no text. The second is the GPU checkbox when `canUseGPU()` is false: the system then greys out its text, and this machine has a usable GPU, so I did not see that state.

**Evidence, colours.** A scratch runner outside the repo launches `mandelbrot_gui`, reads every visible `uicontrol` in Explore mode, then selects Movie through the group's `SelectionChangedFcn` with a synthetic event, as the tests do, and reads them again. For each control it prints the WCAG 2 contrast ratio of `ForegroundColor` against `BackgroundColor`, from relative luminance, between 1 (the same) and 21 (black against white). WCAG asks for 4.5:1 for body text, and that is the threshold here. MATLAB R2024a output follows, verbatim except for one path warning from this user's `startup`. HEAD and the fix print the same Explore table, because neither box is shown in Explore mode:

```
Explore mode, visible uicontrols:
position   style        string               foreground         background         contrast
[   5  10] radiobutton  Explore              [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  10] radiobutton  Movie                [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[   5  55] radiobutton  bright               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  55] radiobutton  smooth               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 288  10] text         -3.345               [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 400  10] text         -1.144               [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 280  35] text         Position:            [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 367  10] text         +  i                 [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 560  10] popupmenu    {6 entries}          [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 540  30] text         Set Resolution:      [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 640  10] popupmenu    {13 entries}         [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 620  30] text         Set Colormap:        [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 770  10] edit         50                   [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 760  30] text         Set Color Levels:    [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 850  10] edit         enter_max_depth      [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 840  30] text         Set Max Depth:       [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 980  10] checkbox     GPU                  [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
```

The empty max-depth box is listed by its callback's name. Movie mode on HEAD:

```
Movie mode, visible uicontrols:
position   style        string               foreground         background         contrast
[   5  10] radiobutton  Explore              [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  10] radiobutton  Movie                [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[   5  55] radiobutton  bright               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  55] radiobutton  smooth               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 288  10] edit         -0.84001875175259    [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 400  10] edit         0.224304941677271    [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 367  10] text         +  i                 [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 280  35] text         Set Center:          [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 170  10] text         10^                  [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 195  10] edit         0.5                  [0.00 0.00 0.00] [0.00 0.00 0.00]   1.00
[ 235  10] edit         2                    [0.00 0.00 0.00] [0.00 0.00 0.00]   1.00
[ 560  10] popupmenu    {6 entries}          [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 540  30] text         Set Resolution:      [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 640  10] popupmenu    {13 entries}         [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 620  30] text         Set Colormap:        [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 770  10] edit         50                   [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 760  30] text         Set Color Levels:    [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 850  10] edit         enter_max_depth      [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 840  30] text         Set Max Depth:       [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 980  10] checkbox     GPU                  [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 930  10] pushbutton   GO!                  [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
```

Movie mode with the fix. Only the two rows at `[195 10]` and `[235 10]` differ:

```
Movie mode, visible uicontrols:
position   style        string               foreground         background         contrast
[   5  10] radiobutton  Explore              [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  10] radiobutton  Movie                [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[   5  55] radiobutton  bright               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[  80  55] radiobutton  smooth               [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 288  10] edit         -0.84001875175259    [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 400  10] edit         0.224304941677271    [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 367  10] text         +  i                 [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 280  35] text         Set Center:          [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 170  10] text         10^                  [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 195  10] edit         0.5                  [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 235  10] edit         2                    [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 560  10] popupmenu    {6 entries}          [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 540  30] text         Set Resolution:      [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 640  10] popupmenu    {13 entries}         [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 620  30] text         Set Colormap:        [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 770  10] edit         50                   [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 760  30] text         Set Color Levels:    [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 850  10] edit         enter_max_depth      [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
[ 840  30] text         Set Max Depth:       [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 980  10] checkbox     GPU                  [1.00 1.00 1.00] [0.00 0.00 0.00]  21.00
[ 930  10] pushbutton   GO!                  [0.00 0.00 0.00] [0.94 0.94 0.94]  18.38
```

On HEAD the two movie boxes were at 1:1, the lowest ratio there is. With the fix, every visible control in both modes is at 18.38:1 or more.

**Evidence, pixels.** The same runner then makes the figure visible in Movie mode and takes a `getframe`. For each edit box, it takes the pixels inside the border, 3 pixels in from each edge, and finds the colour most of them share, which is the background as drawn. It then counts the pixels that differ from that colour by more than 0.25 in any channel, which is the text. The empty max-depth box is the control case and should count 0. Verbatim, HEAD:

```
edit enter_max_depth      [850 10] String ""                 rendered bg [1.00 1.00 1.00],   0 of 576 interior pixels differ from it by >0.25
edit enter_color_levels   [770 10] String "50"               rendered bg [1.00 1.00 1.00],  57 of 576 interior pixels differ from it by >0.25
edit set_movie_time       [235 10] String "2"                rendered bg [0.00 0.00 0.00],   0 of 216 interior pixels differ from it by >0.25
edit set_zoom_level       [195 10] String "0.5"              rendered bg [0.00 0.00 0.00],   0 of 216 interior pixels differ from it by >0.25
edit enter_y_callback     [400 10] String "0.224304941677271" rendered bg [1.00 1.00 1.00], 248 of 576 interior pixels differ from it by >0.25
edit enter_x_callback     [288 10] String "-0.84001875175259" rendered bg [1.00 1.00 1.00], 252 of 576 interior pixels differ from it by >0.25
```

With the fix:

```
edit enter_max_depth      [850 10] String ""                 rendered bg [1.00 1.00 1.00],   0 of 576 interior pixels differ from it by >0.25
edit enter_color_levels   [770 10] String "50"               rendered bg [1.00 1.00 1.00],  57 of 576 interior pixels differ from it by >0.25
edit set_movie_time       [235 10] String "2"                rendered bg [1.00 1.00 1.00],  25 of 216 interior pixels differ from it by >0.25
edit set_zoom_level       [195 10] String "0.5"              rendered bg [1.00 1.00 1.00],  58 of 216 interior pixels differ from it by >0.25
edit enter_y_callback     [400 10] String "0.224304941677271" rendered bg [1.00 1.00 1.00], 248 of 576 interior pixels differ from it by >0.25
edit enter_x_callback     [288 10] String "-0.84001875175259" rendered bg [1.00 1.00 1.00], 252 of 576 interior pixels differ from it by >0.25
```

On HEAD, the two movie boxes held `0.5` and `2` but drew no pixel that differs from their black background, the same as the empty box. With the fix they are drawn white, like the other edit boxes, and their text covers 58 and 25 pixels. I also looked at the bottom 96 rows of both captures, enlarged three times. On HEAD the boxes after `10^` are empty black rectangles; with the fix they read `0.5` and `2`. The four other edit boxes are drawn the same in both captures.

**The test.** A new test in `tests/test_mandelbrot_gui.m`, `every_visible_control_is_readable`, launches the GUI with `start_gui`. It selects Explore mode and then Movie mode with `select_button`, each followed by a `drawnow`. In each mode it checks every visible `uicontrol`: the contrast of `ForegroundColor` against `BackgroundColor` must be at least 4.5:1, one verification per control. Two new local functions compute the ratio from the WCAG 2 formulas, `contrast_ratio` and `relative_luminance`. To show that it catches the bug, I put HEAD's `mandelbrot_gui.m` in the repo for one run, then restored the fixed copy and confirmed with `cmp` that it was byte-identical. On HEAD's copy the test failed with exactly two verification failures, `Movie: the edit at [235 10]` and `Movie: the edit at [195 10]`. With the fix it passes.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode` before → after: `mandelbrot_gui.m` 45 → 45 and `tests/test_mandelbrot_gui.m` 15 → 15. Every line of the two touched code files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, finished both tasks with no error, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 28
         Errors: 0 (Threshold: 0)
       Warnings: 85 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... ........

Test Summary:
    Total Tests: 118
         Passed: 118
         Failed: 0
     Incomplete: 0
       Duration: 36.8547 seconds testing time.
                 
** Finished test
```

That is B2.23's 117 tests and the new one.

**What else this closes.** Nothing else. B2.26 (the readout too narrow for deep zoom) and B2.27 (the cut-short labels and the controls drawn over the `Colours` group) are untouched; nothing was moved or resized. Both captures still show them: `Set Resolution:`, `Set Color Levels:` and `Set Max Depth:` read `Set`, `Set Color` and `Set Max`, and both centre boxes cut off their text. Section 2's entry-point table now says that the boxes' text shows. Q2 lists the colour choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** One, filed as 🟡 O3.8: the `figure` call in `mandelbrot_gui` passes `'Color', 'k'` twice. It is harmless, and a cleanup rather than a bug, so I left it. No new bug or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.25 — colour levels</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found it by name, not by line, and it was still there as recorded. `show_frame` installed `escape_colormap(cmap_name, n)` with `n = max(numel(unique(frame(~interior))), 1)`, the number of distinct escape depths, and drew the frame with `imagesc`. Its automatic `CLim` is the escape range, and its scaled mapping cuts that range into `n` equal bins. The bins line up with the depths only when the distinct depths are evenly spaced, so wherever an integer depth is missing from the range, and always with log colour, some bins hold two depths and others none. `mandelbrot.m`'s movie passed `hot(n)`, with the same `n`, to `depth_to_rgb`, which rounds each value to the nearest of `n` rows spread over the same range, and has the same mismatch. Running it showed one more thing that the item did not record: the two renderers do not use the same rule. `imagesc` floors into `n` bins, while `depth_to_rgb` rounds onto `n` points, so even with the same colormap the screen and the movie disagreed on many pixels of most frames (`screen==movie` on HEAD, in the table below).

**The choice.** I weighed three options. (a) Rank the distinct depths and give each the next row, histogram-equalised. Every row is used once. But `log(depth + 1)` is monotone, so the ranks are the same with or without log colour: the colour buttons, `bright`, which sets `log_colour`, and `smooth`, would draw the same picture, and a depth's colour would depend on which other depths happen to be in the frame. That would make log colour a no-op, and log colour is the one colour mode the author wrote and the launch default of both entry points. (b) Keep the linear mapping, in which a depth's colour is set by its place in the escape range, and size the colormap from the range, so that no two distinct values can fall in the same row. (c) Give each integer depth one row, and for log colour shape the colormap itself logarithmically. That needs the depths as integers. In log colour, though, `generate_frame` returns `log(depth + 1)`, and `depth_map` and the drawn `CData` hold those values (three tests check that the drawn `CData` is the frame). `generate_frame` is not to change, so (c) would mean recovering the integers with `exp`, or passing `log_colour` to every renderer.

I chose (b), as the most faithful to what the author evidently meant. The colour levels adapt to the frame: the author's comment on the old interior fill read `to make adaptive colour levels work`. Colour is linear in the value `generate_frame` returns, which with log colour is log-spaced, and now every distinct depth is told apart. In linear colour, on a frame where every depth in the range occurs, (b) gives exactly the old length, so the usual picture does not change. At the app's 1100 by 600, B2.8 found all 50 depths at every width it tried. The cost falls on log colour. To keep the two deepest, closest values a row apart, the map needs more rows than there are depths, and most rows between the shallow, widely spaced values stay unused. That is what log spacing means with a finite number of rows, and it costs only colormap length: 195 rows at the default 50 levels when the shallowest escape is 0, falling towards 50 as the zoom deepens.

**The fix.** A new function, `colour_scale.m` (56 lines, root), returns `[n_colours, colour_limits]` for a depth map. Over the sorted distinct non-NaN values, `n_colours` is `ceil(range / min(diff(escapes))) + 1`, or 1 when there are fewer than two. Then no step between rows is larger than the smallest gap, so neighbouring values stay at least a row apart after `depth_to_rgb`'s rounding, and no row can hold two of them. For integer depths the ratio is an exact integer, and `n_colours` is `max - min + 1`. `colour_limits` is the range widened by half a row at each end, `[low - step / 2, high + step / 2]`, with `step = range / (n_colours - 1)`. With those limits, `imagesc`'s scaled rule, `fix((v - c0) / (c1 - c0) * n) + 1`, becomes `floor((v - low) / step + 1/2) + 1`. For every non-negative argument that is `depth_to_rgb`'s `round((v - low) / step) + 1`, so both pick the same row, and each value sits in the middle of its bin, not on an edge.

`show_frame` now calls `colour_scale` once. It installs `escape_colormap(cmap_name, n_colours)` and, after `imagesc`, sets `CLim` to `colour_limits`; the next draw's `imagesc` resets the axes, `CLim` included. `mandelbrot.m`'s movie colours each frame with `hot(colour_scale(frame))`, in place of the inline count. `depth_to_rgb`'s code is unchanged. Its header now says that the number of rows is the caller's choice, and that with `colour_scale`'s number every depth has its own row and the result agrees with `show_frame`. Since its mapping did not change, the header's statement of exact agreement with `mat2im` on NaN-free input stands in full and did not need scoping down. `mandelbrot_gui`'s movie still passes the global `cmap`, the view frame's map, now sized by `colour_scale` of the view frame. Colouring each movie frame with its own map is B3.8, which I left open. `generate_frame` is untouched. The headers were updated in `show_frame` (the colormap paragraph, the `cmap` global and See also), in `depth_to_rgb`, in `mandelbrot.m` (the movie paragraph and the loop comment), and in `mandelbrot_gui` (the colormap-menu entry and See also).

**Call sites, and why the list is exhaustive.** No signature changed, and one function was added. Before the edit, `which('colour_scale', '-all')` was empty. I ran `git grep -n -I` over every tracked file except this plan for `hot(`, `escape_colormap`, `depth_to_rgb`, `colormap(`, `numel(unique(`, `CLim`, `caxis`, `clim` and `CData`. Every place that sizes an escape colormap or colours a frame is in this list:

- `show_frame`: the screen.
- The two movie loops, in `mandelbrot.m` and `mandelbrot_gui.m`.
- `mandelbrot_gui`'s startup `cmap = hot(depth_levels)`, which nothing reads before the first `show_frame` replaces it (B1.4).
- The colormap menu, which redraws through `show_frame`.
- The tests: the `cmap = hot(depth_levels)` fixtures in `test_explore_click` and `test_explore_mouse_move`, which only set a global, then `test_depth_to_rgb` and `test_mandelbrot_gui`.

Nothing in the repo set `CLim` before. The `CData` hits are the overlay in `show_frame` and three tests that read the depth image's `CData`, which is still the frame. No ancestral or excluded directory remains (O1.1), and the README names none of these.

**Evidence, the colours.** I saved HEAD's `show_frame` and `depth_to_rgb` as `old_show_frame` and `old_depth_to_rgb` in a scratch folder outside the repo. A scratch function drew 8 frames on the CPU, each with log colour off and on, at the depth levels shown. They were the harness's three frames, the GUI's centre at widths 5 and 5e-3 at 110 by 60, and the first harness frame at 20, 400 and 2000 levels. Each frame was drawn with the old and the new `show_frame`, in `'movie'` mode, in an invisible, undocked, white figure at six screen pixels per frame pixel, and `getframe` was sampled at the centre of every frame pixel. The movie frame was `im2frame` of `depth_to_rgb` with the movie's map: HEAD's `hot(distinct)`, or the new `hot(colour_scale(frame))`. The script asserts that this is the map `show_frame` installed. The columns:

- `n`: the colormap rows.
- `distinct`: the distinct escape depths.
- `colours`: the distinct 8-bit screen colours among the escapes.
- `shared` and `unused`: the rows holding two or more depths, and none, on screen. They are read by matching each sampled colour to the 8-bit rows, and are `n/a` where two rows have the same 8-bit colour.
- `dtr_shr`: the rows that `depth_to_rgb` gives to two or more depths, read from its exact colours.
- `int_blk`: 1 if every interior pixel is black on screen.
- `esc_blk`: the escaped pixels drawn black on screen.
- `screen==movie`: the pixels whose screen colour equals the movie frame's.

MATLAB R2024a, verbatim:

```
frame          log  impl       n  distinct  colours  shared  unused  dtr_shr   int_blk  esc_blk screen==movie
harness1       0    HEAD      38        38       31       7       7        7         1        0   1414/2400
harness1       0    fix       49        38       38       0      11        0         1        0   2400/2400
harness1       1    HEAD      38        38       24      11      14       11         1        0   2142/2400
harness1       1    fix      190        38       38       0     152        0         1        0   2400/2400
harness2       0    HEAD      46        46       44       2       2        2         1        0   1665/2304
harness2       0    fix       48        46       46       0       2        0         1        0   2304/2304
harness2       1    HEAD      46        46       40       6       6        6         1        0   2086/2304
harness2       1    fix       78        46       46       0      32        0         1        0   2304/2304
harness3       0    HEAD      50        50       50       0       0        0         1        0   1200/1200
harness3       0    fix       50        50       50       0       0        0         1        0   1200/1200
harness3       1    HEAD      50        50       47       3       3        2         1        0    904/1200
harness3       1    fix       61        50       50       0      11        0         1        0   1200/1200
gui_w5         0    HEAD      45        45       43       2       2        2         1        0   3121/6600
gui_w5         0    fix       48        45       45       0       3        0         1        0   6600/6600
gui_w5         1    HEAD      45        45       28      12      17       12         1        0   6579/6600
gui_w5         1    fix      170        45       45       0     125        0         1        0   6600/6600
gui_w5e-3      0    HEAD      50        50       50       0       0        0         1        0   6600/6600
gui_w5e-3      0    fix       50        50       50       0       0        0         1        0   6600/6600
gui_w5e-3      1    HEAD      50        50       44       6       6        6         1        0   4414/6600
gui_w5e-3      1    fix       76        50       50       0      26        0         1        0   6600/6600
harness1_L20   0    HEAD      20        20       20       0       0        0         1        0   2400/2400
harness1_L20   0    fix       20        20       20       0       0        0         1        0   2400/2400
harness1_L20   1    HEAD      20        20       14       4       6        5         1        0   2352/2400
harness1_L20   1    fix       60        20       20       0      40        0         1        0   2400/2400
harness1_L400  0    HEAD      52        52       18      10      34       10         1        0   1914/2400
harness1_L400  0    fix      374        52       52       0     322        0         1        0   2400/2400
harness1_L400  1    HEAD      52        52       33      14      19       16         1        0   2394/2400
harness1_L400  1    fix     1095        52       52     n/a     n/a        0         1       96   2400/2400
harness1_L2000 0    HEAD      54        54       15       7      39        8         1        0   2180/2400
harness1_L2000 0    fix      680        54       54       0     626        0         1        0   2400/2400
harness1_L2000 1    HEAD      54        54       34      16      20       15         1        0   2066/2400
harness1_L2000 1    fix     1205        54       54     n/a     n/a        0         1       96   2400/2400
(shared/unused: on screen, from getframe; dtr_shr: rows shared in depth_to_rgb)
24.1.0.2537033 (R2024a)
```

On HEAD, rows hold two depths on screen in 13 of the 16 cases, up to 16 rows at a time. The first harness frame in linear colour shows 31 colours for 38 depths, the 7 doubled rows the item recorded. With the fix, no row holds two depths in either renderer, and the screen shows exactly one colour per depth in all 16 cases. In linear colour, the `unused` rows are now only those of depths missing from the range: the first harness frame has 38 of the 49 depths from 0 to 48. In log colour they are also the rows between the widely spaced shallow values. The screen and the movie agree on every pixel in every case. On HEAD they agreed fully only in the three cases where the depths were contiguous, and elsewhere on as few as 3121 of 6600 pixels and at most 6579 of 6600. The interior is black throughout. The one exception to "no escape is black" is in the last two log-colour rows. With 1095 and 1205 rows, `hot`'s first row is `[1/410 0 0]` and `[1/451 0 0]`, below one 8-bit step, and it is drawn black, on screen and in the movie alike. That is filed as B2.31, below.

**Evidence, long colormaps.** Because log colour now asks for longer maps, I checked where 8-bit output stops telling rows apart. A scratch function converted single colours and whole `escape_colormap` maps with `im2frame`, the conversion that `getframe` matched in every case above. Verbatim, R2024a:

```
im2frame of red 0.00244, 0.5/255, 0.99/255, 1/255, 1.5/255: [0 0 0 1 1]
hot(n) in 8 bits: first n with a black first row 683, first with two equal rows 683
depth_levels   50, depths 0..49: colour_scale linear   50, log   195
depth_levels  100, depths 0..99: colour_scale linear  100, log   460
depth_levels  150, depths 0..149: colour_scale linear  150, log   751
depth_levels  200, depths 0..199: colour_scale linear  200, log  1059
depth_levels  250, depths 0..249: colour_scale linear  250, log  1379
depth_levels  400, depths 0..399: colour_scale linear  400, log  2395
depth_levels  683, depths 0..682: colour_scale linear  683, log  4456
first n with a black 8-bit row (0 = none up to 2000): jet 0, hsv 0, hot 683, cool 0, spring 0, summer 0, autumn 0, winter 0, gray 256, bone 86, copper 319, pink 0, lines 0,
```

`im2frame` rounds down, so a channel below 1/255 is 0. `hot`, the default map, keeps every row distinct and none black up to 682 rows. At the default 50 levels the longest map, 195 rows, is well inside that, and so is every `n` in the table at 20 and 50 levels. With log colour, `hot` passes 682 rows from about 140 levels when the shallowest escape is 0. Some other maps fail sooner. Bone has a black first row from 86 rows, which the default 50 levels can now reach in log colour, since the launch view takes 195. Before this fix, a black row needed 86 or more distinct depths, so a colour-levels setting of 86 or more. Filed as B2.31.

**Tests.** One test pinned the old row count. `test_mandelbrot_gui/colormap_menu_sets_escape_colours` expected `cmap` to equal `escape_colormap(name, n_escapes)`, `n_escapes` being the number of distinct depths. It now expects `escape_colormap(name, n_colours)`, with `n_colours` from `colour_scale` of the frame, and also checks that the axes' `CLim` equals `colour_limits`. `test_depth_to_rgb/interior_differs_from_shallowest_escape` coloured its frame with `hot(numel(unique(escapes)))`, "as the app colours it", and now uses `hot(colour_scale(depth_map))`. That test did not pin the old mapping, since it passes with either length; it was changed so that it still does what the app does. The header of `test_depth_to_rgb` points to the new class, and `mandelbrot_test_case`'s See also lists it. The other `test_depth_to_rgb` tests pass a 5-row colormap of their own and test `depth_to_rgb`'s mapping, which did not change. The new class, `tests/test_colour_scale.m`, has nine tests:

- `contiguous_depths_take_one_row_each`: depths 3 to 7 take 5 rows, with limits `[2.5 7.5]`.
- `missing_depths_keep_their_rows`: depths 0, 1, 3 and 7 take 8 rows, and `depth_to_rgb` puts them in rows 1, 2, 4 and 8.
- `evenly_spaced_depths_need_no_extra_rows`: 0, 2 and 4 take 3 rows.
- `log_depths_get_a_row_each`: the logs of depths 0 to 48 take 190 rows, and `depth_to_rgb` gives them 49 distinct colours.
- `interior_is_ignored`.
- `fewer_than_two_escapes_take_one_row`: a constant frame, and an all-NaN frame.
- `real_frame_has_one_colour_per_depth`: the first harness frame, log colour off and on.
- `limits_centre_the_bins_on_depth_to_rgb_rows`: for every escaped pixel of that frame, in both modes, the scaled `CDataMapping` rule under `colour_limits` picks `depth_to_rgb`'s row.
- `screen_matches_movie_frame`: `show_frame` draws that frame in an invisible figure, and `getframe`, sampled at the pixel centres, equals `im2frame` of `depth_to_rgb` with the same map, in both modes. It saves and restores the globals `show_frame` uses.

To show that the tests catch the bug, I ran the new class and the changed `test_mandelbrot_gui` in a scratch copy of the HEAD tree, with `colour_scale.m` added so the calls resolve. Verbatim, apart from the failure diagnostics:

```
Failure Summary:
     Name                                                   Failed  Incomplete  Reason(s)
    ====================================================================================================
     test_colour_scale/screen_matches_movie_frame             X                 Failed by verification.
    ----------------------------------------------------------------------------------------------------
     test_mandelbrot_gui/colormap_menu_sets_escape_colours    X                 Failed by verification.
20 passed, 2 failed, 0 incomplete
```

The other new tests pass there because they test `colour_scale` itself, which is new. On HEAD, the GUI test found the axes' `CLim` to be the bare escape range, `[0 3.912]`, where the fix gives `[-0.0101 3.9221]`.

**Golden reference and checks.** The harness checksums depth maps, not colours, and `generate_frame` did not change, so replay was expected to pass unchanged. It passed before the edit and after it, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after:

| file | before | after |
|---|---|---|
| `colour_scale.m` | new | 0 |
| `show_frame.m` | 1 | 1 (the `global`) |
| `depth_to_rgb.m` | 0 | 0 |
| `mandelbrot.m` | 6 | 6 |
| `mandelbrot_gui.m` | 45 | 45 |
| `tests/test_colour_scale.m` | new | 2 (the `global` lines in the test and in its restore helper) |
| `tests/test_depth_to_rgb.m` | 0 | 0 |
| `tests/test_mandelbrot_gui.m` | 15 | 15 |
| `tests/mandelbrot_test_case.m` | 0 | 0 |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 30
         Errors: 0 (Threshold: 0)
       Warnings: 87 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... .......... .......

Test Summary:
    Total Tests: 127
         Passed: 127
         Failed: 0
     Incomplete: 0
       Duration: 37.9844 seconds testing time.
                 
** Finished test
```

That is B2.24's 118 tests and the 9 new ones. The two new files are the two extra files checked, and the new test class's two `global` lines are the two extra warnings.

**What else this closes.** B3.8 is not resolved, and I left it open: the GUI's movie still colours every frame with the view's map. That item now records that `colour_scale` is the helper it asked for, which makes its fix one line, and that in log colour the view's length and a movie frame's differ more often than before. Section 2's row for `mandelbrot.m` says that each movie frame is coloured as explore mode would draw it. On HEAD that was true of the map but not of every pixel; it is now true pixel for pixel, so the row stands. Q2 lists the choice of option (b). The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟠 B2.31, filed in 0.4: the screen and `im2frame` draw a colormap row pure black once it is darker than 1/255 in every channel, which `escape_colormap`'s double-precision test does not catch. That happens from 86 rows for bone and from 683 for hot, and since this fix, log colour reaches it for bone at the default settings. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.26 — readout width</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I found it by name, not by line: the two centre boxes `show_x_center` and `show_y_center` in `mandelbrot_gui`, which are readouts (text) in Explore mode and the movie centre's edit boxes in Movie mode. They were still `[288 10 70 15]` and `[400 10 70 15]`, in the default font, MS Sans Serif at 8 points. Since B2.11, `format_coordinate` writes up to 17 significant digits into them, and since B2.7 the Movie mode boxes show `'%.17g'`. In a `getframe` capture of HEAD with the figure visible, both modes cut the text short: the 20-character `"-0.84001875175259204"` showed as `-0.840018751` and `"-0.22430494167727099"` as `-0.224304941`. So the digits that matter at deep zoom, the last ones, were the ones lost.

**The worst case.** I measured each string's `Extent` in a 70-pixel box, text and edit style alike, R2024a. A negative value with all 17 digits needs 113 to 119 pixels for 19 to 20 characters, such as `-1.9999999999999998` and `-0.88888888888888884`. The longest `'%.17g'` text with a two-digit exponent is 23 characters: `-0.00012345678901234567` and `-0.00088888888888888893` measure 137, and `-1.2345678901234568e-05` 135. A fixed-point readout has 23 characters at most while it has 20 decimals or fewer, which is every frame more than about 1.1e-17 across. I took 23 characters, 137 pixels, as the case to fit. What is longer, a readout near zero below that width or the `mp` path, which has no cap, is filed as 🟡 B3.11.

**The choice.** The task named three options. A smaller font would have to shrink 8 points by about half to fit 137 pixels into 70, which is unreadable. A row of its own for the readout would cover more of the frame, which B2.14 and B2.27 already count against the row. So I widened the two boxes in place and moved what lies to their right. The row had 70 spare pixels between the imaginary box, ending at 470, and the `Set Resolution:` label at 540, and 70 more between the GPU checkbox, ending at 1030, and the launch figure's right edge at 1100. Two boxes of 145 pixels, 8 more than the longest text, need 150 more than two of 70. I took 6 of them from the gaps beside the `+  i` label, now 3 pixels on each side, and most of the rest from the gap before the resolution menu, which now starts 7 pixels after the imaginary box. The controls from the menu rightwards then move 60 pixels, and the GPU checkbox ends at 1089, inside the launch figure. The `Set Resolution:` label, at 600, now starts above the end of the imaginary box, 5 pixels clear of it. I left the real-part box's left edge at 288, under the `Colours` group, since moving it out is B2.27's re-layout.

**The fix.** In `mandelbrot_gui`, the real-part box is now `[288 10 145 15]`, the `+  i` label `[436 10 30 15]` and the imaginary-part box `[469 10 145 15]`, so it ends at 613. A comment above them says why they are that wide. The resolution menu, the colormap menu, the colour-levels and max-depth boxes, their four labels, GO! and the GPU checkbox each moved 60 pixels right, so the menu starts at 620 and the checkbox ends at 1089. Nothing changed size except the two boxes, and nothing moved vertically. `fit_figure_to_frame` measures the row from the controls themselves each time, so it needed no change: a frame narrower than the row is now centred in a figure 1089 wide, where it was 1029. The header's `(1029 pixels as laid out)` now reads 1089.

**Call sites, and why the list is exhaustive.** No signature changed; only `Position` values did. I ran `grep -rn` over every `.m` file for `show_x_center` and `show_y_center`. Outside `mandelbrot_gui` and its test, `explore_mouse_move` sets only their `String`, and the fixtures of `test_explore_click` and `test_explore_mouse_move` make them as plain `uicontrol(fig, 'Style', 'text')` boxes with no `Position`. I also grepped every tracked file for the moved numbers, 288, 400, 560, 930, 980 and 1029. The only hits outside this plan were the edited lines and one unrelated `400`, a depth in `test_escape_depth`. No test, README or other file reads a control's position, and no ancestral or excluded directory remains (O1.1). In the plan, Q2's `1029-pixel control row` now gives 1089. B2.14's item and log keep 1029, as the record of that fix.

**Evidence, the text.** A scratch function outside the repo launched the GUI with its figure visible. In each mode it put each string into both boxes and compared the box's `Extent` with its `Position` width. HEAD, then the fix, verbatim, R2024a, except that each mode's second block is shortened to one line:

```
== head, Explore: readout boxes (style text)
  "-0.84001875175259204"    extent 119, real box  70 -> SHORT by 49; imag box  70 -> SHORT by 49
  "-0.22430494167727099"    extent 119, real box  70 -> SHORT by 49; imag box  70 -> SHORT by 49
  "-1.9999999999999998"     extent 113, real box  70 -> SHORT by 43; imag box  70 -> SHORT by 43
  "-0.00012345678901234567" extent 137, real box  70 -> SHORT by 67; imag box  70 -> SHORT by 67
  "-1.2345678901234568e-05" extent 135, real box  70 -> SHORT by 65; imag box  70 -> SHORT by 65
  "-0.00088888888888888893" extent 137, real box  70 -> SHORT by 67; imag box  70 -> SHORT by 67
== head, Movie: readout boxes (style edit)
  (the same six lines, every one SHORT by the same amounts)
== fix, Explore: readout boxes (style text)
  "-0.84001875175259204"    extent 119, real box 145 -> fits; imag box 145 -> fits
  "-0.22430494167727099"    extent 119, real box 145 -> fits; imag box 145 -> fits
  "-1.9999999999999998"     extent 113, real box 145 -> fits; imag box 145 -> fits
  "-0.00012345678901234567" extent 137, real box 145 -> fits; imag box 145 -> fits
  "-1.2345678901234568e-05" extent 135, real box 145 -> fits; imag box 145 -> fits
  "-0.00088888888888888893" extent 137, real box 145 -> fits; imag box 145 -> fits
== fix, Movie: readout boxes (style edit)
  (the same six lines, every one fits)
```

**Evidence, the overlaps.** The same function listed every visible control and button group in figure pixels, from `getpixelposition(h, true)`. It then printed every pair whose rectangles intersect, skipping a radio button inside its own group. Verbatim:

```
== head, Explore: 19 visible controls; overlaps (pixels^2):
     645  group "Colours" [166 1 165 90]  x  real readout [288 10 70 15]
     765  group "Colours" [166 1 165 90]  x  text "Position:" [280 35 70 15]
  total 1410; right edge of controls 1029
== head, Movie: 23 visible controls; overlaps (pixels^2):
     450  edit mandelbrot_gui/set_movie_time [235 10 30 15]  x  group "Colours" [166 1 165 90]
     450  edit mandelbrot_gui/set_zoom_level [195 10 30 15]  x  group "Colours" [166 1 165 90]
     645  group "Colours" [166 1 165 90]  x  real readout [288 10 70 15]
     300  group "Colours" [166 1 165 90]  x  text "10^" [170 10 20 15]
     765  group "Colours" [166 1 165 90]  x  text "Set Center:" [280 35 80 15]
  total 2610; right edge of controls 1029
== fix, Explore: 19 visible controls; overlaps (pixels^2):
     645  group "Colours" [166 1 165 90]  x  real readout [288 10 145 15]
     765  group "Colours" [166 1 165 90]  x  text "Position:" [280 35 70 15]
  total 1410; right edge of controls 1089
== fix, Movie: 23 visible controls; overlaps (pixels^2):
     450  edit mandelbrot_gui/set_movie_time [235 10 30 15]  x  group "Colours" [166 1 165 90]
     450  edit mandelbrot_gui/set_zoom_level [195 10 30 15]  x  group "Colours" [166 1 165 90]
     645  group "Colours" [166 1 165 90]  x  real readout [288 10 145 15]
     300  group "Colours" [166 1 165 90]  x  text "10^" [170 10 20 15]
     765  group "Colours" [166 1 165 90]  x  text "Set Center:" [280 35 80 15]
  total 2610; right edge of controls 1089
```

The pairs and their areas are the same before and after, in both modes. All of them are B2.27's controls drawn over the `Colours` group, and the real-part readout's share is still 645 square pixels. No new pair overlaps. The cost is the row's width, 1089 pixels where it was 1029, so a frame narrower than the row now sits in a figure 60 pixels wider. I checked that with the resolution menu, HEAD then the fix. At 352x240 the figure was 1029 by 240, with the axes at `[339 1 352 240]`, and is now 1089 by 240, with the axes at `[369 1 352 240]`. At 1100x600 it was 1100 by 600 both times. The row still covers the bottom 90 pixels of the frame, as before.

**Evidence, the screen.** I saved `getframe` captures of the bottom 100 pixels of the visible figure, in each mode. HEAD's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\row_head_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\row_head_movie.png`. The fix's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\row_fix_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\row_fix_movie.png`. On HEAD both boxes showed only the first 11 or 12 characters of their 20-character text, `-0.840018751` and `-0.224304941`. With the fix, both boxes show the two 23-character strings whole, `-0.00012345678901234567` and `-1.2345678901234568e-05`, with the `+  i` label between them. In Explore mode they are text boxes beside `Position:`, and in Movie mode edit boxes beside `Set Center:`. The menus, boxes, labels, GO! and GPU sit 60 pixels further right, in the same order and spacing, and the GPU checkbox ends inside the figure. The same captures show what B2.27 records, unchanged: `Set Resolution:`, `Set Color Levels:` and `Set Max Depth:` read `Set`, `Set Color` and `Set Max`. They also show the resolution menu reading `1100x6...`, which no item recorded; it is filed as 🟠 B2.32.

**Tests.** A new test, `test_mandelbrot_gui/centre_boxes_fit_full_precision`, launches the GUI. In each mode it writes six 17-digit negative values with `format_coordinate`, 19 to 23 characters, into both boxes, and checks that each box's `Extent` width is no more than its `Position` width. It then checks that no two visible controls overlap, leaving out the `Colours` group and its buttons, whose overlaps are B2.27's, and a radio button inside its own group. To show that it catches the bug, I copied HEAD's `mandelbrot_gui.m` over the working file, ran the test, and copied the fix back, checking with `cmp` that it matched. A copy elsewhere would not have been used, because the test's base class puts the repo root first on the path. On HEAD the test failed all 24 of its width checks, 6 strings in 2 boxes in 2 modes, and none of its overlap checks:

```
{'test_mandelbrot_gui/centre_boxes_fit_full_precision'}    false     true        false        5.2388     {1x1 struct}
```

With the fix it passes. The width checks depend on the font MATLAB uses here. On a system whose default font is wider they would fail, and say by how much.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after:

| file | before | after |
|---|---|---|
| `mandelbrot_gui.m` | 45 | 45 |
| `tests/test_mandelbrot_gui.m` | 15 | 16 (the new test's `global` line) |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 30
         Errors: 0 (Threshold: 0)
       Warnings: 88 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... .......... ........

Test Summary:
    Total Tests: 128
         Passed: 128
         Failed: 0
     Incomplete: 0
       Duration: 40.527 seconds testing time.
                 
** Finished test
```

That is B2.25's 127 tests and the new one, and the new test's `global` line is the one extra warning. `test_mandelbrot_gui/resolution_menu_resizes_and_redraws` still passes, so every control lies on the figure at every entry with the row 1089 pixels wide.

**What else this closes.** Nothing else. B2.27 is left open, with a note on what moved. Its labels are as narrow as they were, and the controls drawn over the `Colours` group are the same ones, by the same areas. Section 2's entry-point table now says that the readout fits its boxes at full precision, and Q2 gives the row's new width and lists the choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟠 B2.32: the resolution menu, 70 pixels wide, cuts its own entry short, `1100x6...`, as the captures above show. 🟠 B2.33: choosing 858x480 straight after launch warns that the frame does not fit the screen, though it does, and leaves the axes 855.7 by 480. It happened on HEAD and with the fix alike, so this item did not cause it. 🟡 B3.11: below a width of about 1e-17, or on the `mp` path, the readout can still outgrow the 23 characters the boxes now hold. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.27 — control row layout</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: the controls built in `mandelbrot_gui` between the figure and `fit_figure_to_frame`, and that function itself. The item and its four notes still held at HEAD, as B2.26 left them. The `Set Resolution:`, `Set Colormap:`, `Set Color Levels:` and `Set Max Depth:` labels were 80 pixels wide, and their text's `Extent` is 87, 82, 98 and 85, so three of them showed only their first words. The `10^` label was 20 wide for an `Extent` of 25. Every label was 15 pixels tall, for an `Extent` 19 tall. The two button groups were 165 by 90, in normalized units at launch, and the `Colours` group lay under the `Position:` or `Set Center:` label, the real-part box, and, in Movie mode, the `10^` label and the two movie boxes. The axes filled the figure, so the whole row, 90 pixels tall, was drawn over the frame's bottom rows: 15 controls in Explore and 19 in Movie, at every resolution. The figure was exactly the frame's size.

**The choice.** The task offered two ways to handle the frame: reserve a strip below it for the controls, or accept the overlay. I reserved the strip. The overlay only works where the frame's bottom rows do not matter, and at 352x240 the row covered over a third of the frame. With a strip, no control covers any part of the frame at any resolution, and the frame is still shown one screen pixel per frame pixel. The cost is a figure taller than the frame by the strip's height. So I made the strip as short as the controls allow, 56 pixels where the row was 90 tall: one tier of controls with one tier of labels above it, the two button groups shrunk to fit. The row also had to stay within 1100 pixels across, the launch frame's width, so that the launch figure is no wider than its frame. With every label as wide as its text, the row is wider than before, so I stacked each group's two buttons one above the other, which takes 76 pixels where side by side took 165. I kept the controls' order from left to right, so nothing is where a user would not look for it. The `10^` label and the movie boxes now have a place of their own, between the `Colours` group and the centre boxes, where they were drawn before over the group. That place is empty in Explore mode, since nothing else is hidden in Movie mode for them to share. Q2 lists these choices.

**The layout.** Everything is in figure pixels, from the bottom-left corner, as `[left bottom width height]`. The strip is 56 pixels tall, and the row is 1097 pixels wide. Controls are 20 pixels tall, from 8 up; labels are 19, the height of their text, from 31 up. Left to right: the Explore / Movie group `[1 1 76 56]` and the `Colours` group `[83 1 76 56]`, each with its two buttons at `[4 22 66 19]` and `[4 2 66 19]` from the group's inner corner, Explore and bright on top; the `10^` label `[165 8 26 19]`, the zoom-level box `[193 8 30 20]` and the movie-time box `[227 8 30 20]`, in Movie mode only; the `Position:` label `[263 31 53 19]` or the `Set Center:` label `[263 31 67 19]`, above the real-part box `[263 8 145 20]`, then the `+  i` label `[411 8 24 19]` and the imaginary-part box `[438 8 145 20]`; the resolution menu `[591 8 70 20]` under `Set Resolution:` `[591 31 88 19]`; the colormap menu `[685 8 120 20]` under `Set Colormap:` `[685 31 83 19]`; the colour-levels box `[811 8 70 20]` under `Set Color Levels:` `[811 31 99 19]`; the max-depth box `[916 8 70 20]` under `Set Max Depth:` `[916 31 86 19]`; GO! `[1008 8 40 42]`, in Movie mode only, as tall as a control and its label; and the GPU checkbox `[1054 8 44 20]`. Neighbours are 6 to 8 pixels apart, closer within a block, such as 3 pixels on each side of `+  i`. Each `Set ...:` label, `Position:`, `Set Center:` and `10^` is one pixel wider than its text's `Extent`, `+  i` five, each radio button and checkbox leaves 16 pixels or more for its glyph, and the centre boxes keep B2.26's 145 pixels. The header's new Layout paragraph says the same in prose.

**The fix.** In `mandelbrot_gui`, the controls take the positions above. Both button groups are created in pixel units, `'Units', 'pixels'` ahead of `'Position'`, so the live `mode_group.Units = 'normalized';` line after the controls is gone. With it gone, the groups no longer grow over the frame when the window is resized by hand, and `fit_figure_to_frame` no longer needs to put them in pixels itself. The commented-out T11 block below that line is untouched (O2.8 has a note). The axes are now made with `frame_axes = axes(fig, 'Units', 'pixels')` in place of `set(gca, 'position', [0, 0, 1, 1])`. Once the controls exist, the launch sizes the figure from them: its inside is `[max(resolution(1), row(1)), resolution(2) + row(2)]`, `row` being the row's width and height, and the axes are placed at `[floor((figure width - resolution(1)) / 2) + 1, row(2) + 1, resolution]` and then put in normalized units, as `fit_figure_to_frame` leaves them. A new nested function, `control_extent`, measures `row` from the figure's controls and groups, hidden ones included, the way `fit_figure_to_frame` measured it before; both now call it. `fit_figure_to_frame` now asks for a figure the frame's height plus the strip's, at least the row wide, and scales the frame only by what fits above the strip in the screen's work area. It places the axes centred across the figure and directly above the strip. The header describes the new layout, and its lines on the figure size and the resolution menu now say that the frame sits above the row; the line saying the colour buttons sit in the group's top half is gone.

**Call sites, and why the list is exhaustive.** No signature changed. `fit_figure_to_frame` is called only from `set_resolution`, and `control_extent` is new and nested, so nothing outside the file can call it. `git grep -n -I` over the tracked files for `fit_figure_to_frame`, `control_extent`, `frame_axes`, `mode_group`, `color_mode`, `Position` and `1100`, outside `mandelbrot_gui.m`, its test and this plan, finds only code that builds its own figure: `mandelbrot.m`, `show_frame`'s zoom rectangle, `explore_mouse_move`'s, and the fixtures of `test_explore_click`, `test_explore_mouse_move` and `test_colour_scale`. None reads the GUI's layout. `show_frame` draws into the current axes with `imagesc`, which keeps the axes' `Position`, and `explore_click` and `explore_mouse_move` read the axes' `CurrentPoint`, which is in data units, so moving the axes up the figure does not change what they read. The README does not mention the layout or the figure size. No ancestral or excluded directory remains (O1.1).

**Evidence, the layout.** A scratch function outside the repo, `layout_audit`, launched the GUI with its figure visible, from a `git archive` copy of HEAD and then from the working tree. It looked at three states: launch, then the smallest entry, 352x240, and the largest, 1920x1080, each from a fresh launch. In each it selected Explore and then Movie through the group's callback. For every visible control it compared the `Extent` of its text, plus 16 pixels for a radio button's or checkbox's glyph, with its `Position` size, leaving out the two menus (B2.32). It listed every pair of visible controls and groups whose rectangles intersect, from `getpixelposition(h, true)`, skipping a radio button in its own group. It also counted the figure-level controls that intersect the axes. The summary lines, verbatim, R2024a:

```
== head, launch, Explore: figure [1092 595], axes [1 1 1092 595]
   14 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 2 overlapping pairs, 1338 pixels^2
   controls over the axes: 15, 45588.3 pixels^2; control row top 89.25, right edge 1089
== head, launch, Movie: figure [1092 595], axes [1 1 1092 595]
   17 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 5 overlapping pairs, 2538 pixels^2
   controls over the axes: 19, 48138.3 pixels^2; control row top 89.25, right edge 1089
== head, smallest 352x240, Explore: figure [1089 240], axes [369 1 352 240]
   14 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 2 overlapping pairs, 1410 pixels^2
   controls over the axes: 7, 6765 pixels^2; control row top 90, right edge 1089
== head, smallest 352x240, Movie: figure [1089 240], axes [369 1 352 240]
   17 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 5 overlapping pairs, 2610 pixels^2
   controls over the axes: 7, 6765 pixels^2; control row top 90, right edge 1089
== head, largest 1920x1080, Explore: figure [1765 993], axes [1 1 1765 993]
   14 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 2 overlapping pairs, 1410 pixels^2
   controls over the axes: 15, 46050 pixels^2; control row top 90, right edge 1089
== head, largest 1920x1080, Movie: figure [1765 993], axes [1 1 1765 993]
   17 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 5 overlapping pairs, 2610 pixels^2
   controls over the axes: 19, 48600 pixels^2; control row top 90, right edge 1089
== fix, launch, Explore: figure [1100 656], axes [1 57 1100 600]
   0 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
== fix, launch, Movie: figure [1100 656], axes [1 57 1100 600]
   0 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
== fix, smallest 352x240, Explore: figure [1097 296], axes [373 57 352 240]
   0 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
== fix, smallest 352x240, Movie: figure [1097 296], axes [373 57 352 240]
   0 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
== fix, largest 1920x1080, Explore: figure [1666 993], axes [1 57 1666 937]
   0 of 15 visible text-bearing controls (popups aside) too small for their text
   19 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
== fix, largest 1920x1080, Movie: figure [1666 993], axes [1 57 1666 937]
   0 of 19 visible text-bearing controls (popups aside) too small for their text
   23 visible controls: 0 overlapping pairs, 0 pixels^2
   controls over the axes: 0, 0 pixels^2; control row top 56, right edge 1097
```

On HEAD, most of the controls that were too small fell short only in height, 15 pixels for text 19 tall; the ones short in width were the four `Set ...:` labels and `10^`, as above. HEAD's overlapping pairs were B2.26's: in Explore the `Position:` label and the real-part box with the `Colours` group, and in Movie the `Set Center:` label, the real-part box, the `10^` label and both movie boxes with it. Since 352x240 is 352 wide, only 7 controls lay over it on HEAD. With the fix every count is 0, in both modes and all three states. The launch figure is now 1100 by 656, the frame 1100 by 600 above the 56-pixel strip. On HEAD the visible launch figure measured 1092 by 595 in this session, so its launch frame was slightly squeezed, though `start_gui` reads 1100 by 600 on the hidden figure; I did not look into why, and the fix's visible figure is exactly the size it asked for. At 1920x1080 the frame is scaled to 1666 by 937, where it was 1765 by 993, since it now shares the work area's height with the strip; the warning says so, as before.

**Evidence, clicks and mouse moves.** The axes moved up the figure, so I checked that the pointer still maps to the right pixel. `test_mandelbrot_gui/resolution_menu_resizes_and_redraws` clicks 30% across and 40% down the frame at every entry, and checks that the axes' `CurrentPoint` lands there, that the new centre is `complex_at_pixel` of that point, and that the frame drawn is a direct `generate_frame` call's. `mode_switch_keeps_the_view_and_movie_clicks_do_not_zoom` clicks twice at launch and once after Movie and back, and checks that the zoom rectangle follows a mouse move 70% across and 20% down. Both place the pointer from the axes' pixel position, so they test the new placement, and both pass. A click on the strip, outside the axes, recentres on the complex point that would lie there if the frame went on, as B2.14 found for the black margin beside a narrow frame and did not treat as a bug.

**Evidence, the screen.** I saved `getframe` captures of the whole visible window at launch, in each mode. HEAD's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b227\window_head_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b227\window_head_movie.png`. The fix's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b227\window_fix_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b227\window_fix_movie.png`. On HEAD the row lies over the bottom of the frame, on black label boxes. `Set Resolution:` reads `Set`, `Set Color Levels:` reads `Set Color` and `Set Max Depth:` reads `Set Max`. The `Colours` box frames an empty lower half, with `Set Center:`, the real-part box and the movie controls inside it, and the Explore / Movie box is mostly empty. With the fix, the frame ends at the strip's top edge, and the strip below it is black. Its labels read whole, `Position:` or `Set Center:`, `Set Resolution:`, `Set Colormap:`, `Set Color Levels:` and `Set Max Depth:`, each above its box or menu. The two small groups hold Explore over Movie, and `Colours` over bright and smooth. In Movie mode, `10^`, `0.5` and `2` sit between the `Colours` group and the centre boxes, and GO! stands between the max-depth box and GPU. The resolution menu still reads `1100x6...` (B2.32).

**Tests.** In `tests/test_mandelbrot_gui.m`, `start_gui` no longer checks that the figure is `resolution` in size. It now checks that the figure is the frame's height plus the control row's, and as wide as the wider of the two, and that the axes are `resolution` pixels, directly above the row and centred across. `verify_frame_fits_figure`, used by the resolution menu test at every entry, now checks that the axes are above the row and centred in the rest of the figure. `centre_boxes_fit_full_precision` lost its exemption for the `Colours` group and its buttons. After writing the 17-digit strings into the boxes, it now calls a new local helper, `verify_row_layout`. The helper checks, for every visible control, that its text's `Extent` fits its `Position`, with the glyph allowance and the menus aside. It also checks that no two visible controls or groups overlap, except a radio button and its own group, and that no control or group overlaps the axes. A new test, `control_row_is_readable_and_clear_of_the_frame`, runs that helper at launch and after the smallest and the largest resolution entries, in both modes. Two more local helpers are new: `control_row`, which measures the row as `control_extent` does, and `control_name`, for the messages. To show that the tests catch the bug, I copied HEAD's `mandelbrot_gui.m` over the working file, ran the class, and copied the fix back, checking with `cmp` that it matched. On HEAD all 15 tests failed, each at least on `start_gui`'s two new size checks. The new test failed 198 verifications: 93 text that does not fit, 21 overlaps, 82 controls over the frame and the 2 size checks. `centre_boxes_fit_full_precision` failed 74. With the fix all 15 pass. Like B2.26's checks, they depend on the font MATLAB draws with here; on a system with a wider default font they would fail and say which control is short.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after, with no message added or removed in either file:

| file | before | after |
|---|---|---|
| `mandelbrot_gui.m` | 45 | 45 |
| `tests/test_mandelbrot_gui.m` | 16 | 16 |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 30
         Errors: 0 (Threshold: 0)
       Warnings: 88 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... .......... .........

Test Summary:
    Total Tests: 129
         Passed: 129
         Failed: 0
     Incomplete: 0
       Duration: 47.5404 seconds testing time.
                 
** Finished test
```

That is B2.26's 128 tests and the new one.

**What else this closes.** Nothing else. B2.32 is untouched: the resolution menu is still 70 pixels wide and reads `1100x6...`. It now has a note that its label, 88 pixels wide, leaves room for the menu to widen to 88 without moving anything. I could not reproduce B2.33 this time: in two runs on HEAD and two with the fix, 858x480 straight after launch gave no warning and axes of exactly 858 by 480. B2.33 has a note saying so and stays open. O2.8 has a note that the live `mode_group` line beside T11 is gone. Section 2's entry-point table now describes the strip, and Q2 lists the choices. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟠 B2.34: in Movie mode nothing says what the movie-time box sets or in what unit, and the zoom-level box has only `10^`; neither has a tooltip. The empty label tier above them now has room for a label. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.28 — GO! leaves the view alone</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: `go_button_callback`, GO!'s nested callback in `mandelbrot_gui`. The item still matched. After B2.7's defaulting, which fills a part of the movie centre that is not a finite real number from the view's `center`, it ran `center = complex(x_center, y_center)` and passed the global `center` to every `generate_frame` call in its `parfor` loop. Nothing redrew the frame, so after GO! with a typed centre the global `center` named a point the frame on screen was not centred on. The next redraw moved the view there. With B2.15 keeping the width, the switch back to Explore showed the movie centre at the user's width, and so did a colour change, a colormap or resolution entry, or any box that redraws in Movie mode.

**The choice.** The item left two behaviours open, and the orchestrator chose the first: the movie has a centre of its own, and GO! never changes the view. That fits what B2.15 settled for Movie mode, that it does not change the view, so pressing GO! should not either. Moving the view to the movie centre and redrawing would make GO! a navigation control as well, and would throw away a view the user may want to make several movies from. Q2 lists the choice.

**The fix.** GO! now builds `movie_center = complex(x_center, y_center)`, a local of the nested callback, after the same defaulting as before, and passes `movie_center` to `generate_frame` inside the `parfor` loop, where it is a broadcast variable, like `resolution` or `search_cap`. It no longer writes `center`. B2.7's defaulting is unchanged: a part that is empty or not a finite real number is still taken from the view's `center`, and written back to `x_center` or `y_center` as before. B2.16's start width is unchanged too: `movie_widths` still starts at the global `width`, the view's width, which GO! reads and does not write. The help's Explore / Movie paragraph no longer says that the centre after GO! is the movie's; it says that GO! does not change the view. The GO! paragraph says that the movie centre is GO!'s own and that `center`, `width` and the frame on screen are left as they were, and the `center` global's entry says that GO! reads it, as the default for a part not typed, and never writes it.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I --untracked -e movie_center -e go_button_callback` over every file but this plan finds `movie_center` only in GO!'s two lines, and `go_button_callback` only at its definition, as GO!'s `Callback`, in the help, and in the GUI test's `find_control` calls. So nothing else could rely on GO! having set `center`. `git grep "center = "` over every `.m` file shows the global `center` written only at `mandelbrot_gui`'s launch, by `explore_click` and, as `mp(center)`, by `pixel_to_complex`, besides locals and the tests' own restores; none of those is reached by GO!. `mandelbrot.m`'s movie uses its own fixed centre and is untouched. The only tracked non-`.m` files are `.gitignore`, this plan, the README, a title only, and the golden reference. No ancestral or excluded directory remains (O1.1).

**Evidence, the real GUI.** A scratch runner, `run_b228`, made an empty folder in the scratchpad, outside the repo, the current folder, so the movie landed there, put the repo on the path, and set the root default `WindowStyle` to `'normal'` for the run, restoring this user's `'docked'` afterwards. For HEAD it put a copy of HEAD's `mandelbrot_gui.m`, from `git show`, first on the path. It launched the GUI and hid the figure, switched to Movie through the mode group's `SelectionChangedFcn`, typed `1` into the zoom-level box and `0.1` into the movie-time box, 3 frames, and `-0.75` and `0.1` into the centre boxes, each through its `Callback`. It saved `center`, `width`, the drawn frame's `CData` and `cmap`, pressed GO! through its `Callback`, and compared them after GO! and again after switching to Explore. It then read the movie with `VideoReader`, recomputed frame 1 directly at the view's width, once at the typed centre and once at the view's, coloured both with the saved `cmap`, and gave each one's mean absolute difference from the decoded frame, in grey levels, since MPEG-4 is lossy. Finally it deleted the movie, and the batch closed the pool with `delete(gcp('nocreate'))`. R2024a, verbatim (a startup warning from this user's own path is left out, and the scratch folder's full path is cut):

```
HEAD: mandelbrot_gui resolves to ...\scratchpad\b228\head\mandelbrot_gui.m
HEAD: movie.mp4 in run folder before: 0
HEAD: before GO!: center -0.84001875175259+0.224304941677271i, width 5; typed -0.75, 0.10000000000000001
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 20.509106 seconds.
HEAD: after GO!: center -0.75+0.10000000000000001i, width 5
HEAD: after GO!: center unchanged 0, width unchanged 1, frame on screen unchanged 1
HEAD: after Explore: center unchanged 0, width unchanged 1, frame unchanged 0
HEAD: movie.mp4: 3 frames, 1100x600
HEAD: mean |frame 1 - recomputed at typed centre| 5.51 grey levels
HEAD: mean |frame 1 - recomputed at view centre|  16.94 grey levels
HEAD: movie deleted, present 0
fix: mandelbrot_gui resolves to G:\My Drive\coding projects\mandelbrot-explorer\mandelbrot_gui.m
fix: movie.mp4 in run folder before: 0
fix: before GO!: center -0.84001875175259+0.224304941677271i, width 5; typed -0.75, 0.10000000000000001
Elapsed time is 1.995910 seconds.
fix: after GO!: center -0.84001875175259+0.224304941677271i, width 5
fix: after GO!: center unchanged 1, width unchanged 1, frame on screen unchanged 1
fix: after Explore: center unchanged 1, width unchanged 1, frame unchanged 1
fix: movie.mp4: 3 frames, 1100x600
fix: mean |frame 1 - recomputed at typed centre| 5.51 grey levels
fix: mean |frame 1 - recomputed at view centre|  16.94 grey levels
fix: movie deleted, present 0
Parallel pool using the 'Processes' profile is shutting down.
```

On HEAD, GO! leaves the frame on screen alone but moves `center` to the typed centre, and the switch back to Explore then draws a different frame. With the fix, the centre, the width and the frame are all unchanged, after GO! and after Explore. In both, the movie is the same: frame 1 is within MPEG-4's loss, 5.51 grey levels, of the frame recomputed at the typed centre, against 16.94 from the view's, so the movie is centred on the typed centre, as before. The fixed run's GO! took 2.0 s because HEAD's run had already started the pool. The runner's folder was empty afterwards.

**Tests.** A new test, `test_mandelbrot_gui/go_leaves_the_view_alone`, presses GO! for real, so the view's state after it is checked through the GUI, which a pure helper for the movie centre would not catch. It applies a `WorkingFolderFixture`, so the movie lands in a temporary folder that is deleted afterwards, and is skipped by assumption where `VideoWriter` has no MPEG-4 profile (B3.2). It switches to Movie, types `1` and `0.05`, the shortest movie, 2 frames, and the centre `-0.75 + 0.1i`, presses GO! through `fire`, which also requires that it gives no warning, and checks `center`, `width` and the drawn frame after GO! and after the switch back to Explore. It then checks that the movie has two frames of the view's size and that its first frame is nearer, by mean absolute difference, the frame computed at the typed centre than the one at the view's. If the Parallel Computing Toolbox is installed and no pool is open, GO!'s `parfor` opens one, about 20 s here, and the test closes it again in a teardown; I chose that over switching off the pool's auto-creation for the test, since `parallel.Settings` writes that preference to disk and a run killed mid-test would leave it off. The class header no longer says that GO! is never pressed, and says what the one GO! test does. I ran the new test against a `git archive` of HEAD with only the test file replaced. It failed by verification, as it should. The tail of its output, verbatim, with the lines between cut, shows the two checks after the switch back to Explore, the centre and the frame:

```
    Explore after GO!: centre kept
    ---------------------
    Framework Diagnostic:
    ---------------------
    verifyEqual failed.
    --> The numeric values are not equal using "isequaln".
    --> Failure table:
              Actual                    Expected                                 Error                              RelativeError            
            __________    ____________________________________    ___________________________________    ____________________________________
                                                                                                                                             
            -0.75+0.1i    -0.84001875175259+0.224304941677271i    0.09001875175259-0.124304941677271i    -0.136914405565964+0.11141937453985i
...
    Explore after GO!: the same frame
    ---------------------
    Framework Diagnostic:
    ---------------------
    verifyTrue failed.
...
     Name                                          Failed  Incomplete  Reason(s)
    ===========================================================================================
     test_mandelbrot_gui/go_leaves_the_view_alone    X                 Failed by verification.
```

**Golden reference and checks.** The fix only touches the GUI, which the harness deliberately avoids, so replay was expected to pass, and did: `golden_harness replay: all 12 entries identical`. `buildtool`, R2024a, verbatim (the startup path warning left out):

```
** Starting check
Analysis Summary:
    Total Files: 30
         Errors: 0 (Threshold: 0)
       Warnings: 88 (Threshold: Inf)
** Finished check
** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 20.035439 seconds.
Parallel pool using the 'Processes' profile is shutting down.
......... .......... ..........
Test Summary:
    Total Tests: 130
         Passed: 130
         Failed: 0
     Incomplete: 0
       Duration: 76.6647 seconds testing time.
** Finished test
```

That is B2.27's 129 tests and the new one. The test run is about 20 s longer than before, the pool's start. `checkcode` gives `mandelbrot_gui.m` 44 messages, one fewer than HEAD's 45, and the test file 17, as on HEAD. Every touched line is 100 characters or fewer, with LF line endings. `git status --ignored` lists no new movie: the only one is `movie.mp4` at the repo root, an ignored, empty file dated 2026-11-25 22:01, there before this item began, with the same size, time and MD5 afterwards, so I left it alone.

**What else this closes.** Nothing else. S3.6 now has a note that the one case where its redraw from `depth_map` would differ, after GO! had moved `center`, is gone; it stays open and Unprofiled. B2.29 (the whole movie in memory), O2.7 (the unprompted `movie.mp4` and the missing progress report) and B3.8 (the movie's single colormap) are untouched. B2.15's item and log keep their notes on GO! moving the centre, as the record of that fix. Section 2's entry-point table says that GO! leaves the view alone, and Q2 lists the choice. The 0.4 heading stays ☑️, since no 🔴 item is open. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.29 — movie memory</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: `go_button_callback`, GO!'s nested callback in `mandelbrot_gui`, and the movie branch of `mandelbrot.m`. The item still matched both. Each opened a `VideoWriter`, filled a struct array `frames` with `im2frame` in a `parfor` loop over every frame of the movie, and only then called `writeVideo(video, frames)` once and closed the writer. So the client held every frame at once, 1100 × 600 × 3 bytes each at the GUI's launch resolution, and since B2.16 the movie-time box sets the frame count with no upper bound: 60 s is 1800 frames, about 3.3 GB of frames alone (MB and GB of 2^20 and 2^30 bytes throughout this entry). A movie too long for memory would fail with an out-of-memory error only after rendering, with nothing written. The script's movie is 50 fixed frames at 500 by 500, 36 MB, so it is not reachable there without editing the script, but it is the same loop.

**The design.** The movie is rendered and written a block of consecutive frames at a time: a `parfor` loop over one block, then `writeVideo` on that block, then the next block. The frames reach the encoder in the same order as before, one after another, so the file is the same, and the client holds one block, so memory no longer grows with the movie's length. Within a block the workers stay parallel; the cost is a wait at the end of each block for its slowest frame, which is small when every worker has several frames per block and neighbouring frames cost about the same. I put this in one new helper used by both movies, as the orchestrator preferred, rather than in GO! alone: the two loops were the same, the script's would otherwise keep the bug at any larger `n_zooms`, and O2.7's progress report then has one loop to go into. The helper takes the frame as a function handle of the frame number, so it knows nothing of Mandelbrot frames. The block boundaries come from a second, pure helper, so that they can be tested without writing a movie. A block is 4 frames per worker of the pool the `parfor` loops use, 40 with this machine's 10 workers, about 76 MB at 1100x600 and 237 MB at 1920x1080, whatever the movie's length. I chose that over a fixed budget in bytes because the helper does not know the frame size before it renders one, and because tying the block to the worker count is what keeps the workers busy; a caller can pass its own block size. Q2 lists these choices.

**The fix.** New `write_movie(file_name, frame_rate, n_frames, render_frame, chunk_size)` opens the `VideoWriter` with the `'MPEG-4'` profile and the given frame rate, registers `onCleanup(@() close(video))`, and loops over the rows of `movie_chunks(n_frames, chunk_size)`. For each it calls a local function, `render_block`, which fills a struct array with `im2frame(render_frame(k))` in a `parfor` loop over that block and returns it, and writes it with `writeVideo`. Because the array is the local function's output, it is new on every call, so a short last block can never carry frames over from the block before it, which a variable reused across blocks would (the stale-tail effect B2.30 describes). `chunk_size` defaults to 4 times `pool_workers()`, another local function, which returns the `NumWorkers` of `gcp()` when the Parallel Computing Toolbox is installed and licensed, and 1 otherwise. `gcp()` returns the open pool or starts one when the preferences let `parfor` start one, so it starts the same pool HEAD's `parfor` started, a moment earlier; without a pool both `parfor` loops run in the client as before. New `movie_chunks(n_frames, chunk_size)` returns one row `[first, last]` per block, `ceil(n_frames / chunk_size)` rows, 0-by-2 for no frames, and refuses a negative or fractional count or a block size under 1 with `movie_chunks:invalid_input`. In GO!, the `VideoWriter` lines, the `parfor` loop and `writeVideo` are replaced by `write_movie('movie', movie_frame_rate, numel(widths), render_frame)`, between the same `tic` and `toc;`. `render_frame` comes from a new local function of `mandelbrot_gui`, `movie_frame_renderer`, which returns `@(k) depth_to_rgb(generate_frame(widths(k), movie_center, resolution, depth_levels, log_colour, computation_mode, [], search_cap), cmap)`, the loop body as it was, with the figure's `max_search_depth` passed in as `search_cap`. It is made in a local function rather than inside the nested callback so that the handle carries only these values, captured when GO! is pressed as the `parfor` loop captured them, and not the GUI's nested workspace, figure handles included, to every worker. In `mandelbrot.m` the same three pieces are replaced by `write_movie('movie', 30, n_zooms, render_frame)` between the same `tic` and `toc`, with `render_frame = @(zoom_iter) colour_frame(generate_frame(zoom_frac^(zoom_iter - 1) * initial_width, center, resolution, depth_levels, log_colour, computation_mode))` and `colour_frame = @(frame) depth_to_rgb(frame, hot(colour_scale(frame)))`, the old two-statement loop body as two anonymous functions, the width expression unchanged. The waitbar is opened and closed as before. One timing difference: both `toc`s now include the encoding, which HEAD's ran after; both print the time, the GUI's too, since a `toc` with no output prints whatever its semicolon. The help of both files, and `mandelbrot_gui`'s note that a long movie can run out of memory, now say that the movie is written a block at a time; both name `WRITE_MOVIE` in `See also`.

**The commented-out lines in `mandelbrot.m`.** T5's two lines, `%disp(frames_written)` and `%waitbar(frames_written/n_zooms)`, sat inside the script's `parfor` loop, which no longer exists. Their verdict is *unfinished*, folded into O2.7, and this item does not act on it, so I kept both lines, text unchanged, indented to the movie branch's level, just above the `write_movie` call, under a comment saying they were the frame loop's progress lines and that the loop is now in `write_movie`. O2.7 now has a note saying where the loop went. The verdict itself still looks right to me.

**Call sites, and why the list is exhaustive.** No existing signature changed: `write_movie`, `movie_chunks` and `movie_frame_renderer` are new, and `which(name, '-all')` was empty for the first two before they were added, so they shadow nothing; the third is local to `mandelbrot_gui.m`. `git grep -n -I --untracked -e write_movie -e movie_chunks -e movie_frame_renderer -e VideoWriter -e writeVideo -e parfor -e im2frame`, over every file but this plan, finds `VideoWriter`, `writeVideo` and `parfor` in live code only in `write_movie.m` now; outside it, `im2frame` only in a `test_colour_scale` check, and `VideoWriter` only in the two tests' MPEG-4 assumptions; the rest are comments. So the GUI's GO! and the script's movie branch were the only two movie writers, and both now call `write_movie`. `git grep -w frames` over the `.m` files shows no other live use of a `frames` variable outside `write_movie.m`, the tests and the golden harness's own local cell. `go_button_callback` is still called only as the GO! button's `Callback`. The only tracked non-`.m` files are `.gitignore`, this plan, the README, a title only, and the golden reference. No ancestral or excluded directory remains (O1.1).

**Evidence, the real GUI.** A scratch runner, `run_b229_gui`, ran each case in its own `matlab -batch` process, from a scratch folder in the scratchpad, outside the repo, as the current folder, so the movie landed there. For HEAD it put a copy of HEAD's `mandelbrot_gui.m`, from `git show`, first on the path. It set the root default `WindowStyle` to `'normal'` for the run and restored this user's `'docked'` afterwards, and opened a pool with `parpool` before anything else, so that the pool's start is in neither case's numbers. It launched the GUI and hid the figure, switched to Movie through the mode group's `SelectionChangedFcn`, typed `1` into the zoom-level box, `10` (300 frames) or `20` (600 frames) into the movie-time box, and `-0.75` and `0.1` into the centre boxes, each through its `Callback`, and pressed GO! through its `Callback`. Around GO! it read the process's peak working set, `System.Diagnostics.Process.GetCurrentProcess().PeakWorkingSet64`, which only rises, so the rise during GO! is GO!'s own peak above everything before it. It then opened the movie with `VideoReader`, renamed it, closed the figure and deleted the pool. R2024a, verbatim (a startup warning from this user's own path is left out, and the scratch folder's full path is cut):

```
head: mandelbrot_gui resolves to ...\scratchpad\b229\head\mandelbrot_gui.m
head: files in run folder before: 0
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
head: pool of 10 workers
head: before GO!: peak working set 1454 MB, MATLAB in use 2686 MB
Elapsed time is 47.546154 seconds.
head: GO! took 50.0 s; peak working set 2768 MB, up 1314 MB during GO!
head: movie.mp4: 300 frames, 1100x600, 30 frames/s, 9715967 bytes
head: frame buffer the size of the whole movie: 566 MB
Parallel pool using the 'Processes' profile is shutting down.

fix: mandelbrot_gui resolves to G:\My Drive\coding projects\mandelbrot-explorer\mandelbrot_gui.m
fix: files in run folder before: 1
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
fix: pool of 10 workers
fix: before GO!: peak working set 1469 MB, MATLAB in use 2718 MB
Elapsed time is 49.981530 seconds.
fix: GO! took 50.0 s; peak working set 1835 MB, up 367 MB during GO!
fix: movie.mp4: 300 frames, 1100x600, 30 frames/s, 9715967 bytes
fix: frame buffer the size of the whole movie: 566 MB
Parallel pool using the 'Processes' profile is shutting down.

fix: mandelbrot_gui resolves to G:\My Drive\coding projects\mandelbrot-explorer\mandelbrot_gui.m
fix: files in run folder before: 2
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
fix: pool of 10 workers
fix: before GO!: peak working set 1447 MB, MATLAB in use 2660 MB
Elapsed time is 95.878403 seconds.
fix: GO! took 95.9 s; peak working set 1831 MB, up 384 MB during GO!
fix: movie.mp4: 600 frames, 1100x600, 30 frames/s, 20276155 bytes
fix: frame buffer the size of the whole movie: 1133 MB
Parallel pool using the 'Processes' profile is shutting down.
```

On HEAD, the 300-frame movie raised the peak by 1314 MB, about 2.3 times its 566 MB of frames, which presumably pass through more than one buffer on their way from the workers into the file. With the fix it raised it by 367 MB, and doubling the movie to 600 frames, 1133 MB of frames, raised it by 384 MB, so the fix's peak does not grow with the movie's length; what is left is the 40-frame block, 76 MB, in its copies, and the encoder. HEAD's `Elapsed time` is the rendering alone and the fix's includes the encoding, and GO! took 50.0 s both ways, so the waits at the end of each of the 8 blocks cost no measurable time here.

**Evidence, the two movies compared.** The script's movie was run the same way by a second runner, `run_b229_script`, on a scratch copy of HEAD's `mandelbrot.m` and of the fixed one, each with `app_mode = 'movie'` the only difference, as in B2.21, so its 50 frames went through two blocks, 40 and 10. Both printed one Advanpix warning per worker, as before (B2.4). Each pair of movies was then decoded frame by frame with `readFrame` and compared with `isequal`, R2024a, verbatim:

```
head: movie.mp4: 50 frames, 500x500, 30 frames/s, 855794 bytes
fix: movie.mp4: 50 frames, 500x500, 30 frames/s, 855794 bytes
head_gui.mp4 vs fix_gui.mp4: 300 and 300 frames; 300 compared, 300 identical, largest difference 0 grey levels; left over 0, 0
head_script.mp4 vs fix_script.mp4: 50 and 50 frames; 50 compared, 50 identical, largest difference 0 grey levels; left over 0, 0
```

Both movies decode to exactly the same frames, in the same order, as HEAD's, bit for bit, the GUI's across 8 blocks. The files are the same size, and `cmp -l` finds 6 differing bytes in the GUI pair and 12 in the script pair, all in the `moov` box at the end of the file, in the `mvhd` and following header fields that hold the creation and modification times, as B2.21 found. Every movie was deleted afterwards, and each batch's pool closed with its process.

**Tests.** New test class `tests/test_write_movie.m`, five tests. Two test `movie_chunks` alone: for seven cases, among them a short last block, a block larger than the movie, a block of 1 and no frames, the bounds are as expected and, concatenated, run through `1:n_frames` exactly once in order; and seven bad counts are refused with `movie_chunks:invalid_input`. Three write small movies, 64 by 48 pixels, in a `WorkingFolderFixture`'s temporary folder, skipped by assumption where `VideoWriter` has no MPEG-4 profile (B3.2). Their frames are built from builtins only, so that the workers need no repo function. One writes 10 flat grey frames, frame k at level 20k, in blocks of 3, 3, 3 and 1, and again with the default block, and checks from each decoded frame's mean that the frames are all there and in order. One writes a moving pattern in blocks of 3 and in one block of 10, and checks that the two decode identically, which is the property the fix rests on. One makes frame 5 invalid, 4 colour planes, which `im2frame` refuses, checks that `write_movie` errors, and that the file it leaves is closed, holds the first block, 3 frames, and can be deleted. The class closes any pool its `parfor` loops opened, in a `TestClassSetup` teardown, as the GO! test does. To see that the tests can fail, I ran them against two broken copies of `write_movie.m`, put back afterwards. With the blocks written last first, three tests failed: the order, the block-size and the failed-frame tests. With the `onCleanup` line removed, the failed-frame test still passed: `VideoWriter` closes its file when the object is deleted, as it is when the error leaves `write_movie`, so the `onCleanup` makes explicit what the object already did, and the test checks the result, not the mechanism. `go_leaves_the_view_alone` passes unchanged. `mandelbrot_test_case` and `test_mandelbrot_gui` name the new class in their help.

**Golden reference and checks.** The fix only touches the movies, which the harness deliberately avoids, so replay was expected to pass, and did: `golden_harness replay: all 12 entries identical`. `buildtool`, R2024a, exit status 0, verbatim (the startup path warning left out):

```
** Starting check
Analysis Summary:
    Total Files: 33
         Errors: 0 (Threshold: 0)
       Warnings: 78 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 20.845594 seconds.
Parallel pool using the 'Processes' profile is shutting down.
......... .......... .......... ..Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
...Parallel pool using the 'Processes' profile is shutting down.


Test Summary:
    Total Tests: 135
         Passed: 135
         Failed: 0
     Incomplete: 0
       Duration: 106.8758 seconds testing time.
                 
** Finished test
```

That is B2.28's 130 tests and the 5 new ones. The run is about 30 s longer, most of it the second pool's start, for the new class. `checkcode` gives `mandelbrot.m` 1 message, where HEAD's had 6: the five `Avoid using GLOBAL variable ... in a PARFOR loop` messages are gone, since the globals are now read into the frame handle before any worker sees it. `mandelbrot_gui.m` has 39, where HEAD's had 44. `movie_chunks.m` has none, and `write_movie.m` none, after a `%#ok<PFBNS>` on the `parfor` line, whose message, that the whole handle `render_frame` is a broadcast variable, is the intent: one handle, sent once per block. The new test file has 1, a suggestion to move `VideoReader` out of a loop. Every touched line is 100 characters or fewer, with LF line endings; `buildfile.m`'s one 101-character line is untouched. `git status --ignored` lists no new movie: the only one is `movie.mp4` at the repo root, an ignored, empty file dated 2026-11-25 22:01, there before this item began, unchanged, so I left it alone.

**What else this closes.** Nothing else. B2.30 now has a note that the script no longer has a `frames` variable, so the stale-frames case it describes is gone, and that no other variable of the script is filled by index; it stays open for `clear variables` itself. O2.7 has a note that both frame loops are now in `write_movie`, and where T5's lines now sit. B3.8 (the GUI movie's single colormap) is untouched: `movie_frame_renderer` captures `cmap` when GO! is pressed, as the loop did. Section 2's entry-point table says that GO! writes the movie a block at a time, and Q2 lists the choices. The Stage 2 log says that the GUI's `toc;` suppresses the elapsed time; it does not, as the GUI runs above show, which is harmless, so I did not file it. The 0.4 heading stays ☑️, since no 🔴 item is open. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.30 — the caller's workspace</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: the `clear variables` statement at the top of `mandelbrot.m`, just after the help and before the `global` line. It was still there, and it was the only statement of its kind in the repo: `git grep -n -I --untracked -i -e "clear variables" -e "clear all" -e clearvars -e "\bclear\b"` finds, apart from it, only comments and the tests' `clear('use_multiprecision')`. A script runs in its caller's workspace, so typing `mandelbrot` at the prompt deleted every variable in the base workspace, with no warning; the runs below show it. It did not even reset the script's state, since it leaves the globals alone (O2.2).

**The fix.** I deleted the line, and the blank line after it, so the script now starts with its `global` declaration. B2.30's original worry, that the script's own leftovers would then survive into the next run, needed every variable the script reads to be assigned before it is read, on every path, and I checked each one. The ten globals, `center`, `location`, `width`, `resolution`, `depth_levels`, `log_colour`, `app_mode`, `computation_mode`, `zoom_rect_frac` and `zoom_rect_size`, are declared first; eight are assigned whole in the parameter block, and the explore branch assigns `zoom_rect_size` and `width` before it reads them, while the movie branch reads neither. The script's other variables are `initial_width`, assigned in the parameter block, and, in the movie branch only, `zoom_frac`, `n_zooms`, `progress_bar`, `colour_frame` and `render_frame`, each assigned whole before its first use and none filled by index, so a leftover from an earlier run is overwritten before anything reads it. `render_frame` captures the values of the run that makes it, and `write_movie` builds its blocks afresh on every call (B2.29). In explore mode `show_frame` writes the globals `cmap` and `depth_map`, which the script does not read. I did not clear only the script's own variables instead: a leftover can do nothing, and such a `clear` would still delete a caller's variable that happened to share one of those names. Making the script a function would isolate it completely, but that is O2.1 and O2.4's job.

**What the fix leaves as it was, and what it changes for a caller.** The ten globals are still declared in the caller's workspace and keep their values from one run to the next, as they did under HEAD, whose `clear variables` never cleared them. A caller's ordinary variable with one of their names is now taken over by the global, with R2024a's warning `MATLAB:declareGlobalBeforeUse`, "The value of local variables may have been changed to match the globals"; under HEAD it was deleted silently, with everything else. The warning goes on to say that future versions will require a variable to be declared global before it is used, so in some later release that case may become an error rather than a warning. And since the script no longer empties the workspace, a caller's variable named like a function the script calls now shadows that function, as in any script: with `strcmp = 5` in the base workspace, the fix stops with `MATLAB:badsubscript` at `strcmp(app_mode, 'explore')`, where HEAD's ran, having deleted it. Both are the price of running in the caller's workspace at all, and both end when the script becomes a function or is deleted (O2.1, Q3), so I did not file either as a new bug. The script's help now says all of this in a new paragraph, in place of the sentence about its `clear variables`: that it runs in the caller's workspace and leaves the variables it finds there alone, that a caller's variable with a global's name is taken over with that warning, that the globals keep their values between runs, which of its other variables stay behind and why that is harmless, and that a caller's variable named like a function it calls, `figure` or `hot` for example, would shadow it.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -w mandelbrot -- '*.m'` finds the script run in live code only by `run_script` in `tests/test_mandelbrot.m`; every other hit is a comment. The only tracked non-`.m` files are `.gitignore`, this plan, the README, a title only, and the golden reference; the golden harness does not run the script, as its help says. No ancestral or excluded directory remains (O1.1). In the plan, O2.2 quoted the line and now has a note that it is gone, and section 2's entry-point row no longer says the script clears the caller's workspace.

**Evidence, explore mode.** A scratch runner, `run_b230_explore`, a function, so that its own workspace is not the one under test, ran in its own `matlab -batch` process, from a scratch folder outside the repo, for HEAD with a copy of HEAD's `mandelbrot.m` from `git show` first on the path, and for the fix with the repo's. It cleared the globals, set `sentinel = 42` and `user_cell = {1, 'two'}` in the base workspace, and ran `evalin('base', 'mandelbrot')` four times. After each run it checked both variables, listed the base workspace, and recorded the new figure's window style, menu bar, pixel position, depth image and two mouse callbacks, and the twelve globals the script and `show_frame` write, then closed the figure; runs 2, 3 and 4 were compared with run 1 by `isequaln`, since the frame's interior is NaN. Before run 3 it made `width` an ordinary base variable, `clear width; width = 7`; before run 4 it set `strcmp = 5`. It did not touch the root graphics defaults, and checked that they were unchanged at the end. R2024a, verbatim (the startup path warning left out, the scratch folder's path cut):

```
head: mandelbrot resolves to ...\scratchpad\b230\head\mandelbrot.m
head: base before run 1: sentinel user_cell
head: run 1: sentinel and user_cell survived: 0; last warning id: ""
head: run 1: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution width zoom_rect_frac zoom_rect_size
head: run 2: sentinel and user_cell survived: 0; last warning id: ""
head: run 2: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution width zoom_rect_frac zoom_rect_size
head: run 2 figure, image, callbacks and globals identical to run 1 (isequaln, NaN = NaN): 1
head: run 3: sentinel and user_cell survived: 0; last warning id: ""
head: run 3: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution width zoom_rect_frac zoom_rect_size
head: run 3 (caller local width = 7 first): identical to run 1 (isequaln, NaN = NaN): 1
head: run 4: sentinel and user_cell survived: 0; last warning id: ""
head: run 4: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution width zoom_rect_frac zoom_rect_size
head: run 4 (caller variable strcmp = 5 first): ran, identical to run 1 (isequaln, NaN = NaN): 1
head: root defaults unchanged: 1
head: figures left open: 0

fix: mandelbrot resolves to G:\My Drive\coding projects\mandelbrot-explorer\mandelbrot.m
fix: base before run 1: sentinel user_cell
fix: run 1: sentinel and user_cell survived: 1; last warning id: ""
fix: run 1: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution sentinel user_cell width zoom_rect_frac zoom_rect_size
fix: run 2: sentinel and user_cell survived: 1; last warning id: ""
fix: run 2: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution sentinel user_cell width zoom_rect_frac zoom_rect_size
fix: run 2 figure, image, callbacks and globals identical to run 1 (isequaln, NaN = NaN): 1
[Warning: The value of local variables may have been changed to match the globals.  Future versions of MATLAB will require that you declare a variable to be global before you use
that variable.] 
[> In mandelbrot (line 61)
In run_b230_explore>run_once (line 42)
In run_b230_explore (line 20)] 
fix: run 3: sentinel and user_cell survived: 1; last warning id: "MATLAB:declareGlobalBeforeUse"
fix: run 3: base after: app_mode center computation_mode depth_levels initial_width location log_colour resolution sentinel user_cell width zoom_rect_frac zoom_rect_size
fix: run 3 (caller local width = 7 first): identical to run 1 (isequaln, NaN = NaN): 1
fix: run 4 (caller variable strcmp = 5 first): error MATLAB:badsubscript: Index in position 1 exceeds array bounds. Index must not exceed 1.
fix: root defaults unchanged: 1
fix: figures left open: 0
```

HEAD destroyed both variables on the first run, and the fix kept them through every run. Under both, the second run, and the third after a caller's `width`, left exactly the state the first did, so the deleted line was doing nothing a second run needed. The fix's base workspace gains only the script's own names, the same ones HEAD's held.

**Evidence, movie mode.** A second runner, `run_b230_movie`, ran each case in its own `matlab -batch` process, with a scratch folder outside the repo, in the scratchpad, as the current folder, so the movies landed there. It used scratch copies of HEAD's `mandelbrot.m` and of the fixed one, each with `app_mode = 'movie'` and `n_zooms = 6`, and a second copy of each with `n_zooms = 3`, those two lines the only differences, copied in turn into the folder as `mandelbrot.m`. It opened a pool with `parpool` first, cleared the globals, set `sentinel = 42` in the base workspace, and ran `evalin('base', 'mandelbrot')` three times, with 6, 6 and then 3 frames, the last being B2.30's shorter-after-longer case, renaming each `movie.mp4` and closing the hidden figure. It then decoded every movie frame by frame with `readFrame`, and a third process compared HEAD's frames with the fix's. R2024a, verbatim (the startup path warning, the five Advanpix warnings per process (B2.4) and the `Elapsed time` lines left out, the scratch path cut):

```
head: files in run folder before: 0
head: mandelbrot resolves to ...\scratchpad\b230\movies\mandelbrot.m
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
head: run 1 (movie6): sentinel survived: 0; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution width zoom_frac zoom_rect_frac zoom_rect_size
head: run 2 (movie6): sentinel survived: 0; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution width zoom_frac zoom_rect_frac zoom_rect_size
head: run 3 (movie3): sentinel survived: 0; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution width zoom_frac zoom_rect_frac zoom_rect_size
head: frames decoded: 6, 6, 3
head: run 2 decodes identically to run 1: 1
head: run 3 decodes identically to run 1's first 3 frames: 1
head: root defaults unchanged: 1
Parallel pool using the 'Processes' profile is shutting down.

fix: files in run folder before: 3
fix: mandelbrot resolves to ...\scratchpad\b230\movies\mandelbrot.m
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
fix: run 1 (movie6): sentinel survived: 1; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution sentinel width zoom_frac zoom_rect_frac zoom_rect_size
fix: run 2 (movie6): sentinel survived: 1; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution sentinel width zoom_frac zoom_rect_frac zoom_rect_size
fix: run 3 (movie3): sentinel survived: 1; base after: app_mode center colour_frame computation_mode depth_levels initial_width location log_colour n_zooms progress_bar render_frame resolution sentinel width zoom_frac zoom_rect_frac zoom_rect_size
fix: frames decoded: 6, 6, 3
fix: run 2 decodes identically to run 1: 1
fix: run 3 decodes identically to run 1's first 3 frames: 1
fix: root defaults unchanged: 1
Parallel pool using the 'Processes' profile is shutting down.

run 1: head and fix decode identically: 1
run 2: head and fix decode identically: 1
run 3: head and fix decode identically: 1
```

The fix kept the sentinel through all three movies, and its repeated and shorter runs decode exactly as HEAD's do, frame for frame; the 3-frame movie after the 6-frame one holds 3 frames, the first 3 of the longer one, with no tail carried over. The "files in run folder before: 3" is HEAD's three renamed movies. The scratch folder, with every movie and both `.mat` files of decoded frames, was deleted afterwards, and each pool was closed by its runner.

**Tests.** `tests/test_mandelbrot.m` already ran the script through a one-line local function, `run_script`, because the script's `clear variables` would otherwise have cleared the test's own workspace. That function is the script's caller in the test, so the check belongs there: `run_script` now sets a variable of its own, `sentinel = {'set by the caller', 42}`, runs the script, and returns that variable as the script left it, or `'cleared'` if it no longer exists, and the test verifies that it comes back unchanged ("the caller's own variable survives the script (B2.30)"). The local function stays, now so that the script's globals and other variables land in its workspace rather than the test's, and the class help says so, in place of the sentence about `clear variables`. To see that the check can fail, I put HEAD's `mandelbrot.m` in the repo for one run, since the test's `PathFixture` puts the repo root first on the path, and put the fixed file back afterwards, checked with `cmp`: the test then failed on exactly this check, `Actual char: cleared`, and it passes with the fix.

**Golden reference and checks.** The fix touches only the script, which the harness deliberately avoids, so replay was expected to pass, and did: `golden_harness replay: all 12 entries identical`. `buildtool`, R2024a, exit status 0, verbatim (the startup path warning left out):

```
** Starting check
Analysis Summary:
    Total Files: 33
         Errors: 0 (Threshold: 0)
       Warnings: 78 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 20.793243 seconds.
Parallel pool using the 'Processes' profile is shutting down.
......... .......... .......... ..Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
...Parallel pool using the 'Processes' profile is shutting down.


Test Summary:
    Total Tests: 135
         Passed: 135
         Failed: 0
     Incomplete: 0
       Duration: 106.6399 seconds testing time.
                 
** Finished test
```

That is B2.29's 135 tests, all passing. `checkcode` gives `mandelbrot.m` 1 message and `tests/test_mandelbrot.m` 3, all the `global` advisory, as HEAD's did. Every touched line is 100 characters or fewer, with LF line endings. `git status --ignored` lists no new movie: the only one is `movie.mp4` at the repo root, the ignored, empty file dated 2026-11-25 22:01 that B2.29 found, unchanged.

**What else this closes.** Nothing else. O2.2 still stands: the globals are untouched and still keep their values between runs. The 0.4 heading stays ☑️, since no 🔴 item is open. No new bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.31 — near-black colormap rows</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, in `escape_colormap`, and it was still there as recorded. The function drops a pure black first row (gray, copper) and errors on any other pure black row, but tests for black in double precision. A row such as `hot(1095)`'s first, `[1/410 0 0]`, is not black in double precision, yet 8-bit output draws it `[0 0 0]`, the interior's colour. `mandelbrot.m`'s movie did not go through `escape_colormap` at all: it called `hot(colour_scale(frame))` directly, which B2.13 left because the helper returned exactly `hot(n)` for hot. With a fix in the helper that is no longer so, so the script's movie would have kept the bug unless it called the helper too.

**Which 8-bit rule applies.** The item said that the screen and `im2frame` round down; B2.25 had shown it for `im2frame` and matched `getframe` to it on its frames. To be sure of the exact rule at the threshold, a scratch function put about 60 values, around the 8-bit levels 0, 1, 2, 3, 127 and 254 (offsets from -0.5 to +0.99 of a step of 1/255, including a few ulps either side of each level), through `im2frame`, through a truecolor `image` read back with `getframe`, and through a scaled `imagesc` whose colormap held the values, read back the same way, in an invisible 6-pixels-per-value figure. The summary lines, verbatim, R2024a (24.1.0.2537033):

```
im2frame == floor(255v): 1, == round: 0
screen truecolor == floor: 0, == round: 1
screen colormap  == floor: 1, == round: 0
random 5000: im2frame == floor(255v): 1
(1/255)*255 == 1: 1; floor: 1
```

So the two paths that draw escapes, the colormap on screen and `im2frame` in both movies, give a channel `floor(255 * v)` exactly, ulps included; a value of exactly 1/255 becomes level 1. A truecolor image on screen rounds instead, but the app draws only its interior overlay that way, which is exactly `[0 0 0]` under either rule. A row is therefore drawn black precisely when `floor(255 * v) == 0` in all three channels, and that is the test the fix uses, so the test cannot disagree with the output by an ulp at the threshold.

**The choice.** I weighed three ways to make such rows non-black while keeping `n` rows and their order. (a) Drop as many leading rows as 8 bits draw black, building the map longer, as gray and copper already lose their first row. That shifts every row of the map by a fraction of a row, so in 8 bits many rows change by a level, and a map with one offending row would no longer match `cmap_name(n)` anywhere. (b) Cap each map's length at the last length with no offending row. That would break `colour_scale`'s guarantee that distinct depths get distinct rows, and it is a per-map table to maintain. (c) Raise only the offending rows, each to the darkest colour 8 bits can draw in that row's own hue, and leave every other row bit for bit alone. I chose (c), as the least visible change: an offending row moves by less than one 8-bit step (at most 0.96 of a step, below), only the rows that were drawn black change on screen, and they change from `[0 0 0]` to the next colour up in the map's own hue. Raising in proportion, rather than clamping each channel to 1/255, keeps the hue: hot's dark red stays red, `[1 0 0]` in 8 bits, where a per-channel clamp would make it `[1 1 1]`, a grey. Several offending rows in one map all become the same 8-bit colour, as they were already all the same colour, black, before; they now differ from the interior, though not from each other, and with more rows than the map has 8-bit colours that is unavoidable (B2.35).

**The fix.** In `escape_colormap.m`, after the existing drop of a pure black first row and the existing `escape_colormap:black_row` check, which stays before the new step so that a pure black row still errors instead of dividing 0 by 0, two lines: `too_dark = all(floor(255 * cmap) == 0, 2);` and `cmap(too_dark, :) = cmap(too_dark, :) ./ max(cmap(too_dark, :), [], 2) / 255;`. The brightest channel of each such row becomes `max / max / 255`, which is exactly 1, then exactly the double 1/255, and the experiment above shows that this floors to level 1; the other channels scale with it and stay below 1/255. A map with no offending row skips the assignment and is returned unchanged. The header's second paragraph explains the 8-bit rule, which maps have such rows from which length, what is raised and to what, and that the map keeps its length and its 8-bit order; the summary line and the Output now say that no row is drawn black in 8 bits, and See also adds `COLOUR_SCALE` and `IM2FRAME`. `mandelbrot.m`'s movie now colours each frame with `depth_to_rgb(frame, escape_colormap('hot', colour_scale(frame)))`, exactly the map `show_frame` installs on a figure without `cmap_name`, so the script's movie is coloured as its explore mode is; its header and loop comment say so, and the header's example of a shadowable function name changed from `hot`, which the script no longer calls, to `colour_scale`. `show_frame`'s and `depth_to_rgb`'s headers now say that `escape_colormap` never returns a row that 8 bits draw black, and no longer say that hot's map is `hot(n)`; their code is unchanged. `mandelbrot_gui` is unchanged: its movie takes the global `cmap`, which `show_frame` fills from `escape_colormap`, so it gets the fix; its startup `cmap = hot(depth_levels)`, which nothing reads before the first `show_frame` replaces it, is `hot(50)` and needs none.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I -e escape_colormap -e "hot(" -e "im2frame" -e "colormap("` over every tracked file, this plan aside, lists every place that makes an escape colormap or turns one into 8 bits. They are: `show_frame` (through `escape_colormap`, the screen and, through `cmap`, the GUI's movie); `mandelbrot.m`'s movie (`hot(` before, `escape_colormap` now); `mandelbrot_gui`'s startup `cmap`; `write_movie`, which calls `im2frame` on frames it is given and makes no colormap; and the tests. In the tests, `test_explore_click` and `test_explore_mouse_move` set `cmap = hot(depth_levels)` as a fixture only; `test_colour_scale` and `test_depth_to_rgb` use `hot(n)` with `n` below 683 to test `colour_scale` and `depth_to_rgb`, except in the two places that say they colour a frame as the app does, which I changed to `escape_colormap('hot', ...)` (identical there, since their maps are far shorter than 683 rows); `test_mandelbrot_gui` checks the menu's maps. No ancestral or excluded directory remains (O1.1), and the README names none of these.

**Evidence, the maps.** I saved HEAD's `escape_colormap` as `old_escape_colormap` in a scratch folder outside the repo. A scratch function built every one of the 13 menu maps at every length from 1 to 2000 with both, and counted, per map: the first length at which HEAD has a row drawn black (`floor(255 * v) == 0` in every channel), how many lengths have one, and the most such rows in one map; the lengths with one after the fix; whether every result has `n` rows; whether the fix is `isequal` to HEAD wherever HEAD had no such row; whether only those rows change, and only upwards; whether every channel that HEAD's map brightens row by row is still non-decreasing in 8 bits; and the largest raise, in 8-bit steps. Verbatim, R2024a:

```
map      firstbad HEADbad_n HEADbadrows  FIXbad_n    sizeOK  eqWhenOK onlyBadChg mono8kept  maxRaise
jet             0         0         0         0         1         1         1         1   0.00000
hsv             0         0         0         0         1         1         1         1   0.00000
hot           683      1318         2         0         1         1         1         1   0.66000
cool            0         0         0         0         1         1         1         1   0.00000
spring          0         0         0         0         1         1         1         1   0.00000
summer          0         0         0         0         1         1         1         1   0.00000
autumn          0         0         0         0         1         1         1         1   0.00000
winter          0         0         0         0         1         1         1         1   0.00000
gray          256      1745         7         0         1         1         1         1   0.87250
bone           86      1915         7         0         1         1         1         1   0.95750
copper        319      1682         6         0         1         1         1         1   0.84062
pink            0         0         0         0         1         1         1         1   0.00000
lines           0         0         0         0         1         1         1         1   0.00000
(firstbad: first n with a row drawn black, HEAD; HEADbad_n: lengths of 1..2000 with one;
 HEADbadrows: most such rows in one map; FIXbad_n: lengths with one after the fix;
 eqWhenOK: fix isequal HEAD wherever HEAD had none; onlyBadChg: only those rows change,
 upward; mono8kept: 8-bit monotone per channel wherever HEAD was; maxRaise in 8-bit steps)
ALL OK: 1
hot 1095 row1 HEAD [0.002439 0 0]  fix [0.003922 0 0]  8bit fix [1 0 0]  8bit row2 [1 0 0]
bone 195: rows raised 1; row1 HEAD [0 0 0.001712]  fix [0 0 0.003922]  8bit fix [0 0 1]  8bit row 2 [1 1 2]
gray 2000: rows raised [1 2 3 4 5 6 7]; 8bit of them [1 1 1]
24.1.0.2537033 (R2024a)
```

The thresholds the item recorded, 86, 256, 319 and 683, are confirmed, and from each of them every longer length is affected (2000 - 682 = 1318 for hot). After the fix no length of any map has a row drawn black. Hot below 683 rows, and so hot at every setting the app's default can reach, is bit for bit what it was. In `hot(1095)` the raised first row and the second share the 8-bit colour `[1 0 0]`, which is the 8-bit merging filed as B2.35, not something the fix adds: on HEAD the first row was black and the second `[1 0 0]`.

**Evidence, the frames.** A second scratch function drew the first harness frame (centre -0.5, width 3, 60 by 40, CPU) with HEAD's `show_frame` calling `old_escape_colormap` and with the current one, in `'movie'` mode, in an invisible, undocked, white figure at six screen pixels per frame pixel, with `cmap_name` set to the map named, and sampled `getframe` at every pixel centre, as B2.25 did. The GUI's movie frame is `im2frame(depth_to_rgb(frame, cmap))`, `cmap` being the global `show_frame` installed. For hot, `mandelbrot.m`'s movie frame is `im2frame` of `depth_to_rgb` with HEAD's `hot(colour_scale(frame))` or the fix's `escape_colormap('hot', colour_scale(frame))`, and the script asserts that this map equals `cmap`. The columns: `n` rows; `distinct` escape depths; `colours`, the distinct screen colours among the escapes; `int_blk`, 1 if every interior pixel is black on screen; `esc_scr`, `esc_mov` and `esc_mm`, the escaped pixels drawn black on screen, in the GUI's movie and in `mandelbrot.m`'s; and the pixels on which screen and GUI movie agree. Verbatim, R2024a:

```
map    levl  log impl     n distinct  colours  int_blk  esc_scr  esc_mov   esc_mm screen==movie
hot     400    1 HEAD  1095       52       52        1       96       96       96     2400/2400
hot     400    1 fix   1095       52       52        1        0        0        0     2400/2400
hot    2000    1 HEAD  1205       54       54        1       96       96       96     2400/2400
hot    2000    1 fix   1205       54       54        1        0        0        0     2400/2400
hot    2000    0 HEAD   680       54       54        1        0        0        0     2400/2400
hot    2000    0 fix    680       54       54        1        0        0        0     2400/2400
hot      50    1 HEAD   190       38       38        1        0        0        0     2400/2400
hot      50    1 fix    190       38       38        1        0        0        0     2400/2400
bone     50    1 HEAD   190       38       38        1       96       96      NaN     2400/2400
bone     50    1 fix    190       38       38        1        0        0      NaN     2400/2400
bone    400    1 HEAD  1095       52       51        1       96       96      NaN     2400/2400
bone    400    1 fix   1095       52       51        1        0        0      NaN     2400/2400
gray    400    1 HEAD  1095       52       51        1       96       96      NaN     2400/2400
gray    400    1 fix   1095       52       51        1        0        0      NaN     2400/2400
gray   2000    0 HEAD   680       54       30        1      304      304      NaN     2400/2400
gray   2000    0 fix    680       54       29        1        0        0      NaN     2400/2400
copper  400    1 HEAD  1095       52       51        1       96       96      NaN     2400/2400
copper  400    1 fix   1095       52       51        1        0        0      NaN     2400/2400
(int_blk: every interior pixel black on screen; esc_scr/esc_mov/esc_mm: escaped pixels
 drawn black on screen / in the GUI movie's im2frame / in mandelbrot.m's, hot only)
24.1.0.2537033 (R2024a)
```

B2.25's evidence case, hot at 400 and 2000 levels in log colour, goes from 96 black escape pixels to none, on screen and in both movies, and so does bone at the default 50 levels in log colour, the case reachable from the GUI's launch settings by choosing Bone. The interior is black on screen in every case, and the screen and the movie still agree on every pixel. Where an 8-bit colour is shared, the count of colours does not rise: under gray at 2000 levels, the 304 formerly black pixels, of several depths, now take `[1 1 1]`, which a deeper depth already had, so the count drops by the one colour, black, that they had shared with the interior. Hot, the default, at 50 levels is unchanged, as is linear colour at 2000 levels, whose 680 rows are below hot's threshold.

**Tests.** A new class, `tests/test_escape_colormap.m`, has six tests:

- `eight_bit_rule_rounds_down`: `im2frame` takes 0, 0.99, 1, 1.5 and 2 steps to levels 0, 0, 1, 1 and 2, the rule the fix relies on.
- `no_row_is_black_in_8_bits`: every one of the 13 menu maps, at every length from 1 to 2000, has `n` rows, none with `floor(255 * v) == 0` throughout.
- `maps_with_no_dark_row_are_unchanged`: hot at 1, 50, 195 and 682 rows is `hot(n)`; jet at 2000 is `jet(2000)`; bone at 85 is `bone(85)`; gray at 255 is `gray(256)` without its first row.
- `dark_rows_are_raised_one_step_in_their_hue`: hot at 1095 rows has first row `[1 0 0] / 255` and is otherwise `hot(1095)`; bone at 195 has first row `[0 0 1] / 255` and is otherwise `bone(195)`; `im2frame` draws that row `[0 0 1]`.
- `eight_bit_order_is_kept`: gray, bone, copper and hot at 100, 300, 700 and 2000 rows are non-decreasing in every channel in 8 bits.
- `long_map_frame_has_no_black_escape`: the harness frame at 400 levels in log colour (1095 rows), drawn by `show_frame` and read back with `getframe`, and as `mandelbrot.m`'s movie makes it, has no escape pixel drawn black and every interior pixel black. It saves and restores the globals `show_frame` uses.

`test_mandelbrot_gui/colormap_menu_sets_escape_colours` already checked, for each menu entry, the installed map and each map from 1 to 256 rows for a black row; its two checks now use the 8-bit test, `floor(255 * v) == 0`, in place of `== 0`. `test_colour_scale/screen_matches_movie_frame` and `test_depth_to_rgb/interior_differs_from_shallowest_escape` now take their map from `escape_colormap('hot', ...)`, as the app does; `test_depth_to_rgb`'s header and See also, and `mandelbrot_test_case`'s See also, name the new class.

To show that the tests catch the bug, I ran the new class and the four changed test files in a scratch copy of the HEAD tree (`git archive HEAD`). Verbatim, apart from the per-test table and the failure diagnostics:

```
Failure Summary:

     Name                                                             Failed  Incomplete  Reason(s)
    ==============================================================================================================
     test_escape_colormap/no_row_is_black_in_8_bits                     X                 Failed by verification.
     test_escape_colormap/dark_rows_are_raised_one_step_in_their_hue    X                 Failed by verification.
     test_escape_colormap/long_map_frame_has_no_black_escape            X                 Failed by verification.
     test_mandelbrot_gui/colormap_menu_sets_escape_colours              X                 Failed by verification.
35 passed, 4 failed, 0 incomplete
```

The other three new tests pass on HEAD as they should: the 8-bit rule is MATLAB's, the unchanged maps were unchanged on HEAD too, and the 8-bit order held on HEAD as well, with black at the bottom.

**Golden reference and checks.** The harness checksums depth maps, not colours, and `generate_frame` did not change, so replay was expected to pass unchanged. It does, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, HEAD → fix:

| file | before | after |
|---|---|---|
| `escape_colormap.m` | 0 | 0 |
| `mandelbrot.m` | 1 | 1 (the `global`) |
| `show_frame.m` | 1 | 1 (the `global`) |
| `depth_to_rgb.m` | 0 | 0 |
| `tests/test_escape_colormap.m` | new | 2 (the `global` lines in the test and in its restore helper) |
| `tests/test_mandelbrot_gui.m` | 17 | 17 |
| `tests/test_colour_scale.m` | 2 | 2 |
| `tests/test_depth_to_rgb.m` | 0 | 0 |
| `tests/mandelbrot_test_case.m` | 0 | 0 |

`buildtool check` on the HEAD tree gives 33 files and 78 warnings; with the fix it is 34 files and 80, the new class and its two `global` lines. Every touched line is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0. The check summary is from a second run on the same tree, since the first run's capture began at its `Errors` line; the test part is verbatim from the first:

```
** Starting check
Analysis Summary:
    Total Files: 34
         Errors: 0 (Threshold: 0)
       Warnings: 80 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 21.005628 seconds.
Parallel pool using the 'Processes' profile is shutting down.
... .......... .......... ........Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
.. .Parallel pool using the 'Processes' profile is shutting down.


Test Summary:
    Total Tests: 141
         Passed: 141
         Failed: 0
     Incomplete: 0
       Duration: 116.2 seconds testing time.
                 
** Finished test
```

That is B2.30's 135 tests and the 6 new ones.

**What else this closes.** Nothing else. B3.8 (the GUI movie's single colormap) is untouched; its fix, `escape_colormap(cmap_name, colour_scale(frame))` per frame, would now get this fix with it. B2.13's log says that `mandelbrot.m`'s movie still calls `hot(n)` directly; that stays as the record of that fix, and this entry says why it changed. Section 2's row for `mandelbrot.m`, that each movie frame is coloured as explore mode would draw it, stands, and is now true of hot at every length. Q2 lists the choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** 🟠 B2.35, filed in 0.4: distinct escape depths can share an 8-bit colour when the colormap is longer than its map has 8-bit colours, as in log colour at high colour-level settings with gray, bone or copper; the other half of B2.31's description, which this fix does not address. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.32 — popup menu widths</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: the two popup menus `mandelbrot_gui` builds, `resolution_input` and `color_map`, which are the only popup menus in the repo (`git grep -n -I -i popup` outside this plan finds their two `'Style'` lines and the test helper that skipped them). The item and its B2.27 note still held at HEAD: the resolution menu sat at `[591 8 70 20]`, under its `Set Resolution:` label at `[591 31 88 19]`, with the colormap menu next at `[685 8 120 20]`, and it showed the launch entry as `1100x6...`. The colormap menu, the same bug class, was checked as well.

**The arrow allowance, measured.** A scratch function outside the repo, `measure_popup`, made a visible figure in this session, R2024a, holding a text control and a popup menu in the default font, MS Sans Serif 8 points. For each entry it took the text control's `Extent`, set the menu to that one entry, captured the menu with `getframe` at 300 pixels wide as the reference, and then widened the menu one pixel at a time from 30 until the captured columns of the text itself matched the reference: the narrowest width that draws the entry whole. Every entry gave the same allowance, 19 pixels: the narrowest whole width is the text's `Extent` plus 19. Comparing 6 columns past the text, which reach into the arrow's margin, gave 23 for every entry instead, so 19 is where the text stops being cut short, not where the arrow stops moving. Verbatim, comparing the text's own columns:

```
pad 0 1920x1080      text  58.0  narrowest whole   77  allowance  19.0
pad 0 1100x600       text  52.0  narrowest whole   71  allowance  19.0
pad 0 Summer         text  43.0  narrowest whole   62  allowance  19.0
pad 0 mmmmmmmmmmmm   text 100.0  narrowest whole  119  allowance  19.0
3-entry popup extent, value 2: [0 0 58 19]
3-entry popup extent, value 1: [0 0 58 19]
```

A first run, with the wider comparison, over all 13 colormap names, all 6 resolution entries, `WWWWWWWW` and `mmmmmmmmmmmm`, 18 to 100 pixels of text, gave 23 for every one of them, so the allowance does not depend on the entry. Captures at 4x of the narrowest whole width and one pixel less are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\popup_1100x600_70.png`, which reads `1100x6...`, and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\popup_1100x600_71.png`, which reads `1100x600`; the same pairs for `1920x1080` (76 and 77), `Summer` (61 and 62) and `mmmmmmmmmmmm` (118 and 119) sit beside them. So the 70-pixel menu was one pixel short of the launch entry, and 7 short of `1920x1080`. A menu's own `Extent`, with several entries, gave the widest entry's, 58, whichever was selected, but nothing documents which entry it measures, so the test measures each entry itself.

**The fix.** The resolution menu, in `mandelbrot_gui`, is now `[591 8 88 20]`, as wide as its label, where it was 70. Its widest entry, `1920x1080`, needs 58 + 19 = 77, so 88 leaves 11 pixels to spare. I chose 88 rather than 77 so that the menu lines up with its label, and it moves nothing: the menu's right edge is now 678, 6 pixels short of the colormap menu at 685, the gap its neighbours in the row keep. The row's right edge, 1097, is the GPU checkbox's, so `control_extent`, `fit_figure_to_frame` and the launch figure size are unchanged: the visible launch figure measured 1100 by 656 on HEAD and with the fix, and 1666 by 993 after choosing 1920x1080, in both. The colormap menu is unchanged, since its widest entry, `Summer`, needs 43 + 19 = 62 of its 120. A comment above the resolution menu gives the 19-pixel rule and the 58-pixel entry, and the header's Layout paragraph now says each menu is at least its widest entry's `Extent` plus 19 wide, where it said the menus were aside because of this bug.

**Call sites, and why the list is exhaustive.** No signature changed and the explorer has no new function. `git grep -n -I` over the tracked files for `popup`, `resolution_input` and `591`, outside this plan, finds only `mandelbrot_gui.m` and `tests/test_mandelbrot_gui.m`; nothing else reads the menu's position, and the tests find the menu by its callback, not by its position. The README does not mention the layout. No ancestral or excluded directory remains (O1.1).

**Tests.** In `tests/test_mandelbrot_gui.m`, `verify_row_layout` no longer leaves the menus out. For every visible popup menu it now requires the widest and the tallest of its entries' `Extent`, plus 19 pixels across for the arrow, to fit the menu's `Position` size, whichever entry is selected. A new local helper, `widest_entry`, measures each entry with a hidden text control in the menu's `FontName`, `FontUnits`, `FontSize`, `FontWeight` and `FontAngle`, and deletes it afterwards. `verify_row_layout`'s header and a comment beside the 19 say where it came from. The helper runs in `control_row_is_readable_and_clear_of_the_frame`, at launch and after the smallest and the largest resolution entries in both modes, and in `centre_boxes_fit_full_precision`, in both modes, so both menus are now checked in eight states. To show that the check catches the bug, I copied HEAD's `mandelbrot_gui.m` over the working file, ran those two tests, and copied the fix back, checking with `cmp` that it matched. On HEAD both failed, on exactly 8 verifications, every one of them the resolution menu, for example `launch, Explore: the popupmenu "1920x1080|1280x720|1100x600|858x480|480x360|352x240" at [591 8 70 20] is smaller than its text`; the colormap menu passed in all eight states. With the fix all 16 tests of the class pass. Like B2.26's and B2.27's checks, this depends on how MATLAB draws here; with a wider default font or a wider arrow the allowance may differ, and the check would then fail and name the menu.

**Evidence, the screen.** A scratch function, `capture_row`, launched the GUI with its figure visible, from a `git archive` copy of HEAD and then from the working tree, and saved the bottom 60 pixels of the window in Explore and in Movie mode at launch, and in Explore mode after choosing 1920x1080 through the menu's callback. HEAD's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_head_explore.png`, `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_head_movie.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_head_1920x1080.png`. The fix's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_fix_explore.png`, `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_fix_movie.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b232\row_fix_1920x1080.png`. On HEAD the resolution menu reads `1100x6...`. With the fix it reads `1100x600` at launch, in both modes, and `1920x1080` once that entry is chosen, with its arrow beside the text, and it is as wide as `Set Resolution:` above it. The colormap menu reads `Hot`, and every other control is where it was.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after, with no message added or removed in either file:

| file | before | after |
|---|---|---|
| `mandelbrot_gui.m` | 39 | 39 |
| `tests/test_mandelbrot_gui.m` | 17 | 17 |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0. Its check task, verbatim, from `buildtool check`, and the end of its test task, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 34
         Errors: 0 (Threshold: 0)
       Warnings: 80 (Threshold: Inf)
** Finished check
```

```
Test Summary:
    Total Tests: 141
         Passed: 141
         Failed: 0
     Incomplete: 0
       Duration: 116.1285 seconds testing time.

** Finished test
```

That is B2.31's 141 tests; this item adds no test, only a check inside an existing helper.

**What else this closes.** Nothing else. B2.33 and B2.34 are untouched. Section 2's entry-point table now says both menus show every entry whole, and Q2 lists the 88-pixel choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.33 — 858x480 warning</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: `fit_figure_to_frame` in `mandelbrot_gui`, which `set_resolution` calls, and nothing else does. It measured the window's borders from `Position` and `OuterPosition`, worked out the largest frame the screen's work area holds, and set the figure's `Position`. Then it called `drawnow`, read `Position` back as what the window system allowed, scaled the frame down to fit that if it was smaller, placed the axes in pixels and put them in normalized units. B2.26 saw 858x480 warn in four runs; B2.27 saw it in none of four. The item asked for a genuine attempt to reproduce it first.

**Reproducing it.** A scratch runner outside the repo, `repro_b233`, `cd`s to a repo copy, clears the globals and launches `mandelbrot_gui`, with this user's root default `WindowStyle` left at `'docked'`. In one of four conditions it then leaves the figure visible or hides it, and calls `drawnow` or not, before it selects 858x480 by setting the menu's `Value` and calling its `Callback` as MATLAB would. It prints the figure's pixel position at launch, before the callback, straight after it and 0.5 s later, the axes' pixel position at both times, and the warning. In one process, 10 launches in each condition, in the order visible, visible with `drawnow`, hidden, hidden with `drawnow`, only the very first launch of the 40 warned. In fresh processes, one launch each, visible warned in 6 of 6 and every other condition in none: hidden 0 of 3, visible with `drawnow` 0 of 3, hidden with `drawnow` 0 of 2. Every warning came with the same numbers. HEAD, R2024a, the first launch of the in-process run, verbatim:

```
root DefaultFigureWindowStyle: docked; ScreenSize [1 1 1920 1080]
visible          run  1: launch [411 200 1100 656] pre [411 200 1100 656] | after [415 324 1089 531] axes [121 57 849 475] | late [411 320 1097 536] axes [121.88 57.527 855.24 479.47] | warn "The 858x480 frame does not fit on the screen: it is computed at 858x480 and shown scaled down to 849x475."
visible          run  2: launch [411 202 1100 656] pre [411 202 1100 656] | after [411 322 1097 536] axes [120 57 858 480] | late [411 322 1097 536] axes [120 57 858 480] | warn ""
```

**The cause.** I added four `disp` lines to `fit_figure_to_frame` in a copy of HEAD outside the repo, around its resize, and a `pause(0.5)` after the read-back to see the window later. On the first launch in a process, verbatim:

```
B233 pre: window [411 200 1100 656] outer [407 196 1108 690] screen [1 49 1920 1032]
B233 asked [411 320 1097 536]
B233 read after drawnow [415 324 1089 531] outer [407 316 1105 570]
B233 after pause [411 320 1097 536] outer [403 312 1113 575]
```

On the second launch, the borders measured before the resize were `outer [403 193.5 1116 695]` around the same window, and the size read after `drawnow` was the one asked for. A second scratch function, `probe_transient`, did the same with a plain figure and no GUI: it made a hidden figure, showed it, set its `Position` at once, called `drawnow` and read it back, 8 times in one process. The first figure read `[415 324 1089 531]` and was `[411 320 1097 536]` half a second later, and its outer edge before the resize was `[407 196 1108 690]`; figures 2 to 8 read exactly what was asked, with an outer edge of `[403 192 1116 695]`. So this is MATLAB's, and it comes once a session. Until it has shown a window, MATLAB sizes one with assumed borders, 4 pixels at the sides and bottom and 30 at the top, where this window system draws 8, 8 and 31. Once the window system has drawn the first one, MATLAB keeps its outer edge and reads its inside 4 pixels in from the left and bottom and 8 by 5 pixels smaller, and some time after that gives it the size asked for again. `fit_figure_to_frame` read the size in that moment. It took `[1089 531]` as what the window system allowed, so the frame above the 56-pixel row had room for 475 rows, and it scaled the frame to 849 by 475 and warned. It placed the axes at 849 by 475 pixels and put them in normalized units, as fractions of a 1089 by 531 figure. The figure then went back to 1097 by 536, and the axes went with it: 849 × 1097 / 1089 = 855.24 and 475 × 536 / 531 = 479.47. B2.26's 855.7 by 480 is the same thing before B2.27's strip, when the axes filled the figure's height: 849 × 1029 / 1021 = 855.65. B2.27's four runs were in one session, after other figures, which is why it never saw this; B2.26's four would each have had to be a process's first figure, which its record does not say but its numbers fit. B2.27's note that the visible launch figure on HEAD measured 1092 by 595 is the same moment, at launch: one of the fresh visible runs with `drawnow` here read the launch figure as `[415 204 1092 651]` after the `drawnow`.

**The fix.** `fit_figure_to_frame` no longer reads the size back, so nothing it does depends on when the window system finishes. It computes the frame shown, `round(min([1, room ./ resolution]) * resolution)`, from the work area and the borders, as before, and asks for a figure that size plus the row. It then sets the axes' `Position` in normalized units, directly, as `[floor((figure_size(1) - shown(1)) / 2), row(2), shown] ./ [figure_size, figure_size]`, the frame centred across and directly above the row as fractions of the figure it asked for. Once the figure has the size asked for, the axes are exactly `shown` pixels, whatever the figure read in between. The pixel position this gives is the one HEAD set in pixels when the read-back agreed. The warning is given when `shown` is smaller than `resolution`, as before, so it now comes only when the work area cannot hold the frame. The comment above the function says why the size is not read back. The one thing given up is HEAD's check that the window system gave the size asked for: if it ever gave less for good, the frame would now be stretched to fit by a few pixels, with no warning about the smaller size. The size asked for is cut to the work area, so that should not happen on this screen; where the work area is wrong, on a second monitor or a scaled display, is B3.10. Q2 lists the choice.

**Why a `drawnow` stays, at the top.** The borders are still measured from `Position` and `OuterPosition` before the resize, and on a session's first figure they are the assumed ones, 4 pixels too thin, until the window system has drawn the window. So `fit_figure_to_frame` now calls `drawnow` before it measures them. I checked that it matters with a second copy of the fix without that line. From a fresh process, choosing 1920x1080 straight after launch, HEAD and the fix each gave 1666 by 937, in 2 of 2 runs each, in a window whose outer edge is `[239 49 1682 1032]`, the work area exactly. Without the `drawnow` it gave 1675 by 942 in 2 of 2, in a window whose outer edge is `[234 45 1691 1037]`, 4 pixels below the work area's bottom edge, behind the taskbar, and 2 above the screen's top. For 858x480 the borders do not matter, since the frame fits with hundreds of pixels to spare, and the copy without the `drawnow` gave no warning in 3 of 3. That `drawnow` lets MATLAB take in what the window system has done by then; it is not a guarantee that the window system has finished. In every fresh-process run here the borders measured after it were the real ones.

**Call sites, and why the list is exhaustive.** No signature changed, and nothing new is callable from outside the file. `git grep -n -I` over the tracked files for `fit_figure_to_frame`, `screen_work_area`, `frame_exceeds_screen` and `SizeChangedFcn`, outside this plan, finds `fit_figure_to_frame`'s one call in `set_resolution`, `screen_work_area`'s one call in it, the warning and its mention in the header, and in `tests/test_mandelbrot_gui.m` the existing checks of the warning and the new test's lines. Nothing in the repo set a `SizeChangedFcn` or `ResizeFcn` before. The README does not mention the resolution menu's resizing. No ancestral or excluded directory remains (O1.1).

**Evidence, with the fix.** The same runner, on a copy of the working tree outside the repo, R2024a, from fresh processes. Visible, straight after launch, 5 processes of 5 launches each: no warning in 25 of 25, and axes of exactly `[120 57 858 480]` in every one, the first launch of each process included. Hidden, 2 processes; visible with `drawnow`, 2; hidden with `drawnow`, 1: no warning, and axes of exactly 858 by 480, in each. The summary lines, verbatim, one per process in that order:

```
== visible: 0 of 5 warned, 0 of 5 axes not the entry
== visible: 0 of 5 warned, 0 of 5 axes not the entry
== visible: 0 of 5 warned, 0 of 5 axes not the entry
== visible: 0 of 5 warned, 0 of 5 axes not the entry
== visible: 0 of 5 warned, 0 of 5 axes not the entry
== hidden: 0 of 1 warned, 0 of 1 axes not the entry
== hidden: 0 of 1 warned, 0 of 1 axes not the entry
== visible+drawnow: 0 of 1 warned, 0 of 1 axes not the entry
== visible+drawnow: 0 of 1 warned, 0 of 1 axes not the entry
== hidden+drawnow: 0 of 1 warned, 0 of 1 axes not the entry
```

**The test.** A test session has already shown figures by the time any GUI test runs, so the moment cannot be had for real inside one; I made it instead. A new test in `tests/test_mandelbrot_gui.m`, `resolution_entry_survives_a_window_still_settling`, launches the GUI and, for each of the six entries, chooses it twice through a new local helper, `choose_entry`, each time from the launch entry. The first time plainly. The second time with a one-shot `SizeChangedFcn`, a second new helper, `read_smaller_once`, which keeps the position asked for and makes the figure read 4 pixels in from its left and bottom and 8 by 5 pixels smaller, as the real window did. After the callback and a `drawnow`, `choose_entry` gives the figure back the position asked for, as MATLAB did. The test checks that the callback gave the same warning both times, or none both times, and left the axes at the same pixel position, to 1e-6, and that the figure did read smaller for every entry but the launch entry, which does not resize it. My first version hid the figure, as every other test does, and on HEAD it passed, because the `SizeChangedFcn` was never called; that last check is what caught it. A probe showed that MATLAB calls a figure's `SizeChangedFcn` only while the figure is visible, and then at once, from the `Position` assignment itself. So this test shows its figure, and the test file's header says that one test does. To show that the test catches the bug, I copied HEAD's `mandelbrot_gui.m` over the working file, ran the test, and copied the fix back, checking with `cmp` that it matched. On HEAD it failed on 9 verifications. For each of 1280x720, 858x480, 480x360 and 352x240, it warned `mandelbrot_gui:frame_exceeds_screen` where the plain choice gave no warning, and left the axes too small. At 858x480 they were at `[121.88 57.527 855.24 479.47]` against `[120 57 858 480]`, the numbers the real first launch gave. At 1920x1080, which warns both times, the axes were 1665.0 by 936.7 against 1666 by 937. With the fix all 17 tests of the class pass. After that run I changed only comments in the test file.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after, with no message added or removed in either file:

| file | before | after |
|---|---|---|
| `mandelbrot_gui.m` | 39 | 39 |
| `tests/test_mandelbrot_gui.m` | 17 | 17 |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 34
         Errors: 0 (Threshold: 0)
       Warnings: 80 (Threshold: Inf)
** Finished check
```

```
Test Summary:
    Total Tests: 142
         Passed: 142
         Failed: 0
     Incomplete: 0
       Duration: 125.0951 seconds testing time.

** Finished test
```

That is B2.32's 141 tests and the new one.

**What else this closes.** Nothing else. B3.10 is untouched: the work area is still the primary screen's, and the scaled display still unchecked. B2.27's note about the launch figure measuring 1092 by 595 is explained above, and needs nothing more: the launch places the axes while the figure is hidden, so they take the size asked for when the figure does. Section 2's entry-point table now says the resolution menu fits the session's first figure too, and Q2 lists the choice. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.34 — movie control labels</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line: the `zoom_level_text`, `zoom_level` and `movie_time` controls in `mandelbrot_gui`, and `set_movie_controls`, which shows and hides them (B2.23). The item still held at HEAD: in Movie mode the zoom-level box, `[193 8 30 20]`, followed the label `10^ ` on the control tier, and the movie-time box, `[227 8 30 20]`, had no label at all; neither box had a tooltip, and the label tier above them, 165 to 256 across, was empty in both modes. A `getframe` capture of HEAD's Movie-mode row shows `10^ [0.5] [2]` and nothing else to say what the `2` is.

**Checking the other controls.** I went through every control in the row for the same question, whether anything on screen says what it sets or does. Four more had nothing that did. GO! had no tooltip, and nothing on screen says it writes `movie.mp4` in MATLAB's current folder. In Movie mode the centre boxes become edit boxes under `Set Center:`, which names them but not that they set the movie's centre, not the view's (B2.28). The colour-levels box is labelled `Set Color Levels:` but sets `depth_levels`, how many steps past the frame's shallowest escape to keep iterating, which the label does not say. And the two colour buttons, `bright` and `smooth`, do not say that they choose a log or a linear colour scale. I counted these as the same class and fixed them here. The rest are labelled well enough by their own text, and I left them alone: the Explore / Movie buttons, the resolution menu (`WxH` pixels under `Set Resolution:`), the colormap menu, the max-depth box, which has had a tooltip since B2.13, the GPU checkbox, which has one when it is disabled, and the centre readouts in Explore mode, under `Position:`.

**The layout.** I measured each candidate label's `Extent` in this session's default font, MS Sans Serif 8 points, bold as every label here is, R2024a. `Zoom:` is 39 pixels, `Seconds:` 55, `Zoom 10^` 57 and `Seconds` 52; the 92-pixel tier holds `Zoom:` and a 34-pixel `Secs:`, but not `Seconds:` or the pair the item suggested. I kept the `10^ ` label on the control tier, so the zoom box still reads as a power, put `Zoom:` above it, and spelled the unit out in full rather than abbreviating it. I kept the colons, as every other label in the row has one. The labels are sized to their text plus a pixel, as `Position:` is: `Zoom:` at `[165 31 40 19]`, over the `10^` label and the zoom box, and `Seconds:` at `[227 31 56 19]`, starting at the movie-time box's left edge. To keep the row's 6-pixel gap after `Seconds:`, the centre boxes, the `+  i` label, the `Position:` and `Set Center:` labels and the resolution menu and its label move 26 pixels right, to 289, 464, 437 and 617. The colormap menu and its label move to 711, and the menu narrows from 120 to 94 pixels, so its right edge stays at 804 and nothing from the colour-levels box on moves. 94 is still wider than its label, 83, and than its widest entry, `Summer`, 43, with the 19-pixel arrow allowance, 62 (B2.32). So `control_extent` still gives a 1097-pixel row, and the visible launch figure measured 1100 by 656 with the fix, as on HEAD. I took the room from the colormap menu, the one control much wider than it needs, rather than widening the row past 1100 pixels, which would have widened the launch figure, or abbreviating the unit. Both new labels are movie-only: `set_movie_controls` now shows and hides seven controls rather than five, so they appear and vanish with the rest of the movie controls, and are hidden at launch.

**The tooltips.** They use `TooltipString`, as the file's two existing tooltips and the GPU test do; in R2024a it is the same property as `Tooltip`. The text follows B2.16's semantics and the boxes' own validation. Zoom-level box: `The movie's whole zoom, a power of ten: its last frame is 10^value times narrower than its first, which is as wide as the view`. Movie-time box: `The movie's length in seconds, at 30 frames per second: 0.05 s or more, for at least 2 frames`, built with `sprintf` from `movie_frame_rate` and `1.5 / movie_frame_rate`, the same expression `set_movie_time`'s warning uses, so the two cannot drift apart. GO!: `Render the zoom movie and write it to movie.mp4 in the current folder`. Centre boxes, set by `set_movie_controls` in Movie mode and cleared back to empty in Explore, so the readouts are as they were at launch: `Real part of the movie's centre, which GO! zooms in on, complex-plane units`, and the same for the imaginary part. Colour-levels box: `Steps past the frame's shallowest escape to keep iterating, a positive integer; a point not escaped by then is drawn black, as interior`, which is `generate_frame`'s rule. Colour buttons: `Log colour scale: colours spaced by log(depth + 1)` on `bright`, which sets `log_colour` to 1, and `Linear colour scale: colours spaced by escape depth` on `smooth`. The header's Explore / Movie, zoom-level and movie-time and Layout paragraphs say where the labels are and that these controls have tooltips.

**Call sites, and why the list is exhaustive.** No signature changed and nothing new is callable from outside the file; the two new labels are local handles in `mandelbrot_gui`, used only by `set_movie_controls`. `git grep -n -I` over the tracked files, outside this plan, for every moved x position (`263`, `438`, `411`, `591`, `685`), and for `10^`, `zoom_level_text`, `movie_time`, `zoom_level` and `Tooltip`, finds only `mandelbrot_gui.m` and `tests/test_mandelbrot_gui.m`, apart from the `10^` arithmetic in `mandelbrot.m`, `movie_widths.m` and their tests, which is unrelated. No test reads a control's position; they find controls by callback or by text. The README does not describe the controls. No ancestral or excluded directory remains (O1.1). The commented-out `.Units = 'normalized'` block that lists the controls is left as it is, by its Stage 1 verdict.

**Tests.** In `tests/test_mandelbrot_gui.m`, a new test, `movie_boxes_are_labelled_and_explained`, switches to Movie mode and checks that exactly one `Zoom:` and one `Seconds:` label exist and are visible, each above its box and overlapping it across. It checks that the zoom-level, movie-time, GO!, colour-levels and max-depth tooltips each contain their key phrases (`power of ten`, `10^value`, `view`; `length in seconds`, `30 frames per second`, `0.05 s`; `movie.mp4`, `current folder`; and so on), and that the two colour buttons say `Log colour scale` and `Linear colour scale`. B2.23's `explore_after_movie_restores_the_launch_controls` now counts seven movie-only controls, the two new labels among them, hidden at launch, shown in Movie and hidden again in Explore. It also checks that the centre boxes have no tooltip at launch, one naming the movie's centre in Movie, and none again after Explore. Its launch-versus-Explore snapshot, `control_states`, now also compares each control's `TooltipString`, so a tooltip left behind by Movie mode would fail it. `verify_row_layout` is unchanged and covers the new labels in Movie mode: through `control_row_is_readable_and_clear_of_the_frame`, at launch and after the smallest and largest resolution entries, and through `centre_boxes_fit_full_precision`, with 17-digit text in the shifted centre boxes, each text at least as big as its `Extent`, and no overlap and no control over the frame, in both modes. To show that the new checks catch the bug, I copied HEAD's `mandelbrot_gui.m` over the working file, ran the two changed tests, and copied the fix back, checking with `cmp` that it matched. On HEAD both failed and stopped at their size assertions, as neither `Zoom:` nor `Seconds:` exists there. With the fix all 18 tests of the class pass.

**Evidence, the screen.** A scratch function, `capture_row`, launched the GUI with its figure visible, from a `git archive` copy of HEAD and then from the working tree, switched to Explore and then to Movie through the group's callback, and saved the bottom 95 screen pixels of the window in each mode; the display is scaled 150%, so that is the 56-pixel strip and a little of the frame. It also printed every visible control's tooltip. HEAD's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b234\row_head_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b234\row_head_movie.png`. The fix's are `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b234\row_fix_explore.png` and `C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b234\row_fix_movie.png`. In the fix's Movie row, `Zoom:` stands over `10^ [0.5]` and `Seconds:` over `[2]`, then `Set Center:`, the centre boxes, `Set Resolution:` and `Set Colormap:` with their menus, reading `1100x600` and `Hot`, each label whole and clear of its neighbours. In Explore the two labels are gone and the tier above the movie boxes' place is empty, as on HEAD. HEAD printed one tooltip in each mode, the max-depth box's. The fix printed four in Explore (max depth, colour levels, both colour buttons) and nine in Movie (those, GO!, both movie boxes and both centre boxes), with the texts above. Launch figure, visible, pixels: HEAD `[91 64.33 1100.67 656]`, fix `[91 61.67 1100 656]`; the fractions are the 150% scaling.

**Golden reference and checks.** The harness does not use the GUI, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, before → after, with no message added or removed in either file:

| file | before | after |
|---|---|---|
| `mandelbrot_gui.m` | 39 | 39 |
| `tests/test_mandelbrot_gui.m` | 17 | 17 |

Every line of the touched files is 100 characters or fewer, with LF line endings. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 34
         Errors: 0 (Threshold: 0)
       Warnings: 80 (Threshold: Inf)
** Finished check
```

```
Test Summary:
    Total Tests: 143
         Passed: 143
         Failed: 0
     Incomplete: 0
       Duration: 141.0501 seconds testing time.

** Finished test
```

That is B2.33's 142 tests and the new one.

**What else this closes.** Nothing else. The choice of the labels' text and of taking the room from the colormap menu is a default that belongs with the others in the waiting-on-input section, which I left alone while it was being rewritten. Section 2's entry-point table now mentions the labels and tooltips. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.35 — colormap length cap (built, measured, not applied)</h5></summary>

<div style="margin-left:1.5em">

**Status.** Q6 chose to cap each map's length at its number of distinct 8-bit colours. I built the cap, checked that it does what it promises, and then measured it against the bug it is meant to fix. On balance it makes the bug worse: more distinct depths share an 8-bit colour with the cap than without it. Two other readings of the cap rule are also worse than leaving the code as it is. So I did not commit it, and B2.35 stays open for the user to decide again. The implementation is saved as a patch (below), so it can be applied unchanged if the user still wants it. No code in the repo changed.

**Still there.** I found the bug again by name and it is as recorded. `colour_scale(depth_map)` gives every distinct escape value its own row. `escape_colormap(name, n)` builds `n` rows. Nothing checks that those rows are different colours under the 8-bit rule, `floor(255 * v)`.

**What was built.** `colour_scale` takes an optional second argument, `cmap_name`. With it, the length is cut down until `escape_colormap(cmap_name, n)` has as many distinct 8-bit colours as rows. The search is a fixed point: build the map, count its distinct 8-bit colours, rebuild at that count, and repeat until the two are equal. The colour limits come from the cut length, so `CLim` and `depth_to_rgb` still choose the same row. The search had to live in `colour_scale` and not in `escape_colormap`, because `colour_scale` is the one place that sets both the length and the limits. The two callers changed: `show_frame` calls `colour_scale(frame, cmap_name)`, and `mandelbrot.m`'s movie calls `colour_scale(frame, 'hot')`. The GUI's movie uses the global `cmap` that `show_frame` installs, so it picks up the cut length too. Headers were updated in `colour_scale`, `show_frame`, `depth_to_rgb`, `escape_colormap`, `mandelbrot.m` and `mandelbrot_gui.m`. A full-length search is not possible because "has n distinct rows" does not hold for every length up to a limit and fail above it. On HEAD's `escape_colormap`, out to 5000 rows, hsv has scattered good lengths up to 1527 even though its first bad length is 1021. Copper has good lengths at 212, 214 and 234 even though its first bad length is 207. Pink and cool show the same pattern. A step-down search from a large `n` would also be too slow, about 15000 builds for gray at 2000 levels in log colour.

**A second problem the cap creates: exact ties.** Without the cap, linear colour never puts a depth exactly half way between two rows. With the cap it can. In the first version, every map except winter had lengths, up to 331 of the 2000, where the simulated screen binning and `depth_to_rgb`'s `round` picked different rows. A `getframe` check found real screen-versus-movie differences at a few of these ties: summer and autumn at 683 rows wanted, and gray at 261. Moving only the screen's bin edges was not enough, and hot at 1089 and 1681 still differed. Neither the screen nor `round` settles an exact tie the same way every time: each goes up or down depending on rounding error. The patch fixes this by moving the half-way point down by 1e-8 of a row in both places. `colour_scale`'s limits get `- 1e-8 * step`, and `depth_to_rgb` adds `1e-8` before `round`. A tie then goes up in both. This changes the result only for a value within 1e-8 of a row below half way, which is never the case for an uncapped linear frame. With that change, every menu map at every wanted length from 1 to 2000 has one 8-bit colour per row. The binning and the rounding agree on every one of those lengths. Wherever the map already had distinct rows, the length and `CLim` stay as they were. Verbatim, R2024a:

```
map     distOK  unchg  bites maxcap firstbt maxgap   nbld  binMism tieCases
jet          1      1    980   1020    1021      1      5        0      368
hsv          1      1    811   1527    1021     54      4        0      182
hot          1      1   1318    682     683      1      6        0       82
cool         1      1   1742    259     258      2      4        0      146
spring       1      1   1742    259     258      2      4        0      146
summer       1      1   1744    256     257      0      3        0      872
autumn       1      1   1744    256     257      0      2        0      872
winter       1      1   1743    257     258      0      4        0        3
gray         1      1   1745    255     256      0      2        0      436
bone         1      1   1776    224     225      0    102        0      888
copper       1      1   1791    234     207     20     26        0      897
pink         1      1   1747    268     240      6     16        0      873
lines        1      1   1993      7       8      0      2        0      498
ALL OK: 1
24.1.0.2537033 (R2024a)
```

The column meanings:

- `distOK`: every capped map has one 8-bit colour per row, with the capped length `m` no greater than the wanted length `n`.
- `unchg`: `n` and `CLim` are unchanged wherever the map already had distinct rows.
- `bites`: how many wanted lengths get capped.
- `maxgap`: how many rows the fixed point falls short of the longest good length.
- `nbld`: the most colormap builds in one search.
- `binMism`: lengths where `CLim` binning and `depth_to_rgb` pick different rows.
- `tieCases`: lengths with a depth exactly half way between two rows.

A `getframe` run then rendered up to 12 tied lengths per map through `show_frame`. Verbatim: `totals: screen~=round 0, screen~=fix 0, round~=fix 0`.

**Why it was not applied: the frames.** A scratch function drew the first harness frame (centre -0.5, width 3, 60 by 40, CPU) twice, once with the HEAD tree (`git archive HEAD`) and once with the patched tree. It used `show_frame` in `'movie'` mode, in an invisible 6-pixels-per-pixel figure, read back with `getframe` as B2.25 and B2.31 did. The columns are:

- `n`: rows installed.
- `depths`: distinct escape depths.
- `colours`: distinct screen colours among the escapes.
- `int_blk`: every interior pixel is black.
- `esc_scr`, `esc_mov`, `esc_mm`: escape pixels drawn black on screen, in the GUI's movie and in `mandelbrot.m`'s movie.
- `scr==mov`: pixels on which screen and movie agree.
- `=HEADscr`, `=HEADmov`: the fix is `isequal` to HEAD.

Verbatim, R2024a:

```
map    levl log impl     n depths colours int_blk esc_scr esc_mov  esc_mm scr==mov   =HEADscr =HEADmov
gray    400   1 HEAD  1095     52      51       1       0       0     NaN 2400/2400        -        -
gray    400   1 fix    255     52      50       1       0       0     NaN 2400/2400        0        0
gray    400   0 HEAD   374     52      39       1       0       0     NaN 2400/2400        -        -
gray    400   0 fix    255     52      42       1       0       0     NaN 2400/2400        0        0
gray   2000   1 HEAD  1205     54      53       1       0       0     NaN 2400/2400        -        -
gray   2000   1 fix    255     54      52       1       0       0     NaN 2400/2400        0        0
gray   2000   0 HEAD   680     54      29       1       0       0     NaN 2400/2400        -        -
gray   2000   0 fix    255     54      31       1       0       0     NaN 2400/2400        0        0
bone    400   1 HEAD  1095     52      51       1       0       0     NaN 2400/2400        -        -
bone    400   1 fix    224     52      49       1       0       0     NaN 2400/2400        0        0
bone    400   0 HEAD   374     52      47       1       0       0     NaN 2400/2400        -        -
bone    400   0 fix    224     52      40       1       0       0     NaN 2400/2400        0        0
bone   2000   1 HEAD  1205     54      54       1       0       0     NaN 2400/2400        -        -
bone   2000   1 fix    224     54      49       1       0       0     NaN 2400/2400        0        0
bone   2000   0 HEAD   680     54      39       1       0       0     NaN 2400/2400        -        -
bone   2000   0 fix    224     54      28       1       0       0     NaN 2400/2400        0        0
copper  400   1 HEAD  1095     52      51       1       0       0     NaN 2400/2400        -        -
copper  400   1 fix    214     52      50       1       0       0     NaN 2400/2400        0        0
copper  400   0 HEAD   374     52      51       1       0       0     NaN 2400/2400        -        -
copper  400   0 fix    214     52      38       1       0       0     NaN 2400/2400        0        0
copper 2000   1 HEAD  1205     54      53       1       0       0     NaN 2400/2400        -        -
copper 2000   1 fix    214     54      52       1       0       0     NaN 2400/2400        0        0
copper 2000   0 HEAD   680     54      42       1       0       0     NaN 2400/2400        -        -
copper 2000   0 fix    214     54      30       1       0       0     NaN 2400/2400        0        0
hot     400   1 HEAD  1095     52      52       1       0       0       0 2400/2400        -        -
hot     400   1 fix    681     52      51       1       0       0       0 2400/2400        0        0
hot     400   0 HEAD   374     52      52       1       0       0       0 2400/2400        -        -
hot     400   0 fix    374     52      52       1       0       0       0 2400/2400        1        1
hot    2000   1 HEAD  1205     54      54       1       0       0       0 2400/2400        -        -
hot    2000   1 fix    681     54      53       1       0       0       0 2400/2400        0        0
hot    2000   0 HEAD   680     54      54       1       0       0       0 2400/2400        -        -
hot    2000   0 fix    680     54      54       1       0       0       0 2400/2400        1        1
hot      50   1 HEAD   190     38      38       1       0       0       0 2400/2400        -        -
hot      50   1 fix    190     38      38       1       0       0       0 2400/2400        1        1
hot      50   0 HEAD    49     38      38       1       0       0       0 2400/2400        -        -
hot      50   0 fix     49     38      38       1       0       0       0 2400/2400        1        1
lines    50   1 HEAD   190     38       7       1       0       0     NaN 2400/2400        -        -
lines    50   1 fix      7     38       7       1       0       0     NaN 2400/2400        0        0
lines    50   0 HEAD    49     38       7       1       0       0     NaN 2400/2400        -        -
lines    50   0 fix      7     38       7       1       0       0     NaN 2400/2400        0        0
jet     400   1 HEAD  1095     52      52       1       0       0     NaN 2400/2400        -        -
jet     400   1 fix   1019     52      52       1       0       0     NaN 2400/2400        0        0
24.1.0.2537033 (R2024a)
```

The patch keeps the guarantees that are not in question. Screen and movie agree on every pixel. The interior is black and no escape is black. Wherever the cap does not bite, the result is bit for bit HEAD's, as with hot at the default 50 levels and hot in linear colour at 400 and 2000 levels.

**The colour count.** The colour count is what B2.35 is about, and the cap improves it in only 2 of these 16 evidence cases: gray in linear colour, 39 to 42 at 400 levels and 29 to 31 at 2000. In 13 cases it gets worse. Copper in linear colour at 400 levels falls from 51 colours to 38, bone in log colour at 2000 from 54 to 49, and hot, the default map, in log colour at 400 levels from 52 to 51. The reason is that a long map's 8-bit collisions are scattered. Only some adjacent rows floor to the same colour, and a frame's 50 or so depths seldom land on those rows. The cap instead makes every row coarser, so the deepest, closest depths, which need the long map, are the ones that merge.

**The same test, more frames.** To check that this was not just one frame, a scratch function took 50 frames: five views, at 50, 100, 200, 400 and 1000 levels, in linear and log colour, each 60 by 40. For every menu map it counted the merged depths, meaning distinct depths minus distinct 8-bit colours computed through `depth_to_rgb`. It compared HEAD's length with three readings of the cap rule:

- (A) the fixed point above, the longest length whose rows all differ;
- (B) the number of 8-bit colours the map has at the length wanted;
- (C) the map's total number of 8-bit colours, taken at 5000 rows (bone 600, hot 765).

Verbatim, R2024a:

```
map       Dmax |     HEAD  A fixpt   B D(n)   C Dmax | worse vs HEAD:    A    B    C
jet       1027 |       19       13        9       11 |                  0    0    0
hsv       1528 |        5        2        6        3 |                  0    1    0
hot        765 |      143      157      163      154 |                  7    8    7
cool       257 |      849      861      862      856 |                  9   10    7
spring     257 |      849      861      862      856 |                  9   10    7
summer     256 |      866      851      848      851 |                  8    7    8
autumn     256 |      866      851      851      851 |                  8    8    8
winter     257 |      849      856      876      856 |                  7   11    7
gray       255 |      883      868      868      868 |                  5    5    5
bone       600 |      404      990      501      465 |                 21   14    9
copper     541 |      440     1043      559      507 |                 20   19   10
pink       578 |      356      814      543      457 |                 19   15    9
lines        7 |     4520     4523     4523     4523 |                  3    3    3
all            |    11049    12690    11471    11258 |                116  111   80
```

The first four numeric columns are the merged depths summed over the 50 frames. The last three count the frames that have more merged depths than with HEAD's length. Under every reading, the total number of merged depths is higher than with HEAD's length. A, the only reading that makes every row a distinct colour, is the worst, at 12690 against 11049. A cap helps jet and hsv a little and gray, summer and autumn by about 2%. It hurts hot, cool, spring and winter, and it roughly doubles the merging for bone, copper and pink. A further run, `b235_sweep`, counted the frames on which A bites: 255 frame-and-map pairs, of which 64 got better, 116 worse and 75 stayed the same. The cause is general. Any uniform-spacing length below the one `colour_scale` asks for makes the rows coarser. The long map already uses about as many 8-bit colours as the map has, so cutting the length cannot add colours, and it removes some.

**Lines.** Lines repeats 7 colours, so under any reading of the rule it gets 7 rows. That replaces its repeating bands with seven broad bands at every setting, including the defaults: 49 or 190 rows become 7. The colour count on the harness frame stays the same, 7 for 38 depths, because lines already shows only 7 colours.

**Patch and scripts.** The patch is `C:/Users/Abhranil Das/AppData/Local/Temp/claude/c8bbfd062ed5fea4/04ba5682-5d61-4f50-a455-49cc645e5de1/scratchpad/b235_cap.patch`. It covers `colour_scale.m`, `show_frame.m`, `depth_to_rgb.m`, `escape_colormap.m`, `mandelbrot.m` and `mandelbrot_gui.m`, all headers included, and it was taken against `40b131b`. The scratch functions are `b235_maps`, `b235_ties2`, `b235_frames`, `b235_sweep` and `b235_variants`. The scripts are in the same scratchpad folder. That folder is outside the repo and could be cleared. The tests were not updated for the patch. If it is applied, these tests need changes:

- `test_mandelbrot_gui/colormap_menu_sets_escape_colours` compares the installed map with `escape_colormap(name, colour_scale(frame))`, which fails for lines.
- Several `test_colour_scale` tests expect exact limits, which move by `1e-8 * step`.
- `test_escape_colormap/long_map_frame_has_no_black_escape` asserts 1095 rows for hot.

I did not run `buildtool` or the golden replay. No tracked code changed. The replay checksums depth maps, which the patch does not touch.

**What the user needs to decide again.** Q6's recommended option said that close depths would merge "only in extreme cases". The measurements show more merging overall, starting as soon as the cap bites, including with hot. The options as I see them, best first:

1. Leave the code as it is, and close B2.35 as a limit of 8-bit output. With uniform spacing, HEAD's length already gives the most distinct colours of any length tested.
2. Apply the cap anyway, for its guarantee that distinct rows are distinct colours, and accept the measured extra merging and lines' seven bands.
3. A new rule: choose, per frame, the length up to `colour_scale`'s that gives that frame's depths the most distinct 8-bit colours. By construction it is never worse than HEAD, but it costs a search per draw, and it gives no row-level guarantee.

Q6's "rank" option is unchanged by any of this.

**Call sites, and why the list is exhaustive.** I ran `grep -rn "colour_scale\|escape_colormap\|depth_to_rgb"` over every `.m` file, and `grep -rln` over every file except `.git`. The only callers that make an escape colormap are `show_frame` (screen, and the GUI's movie through the global `cmap`), `mandelbrot.m`'s movie, `mandelbrot_gui`'s `movie_frame_renderer` (which uses the global `cmap`) and the four test files named above. No ancestral directory remains (O1.1).

**New findings.** None filed. The finding above concerns the Q6 decision rather than a new bug: B2.35 is unchanged and stays open. No organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.36 — Colours group inner area</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: the two `uibuttongroup`s built in `mandelbrot_gui`, the untitled Explore / Movie group at `[1 1 76 56]` and the `Colours` group at `[83 1 76 56]`, each with its two radio buttons at `[4 22 66 19]` and `[4 2 66 19]` from the group's inner corner. The item still held at HEAD. A scratch function outside the repo, `measure_groups`, launched the GUI in a fresh process, left its window visible, and printed each group's `Position` and `InnerPosition` and each button's position in figure pixels, first as launched and then after `drawnow` and half a second. It also saved a `getframe` capture of the window and a sixfold enlargement of the two groups. At HEAD, at the default launch and at launches of 352x240 and 1920x1080, the `Colours` group's inner area was `[85 3 72 43]` before it was drawn and `[85 3 72 39]` after, its title taking 4 pixels more once drawn than MATLAB assumes before. `bright` sat at `[88 24 66 19]`, its top edge 1 pixel above the drawn inner area's; `smooth` had 1 pixel spare below it. The oversized 1920x1080 launch read 39 already as launched, since `fit_figure_to_frame` draws the window. The capture showed `bright`'s text touching the `Colours` title. The Explore / Movie group has no title, so its inner area stays `[3 3 72 52]`, drawn or not, and `Explore` had 12 pixels spare above it: no similar issue there.

**The fix.** The buttons cannot be shorter, since 19 pixels is their text's `Extent`, the floor B2.27 set for every control, and the group cannot be taller without making the 56-pixel row taller, which would change the figure's size at every resolution. The two buttons, 19 pixels each with 1 between, need 39, exactly what the drawn area has, so I moved both down 1 pixel, to `[4 21 66 19]` and `[4 1 66 19]`, which leaves no pixel spare below `smooth` and none above `bright` once drawn, and 4 above it before. I moved the Explore / Movie buttons to the same positions, though they did not need it, so that the two groups' rows of buttons stay level with each other, as they were. I kept the positions fixed in pixels rather than placing the buttons in normalized units or after a `drawnow`. Every other control in the row is fixed in pixels at this font's sizes (B2.27), `verify_row_layout` reads each control's `Position` in pixels, and a `drawnow` at launch would bring back the first-window timing B2.33 dealt with. A comment above the buttons says why 1 and 21, with the two inner heights.

**Evidence.** `measure_groups` again, on the working tree, fresh process, the same three launches, verbatim for the default after `drawnow`; the other two print the same lines:

```
    smooth   local [4 1 66 19] fig [88 3 66 19] ext [0 0 47 19]; spare below 0 above 20
    bright   local [4 21 66 19] fig [88 23 66 19] ext [0 0 37 19]; spare below 20 above 0
    Movie    local [4 1 66 19] fig [6 3 66 19] ext [0 0 37 19]; spare below 0 above 33
    Explore  local [4 21 66 19] fig [6 23 66 19] ext [0 0 45 19]; spare below 20 above 13
```

Before the fix the same line for `bright` read `spare below 21 above -1`. The enlarged capture after the fix shows a pixel row of black between the title and `bright`, and the two groups' buttons level. The captures are scratch files outside the repo.

**Tests.** In `tests/test_mandelbrot_gui.m`, the `pending_bug` line of `colour_buttons_stay_inside_their_group_once_drawn` is gone, and its comment now says what it checks. `launch_resolution_bigger_than_the_screen_is_fitted` no longer passes `false` to `verify_frame_fits_figure`, so it checks every radio button of the drawn, fitted window again. With no caller left passing it, `verify_frame_fits_figure`'s optional `check_buttons` is gone, and its help says the buttons are checked whether or not the window has been drawn. The file's header now says that two tests show their figure, not one. To show the tests catch the bug, I ran those two tests on a `git archive` copy of HEAD with the new test file copied in, from outside the repo: both failed, each on `bright` alone (`bright inside its group, drawn`, and `launched at 2020x1180: bright inside its group`), and both pass on the working tree.

**Call sites, and why the list is exhaustive.** No signature in the app changed. `git grep -n -I` over every tracked file outside this plan for `verify_frame_fits_figure`, `check_buttons`, `B2.36`, `pending_bug` and the two old positions found the four button positions in `mandelbrot_gui.m`, the three calls and the definition of `verify_frame_fits_figure`, the one `pending_bug` call, and the comment naming the bug, all in `tests/test_mandelbrot_gui.m`, besides the `pending_bug` method itself in `tests/mandelbrot_test_case.m` and its mention in `buildfile.m`, both unchanged. The README does not describe the buttons. No ancestral or excluded directory remains (O1.1).

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

    Total Tests: 160
         Passed: 160
         Failed: 0
     Incomplete: 0
```

The same 160 tests as before, the pending one now run and passing, so nothing is incomplete. `checkcode`: `mandelbrot_gui.m` 0 → 0, `tests/test_mandelbrot_gui.m` 0 → 0. The harness does not use the GUI, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. Every line of the touched files is 100 characters or fewer, with LF line endings.

**Plan items.** B2.36 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. No new bug, organizational item or optimization.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.37 — hand-resizing</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: the `figure` call in `mandelbrot_gui`, and the header's Layout paragraph, which since O2.8 said that a window resized by hand is not laid out again. The item still held: no `SizeChangedFcn` or `ResizeFcn` is set anywhere outside `tests/`, and only `set_resolution` calls `fit_figure_to_frame`. Q2's default for it is to make the window non-resizable by hand, with the resolution menu as the way to change its size, and I took that default.

**The fix.** The figure is made with `'Resize', 'off'`, beside its other properties. The comment above the call says the window cannot be resized by hand because nothing would lay it out again, and that Resize off does not stop code from setting its size. The header's Layout paragraph now says the same, in place of its account of what a resized window did. Nothing else changed: `fit_figure_to_frame` and `launch_fits_screen` set and read the figure's `Position` as before.

**Resize off does not break programmatic resizing.** A scratch function outside the repo, `probe_resize`, launches the GUI in a fresh process with its window visible, chooses 858x480, 1920x1080, 352x240 and 1100x600 from the menu through its callback, then launches again at the work area's size plus 100 by 100 and chooses 1100x600. After each step, a `drawnow` and 0.6 s, it prints the figure's `Resize`, its pixel and outer positions, the axes' pixel position, the warning, and whether the outer edge lies on the work area. It ran on a `git archive` copy of `b7d6fe6`, the commit before this item, and on the working tree. Apart from the first launch's line, which is B2.38 below, every line is identical but for `Resize`. Verbatim, from the working tree:

```
FIX | 858x480          Resize off | fig [411 320 1097 536] outer [403 312 1113 575] | axes [120 57 858 480] | on work area 1 | warn ""
FIX | 1920x1080        Resize off | fig [247 57 1666 993] outer [239 49 1682 1032] | axes [1 57 1666 937] | on work area 1 | warn "mandelbrot_gui:frame_exceeds_screen"
FIX | 352x240          Resize off | fig [247 754 1097 296] outer [239 746 1113 335] | axes [373 57 352 240] | on work area 1 | warn ""
FIX | 1100x600         Resize off | fig [247 394 1100 656] outer [239 386 1116 695] | axes [1 57 1100 600] | on work area 1 | warn ""
FIX | launch 2020x1132 Resize off | fig [9 57 1672 993] outer [1 49 1688 1032] | axes [1 57 1672 937] | on work area 1 | warn "mandelbrot_gui:frame_exceeds_screen"
FIX | then 1100x600    Resize off | fig [9 394 1100 656] outer [1 386 1116 695] | axes [1 57 1100 600] | on work area 1 | warn ""
```

So a window that cannot be resized by hand has the same borders, 8 pixels at the sides and bottom and 31 at the top. The oversized frame is still scaled to fit the work area exactly, with the warning, both from the menu and at launch. 858x480 straight after launch still gives no warning (B2.33). Dragging the window's edge cannot be done from a script, so I did not try it; Resize off is MATLAB's documented way to stop it.

**New finding, B2.38.** The first launch's line read `fig [415 204 1092 651]` on `b7d6fe6` and `fig [411 200 1100 656]` on the working tree. To see whether Resize off had changed that, a second scratch function, `probe_launch`, launched the GUI visible in fresh processes, 7 per tree, alternating the two, and read the figure and the axes at 0, 0.6, 2 and 5 s, or at 0, 5 and 15 s. Counting `probe_resize`'s launch, the session's first window stayed 8 by 5 pixels smaller than asked in 3 of 8 launches on `b7d6fe6`, at 1092 by 651 with axes 1092 by 595.43, and 10 by 7 smaller in 3 of 8 with Resize off, at 1090 by 649 with axes 1090 by 593.6. Each was unchanged at the last reading; every other launch was exactly 1100 by 656. It comes as often either way, so it is not this item's doing; with Resize off it takes 2 pixels more each way. Filed as 🟠 B2.38, display only. Not fixed here.

**Tests.** In `tests/test_mandelbrot_gui.m`, `start_gui` now checks that the figure's `Resize` is `'off'`, so every launch through it, the oversized one included, checks it. A new test, `window_is_sized_by_the_menu_not_by_hand`, shows its window and draws it, then chooses 352x240 and the launch entry from the menu. For each it checks that no warning came, that `Resize` is still `'off'`, that the window was resized to the frame above the control row, and `verify_frame_fits_figure`. The file's header says that three tests now show their figure, and that the launch must not be resizable by hand. On a `git archive` copy of `b7d6fe6` with the new test file, the new test and `launch_defaults_are_the_former_launch_values` both failed, on the `Resize` checks alone: `the GUI figure cannot be resized by hand (B2.37)` three times, `352x240: still not resizable by hand` and `1100x600: still not resizable by hand`. The size checks passed there, as they should, since the menu resized the window before as well.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I -i` over every tracked file outside this plan for `resize`, `SizeChangedFcn` and `ResizeFcn` found, before the edit, the header's account of a resized window, `fit_figure_to_frame`'s comments, the resolution menu's description, `show_frame`'s note that its rectangle has no resize handles, and the test file's `SizeChangedFcn` helpers for B2.33. None of them sets or reads `Resize`. After it, `'Resize'` and `.Resize` appear only in the `figure` call and the two new checks. The README does not mention resizing. No ancestral or excluded directory remains (O1.1).

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

    Total Tests: 161
         Passed: 161
         Failed: 0
     Incomplete: 0
```

That is B2.36's 160 and the new test. `checkcode`: `mandelbrot_gui.m` 0 → 0, `tests/test_mandelbrot_gui.m` 0 → 0. The harness does not use the GUI, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. Every line of the touched code is 100 characters or fewer, with LF line endings.

**Plan items.** B2.37 ticked. New: 🟠 B2.38. The 0.4 heading stays ☑️, since no 🔴 item is open. Q2's row for B2.37 already records the default taken.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.38 — first-window size at launch</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: the launch sequence at the end of `mandelbrot_gui`'s set-up, which lays the figure out hidden, in normalized units, moves it to the centre, calls `launch_fits_screen`, sets `Visible` on and draws the first frame, with no `drawnow` of its own; and `fit_figure_to_frame`, which the launch calls only for a frame too big for the screen. The item still held at HEAD (`ef10cff`).

**Reproducing it.** A scratch function outside the repo, `probe_b238`, launches the GUI in a fresh `-batch` process with its window left visible, and prints the figure's pixel and outer positions and the axes' pixel position straight after the launch returns, after a `drawnow`, and 1, 5 and 12 s after the launch began. On HEAD, R2024a, 10 fresh processes: 3 of 10 (runs 2, 6 and 8) stayed undersized, the other 7 were exactly 1100 by 656. Every line read the asked size straight after the launch returned; the difference came with the first `drawnow`, and nothing changed after it. Verbatim, an undersized run and a correct one, the 1, 5 and 12 s readings, identical to the `dn` one, cut:

```
HEAD run 2 | returned 4.3s | t0 fig [411 200 1100 656] outer [408 197 1106 688] ax [1 57 1100 600] | dn fig [416 205 1090 649] outer [408 197 1106 688] ax [1 56.4024 1090 593.598]
HEAD run 3 | returned 4.2s | t0 fig [411 200 1100 656] outer [408 197 1106 688] ax [1 57 1100 600] | dn fig [411 200 1100 656] outer [403 192 1116 695] ax [1 57 1100 600]
```

**The cause.** It is B2.33's moment, at launch. Before the window is drawn, MATLAB gives it assumed borders, with Resize off 3 pixels at the sides and bottom and 29 at the top (`outer [408 197 1106 688]` around `[411 200 1100 656]`); this window system draws 8, 8 and 31. A second probe, `probe_b238_log`, sets a root default `SizeChangedFcn` that logs every size the launch window takes. On a `git archive` copy of HEAD, in 4 fresh processes, the window read `[1090 649]` once drawn in all 4: it kept the assumed outer edge, and its inside is 5 + 5 = 10 pixels narrower and 5 + 2 = 7 shorter. In 3 of the 4 MATLAB then gave it back `[1100 656]`, with the real outer edge `[403 192 1116 695]`; in 1 it never did, and the window stayed `[416 205 1090 649]` with axes 1090 by 593.6, the frame squashed. So B2.33's entry was right that MATLAB gives the size back afterwards, but not every time, and B2.38 is the times it does not. Logged, verbatim:

```
HEADLOG run 1 | sizes seen [1100 656] -> [1090 649] -> [1100 656] | 8s fig [411 200 1100 656] outer [403 192 1116 695] ax [1 57 1100 600]
HEADLOG run 3 | sizes seen [1100 656] -> [1090 649] | 8s fig [416 205 1090 649] outer [408 197 1106 688] ax [1 56.4024 1090 593.598]
```

Choosing any resolution entry fixes it, since `fit_figure_to_frame` sets the size again from what it asks for, with the borders measured from the drawn window. Before B2.37, with Resize on, the assumed borders were 4 and 30, so the window read 8 by 5 smaller, B2.37's 1092 by 651.

**The fix.** The launch now records the window's pixel position, as laid out, just before it shows it (`asked = getpixelposition(fig)`), sets `Visible` on, and calls `drawnow`, so the window system draws it. Then, for a launch that fits the screen, it reads the pixel position again, and if its size differs from the asked size by more than half a pixel it sets the figure's `Position`, in pixels, to the one asked for, once, and puts the figure back in normalized units. A launch too big for the screen is refitted by `fit_figure_to_frame` as before, which measures the borders after its own `drawnow` and lays the window out from the size it asks for. Nothing is read back to lay anything out, so B2.33's read-back scaling does not come back: the size read is only compared with the one asked for. The axes are in normalized units, set from the asked figure, so once the figure has its size back they are exactly 1100 by 600. The comment above the check says why it is there, with the numbers. The restored position puts the window exactly where the launches that came out right put it, outer edge `[403 192 1116 695]`.

**Flicker, and what changed in the launch's timing.** The size is checked before the first frame is computed, so a window that is given its size back is resized while it is still black and empty, not after the frame is drawn into it; checking after the frame was drawn would show the frame squashed and then stretched. The cost is that the window, black with its control row, now appears while the first frame is computed, rather than with it when the launch returns; and the launch returned in 4.5 to 5.0 s with the fix against 4.0 to 4.3 s on HEAD in the probes, the first paint now done inside it. I did not measure how long the window stays empty. An oversized launch already showed its window before the frame, through `fit_figure_to_frame`. Q2 lists the choice.

**Evidence, with the fix.** The same probes, on the working tree, R2024a, fresh processes. `probe_b238`, 12 launches: 12 of 12 exactly `fig [411 200 1100 656] outer [403 192 1116 695] ax [1 57 1100 600]` at every reading, from straight after the launch to 12 s. `probe_b238_log`, 10 launches: in all 10 the window read `[1090 649]` once drawn (with a `SizeChangedFcn` set, the shrink came every time), and in all 10 it was given `[1100 656]` back and kept it to 8 s, verbatim for each: `sizes seen [1100 656] -> [1090 649] -> [1100 656] | 8s fig [411 200 1100 656] outer [403 192 1116 695] ax [1 57 1100 600]`. So 22 of 22 launches came out exactly right, against 4 of 14 undersized on HEAD over both probes. Since the logged HEAD runs also show MATLAB giving the size back by itself, those 10 do not prove that each restore was the fix's; HEAD logged run 3 shows what happens without it.

**The test.** A test session has already shown figures, so the moment cannot be had for real in one; I made it, as B2.33's test does, but at the show rather than at a resize. A new test, `launch_window_drawn_smaller_gets_its_size_back`, sets the root default `DefaultFigureCreateFcn`, restored by a teardown, to a new helper, `read_smaller_when_shown`, which adds a `PostSet` listener on the new figure's `Visible`. The first time it turns `'on'`, a second helper, `read_smaller_once_shown`, keeps the asked position and makes the figure read 5 pixels in from its left and bottom and 10 by 7 pixels smaller, as the real window did. The test launches through `start_gui`, which checks the figure size and the axes against the frame above the row, asserts the shrink happened, and checks that the figure is back at the asked position. A probe showed first that a figure's `Visible` is `SetObservable` in R2024a (`findprop(matlab.ui.Figure, 'Visible').SetObservable` is 1, and the listener fired on `'on'` and `'off'`). On a `git archive` copy of HEAD with the new test file, the test failed on 3 verifications, verbatim: `the GUI figure size, pixels: the frame above the control row`, `the axes, pixels: the frame above the control row` (actual `[1 56.402 1090 593.6]`, the real launch's numbers) and `the launch window is back where and as big as it asked` (`[416 205 1090 649]` against `[411 200 1100 656]`). The file's header says what the test does and that it restores the root default.

**Call sites, and why the list is exhaustive.** No signature changed, and nothing new is callable from outside either file. `git grep -n -I -i` over every tracked file outside this plan for `launch_fits_screen`, `DefaultFigureCreateFcn`, `getpixelposition(fig)` and `Visible = 'on'` finds the launch's new lines, `launch_fits_screen`'s one call and its definition, the comment naming it, and in the test file the tests that already show their figure and the new test's lines. Nothing else in the repo set `DefaultFigureCreateFcn` or listened to a figure's properties before. The README does not describe the launch window's size. No ancestral or excluded directory remains (O1.1).

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 162
         Passed: 162
         Failed: 0
     Incomplete: 0
       Duration: 204.6666 seconds testing time.
```

That is B2.37's 161 and the new test. Every GUI test's launch now draws its window once, for the `drawnow`. `checkcode`: 0 messages over all 39 `.m` files in the root, `tests/` and `tools/`; `mandelbrot_gui.m` 0 → 0, `tests/test_mandelbrot_gui.m` 0 → 0. The harness does not use the GUI, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. Every line of the touched code is 100 characters or fewer, with LF line endings.

**Plan items.** B2.38 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. Section 2's entry-point table says the launch window is now laid out exactly as a session's first, and a Q2 row records when the size is checked.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B2.39 — settings written before their frame is computed</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name. The item still held at HEAD (`c2ee351`): `explore_click` wrote `state.center` and `state.width`, then called `generate_frame` inside `show_frame`'s argument list; in `mandelbrot_gui`, `set_color_mode`, `enter_color_levels` (through `read_setting`'s output), `enter_max_depth` and `set_gpu_mode` wrote their setting and then called `draw_current_frame`, and `set_resolution` wrote `resolution` and `zoom_rect_size` and refitted the window before it. An error in the compute, or Ctrl+C during it, so left the state on the new view and the screen on the old frame, and since S3.6 a switch of mode redraws `depth_map`, so nothing brought them back in line. S3.6's scratch `demo_stale.m` showed it after one click: centre `-0.840 + 0.224i` to `-1.839 + 0.500i`, width 5 to 0.5, frame on screen unchanged.

**Every path that recomputes, and why the list is exhaustive.** `git grep -n "generate_frame("` over the repo's `.m` files outside `tests/` finds four callers: `explore_click`, `mandelbrot_gui`'s `draw_current_frame`, `movie_frame_renderer` (GO!'s frames, which write nothing to the state) and `tools/golden_harness.m` (no GUI). `git grep -nE "state\.(width|center|resolution|depth_levels|log_colour|computation_mode|max_search_depth|zoom_rect_size|cmap_name) *="` finds every writer of a setting a frame reads: the launch's defaults, `explore_click`, and in `mandelbrot_gui` the launch draw, the Explore case of `set_app_mode` (`zoom_rect_size`, from an unchanged `resolution`), `set_color_mode`, `set_color_map` (`cmap_name`, with no compute: it redraws `depth_map`), `enter_max_depth`, `set_gpu_mode` and `set_resolution`; `enter_color_levels` wrote `depth_levels` through `read_setting`'s output. `draw_current_frame` had seven callers: the launch, `redraw_frame_on_screen` (only with an empty `depth_map`, its settings unchanged), and the five setting callbacks. No ancestral or excluded directory remains (O1.1). So the paths are the click and the five setting callbacks; the launch and the empty-`depth_map` redraw write nothing between their last setting and their compute that a failure could strand.

**The fix.** Compute first, write after. `explore_click` computes the frame into a local, from its local `center` and `width`, then writes the two, then calls `show_frame`. In `mandelbrot_gui`, `draw_current_frame` now calls a new nested `view_frame()`, which builds the view's settings from the state and calls `generate_frame`; `view_frame(name, value)` does the same with one setting taken as `value`, and only reads the state. A new nested `draw_with_setting(name, value, show_control)` calls `view_frame(name, value)`, then writes `state.(name) = value`, then calls `show_frame`. The Colours buttons, the colour-levels and max-depth boxes and the GPU checkbox call it with a local value instead of writing the state; `set_resolution` does the same by hand, since it also writes `zoom_rect_size` and refits the window, now after the compute. Each of the five also passes `show_control`, which sets its control from the state: the Colours button of `log_colour` (a new nested `select_colour_button`), the box's text through `setting_string`, the checkbox's `Value`, the menu's entry. An `onCleanup` calls a new local function, `show_unless_set`, when the callback ends, and it calls `show_control` only if the setting does not hold the value asked for, that is, only if the compute did not finish; on success nothing is touched, so a typed box keeps its text as before. The order, not a restore, does the work, because Ctrl+C is not caught by `try`/`catch` (an `onCleanup` still runs). What is left uncovered is the short stretch after the write: `show_frame` itself (it stores `depth_map` first, so the state and `depth_map` agree and a switch of mode redraws the right frame) and, for the resolution menu, `fit_figure_to_frame`; neither computes. `set_color_map` recomputes nothing and is unchanged.

**Tests.** A new method of `mandelbrot_test_case`, `verify_fails_in_generate_frame(test_case, action, label)`, writes a stand-in `generate_frame` that errors at once (`mandelbrot_test_case:generate_frame_failed`) to a temporary folder, puts it first on the path, verifies that `action` ends in that error, and takes it off the path again through an `onCleanup`, so the rest of the test computes with the real one. `test_explore_click/failed_click_leaves_the_view_and_the_frame`, for each of the normal, alt and extend clicks, checks that the centre, width, `depth_map` and the drawn image are unchanged after a failed click, then that a real click zooms from there (`check_click`). `test_mandelbrot_gui/failed_redraw_leaves_the_window_as_it_was` fails the smooth button, colour levels `30`, max depth `1000`, the `480x360` entry, the GPU checkbox (where `canUseGPU()`) and a click in turn, and after each checks the whole window against its launch state (a new helper, `whole_window`: `window_view`'s view, colours, `depth_map`, drawn frame, colormap and readouts, plus `resolution`, `zoom_rect_size`, `depth_levels`, `max_search_depth`, `computation_mode`, and the figure's and axes' pixel positions) and the control (`bright` still selected, the boxes at `50` and empty, the menu on its launch entry, the checkbox cleared). Then, with the real `generate_frame`, it checks the drawn frame against the state's view, sets colour levels to 30, switches to Movie and back, checking the frame each time, and clicks. On a `git archive` copy of HEAD with the new test files, all four tests failed, at all 13 of their checks; the diagnostics, verbatim, with counts:

```
      3     centre, width, depth_map and the frame on screen after a failed click
      1     enter_color_levels: the box after a failed redraw
      1     enter_color_levels: the window after a failed redraw
      1     enter_max_depth: the box after a failed redraw
      1     enter_max_depth: the window after a failed redraw
      1     frame drawn after the failed redraws
      1     the Colours button after a failed redraw
      1     the GPU checkbox after a failed redraw
      1     the resolution menu after a failed redraw
      1     the window after a failed Colours redraw
      1     the window after a failed GPU redraw
      1     the window after a failed click
      1     the window after a failed resolution redraw
```

With the fix all four pass. The success paths are covered unchanged by the existing tests of each control, the click, the resolution menu's layout and settling (B2.14, B2.33, B3.10) and the switch of mode (S3.6), all of which pass.

**Headers.** `explore_click` says the centre and width are written only once the frame is computed, and its `center` and `width` input lines say when. `mandelbrot_gui` has a new paragraph after the refused-entry one saying what every recomputing control and a click do on a failed or stopped compute, and its `depth_map` state line says it is always the frame of the view's settings; the comment above `redraw_frame_on_screen` says why that holds. `show_unless_set` has a header of its own. `mandelbrot_test_case` lists the new method, and `test_explore_click` and `test_mandelbrot_gui` describe the new tests; the paragraph of `test_mandelbrot_gui`'s header that took the new sentence is rewrapped, its words otherwise unchanged.

**Call sites.** No signature changed: `explore_click(state)` and every callback keep theirs, except that `set_color_mode` now names its first input, the button group, where it took `~`. `draw_with_setting`, `view_frame` and `select_colour_button` are nested in `mandelbrot_gui` and `show_unless_set` is local to it, so nothing outside the file can call them; `git grep` finds no other use of the names, and none of the new nested functions' variables (`frame`, `settings`, `resolution`, `log_colour`, `depth_levels`, `computation_mode`, `in_step`) is a variable of `mandelbrot_gui`'s own body, so none is shared with it. The callbacks are still installed on the same controls, which the tests' `find_control` locates by name. The README describes no failure behaviour.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool check test`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 40
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 193
         Passed: 193
         Failed: 0
     Incomplete: 0
       Duration: 199.5588 seconds testing time.
```

That is S3.6's 189 and the four new tests. `checkcode`, verbatim: `explore_click.m: 0 messages`, `mandelbrot_gui.m: 0 messages`, `tests/mandelbrot_test_case.m: 0 messages`, `tests/test_explore_click.m: 0 messages`, `tests/test_mandelbrot_gui.m: 0 messages`. The harness does not use the GUI, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. Every line of the touched files is 100 characters or fewer, with LF line endings.

**Plan items.** B2.39 ticked. S3.6 has a note that its redraw is now exact on every path. A Q2 row records the choice to set the control back. The 0.4 heading stays ☑️: no 🔴 item is open, but B2.35 (🟠, waiting on Q7) and B3.12 (🟡) are.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.1 — the global centre and multiprecision</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line. The item still held at HEAD: `pixel_to_complex`, the former `convert_pixel_to_complex_coords`, read the globals `center`, `width` and `resolution`, and when `use_multiprecision(width)` was true it ran `center = mp(center)` on the global itself before handing it to `complex_at_pixel`. Its only other caller in the app is `explore_mouse_move`, which runs on every mouse move and once from `show_frame` right after every explore-mode draw, so with Advanpix installed the first draw of a frame below 1e-11 turned the view's centre into `mp` before anyone clicked. Reading `explore_click` showed a second route the item did not name. It stores the click's point, `center = pixel_to_complex(pixel_coords)`, which is `mp` whenever the frame clicked on is below 1e-11, because `complex_at_pixel` converts its own copy of the centre and `mp` plus `double` is `mp`. Nothing ever turned it back. So removing the wrapper's write alone would not have met the item: after a zoom back out, `center` would still have been the `mp` value the last deep click stored. While `center` stays `mp` above 1e-11, every later frame is computed with an `mp` centre although `generate_frame` would not have chosen `mp` for that width: `frame_grid` builds its edges from it, which with Advanpix means `mp` arithmetic, and in GPU mode `gpuArray.linspace` would be handed `mp` bounds, B3.4's failure, above the threshold where B3.4 says it cannot happen. That last point is from reading; the stand-in below cannot show it, since it is a subclass of `double`.

**The decision.** The real requirement has two halves: a deep view's centre must keep its digits, and zooming back out must return to `double`. Keeping `center` always `double` fails the first half. At 1100 columns a frame 1e-15 wide has a pixel spacing of about 9e-19, while a `double` near `|c|` of 0.84 is rounded by up to half of 1.1e-16, so a `double` centre could be off by up to about 60 pixels there, and by whole frames deeper. So `center` keeps the `mp` value a deep click gives, unrounded. Leaving it `mp` for good fails the second half. I made the stored centre's class follow the view's width through `use_multiprecision`, the one place that decides it (B2.4): after `explore_click` has set the new width, `center = double(center)` when `use_multiprecision(width)` is false. The class follows the new width, not the old one at which the click was converted, which is why the conversion sits after the width update and not in `pixel_to_complex`. Turning the centre back to `double` at 1e-11 costs nothing visible: there the spacing is about 9.1e-15 at 1100 columns, and rounding a centre with `|c|` below 2 moves each part by at most 1.1e-16, about 0.01 pixel, which is all the `double` path resolves anyway. I did not convert the other way. A centre stored from a frame 1e-11 or wider stays `double` when the zoom takes the width below 1e-11: converting it would add no digits, `generate_frame` and `complex_at_pixel` already convert their own copies, and the next deep click stores an `mp` centre anyway. So `center` is `mp` exactly when it came from a click on a frame below 1e-11 and the view is still below 1e-11. I added this to the Q2 defaults table, with the alternatives.

**The fix.** `pixel_to_complex` lost its three-line `if` block and now only reads the globals and calls `complex_at_pixel`, whose result is unchanged, since `mp(mp(x))` and `mp(x)` hold the same value; nothing global is written. In `explore_click`, after the `SelectionType` branch that sets the new width, a new statement turns `center` back to `double` when `use_multiprecision(width)` is false. Without Advanpix that is always the case and `double` of a `double` is the same value, so the explore path is bit-identical to HEAD's. The once-per-session `use_multiprecision:no_advanpix` warning can now come from this call rather than from `generate_frame`'s, with the same text and the same width, on a click that crosses 1e-11 on the way in.

**Every place a centre becomes `mp`.** `git grep -n -I` over the tracked files outside this plan for `mp(`, for assignments to `center`, and for `pixel_to_complex` finds three conversions. `generate_frame` converts its own `center` and `width` arguments, locals, and `complex_at_pixel` converts its own `center` argument, a local; both are fine and unchanged. The third was `pixel_to_complex`'s write to the global, now gone. The global `center` is written in four places: the launch values in `mandelbrot_gui` and `mandelbrot.m`, both `double` literals; `explore_click`, covered above; and `tools/golden_harness.m`, which sets a `double` frame for its checksum. Since B2.28, GO! keeps its movie centre in a local and writes no global. `location`, the readout's point, is still `mp` while the pointer is over a deep frame, which is what a deep readout needs, and `show_frame` recomputes it right after every draw, so after a zoom back out it is `double` again too. The Movie case of `set_app_mode` takes `real(center)` and `imag(center)` as the movie centre, so on a deep view they are `mp`, as on HEAD; only the zoom-out case changed for them, where they are now `double`. No signature changed. The README does not mention `mp` or the centre's class, and no ancestral or excluded directory remains (O1.1).

**Evidence, with a stand-in `mp`.** As in B2.4, Advanpix is not installed, so a stand-in `mp` class in a scratch directory took its place: a subclass of `double` whose `plus` and `minus` return `mp`, as Advanpix arithmetic does, whose static `Digits` does nothing, and whose constructor logs the class it was given. Without the `plus` override, `mp` plus `double` would come back `double`, and the second route above would not show. A scratch function, `run_scenario`, built the explore state as `test_explore_click` does, with a 60-by-40 hidden figure at the seahorse-valley centre `test_pixel_coordinates` uses, `-0.743643887037151 + 0.131825904205330i`, width 3e-11, 20 colour levels and a search cap of 3000. It first called `pixel_to_complex` at width 3e-12 with a `double` global centre, then clicked through `show_frame`'s own `WindowButtonDownFcn` five times, twice in and three times out, printing `center`'s class after each click, whether its value equals `complex_at_pixel` of the click at the old width, and the stand-in's log. It ran on a `git archive` copy of HEAD and then on the working tree, in one R2024a process. Verbatim, less MATLAB's startup warning about a missing folder on the user's path:

```
--- HEAD: which('mp') = C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b31\stub\mp.m
    explore_click from C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b31\head\explore_click.m
    start:                width 3e-11    center class double
    pixel_to_complex at width 3e-12 with a double center: result mp, global center now mp, global unchanged in value 1, log {mp(double) mp(mp) mp(double)}
    click 1 normal    3e-11 -> 3e-12    center class mp     location class mp     value ok 1  mp log {Digits(34) mp(double) mp(mp)}
    click 2 normal    3e-12 -> 3e-13    center class mp     location class mp     value ok 1  mp log {mp(mp) mp(double) Digits(34)}
    click 3 alt       3e-13 -> 3e-12    center class mp     location class mp     value ok 1  mp log {mp(mp) mp(double) Digits(34)}
    click 4 alt       3e-12 -> 3e-11    center class mp     location class mp     value ok 1  mp log {mp(mp) mp(double)}
    click 5 alt       3e-11 -> 3e-10    center class mp     location class mp     value ok 1  mp log {mp(double)}
--- fix: which('mp') = C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b31\stub\mp.m
    explore_click from G:\My Drive\coding projects\mandelbrot-explorer\explore_click.m
    start:                width 3e-11    center class double
    pixel_to_complex at width 3e-12 with a double center: result mp, global center now double, global unchanged in value 1, log {mp(double) mp(double)}
    click 1 normal    3e-11 -> 3e-12    center class double location class mp     value ok 1  mp log {Digits(34) mp(double)}
    click 2 normal    3e-12 -> 3e-13    center class mp     location class mp     value ok 1  mp log {mp(double) Digits(34) mp(mp)}
    click 3 alt       3e-13 -> 3e-12    center class mp     location class mp     value ok 1  mp log {mp(mp) mp(double) Digits(34)}
    click 4 alt       3e-12 -> 3e-11    center class double location class double value ok 1  mp log {mp(mp) mp(double)}
    click 5 alt       3e-11 -> 3e-10    center class double location class double value ok 1  mp log {}
24.1.0.2537033 (R2024a)
```

In the click lines the log lists each distinct call once, in order of first appearance. On HEAD the wrapper's write shows twice: in the direct call, where the global became `mp` with its value unchanged, and after click 1, whose own result was `double` from the 3e-11 frame but which `show_frame`'s mouse-move call turned into `mp` at the new width. HEAD's `center` then stayed `mp` all the way out to 3e-10, where it still built an `mp` on the last click. With the fix the direct call leaves the global `double`, the click from 3e-11 stores a `double`, the two clicks on deep frames store `mp`, the zoom out to 3e-11 stores a `double`, and at 3e-10 no `mp` is made at all. Every stored value equals the click's point as `complex_at_pixel` gives it at the old width. The stand-in computes in `double`, so this shows which class each value has and which branch runs, not anything about Advanpix's precision; that rests on the reasoning above.

**Tests.** `tests/mandelbrot_test_case.m` has a new method, `use_stand_in_mp`, which a test calls first. It assumes `which('mp')` is empty, so with real Advanpix the test is filtered rather than run against a stand-in that would shadow it. It then writes the same stand-in, without the log, into a `TemporaryFolderFixture` folder, puts that on the path with a `PathFixture`, clears the class at teardown before the path is restored, and asserts that `which('mp')` finds it. `test_pixel_coordinates/wrapper_leaves_global_center_alone_below_threshold` sets a 7-by-5 frame at width 1e-13 with a `double` centre and, at four pixels, checks that `pixel_to_complex` returns an `mp` equal to `complex_at_pixel`'s point and leaves all three globals as they were, `center` still `double`. `test_explore_click/deep_centre_is_mp_only_while_deep` clicks through the same five steps as the scenario on a 60-by-40 frame, and after each click checks the width, `center`'s class (`double`, `mp`, `mp`, `double`, `double`), its value against `complex_at_pixel` at the old width, and that `depth_map` is the frame `generate_frame` gives there. Run on the HEAD copy with the new test files, both fail: the first on the global's class at all four pixels, the second at clicks 1, 4 and 5. Run in one session in the order stand-in test, then `test_pixel_coordinates/deep_zoom_without_advanpix`, `test_explore_click`'s new test and `test_generate_frame/deep_zoom_without_advanpix`, all four pass and `which('mp')` is empty afterwards, so the stand-in does not leak into the tests that need `mp` absent. Both classes' headers say what the new tests check.

**Headers.** `pixel_to_complex` now says that nothing global is written, that `complex_at_pixel` converts its own copy so the result is `mp` below 1e-11, and what it did until B3.1; its Globals block lists `center` as read only. `explore_click` says when the stored centre is `mp` and when it goes back to `double`, and why a centre from a wider frame stays `double`; its Globals entry for `center` says the same in brief, and its See also names `use_multiprecision`. `use_multiprecision` no longer counts `pixel_to_complex` among the functions that convert, names `explore_click` as keeping an `mp` centre only below 1e-11, and adds it to See also. Every line of the touched files is 100 characters or fewer, with LF line endings.

**Golden reference and checks.** Every harness frame is wider than 1e-11 and Advanpix is not installed, so replay was expected to pass unchanged, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, HEAD → fix:

| file | before | after |
|---|---|---|
| `explore_click.m` | 1 | 1 |
| `pixel_to_complex.m` | 1 | 1 |
| `use_multiprecision.m` | 0 | 0 |
| `tests/mandelbrot_test_case.m` | 0 | 0 |
| `tests/test_pixel_coordinates.m` | 3 | 3 |
| `tests/test_explore_click.m` | 6 | 7 |

The one new message is the `global` declaration in the new click test, the same message the file's other tests that set globals carry. `buildtool` from the repo root, R2024a, exit status 0, verbatim:

```
** Starting check
Analysis Summary:
    Total Files: 34
         Errors: 0 (Threshold: 0)
       Warnings: 81 (Threshold: Inf)
** Finished check
```

```
Test Summary:
    Total Tests: 145
         Passed: 145
         Failed: 0
     Incomplete: 0
       Duration: 127.5779 seconds testing time.
                 
** Finished test
```

That is B2.34's 143 tests and the two new ones. With no Advanpix here, neither new test was filtered.

**What else this closes.** Nothing else. B3.4 stands as written: below 1e-11 `generate_frame` still hands `mp` bounds to the GPU path. What changed for it is that an `mp` centre no longer reaches the GPU path above 1e-11 after a zoom out. O2.2, removing the globals, would still remove `pixel_to_complex` as a wrapper altogether; this fix did not need it. While I worked, the user ticked answers in the waiting-on-input section, among them Q3, which unblocks O2.2; I left those ticks out of this commit, as they are the user's. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.2 — movies without MPEG-4</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name, not by line. Since B2.29 the repo has one `VideoWriter`, in `write_movie`, and it was opened as `VideoWriter(file_name, 'MPEG-4')` whatever the platform; GO! in `mandelbrot_gui` and the movie branch of `mandelbrot.m` both reach it, with the name `'movie'`. Where `VideoWriter.getProfiles()` lists no MPEG-4 profile, as on Linux, that call errors, so neither movie could be written there at all, and only after the parallel pool had started. Here, R2024a on Windows, the profiles are Archival, Motion JPEG 2000, Motion JPEG AVI, Grayscale AVI, Indexed AVI, MPEG-4 and Uncompressed AVI, so it is unreachable on this machine, and it errors rather than misleads, so 🟡 as filed. The movie tests hid it: `test_write_movie`'s three movie tests and `test_mandelbrot_gui/go_leaves_the_view_alone` were skipped by assumption without MPEG-4, so on such a machine no movie code ran under test.

**The fix.** A new helper, `movie_profile(available)`, is the one place that chooses the profile. It returns `'MPEG-4'` when `available` holds it and `'Motion JPEG AVI'` otherwise, with a one-line warning, identifier `movie_profile:no_mpeg4`: `VideoWriter has no MPEG-4 profile here, so the movie is written as Motion JPEG AVI (.avi).` `available` defaults to `{VideoWriter.getProfiles().Name}`; passing a list is the test seam, so the decision and its warning are tested on a machine that has MPEG-4. Motion JPEG AVI is available on every platform VideoWriter supports, so there is no third case. `which('movie_profile', '-all')` was empty before the file was added. `write_movie` takes an optional sixth argument, `profile`, empty or omitted for `movie_profile()`'s choice, which the tests use to write the fallback here; the choice is made where the profile was named before, after the pool has started and just before the writer is opened, so where MPEG-4 exists the writer is opened exactly as before. `write_movie` now also returns `file_path`, `fullfile(video.Path, video.Filename)`, since the file's name is no longer the same everywhere. I checked how VideoWriter names a file: it adds the profile's extension to a name without one, `'movie'` becoming `movie.mp4` or `movie.avi`, and adds it even to a name with another, `VideoWriter('y.mp4', 'Motion JPEG AVI')` writing `y.mp4.avi`, so the header now says to pass a name without an extension, as both callers do. GO! and `mandelbrot.m` keep the path, `movie_file = write_movie(...)`, and print `Movie written to <path>` after their `toc`. They print it after every movie, MPEG-4 or not: the file's place is the current folder, which the user may not be looking at, and one rule is simpler than a message only on the fallback; Q2 lists this. GO!'s tooltip now reads `Render the zoom movie and write it to movie.mp4 in the current folder (movie.avi where MPEG-4 is not available)`. The help of `write_movie`, `mandelbrot_gui` (GO!'s description, the Output line, the callback's comment) and `mandelbrot.m` (the movie-mode paragraph, the Output line) names `movie.avi` and the warning and says the path is printed, and both name `MOVIE_PROFILE` in See also. `mandelbrot.m`'s list of the variables it leaves in the caller's workspace (B2.30) now has `movie_file`, which is assigned before it is read. `.gitignore` already ignores `*.avi`.

**Call sites, and why the list is exhaustive.** `git grep -n -I -e write_movie -e VideoWriter -e movie_profile -e writeVideo -e '\.mp4' -e '\.avi'` over every tracked file but this plan, comment lines left out, plus the new untracked `movie_profile.m`: `write_movie` is called by GO! and by `mandelbrot.m`, and by `test_write_movie`; `VideoWriter` appears in live code only in `write_movie.m` and `movie_profile.m`, and otherwise in the tests' `getProfiles` checks; `.mp4` and `.avi` only in the tooltip, the tests and `.gitignore`. No existing call changes meaning: the new input is optional and last, and the new output is only taken where it is used. The only tracked non-`.m` files are `.gitignore`, this plan, the README, a title only, and the golden reference. No ancestral or excluded directory remains (O1.1).

**Evidence, the real GUI and the script.** A scratch runner, `run_b32`, ran three cases, each in its own `matlab -batch` process, from an empty scratch folder in the scratchpad, outside the repo, as the current folder, so the movies landed there: `head`, a `git archive` of HEAD; `fix`, the working tree; and `avi`, the working tree with a stand-in `movie_profile.m` first on the path, the real file with only its default line changed to `available = setdiff({VideoWriter.getProfiles().Name}, {'MPEG-4'})`, so the decision, the warning and everything after them are the real code with MPEG-4 absent. Each opened a pool with `parpool` first, launched the GUI and hid it, switched to Movie through the mode group's `SelectionChangedFcn`, typed `1` into the zoom-level box, `0.2` into the movie-time box (6 frames) and `-0.75` and `0.1` into the centre boxes, each through its `Callback`, and pressed GO! through its `Callback`. It then decoded the file with `VideoReader` and compared each frame with the frame computed directly, `depth_to_rgb(generate_frame(...), cmap)` at `movie_widths(width, 1, 0.2, 30)` and the typed centre. It then ran the script's movie on a scratch copy of the case's `mandelbrot.m` with `app_mode = 'movie'` and `n_zooms = 6` the only changes, 500 by 500, and decoded that too, saving both movies' frames. R2024a, verbatim, less MATLAB's startup warning about a missing folder on the user's path and the per-worker `use_multiprecision:no_advanpix` warnings of the script's movie, which every case printed alike (B2.4):

```
head: write_movie resolves to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\head\write_movie.m
head: movie_profile resolves to 
head: files in run folder before: 0
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 3.192022 seconds.
head: GO! last warning: id "", message ""
head: files in run folder after GO!: movie.mp4
head: movie.mp4: 6 frames, 1100x600, 30 frames/s, 208292 bytes
head: mean abs difference from the directly computed frames, grey levels: [5.49 5.51 3.33 2.51 1.25 0.87]
Elapsed time is 2.225882 seconds.
head: script last warning: id "", message ""
head: files in run folder after the script: movie.mp4
head: movie.mp4: 6 frames, 500x500, 30 frames/s, 117107 bytes
Parallel pool using the 'Processes' profile is shutting down.

fix: write_movie resolves to G:\My Drive\coding projects\mandelbrot-explorer\write_movie.m
fix: movie_profile resolves to G:\My Drive\coding projects\mandelbrot-explorer\movie_profile.m
fix: files in run folder before: 0
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
Elapsed time is 3.514826 seconds.
Movie written to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\run_fix\movie.mp4
fix: GO! last warning: id "", message ""
fix: files in run folder after GO!: movie.mp4
fix: movie.mp4: 6 frames, 1100x600, 30 frames/s, 208292 bytes
fix: mean abs difference from the directly computed frames, grey levels: [5.49 5.51 3.33 2.51 1.25 0.87]
Elapsed time is 2.360901 seconds.
Movie written to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\run_fix\movie.mp4
fix: script last warning: id "", message ""
fix: files in run folder after the script: movie.mp4
fix: movie.mp4: 6 frames, 500x500, 30 frames/s, 117107 bytes
Parallel pool using the 'Processes' profile is shutting down.

avi: write_movie resolves to G:\My Drive\coding projects\mandelbrot-explorer\write_movie.m
avi: movie_profile resolves to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\stub\movie_profile.m
avi: files in run folder before: 0
Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
[Warning: VideoWriter has no MPEG-4 profile here, so the movie is written as Motion JPEG AVI (.avi).] 
[> In movie_profile (line 28)
In write_movie (line 51)
In mandelbrot_gui/go_button_callback (line 543)
In run_b32 (line 32)] 
Elapsed time is 3.223052 seconds.
Movie written to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\run_avi\movie.avi
avi: GO! last warning: id "movie_profile:no_mpeg4", message "VideoWriter has no MPEG-4 profile here, so the movie is written as Motion JPEG AVI (.avi)."
avi: files in run folder after GO!: movie.avi
avi: movie.avi: 6 frames, 1100x600, 30 frames/s, 356642 bytes
avi: mean abs difference from the directly computed frames, grey levels: [1.37 1.8 1.58 1.33 0.944 0.614]
[Warning: VideoWriter has no MPEG-4 profile here, so the movie is written as Motion JPEG AVI (.avi).] 
[> In movie_profile (line 28)
In write_movie (line 51)
In script_movie (line 110)
In run_b32>run_script (line 82)
In run_b32 (line 64)] 
Elapsed time is 2.121872 seconds.
Movie written to C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b32\run_avi\movie.avi
avi: script last warning: id "movie_profile:no_mpeg4", message "VideoWriter has no MPEG-4 profile here, so the movie is written as Motion JPEG AVI (.avi)."
avi: files in run folder after the script: movie.avi
avi: movie.avi: 6 frames, 500x500, 30 frames/s, 231154 bytes
Parallel pool using the 'Processes' profile is shutting down.
```

My first `avi` run stopped after GO!, on the runner's own `movefile`, because the runner's `VideoReader` still held `movie.avi` open; the output up to there was the same as above. I added `clear reader` before each `movefile` and ran the `avi` case again in a fresh folder, which is the run shown. Without MPEG-4, then, GO! and the script each warn once, write `movie.avi` and nothing else, and print its full path, and the file decodes to the 6 frames of the movie's size and frame rate. Its frames are within 0.6 to 1.8 grey levels, on average, of the frames computed directly, closer than MPEG-4's 0.9 to 5.5 on the same movie. The saved frames were then compared in one more R2024a process, verbatim:

```
gui_frames: head [600 1100 3 6], fix [600 1100 3 6], avi [600 1100 3 6]; head vs fix isequal 1, largest difference 0 grey levels; avi vs fix mean abs difference per frame [5.58 5.81 3.57 2.68 1.3 0.919], grey levels
script_frames: head [500 500 3 6], fix [500 500 3 6], avi [500 500 3 6]; head vs fix isequal 1, largest difference 0 grey levels; avi vs fix mean abs difference per frame [1.99 2.03 2.01 2.06 2.04 2.08], grey levels
24.1.0.2537033 (R2024a)
```

Where MPEG-4 exists, both movies decode to exactly HEAD's frames, and the files are the same size. `cmp -l` finds 12 differing bytes in each pair, and parsing the boxes puts all of them in `moov`, after `mdat`, in the low bytes of the creation and modification times of `mvhd`, `tkhd` and `mdhd`; `mdat`, the encoded frames, is byte-identical. The one difference a user sees there is the new `Movie written to` line.

**Tests.** `tests/test_write_movie.m` has a test parameter `profile`, `chosen` (`''`, `write_movie`'s own choice) and `avi` (`'Motion JPEG AVI'`), and its three movie tests take it, so each runs twice: MPEG-4 and Motion JPEG AVI here, and Motion JPEG AVI twice where there is no MPEG-4; none is skipped any more. Their helper `needs_mpeg4` is replaced by `in_temporary_folder`, which applies the `WorkingFolderFixture` as before, returns the extension the profile gives, and for `chosen` without MPEG-4 silences `movie_profile:no_mpeg4`, which has a test of its own. The order test now also checks that `write_movie` returns `fullfile(pwd, ['ordered', extension])`, and every test reads and deletes the file by the name it gets back or expects, not `*.mp4`. Three new tests cover `movie_profile`: with MPEG-4 among the profiles it is chosen without a warning; without it, among other profiles or none, Motion JPEG AVI is chosen with `movie_profile:no_mpeg4`; and with no argument it chooses MPEG-4 exactly when `VideoWriter.getProfiles()` lists it. `go_leaves_the_view_alone` no longer assumes MPEG-4: it expects `movie.mp4` and no warning where MPEG-4 exists, `movie.avi` and `movie_profile:no_mpeg4` where it does not, captures what GO! prints through a new helper `fire_capturing_output` (FIRE inside `evalc`, with a `%#ok<INUSD>` since Code Analyzer does not see its inputs read there), checks that it printed `Movie written to` and the file's full path, and that the temporary folder holds exactly that one `movie.*` file; it reads the movie by that path. `movie_boxes_are_labelled_and_explained` now also requires `movie.avi` in GO!'s tooltip. Both classes' headers, and `test_mandelbrot`'s note on why it does not run movie mode, say this. Run against a `git archive` of HEAD with only the two test files replaced, every one of the six parameterized movie tests and the three `movie_profile` tests errors (HEAD's `write_movie` takes five inputs and returns nothing, and has no `movie_profile`), and both GUI tests fail by verification, on the tooltip and on the printed path. The fallback path of `test_write_movie` and the profile tests run here; the `chosen`-without-MPEG-4 branch of `in_temporary_folder` and of the GO! test can only run where MPEG-4 is missing, and the stand-in run above is what exercised that path through GO! here.

**Golden reference and checks.** The fix touches only the movies, which the harness avoids, so replay was expected to pass, and it did, verbatim: `golden_harness replay: all 12 entries identical`, R2024a (24.1.0.2537033). `checkcode`, HEAD → fix:

| file | before | after |
|---|---|---|
| `write_movie.m` | 0 | 0 |
| `movie_profile.m` | new | 0 |
| `mandelbrot.m` | 1 | 1 |
| `mandelbrot_gui.m` | 39 | 39 |
| `tests/test_write_movie.m` | 1 | 0 |
| `tests/test_mandelbrot_gui.m` | 17 | 17 |
| `tests/test_mandelbrot.m` | 3 | 3 |

`test_write_movie`'s one message, a suggestion to move `VideoReader` out of a loop, is no longer reported now that the loop opens the file by the path `write_movie` returns. `buildtool` from the repo root, R2024a, exit status 0, verbatim (the startup path warning left out), 81 Code Analyzer warnings as after B3.1:

```
** Starting check
Analysis Summary:
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 81 (Threshold: Inf)
** Finished check

** Starting test
.......... .......... .......... .......... ..........
.......... .......... .......... .......... ..........
.......... Parallel pool using the 'Processes' profile is shutting down.
.......... .......... .......... ..Starting parallel pool (parpool) using the 'Processes' profile ...
Connected to parallel pool with 10 workers.
........
.Parallel pool using the 'Processes' profile is shutting down.


Test Summary:
    Total Tests: 151
         Passed: 151
         Failed: 0
     Incomplete: 0
       Duration: 133.2426 seconds testing time.
                 
** Finished test
```

That is B3.1's 145 tests, three new `movie_profile` tests, and the three movie tests now run twice. Every touched line is 100 characters or fewer, with LF line endings. Every movie of these runs was written outside the repo, in the scratchpad or in the tests' temporary folders, and deleted afterwards, and each run's pool was closed with its process; `git status --ignored --short` lists no new movie, only the ignored, empty `movie.mp4` at the repo root that B2.29 found there before it began, unchanged.

**What else this closes.** Nothing else. O2.7 has a note that the file is `movie.avi` where VideoWriter has no MPEG-4 and that both entry points now print its path, which is a part of its "no prompt" complaint: they still write to the current folder without asking. Section 2's entry-point table and Q2 say what changed. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.4 — multiprecision on the GPU</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: `generate_frame`'s `use_multiprecision` block converts `center` and `width` to `mp` before the path is chosen, and the GPU branch hands them to `frame_grid(center, width, resolution, 'gpu')`, whose `gpuArray.linspace` builds the grid. The item still held at HEAD (`e15add8`). B3.1's entry noted a second route, an `mp` centre reaching the GPU path above 1e-11 after a zoom out, which `explore_click` no longer stores; but any caller can still pass an `mp` centre, and GO!'s movie takes its centre from the view's, `mp` on a deep view.

**Why it fails with real Advanpix.** Advanpix `mp` is its own class, not a subclass of `double`. A scratch class `fake_mp` that holds its value in a property, as such a class does, shows what `gpuArray` makes of one, R2024a, verbatim: `gpuArray.linspace(fake_mp, fake_mp, 5): parallel:gpu:array:LinLogspaceNonFloatScalar | The value arguments to linspace must be double or single scalars.` and `gpuArray(fake_mp): parallel:gpu:array:BadDataType | GPU arrays support only fundamental numeric or logical data types.` The tests' stand-in `mp` is a subclass of `double`, so `gpuArray` takes it and cannot show the failure: on HEAD, with it on the path, `frame_grid` in gpu mode returned `gpuArray`s of underlying class `double`, and a gpu-mode frame at 1e-13 came back whole.

**The decision.** The GPU computes in `double` only, so a frame that needs `mp` cannot be computed there at all; refusing gpu mode below the threshold would stop a deep zoom or a deep movie that the CPU can do. So `generate_frame` takes the CPU path for it, as it already does for a missing GPU. What decides is the class of the bounds once the precision block has run: `isa(center, 'mp') || isa(width, 'mp')`. That covers a frame below 1e-11 with Advanpix installed, and also an `mp` centre or width passed in by a caller at any width, which the GPU cannot take either. Turning such a centre back into `double` above 1e-11 would let it use the GPU, but it would silently drop digits the caller passed, and `explore_click` already returns the view's centre to `double` there (B3.1), so I did not. The warning follows B2.4's pattern: once per MATLAB session, from a persistent flag in `generate_frame`, since explore mode computes a frame on every click and a movie one per frame; `clear generate_frame` resets it, each `parfor` worker keeps its own, and the identifier is `generate_frame:gpu_multiprecision`. The check sits before the `canUseGPU()` check, so a frame in `mp` on a machine with no GPU gets this one warning, which is true there too, and not the `no_gpu` one. The GUI's GPU checkbox stays ticked; frames wider than 1e-11 go back to the GPU.

**The fix.** In `generate_frame`, after the precision block: if `computation_mode` is `'gpu'` and the bounds are `mp`, warn (once) and set `computation_mode = 'cpu'`. The CPU path is unchanged and ignores `min_depth`, as on any CPU frame. `generate_frame`'s header says when and why gpu mode takes the CPU path and how the warning behaves, and its `computation_mode` input names the case. `frame_grid`'s header says its gpu mode needs a `double` centre and width and that `generate_frame` never passes `mp` ones. `mandelbrot_gui`'s description of the GPU checkbox says a frame in `mp` is drawn on the CPU in either mode, with one warning, and that the box stays ticked.

**Evidence, with a stand-in `mp`.** A scratch probe put the same stand-in the tests use on the path and called `generate_frame` in gpu mode on a 12-by-8 frame at the seahorse-valley centre `-0.743643887037151 + 0.131825904205330i`, depth levels 20, search cap 3000, three ways: width 1e-13 with a `double` centre, width 1e-6 with an `mp` centre, and width 1e-6 with a `double` centre, clearing `generate_frame` before each. It records whether the GPU path ran, by whether the profiler saw `generate_frame>last_step`, a local function only that path calls, the last warning's identifier, and whether the map is `isequaln` to the CPU path's. It ran on a `git archive` copy of HEAD and then on the working tree, in one R2024a process, verbatim less MATLAB's startup warning about a missing folder on the user's path:

```
--- HEAD: generate_frame from C:\Users\Abhranil Das\AppData\Local\Temp\claude\c8bbfd062ed5fea4\04ba5682-5d61-4f50-a455-49cc645e5de1\scratchpad\b34\head\generate_frame.m
width 1e-13  center double gpu path run 1  warning ''  isequaln cpu map 1
width 1e-06  center mp     gpu path run 1  warning ''  isequaln cpu map 1
width 1e-06  center double gpu path run 1  warning ''  isequaln cpu map 1
--- fix: generate_frame from G:\My Drive\coding projects\mandelbrot-explorer\generate_frame.m
width 1e-13  center double gpu path run 0  warning 'generate_frame:gpu_multiprecision'  isequaln cpu map 1
width 1e-06  center mp     gpu path run 0  warning 'generate_frame:gpu_multiprecision'  isequaln cpu map 1
width 1e-06  center double gpu path run 1  warning ''  isequaln cpu map 1
24.1.0.2537033 (R2024a)
```

HEAD sent both `mp` frames down the GPU path, which with real Advanpix fails in `gpuArray.linspace`, as above; the fix computes them on the CPU, warns, and gives the same map, and leaves the `double` frame on the GPU. The stand-in computes in `double`, so this shows which path each frame takes, not anything about Advanpix's precision.

**Tests.** A new test, `test_generate_frame/mp_frame_on_gpu_takes_cpu_path`, calls `use_stand_in_mp` and clears `generate_frame` before and after. It checks that a gpu-mode frame at 1e-13 gives the warning and the CPU path's map, with some escapes, that a second call is warning-free, that an `mp` centre at 1e-6 gives the warning too, and, where `canUseGPU()` is true, that a `double` frame at 1e-6 in gpu mode gives none. It needs no GPU for the first three, since the check comes before `canUseGPU()`. On the HEAD copy with the new test file it fails on both expected warnings. The class header says what it checks.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I` over every tracked file outside this plan for `generate_frame(` finds the calls in `explore_click`, `mandelbrot_gui`'s redraw and GO!'s `render_frame`, the golden harness, and the tests; for `gpuArray`, `'gpu'` and `canUseGPU` it finds `frame_grid`'s gpu branch, called only from `generate_frame`, and the GUI's GPU checkbox and launch input, which only set `computation_mode`. So `generate_frame` is the one door to the GPU, and every caller in gpu mode now passes through the new check. The README does not mention the GPU or Advanpix. No ancestral or excluded directory remains (O1.1).

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 35
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 163
         Passed: 163
         Failed: 0
     Incomplete: 0
       Duration: 202.2999 seconds testing time.
```

That is B2.38's 162 and the new test. `checkcode`: 0 messages over all 39 `.m` files in the root, `tests/` and `tools/`. Every harness frame is wider than 1e-11 and `double`, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. Every touched line is 100 characters or fewer, with LF line endings.

**Plan items.** B3.4 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. A Q2 row records the choice, added in a plan-only commit after this one.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.7 — one-pixel frames</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: `frame_grid` builds its columns with `linspace(left, right, resolution(1))` and its rows with `linspace(top, bottom, resolution(2))`, and `complex_at_pixel` takes the real offset `width / 2` for a single column and the imaginary offset `-height / 2` for a single row, to stay its inverse (B1.3). The item still held at HEAD (`d2d7727`). A scratch probe on a `git archive` copy of HEAD gave, for a `[1 5]` frame of width 3 at `-0.5 + 0.25i`, the column `x = 1`, the right edge, where the centre is `-0.5`; for a `[7 1]` frame there, the row `y = 0.0357143`, the bottom edge, where the centre is `0.25`; and for a single pixel, `[1 1]` at `0.3 - 0.2i`, the point `0.361728 - 0.261728i`, the bottom-right corner.

**The fix.** In `frame_grid`, a direction with one pixel now has both its bounds set to the centre's part before the grid is built: `left = right = real(center)` for a single column, `top = bottom = imag(center)` for a single row. `linspace(a, a, 1)` is `a`, so the one column or row is the centre's part exactly, on the CPU and through `gpuArray.linspace` alike, and for an `mp` centre too, with no branch on class. A direction with more than one pixel is built as before, so any frame with no 1 in its resolution is unchanged bit for bit. The frame height is still `width * resolution(2) / resolution(1)`. In `complex_at_pixel` the two offsets for a single column or row are now 0, so every position in that direction maps to the centre's part exactly, still the inverse of the grid. Pixel 1 of 1 is the centre pixel `(resolution + 1) / 2`, so this is also what the formula for the other frames gives in the limit, where `linspace`'s end point was not. The same probe on the working tree gave `x = -0.5`, `y = 0.25` and `0.3 - 0.2i` for the three frames, and `complex_at_pixel([1 1], …)` the same points; `generate_frame` on the `[1 5]` frame now computes the column through `-0.5`, where the middle pixel is interior (NaN) rather than the depth 1 it had at `1 + 0.25i`.

**Tests.** `test_frame_grid` has a new parameter, `thin_frame`, with four frames, one column, one row, one pixel and a deep column of width 1e-6, and two new tests: `thin_frame_is_centred` checks that the single column or row is exactly `real(center)` or `imag(center)`, and that a direction with more than one pixel still runs from edge to edge; `thin_gpu_matches_cpu` checks that the GPU grid of each is the CPU's. `test_pixel_coordinates/thin_frame_maps_to_its_grid` keeps its checks against `frame_grid` and now also checks that the thin direction maps to the centre's part exactly. On a HEAD copy with the new test files, the four `thin_frame_is_centred` cases and both `thin_frame_maps_to_its_grid` cases fail, and the four `thin_gpu_matches_cpu` cases pass, since `gpuArray.linspace` took the same end point. Both test classes' headers say what is tested.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I` over every tracked file outside this plan for `frame_grid` and `linspace` finds `generate_frame`'s two calls, CPU and GPU, the tests, and the golden harness's `meshgrid(linspace(...))` over a 30-by-25 kernel grid, which does not use `frame_grid`. For `complex_at_pixel` it finds `explore_click`, `explore_mouse_move`, the harness's `pixel_checksum` on a 60-by-40 frame, and the tests. `multiprecision_digits` takes a one-pixel direction's whole extent as its spacing and an upper bound on `abs(c)` that does not depend on where the column sits, so it needs no change. The README does not describe the grid. No ancestral or excluded directory remains (O1.1).

**Headers.** `frame_grid` says that a single column or row lies at the frame centre and why `linspace` alone would not put it there; `complex_at_pixel` says it maps there exactly. Every touched line is 100 characters or fewer, with LF line endings, but for one line of `test_pixel_coordinates`'s header, 107 characters at this item's commit, found in B3.10 and reflowed in a comment-only commit, `d29ac62`.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 37
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 181
         Passed: 181
         Failed: 0
     Incomplete: 0
       Duration: 208.712 seconds testing time.
```

That is B3.11's 173 and the eight new test cases. `checkcode`: 0 messages over all 41 `.m` files in the root, `tests/` and `tools/`. No harness frame has a 1 in its resolution, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`.

**Plan items.** B3.7 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.8 — movie frames coloured from their own scale</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: GO!'s `go_button_callback` passes `state.cmap`, the colormap `show_frame` installed for the frame on screen, to the local `movie_frame_renderer`, whose handle colours every movie frame with `depth_to_rgb(frame, cmap)`. Explore mode colours a frame with `escape_colormap(state.cmap_name, colour_scale(frame))` and sets the axes' CLim to `colour_scale`'s limits, so that each distinct escape depth has a row of its own and the screen and `depth_to_rgb` pick the same row for every pixel (B2.25). A movie frame whose colour scale has another length than the view's was therefore coloured differently from the way explore mode would draw it, with neighbouring depths merged where the view's map is shorter. The item still held at HEAD (`38ca6d4`).

**Reproduced.** A scratch probe outside the repo launched `mandelbrot_gui` at 60 by 40, width 3, centre `-0.5`, colormap Jet, set the movie centre to `-0.75 + 0.1i` with a zoom of 2 decades over 0.1 s, three frames, and pressed GO!, with a stand-in `movie_profile` on the path returning `'Uncompressed AVI'` so that the file is lossless. It then decoded each frame and compared it with that frame drawn by `show_frame` in a hidden figure and read back with `getframe`, one sample per pixel, as `test_colour_scale/screen_matches_movie_frame` does. On a `git archive` copy of HEAD, verbatim:

```
log 0 frame 1: rows view  49, frame  50; pixels differing from show_frame: 1757 of 2400
log 0 frame 2: rows view  49, frame  50; pixels differing from show_frame: 184 of 2400
log 0 frame 3: rows view  49, frame  50; pixels differing from show_frame: 1270 of 2400
log 1 frame 1: rows view 190, frame 160; pixels differing from show_frame: 1781 of 2400
log 1 frame 2: rows view 190, frame  94; pixels differing from show_frame: 155 of 2400
log 1 frame 3: rows view 190, frame  80; pixels differing from show_frame: 1378 of 2400
24.1.0.2537033 (R2024a)
```

Even one row more or less, 49 against 50 without log colour, shifts most of a frame's colours, since `depth_to_rgb` stretches the escapes over the whole map and rounds each to the nearest row.

**The fix.** `movie_frame_renderer` now takes `cmap_name`, a char, in place of `cmap`, and builds two anonymous functions: `colour = @(frame) depth_to_rgb(frame, escape_colormap(cmap_name, colour_scale(frame)))`, the per-frame form the deleted `mandelbrot.m` used since B2.8, and `render_frame = @(k) colour(generate_frame(...))`. The handle that goes to `write_movie`'s `parfor` loops therefore still holds only plain values, the widths, centre, resolution, settings and the colormap's name, and no `explorer_state` or graphics handle (B2.29, O2.2). GO! passes `state.cmap_name`. `show_frame` and the movie now share the colouring rule but not code: `show_frame` colours through the axes' colormap and CLim, the movie through `depth_to_rgb`, and B2.25's limits make the two agree. `state.cmap` is still written by `show_frame` as the colormap installed, and is now read only by the tests.

**Evidence, with the fix.** The same probe on the working tree, verbatim:

```
log 0 frame 1: rows view  49, frame  50; pixels differing from show_frame: 0 of 2400
log 0 frame 2: rows view  49, frame  50; pixels differing from show_frame: 0 of 2400
log 0 frame 3: rows view  49, frame  50; pixels differing from show_frame: 0 of 2400
log 1 frame 1: rows view 190, frame 160; pixels differing from show_frame: 0 of 2400
log 1 frame 2: rows view 190, frame  94; pixels differing from show_frame: 0 of 2400
log 1 frame 3: rows view 190, frame  80; pixels differing from show_frame: 0 of 2400
24.1.0.2537033 (R2024a)
```

Both runs went through the real `write_movie` and a 10-worker pool, so the new handle was sent to the workers. The probe wrote into a scratch folder outside the repo, deleted each movie after reading it, and closed the pool; `git status --ignored` showed no new file.

**Tests.** A new test, `test_mandelbrot_gui/go_colours_each_frame_as_explore_would`, launches with the probe's settings, once without and once with log colour, puts a temporary `write_movie` first on the path that records what GO! hands it and writes nothing, and presses GO!. For each of the three frames it checks that `im2frame(render_frame(k))` is exactly the frame `show_frame` draws for it, read back from the screen by a new helper, `shown_frame`; that some frame's colour scale differs from the view's, so the test can tell the two colourings apart; and, by a second new helper, `verify_plain_values`, that every value the handle holds, and every value held by a function handle among them, is a number, a logical or a char. On a HEAD copy with the new test file it fails, all six frames differing from the screen; the plain-values check passes there too, since HEAD's handle held a plain colormap. `go_leaves_the_view_alone` compared the written movie's first frame with frames coloured by the view's map; it now colours them from their own scale, as GO! does, and passes on both HEAD and the fix, since it compares mean differences. The class header says what the new test does.

**Call sites, and why the list is exhaustive.** `movie_frame_renderer` is a local function of `mandelbrot_gui.m`: `git grep -n -I` over every tracked file outside this plan finds its one call, in GO!, and its definition. For `state.cmap` and `.cmap` it finds `show_frame`'s write, the launch's initial value, and the tests' reads; nothing else read it but GO!. The README does not describe the movie's colours. No ancestral or excluded directory remains (O1.1).

**Headers.** `movie_frame_renderer` says how a frame is coloured and why only plain values are held; `mandelbrot_gui`'s description of GO! and of the colormap menu says that each movie frame is coloured from its own scale, and its list of state properties no longer says GO! reads `cmap`, but reads `cmap_name`. Every touched line is 100 characters or fewer, with LF line endings.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 37
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 182
         Passed: 182
         Failed: 0
     Incomplete: 0
       Duration: 212.342 seconds testing time.
```

That is B3.7's 181 and the new test. `checkcode`: 0 messages over all 41 `.m` files in the root, `tests/` and `tools/`. The harness does not use the GUI or the movie, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. `git status --ignored` afterwards listed the two edited files and `movie.mp4`, the ignored file that was in the root before this item began; no movie was written in the repo.

**Plan items.** B3.8 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.9 — multiprecision digits</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: `generate_frame`'s precision block set `mp.Digits(34)` when `log10(width) > -33` and `mp.Digits(ceil(abs(log10(width))) + 3)` below, from the width alone. It was the only place `mp.Digits` was set: `git grep -n -I` for `Digits` over every tracked file outside this plan found nothing else. `complex_at_pixel` converts its centre to `mp` without setting it, so the readout and the clicked centre were computed at whatever precision the last `generate_frame` call had left, usually the frame on screen's, but not by construction. The item still held at HEAD (`17adb32`).

**How short it was, measured.** Advanpix is not installed, so I counted with exact decimal arithmetic instead, in `java.math.BigDecimal` from MATLAB. A scratch probe took the GUI's 1100-by-600 frame at the seahorse-valley centre `-0.743643887037151 + 0.131825904205330i`, built every column's real part and every row's imaginary part exactly, and counted how many stay distinct when rounded two ways: to D significant digits, which is how the centres are held, and to an absolute grid of 10^(1 - D), the rounding unit of a D-digit number at the size of 4, which is the size `z^2 + c` is rounded at before a pixel escapes, since `abs(z)` is then up to 2. D was the old rule's and the new one's. Verbatim, R2024a:

```
width    old  new | distinct columns (of 1100), rows (of 600): rounded to D significant digits / to the rounding unit at the size of 4, 10^(1-D)
1e-12     34   34 | old 1100 600 / 1100 600 | new 1100 600 / 1100 600
1e-27     34   34 | old 1100 600 / 1100 600 | new 1100 600 / 1100 600
3e-28     34   35 | old 1100 600 / 1100 600 | new 1100 600 / 1100 600
1e-28     34   35 | old 1100 600 / 1100 600 | new 1100 600 / 1100 600
1e-29     34   36 | old 1100 600 / 1100 600 | new 1100 600 / 1100 600
1e-30     34   37 | old 1100 600 / 1001 547 | new 1100 600 / 1100 600
1e-31     34   38 | old 1001 547 /  101  55 | new 1100 600 / 1100 600
1e-32     34   39 | old  101  55 /   11   7 | new 1100 600 / 1100 600
1e-33     36   40 | old 1001 547 /  101  55 | new 1100 600 / 1100 600
1e-35     38   42 | old 1001 547 /  101  55 | new 1100 600 / 1100 600
1e-40     43   47 | old 1001 547 /  101  55 | new 1100 600 / 1100 600
1e-60     63   67 | old 1001 547 /  101  55 | new 1100 600 / 1100 600
24.1.0.2537033 (R2024a)
```

With the old rule the arithmetic's rounding unit is coarser than the pixel spacing from 1e-30 down: at 1e-31 only 101 of the 1100 columns are distinct at that unit, so groups of about 11 neighbouring pixels are computed as the same point and the image pixelates, as the item said; at 1e-32, the worst case, just above the old rule's switch at 1e-33, even the pixel centres themselves collapse to 101 of 1100. Below 1e-33 the old rule is the same distance short at every depth, its last significant digit about 1.1 pixels wide on the centres and its rounding unit at the size of 4 about 11 pixels, because its `+ 3` only matches the 1099 columns and leaves no margin. With the new rule every column and row stays distinct at both roundings, at every width tried. This counts only where the pixel centres land, not the iteration; the iteration is the reason for the margin, below.

**The rule.** A new function, `multiprecision_digits(center, width, resolution)`, is the one rule, and both places that compute in `mp` set `mp.Digits` from it:

`digits = max(34, ceil(log10(scale / spacing)) + 3)`

`spacing` is the smaller of the two pixel spacings `frame_grid` lays out, `width / (resolution(1) - 1)` across and `height / (resolution(2) - 1)` down, a one-pixel direction taking its whole extent, as `explore_mouse_move`'s readout does. `scale` is the size the arithmetic rounds at: the largest `abs(c)` in the frame, `abs(center)` plus half the frame's diagonal, but at least 4, as above; so a centre far from the origin gets more digits, and one near it no fewer than at the size of 4. `log10(scale / spacing)` digits put one rounding unit at the pixel spacing, and the 3 guard digits put it at a thousandth of a pixel. Three is enough because a rounding error in one step of `z^2 + c` behaves, to first order, like moving `c` by about one rounding unit, and the iteration then stretches that by the same derivative that stretches the distance between neighbouring pixels, so an error a thousandth of a pixel wide stays a thousandth of the gap between neighbours. 34 stays the floor, the old rule's value above 1e-33 and Advanpix's quadruple-precision setting, its fastest. At 1100 columns the new rule first passes 34 below a width of about 4.4e-28, and gives 4 more digits than the old rule below 1e-33. The item suggested `ceil(-log10(width / (resolution(1) - 1)))` plus guard digits; taking the magnitude in as well, as the user asked, differs from that only by the constant `log10(4)`, about 0.6 of a digit, for a centre within 4 of the origin, where every Mandelbrot frame worth drawing is, and stays right for any other.

**Where it is set.** `generate_frame` calls `mp.Digits(multiprecision_digits(center, width, resolution))` in place of the old two-branch rule, before converting. `complex_at_pixel` now does the same before converting its centre, from the frame it is given, so the readout and a clicked centre carry exactly the digits that frame is computed with, whatever frame was computed last. That makes `complex_at_pixel` write one global, Advanpix's precision, below 1e-11; its header now says so. In explore mode the frame passed is the frame on screen, which `generate_frame` has just set the same value for, so on that path nothing changes but the guarantee. `explore_click` then calls `generate_frame` at the new width, which raises the precision for the deeper frame. `format_coordinate`'s `mp` branch asks `num2str` for `floor(-log10(spacing)) + 1` decimals, never more significant digits than the rule gives, so the readout does not show digits the value does not carry.

**Tests.** A new class, `tests/test_multiprecision_digits.m`. `values_at_the_gui_frame` checks the rule at 1100 by 600 from 1e-3 to 1e-60: 34 down to 1e-27, then 35, 35, 38, 40, 47 and 67. `rounding_unit_is_a_thousandth_of_a_pixel` checks, over 5 centres from 0 to `10 + 10i`, 6 resolutions from 1 by 5 to 3840 by 2160 and 15 widths from 1e-12 to 1e-110, that the result is an integer of 34 or more, that `scale * 10^-digits` is at most a thousandth of the spacing, and, above the floor, more than a ten-thousandth, so no more digits than that (compared in logs, since `10^-digits` underflows for the deepest). `takes_mp_center_and_width` passes stand-in `mp` values. For the last two, the tests' stand-in `mp` now remembers the precision last set: its static `Digits` stores its argument and returns it, as `mp.Digits()` returns Advanpix's. `generate_frame_sets_digits` and `complex_at_pixel_sets_digits` set another precision, call each function on a 12-by-8 frame at 1e-31 and at 1e-40, and check that `mp.Digits()` is then the rule's value, 36 and 45, and that above 1e-11 it is left alone. On a HEAD copy with the new test files and helper, those two fail, verbatim: `generate_frame` left 34 and 43, expected 36 and 45, and `complex_at_pixel` left 80, the precision set before, expected 36 and 45. `mandelbrot_test_case`'s header says what the stand-in's `Digits` does and its See also names the new class.

**Call sites, and why the list is exhaustive.** No signature changed. `git grep -n -I` over every tracked file outside this plan for `Digits`, `log10(width)` and `multiprecision_digits` finds the two `mp.Digits` calls, both through the new helper, the stand-in's `Digits` in the tests, and `use_multiprecision`'s threshold test, which is about whether to use `mp`, not how many digits. `multiprecision_digits` collided with nothing: `which('multiprecision_digits', '-all')` was empty before the file was added. The README does not mention Advanpix or precision. No ancestral or excluded directory remains (O1.1).

**Headers.** `multiprecision_digits.m` has the exemplar's shape and gives the formula, the reason for each part, and where the old rule fell short. `generate_frame` says that below 1e-11 `mp.Digits` comes from it, and `complex_at_pixel` that it sets the same value from the frame it is given, and both name it in See also; `use_multiprecision` says which function decides the digits. Every touched line is 100 characters or fewer, with LF line endings.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 37
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 168
         Passed: 168
         Failed: 0
     Incomplete: 0
       Duration: 206.6091 seconds testing time.
```

That is B3.4's 163 and the five new tests. `checkcode`: 0 messages over all 41 `.m` files in the root, `tests/` and `tools/`; a first run gave 4 in the new test class, a loop variable named `center` like the class's property, renamed `frame_center`. Every harness frame is wider than 1e-11 and Advanpix is not installed, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`.

**Plan items.** B3.9 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. A Q2 row records the rule and its alternatives, added in a plan-only commit after this one.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.10 — the window's own monitor</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: `mandelbrot_gui`'s local `screen_work_area()` took Java's `getMaximumWindowBounds()`, the primary screen less its taskbar, and cut it to `groot`'s `ScreenSize`, also the primary screen; `fit_figure_to_frame`, which every resolution entry calls, and `launch_fits_screen` both fitted the window to that. A window on another monitor was therefore sized for the primary and moved onto it. The item still held at HEAD (`d29ac62`). This machine has one monitor, 1920 by 1080 at 96 dpi: `MonitorPositions` is `[1 1 1920 1080]`, Java sees one device, `\Display0`, with bounds `0 0 1920 1080` and insets of 48 pixels at the bottom, and the maximum window bounds are `0 0 1920 1032`. So the second monitor was played by a stand-in, as the task asked.

**The fix.** Two new functions replace the local one. `screen_monitors()` returns `groot`'s `MonitorPositions` and, for each monitor, its work area: each Java screen device's bounds less its insets (`java.awt.Toolkit`'s `getScreenInsets`), converted to the root's coordinates, from the primary's bottom-left corner, y up, 1-based, where Java's run from its top-left corner, y down, 0-based. A device is matched to the monitor its converted bounds overlap most, and its work area is cut to that monitor, as the old area was cut to `ScreenSize`. `screen_work_area(window)` returns the work area of the monitor that holds `window`, the one it overlaps most, as Windows itself chooses, the first of equals; the nearest to its centre if it overlaps none; the primary if `window` is empty. Monitors and work areas can be passed in, for the tests. `fit_figure_to_frame` and `launch_fits_screen` now pass the figure's outer position in pixels, which each already measured. Everything else in the fitting, the borders, the top-left corner kept, the scaling with its warning, is as before. `screen_monitors` is a function of its own so that a test can stand in for the monitors by putting one first on the path, as the GUI tests already do for `uiputfile` and `canUseGPU`.

**Two defaults, recorded as a Q2 row.** First, a monitor that no Java device matches, or every monitor where Java cannot be asked, gets its whole rectangle less a taskbar allowance of 48 pixels along its bottom, the height of the Windows 11 taskbar at 100%, as the task suggested. Before, the fallback was the whole of `ScreenSize`, taskbar included; it is not reached on this machine, where every monitor matches. Second, the scale: Java's units are converted by the ratio of the primary monitor's width in `MonitorPositions` to its width in Java, 1 here. At a display scale above 100% this keeps the work area right if Java and MATLAB disagree by one uniform scale, the case the item worried about, where the old cut to `ScreenSize` would have let a full-height window sit behind the taskbar; but monitors at different scales would need one ratio each, and none of this could be checked here, at 96 dpi on one monitor. The item's high-DPI caveat stands, narrowed to that: untested, and assuming one scale for every monitor.

**Single-monitor behaviour unchanged, on the real screen.** `screen_monitors` gives `[1 1 1920 1080]` and the work area `[1 49 1920 1032]`, the area the old rule gave. A scratch probe outside the repo launched the GUI and chose every resolution entry, once from the launch position and once, smallest entry first, with the window first moved to the screen's bottom-right, and printed the figure's pixel position, outer position and any warning after each. On a `git archive` copy of HEAD and on the working tree the output was byte-identical (`diff` empty); HEAD's, verbatim:

```
launch: launch position [411 200 1100 656]
  1920x1080 position [247 57 1666 993]        outer [239 49 1682 1032]       mandelbrot_gui:frame_exceeds_screen
  1280x720  position [247 274 1280 776]       outer [239 266 1296 815]       
  1100x600  position [247 394 1100 656]       outer [239 386 1116 695]       
  858x480   position [247 514 1097 536]       outer [239 506 1113 575]       
  480x360   position [247 634 1097 416]       outer [239 626 1113 455]       
  352x240   position [247 754 1097 296]       outer [239 746 1113 335]       
corner: launch position [411 201 1100 656]
  352x240   position [816 380 1097 296]       outer [808 372 1113 335]       
  480x360   position [816 260 1097 416]       outer [808 252 1113 455]       
  858x480   position [816 140 1097 536]       outer [808 132 1113 575]       
  1100x600  position [813 57 1100 656]        outer [805 49 1116 695]        
  1280x720  position [633 57 1280 776]        outer [625 49 1296 815]        
  1920x1080 position [247 57 1666 993]        outer [239 49 1682 1032]       mandelbrot_gui:frame_exceeds_screen
24.1.0.2537033 (R2024a)
```

**Tests.** A new class, `tests/test_screen_work_area.m`, six tests. Four give `screen_work_area` three stand-in monitors, a 1920-by-1080 primary with a 48-pixel taskbar, a 1280-by-1024 monitor to its right and a 1024-by-768 one to its left and above: windows on each monitor, across two of them mostly on either, off every monitor (taking the nearest), half on each of two (taking the first), and no window (the primary). `real_monitors_have_work_areas_inside_them` checks `screen_monitors` on the real screen: one row per `MonitorPositions` row, each work area inside its monitor. `single_screen_as_before`, with one monitor, checks that windows on, across and off the screen all get exactly the work area of the old rule, kept in the test as `primary_work_area`. In `test_mandelbrot_gui`, `resolution_menu_fits_the_window_to_its_monitor` puts a temporary `screen_monitors` first on the path that gives the real primary, with a 48-pixel taskbar, and a 1280-by-640 monitor to its right, wider than the 1097-pixel control row; it moves the window onto that monitor and chooses 858x480, which must fit with no warning, inside that monitor, its top-left corner kept, and then 1100x600, which must warn and be shown scaled down, still inside that monitor, though the primary could hold it. A first version used a 1024-pixel-wide monitor, which no layout of the window fits, since the control row alone is 1097 pixels; it failed on the fix for that reason, and I widened the monitor. On a HEAD copy with the new GUI test it fails: the window is moved to the primary, its outer left edge at 808 and then 805, and 1100x600 gives no warning. The unit class cannot run on HEAD, which has no `screen_work_area` file. `test_mandelbrot_gui`'s header says what the new test does.

**Call sites, and why the list is exhaustive.** `git grep -n -I` over every tracked file outside this plan for `screen_work_area`, `MonitorPositions`, `ScreenSize` and `getMaximumWindowBounds` finds the two calls in `mandelbrot_gui` and its comments, the local function now deleted, and `test_mandelbrot_gui`'s `launch_resolution_bigger_than_the_screen_is_fitted`, which sizes its launch from `ScreenSize`, still right on one monitor. `which('screen_monitors', '-all')` and `which('screen_work_area', '-all')` were empty before the files were added. The README does not describe the window's placement. No ancestral or excluded directory remains (O1.1).

**Headers.** Both new files have the exemplar's shape and say what they choose and why, with the defaults and the caveat; `mandelbrot_gui`'s description of the resolution menu and the comments over `fit_figure_to_frame` and `launch_fits_screen` say the window is fitted to the monitor that holds it, and its See also names `SCREEN_WORK_AREA`. Every touched line is 100 characters or fewer, with LF line endings. Checking that, I found one line of `test_pixel_coordinates`'s header left at 107 characters by B3.7's commit, though B3.7's entry says otherwise; it is reflowed in a comment-only commit of its own, `d29ac62`, and B3.7's entry now says so.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 40
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 189
         Passed: 189
         Failed: 0
     Incomplete: 0
       Duration: 216.5616 seconds testing time.
```

That is B3.8's 182 and the seven new tests, and 40 files analysed, the three new ones among them. A first run gave 12 Code Analyzer warnings, all in the new test class, local variables named `monitors` and `work_areas` like its constant properties; renamed `screens` and `areas`. `checkcode`: then 0 messages over all 44 `.m` files in the root, `tests/` and `tools/`. The harness does not use the GUI, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`. `git status --ignored` listed only this item's files and the pre-existing `movie.mp4`.

**Plan items.** B3.10 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. A Q2 row records the monitor rule and the two defaults.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">B3.11 — deep readouts and their boxes</h5></summary>

<div style="margin-left:1.5em">

**What was wrong.** I re-located it by name: `explore_mouse_move`'s local `show_readout` writes `format_coordinate(value, spacing)` into each centre box, 145 pixels wide since B2.26, and nothing checks that the text fits. The item still held at HEAD (`f524b3f`). Measured in R2024a, with boxes of the GUI's size in its default font (MS Sans Serif, 8 points): 23 characters such as `-0.00012345678901234567` take 137 pixels, a `'%.17g'` text with a three-digit exponent, `-1.2345678901234568e-100`, 141, and `0.0000000000000000000012346`, 27 characters, 163. In double, `format_coordinate` never shows more than 17 significant digits, so a coordinate of size about 0.1 or more always fits; what overflows is a part within about 1e-5 of zero, whose fixed-point text gains a leading zero for each tenfold zoom. In `mp` the text follows the spacing alone, with no cap.

**Reproduced, in double.** A scratch probe built the explore state as `test_explore_mouse_move` does, at 60 by 40 with boxes at the GUI's positions and size, drew the first frame through `show_frame`, and moved the pointer through the installed `WindowButtonMotionFcn`, at the centre `3e-21 + 1i`, whose real part is near zero, at widths 1e-18, 1e-20 and 1e-25, and at the seahorse-valley centre at 1e-25. On a `git archive` copy of HEAD, verbatim, one line per box, the first pointer position:

```
width 1e-18  re   class double box "-0.00000000000000000026" extent 137 of 145, tooltip ""
width 1e-20  re   class double box "0.0000000000000000000004" extent 145 of 145, tooltip ""
width 1e-25  re   class double box "0.000000000000000000002999974" extent 175 of 145, tooltip ""
width 1e-25  im   class double box "1.0000000000000000" extent 109 of 145, tooltip ""
width 1e-25  re   class double box "-0.7436438870371510" extent 113 of 145, tooltip ""
width 1e-25  im   class double box "0.13182590420533000" extent 115 of 145, tooltip ""
```

At 1e-25 the real part needs 175 pixels of a 145-pixel box, and only its leading zeros would show. The imaginary part near 1, and both parts at the seahorse centre, are capped at 17 significant digits and fit.

**Reproduced, in `mp`, with a stand-in.** The tests' stand-in `mp` is a subclass of `double`, and two things kept it from reaching `format_coordinate`'s `mp` branch. `real` and `imag` of a subclass of `double` return `double`, where Advanpix's return `mp`; and `format_coordinate` chose its branch with `isa(value, 'double')`, which is true for the stand-in. So on HEAD the stand-in readout at 1e-30 shows the `double` text, `-0.7436438870371510`, 113 pixels. What HEAD writes for a real Advanpix value is its `mp` branch, `num2str(value, significant)` with `significant` from the spacing; on that 60-by-40 frame at 1e-30 the spacing is 1.7e-32, 32 decimals, and the stand-in's `num2str` gives `-0.74364388703715100792379644190078`, 35 characters, measured at 209 pixels in a 145-pixel box. At the GUI's 1100 columns, 34 decimals, it would be 2 characters longer.

**The decision.** I kept B2.11's rule, fixed point to the pixel, wherever it fits, and added two steps only for a text that does not. First, scientific notation with the same last digit, if that is shorter: near zero it drops the run of leading zeros and keeps every digit to the pixel, `2.999974e-21` for the case above. Second, if that does not fit either, which in practice is only the `mp` path, the box shows the longest start of the text that fits, with its last digits replaced by an ellipsis, `…`, keeping any exponent, and the box's tooltip holds the whole text, every digit to the pixel. A text that fits has no tooltip, so the readouts at launch and on return from Movie mode are as before, which `test_mandelbrot_gui` checks. I kept the start of the number, not its end: the sign and the leading digits say where the pointer is, and the start of the shown text is the start of the tooltip's. Right alignment, so that the changing last digits stay in view, was the item's other option; it would hide the sign and the magnitude, which matter more for reading a coordinate off, and leaves no way to see the rest. The offset from the view's centre in scientific notation would read well at any depth but is no longer the coordinate the box is labelled with. Fitting is measured with the box's `Extent`, not counted in characters, since a digit, a point, an `e` and the ellipsis differ in width and the font differs by platform: the cut starts from a guess in proportion to the overflow and then moves a character at a time, so a mouse move costs a few `Extent` reads only when the text overflows. A Q2 row records the choice and the alternatives.

**Movie mode needs nothing.** The Movie mode centre boxes show `format_coordinate(value)`, `'%.17g'`, at most 24 characters, sign, 17 digits, point and a three-digit exponent, which takes 141 of the box's 145 pixels in the edit style too; the item's "24 characters" case fits. With an `mp` movie centre they show `num2str(value, 17)`, the same 17 digits. They are edit boxes, so a text that did overflow would scroll as it is typed into.

**The fix.** `format_coordinate` takes an optional third input, `notation`: `'fixed'`, the default and the text as before, or `'scientific'`, which writes a `double` with `'%.*e'` and the same last digit, worked out from the value as rounded to the pixel, so that 9.9996 at a spacing of 0.01 is `1.0000e+01`, as its fixed-point text is `10.000`; a value that rounds to zero is `0`. An `mp` value is written with `num2str` in either notation, as before. It now tells the branches apart with `isa(value, 'mp')` rather than `isa(value, 'double')`, which is the same test for a `double` and for Advanpix's `mp`, and lets the stand-in, a subclass of `double`, take the `mp` branch. In `explore_mouse_move`, `show_readout` writes the fixed-point text with an empty tooltip, then, if its `Extent` is wider than the box, the scientific text if shorter, and if that still overflows, the tooltip and a new local function, `cut_to_fit`, that shows the longest start that fits. Three small local functions measure the fit.

**Evidence, with the fix.** The same probe on the working tree, verbatim, the first pointer position:

```
width 1e-18  re   class double box "-0.00000000000000000026" extent 137 of 145, tooltip ""
width 1e-20  re   class double box "0.0000000000000000000004" extent 145 of 145, tooltip ""
width 1e-25  re   class double box "2.999974e-21" extent  71 of 145, tooltip ""
width 1e-25  im   class double box "1.0000000000000000" extent 109 of 145, tooltip ""
width 1e-25  re   class double box "-0.7436438870371510" extent 113 of 145, tooltip ""
width 1e-25  im   class double box "0.13182590420533000" extent 115 of 145, tooltip ""
width 1e-30  re   class mp     box "-0.7436438870371510079…" extent 142 of 145, tooltip "-0.74364388703715100792379644190078"
width 1e-30  im   class mp     box "0.13182590420532999675…" extent 144 of 145, tooltip "0.13182590420532999675451435450668"
24.1.0.2537033 (R2024a)
```

The last two lines are the stand-in run, with `real` and `imag` overloaded as below; MATLAB's console dropped the ellipsis from the printed text, so I put it back in these two lines, and a separate check read the box's last character as code 8230, the box measured at 142 pixels with it. The second pointer position gave the same picture: `3.000025e-21` at 1e-25, and the same cut texts in `mp`. In double nothing changed down to 1e-20, where the fixed-point text still fits, at 145 of 145 pixels; below it, the part near zero switches to scientific notation and fits with room to spare, and no tooltip is needed, since every digit is shown.

**In the GUI itself.** A second probe launched `mandelbrot_gui` at 300 by 200, centre `3e-21 + 1i`, at widths 1e-18 and 1e-25, with a search cap of 3000, put the axes' `CurrentPoint` on two pixels through the figure's `CurrentPoint`, in pixels, and ran the window's `WindowButtonMotionFcn`. Verbatim, HEAD's copy and then the working tree, at the first pixel; each `location` line is the pointer's point, the two `box` lines below it the real and imaginary readouts:

```
--- HEAD
width 1e-18  pixel [60 50], location -2.9967558528428094e-19+1i
width 1e-18  box "-0.000000000000000000300" extent 143 of 145, tooltip ""
width 1e-18  box "1.0000000000000000" extent 109 of 145, tooltip ""
width 1e-25  pixel [60 50], location 2.9999697324414715e-21+1i
width 1e-25  box "0.0000000000000000000029999697" extent 181 of 145, tooltip ""
width 1e-25  box "1.0000000000000000" extent 109 of 145, tooltip ""
--- fix
width 1e-18  pixel [60 50], location -2.9967558528428094e-19+1i
width 1e-18  box "-0.000000000000000000300" extent 143 of 145, tooltip ""
width 1e-18  box "1.0000000000000000" extent 109 of 145, tooltip ""
width 1e-25  pixel [60 50], location 2.9999697324414715e-21+1i
width 1e-25  box "2.9999697e-21" extent  77 of 145, tooltip ""
width 1e-25  box "1.0000000000000000" extent 109 of 145, tooltip ""
24.1.0.2537033 (R2024a)
```

At the second pixel, `[241 150]`, HEAD showed `0.0000000000000000000030000303`, 181 pixels, and the fix `3.0000303e-21`, 77; at 1e-18 both showed `0.000000000000000000306`. A first run of this probe set the `CurrentPoint` in the figure's normalized units, which the GUI leaves it in, and so read points far outside the frame; I discarded it.

**Tests.** `test_format_coordinate` has three new tests. `scientific_keeps_the_last_digit` checks seven cases, among them `1.2345678e-21` at a spacing of 1e-24, `1.2346e-21`, its negative, `-0.84001875175259` at 1e-3, `-8.400e-01`, the carry case, `9.9996` at 0.01, `1.0000e+01`, and a value that rounds to zero, `0`; and that without a spacing the notation is ignored. `scientific_neighbouring_pixels_differ` checks, near 3e-21 at three spacings down to 1e-35, that 21 neighbouring pixels give 21 different texts, each within half a pixel, and shorter than the fixed-point text. `mp_follows_the_spacing`, with the stand-in, checks that the `mp` branch gives `num2str(value, 32)` at a spacing of 1.7e-32, more than 30 characters, in either notation, and `num2str(value, 17)` without a spacing. `test_explore_mouse_move`'s live boxes are now the GUI's, 145 by 20 at its two positions, where they were MATLAB's default 60 pixels wide; the readout is now fitted to its box, and in a 60-pixel box the existing deep case, 14 characters at 1e-9, would have been cut. Its two new tests: `deep_readout_fits_its_box` at `3e-21 + 1i`, at 1e-25 the real part in scientific notation and at 1e-19 in fixed point, both fitting, with no tooltip; and `deep_mp_readout_is_cut_to_fit`, with the stand-in at 1e-30, checks for both parts at two pointer positions that the box fits, that its tooltip is the full text, that it ends in the ellipsis, that what precedes it is a start of the full text of more than 15 characters, and that one more character would not fit, measured on a scratch box of the same size. The tests' stand-in `mp` now overloads `real` and `imag` to return `mp`, as Advanpix does; the B3.1, B3.4 and B3.9 tests that use it still pass. On a HEAD copy with the new test files, all five new tests fail, and the existing ones pass, the 145-pixel boxes included. The headers of both test classes and of `mandelbrot_test_case` say what the new tests and the stand-in do.

**Call sites, and why the list is exhaustive.** `format_coordinate` gained an optional input, so no call site had to change. `git grep -n -I` over every tracked file outside this plan for `format_coordinate(` finds `explore_mouse_move`'s two calls, now in `show_readout`, and `mandelbrot_gui`'s four, the Movie mode boxes, `read_center_part`'s reset and its warning, all with one argument, plus the tests. For `show_x_center`, `show_y_center` and `TooltipString` it finds the boxes' creation and `set_movie_controls` in `mandelbrot_gui`, which sets the movie tooltips and clears them on the way back to Explore before the redraw writes the readouts again, and `explorer_state`'s properties; nothing else writes the boxes' tooltips. The README does not describe the readout. No ancestral or excluded directory remains (O1.1).

**Headers.** `format_coordinate` describes the new input, its rule and its zero, and how the `mp` branch is chosen and tested. `explore_mouse_move` says how a readout that does not fit is shown, and that the boxes' `String` and `TooltipString` are set; `show_readout` and `cut_to_fit` have headers of their own. `mandelbrot_gui`'s comment at the boxes says what any `'%.17g'` text takes and that a deeper readout is cut to fit, and its description of Explore mode says the same. Every touched line is 100 characters or fewer, with LF line endings.

**Checks**, MATLAB R2024a (24.1.0.2537033). `buildtool`, exit status 0, verbatim:

```
Analysis Summary:
    Total Files: 37
         Errors: 0 (Threshold: 0)
       Warnings: 0 (Threshold: Inf)

Test Summary:
    Total Tests: 173
         Passed: 173
         Failed: 0
     Incomplete: 0
       Duration: 206.8568 seconds testing time.
```

That is B3.9's 168 and the five new tests. `checkcode`: 0 messages over all 41 `.m` files in the root, `tests/` and `tools/`. The harness does not use the readout or `format_coordinate`, so replay was expected to pass unchanged, and did, verbatim: `golden_harness replay: all 12 entries identical`.

**Plan items.** B3.11 ticked. The 0.4 heading stays ☑️, since no 🔴 item is open. A Q2 row records the choice.

**New findings.** None: no bug, organizational item or optimization was found.

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.5 · Stage 5 · Speed</h3></summary>

<div style="margin-left:1.5em">

One entry per section 0.5 item, filled in as it's measured: the re-triage verdict, the **before** timing with input size and repeat count, the golden-output result, and the **after** timing on the same input and repeats. **A measured null result is a completed item.**

| item | re-triage | before | after | output check | kept? |
|---|---|---|---|---|---|
| S3.1 | stands: deletion was 30–40% of an ordinary CPU frame | CPU 1100×600, median of 5: 0.170 / 0.451 / 0.750 s (width 5 / 1e-3 / 1e-9); interior 21.2 s (of 3) | 0.096 / 0.276 / 0.513 s; interior 21.4 s | Proven: 136 + 42 full arrays `isequaln` HEAD, CPU = GPU 68 of 68, golden replay identical | yes |
| S3.3 | stands: `min(..., 'omitnan')` is the same whole-frame scan | after S3.1: 0.096 / 0.276 / 0.513 s; interior 21.4 s | 0.077 / 0.236 / 0.478 s; interior 20.7 s | Proven: 136 + 42 arrays `isequaln` HEAD, CPU = GPU 68 of 68, golden replay identical | yes |
| S3.4 | stands: a wholly interior GPU frame was 9 passes, each from z = 0 | GPU 1100×600, median of 9 interleaved: 0.0068 / 0.0153 / 0.0394 s (width 5 / 1e-3 / 1e-9); interior 1.386 s; cusp (first escape 9929) 1.385 s | 0.0063 / 0.0111 / 0.0192 s; interior 0.613 s; cusp 0.612 s | Proven: 136 + 42 arrays `isequaln` HEAD, CPU = GPU 68 of 68 and 1120 of 1120 over `min_depth` hints and caps, golden replay identical | yes |
| S3.5 | stands: 21 s for the interior frame, 56% of it `abs`; exact cycle detection chosen over the cardioid/bulb tests (Perturbing) | CPU 1100×600, interleaved with HEAD `af44551`: interior 21.3 s (1 run); launch / 1e-3 / 1e-9 views 0.081 / 0.241 / 0.468 s (of 11); 99%-interior frames near the cardioid and in seahorse valley 0.832 / 1.071 s (of 9) | interior 0.346 s (of 3); 0.080 / 0.238 / 0.496 s; 0.844 / 1.100 s | Proven: 136 + 42 arrays `isequaln` HEAD, CPU = GPU 68 of 68 and 1120 of 1120, golden replay identical | yes |
| S2.1 | stands, largest line of the CPU loop; Perturbing as recorded, made Proven by a guard band | 1100×600, interleaved with HEAD `cfb7c41`, median of 9, CPU: 0.085 / 0.243 / 0.505 s (width 5 / 1e-3 / 1e-9), interior 0.339 s, seahorse 1.115 s; GPU: 0.0072 / 0.0111 / 0.0204 s, interior 0.613 s, seahorse 0.054 s | CPU 0.082 / 0.177 / 0.320 s, 0.186 s, 0.608 s; GPU 0.0066 / 0.0091 / 0.0146 s, 0.320 s, 0.030 s | Proven: 136 + 42 arrays `isequaln` HEAD, CPU = GPU 68 of 68 and 1120 of 1120, 0 of 2e6 values at the circle differ from `abs`, golden replay identical | yes |
| S3.2 | stands, narrower: one `rectangle` per draw, in `show_frame`; `explore_mouse_move` only moves it | launch view 1100×600, hidden / shown figure, median of 41: `show_frame` + `drawnow` 0.0913 / 0.1498 s, of which `rectangle(...)` + `drawnow` 0.0049 / 0.0057 s | prototype keeping the rectangle, interleaved with HEAD: 0.1147 → 0.1135 s hidden (of 61); 0.1255 → 0.1145 s and 0.1155 → 0.1112 s shown (of 61, of 101) | prototype draws one rectangle, the state's, on top; nothing changed in the tree, golden replay identical | no: null result, 1–11 ms on a 0.2–0.7 s redraw |
| S3.6 | stands: the compute is no longer 8.5 s, but it was still 11–79% of a switch, and B2.28 had removed the one case that needed it | 1100×600, six views, HEAD `af97104`, median of 5 per direction: CPU 0.26–0.79 s per switch (launch 0.296 / 0.264 s, seahorse 0.791 / 0.788 s, to Movie / to Explore); GPU 0.17–0.47 s (interior 0.456 / 0.472 s) | CPU 0.16–0.25 s (launch 0.251 / 0.215 s, seahorse 0.176 / 0.160 s); GPU 0.11–0.17 s (interior 0.113 / 0.123 s) | Proven: at HEAD the recomputed frame `isequaln` `depth_map` on 120 of 120 switches; GUI tests unchanged, 189 of 189; golden replay identical | yes |

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">Profile — where the CPU frame's time goes</h5></summary>

<div style="margin-left:1.5em">

**Inputs.** Four frames at the GUI's 1100 by 600, `depth_levels` 50, log colour on, `min_depth` and `max_search_depth` left out, as `mandelbrot_gui`'s redraw calls it: the launch view (centre `-0.840018751752590 + 0.224304941677271i`, width 5), the same centre at width 1e-3 and at width 1e-9 (deep, still `double`), and the wholly interior frame `-0.1` at width 1e-3. Advanpix is not installed, so the `mp` path could only be run with the tests' stand-in. `profile` on one CPU call each, after a warm-up, at HEAD `d9c44dc`, R2024a (24.1.0.2537033), RTX 4080; the top lines of `generate_frame`, verbatim:

```
launch_w5   cpu: shallowest 0, NaN 76695 of 660000, median 0.173
  profile total 0.182 s; top lines:
   L128        50 calls    0.030 s  c(escaped) = [];
   L127        50 calls    0.029 s  z(escaped) = [];
   L122        50 calls    0.029 s  escaped = abs(z) > 2;  % logically index escaped values
   L121        50 calls    0.018 s  z = z.^2 + c;  % iterate function
   L131        50 calls    0.016 s  end
   L120        50 calls    0.015 s  (depth < min(depth_map(:), [], 'omitnan') + depth_levels)
   L126        50 calls    0.014 s  pixel_idx(escaped) = [];
   L123        50 calls    0.012 s  depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values
mid_w1e-3   cpu: shallowest 46, NaN 43786 of 660000, median 0.447
  profile total 0.461 s; top lines:
   L122        96 calls    0.125 s  escaped = abs(z) > 2;  % logically index escaped values
   L121        96 calls    0.068 s  z = z.^2 + c;  % iterate function
   L128        96 calls    0.067 s  c(escaped) = [];
   L127        96 calls    0.065 s  z(escaped) = [];
   L126        96 calls    0.046 s  pixel_idx(escaped) = [];
   L131        96 calls    0.031 s  end
   L123        96 calls    0.021 s  depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values
   L120        50 calls    0.018 s  (depth < min(depth_map(:), [], 'omitnan') + depth_levels)
deep_w1e-9  cpu: shallowest 168, NaN 73436 of 660000, median 0.795
  profile total 0.802 s; top lines:
   L122       218 calls    0.295 s  escaped = abs(z) > 2;  % logically index escaped values
   L121       218 calls    0.159 s  z = z.^2 + c;  % iterate function
   L128       218 calls    0.082 s  c(escaped) = [];
   L127       218 calls    0.080 s  z(escaped) = [];
   L126       218 calls    0.060 s  pixel_idx(escaped) = [];
   L131       218 calls    0.052 s  end
   L123       218 calls    0.035 s  depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values
   L120        50 calls    0.018 s  (depth < min(depth_map(:), [], 'omitnan') + depth_levels)
interior    cpu: shallowest NaN, NaN 660000 of 660000, times 21 s, median 21.018
  profile total 21.420 s; top lines:
   L122     10001 calls   11.962 s  escaped = abs(z) > 2;  % logically index escaped values
   L121     10001 calls    5.692 s  z = z.^2 + c;  % iterate function
   L131     10001 calls    1.944 s  end
   L123     10001 calls    1.171 s  depth_map(pixel_idx(escaped)) = depth;  % set depth of escaped values
   L126     10001 calls    0.301 s  pixel_idx(escaped) = [];
   L127     10001 calls    0.164 s  z(escaped) = [];
   L128     10001 calls    0.162 s  c(escaped) = [];
```

The profiler charges the `while` condition's two whole-frame `min` scans to its continuation line (L120) and to the loop's `end` (L131).

**Where the time goes.** The escape test `abs(z) > 2` is the largest line on every frame but the launch view: 27%, 40% and 56% of the three frames with escapes, 56% of the interior one. Deleting escaped pixels from three arrays (L126–128) is the second: 40%, 39% and 28% of the frames with escapes, under 3% of the interior one, where nothing escapes. The iteration itself is 10–27%. The two `min` scans of the `while` condition (L120 + L131) are 17%, 11% and 9% of the frames with escapes, and 9% of the interior one. The interior frame takes 21 s on the CPU, 2.5 times B2.3's 8.5 s at 600 by 400, in proportion to its 2.75 times the pixels, and 1.39 s on the GPU.

**Baseline timings**, the before of every item below: the four frames through `generate_frame`, one warm-up then the median of 5 timed calls (3 for the interior CPU frame), HEAD `d9c44dc`, verbatim:

```
time launch_w5   cpu: median   0.1698 s of 5  [0.192 0.169 0.17 0.172 0.164]
time launch_w5   gpu: median   0.0081 s of 5  [0.00807 0.00787 0.00806 0.00801 0.00846]
time mid_w1e-3   cpu: median   0.4511 s of 5  [0.459 0.441 0.457 0.451 0.45]
time mid_w1e-3   gpu: median   0.0152 s of 5  [0.108 0.107 0.0152 0.0151 0.0152]
time deep_w1e-9  cpu: median   0.7499 s of 5  [0.807 0.75 0.744 0.753 0.738]
time deep_w1e-9  gpu: median   0.0430 s of 5  [0.0434 0.0431 0.043 0.043 0.041]
time interior    cpu: median  21.1570 s of 3  [21.2 21.6 20.8]
time interior    gpu: median   1.3857 s of 5  [1.39 1.39 1.39 1.39 1.39]
```

**The output check used for every item.** A scratch script computes full arrays, not checksums, on 17 frames: the four above, the harness's three, and B1.2's and B2.3's agreement frames (`0.3 + 0.5i`, the width-1e-10 frame, the three cusp frames with first escapes at 310, 3138 and 9929, the width-1e-8 frame near `-1.7499`, the all-escaping 7-by-5 frame, the 8-by-8 interior one), plus a seahorse-valley frame and one around the period-2 bulb. Each runs at `depth_levels` 50 and 7.5, log colour off and on, on the CPU and the GPU: 136 arrays, saved from HEAD and compared by `isequaln` after each change, with every CPU array also compared with its GPU twin. A second script adds seven frames that have a pixel row exactly on the real axis (odd row counts: the cardioid, the period-2 bulb, the whole set, the tip near `-1.75`) or are mostly interior (`0.251 - 0.5i`, `-0.1011 + 0.9563i`, `-0.75 + 0.05i`), at `depth_levels` 50 and 0, CPU, GPU and CPU with `max_search_depth` 300: 42 arrays, saved from a `git archive` copy of HEAD.

**Re-triage.** S3.1, S3.3 and S3.5 stand as recorded; S3.3's `nanmin` is now `min(..., 'omitnan')`, the same scan. S3.4 stands: on the GPU, the interior frame's 1.39 s is all doubling passes. S2.1 stands, and is the largest single lever; as recorded it is not output-identical, but a guard band makes it so (see S2.1 below), so it needed no tolerance decision. S3.2 and S3.6 are UI items outside this profile and were not part of this batch.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.1 — retire escaped pixels, delete every 8 steps</h5></summary>

<div style="margin-left:1.5em">

**What it was.** Every step, the CPU loop deleted the pixels that had just escaped from `pixel_idx`, `z` and `c`, three reallocations of arrays as large as the frame, 28–40% of an ordinary frame's time (profile above).

**Variants measured**, in a scratch copy of the loop, each `isequaln` to `generate_frame` on the three ordinary frames: logical keeping (`z = z(~escaped)`) was 2.6 to 4.4 times slower than deleting; deleting only when `any(escaped)` changed nothing; retiring escaped values as NaN every step and deleting the NaNs every k steps won at every k tried, medians of 7, verbatim:

```
launch_w5   delete   median 0.177 s of 7
launch_w5   every4   median 0.103 s of 7
launch_w5   every8   median 0.101 s of 7
launch_w5   every16  median 0.114 s of 7
launch_w5   every32  median 0.152 s of 7
mid_w1e-3   delete   median 0.457 s of 7
mid_w1e-3   every4   median 0.301 s of 7
mid_w1e-3   every8   median 0.273 s of 7
mid_w1e-3   every16  median 0.265 s of 7
mid_w1e-3   every32  median 0.261 s of 7
deep_w1e-9  delete   median 0.754 s of 7
deep_w1e-9  every4   median 0.570 s of 7
deep_w1e-9  every8   median 0.520 s of 7
deep_w1e-9  every16  median 0.509 s of 7
deep_w1e-9  every32  median 0.517 s of 7
```

k = 8 is within 7% of the best on each frame.

**The change.** After recording the escapes, `z(escaped) = nan` retires them, and only when `mod(depth + 1, compact_every) == 0` are the NaNs deleted from the three arrays. `compact_every` is 8, or 1 when the frame is in `mp`, since there the per-element arithmetic, which retired pixels would keep paying for up to 7 steps, is the dear part; with Advanpix not installed that case is reasoned, not measured.

**Why it is output-identical (Proven).** A live value is never NaN: it was at most 2 in modulus before the step, so `z.^2 + c` is finite. A retired value stays NaN through `z.^2 + c`, and `abs(NaN) > 2` is false, so a retired pixel is never recorded again. Live pixels go through exactly the same elementwise arithmetic in the same order as before. The `while` condition reads only `depth_map`, which is written exactly as before.

**After**, same four frames, same repeats, verbatim:

```
== S3.1 every 8 | 24.1.0.2537033 (R2024a) | generate_frame from G:\My Drive\coding projects\mandelbrot-explorer\generate_frame.m
cpu vs gpu: 68 of 68 isequaln
vs reference (HEAD d9c44dc): 136 of 136 arrays isequaln 
time launch_w5   cpu: median   0.0957 s of 5  [0.0908 0.0909 0.0957 0.103 0.0974]
time launch_w5   gpu: median   0.0063 s of 5  [0.00593 0.00641 0.00626 0.00611 0.00642]
time mid_w1e-3   cpu: median   0.2763 s of 5  [0.276 0.272 0.284 0.263 0.277]
time mid_w1e-3   gpu: median   0.0352 s of 5  [0.0356 0.0352 0.0352 0.0354 0.0279]
time deep_w1e-9  cpu: median   0.5129 s of 5  [0.557 0.54 0.499 0.513 0.507]
time deep_w1e-9  gpu: median   0.0432 s of 5  [0.0443 0.0434 0.0432 0.0425 0.0395]
time interior    cpu: median  21.3768 s of 3  [21.8 21.4 20.9]
time interior    gpu: median   1.3858 s of 5  [1.39 1.39 1.39 1.39 1.39]
```

and the second script: `vs reference (HEAD d9c44dc): 42 of 42 arrays isequaln`. The CPU frames with escapes are 44%, 39% and 32% faster (0.170 → 0.096, 0.451 → 0.276, 0.750 → 0.513 s). The interior frame is unchanged within noise, as expected: nothing escapes there. The GPU path is untouched; its mid-frame median moved between runs with the card's clock (HEAD's own run shows 0.108 s for two of its five calls).

**Checks**, R2024a. Golden replay, verbatim: `golden_harness replay: all 12 entries identical`. `checkcode` on `generate_frame.m`: 0 messages. `buildtool`, exit status 0: `check` 40 files, 0 errors, 0 warnings; `test` 189 tests, 189 passed, 0 failed, 0 incomplete (the `mp` stand-in tests, which run this loop with `compact_every` 1, among them). Every touched line is 100 characters or fewer, LF endings.

**Call sites.** No signature changed; the edit is inside `generate_frame`'s CPU branch. `git grep -n -I generate_frame` over every tracked file finds the callers listed under B2.3 and B3.4, none of which sees anything but the returned map.

**New findings.** None.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.3 — the shallowest escape in a scalar</h5></summary>

<div style="margin-left:1.5em">

**What it was.** The CPU loop's `while` condition took `min(depth_map(:), [], 'omitnan')` twice per step over the whole frame, 660000 elements at 1100 by 600, though the loop's arithmetic only touches the pixels still live. Re-triage: the `nanmin` of the original item became this call in O2.5; same scan, item stands.

**The change.** A scalar `shallowest`, NaN until the first step with an escape, then that step index, set by `if isnan(shallowest) && any(escaped)` right after the escapes are recorded; the condition reads `(isnan(shallowest) && depth <= max_search_depth) || (depth < shallowest + depth_levels)`. The comment above the loop says why the scalar equals the minimum.

**Why it is output-identical (Proven).** Each pixel's depth is written once, at the step it escapes, and steps run in increasing `depth`, so the minimum of the recorded depths is the step of the first escape from then on, and NaN before it, exactly as `min(..., 'omitnan')` returns for an all-NaN map. The condition therefore takes the same value at every step, and the loop runs the same steps. No arithmetic changed.

**Before** is S3.1's after (same four frames, same repeats). **After**, verbatim:

```
== S3.3 scalar shallowest | 24.1.0.2537033 (R2024a) | generate_frame from G:\My Drive\coding projects\mandelbrot-explorer\generate_frame.m
cpu vs gpu: 68 of 68 isequaln
vs reference (HEAD d9c44dc): 136 of 136 arrays isequaln 
time launch_w5   cpu: median   0.0773 s of 5  [0.0797 0.106 0.074 0.0773 0.076]
time launch_w5   gpu: median   0.0056 s of 5  [0.00542 0.00563 0.00563 0.0061 0.00626]
time mid_w1e-3   cpu: median   0.2363 s of 5  [0.233 0.251 0.234 0.236 0.242]
time mid_w1e-3   gpu: median   0.0464 s of 5  [0.0467 0.0468 0.0464 0.0281 0.0281]
time deep_w1e-9  cpu: median   0.4783 s of 5  [0.535 0.501 0.472 0.475 0.478]
time deep_w1e-9  gpu: median   0.0431 s of 5  [0.0439 0.0433 0.043 0.0431 0.04]
time interior    cpu: median  20.7477 s of 3  [20.7 20.8 20.7]
time interior    gpu: median   1.3865 s of 5  [1.39 1.39 1.39 1.39 1.39]
vs reference (HEAD d9c44dc): 42 of 42 arrays isequaln 
```

The last line is the second script's. 0.096 → 0.077 s (19%), 0.276 → 0.236 s (14%), 0.513 → 0.478 s (7%); the interior frame 21.4 → 20.7 s (3%), less than the profiler's 1.9 s for the scans, which overstated them. The diff is six lines, so the gain is worth it. The GPU path is untouched.

**Checks**, R2024a. Golden replay, verbatim: `golden_harness replay: all 12 entries identical`. `checkcode` on `generate_frame.m`: 0 messages. `buildtool`, exit status 0: `check` 40 files, 0 errors, 0 warnings; `test` 189 tests, 189 passed, 0 failed, 0 incomplete. Every touched line is 100 characters or fewer, LF endings. No signature changed, so no call site is affected (same `git grep` as S3.1).

**New findings.** None.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.4 — resumable GPU passes</h5></summary>

<div style="margin-left:1.5em">

**What it was.** B1.2's GPU search for the frame's shallowest escape runs the kernel with a cap, doubles the cap while no pixel has escaped, and ran every pass from `z = 0`. With `min_depth` left out, as the GUI's redraw does, the first cap is 49, so a wholly interior frame runs passes to 49, 99, 199, …, 6399 and 10000, 22751 steps per pixel against 10001 for one pass, and the width-1e-9 view (shallowest escape 168) runs to 49, 99 and 199 and then once more to 217, 568 steps against 218. Re-triage: unchanged since B1.2, and the profile shows the interior frame's GPU time is these passes, 1.39 s at 1100 by 600.

**The change.** A local kernel `escape_depth_from(x, y, z_re, z_im, depth, first, last)` in `generate_frame` runs step indices `first` through `last` from the value `z_re + i*z_im` with the same statements as `escape_depth` (`z = z * z + c`, `abs(z) > 2`), returns a pixel whose `depth` is already set unchanged, and hands back the value it stopped at. The GPU path keeps `z_re`, `z_im` and `depth_map` on the GPU between passes, and each pass, the final one included, starts at the step after the last one run, `done + 1`. `escape_depth` is not called by `generate_frame` any more; its header says so, and why. A pass from `z = 0` over steps 0 to `cap` is the first call with `z_re = z_im = 0`, `first = 0`.

**Why it is output-identical (Proven).** A pixel's sequence of values depends only on its `c` and the previous value; storing the value between passes as its two `double` parts loses nothing, since `z` is a complex `double`. So each pixel takes the same values at the same step indices as in one uninterrupted run, and is tested at the same steps; the shallowest escape, the caps and the final cut are computed exactly as before. An alternative that would also have cut the interior frame, a cheaper first cap, was not tried: it changes nothing for frames whose first escape is deep.

**Before and after.** The current and the scratch resumable GPU paths, interleaved call by call, one warm-up then the median of 9, 1100 by 600, `depth_levels` 50, log colour on, R2024a, RTX 4080, verbatim; before (generate_frame at S3.3, GPU code as at HEAD, against a scratch copy of the change):

```
launch_w5   gpu current 0.0068 s, resumable 0.0065 s (medians of 9, interleaved), isequaln 1
mid_w1e-3   gpu current 0.0153 s, resumable 0.0122 s (medians of 9, interleaved), isequaln 1
deep_w1e-9  gpu current 0.0394 s, resumable 0.0193 s (medians of 9, interleaved), isequaln 1
interior    gpu current 1.3858 s, resumable 0.6129 s (medians of 9, interleaved), isequaln 1
cusp9929    gpu current 1.3850 s, resumable 0.6120 s (medians of 9, interleaved), isequaln 1
```

and after, with the change in `generate_frame` (so both columns now run it):

```
gpu vs cpu over min_depth hints and search caps: 1120 of 1120 isequaln
launch_w5   gpu current 0.0063 s, resumable 0.0064 s (medians of 9, interleaved), isequaln 1
mid_w1e-3   gpu current 0.0111 s, resumable 0.0112 s (medians of 9, interleaved), isequaln 1
deep_w1e-9  gpu current 0.0192 s, resumable 0.0192 s (medians of 9, interleaved), isequaln 1
interior    gpu current 0.6130 s, resumable 0.6129 s (medians of 9, interleaved), isequaln 1
cusp9929    gpu current 0.6122 s, resumable 0.6121 s (medians of 9, interleaved), isequaln 1
```

`cusp9929` is B2.3's frame `0.25 + 1e-7` at width 1e-10, at 1100 by 600, first escape at step 9929. The first line is a scratch script that runs B1.2's ten `min_depth` hints (omitted, 0, the CPU minimum, minus 1, plus 37, 1000, NaN, Inf, -5, plus 0.5) and four search caps (0, 5, 100, 400) at five `depth_levels` (50, 20, 1, 0, 7.5) over the 16 check frames other than the large interior one, GPU against CPU, full arrays. The interior and cusp frames are 2.3 times faster (1.39 → 0.61 s), the width-1e-9 view 2.0 times (0.039 → 0.019 s), the width-1e-3 view 27%; the launch view, found in its first pass, is unchanged. The diff is about 25 lines, most of them the new kernel and its header; a 0.8-s shorter freeze on any GPU frame deep in the interior is worth it. The CPU path is untouched.

**Output check**, verbatim: the first script `cpu vs gpu: 68 of 68 isequaln` and `vs reference (HEAD d9c44dc): 136 of 136 arrays isequaln`, the second `vs reference (HEAD d9c44dc): 42 of 42 arrays isequaln`.

**Checks**, R2024a. Golden replay, verbatim: `golden_harness replay: all 12 entries identical` (its three GPU entries run the new passes; its `kernel_log*` entries still call `escape_depth`, unchanged). `checkcode` on `generate_frame.m` and `escape_depth.m`: 0 messages. `buildtool`, exit status 0: `check` 40 files, 0 errors, 0 warnings; `test` 189 tests, 189 passed, 0 failed, 0 incomplete (`cpu_and_gpu_agree`, `gpu_map_does_not_depend_on_min_depth` and `max_search_depth_cpu_and_gpu_agree` among them). Every touched line is 100 characters or fewer, LF endings.

**Call sites.** No signature changed. `git grep -n -I escape_depth` over every tracked file: `generate_frame.m` no longer calls it (its header and `See also` still name it), `tools/golden_harness.m` and `tests/test_escape_depth.m` call it as before; `escape_depth_from` is local to `generate_frame`.

**New findings.** 🟡 O3.11, filed in 0.3: the step loop is now written twice, in `escape_depth` and in `escape_depth_from`, and `escape_depth` has no caller outside the harness and the tests.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.5 — interior pixels retired by exact cycle detection</h5></summary>

<div style="margin-left:1.5em">

**What it was.** A CPU frame with no escape runs every pixel through all 10001 steps of the hard cap: 21 s for the interior frame at the GUI's 1100 by 600 (B2.3's 8.5 s was at 600 by 400), more than half of it the `abs` test, and S3.1 and S3.3 left it at 20.7 s, since nothing escapes there. Re-triage: stands.

**The two candidates.** The item named two. The closed-form main-cardioid and period-2-bulb tests would mark pixels interior from `c` alone; a pixel within rounding of either boundary could be marked interior while its `double` iteration escapes before the cap, so that one is Perturbing and was not built. Cycle detection on exact equality is not: if a pixel's value after step n equals its value after an earlier step s, with no escape at steps s + 1 to n (it is still live), then, each step being a fixed function of the value, the values from n on repeat those from s on, and the pixel never escapes, so its depth is NaN whatever the cap, and retiring it changes nothing in the map. `==` takes `-0` and `+0` as equal; a value whose parts differ only in the sign of a zero has the same modulus at every later step, since a signed zero only ever multiplies into or adds to a zero, so the escape tests are the same. The map, the shallowest escape and the step at which the loop stops are all unchanged; the loop also stops early once every pixel has escaped or cycled, which changes nothing, since no later step would write the map.

**The change**, in the CPU loop of `generate_frame`. While no pixel has escaped, values are saved after steps 128, 256, 512, … (Brent's method), and every 8 steps from step 136 any live value equal to its saved one is set to NaN, retiring it as S3.1 retires an escaped value but without a depth. The saved array is compacted beside the others while the checks run. Once every pixel is retired, the loop breaks. The header says so.

**Tuning, measured.** A first version checked from step 8 in every phase. It took the interior frame to 0.13 s, but cost 7–12% on every ordinary frame (interleaved A/B against HEAD, medians of 11: 0.0796 → 0.0880, 0.2378 → 0.2675, 0.4759 → 0.5108 s), half of it compacting the saved array. Two frames that are 99% interior but have a first escape, near the cardioid (`0.251 - 0.5i`, width 0.01, first escape at 278) and in seahorse valley (width 1e-6, at 413), gained nothing from it, even with `depth_levels` 500 (near the cardioid: 2.675 s before, 3.154 s after): their interior values settle too slowly to repeat exactly within a few hundred steps. Restricting the checks to the search before the first escape, where all of the interior frame's cost is, and starting them at step 64 or 128, removed the cost on frames whose first escape comes earlier; checking by pixel through a frame-sized saved array instead of compacting it was slower still. 128 was kept over 64 (interior 0.36 s against 0.20 s, width-1e-9 view +6% against +8–13%).

**Before and after**, the HEAD (`af44551`) copy and the changed `generate_frame`, renamed and called alternately in one R2024a process, `depth_levels` 50, log colour on; HEAD's interior frame run once, verbatim:

```
launch_w5   [1100 600] first escape 0, NaN  11.6%: cpu before 0.0809 s, after 0.0803 s (medians of 11 / 11, interleaved), ratio 0.992, isequaln 1
mid_w1e-3   [1100 600] first escape 46, NaN   6.6%: cpu before 0.2405 s, after 0.2379 s (medians of 11 / 11, interleaved), ratio 0.989, isequaln 1
deep_w1e-9  [1100 600] first escape 168, NaN  11.1%: cpu before 0.4679 s, after 0.4957 s (medians of 11 / 11, interleaved), ratio 1.059, isequaln 1
interior    [1100 600] first escape NaN, NaN 100.0%: cpu before 21.2873 s, after 0.3459 s (medians of 1 / 3, interleaved), ratio 0.016, isequaln 1
near_card   [1100 600] first escape 278, NaN  99.9%: cpu before 0.8320 s, after 0.8443 s (medians of 9 / 9, interleaved), ratio 1.015, isequaln 1
cusp9929    [220 120] first escape 9929, NaN   0.0%: cpu before 1.2416 s, after 1.2467 s (medians of 3 / 3, interleaved), ratio 1.004, isequaln 1
seahorse    [1100 600] first escape 413, NaN  99.0%: cpu before 1.0712 s, after 1.0999 s (medians of 9 / 9, interleaved), ratio 1.027, isequaln 1
```

The interior frame is 62 times faster, 21.3 → 0.35 s, now quicker than the GPU's 0.61 s; a click deep in the interior in Explore mode no longer freezes the window. Frames whose first escape comes before step 128 are unchanged; later ones pay up to 6% for the checks (0.03 s on the width-1e-9 view). The 99%-interior frames with a first escape are not helped: that case stays slow, and a lower cap or the Perturbing bulb tests are the levers left for it. The diff is about 35 lines with comments; a 21-s freeze removed for a few percent on some frames is worth it.

**Output check**, on the final code, verbatim:

```
cpu vs gpu: 68 of 68 isequaln
vs reference (HEAD d9c44dc): 136 of 136 arrays isequaln 
vs reference (HEAD d9c44dc): 42 of 42 arrays isequaln 
gpu vs cpu over min_depth hints and search caps: 1120 of 1120 isequaln
```

The second script's seven frames include four with a pixel row exactly on the real axis, so the signed-zero argument above is exercised, and the 8-by-8 interior frame, which `cpu_and_gpu_agree` also runs, is retired by the new check.

**Checks**, R2024a. Golden replay, verbatim: `golden_harness replay: all 12 entries identical`. `checkcode` on `generate_frame.m`: 0 messages; the first run gave one, AGROW on deleting from the saved array, which had started empty, so it now starts as `z_saved = z` (overwritten at the first save before any compare), an assignment outside the loop that the timings above predate. `buildtool`, exit status 0: `check` 40 files, 0 errors, 0 warnings; `test` 189 tests, 189 passed, 0 failed, 0 incomplete (`frame_inside_set_returns`, `interior_pixels_stay_nan` and the `mp` stand-in tests among them). Every touched line is 100 characters or fewer, LF endings. No signature changed, so no call site is affected.

**New findings.** 🟡 S3.7, filed in 0.5: the GPU kernel has no cycle check, so the GPU is now the slower path on a wholly interior frame (0.61 s). Notes added to S3.6 (its worst case is now 0.35 s) and to Q2's hard-cap row (new timings).

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S2.1 — the escape test without the square root, made exact</h5></summary>

<div style="margin-left:1.5em">

**What it was, and why it was Perturbing.** `abs(z) > 2` takes a square root (MATLAB's `abs` of a complex value is a hypot) on every live value at every step: the largest line of the CPU loop in the profile, 27–56% of a frame. The item proposed `real(z).^2 + imag(z).^2 > 4`, which can disagree with `abs(z) > 2` for a value within rounding of the circle: the two round differently. Measured directly, on 2 million values placed within 6 ulps of `|z| = 2` (verbatim below), the unguarded test disagrees with `abs` on 0.68% of them. On real frames such a value is vanishingly rare, and the unguarded form, built in a scratch copy, gave the same map on every frame tried (80 of 80 arrays, 13956020 pixels, CPU and GPU), but that is not a proof, so as recorded the item needed a tolerance decision.

**The exact form, which needs none.** Every value with `abs(z) > 2` has `|z|^2` at least 4 less a few ulps, and so a computed `real(z)^2 + imag(z)^2` far above 3.99, whatever the rounding. So the CPU loop now finds the candidates with `find(real(z).^2 + imag(z).^2 > 3.99)` and keeps those among them with `abs(z) > 2`, the original test, taken on the candidates only; the set is exactly `abs(z) > 2`'s, in the same index order. The kernels take the same test as `real(z) * real(z) + imag(z) * imag(z) > 3.99 && abs(z) > 2`, whose short circuit skips `abs` unless the first half holds; a fused multiply-add on the GPU cannot move a value across a margin of 0.01. A retired value, NaN, fails both halves, as it failed `abs(z) > 2`. In `mp` the same holds with more digits. Applied in `generate_frame`'s CPU loop, its GPU kernel `escape_depth_from`, and `escape_depth`, so that the two kernels keep the same statements (O3.11). Using `find` and integer indexes also replaces two logical-mask passes over the live values with one; a version keeping the logical mask (`escaped(escaped) = abs(z(escaped)) > 2`) was measured first and was 5% slower than `abs` on the launch view, so it was not kept. Status: Proven, so the open decision the item anticipated was not needed and none was filed.

**Values at the circle**, 2 million values `2 + k*eps(2)` from the origin, `k` from -6 to 6, at random angles, each test run on the CPU and in a GPU `arrayfun`, verbatim:

```
2000000 values within 6 ulps of |z| = 2: guarded test differs from abs(z) > 2 on 0; unguarded |z|^2 > 4 differs on 13568 (0.68%)
GPU: guarded differs from GPU abs on 0, unguarded on 13779; GPU abs differs from CPU abs on 1091
```

The guarded test is `abs(z) > 2` on each platform. The last number is a finding of its own, B3.12 below: the GPU's `abs` and the CPU's already disagree on 0.05% of such values, before and after this change.

**Before and after**, the HEAD (`cfb7c41`) copy and the changed `generate_frame` called alternately, 1100 by 600, `depth_levels` 50, log colour on, median of 9 each, R2024a, RTX 4080, verbatim:

```
launch_w5   cpu: before 0.0852 s, after 0.0816 s (medians of 9, interleaved), ratio 0.958, isequaln 1
launch_w5   gpu: before 0.0072 s, after 0.0066 s (medians of 9, interleaved), ratio 0.912, isequaln 1
mid_w1e-3   cpu: before 0.2430 s, after 0.1765 s (medians of 9, interleaved), ratio 0.727, isequaln 1
mid_w1e-3   gpu: before 0.0111 s, after 0.0091 s (medians of 9, interleaved), ratio 0.814, isequaln 1
deep_w1e-9  cpu: before 0.5045 s, after 0.3199 s (medians of 9, interleaved), ratio 0.634, isequaln 1
deep_w1e-9  gpu: before 0.0204 s, after 0.0146 s (medians of 9, interleaved), ratio 0.718, isequaln 1
interior    cpu: before 0.3394 s, after 0.1858 s (medians of 9, interleaved), ratio 0.547, isequaln 1
interior    gpu: before 0.6128 s, after 0.3196 s (medians of 9, interleaved), ratio 0.522, isequaln 1
seahorse    cpu: before 1.1150 s, after 0.6077 s (medians of 9, interleaved), ratio 0.545, isequaln 1
seahorse    gpu: before 0.0539 s, after 0.0304 s (medians of 9, interleaved), ratio 0.565, isequaln 1
```

The CPU path is 4–45% faster, more the deeper the frame, since the escape test is a larger share of a frame whose values mostly stay inside the circle; the GPU path 9–48%, and its interior frame is now 0.32 s. The diff is 10 lines with comments.

**Output check**, verbatim: `cpu vs gpu: 68 of 68 isequaln`, `vs reference (HEAD d9c44dc): 136 of 136 arrays isequaln`, `vs reference (HEAD d9c44dc): 42 of 42 arrays isequaln`, `gpu vs cpu over min_depth hints and search caps: 1120 of 1120 isequaln`.

**Checks**, R2024a. Golden replay, verbatim: `golden_harness replay: all 12 entries identical` (its `kernel_log*` entries run the changed `escape_depth`). `checkcode` on `generate_frame.m` and `escape_depth.m`: 0 messages. `buildtool`, exit status 0: `check` 40 files, 0 errors, 0 warnings; `test` 189 tests, 189 passed, 0 failed, 0 incomplete (`test_escape_depth` and the `mp` stand-in tests among them). Every touched line is 100 characters or fewer, LF endings. No signature changed; `git grep -n -I escape_depth` finds the same callers as under S3.4.

**New findings.** 🟡 B3.12, filed in 0.4: CPU and GPU `abs` round differently at the circle, so the two paths could disagree on a pixel whose value lands within an ulp of it.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.2 — the zoom rectangle kept across redraws (measured, not kept)</h5></summary>

<div style="margin-left:1.5em">

**Re-triage.** The item stands, but narrower than its wording: `git grep -n zoom_rect` finds one `rectangle(...)` call, in `show_frame`, so the rectangle is made once per draw (a click, a setting, a mode switch, the colormap menu), never per mouse move; `explore_mouse_move` only sets its `Position`. `imagesc`'s reset of the axes deletes the previous one, so keeping it means taking it out of the axes before `imagesc` and putting it back after. The redraw it would speed up costs 0.08–0.6 s of compute (3.5's tables) plus about 0.1 s of `show_frame`.

**Before.** The launch view at 1100 by 600, `mandelbrot_gui` launched in an R2024a `-batch` session (HEAD `af97104`, RTX 4080), its figure hidden as the tests hide it and, separately, shown; `show_frame(state, state.depth_map)` then `drawnow`, and, on its own, the same `rectangle(...)` call then `drawnow`, medians of 41, verbatim:

```
S3.2 visible=0, 1100x600, medians of 41: show_frame explore 0.0913 s, movie (no rectangle, no mouse move) 0.0872 s; rectangle(...) + drawnow 0.00493 s (5.4% of explore show_frame); explore_mouse_move 0.0069 s
S3.2 visible=1, 1100x600, medians of 41: show_frame explore 0.1498 s, movie (no rectangle, no mouse move) 0.1015 s; rectangle(...) + drawnow 0.00570 s (3.8% of explore show_frame); explore_mouse_move 0.0074 s
```

**The prototype**, a scratch copy of `show_frame`, never in the tree: when in explore mode with a live `state.zoom_rect`, set its `Parent` to `[]` before `imagesc` and back to the axes after the overlay, instead of making a new one; otherwise as today. It gives the same picture: one rectangle, the state's, on top of the image and overlay, same colour, width and position. Timed alternately with HEAD's `show_frame` (explore and movie mode), verbatim, two runs:

```
visible=0, 1100x600, medians of 61 interleaved: show_frame explore 0.1147 s, movie 0.1097 s, reuse prototype explore 0.1135 s (saves 0.0013 s, 1.1%); rectangles 1, on top 1
visible=1, 1100x600, medians of 61 interleaved: show_frame explore 0.1255 s, movie 0.0990 s, reuse prototype explore 0.1145 s (saves 0.0110 s, 8.7%); rectangles 1, on top 1
visible=1, 1100x600, medians of 101 interleaved: show_frame explore 0.1155 s, movie 0.0902 s, reuse prototype explore 0.1112 s (saves 0.0042 s, 3.7%); rectangles 1, on top 1
```

**Verdict: null result, not kept.** Keeping the rectangle saves 1–11 ms per draw, the run-to-run spread as large as the gain, on a redraw of 0.2–0.7 s: at most about 5% of a click, and below what a person notices. Against it, the diff would add an out-of-the-axes-and-back step whose only reason is `imagesc`'s reset, a state between the two halves in which the rectangle is off the frame, and a rewrite of `show_frame`'s header paragraph on the rectangle's life. The rest of explore mode's extra time over movie mode, about 0.01–0.03 s on a shown figure, is `explore_mouse_move`'s readout (0.007 s), which the redraw needs anyway. Nothing was changed in the tree; the prototype lived in the scratch folder only.

**Checks**, on the unchanged tree (only this plan differs from HEAD `af97104`), R2024a, verbatim: `golden_harness replay: all 12 entries identical`; `buildtool check test`, exit status 0: `Total Files: 40`, `Errors: 0 (Threshold: 0)`, `Warnings: 0 (Threshold: Inf)`; `Total Tests: 189`, `Passed: 189`, `Failed: 0`, `Incomplete: 0`. No `.m` file was touched, so Code Analyzer's count is unchanged (0 on `show_frame.m`, `explore_mouse_move.m` and `mandelbrot_gui.m`).

**New findings.** None.

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h5 style="display:inline; margin:0; font-size:0.92em">S3.6 — a switch of mode redraws the frame on screen instead of recomputing it</h5></summary>

<div style="margin-left:1.5em">

**Re-triage.** The item stands. `set_app_mode`'s two cases each ended in `draw_current_frame()`, which calls `generate_frame` with the view's settings and then `show_frame`; the switch changes none of those settings, only `app_mode` (and, for Movie, the movie centre `x_center` / `y_center`, which the frame does not read), so the compute only reproduces `state.depth_map`, which `show_frame` stores at every draw. The case the item was waiting on, GO! moving `center` (B2.28), is gone. Every other writer of a setting the frame reads (`git grep` for `state.(width|center|resolution|depth_levels|log_colour|computation_mode|max_search_depth) =` over the repo's `.m` files: the launch, `explore_click`, and the colours, colour-levels, max-depth, GPU and resolution controls) redraws straight after writing it, so on every path that completes, `depth_map` is the view's frame. The compute is now short (0.35 s at most for an interior frame since S3.5), but a switch still paid for it: 0.02–0.62 s, 11–79% of the switch (before less after, below). The launching brief called this item switching computation mode; the plan item, and this change, are about the Explore / Movie switch. The GPU checkbox's recompute was left alone: it is how the user sees the GPU's own map and timing, and the two paths may differ in a rare pixel (B3.12).

**The change**, in `mandelbrot_gui.m`: both cases of `set_app_mode` now call a new nested `redraw_frame_on_screen()`, which calls `show_frame(state, state.depth_map)`, as the colormap menu does, or `draw_current_frame()` if no frame has been drawn yet (an empty `depth_map`, which only a failed launch draw could leave). The header's Explore / Movie entry and its `depth_map` state line say so. 19 lines added and 5 removed, most of them comments.

**Before and after**, `mandelbrot_gui` launched at each view at 1100 by 600 (`depth_levels` 50, log colour, `hot`) in an R2024a `-batch` session, RTX 4080, figure hidden; each switch is the button group's callback driven as the tests drive it, then `drawnow`; median of 5 per direction, and `show_frame(state, state.depth_map)` alone for comparison. The views are 3.5's: the launch centre at widths 5, 1e-3 and 1e-9, the interior frame `-0.1` at width 1e-3, near the cardioid `0.251 - 0.5i` at width 0.01, and seahorse valley `-0.743643887037151 + 0.131825904205330i` at width 1e-6. Before, at HEAD `af97104`, verbatim:

```
S3.6 cpu  launch_w5   medians of 5: to Movie 0.2959 s, to Explore 0.2636 s; show_frame(depth_map) 0.1094 s; frame unchanged 1
S3.6 cpu  mid_w1e-3   medians of 5: to Movie 0.3435 s, to Explore 0.3506 s; show_frame(depth_map) 0.1100 s; frame unchanged 1
S3.6 cpu  deep_w1e-9  medians of 5: to Movie 0.6036 s, to Explore 0.5233 s; show_frame(depth_map) 0.1512 s; frame unchanged 1
S3.6 cpu  interior    medians of 5: to Movie 0.4078 s, to Explore 0.4195 s; show_frame(depth_map) 0.1546 s; frame unchanged 1
S3.6 cpu  near_card   medians of 5: to Movie 0.7943 s, to Explore 0.7555 s; show_frame(depth_map) 0.1314 s; frame unchanged 1
S3.6 cpu  seahorse    medians of 5: to Movie 0.7913 s, to Explore 0.7879 s; show_frame(depth_map) 0.0980 s; frame unchanged 1
S3.6 gpu  launch_w5   medians of 5: to Movie 0.1837 s, to Explore 0.1706 s; show_frame(depth_map) 0.1078 s; frame unchanged 1
S3.6 gpu  mid_w1e-3   medians of 5: to Movie 0.1826 s, to Explore 0.1825 s; show_frame(depth_map) 0.1153 s; frame unchanged 1
S3.6 gpu  deep_w1e-9  medians of 5: to Movie 0.2043 s, to Explore 0.2115 s; show_frame(depth_map) 0.1129 s; frame unchanged 1
S3.6 gpu  interior    medians of 5: to Movie 0.4563 s, to Explore 0.4722 s; show_frame(depth_map) 0.0994 s; frame unchanged 1
S3.6 gpu  near_card   medians of 5: to Movie 0.1775 s, to Explore 0.1652 s; show_frame(depth_map) 0.1055 s; frame unchanged 1
S3.6 gpu  seahorse    medians of 5: to Movie 0.2129 s, to Explore 0.2224 s; show_frame(depth_map) 0.1302 s; frame unchanged 1
```

After, the same script on the changed GUI, verbatim:

```
S3.6 cpu  launch_w5   medians of 5: to Movie 0.2506 s, to Explore 0.2149 s; show_frame(depth_map) 0.1326 s; frame unchanged 1
S3.6 cpu  mid_w1e-3   medians of 5: to Movie 0.2033 s, to Explore 0.1857 s; show_frame(depth_map) 0.1194 s; frame unchanged 1
S3.6 cpu  deep_w1e-9  medians of 5: to Movie 0.1899 s, to Explore 0.1887 s; show_frame(depth_map) 0.1179 s; frame unchanged 1
S3.6 cpu  interior    medians of 5: to Movie 0.1726 s, to Explore 0.1737 s; show_frame(depth_map) 0.1014 s; frame unchanged 1
S3.6 cpu  near_card   medians of 5: to Movie 0.1657 s, to Explore 0.1719 s; show_frame(depth_map) 0.1037 s; frame unchanged 1
S3.6 cpu  seahorse    medians of 5: to Movie 0.1755 s, to Explore 0.1597 s; show_frame(depth_map) 0.1123 s; frame unchanged 1
S3.6 gpu  launch_w5   medians of 5: to Movie 0.1635 s, to Explore 0.1688 s; show_frame(depth_map) 0.1114 s; frame unchanged 1
S3.6 gpu  mid_w1e-3   medians of 5: to Movie 0.1438 s, to Explore 0.1455 s; show_frame(depth_map) 0.0999 s; frame unchanged 1
S3.6 gpu  deep_w1e-9  medians of 5: to Movie 0.1339 s, to Explore 0.1397 s; show_frame(depth_map) 0.0968 s; frame unchanged 1
S3.6 gpu  interior    medians of 5: to Movie 0.1128 s, to Explore 0.1226 s; show_frame(depth_map) 0.0903 s; frame unchanged 1
S3.6 gpu  near_card   medians of 5: to Movie 0.1312 s, to Explore 0.1232 s; show_frame(depth_map) 0.0862 s; frame unchanged 1
S3.6 gpu  seahorse    medians of 5: to Movie 0.1169 s, to Explore 0.1181 s; show_frame(depth_map) 0.0816 s; frame unchanged 1
```

A switch now costs 0.16–0.25 s on the CPU (was 0.26–0.79 s) and 0.11–0.17 s on the GPU (was 0.17–0.47 s): the CPU's slowest views 4.5–4.9 times faster, the launch view 1.2 times, what is left being `show_frame` and the rearranging of the controls. On views slower to compute than these (a deeper first escape, a higher `depth_levels`, `mp`), the saving is the whole compute, however long. One nested function of six lines and two changed call sites is worth that.

**Output check.** Proven, given that `depth_map` is the view's frame. In the before run, at HEAD, every recomputed frame was `isequaln` to the `depth_map` it replaced: 120 of 120 switches over 12 views and modes (`frame unchanged 1` above), so the new code draws the same array the old code drew, through the same `show_frame`. `test_mandelbrot_gui`'s `mode_switch_keeps_the_view_and_movie_clicks_do_not_zoom` (the frame read back from the screen, both mouse callbacks, one zoom rectangle that is the state's and follows the pointer), `explore_after_movie_restores_the_launch_controls` and `go_leaves_the_view_alone` pass unchanged. Golden replay does not reach the GUI, so it checks only that the compute is untouched.

**The one case that differs.** If a redraw fails or is interrupted after its settings are written (Ctrl+C during a long compute, or an error), the state is left ahead of the frame on screen, a bug of its own, filed as B2.39. Before this change a switch of mode then recomputed at the new settings and so happened to bring the screen back in line; now it redraws the old frame, as the colormap menu already did. Fixing B2.39 at its source (write the settings only once the frame is drawn) makes `depth_map` the view's frame on every path, and this change exact everywhere.

**Checks**, R2024a, verbatim: `golden_harness replay: all 12 entries identical`; `checkcode mandelbrot_gui.m: 0 messages`; `buildtool check test`, exit status 0: `Total Files: 40`, `Errors: 0 (Threshold: 0)`, `Warnings: 0 (Threshold: Inf)`; `Total Tests: 189`, `Passed: 189`, `Failed: 0`, `Incomplete: 0`. Every touched line is 100 characters or fewer, LF endings. `redraw_frame_on_screen` is a new nested function with no other caller; no signature changed.

**New findings.** 🟠 B2.39, filed in 0.4: a failed or interrupted redraw leaves the window's settings ahead of the frame on screen, verified with a stand-in `generate_frame` that errors, first on the path (after one click the centre had moved from `-0.840 + 0.224i` to `-1.839 + 0.500i` and the width from 5 to 0.5, the frame on screen unchanged). No organizational item or optimization was found.

</div>

</details>

</div>

</details>

<details style="margin:0.7em 0 0.7em 1.5em">
<summary><h3 style="display:inline; margin:0; font-size:1.05em">3.6 · Stage 6 · Closing</h3></summary>

<div style="margin-left:1.5em">

One entry, filled in once, when 0.6 is actually run: the result of each of the four checks, verbatim checker output for the two mechanical ones, and any discrepancy found and how it was resolved.

</div>

</details>

</details>

---

<details>
<summary><h2 style="display:inline; margin:0; font-size:1.15em">4. Feature backlog (after the cleanup)</h2></summary>

<div style="margin-left:1.5em">

New features, not cleanup — outside the six stages, and only worth starting once the app works end to end.

- [ ] Smooth (continuous) colouring using the normalized iteration count, to remove the banding.
- [ ] Perturbation / series approximation for fast deep zooms: one high-precision reference orbit plus `double` deltas, far faster than per-pixel multiprecision (the long-term answer to B2.4).
- [ ] Draw progressively, or at a coarse resolution first, so the GUI stays responsive. Make long renders cancellable.
- [ ] Bookmark or save locations (centre + width) and export a high-resolution PNG of the current view.
- [ ] Make the movie mode zoom smoothly between the current view and a target, with frame count / duration taken from the UI.
- [ ] Render a zoom movie with no window, from a given centre, start width, zoom and resolution, for batch or scripted use: what `mandelbrot.m`'s movie mode did before O2.1 deleted it. `write_movie` with a `render_frame` handle over `movie_widths` is most of it.

</div>

</details>
