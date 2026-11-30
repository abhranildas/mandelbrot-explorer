classdef test_mandelbrot < mandelbrot_test_case
% TEST_MANDELBROT  Tests for MANDELBROT's controls, driven through their callbacks.
%   results = runtests('tests/test_mandelbrot.m')
%
%   Each test launches mandelbrot itself, since its callbacks are nested functions
%   that only the GUI can reach, and hides its figure straight away, except those that
%   show it again: one needs a SizeChangedFcn called (B2.33), one measures the button
%   groups once the window is drawn (B2.36), one resizes it from the resolution menu,
%   and those that resize it by hand, setting its Position as a drag would and awaiting
%   the resize timer (RESIZE_BY_HAND): the frame must take the new size, at least
%   320x180, at the same centre and width, deep ones included, laid out and with its
%   scale bar, after the drag settles, computed once for several quick steps; the
%   resolution menu must show the size, a preset entry or one custom entry; and a
%   compute that fails must leave the window as it was. One makes the launch window
%   read 10 by 7 pixels smaller as soon as it is shown, as a session's first window
%   sometimes stays, through a root default CreateFcn it restores afterwards, and checks
%   that the launch gives the window back the size it asked for (B2.38). The launch must
%   open exactly one figure, undocked whatever the root default WindowStyle (B2.12),
%   resizable by hand, and sized to the frame, resolution pixels, the dock of controls
%   floating over its bottom, or below it where it would cover more than a third of it
%   (B2.27). The dock's layout is
%   checked by each control's text Extent and by overlaps in figure pixels, which depend
%   on the font MATLAB draws with here. A control is driven by calling its callback the
%   way MATLAB would, with a synthetic event, rather than by clicking it. Every figure
%   the launch opened is closed when each test ends, and with it the window's state, an
%   EXPLORER_STATE kept on the figure, so nothing is left to restore. Two windows open
%   at once must keep views of their own: a click, a mouse move or a setting in one,
%   made while the other is the current figure, must leave the other as it was (O2.2). A
%   redraw whose compute fails, from each control that recomputes and from a click,
%   played by MANDELBROT_TEST_CASE's stand-in GENERATE_FRAME that errors, must leave the
%   window as it was, its controls showing its settings, and a switch of mode then shows
%   the frame of its view (B2.39). Make Movie is pressed by five tests, each with a
%   temporary folder as the current folder, and never with its save dialog, which would
%   wait for a person: one launches with a movie_file and renders the shortest movie, 2
%   frames, and checks that Make Movie leaves the view alone, writes that one file, with
%   its extension replaced by the profile's, .mp4, or .avi where no ffmpeg is found
%   (MOVIE_PROFILE), prints that file's path, closes its waitbar, and that the movie is
%   centred on the view's centre; one puts a temporary uiputfile first on the path, which
%   records what it was asked and answers as the test says, and checks that the dialog
%   offers movie.mp4 (or .avi) in the current folder, that cancelling it writes nothing,
%   and that a file chosen in it is written, its extension replaced; and one presses the
%   waitbar's Cancel from a timer while a movie of one block and two frames more is
%   rendered, and checks that only the first block is written, to a closed file, and the
%   waitbar closed (O2.7); and one puts a temporary WRITE_MOVIE first on the path, which
%   records the frame renderer Make Movie hands it and writes nothing, and checks that
%   each frame it renders, cut from keyframes, is coloured as SHOW_FRAME colours that
%   frame, from its own COLOUR_SCALE and not with the colormap of the frame on screen
%   (B3.8), at least as closely as the frame supersampled directly, and that the
%   renderer holds only plain values, no handle object such as the window's state
%   (B2.29, O2.2).
%   Their parfor loops open a parallel pool if there is none, and the tests close that
%   pool again. A fifth puts the stand-in WRITE_MOVIE first on the path and checks that
%   the movie runs from the whole set, width 5, to the view, for the automatic length, 1 s
%   per decade, or a given one, of the view when Make Movie is pressed, and that a view
%   with no zoom, the whole set, gives a note, no save dialog and no movie. The frame
%   widths themselves are tested by TEST_MOVIE_WIDTHS, its writing in blocks, with either
%   profile, and its progress reports by TEST_WRITE_MOVIE, and its waitbar by
%   TEST_MOVIE_WAITBAR. The GPU checkbox's tick is tested only where
%   canUseGPU() is true; its disabled state is tested everywhere, by putting a temporary
%   canUseGPU that returns false first on the path. Whether the screen can hold a
%   resolution menu entry's frame one pixel per pixel depends on the screen, so for each
%   entry the test accepts either a 1:1 frame with no warning or a scaled-down one with
%   mandelbrot:frame_exceeds_screen, and checks the layout either way. A window on a
%   second monitor, played by a temporary SCREEN_MONITORS first on the path, must be
%   fitted to that monitor and stay on it (B3.10). The launch inputs (O2.4) are tested
%   by launching with them: with none, the GUI launches with the values it had before
%   they were inputs, and passing those explicitly changes nothing; each input is taken,
%   drawn and shown by its control; a launch frame bigger than the screen is computed at
%   full size and shown scaled down, with the warning; and a value that breaks its rule
%   is refused by the arguments block before any window opens. The screenshot button is
%   pressed with a temporary current folder: its PNG must be the frame read back from
%   the screen, numbered one past the highest already there, in a folder it makes. The
%   home button must sit at the left end of the row, the full-screen, screenshot and
%   Zoom Movie buttons with it in the button group at the left, each a flat button whose border
%   its holder clips (FLAT_BUTTON), and Zoom Movie must look different pressed. The
%   panel must look as the header of MANDELBROT says: a translucent plate on the
%   window's bottom edge, centred, one font at a normal weight, dark flat fields with
%   light text, grey captions left of the controls, 24-pixel controls, and thin rules
%   between the groups; a click or a notch of the wheel on the dock does nothing. The home button
%   must go back to the whole set, from a deep text centre too, and be as bright as the
%   other icons and work in movie mode too, leaving it first, the controls as releasing
%   Zoom Movie leaves them; the zoom menu must set the zoom factor and the rectangle at
%   once, with a launch fraction off its list added; and each of these must leave the
%   window as it was when its compute fails (B2.39). There are no centre boxes, the
%   position readout of explore mode or the movie centre of movie mode, in either mode.
%   With a usable GPU the GPU checkbox must name it (GPU_SHORT_NAME), a name too long for
%   it cut short with an ellipsis. The window must be exactly its frame, with no black
%   bars, at every resolution entry in both modes, the dock on one line, 36 pixels
%   tall, from 1100x600 up in both modes and wrapping onto more below; pressed, Zoom
%   Movie must show the movie controls just right of it on its line, Make Movie and
%   then the movie-time box with its 'Seconds' caption, and
%   released, put every control back where it was. There is no max-depth box. The
%   full-screen button, second in the button group, must put the shown window in full
%   screen, the frame filling the screen, the dock over it, at the same view, laid out and
%   drawn, the menu showing its size and a screenshot that size, its icon turned to
%   arrows pointing in; Escape on the frame or a control other than an edit box, or
%   the button again, in either mode, must put the window and frame back as they
%   were, while Escape in an edit box only abandons the typing; and a resolution
%   entry chosen in full screen must leave it. The scroll wheel is turned by calling
%   the figure's WindowScrollWheelFcn with a stand-in event (TURN_WHEEL), and the zoom
%   awaited on the window's scroll timer (AWAIT_SCROLL): a notch down must zoom in by
%   the zoom factor and one up out, each keeping the point under the pointer to a
%   hundredth of a pixel, with the rectangle at the pointer; a burst of
%   notches must zoom once, by the factor to their number's power, one frame computed
%   (COUNT_GENERATE_FRAME); a deep view must keep its centre as text, the point kept to
%   every digit; the width must stop at 1e-290 and at the whole set's, a notch already
%   there computing nothing; a notch in movie mode or off the frame must do nothing;
%   and a zoom whose compute fails must warn and leave the window as it was (B2.39).
%   The launch hint must name the wheel, on two lines on a narrow frame. A
%   launch must start INSTALL_FFMPEG, a stand-in, only when
%   FIND_FFMPEG, another, finds no ffmpeg and install_ffmpeg is true, and say how it
%   went in the window's title; start_gui launches with install_ffmpeg false. The scale
%   bar (VERIFY_SCALE_BAR, checked with every layout) must stand for 1, 2 or 5 times a
%   power of ten, its line that long on screen, at launch, after a click and the home
%   button, at widths down to 1e-290, and with the frame shown at half size;
%   SCALE_BAR_LENGTH itself is tested by TEST_SCALE_BAR_LENGTH.
%
% See also MANDELBROT, EXPLORER_STATE, GENERATE_FRAME, SHOW_FRAME, SHOW_SCALE_BAR,
%          TEST_SCALE_BAR_LENGTH, TEST_MOVIE_WIDTHS,
%          TEST_WRITE_MOVIE, TEST_MOVIE_WAITBAR, TEST_SCREEN_WORK_AREA, MANDELBROT_TEST_CASE

    methods (Test)
        function colour_menu_sets_colour_mode_and_redraws(test_case)
            % each entry of the colour-mode menu, Smooth or Layered, sets colour_mode and
            % redraws the frame in that mode (B2.6): continuous log depths, which take
            % COLOUR_SCALE's most rows, or integer ones, a band each, far fewer; an entry
            % off the menu is refused. It replaced a menu of a log and a linear scale.
            [fig, state] = start_gui(test_case);
            test_case.verifyEmpty(findall(fig, 'Type', 'uibuttongroup'), 'no button group');
            test_case.verifyEmpty(findall(fig, 'Style', 'radiobutton'), 'no radio button');
            menu = find_control(fig, 'set_color_mode');
            test_case.verifyEqual(menu.Style, 'popupmenu', 'a menu');
            test_case.verifyEqual(cellstr(menu.String)', {'Smooth', 'Layered'}, ...
                'its entries');
            test_case.verifyEqual(menu.Value, 1, 'Smooth is selected at launch');
            test_case.verifyEqual(state.colour_mode, 'smooth', 'colour_mode at launch');
            test_case.verifyEqual(size(state.cmap, 1), 4096, 'smooth: the most rows');
            for choice = {'Layered', 'layered'; 'Smooth', 'smooth'; 'Layered', 'layered'}'
                choose_colour_scale(fig, choice{1});
                test_case.verifyEqual(state.colour_mode, choice{2}, ...
                    sprintf('colour_mode after choosing %s', choice{1}));
                verify_drawn_frame(test_case, fig, choice{1});
            end
            test_case.verifyLessThan(size(state.cmap, 1), 4096, 'layered: a row per depth');
            layers = exp(state.depth_map(~isnan(state.depth_map))) - 1;
            test_case.verifyEqual(layers, round(layers), 'AbsTol', 1e-9, ...
                'layered: whole escape steps');
            menu.Value = 3;
            fire(test_case, fig, menu, 'mandelbrot:invalid_colour_mode');
            test_case.verifyEqual(menu.Value, 2, 'the menu reverted to Layered');
            test_case.verifyEqual(state.colour_mode, 'layered', 'colour_mode kept');
        end

        function no_centre_boxes_in_either_mode(test_case)
            % The centre boxes are gone: explore mode's position readout, which also went
            % where a coordinate typed in it said, and movie mode's movie centre, since
            % the movie zooms in on the view's centre. The only edit boxes are the
            % colour-levels box and, in movie mode, the movie-time box, and no caption
            % says 'Position' or 'Center', nor any text '+ i'.
            fig = start_gui(test_case);
            for app_mode = {'Explore', 'Movie'}
                switch_mode(fig, app_mode{1});
                shown = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
                boxes = shown(strcmp({shown.Style}, 'edit'));
                expected = {'enter_color_levels'};
                if strcmp(app_mode{1}, 'Movie')
                    expected = {'enter_color_levels', 'set_movie_time'};
                end
                test_case.verifyEqual(sort(arrayfun(@(box) regexprep(func2str( ...
                    box.Callback), '.*/', ''), boxes, 'UniformOutput', false))', ...
                    sort(expected), [app_mode{1}, ': the edit boxes shown']);
                all_controls = findall(fig, 'Type', 'uicontrol');
                test_case.verifyEmpty(findobj(all_controls, 'String', 'Position'), ...
                    [app_mode{1}, ': no Position caption']);
                test_case.verifyEmpty(findobj(all_controls, 'String', 'Center'), ...
                    [app_mode{1}, ': no Center caption']);
                test_case.verifyEmpty(findobj(all_controls, 'String', '+ i'), ...
                    [app_mode{1}, ': no + i']);
            end
        end

        function panel_is_dark_flat_and_in_one_font(test_case)
            % The panel's look (MANDELBROT's header, Layout and look), in both modes:
            % the figure the panel's charcoal; every control in one font at a normal
            % weight; every edit box and menu a dark field, 24 pixels tall, with light
            % text; each caption grey text in the same font on the dock's translucent
            % plate (DOCK_BOX), left of the control it names; each button flat, inside
            % a borderless holder of the field colour 2 pixels smaller on every side,
            % which clips its border away (FLAT_BUTTON); and each rule shown between two
            % groups, in the middle of the gap between them on their line.
            fig = start_gui(test_case);
            theme = panel_theme();
            test_case.verifyEqual(fig.Color, theme.panel, 'the figure: charcoal');
            for app_mode = {'Explore', 'Movie'}
                switch_mode(fig, app_mode{1});
                drawnow
                label = app_mode{1};
                controls = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
                test_case.verifyNumElements(unique(get(controls, 'FontName')), 1, ...
                    [label, ': one font']);
                test_case.verifyEqual(unique(cellstr(char(get(controls, 'FontWeight')))), ...
                    {'normal'}, [label, ': a normal weight']);
                fields = controls(ismember(get(controls, 'Style'), {'edit', 'popupmenu'}));
                for field = fields'
                    name = control_name(field);
                    test_case.verifyEqual(field.BackgroundColor, theme.field, ...
                        [label, ': a dark field, the ', name]);
                    test_case.verifyEqual(field.ForegroundColor, theme.text, ...
                        [label, ': light text, the ', name]);
                    test_case.verifyEqual(field.Position(4), 24, [label, ': 24 tall, the ', ...
                        name]);
                end
                test_case.verifyEmpty(findall(fig, 'Type', 'uicontrol', 'Style', 'text', ...
                    'Visible', 'on'), [label, ': no caption is a uicontrol, opaque']);
                captions = findall(fig, 'Type', 'text', 'Tag', 'row_caption', 'Visible', 'on');
                test_case.verifyNumElements(captions, 4, [label, ': four captions']);
                lefts = cell2mat(arrayfun(@(h) h.Position(1:2) + [0, h.Position(4) / 2], ...
                    fields, 'UniformOutput', false));
                for caption = captions'
                    name = sprintf('caption ''%s''', caption.String);
                    test_case.verifyEqual(caption.Color, theme.caption, ...
                        [label, ': a grey caption, the ', name]);
                    test_case.verifyEqual(caption.FontName, controls(1).FontName, ...
                        [label, ': the controls'' font, the ', name]);
                    test_case.verifyEqual(caption.Parent, findall(fig, 'Tag', 'dock_axes'), ...
                        [label, ': on the dock, the ', name]);
                    test_case.verifyTrue(ismember(round(caption.Position(1:2) + ...
                        [caption.UserData + 5, 0]), round(lefts), 'rows'), ...
                        [label, ': left of the field it names, the ', name]);
                end
                buttons = controls(ismember(get(controls, 'Style'), ...
                    {'pushbutton', 'togglebutton'}));
                test_case.verifyNumElements(buttons, 4 + strcmp(label, 'Movie'), ...
                    [label, ': the buttons']);
                for button = buttons'
                    holder = button.Parent;
                    name = control_name(button);
                    test_case.verifyClass(holder, 'matlab.ui.container.Panel', ...
                        [label, ': in a holder, the ', name]);
                    test_case.verifyEqual(char(holder.BorderType), 'none', ...
                        [label, ': a borderless holder, the ', name]);
                    test_case.verifyEqual(button.Position, [-1, -1, holder.Position(3:4) + ...
                        4], [label, ': its border clipped, the ', name]);
                    test_case.verifyEqual(holder.BackgroundColor, theme.field, ...
                        [label, ': a holder of the field colour, the ', name]);
                end
                test_case.verifyEmpty(findall(fig, 'Tag', 'panel_top_rule'), ...
                    [label, ': no top rule: the dock floats over the frame']);
                dock_box(fig);  % the plate, translucent, on the window's bottom edge
                [boxes, names] = seen_items(fig);
                rules = findall(fig, 'Tag', 'panel_group_rule', 'Visible', 'on');
                test_case.verifyNotEmpty(rules, [label, ': rules between the groups']);
                for rule = rules'
                    box = getpixelposition(rule);
                    level = boxes(:, 2) < box(2) + box(4) & boxes(:, 2) + boxes(:, 4) > ...
                        box(2) & ~startsWith(names, 'uipanel');
                    before = box(1) - (boxes(level, 1) + boxes(level, 3));
                    after = boxes(level, 1) - box(1);
                    % 9 pixels each side, a caption's text a pixel or two in from its end
                    test_case.verifyEqual(min(before(before > 0)), 8, 'AbsTol', 2, ...
                        sprintf('%s: a group ends 8 left of the rule at %g', label, box(1)));
                    test_case.verifyEqual(min(after(after > 0)), 9, 'AbsTol', 2, ...
                        sprintf('%s: a group starts 9 right of the rule at %g', label, box(1)));
                end
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
        end

        function colormap_menu_sets_escape_colours(test_case)
            % each entry recolours the escapes of the same frame, never in black, not even
            % in 8 bits (B2.13, B2.31)
            [fig, state] = start_gui(test_case);
            menu = find_control(fig, 'set_color_map');
            names = menu.String;
            test_case.verifyEqual(names(1:5), palette_colormap(), ...
                'the explorer''s own palettes first');
            test_case.verifyEqual(names(6:end), {'Jet'; 'HSV'; 'Spring'; 'Gray'; 'Copper'}, ...
                'then MATLAB''s');
            test_case.verifyEqual(names{menu.Value}, 'Ember', 'Ember is selected at launch');
            test_case.verifyEqual(state.cmap_name, 'ember', 'cmap_name at launch');
            frame = state.depth_map;
            [n_colours, colour_limits] = colour_scale(frame);  % one row per escape (B2.25)
            for k = 1:numel(names)
                menu.Value = k;
                fire(test_case, fig, menu, '');
                name = lower(names{k});
                test_case.verifyEqual(state.cmap_name, name);
                test_case.verifyEqual(state.cmap, escape_colormap(name, n_colours), name);
                test_case.verifyEqual(fig.CurrentAxes.CLim, colour_limits, [name, ': CLim']);
                test_case.verifyFalse(any(all(floor(255 * state.cmap) == 0, 2)), ...
                    [name, ': a black row']);
                test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), frame), ...
                    [name, ': the frame is recoloured, not recomputed']);
                for n = 1:256
                    escape_rows = escape_colormap(name, n);
                    test_case.verifySize(escape_rows, [n, 3]);
                    test_case.verifyFalse(any(all(floor(255 * escape_rows) == 0, 2)), ...
                        sprintf('%s(%d): a black row', name, n));
                end
            end
            menu.Value = 99;
            fire(test_case, fig, menu, 'mandelbrot:invalid_colormap');
            test_case.verifyEqual(names{menu.Value}, names{end}, 'the menu reverted');
            test_case.verifyEqual(state.cmap_name, lower(names{end}));
        end

        function colour_levels_box_sets_depth_levels_and_redraws(test_case)
            % a positive integer sets depth_levels and redraws; anything else is refused
            [fig, state] = start_gui(test_case);
            box = find_control(fig, 'enter_color_levels');
            test_case.verifyEqual(box.String, '50', 'the box at launch');
            for typed = {'abc', '0', '-3', '2.5', 'Inf', '', '1+2i'}
                enter_text(test_case, box, typed{1}, 'mandelbrot:invalid_color_levels');
                test_case.verifyEqual(state.depth_levels, 50, ...
                    sprintf('kept after "%s"', typed{1}));
                test_case.verifyEqual(box.String, '50', sprintf('reverted after "%s"', typed{1}));
            end
            enter_text(test_case, box, '30', '');
            test_case.verifyEqual(state.depth_levels, 30, 'depth_levels after "30"');
            verify_drawn_frame(test_case, fig, 'colour levels 30');
        end

        function launch_hint_shows_and_goes_away(test_case)
            % At launch a hint, 'Scroll down or left-click to zoom in, ...', is
            % drawn over the frame near its top, centred, white on a semi-transparent
            % box, and takes no click; no other window opens (start_gui). It is in no
            % screenshot. It goes on the first click, and otherwise after about 5 s, and
            % its timer goes with the window.
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            [fig, state] = start_gui(test_case, 'launch_hint', true, ...
                'resolution', [800, 300], 'screenshot_folder', 'shots');
            hint = findall(fig, 'Tag', 'launch_hint');
            test_case.assertNumElements(hint, 2, 'a hint, its text and its box');
            words = findall(hint, 'Type', 'text');
            box = findall(hint, 'Type', 'patch');
            test_case.verifyEqual(words.String, ['Scroll down or left-click to zoom in, ', ...
                'scroll up or right-click to zoom out, drag to pan'], ...
                'the hint''s text, on one line');
            test_case.verifyEqual(words.Parent, state.frame_axes, 'over the frame');
            test_case.verifyEqual(words.Position(1), 400.5, 'AbsTol', 1e-9, 'centred across');
            test_case.verifyLessThan(words.Position(2), 75, 'near the top');
            test_case.verifyGreaterThan(box.FaceAlpha, 0, 'the box: seen');
            test_case.verifyLessThan(box.FaceAlpha, 1, 'the box: semi-transparent');
            test_case.verifyEqual(arrayfun(@(h) char(h.HitTest), hint, 'UniformOutput', false), ...
                {'off'; 'off'}, 'takes no click');
            fire_capturing_output(test_case, fig, find_control(fig, 'save_screenshot'), '');
            drawn = im2frame(depth_to_rgb(state.depth_map, state.cmap));
            test_case.verifyEqual(imread(fullfile('shots', 'screenshot_001.png')), ...
                drawn.cdata, 'the screenshot: the frame alone, no hint');
            check_click_zooms(test_case, fig, 'the hint');
            test_case.verifyEmpty(findall(fig, 'Tag', 'launch_hint'), 'gone on a click');
            close(fig)
            test_case.verifyEmpty(timerfindall('Tag', 'mandelbrot_hint'), ...
                'its timer gone with the window');

            fig = start_gui(test_case, 'launch_hint', true, 'resolution', [300, 200]);
            test_case.verifyNotEmpty(findall(fig, 'Tag', 'launch_hint'), 'shown again');
            words = findall(fig, 'Tag', 'launch_hint', 'Type', 'text');
            box = findall(fig, 'Tag', 'launch_hint', 'Type', 'patch');
            test_case.verifyEqual(reshape(cellstr(words.String), 1, []), ...
                {'Scroll down or left-click to zoom in,', ...
                'scroll up or right-click to zoom out,', 'drag to pan'}, ...
                'on a narrow frame, on three lines');
            test_case.verifyGreaterThanOrEqual(min(box.XData), 0.5, 'the box on the frame');
            test_case.verifyLessThanOrEqual(max(box.XData), 300.5, 'the box on the frame');
            test_case.verifyGreaterThanOrEqual(min(box.YData), 0.5, 'the box on the frame');
            started = tic;
            while ~isempty(findall(fig, 'Tag', 'launch_hint')) && toc(started) < 15
                pause(0.1)
            end
            test_case.verifyEmpty(findall(fig, 'Tag', 'launch_hint'), 'gone by itself');
            test_case.verifyGreaterThan(toc(started), 3, 'after about 5 s');
            test_case.verifyLessThan(toc(started), 8, 'after about 5 s');
            close(fig)
            test_case.verifyEmpty(timerfindall('Tag', 'mandelbrot_hint'), ...
                'its timer gone with the window');
        end

        function launch_installs_ffmpeg_only_when_missing(test_case)
            % With install_ffmpeg, a launch with no ffmpeg found starts INSTALL_FFMPEG,
            % says so in the window's title, and then whether it worked; a failed
            % install leaves movies as Motion JPEG AVI, and the next launch tries
            % again; a launch with an ffmpeg found starts none, nor does one without
            % install_ffmpeg, as in every other test. FIND_FFMPEG and INSTALL_FFMPEG
            % are stand-ins first on the path, so nothing is downloaded: the install
            % ends at once, with the result the test sets.
            folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            stand_ins = {'find_ffmpeg', {
                'function ffmpeg = find_ffmpeg()'
                '% Stand-in written by TEST_MANDELBROT: the ffmpeg the test sets.'
                '    ffmpeg = getappdata(groot, ''stand_in_ffmpeg'');'
                'end'}
                'install_ffmpeg', {
                'function started = install_ffmpeg(on_done, varargin)'
                '% Stand-in written by TEST_MANDELBROT: count, and end at once.'
                '    setappdata(groot, ''installs'', getappdata(groot, ''installs'') + 1);'
                '    started = true;'
                '    on_done(getappdata(groot, ''installed''), ''Stand-in: offline.'');'
                'end'}};
            for row = stand_ins'
                file_id = fopen(fullfile(folder, [row{1}, '.m']), 'w');
                fprintf(file_id, '%s\n', row{2}{:});
                fclose(file_id);
            end
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
            test_case.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
                'movie_profile:no_ffmpeg'));
            names = {'stand_in_ffmpeg', 'installs', 'installed'};
            test_case.addTeardown(@rmappdata_if_set, groot, names);
            setappdata(groot, 'installs', 0);
            setappdata(groot, 'installed', '');

            setappdata(groot, 'stand_in_ffmpeg', 'C:\ffmpeg\bin\ffmpeg.exe');
            fig = start_gui(test_case, 'install_ffmpeg', true);
            test_case.verifyEqual(getappdata(groot, 'installs'), 0, 'found: no install');
            test_case.verifyEqual(fig.Name, 'Mandelbrot Explorer', 'found: the plain title');

            setappdata(groot, 'stand_in_ffmpeg', '');
            fig = start_gui(test_case, 'install_ffmpeg', true);
            test_case.verifyEqual(getappdata(groot, 'installs'), 1, 'missing: an install');
            test_case.verifySubstring(fig.Name, 'ffmpeg download failed', 'failed: said');
            test_case.verifyEqual(movie_profile(), 'Motion JPEG AVI', 'failed: AVI movies');
            start_gui(test_case, 'install_ffmpeg', true);
            test_case.verifyEqual(getappdata(groot, 'installs'), 2, 'the next launch: again');

            setappdata(groot, 'installed', 'C:\ffmpeg\bin\ffmpeg.exe');
            fig = start_gui(test_case, 'install_ffmpeg', true);
            test_case.verifyEqual(getappdata(groot, 'installs'), 3, 'missing: an install');
            test_case.verifySubstring(fig.Name, 'ffmpeg ready', 'installed: said');
            start_gui(test_case);
            test_case.verifyEqual(getappdata(groot, 'installs'), 3, ...
                'install_ffmpeg false: no install');
        end

        function movie_time_box_stores_valid_values(test_case)
            % Empty at launch, automatic: in movie mode the box shows 1 s per decade of
            % zoom, here 5 s for a view 10^-5 as wide as the set. A positive number of
            % seconds is stored for Make Movie (B2.16); anything else is refused, and so is
            % a movie time that gives fewer than 2 frames at 30 per second; an empty
            % entry goes back to automatic, and the box shows its length again.
            [fig, state] = start_gui(test_case, 'width', 5e-5);
            box = find_control(fig, 'set_movie_time');
            test_case.verifyEmpty(state.movie_seconds, 'automatic at launch');
            test_case.verifyEqual(box.String, '', 'the box at launch');
            switch_mode(fig, 'Movie');
            test_case.verifyEqual(char(box.Visible), 'on', 'the box is shown');
            test_case.verifyEqual(box.String, '5', 'the automatic length, 5 decades');
            for typed = {'abc', '0', '-2', 'Inf', 'NaN', '0.04', '0.01'}
                enter_text(test_case, box, typed{1}, 'mandelbrot:invalid_movie_time');
                test_case.verifyEmpty(state.movie_seconds, ...
                    sprintf('kept automatic after "%s"', typed{1}));
                test_case.verifyEqual(box.String, '5', ...
                    sprintf('the box reverted after "%s"', typed{1}));
            end
            enter_text(test_case, box, '12.5', '');
            test_case.verifyEqual(state.movie_seconds, 12.5, 'after "12.5"');
            enter_text(test_case, box, '0.05', '');  % the shortest: 2 frames
            test_case.verifyEqual(state.movie_seconds, 0.05, 'after "0.05"');
            enter_text(test_case, box, '', '');
            test_case.verifyEmpty(state.movie_seconds, 'automatic again after ""');
            test_case.verifyEqual(box.String, '5', 'the box shows the automatic length');
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            test_case.verifyEqual(box.String, '', 'back to empty in explore mode');
        end

        function movie_boxes_are_labelled_and_explained(test_case)
            % In Movie mode the movie-time box's caption 'Seconds' sits just right of
            % Make Movie, on its line, and the box right of it (the caption above it, the
            % 's' label and the 'Seconds:' label before them are gone); and each box, Make Movie, the
            % colour-levels box, every menu and the icon buttons have a
            % tooltip saying what they set or do (B2.34); Make Movie's gives the movie's
            % range in movie mode, and the colour-mode menu's says what each entry is.
            fig = start_gui(test_case);
            switch_mode(fig, 'Movie');
            drawnow
            test_case.verifyEmpty(caption_named(fig, 'Seconds:'), 'no "Seconds:" label');
            test_case.verifyEmpty(caption_named(fig, 's'), 'no "s" label');
            test_case.verifyEmpty(findall(fig, 'Type', 'uicontrol', 'Style', 'text'), ...
                'no text uicontrol');
            label = caption_named(fig, 'Seconds');
            test_case.assertSize(label, [1, 1], 'one "Seconds" caption');
            box = find_control(fig, 'set_movie_time');
            test_case.verifyEqual(char(label.Visible), 'on', '"Seconds" shown');
            verify_caption_left_of(test_case, label, box, '"Seconds"');
            button = getpixelposition(find_control(fig, 'make_movie_callback').Parent);
            beside = label.Position(1) - (button(1) + button(3));
            test_case.verifyGreaterThanOrEqual(beside, 0, 'the caption right of Make Movie');
            test_case.verifyLessThanOrEqual(beside, 8, 'the caption just right of Make Movie');
            test_case.verifyEqual(button(2) + button(4) / 2, ...
                box.Position(2) + box.Position(4) / 2, 'Make Movie on the box''s line');
            % what each tooltip must mention
            expected = {'set_movie_time', {'length in seconds', '30 frames per second', ...
                '0.05 s', 'empty for automatic', '1 s per decade'};
                'make_movie_callback', {'asks where', 'movie.mp4', 'current folder', ...
                'movie.avi', 'whole set', 'from width 5 to 5, 0 decades'};
                'save_screenshot', {'Save screenshot'};
                'toggle_full_screen', {'Full screen', 'Esc'};
                'set_app_mode', {'Zoom movie'};
                'enter_color_levels', {'shallowest escape', 'positive integer'};
                'set_color_mode', {'Smooth: continuous colours', ...
                'Layered: a band of one colour for each escape step'};
                'set_color_map', {'Colourmap'};
                'set_resolution', {'Frame size', 'resized by hand'}};
            for row = expected'
                [callback_name, phrases] = row{:};
                tip = char(find_control(fig, callback_name).TooltipString);
                for phrase = phrases
                    test_case.verifySubstring(tip, phrase{1}, ...
                        sprintf('%s: tooltip "%s"', callback_name, tip));
                end
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
        end

        function resolution_menu_resizes_and_redraws(test_case)
            % Each entry WxH sets resolution to [W H], zoom_rect_size to match, fits the
            % figure to the frame one pixel per pixel (or scaled down, with a warning, if
            % the screen cannot hold it) with every control on it, and redraws the same
            % view; a click then zooms in the new frame (B2.14).
            [fig, state] = start_gui(test_case);
            menu = find_control(fig, 'set_resolution');
            labels = menu.String;
            test_case.verifyEqual(labels{menu.Value}, sprintf('%dx%d', state.resolution), ...
                'the launch resolution is selected at launch');
            view_center = state.center;
            view_width = state.width;
            launch_entry = menu.Value;
            for k = [1:numel(labels), launch_entry]
                label = labels{k};
                menu.Value = k;
                warning_id = fire_capturing_warning(fig, menu);
                expected = sscanf(label, '%dx%d')';
                test_case.verifyEqual(state.resolution, expected, [label, ': resolution']);
                test_case.verifyGreaterThan(expected(1), expected(2), ...
                    [label, ': width first, as WxH']);
                test_case.verifyEqual(state.zoom_rect_size, ...
                    state.zoom_rect_frac * state.resolution, [label, ': zoom_rect_size']);
                test_case.verifyEqual(state.center, view_center, [label, ': centre kept']);
                test_case.verifyEqual(state.width, view_width, [label, ': width kept']);
                test_case.verifySize(drawn_frame(test_case, fig), flip(state.resolution), ...
                    [label, ': frame size']);
                verify_drawn_frame(test_case, fig, label);
                verify_frame_fits_figure(test_case, fig, label, warning_id);

                check_click_zooms(test_case, fig, label);
                state.center = view_center;  % back to the launch view for the next entry
                state.width = view_width;
            end
            menu.Value = 99;
            fire(test_case, fig, menu, 'mandelbrot:invalid_resolution');
            test_case.verifyEqual(menu.Value, launch_entry, 'the menu reverted');
            test_case.verifyEqual(state.resolution, sscanf(labels{launch_entry}, '%dx%d')', ...
                'resolution kept');
        end

        function resolution_menu_fits_the_window_to_its_monitor(test_case)
            % A window on a second monitor is fitted to that monitor's work area and
            % stays on it when a resolution entry is chosen (B3.10). SCREEN_MONITORS is a
            % temporary one first on the path that gives the real primary, with a
            % 48-pixel taskbar, and a 1280x620 monitor with none to its right, wider than
            % the dock; the window is moved onto that one.
            primary = get(groot, 'MonitorPositions');
            primary = primary(1, :);
            second = [primary(1) + primary(3), primary(2), 1280, 620];
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'screen_monitors.m'), 'w');
            fprintf(file, ['function [monitors, work_areas] = screen_monitors()\n', ...
                'monitors = %s;\nwork_areas = %s;\nend\n'], ...
                mat2str([primary; second]), mat2str([primary + [0, 48, 0, -48]; second]));
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            [fig, state] = start_gui(test_case);
            menu = find_control(fig, 'set_resolution');
            fig.Units = 'pixels';
            % the window's top-left corner, on it, high enough for 858x480 and its
            % borders, and low enough for its title bar
            corner = second(1:2) + [50, 580];
            fig.Position(1:2) = [corner(1), corner(2) - fig.Position(4)];
            fig.Units = 'normalized';
            % {entry, warning}: 858x480 fits the second monitor, below the corner; 1100x600
            % is too tall for it, though a 1080-pixel primary could hold it
            for entry = {'858x480', ''; '1100x600', 'mandelbrot:frame_exceeds_screen'}'
                menu.Value = find(strcmp(menu.String, entry{1}));
                warning_id = fire_capturing_warning(fig, menu);
                test_case.verifyEqual(warning_id, entry{2}, [entry{1}, ': warning']);
                test_case.verifyEqual(state.resolution, sscanf(entry{1}, '%dx%d')', ...
                    [entry{1}, ': resolution']);
                verify_frame_fits_figure(test_case, fig, entry{1}, warning_id);
                fig.Units = 'pixels';
                outer = fig.OuterPosition;
                window = fig.Position;
                fig.Units = 'normalized';
                test_case.verifyGreaterThanOrEqual(outer(1:2), second(1:2) - 1e-6, ...
                    [entry{1}, ': on the second monitor, left and bottom']);
                test_case.verifyLessThanOrEqual(outer(1:2) + outer(3:4), ...
                    second(1:2) + second(3:4) + 1e-6, ...
                    [entry{1}, ': on the second monitor, right and top']);
                if isempty(entry{2})
                    test_case.verifyEqual([window(1), window(2) + window(4)], corner, ...
                        'AbsTol', 1e-6, [entry{1}, ': the top-left corner kept']);
                end
            end
        end

        function resolution_entry_survives_a_window_still_settling(test_case)
            % The first figure MATLAB shows in a session, once the window system has
            % drawn it, reads up to 8 by 5 pixels smaller than asked for a moment, its
            % outer edge kept, and then takes the size asked for again. A resolution
            % entry chosen then must lay the figure out exactly as at any other time, with
            % no warning it would not otherwise give (B2.33). A test session has already
            % shown figures, so the moment is made here, by a one-shot SizeChangedFcn,
            % which MATLAB calls only for a visible figure, so this test shows its own.
            fig = start_gui(test_case);
            fig.Visible = 'on';
            drawnow
            menu = find_control(fig, 'set_resolution');
            launch_entry = menu.Value;
            for k = 1:numel(menu.String)
                label = menu.String{k};
                [plain_warning, plain_axes] = choose_entry(fig, menu, launch_entry, k, false);
                [settling_warning, settling_axes, asked] = choose_entry(fig, menu, ...
                    launch_entry, k, true);
                if k ~= launch_entry
                    test_case.verifyNotEmpty(asked, [label, ': the window read smaller']);
                end
                test_case.verifyEqual(settling_warning, plain_warning, ...
                    [label, ': the same warning, or none, while the window settles']);
                test_case.verifyEqual(settling_axes, plain_axes, 'AbsTol', 1e-6, ...
                    [label, ': the same axes, pixels, once the window has settled']);
            end
        end

        function drag_pans_the_view_with_a_grabbing_hand(test_case)
            % A left press on the frame, moved more than 4 pixels with the button held,
            % pans: while it is held the pointer is a closed hand (GRAB_POINTER), the
            % zoom rectangle is hidden and the frame follows the pointer, with nothing
            % computed; let go, the point that was under the pointer is under it again,
            % at the same width, the frame computed there, and the pointer and the mouse
            % callbacks are as they were (EXPLORE_PRESS).
            [fig, state] = start_gui(test_case, 'resolution', [600, 400], ...
                'computation_mode', 'cpu');
            before = {state.center, state.width};
            pointer = fig.Pointer;
            motion = func2str(fig.WindowButtonMotionFcn);
            [hand, hotspot] = grab_pointer();
            [moved, during] = drag(fig, [0.5, 0.5], [0.6, 0.4]);
            test_case.verifyEqual(during.pointer, 'custom', 'a custom pointer while held');
            test_case.verifyEqual(during.cdata, hand, 'the closed hand');
            test_case.verifyEqual(during.hotspot, hotspot, 'its hotspot');
            test_case.verifyEqual(during.rect, 'off', 'the zoom rectangle hidden');
            test_case.verifyEqual(during.xlim, [0.5, 600.5] - moved(1), 'AbsTol', 1e-9, ...
                'the frame follows the pointer across');
            test_case.verifyEqual(during.ylim, [0.5, 400.5] - moved(2), 'AbsTol', 1e-9, ...
                'and down');
            test_case.verifyEqual(during.computed, before, 'nothing computed while held');
            test_case.verifyEqual(moved, [60, 40], 'AbsTol', 1.5, ...
                'the pointer moved 60 right and 40 down');
            test_case.verifyEqual(fig.Pointer, pointer, 'the pointer put back');
            test_case.verifyEmpty(fig.WindowButtonUpFcn, 'no button-up callback left');
            test_case.verifyEqual(func2str(fig.WindowButtonMotionFcn), motion, ...
                'the zoom rectangle follows the pointer again');
            test_case.verifyEqual(state.width, before{2}, 'the same width');
            spacing = before{2} ./ (state.resolution - 1) .* ...
                [1, state.resolution(2) / state.resolution(1)];
            expected = before{1} + complex(-moved(1) * spacing(1), moved(2) * spacing(2));
            test_case.verifyEqual(state.center, expected, 'AbsTol', 1e-12, ...
                'the point under the pointer stays under it');
            test_case.verifyEqual(fig.CurrentAxes.XLim, [0.5, 600.5], 'the axes as before');
            verify_drawn_frame(test_case, fig, 'after a drag');
        end

        function small_move_is_still_a_click(test_case)
            % A press let go within 4 pixels of where it went down is a click: it zooms
            % in on the point under the pointer as it is let go.
            [fig, state] = start_gui(test_case, 'resolution', [600, 400], ...
                'computation_mode', 'cpu');
            before = {state.center, state.width};
            pointer = fig.Pointer;
            [~, ~, pixel] = drag(fig, [0.3, 0.6], [0.3 + 2 / 600, 0.6]);
            test_case.verifyEqual(state.width, state.zoom_rect_frac * before{2}, ...
                'RelTol', 4 * eps, 'zoomed in');
            test_case.verifyEqual(state.center, complex_at_pixel(pixel, before{1}, ...
                before{2}, state.resolution), 'on the point let go at');
            test_case.verifyEqual(fig.Pointer, pointer, 'the pointer as it was');
        end

        function deep_drag_keeps_every_digit(test_case)
            % At width 1e-40, a drag moves the centre's decimal text by the drag's
            % offset, to within a pixel of the pointer's rounding (SHIFT_CENTER), and
            % keeps it as text, with the digits a double would lose.
            center = ["-0.743643887037158704752191506114774", ...
                "0.131825904205311970493132056385139"];
            [fig, state] = start_gui(test_case, 'resolution', [120, 80], ...
                'computation_mode', 'cpu', 'center', center, 'width', 1e-40);
            before = center_parts(state.center);
            moved = drag(fig, [0.5, 0.5], [0.3, 0.7]);
            test_case.assertClass(state.center, 'string', 'still decimal text');
            after = center_parts(state.center);
            spacing = 1e-40 ./ (state.resolution - 1) .* ...
                [1, state.resolution(2) / state.resolution(1)];
            shift = [-moved(1), moved(2)] .* spacing;
            for p = 1:2
                change = java.math.BigDecimal(char(after(p))).subtract( ...
                    java.math.BigDecimal(char(before(p)))).doubleValue();
                % to within a pixel: the window rounds where the pointer is to whole
                % screen pixels, and the frame need not start at the window's corner
                test_case.verifyEqual(change, shift(p), 'AbsTol', spacing(p) * 1.0001, ...
                    sprintf('part %d moved by the drag', p));
            end
            test_case.verifyEqual(state.width, 1e-40, 'the same width');
            test_case.verifyGreaterThan(strlength(after(1)), 40, 'every digit kept');
        end

        function drag_pans_in_movie_mode_too(test_case)
            % In movie mode, where a click does not zoom, a drag still pans, so the
            % movie can be aimed; the mouse-move callback stays cleared.
            [fig, state] = start_gui(test_case, 'resolution', [600, 400], ...
                'computation_mode', 'cpu');
            switch_mode(fig, 'Movie');
            before = {state.center, state.width};
            moved = drag(fig, [0.5, 0.5], [0.4, 0.5]);
            test_case.verifyEqual(state.width, before{2}, 'the same width');
            spacing = before{2} / (state.resolution(1) - 1);
            test_case.verifyEqual(real(state.center), real(before{1}) - moved(1) * ...
                spacing, 'AbsTol', 1e-12, 'panned');
            test_case.verifyEmpty(fig.WindowButtonMotionFcn, 'no mouse-move callback');
            test_case.verifyEmpty(findall(fig.CurrentAxes, 'Type', 'rectangle'), ...
                'no zoom rectangle');
            verify_drawn_frame(test_case, fig, 'after a drag in movie mode');
        end

        function mode_switch_keeps_the_view_and_movie_clicks_do_not_zoom(test_case)
            % Movie mode takes away the mouse-move callback and the zoom rectangle, and
            % a click there does not zoom (a drag still pans, EXPLORE_PRESS); Explore
            % comes back at the same view, with both callbacks (B2.15).
            [fig, state] = start_gui(test_case);
            check_click_zooms(test_case, fig, 'first click');
            check_click_zooms(test_case, fig, 'second click');
            view_center = state.center;
            view_width = state.width;
            view_frame = drawn_frame(test_case, fig);

            switch_mode(fig, 'Movie');
            for step = {'Movie', 'Layered', 'Smooth'}
                if ~strcmp(step{1}, 'Movie')
                    choose_colour_scale(fig, step{1});  % a redraw in movie mode
                end
                label = ['Movie, after ', step{1}];
                click_middle(fig);  % must not zoom: the view is checked below
                test_case.verifyEmpty(fig.WindowButtonMotionFcn, [label, ': motion callback']);
                test_case.verifyEmpty(findall(fig.CurrentAxes, 'Type', 'rectangle'), ...
                    [label, ': a zoom rectangle on the frame']);
            end
            test_case.verifyEqual(state.center, view_center, 'Movie: centre kept');
            test_case.verifyEqual(state.width, view_width, 'Movie: width kept');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                'Movie: the same frame');

            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            test_case.verifyEqual(state.center, view_center, 'Explore: centre kept');
            test_case.verifyEqual(state.width, view_width, 'Explore: width kept');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                'Explore: the same frame');
            test_case.verifyNotEmpty(fig.WindowButtonDownFcn, 'Explore: button-down callback');
            test_case.verifyNotEmpty(fig.WindowButtonMotionFcn, 'Explore: motion callback');
            test_case.verifyEqual(findall(fig.CurrentAxes, 'Type', 'rectangle'), ...
                state.zoom_rect, 'Explore: one zoom rectangle, the state''s zoom_rect');

            % the rectangle follows a mouse move 70% across, 20% down the frame
            window = getpixelposition(fig);
            shown = getpixelposition(fig.CurrentAxes);
            fig.CurrentPoint = (shown(1:2) - 1 + [0.7, 0.8] .* shown(3:4)) ./ window(3:4);
            callback = fig.WindowButtonMotionFcn;
            callback(fig, []);
            pixel = fig.CurrentAxes.CurrentPoint(1, 1:2);
            test_case.verifyEqual(state.zoom_rect.Position, ...
                [pixel - state.zoom_rect_size / 2, state.zoom_rect_size], 'AbsTol', 1e-9, ...
                'Explore: the rectangle follows the pointer');
            check_click_zooms(test_case, fig, 'Explore again');
        end

        function failed_redraw_leaves_the_window_as_it_was(test_case)
            % Each control that recomputes the frame, and a click, with a compute that
            % fails, as one stopped with Ctrl+C does: the view and every setting,
            % depth_map, the frame on screen and the window's size must stay
            % as they were, and the control must show the state's setting again (B2.39).
            % Then a setting that does take, and a switch of mode, which redraws
            % depth_map (S3.6), must each show the frame of the state's view.
            [fig, state] = start_gui(test_case);
            before = whole_window(test_case, fig);
            verify_fails_in_generate_frame(test_case, ...
                @() choose_colour_scale(fig, 'Layered'), 'the colour-mode menu');
            test_case.verifyEqual(find_control(fig, 'set_color_mode').Value, 1, ...
                'the colour-mode menu on Smooth after a failed redraw');
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window after a failed Colours redraw');

            for setting = {'enter_color_levels'; '30'; '50'}
                [callback_name, typed, shown] = setting{:};
                box = find_control(fig, callback_name);
                box.String = typed;
                callback = box.Callback;
                verify_fails_in_generate_frame(test_case, @() callback(box, []), ...
                    callback_name);
                test_case.verifyEqual(box.String, shown, ...
                    [callback_name, ': the box after a failed redraw']);
                test_case.verifyEqual(whole_window(test_case, fig), before, ...
                    [callback_name, ': the window after a failed redraw']);
            end

            menu = find_control(fig, 'set_resolution');
            launch_entry = menu.Value;
            menu.Value = find(strcmp(menu.String, '480x360'));
            callback = menu.Callback;
            verify_fails_in_generate_frame(test_case, @() callback(menu, []), ...
                'the resolution menu');
            test_case.verifyEqual(menu.Value, launch_entry, ...
                'the resolution menu after a failed redraw');
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window after a failed resolution redraw');

            if canUseGPU()
                box = find_control(fig, 'set_gpu_mode');
                ticked = box.Value;  % ticked at launch, the default with a GPU
                box.Value = 1 - ticked;
                callback = box.Callback;
                verify_fails_in_generate_frame(test_case, @() callback(box, []), ...
                    'the GPU checkbox');
                test_case.verifyEqual(box.Value, ticked, ...
                    'the GPU checkbox after a failed redraw');
                test_case.verifyEqual(whole_window(test_case, fig), before, ...
                    'the window after a failed GPU redraw');
            end

            window = getpixelposition(fig);
            shown = getpixelposition(fig.CurrentAxes);
            fig.CurrentPoint = (shown(1:2) - 1 + [0.3, 0.6] .* shown(3:4)) ./ window(3:4);
            fig.SelectionType = 'normal';
            verify_fails_in_generate_frame(test_case, @() press_and_release(fig), 'a click');
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window after a failed click');

            % with the real GENERATE_FRAME again
            verify_drawn_frame(test_case, fig, 'the failed redraws');
            enter_text(test_case, find_control(fig, 'enter_color_levels'), '30', '');
            test_case.verifyEqual(state.depth_levels, 30, 'depth_levels after "30"');
            verify_drawn_frame(test_case, fig, 'colour levels 30');
            switch_mode(fig, 'Movie');
            verify_drawn_frame(test_case, fig, 'switching to Movie');
            switch_mode(fig, 'Explore');
            drawnow  % as in mode_switch_keeps_the_view_and_movie_clicks_do_not_zoom
            verify_drawn_frame(test_case, fig, 'switching back to Explore');
            check_click_zooms(test_case, fig, 'a click after the failed redraws');
        end

        function make_movie_leaves_the_view_alone(test_case)
            % Make Movie renders a 2-frame movie towards the view's centre and leaves the
            % view's centre, width and frame as they were, in Movie and back in Explore
            % (B2.28)
            % Launched with a movie_file, Make Movie writes there without asking, the extension
            % replaced by the profile's: zoom.mp4, or zoom.avi without ffmpeg with a
            % warning (B3.2), relative to the current folder, a temporary one (O2.7)
            [movie_name, movie_warning] = temporary_movie_folder(test_case, 'zoom');
            movie_file = fullfile(pwd, movie_name);
            [fig, state] = start_gui(test_case, 'movie_file', 'zoom.mov', 'width', 0.5, ...
                'center', complex(-0.75, 0.1));
            switch_mode(fig, 'Movie');
            enter_text(test_case, find_control(fig, 'set_movie_time'), '0.05', '');
            view_center = state.center;
            view_width = state.width;
            view_frame = drawn_frame(test_case, fig);

            printed = fire_capturing_output(test_case, fig, ...
                find_control(fig, 'make_movie_callback'), movie_warning);
            test_case.verifySubstring(printed, sprintf('Movie written to %s', movie_file), ...
                'Make Movie prints the path of the file it wrote');
            test_case.verifyEqual(files_here(), {movie_name}, ...
                'Make Movie writes one file, movie_file with its profile''s extension');
            test_case.verifyEmpty(findall(groot, 'Tag', 'TMWWaitbar'), ...
                'Make Movie closes its waitbar');
            test_case.verifyEqual(state.center, view_center, 'Make Movie: centre kept');
            test_case.verifyEqual(state.width, view_width, 'Make Movie: width kept');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                'Make Movie: the same frame on screen');

            switch_mode(fig, 'Explore');
            drawnow  % as in the mode-switch test, before the figure can be closed
            test_case.verifyEqual(state.center, view_center, ...
                'Explore after Make Movie: centre kept');
            test_case.verifyEqual(state.width, view_width, ...
                'Explore after Make Movie: width kept');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                'Explore after Make Movie: the same frame');

            % the movie's first frame is centred on the view's centre, not the default's;
            % H.264 and Motion JPEG are lossy, so it is compared by mean difference,
            % each frame coloured from its own colour scale, as Make Movie colours it (B3.8),
            % here without its supersampling
            movie = read(VideoReader(movie_file));
            test_case.verifySize(movie, [state.resolution(2), state.resolution(1), 3, 2], ...
                'the movie: two frames of the view''s size');
            search_cap = state.max_search_depth;
            first = double(movie(:, :, :, 1)) / 255;
            cmap_name = state.cmap_name;
            colour = @(frame) depth_to_rgb(frame, ...
                escape_colormap(cmap_name, colour_scale(frame)));
            difference = @(centre) mean(abs(first - colour(frame_values(5, ...
                centre, state.resolution, state.depth_levels, state.colour_mode, ...
                state.computation_mode, [], search_cap))), 'all');
            defaults = launch_defaults();
            test_case.verifyLessThan(difference(view_center), ...
                difference(defaults.center), ...
                'movie frame 1 is nearer the view centre''s frame than the default''s');
        end

        function make_movie_colours_each_frame_as_explore_would(test_case)
            % Each movie frame is coloured as SHOW_FRAME draws that frame, from its own
            % colour scale, not with the colormap of the frame on screen when Make Movie is
            % pressed (B3.8). The frames are cut from keyframes (KEYFRAME_FRAME), so they
            % are not the frame computed directly at MOVIE_SUPERSAMPLING's samples a pixel
            % and each pixel's samples averaged (FRAME_RGB) to the bit; each must be at
            % least as close as that frame is, within half an 8-bit level, to the frame
            % computed directly at 8-by-8 samples a pixel, which both approach. The view
            % and the movie are chosen so that their colour limits differ. WRITE_MOVIE is
            % a temporary one first on the path, which records the renderer Make Movie
            % hands it and writes nothing.
            [~, movie_warning] = temporary_movie_folder(test_case, 'zoom');
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'write_movie.m'), 'w');
            fprintf(file, ['function [file_path, frames_written] = write_movie(', ...
                'file_name, frame_rate, n_frames, render_frame, varargin)\n', ...
                'setappdata(groot, ''test_write_movie_inputs'', ', ...
                '{file_name, frame_rate, n_frames, render_frame});\n', ...
                'file_path = file_name;\nframes_written = n_frames;\nend\n']);
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.addTeardown(@() rmappdata_if_set(groot, {'test_write_movie_inputs'}));
            movie_center = complex(-0.75, 0.1);
            for colour_mode = {'smooth', 'layered'}
                [fig, state] = start_gui(test_case, 'resolution', [60, 40], 'width', 3, ...
                    'center', movie_center, 'cmap_name', 'jet', 'colour_mode', ...
                    colour_mode{1}, 'movie_seconds', 0.1, 'movie_file', 'zoom');
                switch_mode(fig, 'Movie');
                view_limits = state.frame_axes.CLim;
                fire_capturing_output(test_case, fig, ...
                    find_control(fig, 'make_movie_callback'), movie_warning);
                inputs = getappdata(groot, 'test_write_movie_inputs');
                [frame_rate, n_frames, render_frame] = inputs{2:4};
                label = colour_mode{1};
                test_case.assertEqual(n_frames, 3, label);
                verify_plain_values(test_case, render_frame, label);
                widths = movie_widths(5, log10(5 / state.width), state.movie_seconds, ...
                    frame_rate);  % Make Movie's: from the whole set to the view
                factor = movie_supersampling(state.computation_mode);
                limits = zeros(n_frames, 2);
                for k = 1:n_frames
                    [shown, limits(k, :)] = shown_supersampled(widths(k), movie_center, ...
                        state, factor);
                    dense = shown_supersampled(widths(k), movie_center, state, 8);
                    movie_frame = im2frame(render_frame(k));
                    movie_error = mean(abs(double(movie_frame.cdata) - dense), 'all');
                    shown_error = mean(abs(shown - dense), 'all');
                    test_case.verifyLessThan(movie_error, shown_error + 0.5, ...
                        sprintf(['%s, frame %d: as close to the 8-by-8 frame as the ', ...
                        '%d-by-%d one is'], label, k, factor, factor));
                end
                test_case.verifyTrue(any(any(abs(limits - view_limits) > 1e-6)), ...
                    sprintf('%s: a frame whose colour scale is not the view''s', label));
            end
        end

        function make_movie_asks_where_to_save_the_movie(test_case)
            % Launched without a movie_file, Make Movie asks with a save dialog that offers
            % movie.mp4 (movie.avi without ffmpeg) in the current folder; cancelling it
            % writes nothing, and a file chosen in it is written, the extension replaced
            % by the profile's (O2.7). The dialog is a temporary uiputfile first on the
            % path, which records its inputs and returns the answer the test sets.
            [movie_name, movie_warning] = temporary_movie_folder(test_case, 'movie');
            extension = movie_name(end - 3:end);
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'uiputfile.m'), 'w');
            fprintf(file, ['function [name, folder] = uiputfile(varargin)\n', ...
                'setappdata(groot, ''test_uiputfile_inputs'', varargin);\n', ...
                'answer = getappdata(groot, ''test_uiputfile_answer'');\n', ...
                '[name, folder] = answer{:};\nend\n']);
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.addTeardown(@() rmappdata_if_set(groot, {'test_uiputfile_inputs', ...
                'test_uiputfile_answer'}));
            [fig, state] = start_gui(test_case, 'width', 0.5);
            test_case.verifyEqual(state.movie_file, '', 'no movie_file: Make Movie asks');
            switch_mode(fig, 'Movie');
            enter_text(test_case, find_control(fig, 'set_movie_time'), '0.05', '');
            go = find_control(fig, 'make_movie_callback');

            % cancelled: no movie, no waitbar
            setappdata(groot, 'test_uiputfile_answer', {0, 0});
            printed = fire_capturing_output(test_case, fig, go, movie_warning);
            asked = getappdata(groot, 'test_uiputfile_inputs');
            test_case.assertSize(asked, [1, 3], 'the dialog was asked: filter, title, default');
            test_case.verifyEqual(asked{1}(1), {['*', extension]}, 'the profile''s files');
            test_case.verifyEqual(asked{3}, fullfile(pwd, movie_name), ...
                'it offers the file Make Movie wrote before it asked');
            test_case.verifySubstring(printed, 'no movie written', 'cancelled: says so');
            test_case.verifyEmpty(files_here(), 'cancelled: nothing written');
            test_case.verifyEmpty(findall(groot, 'Tag', 'TMWWaitbar'), 'cancelled: no waitbar');

            % a file chosen in another folder, with another extension
            mkdir('chosen');
            chosen = fullfile(pwd, 'chosen', ['clip', extension]);
            setappdata(groot, 'test_uiputfile_answer', ...
                {'clip.mov', [fullfile(pwd, 'chosen'), filesep]});
            printed = fire_capturing_output(test_case, fig, go, movie_warning);
            test_case.verifySubstring(printed, sprintf('Movie written to %s', chosen), ...
                'chosen: written there, with the profile''s extension');
            test_case.verifyEqual(VideoReader(chosen).NumFrames, 2, 'chosen: the movie');
            test_case.verifyEqual(files_here(), cell(1, 0), 'chosen: nothing written here');
            test_case.verifyEmpty(findall(groot, 'Tag', 'TMWWaitbar'), 'chosen: no waitbar');
        end

        function make_movie_cancel_keeps_the_frames_written(test_case)
            % The waitbar's Cancel, pressed while the first block of frames renders,
            % stops the movie once that block is written: the file is closed with that
            % block, Make Movie says it stopped, and the waitbar is closed (O2.7). Cancel is
            % pressed by a timer as soon as the waitbar's button exists.
            [movie_name, movie_warning] = temporary_movie_folder(test_case, 'zoom');
            block = 8;  % WRITE_MOVIE's block when it renders in the client, as Make Movie has it
            n_frames = block + 2;  % two blocks, the second of 2 frames
            [fig, state] = start_gui(test_case, 'resolution', [200, 120], 'movie_file', ...
                'zoom', 'movie_seconds', n_frames / 30, 'width', 0.5);
            switch_mode(fig, 'Movie');
            presser = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.01, ...
                'TimerFcn', @press_waitbar_cancel);
            test_case.addTeardown(@() delete(presser));
            start(presser);
            printed = fire_capturing_output(test_case, fig, ...
                find_control(fig, 'make_movie_callback'), movie_warning);
            test_case.verifyEqual(presser.Running, 'off', 'Cancel was pressed');
            movie_file = fullfile(pwd, movie_name);
            test_case.verifySubstring(printed, sprintf(['Movie stopped after %d of %d ', ...
                'frames, written to %s'], block, n_frames, movie_file), ...
                'Make Movie says it stopped');
            test_case.verifySize(read(VideoReader(movie_file)), ...
                [state.resolution(2), state.resolution(1), 3, block], ...
                'the file is closed, holding the first block');
            test_case.verifyEmpty(findall(groot, 'Tag', 'TMWWaitbar'), ...
                'Make Movie closes its waitbar');
        end

        function explore_after_movie_restores_the_launch_controls(test_case)
            % Movie shows its controls; Explore must undo all of it, leaving every
            % control as it was at launch (B2.23).
            fig = start_gui(test_case);
            controls = findall(fig, 'Type', 'uicontrol');
            at_launch = control_states(controls, false(size(controls)));
            movie_only = [caption_named(fig, 'Seconds'), ...
                find_control(fig, 'make_movie_callback'), find_control(fig, 'set_movie_time')];
            explore_only = [caption_named(fig, ['Zoom ', char(215)]), find_control(fig, ...
                'set_zoom_factor')];
            test_case.assertSize(movie_only, [1, 3], 'the three movie-only controls');
            test_case.assertSize(explore_only, [1, 2], 'the zoom menu and its caption');
            visible = @(controls) arrayfun(@(h) char(h.Visible), controls, 'UniformOutput', false);
            test_case.verifyEqual(visible(movie_only), repmat({'off'}, 1, 3), ...
                'launch: the movie-only controls hidden');
            test_case.verifyEqual(visible(explore_only), repmat({'on'}, 1, 2), ...
                'launch: the zoom menu shown');

            switch_mode(fig, 'Movie');
            in_movie = control_states(controls, false(size(controls)));
            test_case.verifyEqual(visible(movie_only), repmat({'on'}, 1, 3), ...
                'Movie: the movie-only controls shown');
            test_case.verifyEqual(visible(explore_only), repmat({'off'}, 1, 2), ...
                'Movie: the zoom menu hidden');
            test_case.verifyNotEqual(in_movie, at_launch, 'Movie changes the controls');

            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            again = control_states(controls, false(size(controls)));
            for k = 1:numel(controls)
                test_case.verifyEqual(again(k), at_launch(k), sprintf( ...
                    'Explore after Movie: the %s at [%g %g] as at launch', ...
                    controls(k).Style, controls(k).Position(1:2)));
            end
        end

        function every_visible_control_is_readable(test_case)
            % In both modes, every control on screen must draw its text at a WCAG contrast
            % of at least 4.5:1 against its own background (B2.24).
            fig = start_gui(test_case);
            for app_mode = {'Explore', 'Movie'}
                switch_mode(fig, app_mode{1});
                drawnow
                controls = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
                test_case.assertNotEmpty(controls, 'controls on screen');
                for k = 1:numel(controls)
                    control = controls(k);
                    test_case.verifyGreaterThanOrEqual( ...
                        contrast_ratio(control.ForegroundColor, control.BackgroundColor), ...
                        4.5, sprintf('%s: the %s at [%g %g], text against background', ...
                        app_mode{1}, control.Style, control.Position(1:2)));
                end
            end
        end

        function control_row_is_readable_and_clear_of_the_frame(test_case)
            % At launch, and at the smallest and the largest resolution entries, in both
            % modes: every visible label, button and box is at least as big as its text,
            % and every menu as its widest entry and its arrow (B2.32), no two visible
            % controls overlap, the flat buttons' holders and the rules included, and
            % none covers the frame,
            % which sits above the row (B2.27).
            fig = start_gui(test_case);
            menu = find_control(fig, 'set_resolution');
            labels = menu.String;
            pixels = cellfun(@(label) prod(sscanf(label, '%dx%d')), labels);
            [~, smallest] = min(pixels);
            [~, largest] = max(pixels);
            states = {'launch', 0; labels{smallest}, smallest; labels{largest}, largest};
            for row = states'
                [state, entry] = row{:};
                if entry > 0
                    menu.Value = entry;
                    fire_capturing_warning(fig, menu);  % the largest may not fit the screen
                end
                for app_mode = {'Explore', 'Movie'}
                    switch_mode(fig, app_mode{1});
                    drawnow
                    verify_row_layout(test_case, fig, [state, ', ', app_mode{1}]);
                end
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
        end

        function gpu_checkbox_switches_computation_mode(test_case)
            % ticked: 'gpu', the same frame as on the CPU; cleared: 'cpu' (B2.13)
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            [fig, state] = start_gui(test_case, 'computation_mode', 'cpu');
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(char(box.Enable), 'on', 'enabled');
            test_case.verifyEqual(box.Value, 0, 'cleared for a CPU launch');
            cpu_frame = drawn_frame(test_case, fig);
            box.Value = 1;
            fire(test_case, fig, box, '');
            test_case.verifyEqual(state.computation_mode, 'gpu', 'mode when ticked');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), cpu_frame), ...
                'the GPU frame is the CPU frame');
            box.Value = 0;
            fire(test_case, fig, box, '');
            test_case.verifyEqual(state.computation_mode, 'cpu', 'mode when cleared');
            verify_drawn_frame(test_case, fig, 'clearing GPU');

            % launched with computation_mode 'gpu': ticked from the start (O2.4)
            [fig, state, launch_warning] = start_gui(test_case, 'computation_mode', 'gpu');
            test_case.verifyEqual(launch_warning, '', 'no warning for a GPU launch');
            test_case.verifyEqual(state.computation_mode, 'gpu', 'mode for a GPU launch');
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(box.Value, 1, 'ticked for a GPU launch');
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), cpu_frame), ...
                'a GPU launch draws the CPU frame');
        end

        function gpu_checkbox_disabled_without_gpu(test_case)
            % With canUseGPU() false the box is greyed out at launch, and if it is ticked
            % anyway it clears itself, warns and stays on the CPU (B2.13).
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'canUseGPU.m'), 'w');
            fprintf(file, 'function tf = canUseGPU()\ntf = false;\nend\n');
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.assertFalse(canUseGPU(), 'the shadow canUseGPU is first on the path');
            [fig, state, launch_warning] = start_gui(test_case);
            test_case.verifyEqual(launch_warning, '', 'the default launch does not warn');
            test_case.verifyEqual(state.computation_mode, 'cpu', 'the default is the CPU');
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(box.Value, 0, 'cleared at launch');
            test_case.verifyEqual(box.String, 'Use GPU', 'no GPU to name');
            test_case.verifyEqual(char(box.Enable), 'off', 'disabled');
            test_case.verifyNotEmpty(box.TooltipString, 'the tooltip says why');
            box.Value = 1;
            fire(test_case, fig, box, 'mandelbrot:no_gpu');
            test_case.verifyEqual(box.Value, 0, 'cleared again');
            test_case.verifyEqual(state.computation_mode, 'cpu', 'still on the CPU');

            % launched with computation_mode 'gpu': the same warning, on the CPU (O2.4)
            [fig, state, launch_warning] = start_gui(test_case, 'computation_mode', 'gpu');
            test_case.verifyEqual(launch_warning, 'mandelbrot:no_gpu', 'GPU launch');
            test_case.verifyEqual(state.computation_mode, 'cpu', 'GPU launch: on the CPU');
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(box.Value, 0, 'GPU launch: cleared');
            test_case.verifyEqual(char(box.Enable), 'off', 'GPU launch: disabled');
            verify_drawn_frame(test_case, fig, 'GPU launch without a GPU');
        end

        function default_computation_mode_follows_the_gpu(test_case)
            % With no computation_mode the GUI launches on the GPU if canUseGPU() is true
            % and on the CPU if not, without a warning, the GPU checkbox showing which;
            % an explicit 'cpu' is honoured either way. Without a GPU the default is also
            % tested, with a shadow canUseGPU, by gpu_checkbox_disabled_without_gpu.
            if canUseGPU()
                expected = 'gpu';
            else
                expected = 'cpu';
            end
            [fig, state, launch_warning] = start_gui(test_case);
            test_case.verifyEqual(launch_warning, '', 'no warning for the default');
            test_case.verifyEqual(state.computation_mode, expected, 'the default mode');
            box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(box.Value, double(strcmp(expected, 'gpu')), ...
                'the GPU checkbox shows the default mode');
            verify_drawn_frame(test_case, fig, 'the default launch');

            [fig, state, launch_warning] = start_gui(test_case, 'computation_mode', 'cpu');
            test_case.verifyEqual(launch_warning, '', 'no warning for a CPU launch');
            test_case.verifyEqual(state.computation_mode, 'cpu', 'an explicit ''cpu'' wins');
            test_case.verifyEqual(find_control(fig, 'set_gpu_mode').Value, 0, ...
                'the GPU checkbox is cleared for a CPU launch');
        end

        function labels_name_their_settings_without_set(test_case)
            % Each caption names what its control sets, without a 'Set ' in front of it,
            % left of its control, level with its middle, in both modes: 'Colours' on the
            % colourmap menu, 'Levels' and 'Resolution', and 'Zoom x' in explore mode or
            % 'Seconds' in movie mode; the colour-mode menu has none of its own, and
            % there is no 'Colourmap' caption.
            fig = start_gui(test_case);
            texts = findall(fig, 'Type', 'text', 'Tag', 'row_caption');
            test_case.verifyNumElements(texts, 5, 'five captions');
            for text = cellstr(get(texts, 'String'))'
                test_case.verifyFalse(startsWith(text{1}, 'Set'), ...
                    sprintf('the label "%s" starts with "Set"', text{1}));
            end
            test_case.verifyEmpty(caption_named(fig, 'Colourmap'), 'no "Colourmap"');
            % {mode, the label shown in that mode only, the one hidden}
            zoom_caption = ['Zoom ', char(215)];
            shown = {'Explore', zoom_caption, 'Seconds'; 'Movie', 'Seconds', zoom_caption};
            named = {'Colours', 'set_color_map'; 'Levels', 'enter_color_levels'; ...
                'Resolution', 'set_resolution'; zoom_caption, 'set_zoom_factor'; ...
                'Seconds', 'set_movie_time'};
            mode_menu = find_control(fig, 'set_color_mode');
            for row = shown'
                [app_mode, mode_label, hidden] = row{:};
                switch_mode(fig, app_mode);
                drawnow
                for text = {'Colours', 'Levels', 'Resolution', mode_label}
                    label = caption_named(fig, text{1});
                    test_case.assertSize(label, [1, 1], sprintf('one "%s" label', text{1}));
                    test_case.verifyEqual(char(label.Visible), 'on', ...
                        sprintf('%s: "%s" shown', app_mode, text{1}));
                    control = find_control(fig, named{strcmp(named(:, 1), text{1}), 2});
                    verify_caption_left_of(test_case, label, control, ...
                        sprintf('%s: "%s"', app_mode, text{1}));
                    test_case.verifyNotEqual(label.Position(1) + label.UserData + 5, ...
                        mode_menu.Position(1), ...
                        sprintf('%s: "%s" is not the colour-mode menu''s', app_mode, text{1}));
                end
                label = caption_named(fig, hidden);
                test_case.verifyEqual(char(label.Visible), 'off', ...
                    sprintf('%s: "%s" hidden', app_mode, hidden));
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
        end

        function zoom_movie_button_switches_modes_both_ways(test_case)
            % One toggle button with a movie-camera icon, tooltip 'Zoom movie', in the
            % button group at the left, before the GPU checkbox, just right of the
            % screenshot button,
            % in place of the Explore / Movie radio buttons: released at launch, in
            % explore mode; pressed, drawn white on the accent blue, movie mode, with the
            % movie controls and 'Make Movie' shown and no click callback; released
            % again, explore mode as at launch, drawn as at launch; and again, both ways.
            [fig, state] = start_gui(test_case);
            toggle = find_control(fig, 'set_app_mode');
            test_case.verifyEqual(toggle.Style, 'togglebutton', 'a toggle button');
            test_case.verifyEqual(toggle.String, '', 'an icon, no text');
            test_case.verifySize(toggle.CData, [24, 24, 3], 'a 24-pixel RGB icon');
            test_case.verifyEqual(char(toggle.TooltipString), 'Zoom movie', 'its tooltip');
            test_case.verifyEqual(toggle.Value, 0, 'released at launch');
            released = {toggle.CData, toggle.BackgroundColor};
            test_case.verifyEqual(state.app_mode, 'explore', 'explore mode at launch');
            test_case.verifyEmpty(findall(fig, 'Style', 'radiobutton'), ...
                'no Explore or Movie button');
            seen = getpixelposition(toggle.Parent);  % its holder, the button as seen
            gpu = getpixelposition(find_control(fig, 'set_gpu_mode'));
            test_case.verifyLessThan(seen(1) + seen(3), gpu(1), 'left of the GPU checkbox');
            camera = getpixelposition(find_control(fig, 'save_screenshot').Parent);
            beside = seen(1) - (camera(1) + camera(3));
            test_case.verifyGreaterThanOrEqual(beside, 0, 'right of the screenshot button');
            test_case.verifyLessThanOrEqual(beside, 8, 'just right of it');
            test_case.verifyLessThan(camera(1) + camera(3), gpu(1), ...
                'the screenshot button left of the GPU checkbox');
            make_movie = find_control(fig, 'make_movie_callback');
            test_case.verifyEqual(make_movie.String, 'Make Movie', 'Make Movie''s label');
            test_case.verifyEmpty(findall(fig, 'Type', 'uicontrol', 'String', 'GO!'), ...
                'no GO! button');
            view_frame = drawn_frame(test_case, fig);
            for round = 1:2
                label = sprintf('press %d', round);
                switch_mode(fig, 'Movie');
                test_case.verifyEqual(state.app_mode, 'movie', [label, ': movie mode']);
                test_case.verifyNotEqual(toggle.BackgroundColor, released{2}, ...
                    [label, ': drawn pressed, another background']);
                test_case.verifyNotEqual(toggle.CData, released{1}, ...
                    [label, ': drawn pressed, another icon']);
                test_case.verifyEqual(char(make_movie.Visible), 'on', ...
                    [label, ': Make Movie shown']);
                click_middle(fig);  % no click zoom: the same frame, below
                test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                    [label, ': the same frame']);

                label = sprintf('release %d', round);
                switch_mode(fig, 'Explore');
                drawnow  % let the switch of mode finish drawing
                test_case.verifyEqual(state.app_mode, 'explore', [label, ': explore mode']);
                test_case.verifyEqual({toggle.CData, toggle.BackgroundColor}, released, ...
                    [label, ': drawn released again']);
                test_case.verifyEqual(char(make_movie.Visible), 'off', ...
                    [label, ': Make Movie hidden']);
                test_case.verifyNotEmpty(fig.WindowButtonDownFcn, [label, ': click zoom']);
                test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), view_frame), ...
                    [label, ': the same frame']);
            end
        end

        function make_movie_zooms_from_the_whole_set_to_the_view(test_case)
            % The movie's first frame is the whole set, 5 wide, and its last as wide as
            % the view, at its centre; automatic, it lasts 1 s per decade, at least 2 s,
            % and a movie_seconds input wins. A launch width wider than 5 is the first
            % frame's instead. The view is read when Make Movie is pressed, not when Zoom
            % Movie was: a view changed after the toggle, here a slight zoom elsewhere, is
            % the movie's last frame, compared with that view as SHOW_FRAME draws it, to
            % within the movie's supersampling. A view no narrower than the first frame,
            % the whole set at launch, gives no zoom: a note over the frame in the launch
            % hint's look, tagged movie_note, a line printed, no save dialog and no
            % movie. WRITE_MOVIE and UIPUTFILE are temporary ones first on the path,
            % which record what Make Movie hands them and write nothing.
            [~, movie_warning] = temporary_movie_folder(test_case, 'zoom');
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'write_movie.m'), 'w');
            fprintf(file, ['function [file_path, frames_written] = write_movie(', ...
                'file_name, frame_rate, n_frames, render_frame, varargin)\n', ...
                'setappdata(groot, ''test_write_movie_inputs'', ', ...
                '{file_name, frame_rate, n_frames, render_frame});\n', ...
                'file_path = file_name;\nframes_written = n_frames;\nend\n']);
            fclose(file);
            file = fopen(fullfile(shadow.Folder, 'uiputfile.m'), 'w');
            fprintf(file, ['function [name, folder] = uiputfile(varargin)\n', ...
                'setappdata(groot, ''test_uiputfile_inputs'', varargin);\n', ...
                'name = 0;\nfolder = 0;\nend\n']);
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            test_case.addTeardown(@() rmappdata_if_set(groot, {'test_write_movie_inputs', ...
                'test_uiputfile_inputs'}));
            % {inputs, first width, frames}: 4.3 decades, 4.3 s; 0.5 decades, 2 s; a
            % movie_seconds input of 1 s; a launch width of 8, then zoomed into 0.08
            cases = {{'width', 2.5e-4}, 5, 129; {'width', 1.58}, 5, 60; ...
                {'width', 2.5e-4, 'movie_seconds', 1}, 5, 30; {'width', 8}, 8, 60};
            for k = 1:size(cases, 1)
                [inputs, first_width, frames] = cases{k, :};
                [fig, state] = start_gui(test_case, 'resolution', [60, 40], ...
                    'movie_file', 'zoom', inputs{:});
                label = sprintf('case %d', k);
                if k == 4
                    state.width = 0.08;  % zoomed in two decades from the launch width
                end
                test_case.verifyEqual(state.movie_start_width, first_width, label);
                switch_mode(fig, 'Movie');
                rmappdata_if_set(groot, {'test_write_movie_inputs'});
                fire_capturing_output(test_case, fig, ...
                    find_control(fig, 'make_movie_callback'), movie_warning);
                inputs = getappdata(groot, 'test_write_movie_inputs');
                test_case.assertNotEmpty(inputs, [label, ': a movie']);
                test_case.verifyEqual(inputs{3}, frames, [label, ': frames']);
                widths = movie_widths(first_width, log10(first_width / state.width), ...
                    frames / 30, 30);
                test_case.verifyEqual(widths([1, end]), [first_width, state.width], ...
                    'RelTol', 1e-12, [label, ': from the whole set to the view']);
            end

            % the view at the press, changed after the toggle: a slight zoom elsewhere
            [fig, state] = start_gui(test_case, 'resolution', [60, 40], ...
                'movie_file', 'zoom', 'cmap_name', 'jet');
            switch_mode(fig, 'Movie');
            state.center = complex(-0.75, 0.1);
            state.width = 2;
            rmappdata_if_set(groot, {'test_write_movie_inputs'});
            fire_capturing_output(test_case, fig, find_control(fig, 'make_movie_callback'), ...
                movie_warning);
            inputs = getappdata(groot, 'test_write_movie_inputs');
            test_case.assertNotEmpty(inputs, 'a slight zoom: a movie');
            [n_frames, render_frame] = inputs{3:4};
            test_case.verifyEqual(n_frames, 60, 'a slight zoom: the automatic 2 s');
            last = im2frame(render_frame(n_frames));
            last = double(last.cdata) / 255;
            shown = @(centre) double(shown_frame(frame_values(2, centre, ...
                state.resolution, state.depth_levels, state.colour_mode, ...
                state.computation_mode, [], state.max_search_depth), state.cmap_name)) / 255;
            near_view = mean(abs(last - shown(state.center)), 'all');
            test_case.verifyLessThan(near_view, 0.05, ...
                'the last frame is the view at the press');
            defaults = launch_defaults();
            test_case.verifyLessThan(near_view, mean(abs(last - shown(defaults.center)), ...
                'all'), 'the last frame at the view''s centre at the press, not the launch''s');

            % the launch view, the whole set: no zoom, a note, no dialog, no movie
            for movie_file = {'zoom', ''}
                [fig, state] = start_gui(test_case, 'movie_file', movie_file{1});
                switch_mode(fig, 'Movie');
                rmappdata_if_set(groot, {'test_write_movie_inputs', 'test_uiputfile_inputs'});
                printed = fire_capturing_output(test_case, fig, ...
                    find_control(fig, 'make_movie_callback'), '');
                label = sprintf('the launch view, movie_file ''%s''', movie_file{1});
                test_case.verifySubstring(printed, 'zoom in first', label);
                note = findall(fig, 'Tag', 'movie_note', 'Type', 'text');
                test_case.assertSize(note, [1, 1], [label, ': a note']);
                test_case.verifySubstring(strjoin(cellstr(note.String), ' '), ...
                    'Zoom in first: the movie zooms from the whole set to the current view', ...
                    label);
                test_case.verifyFalse(isappdata(groot, 'test_uiputfile_inputs'), ...
                    [label, ': no save dialog']);
                test_case.verifyFalse(isappdata(groot, 'test_write_movie_inputs'), ...
                    [label, ': no movie']);
                test_case.verifyEqual(state.width, 5, [label, ': the view left alone']);
            end
        end

        function screenshot_saves_the_frame_as_shown(test_case)
            % The camera button saves the frame on screen, coloured as it is drawn, at
            % frame resolution, as the next numbered PNG in the screenshot folder, which
            % it makes if need be, relative to the current folder; it never overwrites a
            % file, and prints the path. The default folder is screenshots in the current
            % folder at the time of the click.
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            [fig, state] = start_gui(test_case, 'resolution', [60, 40], ...
                'screenshot_folder', 'shots', 'cmap_name', 'jet');
            camera = find_control(fig, 'save_screenshot');
            test_case.verifyEqual(camera.String, '', 'an icon, no text');
            test_case.verifySize(camera.CData, [24, 24, 3], 'a 24-pixel RGB icon');
            test_case.verifyFalse(isfolder('shots'), 'no folder before the first click');
            printed = fire_capturing_output(test_case, fig, camera, '');
            first = fullfile(pwd, 'shots', 'screenshot_001.png');
            test_case.verifySubstring(printed, sprintf('Screenshot saved to %s', first), ...
                'the path printed');
            test_case.assertTrue(isfile(first), 'the folder made, the first file written');
            shot = imread(first);
            drawn = im2frame(depth_to_rgb(state.depth_map, state.cmap));
            test_case.verifyEqual(shot, drawn.cdata, ...
                'the frame, as coloured on screen, at frame resolution, as a movie frame');
            test_case.verifyEqual(shot, shown_frame(state.depth_map, state.cmap_name), ...
                'the frame as it is drawn, read back from the screen');

            % numbering: one past the highest, never overwriting, other files ignored
            fire_capturing_output(test_case, fig, camera, '');
            test_case.verifyTrue(isfile(fullfile('shots', 'screenshot_002.png')), 'the second');
            copyfile(first, fullfile('shots', 'screenshot_041.png'));
            fclose(fopen(fullfile('shots', 'screenshot_99x.png'), 'w'));
            listing_before = dir(fullfile('shots', 'screenshot_041.png'));
            switch_mode(fig, 'Movie');  % in movie mode too
            fire_capturing_output(test_case, fig, camera, '');
            test_case.verifyTrue(isfile(fullfile('shots', 'screenshot_042.png')), ...
                'one past the highest number');
            test_case.verifyEqual(dir(fullfile('shots', 'screenshot_041.png')).bytes, ...
                listing_before.bytes, 'the highest is left as it was');
            test_case.verifyNumElements(dir(fullfile('shots', '*.png')), 5, 'five files');
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing

            % the default folder: screenshots, here
            fig = start_gui(test_case, 'resolution', [60, 40]);
            fire_capturing_output(test_case, fig, find_control(fig, 'save_screenshot'), '');
            test_case.verifyTrue(isfile(fullfile(pwd, 'screenshots', 'screenshot_001.png')), ...
                'the default folder, screenshots in the current folder');
        end

        function two_windows_keep_their_own_views(test_case)
            % Each window has a state of its own (O2.2): a click, a mouse move, a colour
            % switch or a colormap in one window, each fired with the other window as the
            % current figure, must change nothing the other holds or shows.
            [fig_a, state_a] = start_gui(test_case);
            [fig_b, state_b] = start_gui(test_case);
            test_case.verifyNotSameHandle(state_a, state_b, 'one state per window');
            b_at_launch = window_view(test_case, fig_b);

            set(groot, 'CurrentFigure', fig_b);
            check_click_zooms(test_case, fig_a, 'window A, B current');
            set(groot, 'CurrentFigure', fig_b);
            move_pointer(fig_a, [0.7, 0.2]);
            rectangle_a = state_a.zoom_rect.Position;
            test_case.verifyEqual(rectangle_a(1:2) + rectangle_a(3:4) / 2, ...
                state_a.frame_axes.CurrentPoint(1, 1:2), 'AbsTol', 1e-9, ...
                'window A: its zoom rectangle follows its pointer');
            choose_colour_scale(fig_a, 'Layered');
            menu = find_control(fig_a, 'set_color_map');
            menu.Value = find(strcmp(menu.String, 'Jet'));
            set(groot, 'CurrentFigure', fig_b);
            callback = menu.Callback;
            callback(menu, []);
            test_case.verifyEqual(state_a.cmap_name, 'jet', 'window A: its colormap');
            test_case.verifyEqual(fig_a.Colormap, state_a.cmap, 'window A: drawn in Jet');
            test_case.verifyEqual(state_a.colour_mode, 'layered', 'window A: layered');
            test_case.verifyTrue(isequaln(window_view(test_case, fig_b), b_at_launch), ...
                'window B is as it was at launch after all that in window A');

            a_now = window_view(test_case, fig_a);
            set(groot, 'CurrentFigure', fig_a);
            check_click_zooms(test_case, fig_b, 'window B, A current');
            set(groot, 'CurrentFigure', fig_a);
            move_pointer(fig_b, [0.2, 0.5]);
            test_case.verifyTrue(isequaln(window_view(test_case, fig_a), a_now), ...
                'window A is as it was after a click and a move in window B');
            test_case.verifyNotEqual(state_b.center, b_at_launch.center, ...
                'window B: its own click moved its centre');
        end

        function flat_buttons_stay_clipped_once_drawn(test_case)
            % Once the window is drawn, and in both modes, every button must still reach
            % 2 pixels past its holder on every side, so the holder clips its border
            % away (FLAT_BUTTON), and the holder must be its whole size, as laid out.
            % Most tests measure a window never drawn; the Colours group they replaced
            % shrank once drawn (B2.36).
            fig = start_gui(test_case);
            fig.Visible = 'on';
            drawnow
            for app_mode = {'Movie', 'Explore'}
                switch_mode(fig, app_mode{1});
                drawnow
                buttons = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
                buttons = buttons(ismember(get(buttons, 'Style'), {'pushbutton', 'togglebutton'}));
                test_case.verifyNotEmpty(buttons, 'buttons on screen');
                for button = buttons'
                    seen = getpixelposition(button.Parent, true);
                    box = getpixelposition(button, true);
                    name = sprintf('%s: %s', app_mode{1}, control_name(button));
                    test_case.verifyEqual(box, seen + [-2, -2, 4, 4], ...
                        [name, ', drawn: 2 pixels past its holder on every side']);
                end
            end
        end

        function window_is_sized_by_the_menu(test_case)
            % The resolution menu resizes the window, drawn on screen, and lays it out:
            % the figure is the frame, the dock over it, and stays resizable by hand,
            % which no longer needs Resize 'off' (B2.37), and the resize settles with no
            % second redraw. Every launch checks Resize in start_gui; this the menu.
            fig = start_gui(test_case);
            fig.Visible = 'on';
            drawnow
            menu = find_control(fig, 'set_resolution');
            launch_entry = menu.Value;
            for k = [find(strcmp(menu.String, '352x240')), launch_entry]
                label = menu.String{k};
                menu.Value = k;
                warning_id = fire_capturing_warning(fig, menu);
                drawnow
                test_case.verifyEqual(warning_id, '', [label, ': fits the screen']);
                test_case.verifyEqual(char(fig.Resize), 'on', ...
                    [label, ': still resizable by hand']);
                before = state_resolution(fig);
                await_resize(fig);
                test_case.verifyEqual(state_resolution(fig), before, ...
                    [label, ': the menu''s own resize is not taken for one by hand']);
                state = window_state(fig);
                dock = dock_box(fig);
                window = getpixelposition(fig);
                verify_dock_below(test_case, window(4) - state.resolution(2), dock(4), ...
                    state.resolution(2), label);
                test_case.verifyEqual(window(3), state.resolution(1), 'AbsTol', 1e-6, ...
                    [label, ': as wide as the frame']);
                verify_frame_fits_figure(test_case, fig, label, warning_id);
            end
        end

        function launch_window_drawn_smaller_gets_its_size_back(test_case)
            % The first window MATLAB shows in a session sometimes keeps the outer edge
            % it was sized with, from assumed borders, and reads 10 by 7 pixels smaller
            % for good once drawn. The launch must then give it back the size it asked
            % for, so that the frame is shown one pixel per pixel (B2.38). A test session
            % has already shown figures, so the moment is made here: a root default
            % CreateFcn, restored when the test ends, makes the new window read smaller
            % as soon as it is made visible. start_gui then checks the layout.
            old_create = get(groot, 'DefaultFigureCreateFcn');
            test_case.addTeardown(@set, groot, 'DefaultFigureCreateFcn', old_create);
            set(groot, 'DefaultFigureCreateFcn', @read_smaller_when_shown);
            fig = start_gui(test_case);
            test_case.assertTrue(isappdata(fig, 'asked_position'), ...
                'the launch window read smaller when shown');
            units = fig.Units;
            fig.Units = 'pixels';
            test_case.verifyEqual(fig.Position, getappdata(fig, 'asked_position'), ...
                'AbsTol', 1e-6, 'the launch window is back where and as big as it asked');
            fig.Units = units;
        end

        function launch_defaults_are_the_former_launch_values(test_case)
            % With no inputs the GUI launches as it did before they were inputs (O2.4),
            % except on the GPU where one is usable, and passing every default
            % explicitly changes nothing.
            [fig, state] = start_gui(test_case);
            defaults = launch_defaults();
            for name = fieldnames(defaults)'
                test_case.verifyEqual(state.(name{1}), defaults.(name{1}), ...
                    [name{1}, ' at launch']);
            end
            test_case.verifyEqual(state.zoom_rect_size, 0.1 * [1100, 600], 'zoom_rect_size');
            arguments_list = [fieldnames(defaults), struct2cell(defaults)]';
            [fig_explicit, state_explicit] = start_gui(test_case, arguments_list{:});
            for name = [fieldnames(defaults); {'zoom_rect_size'}]'
                test_case.verifyEqual(state_explicit.(name{1}), state.(name{1}), ...
                    [name{1}, ': every default given explicitly']);
            end
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig_explicit), ...
                drawn_frame(test_case, fig)), 'the same frame with every default given');
        end

        function launch_inputs_set_the_view_and_the_controls(test_case)
            % Every input is taken, shown by its control, and drawn: the frame is
            % generate_frame's for those values, a resolution not on the menu becomes an
            % entry of its own, in order, and a click zooms by zoom_rect_frac (O2.4).
            % Names match in any case, a column resolution and text as a string are
            % taken, and everything is stored as double, or lower-case char.
            center = -0.75 + 0.1i;
            [fig, state, launch_warning] = start_gui(test_case, 'Center', center, ...
                'Width', 0.5, 'Resolution', [500; 500], 'depth_levels', int32(30), ...
                'zoom_rect_frac', 0.2, 'colour_mode', "Layered", 'cmap_name', "Jet", ...
                'computation_mode', 'CPU', 'max_search_depth', 5000, ...
                'movie_seconds', 4, 'movie_file', "clip.mov", 'screenshot_folder', "shots");
            test_case.verifyEqual(launch_warning, '', 'no warning at launch');
            expected = struct('center', center, 'width', 0.5, 'resolution', [500, 500], ...
                'depth_levels', 30, 'zoom_rect_frac', 0.2, 'zoom_rect_size', [100, 100], ...
                'colour_mode', 'layered', 'cmap_name', 'jet', 'computation_mode', 'cpu', ...
                'max_search_depth', 5000, 'screenshot_folder', 'shots', 'movie_seconds', 4, ...
                'movie_file', 'clip.mov', 'app_mode', 'explore');
            for name = fieldnames(expected)'
                test_case.verifyEqual(state.(name{1}), expected.(name{1}), name{1});
            end
            test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), ...
                frame_values(0.5, center, [500, 500], 30, 'layered', 'cpu', [], 5000)), ...
                'the first frame is frame_values''s for the inputs');
            test_case.verifyTrue(isequaln(state.depth_map, drawn_frame(test_case, fig)), ...
                'depth_map is the frame on screen');

            menu = find_control(fig, 'set_resolution');
            test_case.verifyEqual(menu.String, compose('%dx%d', [1920, 1080; 1280, 720; ...
                1100, 600; 858, 480; 500, 500; 480, 360; 352, 240]), ...
                'the launch resolution is an entry, in order');
            test_case.verifyEqual(menu.String{menu.Value}, '500x500', 'and is selected');
            colormaps = find_control(fig, 'set_color_map');
            test_case.verifyEqual(colormaps.String{colormaps.Value}, 'Jet', 'colormap menu');
            test_case.verifyEqual(fig.Colormap, escape_colormap('jet', ...
                colour_scale(state.depth_map)), 'drawn in Jet');
            boxes = {'enter_color_levels', '30'; 'set_movie_time', '4'};
            for row = boxes'
                box = find_control(fig, row{1});
                test_case.verifyEqual(box.String, row{2}, row{1});
            end
            test_case.verifyEqual(find_control(fig, 'set_color_mode').Value, 2, 'Layered');
            test_case.verifyEqual(find_control(fig, 'set_app_mode').Value, 0, ...
                'Zoom Movie released');
            gpu_box = find_control(fig, 'set_gpu_mode');
            test_case.verifyEqual(gpu_box.Value, 0, 'GPU checkbox');
            verify_row_layout(test_case, fig, 'launched at 500x500');

            % a click zooms by the input's fraction; the menu leaves the entry and comes back
            check_click_zooms(test_case, fig, 'launched at 500x500');
            for entry = {'1100x600', '500x500'}
                menu.Value = find(strcmp(menu.String, entry{1}));
                test_case.verifyEqual(fire_capturing_warning(fig, menu), '', entry{1});
                test_case.verifyEqual(state.resolution, sscanf(entry{1}, '%dx%d')', entry{1});
                test_case.verifyEqual(state.zoom_rect_size, 0.2 * state.resolution, ...
                    [entry{1}, ': zoom_rect_size']);
                verify_drawn_frame(test_case, fig, entry{1});
            end
        end

        function launch_resolution_bigger_than_the_screen_is_fitted(test_case)
            % A launch frame the screen cannot hold is computed at full size and shown
            % scaled down, with the resolution menu's warning, every control on the
            % figure (O2.4).
            screen = get(groot, 'ScreenSize');
            resolution = screen(3:4) + [100, 100];
            [fig, state, launch_warning] = start_gui(test_case, 'resolution', resolution);
            label = sprintf('launched at %dx%d', resolution);
            test_case.verifyEqual(launch_warning, 'mandelbrot:frame_exceeds_screen', label);
            test_case.verifyEqual(state.resolution, resolution, label);
            test_case.verifySize(drawn_frame(test_case, fig), flip(resolution), ...
                [label, ': computed at full size']);
            verify_drawn_frame(test_case, fig, label);
            verify_frame_fits_figure(test_case, fig, label, launch_warning);
            menu = find_control(fig, 'set_resolution');
            test_case.verifyEqual(menu.String{menu.Value}, sprintf('%dx%d', resolution), ...
                [label, ': the menu entry']);
            test_case.verifyEqual(menu.Value, 1, [label, ': the widest entry comes first']);
        end

        function launch_inputs_are_checked(test_case)
            % A value that breaks its input's rule is refused by the arguments block, with
            % the argument's name first in the message, and no window opens (O2.4).
            bad = {
                'center', NaN, 'center_parts:invalid'
                'center', 'a', 'center_parts:invalid'
                'center', '1 + 2', 'center_parts:invalid'
                'center', [1, 2], 'center_parts:invalid'
                'width', 0, 'MATLAB:validators:mustBeGreaterThanOrEqual'
                'width', 1e-291, 'MATLAB:validators:mustBeGreaterThanOrEqual'
                'width', Inf, 'MATLAB:validators:mustBeFinite'
                'width', 1i, 'MATLAB:validators:mustBeReal'
                'resolution', [1100, 600.5], 'MATLAB:validators:mustBeInteger'
                'resolution', [0, 600], 'MATLAB:validators:mustBePositive'
                'resolution', [1100, 600, 3], 'MATLAB:validation:IncompatibleSize'
                'resolution', '11', 'MATLAB:validators:mustBeNumeric'
                'depth_levels', 0, 'MATLAB:validators:mustBePositive'
                'depth_levels', 2.5, 'MATLAB:validators:mustBeInteger'
                'depth_levels', Inf, 'MATLAB:validators:mustBeInteger'
                'zoom_rect_frac', 0, 'MATLAB:validators:mustBeGreaterThan'
                'zoom_rect_frac', 1, 'MATLAB:validators:mustBeLessThan'
                'colour_mode', 'bright', 'mandelbrot:invalid_colour_mode'
                'colour_mode', 1, 'mandelbrot:invalid_colour_mode'
                'colour_mode', {'smooth'}, 'mandelbrot:invalid_colour_mode'
                'cmap_name', 'parula', 'mandelbrot:invalid_colormap'
                'cmap_name', 3, 'mandelbrot:invalid_colormap'
                'computation_mode', 'tpu', 'mandelbrot:invalid_computation_mode'
                'computation_mode', {'cpu'}, 'mandelbrot:invalid_computation_mode'
                'max_search_depth', 0, 'mandelbrot:invalid_max_depth'
                'max_search_depth', 1.5, 'mandelbrot:invalid_max_depth'
                'max_search_depth', Inf, 'mandelbrot:invalid_max_depth'
                'max_search_depth', 'abc', 'mandelbrot:invalid_max_depth'
                'movie_seconds', 0.04, 'mandelbrot:invalid_movie_time'
                'movie_seconds', 'abc', 'mandelbrot:invalid_movie_time'
                'movie_seconds', [1, 2], 'mandelbrot:invalid_movie_time'
                'movie_seconds', -1, 'mandelbrot:invalid_movie_time'
                'movie_file', 3, 'MATLAB:validators:mustBeTextScalar'
                'movie_file', ["a", "b"], 'MATLAB:validators:mustBeTextScalar'
                'screenshot_folder', 3, 'MATLAB:validators:mustBeTextScalar'};
            old_figures = findall(groot, 'Type', 'figure');
            test_case.addTeardown(@close_new_figures, old_figures);
            for row = bad'
                [name, value, error_id] = row{:};
                label = sprintf('%s = %s', name, strtrim(evalc('disp(value)')));
                [identifier, message] = launch_error(name, value);
                test_case.verifyEqual(identifier, error_id, label);
                test_case.verifyTrue(startsWith(message, ...
                    sprintf('Invalid value for ''%s'' argument. ', name)), ...
                    sprintf('%s: the message names the argument: "%s"', label, message));
            end
            identifier = launch_error('bogus_name', 1);
            test_case.verifyEqual(identifier, 'MATLAB:TooManyInputs', 'an unknown name');
            identifier = launch_error('zoom_exponent', 2);  % went with the zoom-level box
            test_case.verifyEqual(identifier, 'MATLAB:TooManyInputs', 'an unknown name');
            identifier = launch_error('width');
            test_case.verifyEqual(identifier, 'MATLAB:TooManyInputs', 'a name with no value');
            new_figures = findall(groot, 'Type', 'figure');
            test_case.verifyEmpty(new_figures(~ismember(new_figures, old_figures)), ...
                'no window opened');
        end

        function zoom_menu_sets_the_zoom_factor(test_case)
            % The zoom menu, captioned 'Zoom x' with a multiplication sign, offers 2, 4,
            % 10 and 100, with 10 selected at launch, the default zoom_rect_frac of 0.1.
            % An entry sets zoom_rect_frac to 1 / it, and the rectangle's size, at once,
            % at the pointer, without recomputing the frame, and a click then zooms by it.
            % An entry outside the list is refused. A launch zoom_rect_frac off the list is
            % an entry of its own, in order, selected, and the row is still laid out.
            [fig, state] = start_gui(test_case);
            menu = find_control(fig, 'set_zoom_factor');
            test_case.verifyEqual(menu.String, {'2'; '4'; '10'; '100'}, 'the entries');
            test_case.verifyEqual(menu.String{menu.Value}, '10', '10 selected at launch');
            test_case.verifyNotEmpty(menu.TooltipString, 'a tooltip');
            label = caption_named(fig, ['Zoom ', char(215)]);
            test_case.verifySize(label, [1, 1], 'one ''Zoom x'' caption');
            move_pointer(fig, [0.4, 0.5]);
            images = findall(fig, 'Type', 'image');
            for entry = {'4', 0.25; '100', 0.01; '2', 0.5}'
                [text, fraction] = entry{:};
                menu.Value = find(strcmp(menu.String, text));
                fire(test_case, fig, menu, '');
                test_case.verifyEqual(state.zoom_rect_frac, fraction, [text, ': the fraction']);
                test_case.verifyEqual(state.zoom_rect_size, fraction * state.resolution, ...
                    [text, ': zoom_rect_size']);
                pixel = fig.CurrentAxes.CurrentPoint(1, 1:2);
                test_case.verifyEqual(state.zoom_rect.Position, ...
                    [pixel - state.zoom_rect_size / 2, state.zoom_rect_size], 'AbsTol', 1e-9, ...
                    [text, ': the rectangle, at once, at the pointer']);
                test_case.verifyEqual(findall(fig, 'Type', 'image'), images, ...
                    [text, ': the frame is not redrawn']);
            end
            check_click_zooms(test_case, fig, 'zoom factor 2');
            menu.Value = 9;  % only code can choose this
            fire(test_case, fig, menu, 'mandelbrot:invalid_zoom');
            test_case.verifyEqual(state.zoom_rect_frac, 0.5, 'kept after a bad entry');
            test_case.verifyEqual(menu.String{menu.Value}, '2', 'the menu back on 2');

            % a launch fraction off the list: an entry of its own, in order
            [fig, state] = start_gui(test_case, 'zoom_rect_frac', 0.2);
            menu = find_control(fig, 'set_zoom_factor');
            test_case.verifyEqual(menu.String, {'2'; '4'; '5'; '10'; '100'}, ...
                'a launch zoom_rect_frac of 0.2 adds 5');
            test_case.verifyEqual(menu.String{menu.Value}, '5', '5 selected');
            for entry = {'10', 0.1; '5', 0.2}'
                menu.Value = find(strcmp(menu.String, entry{1}));
                fire(test_case, fig, menu, '');
                test_case.verifyEqual(state.zoom_rect_frac, entry{2}, entry{1});
            end
            fig = start_gui(test_case, 'zoom_rect_frac', 0.3);
            menu = find_control(fig, 'set_zoom_factor');
            test_case.verifyEqual(menu.String{menu.Value}, '3.333', ...
                'a launch zoom_rect_frac of 0.3, to 4 digits');
            verify_row_layout(test_case, fig, 'zoom factor 3.333');
        end

        function home_button_goes_back_to_the_whole_set(test_case)
            % A button with a house icon, tooltip 'Whole set', at the left end of the dock,
            % 8 pixels in, goes back to the default launch view, the centre a double, from
            % a deep view whose centre is text and from a clicked one, and redraws; a
            % compute that fails leaves the window as it was (B2.39). Its icon is the
            % light grey of the other icons, the camera's, in both modes. In movie mode
            % it works too: it releases Zoom Movie, every control as releasing it leaves
            % them, and goes to the whole set in explore mode, clicks zooming again.
            [fig, state] = start_gui(test_case, 'resolution', [400, 240], 'width', 1e-20, ...
                'center', deep_center());
            test_case.assertClass(state.center, 'string', 'a deep launch keeps its text');
            home = find_control(fig, 'go_home');
            test_case.verifyEqual(home.String, '', 'an icon, no text');
            test_case.verifySize(home.CData, [24, 24, 3], 'a 24-pixel RGB icon');
            test_case.verifyEqual(char(home.TooltipString), 'Whole set', 'its tooltip');
            seen = getpixelposition(home.Parent);  % its holder, the button as seen
            dock = dock_box(fig);
            test_case.verifyEqual(seen(1), dock(1) + 8, 'AbsTol', 1e-6, ...
                'at the left end of the dock, 8 pixels in');
            others = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
            others = others(arrayfun(@(h) h.Parent == fig && h.Position(2) < seen(2) + ...
                seen(4) && h.Position(2) + h.Position(4) > seen(2), others));
            test_case.verifyTrue(all(arrayfun(@(h) h.Position(1) > seen(1), others)), ...
                'the leftmost control on its line');
            icon = home.CData;
            defaults = launch_defaults();
            fire(test_case, fig, home, '');
            test_case.verifyEqual(state.center, defaults.center, 'the whole set''s centre');
            test_case.verifyClass(state.center, 'double', 'a double again');
            test_case.verifyEqual(state.width, defaults.width, 'the whole set''s width');
            verify_drawn_frame(test_case, fig, 'home from a deep view');

            check_click_zooms(test_case, fig, 'before home');
            before = whole_window(test_case, fig);
            callback = home.Callback;
            verify_fails_in_generate_frame(test_case, @() callback(home, []), 'home');
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window after a failed home');
            fire(test_case, fig, home, '');
            test_case.verifyEqual([state.center, state.width], ...
                [defaults.center, defaults.width], 'home from a clicked view');
            verify_drawn_frame(test_case, fig, 'home from a clicked view');

            theme = panel_theme();
            test_case.verifyEqual(icon, button_icon('home', theme.icon, theme.field), ...
                'its icon in the other icons'' light grey on its tile');
            camera = find_control(fig, 'save_screenshot');
            test_case.verifyEqual(max(icon, [], 'all'), max(camera.CData, [], 'all'), ...
                'as bright as the camera icon');

            % movie mode, the controls as Explore leaves them noted first
            controls = findall(fig, 'Type', 'uicontrol');
            plain = false(size(controls));
            switch_mode(fig, 'Movie');
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            released = control_states(controls, plain);
            check_click_zooms(test_case, fig, 'before home in movie mode');
            switch_mode(fig, 'Movie');
            test_case.verifyEqual(char(home.Enable), 'on', 'active in movie mode');
            test_case.verifyEqual(home.CData, icon, 'as bright in movie mode');
            fire(test_case, fig, home, '');
            drawnow
            test_case.verifyEqual(state.app_mode, 'explore', 'home leaves movie mode');
            test_case.verifyEqual(find_control(fig, 'set_app_mode').Value, 0, ...
                'Zoom Movie released');
            test_case.verifyEqual(control_states(controls, plain), released, ...
                'every control as releasing Zoom Movie leaves it');
            test_case.verifyEqual([state.center, state.width], ...
                [defaults.center, defaults.width], 'home from movie mode');
            verify_drawn_frame(test_case, fig, 'home from movie mode');
            check_click_zooms(test_case, fig, 'after home from movie mode');
        end

        function gpu_checkbox_names_the_gpu(test_case)
            % With a usable GPU the checkbox reads 'Use GPU (<short name>)', with no
            % caption, its full name in the tooltip, and is wide enough for it
            % (verify_row_layout).
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            fig = start_gui(test_case);
            device = gpuDevice();
            box = find_control(fig, 'set_gpu_mode');
            full_label = sprintf('Use GPU (%s)', gpu_short_name(device.Name));
            shown = box.String;
            if endsWith(shown, [char(8230), ')'])  % a long name, cut short to fit
                test_case.verifyTrue(startsWith(full_label, shown(1:end - 2)), ...
                    'the label names the GPU, cut short');
            else
                test_case.verifyEqual(shown, full_label, 'the label names the GPU');
            end
            test_case.verifyLessThanOrEqual(box.Position(3), 170, 'at most 170 wide');
            caption = findall(fig, 'Type', 'uicontrol', 'Style', 'text', 'String', 'GPU');
            test_case.verifyEmpty(caption, 'no caption above it');
            test_case.verifySubstring(char(box.TooltipString), char(device.Name), ...
                'the tooltip gives its full name');
            verify_row_layout(test_case, fig, 'the GPU named');
        end

        function long_gpu_name_is_cut_to_fit(test_case)
            % A GPU name too long for the checkbox's 170 pixels is cut short with an
            % ellipsis, its full name still in the tooltip, played by a temporary
            % gpuDevice first on the path that names a long one.
            test_case.assumeTrue(canUseGPU(), 'No usable GPU (canUseGPU() is false).');
            name = 'NVIDIA GeForce RTX 4090 Laptop GPU Max-Q Design';
            shadow = test_case.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fopen(fullfile(shadow.Folder, 'gpuDevice.m'), 'w');
            fprintf(file, ['function device = gpuDevice()\n', ...
                'device = struct(''Name'', ''%s'');\nend\n'], name);
            fclose(file);
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture(shadow.Folder));
            fig = start_gui(test_case, 'computation_mode', 'cpu', 'resolution', [300, 200]);
            box = find_control(fig, 'set_gpu_mode');
            shown = box.String;
            test_case.verifyEqual(shown(end - 1:end), [char(8230), ')'], ...
                'cut short, with an ellipsis inside the brackets');
            test_case.verifyTrue(startsWith(sprintf('Use GPU (%s)', gpu_short_name(name)), ...
                shown(1:end - 2)), 'the start of the label');
            test_case.verifyLessThanOrEqual(box.Position(3), 170, 'at most 170 wide');
            test_case.verifySubstring(char(box.TooltipString), name, 'the full name');
            verify_row_layout(test_case, fig, 'a long GPU name');
        end

        function row_fits_the_frame_with_no_black_bars(test_case)
            % The window is exactly the frame it shows, with no black beside or below it,
            % in both modes, the dock floating over its bottom: at 1100x600, the default,
            % 1280x720 and 1920x1080 (shown scaled down where the screen cannot hold it,
            % the window then the frame shown) the dock is one line, 36 pixels tall; at
            % 480x360 and 352x240 one line cannot hold it, and it wraps onto more, at
            % 352x240 so many that it goes below the frame (DOCK_BELOW). Every
            % control lies on the dock, none overlaps another, and the scale bar shows
            % its distance (VERIFY_ROW_LAYOUT).
            fig = start_gui(test_case);
            window = getpixelposition(fig);
            test_case.verifyEqual(window(3), 1100, 'AbsTol', 1e-6, ...
                'launch: the window is 1100 wide, the frame''s width');
            menu = find_control(fig, 'set_resolution');
            for entry = {'1100x600', '1280x720', '1920x1080', '858x480', '480x360', '352x240'}
                menu.Value = find(strcmp(menu.String, entry{1}));
                fire_capturing_warning(fig, menu);  % 1920x1080 may not fit the screen
                for app_mode = {'Explore', 'Movie'}
                    switch_mode(fig, app_mode{1});
                    drawnow
                    label = [entry{1}, ', ', app_mode{1}];
                    window = getpixelposition(fig);
                    shown = getpixelposition(fig.CurrentAxes);
                    test_case.verifyEqual(window(3), shown(3), 'AbsTol', 1e-6, ...
                        [label, ': the window is the frame''s width, no black bars']);
                    test_case.verifyEqual(shown(1), 1, 'AbsTol', 1e-6, ...
                        [label, ': the frame at the window''s left edge']);
                    dock = dock_box(fig);
                    if shown(3) >= 1100
                        test_case.verifyEqual(dock(4), 36, [label, ': one line']);
                    elseif shown(3) <= 480
                        test_case.verifyGreaterThan(dock(4), 36, [label, ': wrapped']);
                    end
                    test_case.verifyLessThan(dock(3), window(3), ...
                        [label, ': the dock narrower than the window']);
                    verify_dock_below(test_case, window(4) - shown(4), dock(4), shown(4), ...
                        label);
                    verify_row_layout(test_case, fig, label);
                end
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
        end

        function movie_controls_sit_next_to_the_movie_button(test_case)
            % Pressed, the Zoom Movie button shows Make Movie, then the movie-time box's
            % 'Seconds' caption and the box, just right of it, on its line, at the default
            % 1100x600 and on a narrow frame, 480x360, whose dock wraps, and hides the zoom
            % menu; released, every control, holder, rule, caption, the scale bar and the
            % dock are back where they were before.
            [fig, state] = start_gui(test_case);
            dock_axes = findall(fig, 'Tag', 'dock_axes');
            graphics = [findall(fig, 'Type', 'uicontrol'); ...
                findall(fig, 'Type', 'uipanel'); state.scale_bar; dock_axes];
            captions = findall(fig, 'Type', 'text', 'Tag', 'row_caption');
            where = @() [arrayfun(@(h) getpixelposition(h, true), graphics, ...
                'UniformOutput', false), get(graphics, 'Visible'); ...
                get(captions, 'Position'), get(captions, 'Visible')];
            toggle = find_control(fig, 'set_app_mode');
            zoom_menu = find_control(fig, 'set_zoom_factor');
            make_movie = find_control(fig, 'make_movie_callback');
            seconds = caption_named(fig, 'Seconds');
            movie_controls = [make_movie.Parent, find_control(fig, 'set_movie_time')];
            test_case.assertSize(seconds, [1, 1], 'the "Seconds" caption');
            menu = find_control(fig, 'set_resolution');
            for entry = {'1100x600', '480x360'}
                menu.Value = find(strcmp(menu.String, entry{1}));
                fire(test_case, fig, menu, '');
                before = where();
                for round = 1:2
                    label = sprintf('%s, press %d', entry{1}, round);
                    switch_mode(fig, 'Movie');
                    drawnow
                    seen = getpixelposition(toggle.Parent);  % the button as seen
                    boxes = [cell2mat(arrayfun(@(h) getpixelposition(h, true), ...
                        movie_controls', 'UniformOutput', false)); seconds.Extent];
                    beside = min(boxes(:, 1)) - (seen(1) + seen(3));
                    test_case.verifyGreaterThanOrEqual(beside, 0, ...
                        [label, ': right of the button']);
                    test_case.verifyLessThanOrEqual(beside, 8, [label, ': just right of it']);
                    test_case.verifyEqual(boxes(1, 1), min(boxes(:, 1)), ...
                        [label, ': Make Movie first']);
                    test_case.verifyGreaterThanOrEqual(min(boxes(:, 2)), seen(2) - 6, ...
                        [label, ': on its line']);
                    test_case.verifyLessThanOrEqual(max(boxes(:, 2) + boxes(:, 4)), ...
                        seen(2) + 30, [label, ': on its line']);
                    test_case.verifyEqual(char(zoom_menu.Visible), 'off', ...
                        [label, ': the zoom menu hidden']);
                    verify_row_layout(test_case, fig, label);

                    switch_mode(fig, 'Explore');
                    drawnow  % let the switch of mode finish drawing
                    test_case.verifyEqual(where(), before, sprintf(['%s, release %d: ', ...
                        'every control where it was'], entry{1}, round));
                    test_case.verifyEqual(char(zoom_menu.Visible), 'on', ...
                        sprintf('%s, release %d: the zoom menu shown', entry{1}, round));
                end
            end
        end

        function window_resized_by_hand_takes_the_new_size(test_case)
            % Dragged to an inside of 1300 by 750 pixels, the frame becomes 1300x750,
            % the dock one 36-pixel line over its bottom, at the same centre and width, drawn and
            % laid out with its scale bar, and the menu shows a custom entry, 1300x700;
            % another size replaces that entry; a preset's size selects the preset; a
            % tiny window gives the smallest frame, 320x180, and the window grows back
            % to hold it; and in movie mode the row is laid out for that mode, and the
            % screenshot is the new size.
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            [fig, state] = start_gui(test_case, 'screenshot_folder', 'shots');
            fig.Visible = 'on';
            drawnow
            view_center = state.center;
            view_width = state.width;
            menu = find_control(fig, 'set_resolution');
            menu.Value = find(strcmp(menu.String, '858x480'));
            fire_capturing_warning(fig, menu);
            await_resize(fig);
            preset_window = round(getpixelposition(fig));
            for inside = {[1300, 750], [1000, 650], preset_window(3:4), [100, 100]}
                resize_by_hand(fig, inside{1});
                label = sprintf('resized to %dx%d', inside{1});
                window = getpixelposition(fig);
                if inside{1}(1) >= 320
                    test_case.verifyEqual(state.resolution, inside{1}, ...
                        [label, ': the frame takes the window']);
                    test_case.verifyEqual(window(3:4), inside{1}, 'AbsTol', 1e-6, ...
                        [label, ': the window kept its size']);
                    dock = dock_box(fig);
                    if inside{1}(1) >= 1100
                        test_case.verifyEqual(dock(4), 36, [label, ': one line']);
                    end
                else
                    test_case.verifyEqual(state.resolution, [320, 180], ...
                        [label, ': the smallest frame']);
                    dock = dock_box(fig);
                    test_case.verifyEqual(window(3), 320, 'AbsTol', 1e-6, ...
                        [label, ': the window holds it']);
                    verify_dock_below(test_case, window(4) - 180, dock(4), 180, label);
                end
                test_case.verifyEqual(state.center, view_center, [label, ': centre kept']);
                test_case.verifyEqual(state.width, view_width, [label, ': width kept']);
                test_case.verifyEqual(state.zoom_rect_size, ...
                    state.zoom_rect_frac * state.resolution, [label, ': zoom_rect_size']);
                verify_drawn_frame(test_case, fig, label);
                verify_frame_fits_figure(test_case, fig, label, '');
                verify_row_layout(test_case, fig, label);
                verify_custom_entry(test_case, fig, label);
            end
            test_case.verifyEqual(state_resolution(fig), [320, 180], 'the smallest frame');
            menu.Value = find(strcmp(menu.String, '858x480'));
            fire_capturing_warning(fig, menu);
            await_resize(fig);
            verify_custom_entry(test_case, fig, 'a preset again');
            test_case.verifyEqual(menu.String{menu.Value}, '858x480', 'the preset chosen');
            test_case.verifyTrue(any(strcmp(menu.String, '320x180')), ...
                'the last custom entry kept');

            switch_mode(fig, 'Movie');
            drawnow
            resize_by_hand(fig, [901, 557]);
            test_case.verifyEqual(state.resolution, [901, 557], 'movie mode');
            verify_drawn_frame(test_case, fig, 'movie mode');
            verify_row_layout(test_case, fig, 'resized in movie mode');
            fire_capturing_output(test_case, fig, find_control(fig, 'save_screenshot'), '');
            test_case.verifySize(imread(fullfile('shots', 'screenshot_001.png')), ...
                [flip(state.resolution), 3], 'the screenshot at the new size');
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            check_click_zooms(test_case, fig, 'after a resize by hand');
        end

        function resize_by_hand_is_computed_once_it_settles(test_case)
            % Several quick steps of a drag compute nothing until the window has kept
            % its size for the resize timer's delay, and then compute the frame once,
            % at the last size.
            [fig, state] = start_gui(test_case, 'resolution', [400, 300]);
            fig.Visible = 'on';
            drawnow
            await_resize(fig);
            count_generate_frame(test_case);
            before = state.resolution;
            units = fig.Units;
            fig.Units = 'pixels';
            for inside = [500, 600, 700; 400, 450, 500]
                window = fig.Position;
                fig.Position = [window(1), window(2) + window(4) - inside(2), inside'];
                callback = fig.SizeChangedFcn;
                callback(fig, []);
            end
            fig.Units = units;
            test_case.verifyEqual(state.resolution, before, 'nothing computed mid-drag');
            await_resize(fig);
            test_case.verifyEqual(state.resolution, [700, 500], 'the last size');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 1, ...
                'computed once');
            verify_scale_bar(test_case, fig, 'after the drag');
        end

        function resize_by_hand_keeps_a_deep_view(test_case)
            % At a deep view, its centre decimal text, a resize by hand to an odd size
            % computes the frame there by perturbation, the centre still text, every
            % digit, and the scale bar right for it.
            [fig, state] = start_gui(test_case, 'center', deep_center(), 'width', 1e-20, ...
                'resolution', [300, 200]);
            fig.Visible = 'on';
            drawnow
            view_center = state.center;
            test_case.assertClass(view_center, 'string', 'a deep centre, as text');
            resize_by_hand(fig, [517, 431]);
            test_case.verifyEqual(state.resolution, [517, 431], 'the odd size');
            test_case.verifyEqual(state.center, view_center, 'every digit kept');
            test_case.verifyEqual(state.width, 1e-20, 'the width kept');
            verify_drawn_frame(test_case, fig, 'deep, resized');
            verify_row_layout(test_case, fig, 'deep, resized');
            check_click_zooms(test_case, fig, 'deep, resized');
        end

        function failed_resize_by_hand_leaves_the_window_as_it_was(test_case)
            % A resize by hand whose compute fails warns (mandelbrot:resize_failed)
            % and leaves the window as it was: every setting, the frame on screen, the
            % menu and the window's size (B2.39).
            fig = start_gui(test_case);
            fig.Visible = 'on';
            drawnow
            await_resize(fig);
            menu = find_control(fig, 'set_resolution');
            menu_before = {menu.String, menu.Value};
            before = whole_window(test_case, fig);
            folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            file_id = fopen(fullfile(folder, 'generate_frame.m'), 'w');
            fprintf(file_id, ['function depth_map = generate_frame(varargin) ', ...
                '%%#ok<STOUT>\nerror(''test:failed'', ''Stand-in: the compute ', ...
                'failed.'');\nend\n']);
            fclose(file_id);
            addpath(folder);
            stand_in_off = onCleanup(@() rmpath(folder));
            lastwarn('', '');
            evalc('resize_by_hand(fig, [900, 700])');
            [~, warning_id] = lastwarn;
            test_case.verifyEqual(warning_id, 'mandelbrot:resize_failed', 'the warning');
            delete(stand_in_off);  % the real GENERATE_FRAME from here on
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window as it was');
            test_case.verifyEqual({menu.String, menu.Value}, menu_before, 'the menu');
        end

        function scale_bar_shows_a_round_distance(test_case)
            % The scale bar stands for 1, 2 or 5 times a power of ten, and its line is
            % that long on screen (VERIFY_SCALE_BAR): at launch; after a click, which
            % zooms 10 times, a tenth as long a distance; after the home button, as at
            % launch; at widths down to 1e-290, set in the state and drawn by
            % SHOW_SCALE_BAR, which reads only the width; and with the frame shown at
            % half its size, as on a screen too small for it, a pixel then twice as far.
            [fig, state] = start_gui(test_case, 'resolution', [300, 200]);
            verify_scale_bar(test_case, fig, 'launch');
            first = state.scale_bar.UserData;
            check_click_zooms(test_case, fig, 'scale bar');
            verify_scale_bar(test_case, fig, 'after a click');
            test_case.verifyEqual(state.scale_bar.UserData, first / 10, 'RelTol', 1e-9, ...
                'a click zooming 10 times: a tenth of the distance');
            fire(test_case, fig, find_control(fig, 'go_home'), '');
            verify_scale_bar(test_case, fig, 'after home');
            test_case.verifyEqual(state.scale_bar.UserData, first, 'home: as at launch');
            for width = [5, 1, 3e-7, 1e-20, 1e-50, 1e-290]
                state.width = width;
                show_scale_bar(state);
                verify_scale_bar(test_case, fig, sprintf('width %g', width));
            end
            state.width = 1e-50;
            show_scale_bar(state);
            whole = state.scale_bar.UserData;
            state.frame_axes.Units = 'pixels';
            state.frame_axes.Position(3:4) = state.frame_axes.Position(3:4) / 2;
            show_scale_bar(state);
            verify_scale_bar(test_case, fig, 'the frame shown at half size');
            [expected, ~, text] = scale_bar_length(2e-50 / 299, 100);
            test_case.verifyEqual(state.scale_bar.UserData, expected, 'RelTol', 1e-9, ...
                'half size: the distance of twice as far a pixel');
            test_case.verifyNotEqual(expected, whole, 'half size: another distance');
            test_case.verifyEqual(findall(state.scale_bar, 'Tag', ...
                'scale_bar_label').String, text, 'half size: its label');
        end

        function scroll_wheel_zooms_about_the_pointer(test_case)
            % A notch down zooms in by the zoom factor, a notch up out, and three notches
            % by its cube, each about the point under the pointer, which stays under it
            % to a hundredth of a pixel, at the same pixel of the new frame; the frame
            % is drawn, the zoom rectangle centred on the pointer, and the scale bar right
            % for the new width.
            [fig, state] = start_gui(test_case);
            factor = state.zoom_rect_frac;
            turns = {1, [0.3, 0.4]; -1, [0.8, 0.15]; 3, [0.62, 0.71]; -3, [0.1, 0.9]; ...
                1, [0.5, 0.5]};
            for row = turns'
                [count, fraction] = row{:};
                label = sprintf('%+d notches at %s', count, mat2str(fraction));
                pixel = point_at(fig, fraction);
                before = complex_at_pixel(pixel, state.center, state.width, ...
                    state.resolution);
                expected_width = state.width * factor ^ count;
                turn_wheel(fig, [], count);
                await_scroll(fig);
                test_case.verifyEqual(state.width, expected_width, 'RelTol', 1e-12, ...
                    [label, ': the width']);
                after = complex_at_pixel(pixel, state.center, state.width, ...
                    state.resolution);
                test_case.verifyLessThan(abs(after - before), 0.01 * ...
                    frame_spacing(state.width, state.resolution), ...
                    [label, ': the point under the pointer stays']);
                rectangle_box = state.zoom_rect.Position;
                test_case.verifyEqual(rectangle_box(1:2) + rectangle_box(3:4) / 2, ...
                    pixel, 'AbsTol', 1e-9, [label, ': the rectangle at the pointer']);
                verify_drawn_frame(test_case, fig, label);
                verify_scale_bar(test_case, fig, label);
            end
        end

        function scroll_notches_coalesce_into_one_compute(test_case)
            % Notches turned in a burst change nothing until the scroll timer fires,
            % and then are zoomed at once, by the zoom factor to their number's power,
            % one frame computed for them all; notches up and down cancel, and a burst
            % that comes to nothing computes nothing.
            [fig, state] = start_gui(test_case);
            count_generate_frame(test_case);
            view = {state.center, state.width};
            for k = 1:3
                turn_wheel(fig, [0.3, 0.4], 1);
            end
            test_case.verifyEqual({state.center, state.width}, view, 'nothing yet');
            await_scroll(fig);
            test_case.verifyEqual(state.width, 5e-3, 'RelTol', 1e-12, 'three notches');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 1, ...
                'three notches: one compute');
            for count = [1, 1, -1]
                turn_wheel(fig, [0.6, 0.2], count);
            end
            await_scroll(fig);
            test_case.verifyEqual(state.width, 5e-4, 'RelTol', 1e-12, 'two down, one up');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 2, ...
                'two down, one up: one compute');
            view = {state.center, state.width};
            turn_wheel(fig, [0.6, 0.2], 2);
            turn_wheel(fig, [0.6, 0.2], -2);
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, 'down and back up');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 2, ...
                'down and back up: no compute');
        end

        function scroll_wheel_keeps_a_deep_view_and_its_limits(test_case)
            % At a deep view a notch keeps the centre as decimal text and the point under
            % the pointer to a hundredth of a pixel, worked out exactly; a notch up at
            % the whole set does nothing, nor computes, and one from a width of 1 stops
            % at the whole set's, 5, the point kept; a notch down from 5e-290 stops at
            % 1e-290, the deepest, the centre still text, and another does nothing.
            [fig, state] = start_gui(test_case, 'center', deep_center(), 'width', 1e-20, ...
                'resolution', [300, 200]);
            for count = [1, -1]
                label = sprintf('deep, %+d', count);
                pixel = point_at(fig, [0.3, 0.4]);
                before = complex_at_pixel(pixel, state.center, state.width, ...
                    state.resolution);
                turn_wheel(fig, [], count);
                await_scroll(fig);
                test_case.verifyClass(state.center, 'string', [label, ': text']);
                test_case.verifyEqual(state.width, 1e-20 * 0.1 ^ (count > 0), ...
                    'RelTol', 1e-12, [label, ': the width']);
                after = complex_at_pixel(pixel, state.center, state.width, ...
                    state.resolution);
                test_case.verifyLessThan(decimal_distance(before, after), 0.01 * ...
                    frame_spacing(state.width, state.resolution), ...
                    [label, ': every digit of the point kept']);
                verify_drawn_frame(test_case, fig, label);
            end
            close(fig)

            [fig, state] = start_gui(test_case, 'resolution', [300, 200]);
            count_generate_frame(test_case);
            view = {state.center, state.width};
            turn_wheel(fig, [0.3, 0.4], -1);
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, 'out at the whole set');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 0, ...
                'out at the whole set: no compute');
            state.width = 1;  % as a click would leave it
            pixel = point_at(fig, [0.3, 0.4]);
            before = complex_at_pixel(pixel, state.center, 1, state.resolution);
            turn_wheel(fig, [], -1);
            await_scroll(fig);
            test_case.verifyEqual(state.width, 5, 'out from 1: stops at the whole set');
            after = complex_at_pixel(pixel, state.center, 5, state.resolution);
            test_case.verifyLessThan(abs(after - before), 0.01 * frame_spacing(5, ...
                state.resolution), 'out from 1: the point kept');
            close(fig)

            [fig, state] = start_gui(test_case, 'center', deep_center(), ...
                'width', 5e-290, 'resolution', [160, 90]);
            turn_wheel(fig, [0.3, 0.4], 1);
            await_scroll(fig);
            test_case.verifyEqual(state.width, 1e-290, 'in from 5e-290: the deepest');
            test_case.verifyClass(state.center, 'string', 'the deepest: text');
            verify_drawn_frame(test_case, fig, 'the deepest');
            count_generate_frame(test_case);
            view = {state.center, state.width};
            turn_wheel(fig, [0.7, 0.6], 1);
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, 'in at the deepest');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 0, ...
                'in at the deepest: no compute');
        end

        function scroll_wheel_does_nothing_in_movie_mode_or_off_the_frame(test_case)
            % In movie mode, where a click does not zoom either, a notch does nothing,
            % and so does one turned in explore mode just before a switch to movie mode;
            % a notch over the dock, which floats over the frame, does nothing either.
            [fig, state] = start_gui(test_case);
            count_generate_frame(test_case);
            view = {state.center, state.width};
            switch_mode(fig, 'Movie');
            turn_wheel(fig, [0.3, 0.4], 1);
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, 'movie mode');
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing
            turn_wheel(fig, [0.3, 0.4], 1);
            switch_mode(fig, 'Movie');
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, ...
                'turned in explore mode, then movie mode');
            switch_mode(fig, 'Explore');
            drawnow
            window = getpixelposition(fig);
            dock = dock_box(fig);
            fig.CurrentPoint = (dock(1:2) + dock(3:4) / 2) ./ window(3:4);  % on the dock
            turn_wheel(fig, [], 1);
            await_scroll(fig);
            test_case.verifyEqual({state.center, state.width}, view, 'over the dock');
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 0, ...
                'nothing computed');
            check_click_zooms(test_case, fig, 'after the notches that did nothing');
        end

        function click_on_the_dock_does_not_zoom(test_case)
            % The dock floats over the frame's bottom, centred, narrower than the window
            % at 1100x600, on its bottom edge, a translucent plate (DOCK_BOX); a left or
            % right click on the plate, between its controls, is not a click on the
            % frame: nothing is computed and the view stays (POINT_OVER_DOCK), while a
            % click just above the dock zooms as ever.
            [fig, state] = start_gui(test_case);
            window = getpixelposition(fig);
            dock = dock_box(fig);
            test_case.verifyLessThan(dock(3), window(3) - 100, 'narrower than the window');
            test_case.verifyEqual(dock(4), 36, 'one line, 36 pixels tall');
            count_generate_frame(test_case);
            view = {state.center, state.width};
            % the plate's right end, between the scale bar and the dock's edge, and its
            % middle, under whatever control is there
            for point = [dock(1) + dock(3) - 3, dock(2) + dock(4) / 2; ...
                    dock(1) + dock(3) / 2, dock(2) + 2]'
                for click = {'normal', 'alt'}
                    fig.CurrentPoint = point' ./ window(3:4);
                    fig.SelectionType = click{1};
                    press_and_release(fig);
                    test_case.verifyEqual({state.center, state.width}, view, ...
                        sprintf('a %s click at [%g %g] on the dock', click{1}, point));
                end
            end
            test_case.verifyEqual(getappdata(groot, 'generate_frame_calls'), 0, ...
                'nothing computed');
            fig.CurrentPoint = (dock(1:2) + [dock(3) / 2, dock(4) + 2]) ./ window(3:4);
            fig.SelectionType = 'normal';
            press_and_release(fig);
            test_case.verifyEqual(state.width, view{2} / 10, 'RelTol', 4 * eps, ...
                'a click just above the dock zooms');
        end

        function failed_scroll_leaves_the_window_as_it_was(test_case)
            % A zoom by the scroll wheel whose compute fails warns
            % (mandelbrot:zoom_failed) and leaves the window as it was: the view,
            % every setting, the frame on screen and the zoom rectangle (B2.39).
            fig = start_gui(test_case);
            move_pointer(fig, [0.3, 0.4]);
            before = whole_window(test_case, fig);
            folder = test_case.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            file_id = fopen(fullfile(folder, 'generate_frame.m'), 'w');
            fprintf(file_id, ['function depth_map = generate_frame(varargin) ', ...
                '%%#ok<STOUT>\nerror(''test:failed'', ''Stand-in: the compute ', ...
                'failed.'');\nend\n']);
            fclose(file_id);
            addpath(folder);
            stand_in_off = onCleanup(@() rmpath(folder));
            lastwarn('', '');
            evalc('turn_wheel(fig, [], 1); await_scroll(fig)');
            [~, warning_id] = lastwarn;
            test_case.verifyEqual(warning_id, 'mandelbrot:zoom_failed', 'the warning');
            delete(stand_in_off);  % the real GENERATE_FRAME from here on
            test_case.verifyEqual(whole_window(test_case, fig), before, ...
                'the window as it was');
            check_click_zooms(test_case, fig, 'after the failed zoom');
        end

        function full_screen_button_fills_the_screen_and_goes_back(test_case)
            % The full-screen button, in the button group at the left, just right of
            % home and just left of the screenshot button, puts the window in full
            % screen: the frame takes the whole screen, the dock over its bottom,
            % at the same centre and width, drawn and laid out with its scale bar, the
            % menu showing the size, and the icon turns to arrows pointing in; a
            % screenshot is then that size. Escape in an edit box only abandons the
            % typing, the box having no KeyPressFcn of its own; Escape on the frame, or on
            % a button, leaves full screen, and the window and frame are as they were, the
            % icon as at launch. Pressed again, in movie mode, the button leaves it the
            % same way; and a resolution entry chosen in full screen leaves it for a
            % window of that size.
            test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            [fig, state] = start_gui(test_case, 'resolution', [858, 480], ...
                'screenshot_folder', 'shots');
            fig.Visible = 'on';
            drawnow
            await_resize(fig);
            theme = panel_theme();
            button = find_control(fig, 'toggle_full_screen');
            seen = getpixelposition(button.Parent);
            gpu = getpixelposition(find_control(fig, 'set_gpu_mode'));
            camera = getpixelposition(find_control(fig, 'save_screenshot').Parent);
            home = getpixelposition(find_control(fig, 'go_home').Parent);
            test_case.verifyLessThan(seen(1) + seen(3), gpu(1), 'left of the GPU checkbox');
            test_case.verifyGreaterThan(seen(1), home(1) + home(3), 'right of home');
            beside = camera(1) - (seen(1) + seen(3));
            test_case.verifyGreaterThanOrEqual(beside, 0, 'left of the screenshot button');
            test_case.verifyLessThanOrEqual(beside, 8, 'just left of it');
            test_case.verifyEqual(button.CData, button_icon('full_screen', theme.icon, ...
                theme.field), 'the icon at launch: arrows pointing out');
            test_case.verifySubstring(char(button.TooltipString), 'Full screen');
            windowed = {state.resolution, getpixelposition(fig), button.CData};
            view = {state.center, state.width};
            for round = 1:2
                label = sprintf('full screen %d', round);
                if round == 2
                    switch_mode(fig, 'Movie');
                    drawnow
                end
                fire(test_case, fig, button, '');
                await_resize(fig);
                test_case.verifyEqual(fig.WindowState, 'fullscreen', label);
                window = getpixelposition(fig);
                monitors = get(groot, 'MonitorPositions');
                test_case.verifyTrue(ismember(window(3:4), monitors(:, 3:4), 'rows'), ...
                    [label, ': the window is a whole screen']);
                test_case.verifyEqual(state.resolution, window(3:4), ...
                    [label, ': the frame fills the screen']);
                test_case.verifyEqual({state.center, state.width}, view, ...
                    [label, ': the view kept']);
                test_case.verifyEqual(button.CData, button_icon('exit_full_screen', ...
                    theme.icon, theme.field), [label, ': arrows pointing in']);
                test_case.verifySubstring(char(button.TooltipString), 'Esc', label);
                verify_drawn_frame(test_case, fig, label);
                verify_frame_fits_figure(test_case, fig, label, '');
                verify_row_layout(test_case, fig, label);
                verify_custom_entry(test_case, fig, label);
                if round == 1
                    fire_capturing_output(test_case, fig, ...
                        find_control(fig, 'save_screenshot'), '');
                    test_case.verifySize(imread(fullfile('shots', 'screenshot_001.png')), ...
                        [flip(state.resolution), 3], [label, ': the screenshot']);
                    test_case.verifyEmpty(find_control(fig, ...
                        'enter_color_levels').KeyPressFcn, ...
                        [label, ': Escape in an edit box only abandons the typing']);
                    press_key(fig, 'a');
                    test_case.verifyEqual(fig.WindowState, 'fullscreen', ...
                        [label, ': another key']);
                    press_key(fig, 'escape');
                else
                    fire(test_case, fig, button, '');
                end
                await_resize(fig);
                label = sprintf('left full screen %d', round);
                test_case.verifyEqual(fig.WindowState, 'normal', label);
                test_case.verifyEqual({state.resolution, getpixelposition(fig), ...
                    button.CData}, windowed, [label, ': as it was']);
                test_case.verifyEqual({state.center, state.width}, view, ...
                    [label, ': the view kept']);
                verify_drawn_frame(test_case, fig, label);
                verify_row_layout(test_case, fig, label);
                verify_custom_entry(test_case, fig, label);
            end
            switch_mode(fig, 'Explore');
            drawnow  % let the switch of mode finish drawing

            fire(test_case, fig, button, '');
            await_resize(fig);
            press_key(find_control(fig, 'set_color_map'), 'escape');  % the focus on a menu
            await_resize(fig);
            test_case.verifyEqual(fig.WindowState, 'normal', 'Escape on a menu');
            fire(test_case, fig, button, '');
            await_resize(fig);
            menu = find_control(fig, 'set_resolution');
            menu.Value = find(strcmp(menu.String, '858x480'));
            fire(test_case, fig, menu, '');
            await_resize(fig);
            test_case.verifyEqual(fig.WindowState, 'normal', 'a menu entry leaves it');
            test_case.verifyEqual(state.resolution, [858, 480], 'the entry''s size');
            verify_frame_fits_figure(test_case, fig, 'the entry', '');
            test_case.verifyEqual(button.CData, windowed{3}, 'the entry: the icon');
            check_click_zooms(test_case, fig, 'after full screen');
        end
    end
end

function defaults = launch_defaults()
% LAUNCH_DEFAULTS  The launch values mandelbrot had before they were inputs (O2.4),
%   one field per input, each named for the input and the state property it sets;
%   computation_mode's is now 'gpu' when canUseGPU() is true, and 'cpu' as before if not.
    if canUseGPU()
        computation_mode = 'gpu';
    else
        computation_mode = 'cpu';
    end
    defaults = struct('center', -0.840018751752590 + 0.224304941677271i, 'width', 5, ...
        'resolution', [1100, 600], 'depth_levels', 50, 'zoom_rect_frac', 0.1, ...
        'colour_mode', 'smooth', 'cmap_name', 'ember', 'computation_mode', computation_mode, ...
        'max_search_depth', [], 'movie_seconds', [], 'movie_file', '', ...
        'screenshot_folder', 'screenshots');
end

function [identifier, message] = launch_error(varargin)
% LAUNCH_ERROR  Launch mandelbrot with varargin, which must fail, and return the
%   error's identifier and message; '' for both if it launched.
    identifier = '';
    message = '';
    try
        evalc('mandelbrot(varargin{:})');
    catch exception
        identifier = exception.identifier;
        message = exception.message;
    end
end

function [fig, state, launch_warning] = start_gui(test_case, varargin)
% START_GUI  Launch mandelbrot, with the name-value inputs varargin if any, and
%   without the launch hint unless varargin asks for it (launch_hint), check it
%   opened one undocked figure, and hide it; return the figure, its state, the
%   EXPLORER_STATE it keeps as application data, and the identifier of the last warning
%   the launch gave, '' if none. The launch's output is captured, not printed. The
%   figure must be resizable by hand. Unless that warning is
%   mandelbrot:frame_exceeds_screen, the frame must be laid out one pixel per pixel,
%   filling the window, the dock over its bottom, or, where the dock would cover more
%   than a third of the frame's height, above the dock.
    old_figures = findall(groot, 'Type', 'figure');
    test_case.addTeardown(@close_new_figures, old_figures);
    % no hint, nor its timer, and no ffmpeg download, unless asked for
    for name = {'launch_hint', 'install_ffmpeg'}
        if ~any(strcmpi(varargin(1:2:end), name{1}))
            varargin = [varargin, {name{1}, false}];  %#ok<AGROW> two at most
        end
    end
    lastwarn('', '');
    evalc('mandelbrot(varargin{:})');
    [~, launch_warning] = lastwarn;
    new_figures = findall(groot, 'Type', 'figure');
    new_figures = new_figures(~ismember(new_figures, old_figures));
    test_case.assertSize(new_figures, [1, 1], 'the launch opened one figure (B2.12)');
    fig = new_figures(arrayfun(@(f) ~isempty(f.WindowButtonDownFcn), new_figures));
    test_case.assertSize(fig, [1, 1], 'no figure with a button-down callback');
    fig.Visible = 'off';
    state = window_state(fig);
    test_case.assertClass(state, 'explorer_state', 'the figure keeps its state (O2.2)');
    test_case.verifyEqual(fig.WindowStyle, 'normal', 'the GUI figure is undocked (B2.12)');
    test_case.verifyEqual(char(fig.Resize), 'on', 'the GUI figure can be resized by hand');
    if strcmp(launch_warning, 'mandelbrot:frame_exceeds_screen')
        return  % scaled down to fit: the caller checks the layout
    end
    % the frame, one pixel per pixel, filling the window, the dock over its bottom
    % (B2.27); a figure wider than the frame only for a frame narrower than the dock
    position = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    dock = dock_box(fig);
    below = position(4) - state.resolution(2);
    verify_dock_below(test_case, below, dock(4), state.resolution(2), 'launch');
    test_case.verifyEqual(position(3), max(state.resolution(1), position(3)), ...
        'AbsTol', 1e-6, 'the GUI figure width, pixels: the frame''s');
    if position(3) > state.resolution(1)
        test_case.verifyLessThan(position(3), 340, ...
            'a figure wider than its frame only for a frame narrower than the dock''s items');
    end
    test_case.verifyEqual(shown, [floor((position(3) - state.resolution(1)) / 2) + 1, ...
        below + 1, state.resolution], 'AbsTol', 1e-6, ...
        'the axes, pixels: the frame filling the window, or above the dock');
end

function state = window_state(fig)
% WINDOW_STATE  The EXPLORER_STATE that mandelbrot keeps as fig's application data.
    state = getappdata(fig, 'explorer_state');
end

function view = window_view(test_case, fig)
% WINDOW_VIEW  What a window holds and shows, for comparing it before and after: its
%   view, colour settings, frame on screen, colormap and zoom rectangle, if it has one.
    state = window_state(fig);
    zoom_rect = [];
    if isscalar(state.zoom_rect) && isgraphics(state.zoom_rect)
        zoom_rect = state.zoom_rect.Position;
    end
    view = struct('center', state.center, 'width', state.width, ...
        'colour_mode', state.colour_mode, 'cmap_name', state.cmap_name, ...
        'cmap', state.cmap, 'depth_map', state.depth_map, ...
        'drawn', drawn_frame(test_case, fig), 'colormap', fig.Colormap, ...
        'zoom_rect', zoom_rect);
end

function verify_dock_below(test_case, below, dock_height, frame_height, label)
% VERIFY_DOCK_BELOW  The window's height below the frame, below, must be 0, the dock
%   floating over the frame and covering at most a third of it, or at least the dock's
%   height, dock_height (the taller mode's, if the other's is taller), the dock below
%   a frame it would cover more than a third of (MANDELBROT's DOCK_BELOW).
    if abs(below) < 1e-6
        test_case.verifyLessThanOrEqual(dock_height, frame_height / 3 + 1e-6, ...
            [label, ': the dock over the frame covers at most a third of it']);
    else
        test_case.verifyGreaterThanOrEqual(below, dock_height - 1e-6, ...
            [label, ': the dock below the frame']);
        test_case.verifyGreaterThan(below, frame_height / 3, ...
            [label, ': below, as it would cover more than a third of the frame']);
        test_case.verifyEqual(abs(mod(below + 18, 36) - 18), 0, 'AbsTol', 1e-6, ...
            [label, ': the band below, whole lines']);
    end
end

function window = whole_window(test_case, fig)
% WHOLE_WINDOW  WINDOW_VIEW, with every other setting a redraw reads or writes as well:
%   resolution, zoom_rect_size, depth_levels, max_search_depth and computation_mode, and
%   the figure's and the axes' positions in pixels.
    state = window_state(fig);
    window = window_view(test_case, fig);
    window.resolution = state.resolution;
    window.zoom_rect_size = state.zoom_rect_size;
    window.depth_levels = state.depth_levels;
    window.max_search_depth = state.max_search_depth;
    window.computation_mode = state.computation_mode;
    window.figure_position = getpixelposition(fig);
    window.axes_position = getpixelposition(fig.CurrentAxes);
end

function move_pointer(fig, fraction)
% MOVE_POINTER  Move the pointer to fraction [across down] of the frame and fire the
%   figure's mouse-move callback, as MATLAB would, without changing the current figure.
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    fig.CurrentPoint = (shown(1:2) - 1 + [fraction(1), 1 - fraction(2)] .* shown(3:4)) ...
        ./ window(3:4);
    callback = fig.WindowButtonMotionFcn;
    callback(fig, []);
end

function press_key(box, key)
% PRESS_KEY  Fire a figure's or control's KeyPressFcn as MATLAB would for the key named
%   key, such as '7' or 'escape': a one-character key types itself, and Escape char(27).
    character = '';
    if isscalar(key)
        character = key;
    elseif strcmp(key, 'escape')
        character = char(27);
    end
    callback = box.KeyPressFcn;
    callback(box, struct('Key', key, 'Character', character, 'Modifier', {{}}));
end

function center = deep_center()
% DEEP_CENTER  A centre near Seahorse Valley with more digits than a double holds, as
%   one decimal text.
    center = ['-0.743643887037158704752191506114774 + ', ...
        '0.131825904205311970493132056385139i'];
end

function switch_mode(fig, app_mode)
% SWITCH_MODE  Press the Zoom Movie toggle button, for app_mode 'Movie', or release it,
%   for 'Explore', and fire its callback with the GUI's figure current, as a click would.
    toggle = find_control(fig, 'set_app_mode');
    toggle.Value = double(strcmp(app_mode, 'Movie'));
    set(groot, 'CurrentFigure', fig);
    callback = toggle.Callback;
    callback(toggle, []);
end

function choose_colour_scale(fig, entry)
% CHOOSE_COLOUR_SCALE  Choose the colour-mode menu's entry, 'Smooth' or 'Layered', and
%   fire its callback with the GUI's figure current, as a choice would.
    menu = find_control(fig, 'set_color_mode');
    menu.Value = find(strcmp(menu.String, entry));
    set(groot, 'CurrentFigure', fig);
    callback = menu.Callback;
    callback(menu, []);
end

function enter_text(test_case, box, typed, warning_id)
% ENTER_TEXT  Type typed into an edit box and fire its callback, which must warn with
%   warning_id, or not warn at all if warning_id is ''.
    set(box, 'String', typed);
    callback = box.Callback;
    if isempty(warning_id)
        test_case.verifyWarningFree(@() callback(box, []), sprintf('no warning for "%s"', typed));
    else
        test_case.verifyWarning(@() callback(box, []), warning_id, ...
            sprintf('warning for "%s"', typed));
    end
end

function fire(test_case, fig, control, warning_id)
% FIRE  Fire a control's Callback with the GUI's figure current; it must warn with
%   warning_id, or not warn at all if warning_id is ''.
    set(groot, 'CurrentFigure', fig);
    callback = control.Callback;
    if isempty(warning_id)
        test_case.verifyWarningFree(@() callback(control, []), ...
            sprintf('no warning from the %s', control.Style));
    else
        test_case.verifyWarning(@() callback(control, []), warning_id, ...
            sprintf('warning from the %s', control.Style));
    end
end

function printed = fire_capturing_output(test_case, fig, control, warning_id)  %#ok<INUSD>
% FIRE_CAPTURING_OUTPUT  FIRE, returning what the callback printed instead of printing it.
%   Its inputs are read inside evalc, which Code Analyzer does not see.
    printed = evalc('fire(test_case, fig, control, warning_id)');
end

function warning_id = fire_capturing_warning(fig, control)
% FIRE_CAPTURING_WARNING  Fire a control's Callback with the GUI's figure current, and
%   return the identifier of the warning it gave, or '' if none. Its output is captured,
%   not printed.
    set(groot, 'CurrentFigure', fig);
    callback = control.Callback;  %#ok<NASGU> called inside evalc
    lastwarn('', '');
    evalc('callback(control, [])');
    [~, warning_id] = lastwarn;
end

function [warning_id, shown, asked] = choose_entry(fig, menu, launch_entry, entry, settling)
% CHOOSE_ENTRY  Go back to the launch entry, then choose entry from the resolution menu,
%   and return the warning it gave ('' if none) and the axes' pixel position once the
%   window has settled. If settling is true, the window reads 8 by 5 pixels smaller than
%   asked as soon as it is resized, as the first figure of a session does (B2.33), and
%   is given back the position asked after the callback has returned; asked returns that
%   position, and is empty if the figure was not resized. The figure must be visible,
%   or MATLAB does not call its SizeChangedFcn.
    menu.Value = launch_entry;
    fire_capturing_warning(fig, menu);
    drawnow
    await_resize(fig);  % no resize timer left to fire while the window settles
    menu.Value = entry;
    asked = [];
    if settling
        setappdata(fig, 'asked_position', []);
        fig.SizeChangedFcn = @read_smaller_once;
    end
    warning_id = fire_capturing_warning(fig, menu);
    drawnow  % the resize reaches the window, now if not before
    if settling
        fig.SizeChangedFcn = '';
        asked = getappdata(fig, 'asked_position');
        rmappdata(fig, 'asked_position');
        if ~isempty(asked)
            units = fig.Units;
            fig.Units = 'pixels';
            fig.Position = asked;  % the size asked for, again
            fig.Units = units;
            drawnow
        end
    end
    shown = getpixelposition(fig.CurrentAxes);
end

function resize_by_hand(fig, inside)
% RESIZE_BY_HAND  Give fig's window an inside of [width height] pixels, keeping its
%   top-left corner, as a drag of its edges would, call its SizeChangedFcn, as MATLAB
%   does for a visible figure, and await the resize timer (AWAIT_RESIZE).
    units = fig.Units;
    fig.Units = 'pixels';
    window = fig.Position;
    fig.Position = [window(1), window(2) + window(4) - inside(2), inside];
    fig.Units = units;
    drawnow
    callback = fig.SizeChangedFcn;
    callback(fig, []);
    await_resize(fig);
end

function await_resize(fig)
% AWAIT_RESIZE  Wait, up to 30 s, until fig's resize timer, kept as its application
%   data 'resize_timer', has fired and finished, or was never started.
    resize_timer = getappdata(fig, 'resize_timer');
    started = tic;
    while isvalid(resize_timer) && strcmp(resize_timer.Running, 'on') && toc(started) < 30
        pause(0.05)
    end
    drawnow
end

function resolution = state_resolution(fig)
% STATE_RESOLUTION  The resolution of fig's EXPLORER_STATE, [width height] pixels.
    resolution = window_state(fig).resolution;
end

function verify_custom_entry(test_case, fig, label)
% VERIFY_CUSTOM_ENTRY  The resolution menu must show the state's resolution, selected,
%   and hold the six presets and at most one other entry, in order of width and height.
    state = window_state(fig);
    menu = find_control(fig, 'set_resolution');
    test_case.verifyEqual(menu.String{menu.Value}, sprintf('%dx%d', state.resolution), ...
        [label, ': the menu shows the size']);
    entries = cell2mat(cellfun(@(text) sscanf(text, '%dx%d')', menu.String, ...
        'UniformOutput', false));
    presets = [1920, 1080; 1280, 720; 1100, 600; 858, 480; 480, 360; 352, 240];
    test_case.verifyTrue(all(ismember(presets, entries, 'rows')), [label, ': the presets']);
    test_case.verifyLessThanOrEqual(size(entries, 1), 7, [label, ': one custom entry']);
    test_case.verifyEqual(entries, sortrows(entries, [-1, -2]), [label, ': in order']);
end

function pixel = point_at(fig, fraction)
% POINT_AT  Put the pointer at fraction [across down] of fig's frame, without firing a
%   callback, and return where that is in the frame's pixels, as the axes'
%   CurrentPoint(1, 1:2) gives it.
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    fig.CurrentPoint = (shown(1:2) - 1 + [fraction(1), 1 - fraction(2)] .* shown(3:4)) ...
        ./ window(3:4);
    pixel = fig.CurrentAxes.CurrentPoint(1, 1:2);
end

function turn_wheel(fig, fraction, count)
% TURN_WHEEL  Turn the scroll wheel count notches, positive down, with the pointer at
%   fraction [across down] of the frame (POINT_AT), or where it is if fraction is
%   empty: fire fig's WindowScrollWheelFcn as MATLAB would, with a stand-in event whose
%   VerticalScrollCount is count.
    if ~isempty(fraction)
        point_at(fig, fraction);
    end
    callback = fig.WindowScrollWheelFcn;
    callback(fig, struct('VerticalScrollCount', count, 'VerticalScrollAmount', 3));
end

function await_scroll(fig)
% AWAIT_SCROLL  Wait, up to 30 s, until fig's scroll timer, kept as its application data
%   'scroll_timer', has fired and finished, or was never started.
    scroll_timer = getappdata(fig, 'scroll_timer');
    started = tic;
    while isvalid(scroll_timer) && strcmp(scroll_timer.Running, 'on') && toc(started) < 30
        pause(0.05)
    end
    drawnow
end

function distance = decimal_distance(a, b)
% DECIMAL_DISTANCE  The larger of the two parts' differences of a and b, 1-by-2 decimal
%   texts, worked out exactly in java.math.BigDecimal and returned as a double.
    distance = 0;
    for k = 1:2
        difference = java.math.BigDecimal(char(a(k))).subtract( ...
            java.math.BigDecimal(char(b(k))));
        distance = max(distance, abs(difference.doubleValue()));
    end
end

function count_generate_frame(test_case)
% COUNT_GENERATE_FRAME  Put first on the path, for the rest of the test, a stand-in
%   GENERATE_FRAME that counts its calls in the root's application data
%   'generate_frame_calls' and hands each to a copy of the real one.
    folder = test_case.applyFixture( ...
        matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
    code = fileread(which('generate_frame'));
    code = regexprep(code, '^function (\[[^\]]*\]) = generate_frame\(', ...
        'function $1 = real_generate_frame(', 'once');
    file_id = fopen(fullfile(folder, 'real_generate_frame.m'), 'w');
    fwrite(file_id, code);
    fclose(file_id);
    lines = {
        'function varargout = generate_frame(varargin)'
        '% Stand-in written by COUNT_GENERATE_FRAME: count the call, then compute.'
        '    setappdata(groot, ''generate_frame_calls'', ...'
        '        getappdata(groot, ''generate_frame_calls'') + 1);'
        '    [varargout{1:max(nargout, 1)}] = real_generate_frame(varargin{:});'
        'end'};
    file_id = fopen(fullfile(folder, 'generate_frame.m'), 'w');
    fprintf(file_id, '%s\n', lines{:});
    fclose(file_id);
    setappdata(groot, 'generate_frame_calls', 0);
    test_case.addTeardown(@rmappdata_if_set, groot, {'generate_frame_calls'});
    test_case.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
end

function read_smaller_once(fig, ~)
% READ_SMALLER_ONCE  SizeChangedFcn: keep the position the figure was asked for, and make
%   it read 4 pixels in from its left and bottom edges and 8 by 5 pixels smaller, the
%   inside of a window MATLAB had sized with borders 4 pixels too thin (B2.33). Once.
    fig.SizeChangedFcn = '';
    units = fig.Units;
    fig.Units = 'pixels';
    setappdata(fig, 'asked_position', fig.Position);
    fig.Position = fig.Position + [4, 4, -8, -5];
    fig.Units = units;
end

function read_smaller_when_shown(fig, ~)
% READ_SMALLER_WHEN_SHOWN  CreateFcn: the first time fig is made visible, keep the
%   position it was asked for, and make it read 5 pixels in from its left and bottom
%   edges and 10 by 7 pixels smaller, the inside of a window that kept the outer edge
%   MATLAB had sized it with, from borders 5 pixels too thin at the sides and bottom and
%   2 at the top (B2.38).
    addlistener(fig, 'Visible', 'PostSet', @(~, ~) read_smaller_once_shown(fig));
end

function read_smaller_once_shown(fig)
% READ_SMALLER_ONCE_SHOWN  READ_SMALLER_WHEN_SHOWN's listener: shrink fig as it says,
%   once, on the first change of Visible to 'on'.
    if ~strcmp(fig.Visible, 'on') || isappdata(fig, 'asked_position')
        return
    end
    units = fig.Units;
    fig.Units = 'pixels';
    setappdata(fig, 'asked_position', fig.Position);
    fig.Position = fig.Position + [5, 5, -10, -7];
    fig.Units = units;
end

function verify_frame_fits_figure(test_case, fig, label, warning_id)
% VERIFY_FRAME_FITS_FIGURE  The axes must show the frame one pixel per pixel, filling the
%   figure's height and centred across it, the dock over its bottom, or, if the callback
%   warned that the screen cannot hold it, scaled down with its aspect ratio kept; and
%   every control, flat button holder and rule must lie on the figure, in the dock.
    state = window_state(fig);
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    if isempty(warning_id)
        test_case.verifyEqual(shown(3:4), state.resolution, 'AbsTol', 1e-6, ...
            [label, ': axes size, pixels']);
    else
        test_case.verifyEqual(warning_id, 'mandelbrot:frame_exceeds_screen', label);
        test_case.verifyLessThan(shown(3:4), state.resolution, [label, ': scaled down']);
        test_case.verifyEqual(shown(3) / shown(4), state.resolution(1) / state.resolution(2), ...
            'RelTol', 2 / min(shown(3:4)), [label, ': aspect ratio kept']);
    end
    % left and below, then right and above, in the figure (B2.27)
    dock = dock_box(fig);  % every control in the dock
    margins = [shown(1:2) - 1; window(3:4) - shown(1:2) - shown(3:4) + 1];
    test_case.verifyGreaterThanOrEqual(margins, -1e-6, [label, ': axes inside the figure']);
    test_case.verifyLessThanOrEqual(abs(diff(margins(:, 1))), 1 + 1e-6, ...
        [label, ': axes centred across']);
    test_case.verifyEqual(margins(2, 2), 0, 'AbsTol', 1e-6, [label, ': the frame at the top']);
    verify_dock_below(test_case, margins(1, 2), dock(4), shown(4), label);
    children = allchild(fig);
    controls = children(ismember(get(children, 'Type'), {'uicontrol', 'uipanel'}));
    for control = controls'
        box = getpixelposition(control);
        test_case.verifyTrue(all(box(1:2) >= 1) && ...
            all(box(1:2) + box(3:4) - 1 <= window(3:4) + 1e-6), ...
            sprintf('%s: the %s lies off the figure', label, control_name(control)));
    end
end

function dock = dock_box(fig)
% DOCK_BOX  The dock's box, [left bottom width height] in figure pixels: its axes' box
%   (MANDELBROT's lay_out_row), on the window's bottom edge, centred across it, whole
%   lines of 36 pixels, its plate drawn to that box, translucent; every visible
%   control, flat button holder, rule and caption of fig must lie inside it.
    dock_axes = findall(fig, 'Tag', 'dock_axes');
    assert(isscalar(dock_axes), 'one dock');
    dock = getpixelposition(dock_axes);
    window = getpixelposition(fig);
    assert(abs(dock(2) - 1) < 1e-6, 'the dock, at %g, sits on the window''s bottom', dock(2));
    assert(abs((window(3) - dock(3)) / 2 - (dock(1) - 1)) <= 1 + 1e-6, ...
        'the dock is centred across the window');
    assert(abs(mod(dock(4) + 18, 36) - 18) < 1e-6, ...
        'the dock, %g pixels tall, is not whole lines', dock(4));
    plate = findall(dock_axes, 'Tag', 'dock_plate');
    assert(isscalar(plate) && plate.FaceAlpha > 0 && plate.FaceAlpha < 1, ...
        'a translucent plate');
    assert(abs(min(plate.XData) - dock(1)) < 1e-6 && ...
        abs(max(plate.XData) - dock(1) - dock(3)) < 1e-6 && ...
        abs(min(plate.YData) - dock(2)) < 1e-6 && ...
        abs(max(plate.YData) - dock(2) - dock(4)) < 1e-6, 'the plate fills the dock');
    for box = seen_items(fig)'
        assert(box(1) >= dock(1) - 1e-6 && box(2) >= dock(2) - 1e-6 && ...
            box(1) + box(3) <= dock(1) + dock(3) + 1e-6 && ...
            box(2) + box(4) <= dock(2) + dock(4) + 1e-6, ...
            'a control at [%g %g %g %g] lies outside the dock', box);
    end
end

function [boxes, names] = seen_items(fig)
% SEEN_ITEMS  The boxes, [left bottom width height] in figure pixels, one row each, of
%   what is seen on the dock: each visible uicontrol on the figure, each visible flat
%   button holder and rule (uipanels), the scale bar's axes and each visible caption,
%   from its Extent, in the dock's data units, figure pixels; and a name for each.
    state = window_state(fig);
    controls = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
    controls = [controls(arrayfun(@(h) h.Parent == fig, controls)); ...
        findall(fig, 'Type', 'uipanel', 'Visible', 'on'); state.scale_bar];
    boxes = cell2mat(arrayfun(@(h) getpixelposition(h, true), controls, ...
        'UniformOutput', false));
    names = arrayfun(@control_name, controls, 'UniformOutput', false);
    captions = findall(fig, 'Type', 'text', 'Tag', 'row_caption', 'Visible', 'on');
    for caption = captions'
        boxes(end + 1, :) = caption.Extent; %#ok<AGROW> a few
        names{end + 1, 1} = sprintf('caption ''%s''', caption.String); %#ok<AGROW>
    end
end

function verify_row_layout(test_case, fig, label)
% VERIFY_ROW_LAYOUT  In fig as it is now, every visible label, button and box must be
%   at least as wide and as tall as its text's Extent, a checkbox with 16 pixels more
%   across for its glyph, and every visible menu at least as wide as its widest entry's
%   Extent with 19 pixels more for its arrow, whichever entry is selected (B2.32); no
%   two visible controls may overlap, a flat button taken as its holder, the part of it
%   seen (FLAT_BUTTON), nor the rules, the scale bar's axes or the captions overlap any
%   of them; and every one of them must lie on the dock (DOCK_BOX), floating over the
%   frame's bottom (B2.27). The scale bar must show its distance (VERIFY_SCALE_BAR).
    glyph = 16;  % a checkbox's glyph and the gap beside it, pixels
    % a menu's arrow and the margins around its text, pixels: in R2024a, the narrowest
    % menu that draws an entry whole, not cut short with '...', is that entry's Extent
    % plus 19, for every entry tried, 18 to 100 pixels wide (B2.32)
    arrow = 19;
    texts = findall(fig, 'Type', 'uicontrol', 'Visible', 'on');
    test_case.assertNotEmpty(texts, [label, ': controls on screen']);
    for control = texts'
        if strcmp(control.Style, 'popupmenu')
            needed = widest_entry(control) + [arrow, 0];
        else
            needed = control.Extent(3:4);
            if strcmp(control.Style, 'checkbox')
                needed(1) = needed(1) + glyph;
            end
        end
        test_case.verifyLessThanOrEqual(needed, control.Position(3:4), sprintf( ...
            '%s: the %s is smaller than its text', label, control_name(control)));
    end
    % what is seen on the dock: each control on the figure, each flat button's holder,
    % each rule shown, the scale bar and each caption, none overlapping another, all on
    % the dock (DOCK_BOX), and so on the figure
    [boxes, names] = seen_items(fig);
    for i = 1:size(boxes, 1)
        for j = i + 1:size(boxes, 1)
            test_case.verifyEqual(rectint(boxes(i, :), boxes(j, :)), 0, 'AbsTol', 1e-6, ...
                sprintf('%s: the %s overlaps the %s', label, names{i}, names{j}));
        end
    end
    dock = dock_box(fig);
    window = getpixelposition(fig);
    test_case.verifyLessThanOrEqual(dock(3), window(3) + 1e-6, [label, ': the dock on it']);
    verify_scale_bar(test_case, fig, label);
end

function verify_scale_bar(test_case, fig, label)
% VERIFY_SCALE_BAR  The scale bar must stand for a distance of 1, 2 or 5 times a power of
%   ten, kept as its axes' UserData and written in its label, as a decimal or in TeX
%   as m\times10^{k} or 10^{k}; and its line, measured in its axes' pixels, must be that
%   distance on screen, at the frame's pixel spacing, width / (resolution(1) - 1),
%   shown across the frame axes' width in screen pixels, 40 to 100 pixels long.
    state = window_state(fig);
    bar = state.scale_bar;
    test_case.assertTrue(isgraphics(bar), [label, ': a scale bar']);
    value = bar.UserData;
    exponent = floor(log10(value) + 1e-9);
    mantissa = value / 10 ^ exponent;
    test_case.verifyTrue(any(abs(mantissa - [1, 2, 5]) < 1e-9), sprintf( ...
        '%s: the scale %g is 1, 2 or 5 times a power of ten', label, value));
    bar_line = findall(bar, 'Tag', 'scale_bar_line');
    pixels = max(bar_line.XData) - min(bar_line.XData);
    shown = getpixelposition(state.frame_axes);
    units_per_pixel = state.width / (state.resolution(1) - 1) * state.resolution(1) ...
        / shown(3);
    test_case.verifyEqual(pixels * units_per_pixel, value, 'RelTol', 1e-9, sprintf( ...
        '%s: the bar, %g pixels, is %g on screen', label, pixels, value));
    test_case.verifyGreaterThanOrEqual(pixels, 40 - 1e-9, [label, ': at least 40 long']);
    test_case.verifyLessThanOrEqual(pixels, 100 + 1e-9, [label, ': at most 100 long']);
    text = findall(bar, 'Tag', 'scale_bar_label').String;
    parts = regexp(text, '^(\d?)(?:\\times)?10\^\{(-?\d+)\}$', 'tokens', 'once');
    if isempty(parts)
        written = str2double(text);
    else
        written = max([str2double(parts{1}), 1]) * 10 ^ str2double(parts{2});
    end
    test_case.verifyEqual(written, value, 'RelTol', 1e-9, sprintf( ...
        '%s: the label "%s" says %g', label, text, value));
end

function verify_fits_box(test_case, box, text)
% VERIFY_FITS_BOX  text, put in box, must be no wider than the box; the box's String is
%   left as text.
    box.String = text;
    test_case.verifyLessThanOrEqual(box.Extent(3), box.Position(3), ...
        sprintf('"%s" fits the %s box at [%g %g]', text, box.Style, box.Position(1:2)));
end

function extent = widest_entry(menu)
% WIDEST_ENTRY  [width height] in pixels of the widest and the tallest of a popup menu's
%   entries, each measured as the Extent of a hidden text control in the menu's font,
%   since a menu's own Extent need not say which entry it measured.
    probe = uicontrol(menu.Parent, 'Style', 'text', 'Visible', 'off', 'Units', 'pixels', ...
        'FontName', menu.FontName, 'FontUnits', menu.FontUnits, ...
        'FontSize', menu.FontSize, 'FontWeight', menu.FontWeight, ...
        'FontAngle', menu.FontAngle);
    extent = [0, 0];
    for entry = cellstr(menu.String)'
        probe.String = entry{1};
        extent = max(extent, probe.Extent(3:4));
    end
    delete(probe)
end

function name = control_name(control)
% CONTROL_NAME  A control, a uipanel or the scale bar, for a message: its style and
%   text, its tag (a rule) or 'holder' (a flat button's), and its position in figure
%   pixels.
    if isprop(control, 'Style')
        name = sprintf('%s "%s"', control.Style, strjoin(cellstr(control.String), '|'));
    elseif isa(control, 'matlab.graphics.axis.Axes')
        name = 'scale bar';
    elseif ~isempty(control.Tag)
        name = control.Tag;
    else
        name = 'flat button holder';
    end
    name = sprintf('%s at %s', name, mat2str(round(getpixelposition(control, true), 1)));
end

function check_click_zooms(test_case, fig, label)
% CHECK_CLICK_ZOOMS  A normal click 30% across and 20% down the frame, clear of the dock
%   over its bottom, must recentre on the complex point under it at the current
%   resolution, divide the width by 1 / zoom_rect_frac and draw the frame there.
    state = window_state(fig);
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    fig.CurrentPoint = (shown(1:2) - 1 + [0.3, 0.8] .* shown(3:4)) ./ window(3:4);
    fig.SelectionType = 'normal';
    pixel = fig.CurrentAxes.CurrentPoint(1, 1:2);
    % within a percent, or a pixel and a half on a small frame, where the figure's
    % normalized CurrentPoint can round a pixel off
    test_case.verifyEqual(pixel ./ state.resolution, [0.3, 0.2], 'AbsTol', ...
        max(0.01, 1.5 ./ state.resolution), ...
        [label, ': the click lands 30% across, 20% down the frame']);
    expected_center = complex_at_pixel(pixel, state.center, state.width, state.resolution);
    expected_width = state.zoom_rect_frac * state.width;
    press_and_release(fig);
    test_case.verifyEqual(state.center, expected_center, [label, ': click centre']);
    test_case.verifyEqual(state.width, expected_width, 'RelTol', 4 * eps, ...
        [label, ': click width']);
    verify_drawn_frame(test_case, fig, [label, ', after a click']);
end

function control = find_control(fig, callback_name)
% FIND_CONTROL  The one uicontrol of fig whose Callback is the nested callback_name.
    controls = findall(fig, 'Type', 'uicontrol');
    control = controls(arrayfun(@(h) isa(h.Callback, 'function_handle') && ...
        endsWith(func2str(h.Callback), callback_name), controls));
    assert(isscalar(control), 'no single control calls %s', callback_name);
end

function caption = caption_named(fig, words)
% CAPTION_NAMED  The dock's captions (ROW_CAPTION) whose text is words: text objects in
%   the dock's axes, tagged row_caption.
    caption = findall(fig, 'Type', 'text', 'Tag', 'row_caption', 'String', words);
end

function verify_caption_left_of(test_case, caption, control, label)
% VERIFY_CAPTION_LEFT_OF  caption must sit left of control, 5 pixels from it, level
%   with its middle, its text ending before the control begins.
    test_case.verifyEqual(caption.Position(1) + caption.UserData + 5, control.Position(1), ...
        'AbsTol', 1e-6, [label, ': 5 pixels left of its control']);
    test_case.verifyEqual(caption.Position(2), control.Position(2) + ...
        control.Position(4) / 2, 'AbsTol', 1e-6, [label, ': level with its middle']);
    test_case.verifyLessThanOrEqual(caption.Extent(1) + caption.Extent(3), ...
        control.Position(1), [label, ': its text clear of the control']);
end

function states = control_states(controls, skip_string)
% CONTROL_STATES  Each control's Visible, Enable, Style, Callback (as text), String,
%   TooltipString (as char, B2.34) and CData, the icon, with the String left empty where
%   skip_string is true.
    for k = numel(controls):-1:1
        control = controls(k);
        callback = control.Callback;
        if isa(callback, 'function_handle')
            callback = func2str(callback);
        end
        text = control.String;
        if skip_string(k)
            text = '';
        end
        states(k, 1) = struct('Visible', char(control.Visible), ...
            'Enable', char(control.Enable), 'Style', control.Style, ...
            'Callback', callback, 'String', {text}, ...
            'TooltipString', char(control.TooltipString), 'CData', control.CData);
    end
end

function ratio = contrast_ratio(colour_a, colour_b)
% CONTRAST_RATIO  WCAG 2 contrast ratio of two sRGB colours, RGB triplets in [0, 1]: from 1
%   (the same luminance) to 21 (black against white).
    luminances = sort([relative_luminance(colour_a), relative_luminance(colour_b)], ...
        'descend');
    ratio = (luminances(1) + 0.05) / (luminances(2) + 0.05);
end

function luminance = relative_luminance(colour)
% RELATIVE_LUMINANCE  WCAG 2 relative luminance of an sRGB colour, an RGB triplet in [0, 1].
    linear = colour / 12.92;
    bright = colour > 0.04045;
    linear(bright) = ((colour(bright) + 0.055) / 1.055).^2.4;
    luminance = [0.2126, 0.7152, 0.0722] * linear(:);
end

function frame = drawn_frame(test_case, fig)
% DRAWN_FRAME  The depth map drawn in fig: the CData of its one 2-D image.
    images = findall(fig, 'Type', 'image');
    depths = images(arrayfun(@(h) ismatrix(h.CData), images));
    test_case.assertSize(depths, [1, 1], 'one depth image');
    frame = depths.CData;
end

function verify_drawn_frame(test_case, fig, label)
% VERIFY_DRAWN_FRAME  The 2-D image drawn must be the current frame in the current mode,
%   at the window's search cap.
    state = window_state(fig);
    expected = frame_values(state.width, state.center, state.resolution, ...
        state.depth_levels, state.colour_mode, state.computation_mode, [], ...
        state.max_search_depth);
    test_case.verifyTrue(isequaln(drawn_frame(test_case, fig), expected), ...
        sprintf('frame drawn after %s', label));
end

function [movie_name, movie_warning] = temporary_movie_folder(test_case, name)
% TEMPORARY_MOVIE_FOLDER  Make a temporary folder the current folder for a test that
%   presses Make Movie, close again any parallel pool Make Movie's parfor loops open, and return the
%   file name Make Movie gives a movie called name, with the profile's extension, and the
%   warning Make Movie gives: name.mp4 and none where FIND_FFMPEG finds an ffmpeg, or
%   name.avi and movie_profile:no_ffmpeg where it does not, its once-a-session notice
%   made new for the test (MOVIE_PROFILE).
    test_case.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
    if ~isempty(find_ffmpeg())
        [movie_name, movie_warning] = deal([name, '.mp4'], '');
    else
        clear('movie_profile');
        [movie_name, movie_warning] = deal([name, '.avi'], 'movie_profile:no_ffmpeg');
    end
    if ~isempty(ver('parallel')) && isempty(gcp('nocreate'))
        test_case.addTeardown(@() delete(gcp('nocreate')));
    end
end

function [rgb, limits] = shown_supersampled(width, center, state, factor)
% SHOWN_SUPERSAMPLED  The frame of width at center, in 8-bit levels, computed at factor
%   samples a pixel across and down on SUPERSAMPLED_FRAME's finer frame, coloured as
%   SHOW_FRAME colours it (DEPTH_TO_RGB with COLOUR_SCALE's rows, as TEST_FRAME_RGB
%   checks), and each pixel's samples averaged; and the finer frame's colour limits.
    [sub_width, sub_resolution] = supersampled_frame(width, state.resolution, factor);
    frame = frame_values(sub_width, center, sub_resolution, state.depth_levels, ...
        state.colour_mode, state.computation_mode, [], state.max_search_depth);
    [n_colours, limits] = colour_scale(frame);
    samples = 255 * depth_to_rgb(frame, escape_colormap(state.cmap_name, n_colours));
    samples = reshape(samples, factor, state.resolution(2), factor, state.resolution(1), 3);
    rgb = reshape(mean(mean(samples, 1), 3), state.resolution(2), state.resolution(1), 3);
end

function rgb = shown_frame(frame, cmap_name)
% SHOWN_FRAME  frame as SHOW_FRAME draws it with the colormap cmap_name, read back from
%   the screen, one sample per frame pixel, as TEST_COLOUR_SCALE reads it: drawn in a
%   hidden figure of 6 screen pixels per frame pixel, with a state in movie mode, which
%   colours a frame as explore mode does but sets no callbacks.
    state = explorer_state();
    state.app_mode = 'movie';
    state.cmap_name = cmap_name;
    [rows, cols] = size(frame);
    fig = figure('Visible', 'off', 'WindowStyle', 'normal', 'Units', 'pixels', ...
        'Position', [0, 0, 6 * cols, 6 * rows]);
    closer = onCleanup(@() close(fig));
    state.frame_axes = axes(fig, 'Position', [0, 0, 1, 1]);
    show_frame(state, frame);
    shot = getframe(state.frame_axes);
    y = round(((1:rows) - 0.5) / rows * size(shot.cdata, 1) + 0.5);
    x = round(((1:cols) - 0.5) / cols * size(shot.cdata, 2) + 0.5);
    rgb = shot.cdata(y, x, :);
    clear closer
end

function verify_plain_values(test_case, handle, label, seen)
% VERIFY_PLAIN_VALUES  Every value the function handle holds, and every value held by a
%   function handle among them, must be a number, a logical, a char or a string, or a
%   struct of such values, as the movie's reference orbit is: no handle object, such as
%   the window's EXPLORER_STATE or a graphics object, nor a Java object, to go to the
%   parfor workers with it (B2.29, O2.2).
%   A nested function's handle holds its parent's workspace, which can hold the handle
%   itself, as KEYFRAME_RENDERER's does; seen, the functions already looked into, a
%   cell array, keeps such a handle from being looked into again.
    if nargin < 4
        seen = {};
    end
    info = functions(handle);
    if ~isfield(info, 'workspace') || any(strcmp(seen, info.function))
        return  % a named function holds no values; a seen one was checked
    end
    seen{end + 1} = info.function;
    for workspace = reshape(info.workspace, 1, [])
        verify_plain_struct(test_case, workspace{1}, label, seen);
    end
end

function verify_plain_struct(test_case, values, label, seen)
% VERIFY_PLAIN_STRUCT  VERIFY_PLAIN_VALUES for each field of a scalar struct.
    for name = reshape(fieldnames(values), 1, [])
        value = values.(name{1});
        if isa(value, 'function_handle')
            verify_plain_values(test_case, value, [label, ', ', name{1}], seen);
        elseif isstruct(value) && isscalar(value)
            verify_plain_struct(test_case, value, [label, ', ', name{1}], seen);
        else
            test_case.verifyTrue(isnumeric(value) || islogical(value) || ...
                ischar(value) || isstring(value), ...
                sprintf('%s: %s is a %s', label, name{1}, class(value)));
        end
    end
end

function names = files_here()
% FILES_HERE  Names of the files in the current folder, folders left out, a row cell.
    listing = dir();
    names = reshape({listing(~[listing.isdir]).name}, 1, []);
end

function press_waitbar_cancel(presser, ~)
% PRESS_WAITBAR_CANCEL  Timer callback: once a waitbar with its Cancel button is open,
%   press Cancel, by calling the button's callback, and stop the timer.
    button = findall(findall(groot, 'Tag', 'TMWWaitbar'), 'Type', 'uicontrol');
    if isscalar(button)
        button.Callback(button, []);
        stop(presser);
    end
end

function rmappdata_if_set(object, names)
% RMAPPDATA_IF_SET  Remove each of the application data names from object, if set.
    for name = names
        if isappdata(object, name{1})
            rmappdata(object, name{1});
        end
    end
end

function close_new_figures(old_figures)
% CLOSE_NEW_FIGURES  Close every figure not in old_figures.
    figures = findall(groot, 'Type', 'figure');
    delete(figures(~ismember(figures, old_figures)));
end

function press_and_release(fig)
% PRESS_AND_RELEASE  Press and let go of the mouse button at fig's CurrentPoint, without moving it.
%   A left press on the frame zooms only when it is let go (EXPLORE_PRESS), so a click
%   is the button-down callback and then, if the press installed one, the button-up.
    press = fig.WindowButtonDownFcn;
    press(fig, []);
    release = fig.WindowButtonUpFcn;
    if ~isempty(release)
        release(fig, []);
    end
end

function click_middle(fig)
% CLICK_MIDDLE  A left click in the middle of fig's frame (PRESS_AND_RELEASE).
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    fig.CurrentPoint = (shown(1:2) - 1 + 0.5 * shown(3:4)) ./ window(3:4);
    fig.SelectionType = 'normal';
    press_and_release(fig);
end

function [moved, during, pixel] = drag(fig, from, to)
% DRAG  Press the left button at from, move to to, both fractions of the frame shown
%   (across from the left, up from the bottom), and let go: the pointer's movement in
%   frame pixels, [right down]; what the window was while the button was held, a
%   struct; and the frame pixel it was let go at.
    window = getpixelposition(fig);
    shown = getpixelposition(fig.CurrentAxes);
    at = @(f) (shown(1:2) - 1 + f .* shown(3:4)) ./ window(3:4);
    state = window_state(fig);
    fig.SelectionType = 'normal';
    fig.CurrentPoint = at(from);
    start = fig.CurrentAxes.CurrentPoint(1, 1:2);
    press = fig.WindowButtonDownFcn;
    press(fig, []);
    fig.CurrentPoint = at(to);
    pixel = fig.CurrentAxes.CurrentPoint(1, 1:2);  % before the limits move with it
    moved = pixel - start;
    motion = fig.WindowButtonMotionFcn;
    motion(fig, []);
    rect = 'none';
    if isscalar(state.zoom_rect) && isgraphics(state.zoom_rect)
        rect = char(state.zoom_rect.Visible);
    end
    during = struct('pointer', fig.Pointer, 'cdata', fig.PointerShapeCData, ...
        'hotspot', fig.PointerShapeHotSpot, 'rect', rect, ...
        'xlim', fig.CurrentAxes.XLim, 'ylim', fig.CurrentAxes.YLim);
    during.computed = {state.center, state.width};
    release = fig.WindowButtonUpFcn;
    release(fig, []);
end
