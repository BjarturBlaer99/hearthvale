# Glow and grading (plan, 2026-12-13)

The user asked to "add shaders" and chose **"Glow and grading"**: one effect over the whole
screen in which lamps, fires, crystals and lava glow softly, the colours are graded a little warmer
by day and cooler by night, and the corners darken slightly. They also chose **"Keep it still"**:
no wind or sway, and CLAUDE.md's still-world rule stands. They did not pick richer water and lava,
outlines and hit effects, or a retro screen: none of those is in this plan.

**Status: finished.** The user approved the plan as recommended ("Approve as recommended") and
each step (below); merged into `main` as pull request 16 on 2026-12-13. **The user played it by hand the
same day: "it feels right".**

## 1. How light is drawn today

- **`AreaLighting`** (`world/areas/area_lighting.gd`), one per area: a `CanvasModulate` with the
  ambient colour (clear outdoors by day, the hour's colour outdoors, warm dim in a house, cool dim in
  a dungeon, near black in a `dark` area), and up to 14 `PointLight2D`s filled every frame from
  `AreaController.scene_lights()`. A `POOL` ("mix") shows what it reaches; a `GLOW` ("add") is the
  bloom round a flame, a lamp, a crystal. Fires flicker there (`FLICKER`); the rest is steady.
- **`Ambience`**: what kind of place an area is, the tile lights (hearths, candles, lamps, marsh
  lanterns), the night rules for a lamp's glow (`NIGHT_GLOW_REACH`, `NIGHT_POOL_COLOR`).
- **`LavaGlow`**: the Ember Hollow's lava as at most 12 steady `GLOW`s, one per 3x3 block.
- **`WindowGlow`**: lit panes drawn unshaded from dusk to dawn.
- **Three shaders**, all `canvas_item`, all in the world's canvas: `Mist` (a still cloud texture,
  stepped in four), `WaterSurface` (the water's glint, foam and swell) and `Reflections`. None reads
  the screen.
- **`project.godot`**: the `gl_compatibility` renderer (OpenGL 3.3), a 640x360 picture stretched as
  `canvas_items` at a whole-number scale, nearest filtering, 2D transforms snapped to the pixel,
  physics interpolation on. **With `canvas_items` the screen is drawn at the window's size** (the
  laptop's 1920x1080 window is 3 window pixels to a game pixel), so a screen shader runs on every
  window pixel and must make its own output pixel-sized.
- **The layers:** the world is canvas layer 0 (the `CanvasModulate` and the lights act there only);
  the HUD (`ui/area_hud.tscn`) is a `CanvasLayer` at layer 1, and so is build mode's ghost
  (`BuildMode.GHOST_LAYER`). Nothing else is on a canvas layer. The title and the ending are scenes
  of their own.
- **What play depends on:** `LightRules` (the crypt's dark: `brightness_at()`, `lights()`), and
  `AreaController.holds_at()` (a Bogwisp has a body only in the Lantern's light or the burning marsh
  lanterns'). Both are rules, not pictures: no shader can change them. What a shader *can* do is
  make the picture lie about them, and that is what section 5 guards against.

## 2. How it would be done in this renderer

**The engine's own glow is not used.** Godot's glow and colour adjustments live on a
`WorldEnvironment` (`Environment.glow_*`, `adjustment_*`). In the Compatibility renderer 2D is drawn
in low dynamic range only (no `hdr_2d`), glow there has no control over its levels and size, and the
docs up to 4.2 call the adjustments Forward+ and Mobile only. Even where it works it is the wrong
tool here: it picks what glows by brightness alone, so at noon every pale wall and stone path would
glow, and it blurs at the window's resolution, smooth rather than in pixels. (Checked on
2026-12-13 against the engine's docs, issue godotengine/godot#66455 and the forum; step 1 confirms
on this machine in a few minutes, and the plan does not depend on the answer.)

**A hand-written screen shader instead**, one pass:

- `ScreenEffects` (`world/areas/screen_effects.gd`), made by the area as it makes `AreaLighting`: a
  `CanvasLayer` at **layer 1** holding one full-screen `ColorRect` with a `canvas_item` shader that
  reads `hint_screen_texture` (`filter_nearest`). **The HUD and the build ghost move up to layer 2**
  (one line each), so the effect sees the world and nothing drawn over it. The effect's layer has no
  `CanvasModulate` and no lights reach it, so it is neither tinted nor lit itself.
- **Pixel-sized:** the shader is told the window pixels to a game pixel and where the picture starts
  in the window (from the viewport's final transform: it holds at 2x, 3x, 4x and fullscreen with its
  bars). The grade is worked on each pixel's own colour, which is already in blocks; the vignette and
  the glow are worked once per game pixel (`floor(FRAGCOORD / scale)`) and sample the screen at game
  pixel centres, so every 3x3 block is one colour and nothing is blurred.
- **Grade** (section 3), **vignette** (section 4) and **glow** (section 5) are three parts of the same
  pass. A pixel far from any glow pays one sample of the screen and a little arithmetic.
- **The numbers are data**: `data/rules/screen.json` (grade by the hour, the vignette, the glow),
  read by a pure `ScreenLook` (`core/art/screen_look.gd`), as `DayClock` reads `time.json`. The
  shader is a mirror of `ScreenLook`'s functions, which the tests hold.
- **What it covers:** every area, indoors and out, underground and the crypt (with the exceptions
  in sections 3 to 5). **Not the HUD, menus, tips, the tracker, the build bar or ghost, the title
  or the ending** (recommended: Q8). The pause menu is on the HUD: the world behind it stays graded.
- **A Settings line**, "Screen effects: On/Off" (`SettingsData.SCREEN_EFFECTS`, the settings file,
  not the save; on by default): off, the layer is hidden and the screen is exactly as today.

## 3. The grade

- **The problem with "warmer by day":** the vibrant plan made noon plain white light ("Daylight
  only", the user's word), and `time.json`'s light is white from 07:30 to 17:00. A warm tint over the
  whole picture at noon would undo that.
- **Recommended (Q1): warm the shadows and middle tones, never the whites; cool them at night.**
  The grade adds a small shift to each colour, weighted by how far it is from both black and white
  (most in the middle tones, nothing at pure white, nothing at black). By day the shift leans warm
  (a touch more red and yellow, a touch less blue: about 3 to 4 per cent at the middle); at night it
  leans cool (blue-violet), and the warm lamps, windows and fires, being bright, keep their warmth
  against it. Dawn and dusk ease between, with `time.json`'s hours. White stays white at noon and
  black stays black in the crypt.
- **By the hour outdoors only.** Indoors, underground and in the Ember Hollow the grade is neutral:
  their ambient colours already set their mood (recommended: Q4). The crypt and any `dark` area:
  neutral, always.
- **Steady:** the grade changes with the clock's minutes, as the light already does; it adds no
  motion of its own.
- **WindowGlow's panes, the night monsters' tint, the mist:** all in the world, all graded; the
  grade leaves bright colours almost alone, so the panes stay warm.

## 4. The vignette

- The corners darken by multiplying, never brightening: nothing within about 55 per cent of the
  half-diagonal from the middle, then a smooth fall to **about 12 per cent darker at the very
  corners** (recommended: Q2), worked per game pixel.
- **Off in a `dark` area** (the crypt): the dark already frames the screen, and a torch's pool near
  a corner, drawn lit by the rule, should look as lit as the rule says (recommended: Q5).
- The camera keeps the hero near the middle, so the vignette never falls on him; the HUD is above it.

## 5. The glow

- **What glows is the game's own list, not brightness.** `AreaLighting.shown` already holds this
  frame's lights. The `GLOW` ones (hearths, candles, lamps and lanterns once lit, torches, crystals
  in their colours, the lava's blocks, the hero's Lantern) are handed to the shader as at most 14
  emitters: where (in window pixels), how far, what colour, how strong. **A pale wall at noon never
  glows,** because no emitter is near it.
- **How a pixel glows:** inside an emitter's bloom circle (its glow radius times about 0.6, a few
  game pixels past the flame or the crystal), the shader samples the screen on a ring of game pixels
  1 and 2 away (16 samples and the middle), keeps only what is brighter than a threshold (the
  flame's own bright pixels), and adds it in the emitter's colour, fading to the circle's edge.
  The bloom is the flame's light spilling over its own edge: the existing `GLOW` lights stay as they
  are.
- **Still:** the bloom uses each light's own strength, not `AreaLighting`'s flicker, so it adds no
  motion. Over a fire that already flickers, the bloom follows the fire's pixels; the lava's stays
  steady as the lava's glow is. Nothing rises, drifts or pulses.
- **The crypt's dark (the rule play depends on):** the bloom adds only light taken from pixels that
  are already bright; a pixel in the dark (ambient 0.06) is never above the threshold, so the bloom
  can never brighten what the dark hides into view. In a `dark` area the glows are only those inside
  a rule's light already (`AreaController._inside_a_core()`), and **each emitter's bloom circle is
  held inside that rule's light** (a test). The grade is neutral and the vignette off there.
- **The Bogwisp:** **its light is never an emitter** (recommended: Q6), lit or unlit, flaring or
  not. Its see-through picture without a body and its whole picture in the light are drawn exactly as
  now, and the bloom has nothing of it to spread. `Enemy.glow_now()` marks its glow
  (`"bloom": false`), and `ScreenLook.emitters()` leaves it out (a test).
- **Smooth motion:** the emitters are put in window pixels from the camera's interpolated transform
  at the moment of drawing, or the bloom would lag a pixel behind a lamp while he walks on a fast
  screen. `tools/motion_film.gd` checks it (step 3).

## 6. What it costs, and how it is measured

- **`tools/perf.gd`, as the polish plan measured** (section 1 there): the same laptop, plugged in,
  the window 1920x1080, the twelve places in the same order. **A "before" run on the commit this
  plan starts from,** then an "after" run at the end of each step.
- **The fair number is the effect on and off in one run:** the tool's ablation hides each part in
  turn; it gains the part "screen effects" (the layer hidden), so the saving is read in the same
  process, minutes apart. The frame times between runs swing about twofold as the laptop warms
  (polish plan, section 1), so "before" and "after" runs are kept, but not leaned on.
- **The budget (recommended: Q7): at most 1 ms of frame time median in the heaviest place** (the
  village at night, the farm with every building at night, the Ember Hollow, the crypt). The cost is
  one copy of the screen and one pass over 2 million window pixels; the glow's 17 samples are paid
  only inside the bloom circles. If it costs more, fewer samples (8 on one ring) come first, then
  sampling a half-size copy for the glow.
- Draw calls: the effect is one more (two with the screen copy), in every area.
- The perf runs and the capture runs each open a game window that plays by itself for minutes;
  the session says so before each.

## 7. The steps

Each step ends with the whole suite green, the work committed by explicit paths (never `git add -A`),
before-and-after pictures in `docs/progress/shaders/`, a `tools/perf.gd` run, a note in
`docs/progress/LOG.md` and a stop for the user's review. No push. No number of play changes:
no timing, hit, collision, light radius or rule. The pictures come from `tools/capture.gd`, new
shots from 272.

### Step 1. The frame and the vignette

- `ScreenEffects` (layer 1) with the shader's frame: pixel scale and offset, the vignette only. The
  HUD and the build ghost to layer 2.
- `data/rules/screen.json` (the vignette's part), `ScreenLook` (pure): `vignette_at(point, size)`.
- Settings: "Screen effects: On/Off" (`SettingsData`, the `Settings` autoload, the menu's line; the
  pause menu's Settings page lists one more line).
- `tools/perf.gd`: the "screen effects" part; the "before" run first, then the "after".
- **Tests:** `ScreenLook`'s vignette (1 in the middle, never above 1, the corner's value, the same in
  every quarter); `SettingsData` (the line, its label, the round trip, an old settings file reads
  On); the area has its `ScreenEffects` between the world and the HUD, hidden with the setting off,
  vignette off in a `dark` area; the HUD's and the ghost's layer is 2. **A windowed check**
  (`tools/screen_check.gd`, needs a window, saves nothing): draws a known picture, reads the screen
  back and checks the middle untouched, the corners darker, the HUD's pixels untouched, each 3x3
  block one colour.
- **Pictures:** the village at noon, the farmhouse, a quarry floor, each before and after, and the
  setting's line.

### Step 2. The grade

- `screen.json` gains the grade by the hour (warm shift by day, cool by night, eased between);
  `ScreenLook.grade_at(minute, kind, dark)` and `graded(color, shift)`; the shader's grade, the
  area handing it the shift each minute (the light already changes there).
- **Tests:** white stays white and black stays black at every hour; a middle tone is warmer by day
  and cooler at night; neutral indoors, underground and in a `dark` area; the hours read from data
  (`problems()` for a broken file, as `DayClock` has). The windowed check gains: white at noon reads
  back white, the HUD untouched.
- **Pictures:** the village at 06:30, 12:00, 18:30 and 22:00, each before and after; Willowmere at
  night; the farmhouse.

### Step 3. The glow

- `ScreenLook.emitters(shown, canvas)`: the `GLOW` lights, without the Bogwisp's, at most 14, in
  window pixels; `bloom_radius()`; the shader's bloom. `Enemy.glow_now()` marks its glow.
- **Tests:** a pale emitter-free spot gets no glow; a dark pixel gets none whatever is near; the
  wisp's light is never an emitter (lit, unlit, flaring); in the crypt every bloom circle lies inside
  a rule's light; the emitters are the steady strengths, not the flicker. The windowed check gains:
  a bright pixel near an emitter spreads, the same pixel with no emitter does not, the output in
  3x3 blocks.
- **Pictures:** the village at night (lamps, windows), the farmhouse's hearth and lamp, a crystal
  (the keep's switch, floors 7 to 9), the Ember Hollow's lava, the crypt by a torch, Willowmere at
  night with a Bogwisp in and out of the Lantern's light; and `tools/motion_film.gd rate=120` walking
  past a lamp.

## 8. Not in this

Richer water or lava, outlines, hit effects, a retro screen (scanlines, curvature, noise), wind,
sway, any new motion, new art, the title's and the ending's look, any change to `LightRules`, the
lights' radii, `holds_at()` or the crypt's dark, and no new save version (the setting is in the
settings file).

## 9. Risks

- **The crypt or a Bogwisp given away by the picture.** Guarded in section 5, each by a test.
- **Pixel-crispness at other window sizes and fullscreen.** The scale and offset come from the
  viewport each frame; the windowed check runs at 2x and 3x.
- **The bloom a pixel behind a moving lamp** on a 120 Hz screen: interpolated positions, a film.
- **Intel graphics cost.** The budget and its fallbacks (section 6).
- **Tests that read a layer or count the HUD's parts** may need the new layer number.
- **The engine's screen copy and `canvas_items` stretch.** If the screen texture comes back at the
  640x360 picture's size rather than the window's on this renderer, the shader simply works at one
  sample per game pixel, which is what it wants anyway; step 1's windowed check finds out which.

## 10. Questions, each with a recommendation

1. **Does a warmer grade by day break "Daylight only"?** A warm tint over everything would.
   **Recommended: warm the shadows and middle tones only, never the whites** (section 3): noon's
   white light stays white, and the picture still feels warmer. The other ways: warm only at the
   golden hours (dawn and dusk) and neutral 07:30 to 17:00; or a faint warmth over everything,
   noon no longer plain white.
2. **How strong are the glow and the vignette?** **Recommended: soft.** The vignette about 12 per
   cent at the very corners, nothing in the middle half; the bloom a few game pixels past the
   flame, about as strong again as the light's own glow there. Both in `screen.json`; the user sees
   them in step 1's and step 3's pictures and can ask for stronger or weaker before going on.
3. **A Settings switch?** **Recommended: yes, one line, "Screen effects: On/Off",** on by default,
   in the settings file (not the save). Off is the screen exactly as today, for a slow machine or a
   taste. No separate strength settings.
4. **Indoors and underground, a grade?** **Recommended: neutral.** Houses are warm and dungeons cool
   by their ambient colour already; a grade by the hour there would only make the clock show
   through walls.
5. **In the crypt?** **Recommended: the glow only** (torches and the Lantern, held inside their
   lights), no grade and no vignette, so what the rule says is lit looks lit, and nothing else.
6. **The Bogwisp's own light?** **Recommended: never bloomed,** so its being seen or not is exactly
   as now.
7. **The cost?** **Recommended: at most 1 ms median at 1920x1080 in the heaviest place,** measured
   by `tools/perf.gd` with the effect on and off in the same run, and a "before" run on the commit
   this starts from. Over budget: fewer samples first.
8. **The title and the ending?** **Recommended: left as they are.** They are painted pictures with
   their own light; the effect is for the world in play.
9. **The order of the steps?** **Recommended: frame and vignette, then the grade, then the glow,**
   smallest first, so the layer, the pixel size and the cost are settled before the glow that
   leans on them.

## Step 1 as built (2026-12-13): the frame and the vignette

**Approved (2026-12-13, "Approve, start step 2").** Not played by hand.

- **`ScreenEffects`** (`world/areas/screen_effects.gd`): a 640x360 `ColorRect` (named `Look`) on a
  `CanvasLayer` named `ScreenEffects` at `ScreenEffects.LAYER` (1), made by the area's
  `_add_ambience()` and kept as `area.screen_effects`. Its shader reads the screen
  (`hint_screen_texture`, `filter_nearest`) at each window pixel's own place, so the picture is read
  as drawn, and multiplies it by the vignette, worked once per game pixel (`floor(UV * picture)`).
  It never takes a click (`mouse_filter` ignore) and names no autoload, so a tool script can make
  one. The world's `CanvasModulate` and lights stay on layer 0 and don't touch it.
- **The HUD (`ui/area_hud.tscn`) and build mode's ghost (`BuildMode.GHOST_LAYER`) are at layer 2**,
  both as before among themselves.
- **`data/rules/screen.json`** (`"vignette": {"from": 0.55, "corner": 0.12}`), read by
  **`ScreenLook`** (`core/art/screen_look.gd`, pure: `vignette_at()`, `corner_for()`,
  `does_nothing()`, `problems()`), `GameState.screen_look()`, the registry's `RULES_SCREEN`, the
  rules schema and `docs/data/rules_screen.example.json`.
- **None in a `dark` area:** the crypt's layer is hidden, so its screen is neither read nor touched.
- **Settings' eighth line, "Screen effects: On/Off"** (`SettingsData.SCREEN_EFFECTS`, under
  `display` in the settings file; a file without it reads On), followed at once by the area
  (`_screen_effects_changed()`). The settings box is a line (11 px) taller.
- **`tools/screen_check.gd`** (needs a window, saves nothing): a grey world, the look, a "HUD" patch
  on layer 2; read back at 3x and 2x. Every check holds: the middle exactly as drawn (808080), the
  far corner x0.880 (707070), the HUD's patch untouched, every game pixel one colour, and the corner
  as drawn with the look off.
- **`tools/perf.gd`** hides the part `screen_effects` in turn.

**Tests:** `tests/core/art/screen_look_test.gd` (7), `tests/world/screen_effects_test.gd` (5);
`settings_data_test.gd` and `menus_test.gd` carry the eighth setting. The whole suite: 1,696 cases,
0 failures. (`menus_test.gd` run on its own still hangs at its second case, as the log noted on
2026-12-06; in the whole suite it passes.)

**Pictures** (`docs/progress/shaders/step-1/`, before on the left, after on the right, each half
size): capture shots 272 to 277, the village at noon and at 22:00, the farmhouse at 21:00, quarry
floor 5, the crypt (unchanged but for its torches' flicker), the settings; and two corners at full
size, the village at noon and floor 5. The vignette is soft, as Q2 asked: the very corners 12 per
cent darker, nothing in the middle half.

**The numbers** (`tools/perf.gd`, the laptop plugged in, the window 1920x1080, the twelve places;
raw in `docs/progress/shaders/step-1/perf/`):

| Place | Frame ms before -> after (median) | GPU ms before -> after | Draw calls | Hiding the look in the same run saves |
|---|---|---|---|---|
| Village, noon | 2.51 -> 3.27 | 0.93 -> 1.43 | 73 -> 74 | -0.45 ms |
| Village, night | 2.18 -> 2.82 | 1.19 -> 1.51 | 77 -> 78 | -0.06 ms |
| Homestead, every building | 2.27 -> 2.18 | 0.90 -> 1.35 | 62 -> 63 | -0.12 ms |
| Homestead, every building, night | 2.35 -> 2.18 | 1.40 -> 1.34 | 64 -> 65 | 0.05 ms |
| Homestead, animals | 3.39 -> 4.10 | 1.38 -> 1.73 | 219 -> 220 | 0.07 ms |
| Willowmere, night | 4.48 -> 5.01 | 3.67 -> 4.56 | 63 -> 64 | 0.34 ms |
| North Fields | 3.75 -> 2.43 | 1.38 -> 1.32 | 76 -> 75 | (not measured) |
| Old Wood | 2.28 -> 2.41 | 1.08 -> 1.52 | 80 -> 81 | 0.10 ms |
| Quarry, floor 7 | 2.00 -> 2.99 | 1.42 -> 2.32 | 38 -> 39 | 0.98 ms |
| The keep | 1.90 -> 2.43 | 1.51 -> 1.65 | 62 -> 63 | -0.51 ms |
| The crypt (no look) | 3.85 -> 4.20 | 3.72 -> 3.12 | 63 -> 63 | (hidden there) |
| The farmhouse, 21:00 | 2.81 -> 2.47 | 2.20 -> 1.71 | 36 -> 37 | 0.23 ms |

- **One draw call more** in every place with the look, none in the crypt.
- **The cost is inside the budget (Q7, 1 ms) and mostly inside the noise.** Hiding the look in the
  same run saved between -0.5 and +1.0 ms, and a part that saves less than about 0.5 ms is within
  this laptop's noise (polish plan, section 1); the crypt, which has no look, moved by as much as
  the places that do. The GPU's median rose by about 0.4 ms in most places, the most on floor 7
  and in Willowmere (0.9 ms), which is what one read of a 1920x1080 screen should cost on Intel
  graphics. Step 3's glow adds samples only round the lights; it will be measured the same way.

**Known issues:** none found. The title and the ending have no look (Q8).

**For CLAUDE.md (the coordinator's):** the shaders plan, step 1 built; the HUD and build mode's
ghost are at canvas layer 2 and the look at 1; Settings has eight lines ("Screen effects" last); a
test that lists the settings carries eight; capture shots end at 277 (272 to 277 the shaders
plan's); `tools/screen_check.gd` among the commands (needs a window).

## Step 2 as built (2026-12-13): the grade

**Approved (2026-12-13, "Approve, start step 3").** Not played by hand.

- **`data/rules/screen.json`** gains `"grade"`: a shift (red, green, blue) at seven times of the
  day, the light's own times in `time.json`: a warm morning at 06:00 (+0.040, +0.010, -0.030), the
  day from 07:30 to 17:00 (+0.035, +0.012, -0.030), a warmer dusk at 18:30 (+0.045, +0.012,
  -0.035), turning at 19:45 (0, 0, +0.010), and the night from 21:00 to 02:00 (-0.020, -0.004,
  +0.035). Eased between, as the day's light is.
- **`ScreenLook`**: `grade_at(minute, outdoors, dark)` (none indoors, underground or in a dark
  area), `grade_weight(luma)` (4 l (1 - l): 1 in the middle tones, 0 at black and at white),
  `graded(color, shift)` (the shader's own sum), and `problems_of_grade()` (each entry, its range
  of -0.1 to 0.1, and the order of the day). `GameState.screen_look()` passes the day's start.
- **The shader** grades each pixel's own colour before the vignette; **the area** hands it the
  hour's shift in `_update_light()` each frame (`ScreenEffects.set_grade()`, which sets the shader
  only when it changes). The schema and the example carry the grade.
- **"Daylight only" holds:** white reads back white at noon and black stays black (the windowed
  check); the middle grey 808080 reads 898378 at noon. Indoors (the farmhouse) only its fires'
  flicker differs between the pictures.

**Tests:** `screen_look_test.gd` (13: white and black at every hour, the crypt's dark barely
moved, warmer by day and cooler at night, eased between, none indoors or in the dark, the weight,
broken grades named), `screen_effects_test.gd` (7: the area's grade follows the hour, none in the
farmhouse or on quarry floor 5, whose vignette stays). `tools/screen_check.gd` gains the noon's
grade: every check holds at 3x and 2x. The whole suite: 1,704 cases, 0 failures.

**Pictures** (`docs/progress/shaders/step-2/`, step 1 on the left, step 2 on the right): shots 272
(noon), 273 (22:00), 274 (the farmhouse), 278 (06:30), 279 (18:30) and 280 (Willowmere at 22:00),
each at half size and its middle at full size. The grade is slight, as the plan asked.

**The numbers** (`tools/perf.gd`, the same laptop and window; raw in
`docs/progress/shaders/step-2/perf/`, step 1's run as "before"): no draw call more; the GPU's
median within 0.2 ms of step 1's everywhere the look is (the crypt, which has none, moved 0.4 ms);
hiding the look in the same run saves -0.04 to 0.86 ms, inside the noise and the budget. The grade
costs nothing that can be measured here.

**Known issues:** none found.

**For CLAUDE.md (the coordinator's):** step 2 built; capture shots end at 280 (278 to 280 the
grade's); the grade is outdoors only, none in a house, underground or the crypt.

## Step 3 as built (2026-12-13): the glow

**Approved (2026-12-13, "Keep it, approve"), the glow kept in the crypt though its cost there is
over the 1 ms budget** (below). Not played by hand.

- **`data/rules/screen.json`** gains `"glow": { "reach": 0.6, "threshold": 0.7, "strength": 0.7 }`
  (the schema and the example too).
- **`ScreenLook`**: `bloom_radius()`, `emitters(shown, canvas)` (the GLOW lights not marked
  `"bloom": false`, at most 14, on the screen by the canvas transform), `over_threshold()`,
  `spread()` and `glow_added()` (the shader's own sums), and the glow's `problems()`.
- **The shader**, before the grade and the vignette: inside each emitter's bloom circle, the
  pixels round this art pixel (8 beside it, 8 two off) that are brighter than the threshold in
  their brightest part spill into it, in the emitter's colour, fading to the circle's edge, and
  the more so the less bright it is already. Worked once per art pixel (a game pixel outdoors,
  two indoors and underground, where the camera's zoom is 2), from the art pixels' own colours.
- **`ScreenEffects.set_lights()`**, from the area's `_update_light()`; the emitters are placed again
  at `RenderingServer.frame_pre_draw` with the camera's transform as it is drawn.
- **What blooms:** hearths, candles, lamps and lanterns once lit, torches, crystals, the lava's
  blocks, the furnace, lamp posts. **Never:** a Bogwisp's light (lit, unlit, flaring or darting:
  `Enemy.glow_now()` marks it) and **the hero's Lantern** (no flame of it is drawn on him, so its
  bloom would only light pale ground near him: a choice made in building).
- **Changed from the plan in building:**
  - every light blooms with the same strength, not its own: the night halves a lamp's glow
    (the polish plan's G6), and its bloom could not be seen at all;
  - the light spills onto what is not bright already: the first try brightened the lava and the
    braziers themselves rather than their edges.
- **The crypt:** no vignette, no grade; the layer shows while a torch's bloom is in sight, else it
  is hidden as in step 1. Every bloom circle, and the samples' reach past it, lies inside a rule's
  light (a test), and a pixel with only dark round it gets nothing (a test, and the windowed check).

**Checks:**
- **Tests:** `screen_look_test.gd` (21) and `screen_effects_test.gd` (12):
  - which lights are emitters, put by the camera, at most 14;
  - every light alike, never the flicker;
  - dark round a pixel gives nothing, a flame spills, what is bright takes none;
  - the fade to the edge, a bloom inside its light, broken rules named;
  - the farmhouse's flames at zoom 2;
  - nothing blooms in the village by day, and the lamps bloom at night;
  - none with the setting off;
  - the crypt's blooms inside the rules' lights;
  - the wisps and the Lantern never bloom.
- **The whole suite:** 1,717 cases, 0 failures.
- **`tools/screen_check.gd`** gains a white "flame": the grey beside it reads back exactly as
  `ScreenLook` says, the flame stays white, nothing changes past the bloom or with no light, and
  each game pixel round it is one colour. Every check holds at 3x and 2x.
- **`tools/motion_film.gd ... glow`** (the village at 22:00, 120 Hz): 231 pictures, 3 emitters in
  each, every one 0.000 game px from where the camera put its lamp in that picture.

**Pictures** (`docs/progress/shaders/step-3/`, step 2 on the left, step 3 on the right):
- shots 273 (the village's lamps at night), 274 (the farmhouse's hearth and candle), 276 (the
  crypt), 280 (Willowmere at night), and four new ones:
  - 281, a crystal in the keep;
  - 282, the Ember Hollow's lava;
  - 283, the crypt by its first torches;
  - 284, floor 8's Bogwisps by the Lantern, which do not bloom;
- each at half size, with a close crop where the glow is.

The glow is soft, as the plan asked: a warm rim round the flames, a red one round the crystal, a
faint warmth in the lava's dark crust, and only a little round a village lamp's small pane.

**The numbers** (`tools/perf.gd`, the same laptop and window; raw in
`docs/progress/shaders/step-3/perf/`):
- **Draw calls:** one more in three places.
- **Where nothing blooms or little does,** hiding the look in the same run saves -1.3 to 0.8 ms,
  as in step 2.
- **The crypt is over the budget.** Hiding the look there saved 1.9 ms in the full run, and 1.6 ms
  at the median of seven runs of the crypt alone. Those runs ranged from -0.2 to 3.7 ms as the
  laptop warmed.
- **Most of that is the layer itself.** Step 1 kept the layer hidden in the crypt; it now shows
  there for the torches. With the glow's sums taken out of the shader, the bare layer saved 0.6,
  2.1 and 2.8 ms in three runs.
- Eight samples in place of sixteen made no difference that could be measured.

**The choice:** keep the glow in the crypt as built, or leave a `dark` area with no layer at all,
as before this step. **The user kept it** ("Keep it, approve").

| place | frame ms, step 2 -> 3 | GPU ms, step 2 -> 3 | draw calls | hiding the look saves |
|---|---|---|---|---|
| crypt | 4.32 -> 5.97 | 3.55 -> 4.49 | 63 -> 64 | 1.94 |
| home | 2.42 -> 2.63 | 1.72 -> 1.92 | 37 -> 37 | -0.13 |
| homestead_animals | 3.84 -> 3.88 | 1.90 -> 1.69 | 220 -> 220 | -1.32 |
| homestead_built | 2.99 -> 2.24 | 1.38 -> 1.36 | 63 -> 63 | -0.07 |
| homestead_built_night | 2.10 -> 2.26 | 1.34 -> 1.36 | 65 -> 65 | -0.51 |
| keep | 2.30 -> 2.15 | 1.65 -> 1.63 | 63 -> 63 | -0.25 |
| north_fields | 2.41 -> 2.46 | 1.32 -> 1.32 | 75 -> 78 | 0.10 |
| old_wood | 2.58 -> 2.43 | 1.53 -> 1.76 | 81 -> 81 | -0.28 |
| quarry_deep | 3.00 -> 2.87 | 2.24 -> 2.31 | 39 -> 39 | 0.84 |
| village_night | 3.01 -> 3.56 | 1.52 -> 2.14 | 78 -> 81 | 0.30 |
| village_noon | 3.04 -> 3.63 | 1.35 -> 1.49 | 74 -> 75 | 0.19 |
| willowmere_night | 4.99 -> 4.96 | 4.53 -> 4.53 | 64 -> 64 | 0.42 |

**Known issues:**
- The crypt's cost, above.
- A village lamp's bloom is faint: its lit pane is two pixels. `glow.strength` in `screen.json`
  turns every light's bloom up or down.

**For CLAUDE.md (the coordinator's):**
- The shaders plan's three steps are built.
- Capture shots end at 284 (281 to 284 are the glow's).
- `tools/motion_film.gd` takes `glow`.
- A light marked `"bloom": false` never blooms (a Bogwisp's, the hero's Lantern).
- In the crypt the layer shows while a torch blooms.
