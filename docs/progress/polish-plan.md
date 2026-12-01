# Polishing the graphics and performance (plan)

The user's request, 2026-11-30: "now polish the graphics and performance of the game". Nothing
more specific was said, so this plan first measures and looks, then proposes.

## What the user has decided

Shown the plan on 2026-11-30, the user said **"Approve as recommended"**: every decision of
section 5 as recommended (D1 to D11; also in `docs/DECISIONS.md`). The order is **A, B, D, E, then
C**; A and B (no pixel changes) are built and shown together; step E may spend up to 60
generations. **Steps A and B are built (2026-12-01)** and approved the same day ("Approve, start
D", shown the summary and the before-and-after numbers): see "A and B as built" at the end. **Step D is built
(2026-12-01)** and approved the same day ("Approve, start E", shown the summary and the pictures
before and after): see "D as built" at the end. **Step E is built (2026-12-01)** and approved the
same day ("Approve E", shown the summary and the pictures before and after): see "E as built" at
the end. **Step C is built (2026-12-01)** and waits for the user's review, by eye on a fast
screen: see "C as built" at the end. With it the plan's five steps are built.

## 0. In short

- **The game runs well on this laptop** (Intel Core Ultra 5 135U, its built-in Intel graphics,
  1920x1080 window): 110 to 280 frames a second in the heaviest places. The 60 fps budget of
  `TECH_DESIGN.md` §11 holds almost everywhere. What hurts is **waiting and hitches**, not the
  frame rate: about a second's pause on the first area after the title, 140 to 260 ms on every
  area change (the budget is 200), and a 14 ms stall each time the farm changes (a till, a
  watering, a weed cleared), which drops a frame.
- **Most of that is three small things in code** (section 2): a slow lookup when the roofs' ridges
  are set up (100 to 180 ms of every outdoor load), the game's scripts compiled only when the first
  area loads (1.0 to 1.1 s), and the ground's details rebuilt whole for one changed cell.
- **The draw calls are mostly two things:** the ground's shading (200 to 340 of a dungeon's 355 to
  400 draw calls) and the homestead's overgrowth (each weed, log and rock draws its own shadow
  between pictures: about 260 of the farm's 364).
- **The worst-looking things** (section 3, pictures in `docs/progress/polish-plan/`): ponds and
  streams in a flat brown frame, fences that look like ladders or loose hurdles when they run
  north to south, the coop room furnished with bookshelves, a blank cream band for every room's
  back wall, lamp light that turns the grass neon green, and the corner box covering a third of the
  screen's width with lines the item bar already shows.
- **Five steps** (section 4), each stopped for review, most valuable first: A loads and hitches,
  B draw calls, C smooth motion on fast screens, D the look with the art we have (no
  generations), E new art from PixelLab (about 30 to 60 generations).
- **Eleven decisions** for the user (section 5).

## 1. How it was measured

**A new tool, `tools/perf.gd`** (committed with this plan; Godot loads nothing from it):

```
godot --path . -s res://tools/perf.gd -- <output_dir> [spot ...] [quick] [deps]
```

It sets each place up as `tools/playtest.gd`'s scenario does (at an hour), never saves (it points
the game at slot 957 and empties it at the end), turns vsync off, and for each place records: the
load (read, made, readied, first picture), then 240 frames standing and 240 walking (frame time
median, mean, 95th percentile and worst; the scripts' share, from the start of a frame's
processing to its drawing; the drawing's; the GPU's; draw calls, things drawn, primitives, video
memory; nodes, lights, who processes each frame, which `_draw()` runs every frame), then the same
with each part hidden or stopped in turn, then each part of the area's `_ready()` and `_process()`
timed on its own. `deps` also reads each thing the village needs one at a time, cold. It writes
`perf.json`, `perf.txt` and a picture of each place.

**The machine:** Godot 4.7.2, the Compatibility renderer (OpenGL 3.3), Intel Core Ultra 5 135U
with its Intel graphics, plugged in; the window 1920x1080 on the laptop's own screen
(2880x1800, **120 Hz**; the two other screens are 60 and 75 Hz).

**How far to trust it:** the GPU time and the frame time swing about twofold between runs on this
laptop as it warms (the same farm with animals measured 11.8 ms and then 5.7 ms; the village at
noon's GPU time was 0.9 ms in one run and 5 to 6 ms for every place after it). **Draw calls, node
counts, load times and the scripts' times hold steady** between runs, and those are what this plan
leans on. A part switched off that saves less than about 0.5 ms is within the noise. Each step's
"after" will be measured by the same tool, on the same machine, in the same order, plugged in.

## 2. Performance: the "before"

### 2.1 Every place (run of 2026-11-30; the raw numbers in `polish-plan/before_perf.json` and `before_perf.txt`, the second run in `before_perf_second_run.json`)

| Place (scenario, hour) | Load ms (of it `_ready`) | Frame ms median / p95 | Scripts ms | Draw calls | Nodes | Lights |
|---|---|---|---|---|---|---|
| Title screen | 88 (6) | 1.2 / 1.9 | 0.06 | 9 | | 0 |
| Village, noon (`village 12:00`) | 234 (195) | 3.6 / 4.4 | 1.8 | 303 | 293 | 0 |
| Village, night (`village 22:00`) | 314 (263) | 8.9 / 18.8 * | 2.0 | 304 | 299 | 6 |
| Homestead, every building (`built`) | 190 (138) | 8.4 / 20.2 * | 2.1 | 364 | 497 | 0 |
| Homestead, every building, night | 225 (147) | 5.8 / 7.2 | 1.7 | 366 | 497 | 0 |
| Homestead with animals (`animals`) | 251 (160) | 5.7 to 11.8 / 7.2 to 19.3 * | 2.2 to 4.5 | 558 | 541 | 0 |
| Willowmere, night (`marsh 22:30`) | 246 (145) | 7.1 / 12.8 | 2.0 | 267 | 241 | 12 |
| North Fields (`shield 12:00`) | 230 (159) | 7.6 / 10.4 | 1.8 | 130 | 298 | 0 |
| Old Wood (`gate 12:00`) | 219 (157) | 8.0 / 10.0 | 1.5 | 163 | 388 | 0 |
| Quarry floor 7, dark (`deep`) | 110 (66) | 5.3 / 7.2 | 1.0 | 105 | 182 | 2 |
| The keep (`keep`) | 366 (227) | 7.1 / 10.7 | 1.3 | 400 | 317 | 1 |
| The crypt (`crypt`) | 388 (242) | 8.0 / 13.0 | 2.4 | 355 | 340 | 9 |
| The farmhouse, night (`home 21:00`) | 69 (22) | 6.4 / 7.7 | 1.0 | 53 | 175 | 5 |

\* Measured while the laptop ran hot: the second run of the farm with animals gave 5.7 / 7.2 ms
and the village at night 4.9 / 7.8 ms. Worst single frames while walking: 73 ms once on the farm
with animals (not seen again in the second run), 32 ms in the village at night, 33 ms on the
built farm; every other place stayed under 22 ms.

**Loaded a second time** (its pictures cached), each place's `_ready()` is about the same
(134 to 231 ms outdoors, 222 to 224 ms in the keep and the crypt): the time is spent in code, not
in reading files.

**Start-up:** 1.2 s from launch to the first line of a script (the engine, the window, the
autoloads; the game's data is 34 ms of it), then 88 ms to the title's first picture. Fine.

### 2.2 What costs the most

**P1. Setting up the roofs' ridges and the pillars: 100 to 180 ms of every outdoor area's load,
and the keep's and the crypt's.** `Scenery.build_stone()` asks `kind_at()` three times for every
used cell of the map, and `kind_at()` walks the 26 roof kinds calling `GreyboxTiles.coords()` on
each, which searches lists in turn. Measured: village 146 to 174 ms, homestead 100 to 107, North
Fields 114, Old Wood 106, Willowmere 108, keep 178, crypt 174 (the farmhouse 9, a quarry floor
20). It is most of every load: the village's `_ready()` is 195 ms in all. **A table from atlas
place to kind, made once, makes it a lookup**: expected 1 to 5 ms, so **every outdoor load about
100 to 170 ms shorter** (the village's to about 70 ms, the keep's and the crypt's to about 190).

**P2. The first area after the title waits 1.0 to 1.1 s** (cold, measured three times: 1,033,
1,133 and 1,288 ms): reading `area_controller.gd` compiles it and every script it names, the whole
game's code, the first time. Everything else the village needs reads in under 20 ms each. **The
title screen can start reading the first area in the background** (`ResourceLoader.load_threaded_
request()` for the area its "Continue" names, or the village for a new game) while the menu
waits: expected **about 1 s off "Continue" and "New game"**. (An exported game parses scripts
faster than one run from the project; the wait there will be shorter, but not gone.)

**P3. Each change of the farm rebuilds all the ground's details: 14 ms on the farm** (24 ms the
village's, which never changes). `GroundDetail` listens to `homestead_changed` and `farm_changed`
and calls `rebuild()`, which places every detail of the map again. A till, a watering, a sown seed,
a weed or rock cleared and anything set down in build mode each do it: with a normal frame of 4 to
8 ms that is **a dropped frame on every stroke of work on the farm**. **Fix: rebuild only the cells
that changed** (and their neighbours). Expected: under 1 ms a stroke.

**P4. The HUD is worked out again every frame: 1.1 to 1.6 ms of the scripts' 1.7 to 2.2 ms.**
`AreaController._update_hud()` costs 0.6 to 1.5 ms a frame (it formats the clock, the area's name,
"Carrying:" and the item line, and looks for what he faces) and `_show_bar()` another 0.5 to
0.6 ms (`GameState.hand_entries()` builds the bar's list and a string to compare, every frame).
**Fix: set them when something changes** (the minute, the pack, the hand, his cell or facing), as
the item bar already does for its drawing. Expected: about 1 ms a frame saved everywhere.

**P5. The ground's shading is most of the draw calls:** hiding `HeightShading` takes the village
from 303 to 91 draw calls, the keep from 400 to 58, the crypt from 355 to 72, Willowmere from 267
to 67, the quarry floor from 105 to 69. Its `_draw()` mixes three kinds of drawing (the edges'
pictures, filled rectangles and one-pixel lines), and the engine starts a new batch at each change.
It is drawn once and replayed, so it costs the GPU and the driver, not the scripts. **Fix: put it
together once into one picture, as `WallRelief` already does** (its notes: "Drawn per cell it
tripled the keep's draw calls"), or at least draw all of one kind first. Expected: **200 to 340
fewer draw calls**, with exactly the same pixels (a test compares them).

**P6. The overgrowth on the homestead: about 260 of the farm's 364 draw calls, and 159 scripts
asked every frame.** Each of the 124 breakables and 35 rocks draws a soft shadow (two filled
polygons, `SoftShadow.draw()`) then its picture, so the batches break twice per thing; and each
runs `_process()` every frame only to find it isn't shaking. Hiding the breakables takes the farm
from 364 to 103 draw calls (558 to 276 with the animals). **Fix: a shadow as a small picture from
the same sheet's texture (or all the overgrowth's shadows drawn by one node underneath), and
`set_process(false)` until a blow lands.** Expected: about 250 fewer draw calls and about 0.2 ms
of scripts on the farm; nothing changes on screen.

**P7. Lights.** Up to 12 engine lights (Willowmere at night), 9 in the crypt. The Compatibility
renderer draws what each light reaches again for that light. Switching them off saved 1.6 ms in
the farmhouse at night, and less than the noise elsewhere. **No change proposed**; measured again
after B.

**Not costly:** `_draw()` that runs every frame is only the critters (two to eight a frame), the
heart piece and Bogwisps; the trees' fading, the lights' list and the wandering villagers are under
0.15 ms each; physics is under 0.1 ms; the start-up and the title are quick.

### 2.3 Smooth motion

**P8. The hero moves 60 times a second and the screen shows 120** (this laptop) **or 75** (one of
the two other screens). Movement is in `_physics_process()` at 60 ticks a second
(`physics/common/physics_ticks_per_second`, the default) with no interpolation, and the camera
follows him. On the 120 Hz screen each step shows for two pictures: smooth, but only as smooth as
60. On the 75 Hz screen one picture in five repeats: a judder in every scroll. Godot 4.3+ has
**physics interpolation for 2D** (`physics/common/physics_interpolation`), which draws everything
moved in physics between its last two places: the 120 Hz screen then shows 120 different pictures
a second, and the 75 Hz one no longer judders. Things moved in `_process()` (critters, animals,
walking villagers) and every place where something jumps (arriving, a respawn, a fall, a knock-back
that teleports) must then be told (`reset_physics_interpolation()`), or they would slide from
where they were. It changes nothing in timing, hits or collisions (they stay in the physics
ticks). **A decision (D3).**

**Sub-pixel positions:** the world is drawn at three screen pixels a game pixel with
`canvas_items` stretching, so it scrolls in thirds of a game pixel (smooth), and a moving creature
can sit a third of a pixel off the tiles' grid. It is hard to see at 3x and the usual trade for a
smooth scroll; **no change proposed**.

## 3. Graphics: what looks wrong or unfinished

Seen in 59 capture shots across the game (`tools/capture.gd`, shots 1 to 210, every area by day and
by night, the menus) and the measuring tool's twelve pictures. The pictures named here are in
`docs/progress/polish-plan/`. Every art PNG was also checked against the master palette (all 31 of
`art/sheets.json`): every sheet of `gameplay/art/`, the trees, the relief and the ground details
are wholly in it; the atlas and the edges have their known exceptions (the grass at heights 1 to
7, the markers); the title picture keeps its own painting's colours, as the vibrant plan left it;
`ui_parts.png` keeps the colours from before the vibrant plan (G5).

**G1. Ponds and streams sit in a picture frame** (`01_stream_in_a_frame.png`,
`02_willowmere_boxes.png`, `12_bank_now_and_pixellab.png`). The bank is a flat band of one brown
with a line of foam, three to five pixels deep all round, with square corners: every pond reads as
a framed painting and Willowmere's islands as boxes. Phase D brought PixelLab's bank (D2) down to
two colours by script; PixelLab's own drawing has a dark rim, two earth browns and the foam, and
rounder corners. **The worst-looking thing in the game, seen on every outdoor map.** Fix: the bank
pieces of `ground_edges.png` (row 8) cut again from D2 with its four colours and its corners;
inner and outer corners rounded by a pixel or two. No generation (D2's sheet is on disk). A rule
of the art holds: `WaterSurface.BANK` stays how deep the bank lies.

**G2. Fences that run north to south don't look like fences** (`03_fence_runs_as_ladders.png`,
`04_village_fence_hurdles.png`). On the homestead a north-south run of placed fence is the rail
piece stood on end: a ladder (phase C's gap 2, "cut by script"). On the maps (the village's yard,
the North Fields' berry field) every cell is a separate hurdle with its own two posts, east-west
and north-south alike; so the game has two looks of fence, and neither joins down the screen.
Fix: a north-south piece and corner posts drawn for both (G2 is the probe's subject, section 6).

**G3. The coop is furnished as a house** (`05_coop_with_bookshelves.png`): six bookshelves, the red
and white rug and two barrels, in the room hens live in; the barn's room is the same. (The user had
the shed's bookshelves changed before phase 4; the coop and barn were left.) **And every room's
back wall is a blank band of cream** (the farmhouse, Bram's, Wenna's, Tilda's, the coop, the shed):
no beams, no shelf, no window; the side walls are the floor's own planks. Fix: nest boxes, perches,
straw and a feed trough for the coop; stalls, a hay rack, a pail and straw for the barn; a back wall
of plaster between beams (and a window) for every room. Needs new art (section 6's probe).

**G4. The corner box is too big** (`07_corner_box_covers_the_farm.png`): with the "Carrying:" and
"Item:" lines it is up to 192 px of the 640 (a third of the screen's width) and 70 to 80 px tall,
and covers the barn, the top of a dungeon room, a part of every map. Both lines say what the item
bar (since step B1) and the Tab menu's Pack (step I2) show. **And the item bar covers the bottom row
of a dungeon room** (`08_item_bar_over_the_hero.png`: the hero at the keep's door is drawn under
it). A decision (D4, D5).

**G5. The HUD is in the colours from before the vibrant plan** (its own note: "the HUD's gold is
now a step duller than the world's golds"): `ui_parts.png`, `PanelFrame`, `HeartsBar`, `EnergyBar`
and `ItemBar` were kept as they were. A decision (D6).

**G6. Lamp light turns the grass neon green** (`06_lamp_light_neon_grass.png`): a lamp's warm
"add" glow over green grass makes a lime blotch round every lamp post at night (the village, the
homestead's lamp posts), brighter than the lamp. Fix (code only, `Ambience`/`AreaLighting`): a
softer, warmer glow where the ground is grass (less "add", more of the "mix" pool), tried against
the shots of the village and the farm at night. Nothing in play changes (lights are for show but
the crypt's).

**G7. The silo's shadow and the small buildings** (`09_silo_shadow_and_chimney.png`): the silo's
picture is about half its 2x2 place, but the shadow `HeightShading` casts is the place's, so a
large flat shadow stands beside a small hut; the well and the market stall are small in their
places too (phase E's gap 2). Fix: the cast shadow follows the picture's own shape where a
building is smaller than its cells (code), or the three drawn again at their full size (art).

**G8. Every roof has the same red chimney** (`09_silo_shadow_and_chimney.png`): a red block with a
dark top in the same place on thatch, clay and slate. It reads as a red box. Fix: a stone chimney
on thatch and slate, brick on clay (the probe drew both).

**G9. The wood's canopy is a wallpaper** (`10_canopy_repeats.png`): the closed canopy that fills
the Old Wood repeats every 16 pixels (phase D's gap 4). Fix: three or four canopy tiles chosen by
cell (a fixed rule, as the ground details are), from PixelLab's D-phase trees or one tileset call.

**G10. A rise has no edges but its south face** (`11_rise_without_edges.png`): a plateau is a
lighter green rectangle with a one-pixel line on its north, east and west sides; only its south
side has a cliff. Fix (code, `HeightShading`): a lip of light on the north and west edges and a
shade on the east, as the walls' tops have; no art.

**G11. Smaller things, said plainly:** the slime's green is close to the grass's (it hides in the
Old Wood and the fields); the bat is dark violet and hard to see at night; the five seed bags are
the same bag; the keep's mossy wall tops repeat in rows; a road's end at the map's edge looks like
any other edge (V2's note); the upper walls' beams repeat every cell (phase E's gap 3); the light
pools in the crypt overlap into lumpy grey shapes (their rings are stepped on purpose). Each is a
small fix; none is in the steps below unless the user asks (D10).

**Seen and fine:** the hero (the cat) and the villagers at every size; dawn, dusk and night; the
title and the ending; the menus' frames and text; the quarry's floors and ore; the item icons.

## 4. The steps

Each step: all tests pass (`--continue`), new logic has tests, the work is committed, and it stops
for review with a short summary, the "after" numbers from `tools/perf.gd` and pictures before and
after. Push only when asked. Nothing changes timing, hits or collisions; nothing makes the scenery
move; what is drawn in code stays in code; new art follows `art/sheets.json` and the master palette.

### Step A. Loads and hitches (P1 to P4). No visible change.

| Fix | Expected gain | Files | Tests |
|---|---|---|---|
| A1 roof ridges by lookup (P1) | every outdoor load and the keep's and the crypt's 100 to 170 ms shorter | `world/areas/scenery.gd` (`kind_at`), maybe `world/tiles/greybox_tiles.gd` (a reverse table) | the ridges and pillars of every map are the same cells as before (a test builds each map's both ways) |
| A2 the first area read during the title (P2) | about 1 s off "Continue" and "New game" | `ui/title_screen.gd` | the title asks for the area its "Continue" names; choosing before it is read still works (it waits) |
| A3 ground details rebuilt by cell (P3) | the farm's 14 ms stall per stroke gone (under 1 ms) | `world/areas/ground_detail.gd`, `core/art/ground_details.gd` | after any change, what is shown equals a full rebuild (cell by cell, on the farm) |
| A4 the HUD set on change (P4) | about 1 ms a frame everywhere | `world/areas/area_controller.gd` (`_update_hud`, `_show_bar`), `ui/area_hud.gd` | the HUD's tests as they stand; a test that the clock, the bar and the prompt follow a change within a frame |

**Done when** `tools/perf.gd` shows every area's load under 120 ms (the keep and the crypt under
200), the title-to-area wait under 0.3 s, and no frame over 25 ms while working the farm (a new
"farm strokes" sample in the tool). No generations.

### Step B. Draw calls (P5, P6). No visible change.

| Fix | Expected gain | Files | Tests |
|---|---|---|---|
| B1 the ground's shading as one picture (P5) | 200 to 340 fewer draw calls (keep 400 to about 60, village 303 to about 90) | `world/areas/height_shading.gd` | the picture equals what `_draw()` drew, pixel for pixel, on every map (rendered both ways in a test or by a capture diff); `HeightShading`'s tests as they stand |
| B2 the overgrowth's shadows batched, its scripts idle (P6) | about 250 fewer draw calls on the farm; about 0.2 ms | `gameplay/interactables/breakable.gd`, `rock.gd`, `gameplay/effects/soft_shadow.gd` | a struck weed or rock still shakes and flashes; the shadow's pixels are the same |

**Done when** the farm with animals is under 320 draw calls, the keep under 100, and capture shots
before and after are identical. No generations.

### Step C. Smooth motion on fast screens (P8). Only if the user agrees (D3).

Turn on 2D physics interpolation; tell everything that jumps (arrival, respawn, a fall, a knock-back
that places him, a creature placed, a scene change) with `reset_physics_interpolation()`; move the
critters', animals' and walking villagers' steps into `_physics_process()` or leave them out of the
interpolation. **Files:** `project.godot`, `gameplay/player/player_controller.gd`,
`world/areas/area_controller.gd`, `gameplay/ambient/critter.gd`, `world/areas/placed_animals.gd`,
`gameplay/interactables/villager.gd`. **Tests:** the motor's tests as they stand (nothing in the
physics changes); a test that every teleport resets the interpolation; films at 120 Hz and 75 Hz
before and after (the user's own eyes are the real test: this one wants a hand on the keys).
No generations.

### Step D. The look with the art we have (G1, G6, G7, G10, and D4 to D6 as decided). No generations.

| Fix | Files | Tests |
|---|---|---|
| D1 the banks from PixelLab's D2, four colours, rounder corners (G1) | `world/tiles/ground_edges.png` (row 8), `docs/ASSETS.md`, the bank's colours in `art/palettes/` | `ground_edges_sheet_test.gd` (a bank piece is D2's colours, at most five, never deeper than `WaterSurface.BANK`) |
| D2 lamp light on grass (G6) | `world/areas/ambience.gd` or `area_lighting.gd` | the light tests as they stand (`brightness_at()` and `lights()` untouched) |
| D3 the silo's shadow its picture's shape (G7) | `world/areas/height_shading.gd` or `placed_buildings.gd` | a building smaller than its cells casts no shadow beyond its picture |
| D4 a rise's edges lit and shaded (G10) | `world/areas/height_shading.gd` | `HeightShading`'s tests; capture shots |
| D5 the corner box and the bar (G4), as decided | `ui/area_hud.gd`, `world/areas/area_controller.gd` | the HUD's tests (a test that asks for the "Carrying" line changes) |
| D6 the HUD's colours (G5), as decided | `ui/art/ui_parts.png`, `ui/panel_frame.gd`, `ui/hearts_bar.gd`, `ui/energy_bar.gd`, `ui/item_bar.gd` | the colours in code match the art (as the other "colours in code" are held) |

### Step E. New art from PixelLab (G2, G3, G8, G9). About 30 to 60 generations.

Each piece made as the PixelLab art plan made its pieces (the style pictures, the style sentence, no
palette, then brought onto the master palette by script, every call in `art/pixellab/prompts.md`,
its source in `docs/ASSETS.md`), new tiles and frames at the end of their sheets, an older one
never moved:

| Piece | What | Files | Generations (estimate) |
|---|---|---|---|
| E1 fences that join down the screen (G2) | a north-south rail piece and corner posts for the placed fence and gate; the map's fence tiles made joined, both ways, in the same wood | `gameplay/art/placed.png` (new frames at the end), `PlacedArt`, atlas tiles at the end of `greybox_tiles.png`, `build_maps.gd` where the maps' fences are | 0 to 10 (by script; section 7) |
| E2 the coop's and the barn's rooms (G3) | nest boxes, a perch, straw, a feed trough; stalls, a hay rack, a pail; furnishings of the two rooms' scenes in place of the house's | `world/areas/coop/coop.tscn`, `barn/barn.tscn`, atlas tiles at the end | 10 to 20 |
| E3 the rooms' back walls (G3) | plaster between beams with a window, for the farmhouse, the houses, the shop and the farm's rooms | atlas tiles at the end, the rooms' maps (`build_maps.gd`) | 10 to 15 |
| E4 chimneys by roof (G8) | stone on thatch and slate, brick on clay | `relief.png` or atlas tiles at the end; `ReliefAtlas` | 0 (the probe's 12 and 13) |
| E5 the canopy in three or four tiles (G9) | chosen by cell by a fixed rule | atlas tiles at the end, `Scenery` or the map baker | 10 to 15 |

**Tests:** `art_sheets_test.gd` (sizes, frames, flash rows, the master palette), the rooms' tests
(nothing in a room moves: the furnishings keep their cells), the fence's joins (`Placement.joins`)
as they stand. Up to 60 generations of the 1,480 left (until 2026-12-28).

## 5. Decisions for the user

Each with a recommendation. The steps above assume the recommendation.

- **D1. The order of the steps.** *Recommended: A, B, then D, E, and C last* (A and B are invisible
  and measurable; C wants the user's own eyes on a fast screen). Or the look first (D, E).
- **D2. One step at a time, each stopped for review**, as every plan has been. *Recommended: yes;
  A and B may be shown together* (neither changes a pixel).
- **D3. Physics interpolation for fast screens (step C).** *Recommended: yes, after A and B,*
  judged by the user on the 120 Hz laptop screen and the 75 Hz screen. Or not at all (60 steps a
  second stays the look).
- **D4. The corner box.** *Recommended: drop the "Carrying:" and "Item:" lines* (the item bar and
  the Pack show both) *and keep hearts, energy, the day and time, and the place's name*: the box
  about 70 px narrower, two lines shorter. Or keep them; or keep only "Item:".
- **D5. The item bar over the bottom row of a dungeon room.** *Recommended: the bar grows faint
  (half seen) while the hero stands under it*, as a tree's crown does. Or move the bar's place in
  dungeons; or leave it.
- **D6. The HUD's colours.** *Recommended: bring `ui_parts.png` and the HUD's colours in code onto
  the brightened palette* (the same remap the world had), so the gold matches. Or keep them as they
  are.
- **D7. The banks (G1).** *Recommended: PixelLab's own D2 bank, four colours, rounder corners.* Or a
  softer change: the same two colours with a dark rim only.
- **D8. Fences (G2, E1).** *Recommended: one fence for the whole game, the placed fence's look,
  with new north-south pieces;* the maps' fence tiles redrawn to match. Or mend only the placed
  fence's north-south run.
- **D9. The coop and barn rooms and the back walls (G3, E2, E3).** *Recommended: both.* Or only the
  coop and barn.
- **D10. The smaller things of G11** (the slime's colour, the bat at night, the seed bags, the keep's
  wall tops, the roads' ends, the repeated beams). *Recommended: leave them for now* and list them
  for a later round. Or add any of them to step D or E.
- **D11. The budget for step E.** *Recommended: up to 60 generations,* stopping at each piece for the
  user's pick. (About 1,480 are left until 2026-12-28.)

## 6. The PixelLab probe (10 generations)

One call, `create_1_direction_object`, 16 px, 64 candidates, the style sentence and five of the
game's own pictures as the style (the bench, the hedge, the red flower bed, the workbench's chest,
the gate): sixteen pieces this plan needs to show can be drawn in the game's style (north-south
fence runs, a corner post, the fence as it is, a nest box, a feed trough, straw, a hay rack, a stall
door, a milk pail, a perch, a grain sack, a stone and a brick chimney, a plastered wall with beams, a
plank wall with a shelf), the other 48 slots filled from the same words. Logged in
`art/pixellab/prompts.md` ("Polish plan"); the candidates in `art/pixellab/polish-probe/`. What
came out is said in section 7.

## 7. The probe's result

All 64 candidates are in `13_probe_candidates.png` (and `art/pixellab/polish-probe/sheet.png`),
drawn six times larger on grass. Read slot by slot:

- **Usable as they are, in the game's style:** the nest box full of straw with an egg (4), the feed
  trough (5), the heap of straw (6), the hay rack (7), the stall's half-door (8), the milk churn
  (9), the grain sack (11), the stone chimney (12), the brick chimney (13), the plastered wall with
  beams (14) and the plank wall with a shelf (15). Of the 48 slots drawn from the description, more
  for the farm's rooms: hay bales (23, 55), a crate (30), a cauldron (38), a stone oven (32), a
  beehive (43), a seedling tray (49), sacks (31, 34). **So E2, E3 and E4 can be made this way**: one
  call of 64 for the rooms at their final size, and E4 may need none (12 and 13 are fitted, not
  drawn again).
- **Not usable: the fence running north to south.** Asked for it three ways (0 to 2), PixelLab drew
  a lone post (0, 1) or a tangle (2). Seen from above, a fence along the screen's length is two
  thin rails and the posts' tops, too little for its object tool to draw at 16 px. **E1 therefore
  builds the north-south pieces by script from the fence's own drawn wood** (the post of slot 3 and
  of `placed.png`, the rails as two lines of the rail's colours, a post's top every cell), checked
  by eye against the east-west run; PixelLab only if the user wants another try at a larger canvas
  (a pen's corner drawn whole at 48 px, 10 generations). E1's estimate drops to 0 to 10.
- The perch (10) came out as a bench; the corner post (2) as a broken tangle.

Nothing was kept on PixelLab (the object is left in review) and nothing was fitted into the game.

## 8. For CLAUDE.md (the coordinator's)

Under "Current goal", a paragraph for this plan: "**Polish of the graphics and performance (the
user's request, 2026-11-30; `docs/progress/polish-plan.md`):** measured with `tools/perf.gd`, five
steps (A loads and hitches, B draw calls, C smooth motion, D the look with the art we have, E new
art), eleven decisions; written and waiting for the user's review." And under "Commands", the new
tool: `godot --path . -s res://tools/perf.gd -- <output_dir> [spot ...] [quick] [deps]` (needs a
window; saves nothing; about 6 minutes for the twelve places).

## A and B as built (2026-12-01)

Built together, as decided (D2), in a session of their own. **No pixel changed:** all 224 capture
shots (`tools/capture.gd`, every shot) are identical, pixel for pixel, to the shots taken from the
commit before. Two "before" runs were identical to each other too, so the shots can be repeated
exactly. All tests pass, **1,437 cases** (`--continue`, exit 0; 19 of them new).

**A1, the roofs' ridges by lookup.** `Scenery` keeps two tables made once a run (atlas place to
roof kind, atlas place to tree kind); `kind_at()` and `kind_of_tile()` are a lookup, the first kind
listed for a place winning as the old walk did. `build_stone()`: 100 to 180 ms became 0.6 to 2 ms.
Test: `tests/world/scenery_lookup_test.gd` (every tile of every map gets the kind the walk gave;
ridges and pillars on the same cells, with the same pieces).

**A2, the first area read during the title.** `TitleScreen.read_ahead()` asks
`ResourceLoader.load_threaded_request()` for the village as the title opens; `scene_at(path)` takes
it (waiting if it isn't read yet), and the default `travel` goes in with
`change_scene_to_packed(scene_at(path))`. The area "Continue" names was always read as the title
opened (to name it on the line, `WorldPaths.area_name()`); it is now kept, so "Continue" doesn't
read it again. A title left without going in takes its read with it (`_exit_tree()`). Test:
`tests/ui/title_read_ahead_test.gd` (4).

**A3, the ground's details by cell.** `GroundDetail.update_changed()`: the map's own cells
(`layer_held()`: its tile layers and the plot) are read once; on a change only what stands, lies or
is built is gathered (`things_held()`), and each cell whose holding changed, and the cell above it,
is asked again. 14 ms a change became 0.9 to 1.0 ms. Test: a run of changes (fences, a path, the
plot tilled, debris cleared, things taken up) shows after each one what a full rebuild shows, and
one fence changes one cell (`ground_detail_test.gd`).

**A4, the HUD set on change.** `AreaController._follow_hud()` runs each frame in place of
`_update_hud()`: the clock when the minute (or the day) changes; the corner's lines and the item bar
when a hash of the pack, the hand, the bar and whether he talks or is in a menu changes; the prompt
each frame (what he faces may walk in front of him; about 0.03 ms). `_update_hud()` still works
everything out at once, and `_show_bar()` puts the bar's entries together once, not twice. 0.6 to
1.5 ms a frame, and `_show_bar()`'s 0.5, became 0.02 to 0.09 ms. Test: `tests/ui/hud_follow_test.gd`
(4: the clock; the bar and the corner; the prompt; the bar hidden in a conversation; each within a
frame). The HUD's tests pass as they stood.

**B1, the ground's shading in a few batches.** Not one picture: its lines are a screen pixel thin
and its shades blend one over another, which a picture at the game's scale can't give exactly
(`docs/DECISIONS.md`). `HeightShading` puts its drawing together once as commands (`commands()`:
pictures, fills, lines) and draws them in another order (`batched()`): each kind in long runs, a
command moved past one of another kind only where they touch no pixel in common (`reach_of()`: a
line's pixels are its row or column from its start to its end, by OpenGL's rule for lines). Every
map is drawn in 12 runs at most (the keep's commands changed kind 348 times as put together). Tests:
`tests/world/shading_batches_test.gd` (every map: each kind in its own order, no two touching
commands of different kinds swapped, a few runs). `HeightShading`'s tests pass as they stood.

**B2, the overgrowth's shadows batched, its scripts idle.** `ShadowBatch`
(`gameplay/effects/shadow_batch.gd`) is the area's last child, at y 0. It draws the shadows of every
`Breakable` and `Rock` below the first row as one list of triangles: each ring a fan of
`SoftShadow.outline()`, the same corners where each one stands, in the order they are drawn. They
draw only their pictures; those in the first row draw their own shadows, as before. A breakable or
rock runs `_process()` only while a blow shakes it. Test: `tests/world/shadow_batch_test.gd` (4:
what it carries and in what order; each shadow's rings and colours; still until struck, and still
again after the shudder; a thing cleared takes its shadow away).

### The numbers, before and after (`tools/perf.gd`; raw in `polish-plan/after_ab_perf.json` and `.txt`)

The same laptop, plugged in, the window 1920x1080, two places to a run (left long, the window
shrank to 640x360, so the long run was split). The keep, the crypt and the farm with animals are
from a second run, after the shading's order was made quicker.

| Place | Load ms | Loaded again, cached | Draw calls | Scripts ms (median) |
|---|---|---|---|---|
| Village, noon | 234 -> **84** | 264 -> 98 | 303 -> **71** | 1.77 -> 1.10 |
| Village, night | 314 -> **93** | 284 -> 94 | 304 -> **77** | 2.02 -> 1.00 |
| Homestead, every building | 190 -> **80** | 216 -> 81 | 364 -> **68** | 2.09 -> 0.58 |
| Homestead, every building, night | 225 -> **80** | 226 -> 84 | 366 -> **70** | 1.66 -> 0.62 |
| Homestead with animals | 251 -> **98** | 220 -> 105 | 558 -> **223** | 4.47 -> 1.48 |
| Willowmere, night | 246 -> **93** | 187 -> 85 | 267 -> **70** | 1.95 -> 1.09 |
| North Fields | 230 -> **84** | 180 -> 87 | 130 -> **76** | 1.79 -> 0.84 |
| Old Wood | 219 -> **81** | 191 -> 74 | 163 -> **84** | 1.52 -> 0.68 |
| Quarry floor 7, dark | 110 -> **54** | 45 -> 34 | 105 -> **34** | 1.04 -> 0.39 |
| The keep | 366 -> **158** | 287 -> 108 | 400 -> **51** | 1.26 -> 0.47 |
| The crypt | 388 -> **188** | 288 -> 117 | 355 -> **62** | 2.43 -> 1.50 |
| The farmhouse, night | 69 -> **51** | 33 -> 26 | 53 -> **25** | 1.04 -> 0.48 |

- **The title to the first area** ("New game" after a second and a half at the menu, a new sample
  of the tool): 1,033 to 1,288 ms before (the village read cold), **108 to 129 ms** after, in nine
  runs.
- **Working the farm** (a new sample, "farm_strokes": 30 changes, one every 20 frames): the ground's
  details take 0.89 to 1.0 ms a change (were 14). Run alone, twice, with the laptop cool: **worst
  frame 8.75 and 8.79 ms, none over 25 ms.** Two other runs, with the laptop hot from the runs
  before, had slow frames that came with no change: 31.0 and 25.7 ms in one (the worst just after a
  change 22.9 ms); in the other a burst at frames 519 to 537 (53 to 178 ms) that began the frame
  *before* a change. The same hot laptop drew the title at 5.5 ms a frame (1.2 ms cool).
- **A's and B's "done when":** every area's load under 120 ms, the keep (158) and the crypt (188)
  under 200: met. The title to the first area under 0.3 s: met. No frame over 25 ms working the
  farm: met with the laptop cool (above). The farm with animals under 320 draw calls (223) and the
  keep under 100 (51): met. Capture shots identical: met (224 of 224).
- **Frame times** swing about twofold as the laptop warms (§1), and these medians are no fair
  comparison either way (the keep's 7.1 ms became 1.8, the farmhouse's 6.4 became 8.4). Draw calls,
  load times and the scripts' times are what to compare.

### Known issues

- **Putting the shading's order together costs 10 to 19 ms of each outdoor and dungeon load** (the
  shading's part of a load was 1.6 to 2 ms), well inside every load's target. It could be kept per
  map for the run (a map never changes) if a load ever needs it.
- **With a save, the title still takes about a second to appear:** it reads the saved area to name
  it on "Continue", as before. "Continue" itself is quick now. Showing the place without reading
  the area would need its name kept with the save, or the line filled in a moment later.
- **The farm with animals is still 223 draw calls,** most of them the animals and the buildings: the
  next things to batch, if it is ever needed.
- **Left alone for a few minutes, the window shrank to 640x360** (likely the screen going to sleep),
  so the shots and measurements were taken again in short batches.

## D as built (2026-12-01)

Built in a session of its own, as approved ("Approve, start D"), with decisions D4 to D7 as
recommended. No generation. All tests pass, **1,447 cases** (`--continue`, exit 0; 10 of them new).
Seen in capture shots before and after (the `d_*.png` pictures in `polish-plan/`, before on the
left), not played by hand. What building it decided is in `docs/DECISIONS.md` ("Polish step D as
built").

**D1, the banks (G1, decision D7).** `world/tiles/ground_edges.png`, row 8, cut again by script
from PixelLab's own bank (D2, `art/pixellab/phase-d/D2/sheet.png`): its four colours brought onto
the master palette as it stands (the dark rim `702d1f` against the land, the earths `a1572c` and
`7b5033`, the foam `efeada`), each pixel of earth taken from D2's own straight bank at that depth,
so its grain is D2's. As deep as D2 draws it on each side: four pixels of earth on a north bank,
three on the west and east, one dark row on a south bank, then a broken line of foam. The water's
inner corners are filled a pixel or two, and the corner pieces (land touching only diagonally) are
a round ring about the land's corner, as deep as the banks they join. **The water's own foam
follows each side's depth** (`WaterSurface.BANK` 4 on a north bank, as before; `BANK_SIDE` 3,
`BANK_SOUTH` 1): it used to lie five pixels solid along every side, which made the cream band of
the frame. Pictures: `d_bank_village_pond.png`, `d_bank_close.png`, `d_bank_stream.png`,
`d_bank_farm_pond.png`, `d_willowmere_day.png`, `d_willowmere_night.png` (the islands read as land
in water, no longer as boxes). Test: `ground_edges_sheet_test.gd` (every bank piece only the four
colours, the dark rim on the land's edge, each side's earth as deep as `WaterSurface` says, the
colours the master palette's). `docs/ASSETS.md` says so.

**D2, lamp light on grass (G6).** Out of doors at night a lamp's glow (the "add" light that put
yellow on green) keeps to the lamp, half its reach and half its strength
(`Ambience.NIGHT_GLOW_REACH`, `NIGHT_GLOW_STRENGTH`), and the ground round it is lit by its pool
alone, a dimmer amber light (`NIGHT_POOL_COLOR` `(1.0, 0.76, 0.54)`, `NIGHT_POOL_STRENGTH` 0.7): the
path glows warm and the grass is a soft olive, no lime. Only lamps (`Ambience.LAMP`: street lamps,
marsh lanterns, lamp posts, a carried lantern); fires, candles, crystals and wisps, indoors and the
dark are as they were; `lights()` and `brightness_at()` untouched. Pictures:
`d_lamps_village_night.png`, `d_lamps_yard_close.png`, `d_farm_at_night.png`. Test: a case in
`day_test.gd` (the pool amber and as wide as ever, the glow kept to the lamp, a hearth as it was);
the light tests pass as they stood.

**D3, the silo's shadow (G7).** A building casts the shadow of its picture, not of its cells
(`BuildingArt.shadow_of()`: each clear pixel within six of the picture to its north-west shaded,
the nearer three darker, worked out once a run for each look). For the coop, the barn, the shed
and their upgrades it is the old shadow, pixel for pixel; the silo's now hugs the round hut. The
well casts none (its data) and the village's well and stall, shaded by cell by `HeightShading`,
looked right: unchanged (`d_market_and_well.png`). Picture: `d_silo_shadow.png`. Test:
`building_shadow_test.gd` (2).

**D4, a rise's edges (G10).** Out of doors, open ground standing above its neighbour gets a pixel
of light just inside its north and west dark edges and a shade inside its east one
(`HeightShading.rise_edges()`, `RISE_LIGHT`, `RISE_SHADE`), as the walls' tops are edged; the dark
outline stays. Not in dungeons (a pit's rim would catch it) nor on solid cells. Pictures:
`d_rise_plateau.png`, `d_rise_close.png`, `d_rise_shepherd.png`. Test: `rise_edges_test.gd` (3);
`shading_batches_test.gd` passes as it stood.

**D5, the corner box and the bar (G4, decisions D4 and D5).** The corner says the day and the hour
and the place, under the hearts and the energy: the "Carrying:" and "Item:" lines are gone (their
labels, `set_items()`, `set_equipped()`, `carrying_text()`, `equipped_text()`); the box is about a
third narrower and two lines shorter (`d_corner_box.png`, `d_corner_box_close.png`, before them the
plan's own 07). **The item bar grows faint** (`ItemBar.FADED` 0.5, at a tree crown's pace) while
the hero's figure on the screen touches it (`AreaController.hero_on_screen()`): the doorway of a
dungeon room, a map's bottom edge (`d_item_bar_over_the_hero.png`, before it the plan's 08;
`d_keep_doorway_after.png`; capture shot 225, new). Tests: `item_bar_fade_test.gd` (2); the
corner's test in `polish_test.gd` changed to "only when and where"; the tests that read the two
texts read the item's description (`ItemMenu.describe()`) or the Pack (`PackList.entries()`).

**D6, the HUD's colours (G5, decision D6).** `ui/art/ui_parts.png` (the frame and the dial)
brightened by the vibrant plan's own change, each of its 55 colours (none was the palette's) by the
change itself, as V1 did the colours outside the palette, all still distinct; the colours in code
with it: `PanelFrame` (the gold `ffbb2c`, its light `feeeb6`, the wood `432517`), `HeartsBar`,
`EnergyBar`, `ItemBar`, and the dial's hand and pivot (`ClockDial`). The hearts' and bars' colours
were the palette's before V1 and went to their twins in V1's own table, so they are the master
palette's again; the golds are the frame picture's own. The change was written again from the
vibrant plan's words (OKLab lightness `1-(1-L)^1.3`, chroma x1.5 made less rich where it would
leave the screen's range, olive 8 degrees greener) and checked against V1's table: 104 of its 168
colours exact, the rest within 6 a channel. Picture: `d_hud_colours.png`. Test:
`hud_colours_test.gd` (2).

### The numbers (`tools/perf.gd`, four places; raw in `polish-plan/d_before_perf.*` and `d_after_perf.*`)

| Place | Draw calls before -> after | Scripts ms a frame (median) | Load ms |
|---|---|---|---|
| Village, night | 76 -> 77 | 0.99 -> 1.28 | 82 -> 124 |
| Homestead, every building, night | 70 -> 64 | 0.47 -> 0.57 | 76 -> 177 |
| Willowmere, night | 70 -> 65 | 0.78 -> 1.22 | 74 -> 93 |
| The keep | 51 -> 51 | 0.42 -> 0.50 | 157 -> 219 |

- **Draw calls held or fell.** The rise's lips cost the village one batch; the farm's and
  Willowmere's fell.
- **The loads and frame times can't be compared fairly from these runs.** Between the "before" run
  and the "after" runs the laptop ran the whole suite and three capture runs: **the title screen,
  which step D doesn't touch, went from 1.2 to 2.0 ms a frame, the title to the village from 106 to
  180 ms, and the keep's load from 157 to 219 ms** (nothing of the keep's load changed: its rise
  edges are off). Three "after" runs gave 742, 231 and 219 ms for the keep and 107, 121 and 177 ms
  for the farm; the first had two one-off stalls of 360 and 420 ms outside every part the tool
  times. As section 1 says, these swing about twofold as the laptop warms.
- **What step D adds, measured where it is:** the shading put together with and without the rise's
  lips, in one process, several times each map: the same within the noise (village 19 to 23 ms
  either way, the farm 13 to 19, the North Fields 16 to 25). A first try asked every open cell for
  its lips and cost the farm 6 to 10 ms a load; it was mended before the commit (the sides are found
  in the loop that already finds them). The silo's shadow is worked out once a run (the farm's
  `_add_building` 1.2 to 1.5 ms); the bar's fade is one rectangle a frame.

### Known issues

- **The load times above are a noisy laptop's**, not a fair comparison (said above). A run on a cool
  machine, the commit before and this one in turn, would settle it.
- **The bank was looked at in capture shots only.** Where a south bank (one row) meets a side bank
  (three), the ring round the corner is small.
- **The lamps' light may now be a little dim** for the user's taste: the pool's strength (0.7) is one
  number in `Ambience`.
- **The HUD's light gold** (`fedb60` before) is now nearly cream (`feeeb6`), as the world's golds
  went in V1: the change makes the brightest yellows paler, not richer.
- `tools/capture.gd` gains shot 225 (the hero in the keep's doorway under the faint bar).

## E as built (2026-12-01)

Built in a session of its own, as approved ("Approve, start E"), with decisions D8, D9 and D11 as
recommended. **10 generations of the 60** (one call; the balance 1,470). Every piece was shown to
the user as candidates first and fitted after their pick (the `e_pick_*.png` pictures here); all
four picks were the recommended ones. All tests pass, **1,453 cases** (`--continue`, exit 0; 6 new cases in
`tests/world/polish_e_test.gd`, and the decor, placement, build-mode and building tests changed
where they named the old pieces). Seen in capture shots before and after (the `e_*.png` pictures,
before on the left), not played by hand. What building it decided is in `docs/DECISIONS.md`
("Polish step E as built").

**E1, fences that join down the screen (G2, D8): the user's "B two rails".** By script from the
fence's own drawn wood, no generation: four frames at the end of `gameplay/art/placed.png`
(`fence_vn`, `fence_vs`: two thin rails, narrower than the post; `fence_corner`: the post with its
cap lit, used wherever a run goes north or south; `gate_ns`: the gate in such a run), chosen by
`PlacedArt.pieces()` over the old frames, which stay where they were. **The maps' fences are now
the same fence:** sixteen tiles at the end of the atlas (rows 36 and 37, `GreyboxTiles.FENCE_KINDS`),
each the placed fence's pieces put together for one way of joining, and `build_maps.gd` lays each
map's fence cell by the fences beside it (the village's field and the North Fields' plot,
re-baked). Pictures: `e_fence_village_field.png`, `e_fence_training_yard.png`,
`e_fence_north_fields.png`, `e_fence_placed_yard.png`, `e_fence_hens_pasture.png`,
`e_fence_sheep_pasture.png`. Tests: the maps' fences join exactly their neighbours, and every one of
the sixteen tiles equals the placed fence put together by `PlacedArt` (pixel for pixel).

**E2, the coop's and the barn's rooms (G3, D9): the user's "As shown".** One PixelLab call (PE1 in
`art/pixellab/prompts.md`: 64 candidates at 16 px, the game's own props as style; all in
`art/pixellab/polish-e/E2/`), thirteen of them fitted onto the master palette (worst 13 in Lab)
and stood on the floor: the coop's three nest boxes, its roost, feeder and sack of grain (row 33,
after the shed's two), the barn's hay racks, stall doors, milk churn, grain bin, bales and pail, and
straw (row 34). Each stands in the cell of the shelf, barrel, table or stool it replaced, as solid
and as tall for shading; straw lies where the coop's rug lay and on the barn's floor (walked on).
Pictures: `e_coop_room.png`, `e_barn_room.png`. Test: every cell of both rooms is as solid and as
tall as before.

**E3, the rooms' back walls (G3, D9).** By script on the inner wall's own face, in its colours: a
row at the end of `world/tiles/relief.png` (plaster under a timber wall plate, the same with a
four-paned window, a timber post). `WallRelief` lays a room's back wall (a timber face risen over
the wall behind it) by its column: a post every third column and wherever the wall begins or ends
(so the hearth is framed), a window at columns 2 and 8. Every room with timber walls has it: the
farmhouse, Bram's, Wenna's, Tilda's, the coop, the barn, the shed. Pictures:
`e_farmhouse_wall.png`, `e_elder_house_wall.png`, `e_weaver_house_wall.png`, `e_shop_wall.png`,
`e_shed_wall.png`. Test: the rule, and the farmhouse's window and posts drawn where it says.

**E4, chimneys by roof (G8): the user's "B drawn".** Square stacks drawn by script in the old
chimney's shape (stone courses in the palette's greys, dark-mortared brick), preferred to the
probe's slots 12 and 13, which read as sacks at this size. Row 35 of the atlas; a map's or a
building's "chimney" is stone or brick by the roof under it (`GreyboxTiles.chimney_on`): the
village's two thatched cottages and Tilda's slate stone, the clay house brick, the farmhouse
(thatch) and the shed (slate) stone. Pictures: `e_chimneys_village.png`, `e_chimneys_square.png`,
`e_chimneys_farm.png`.

**E5, the canopy (G9): the user's "A oak crowns".** Four tiles (row 35) cut by script from one
picture of `scenery.png`'s oak crown laid overlapping (and mirrored) on a lattice of (64, 0) and
(32, 16) pixels, on the canopy's own darkest green; a cell shows the tile (x + 2y) mod 4
(`GreyboxTiles.canopy_kind`), so the tiles join at every edge. It reads as crowns, not a
wallpaper; the pattern repeats every four cells across, half a round on each row down. The Old Wood
re-baked. Pictures: `e_canopy_old_wood.png`, `e_canopy_wood_road.png`. Test: the rule, the four
tiles different and closed, the Old Wood showing all four where trees stand on every side.

**Nothing in play changed:** no cell's solidity or height (the rooms are tested), no timing, hits
or collisions; nothing moves. The atlas is 38 rows (`art/sheets.json`), `relief.png` 96 by 136,
`placed.png` 29 frames; every new pixel is the master palette's (the art tests).

### Known issues

- **Two fences side by side still join across** (the plan's 03 picture: a double run shows rungs).
  The joins were left as they stand (`Placement.joins`); mending it would be a rule for which
  neighbours a fence joins.
- **The canopy's repeat can be seen** on a wide stretch of the Old Wood as a diagonal rhythm of
  crowns, far less than the old 16-pixel wallpaper. More tiles (a lattice of 9) would hide it.
- **The window is small** (8 by 10 px) and drawn by script, not PixelLab; the user may want it
  larger or drawn again.
- **Seen in capture shots only;** the rooms' new furniture at night and the canopy at dusk were not
  looked at.

## C as built (2026-12-01)

Built in a session of its own, as approved (D3, "Approve as recommended"). **No generations.**
All tests pass, **1,489 cases** (`--continue`, exit 0, on top of the lava cavern's step 1; 10 new in
`tests/world/smooth_motion_test.gd`; the motor's tests and every other test as they stood). An
earlier run had a failure in
`tests/ui/quit_save_test.gd` while another session ran the whole suite at the same moment on the
same `user://` save slots; alone it passed three runs of three. Seen in films and numbers at
120 Hz and 75 Hz (below), **not played by hand: the user's own eyes on the laptop's screen are the
real test.**

**What changed.**

- **Physics interpolation is on** (`project.godot`: `physics/common/physics_interpolation`), and
  the jitter fix is 0 (`physics_jitter_fix`, Godot's advice with interpolation: it would move steps
  between pictures). What moves in the physics step (the hero, monsters, arrows, bombs) is drawn
  between its last two places; the physics, its 60 steps a second, timing, hits and collisions
  are as they were. The hero's camera runs in the physics step (`process_callback` in
  `player.tscn`; Godot forces it with interpolation, and warned).
- **Every jump says so** (`JumpWatch`, `gameplay/effects/jump_watch.gd`). `GridBody` counts its
  `place()` calls (`places`); the hero (`PlayerController.sync_from_motor()`) and every monster
  (`Enemy`, `ArenaBoss`) move by a JumpWatch that tells the engine
  (`reset_physics_interpolation()`) whenever their body was placed since the last look: arriving
  in an area, a respawn at the entrance, the drop into a pit's middle and the climb out at the last
  safe cell, a boss sent home. The hero's reset carries his camera, sprite, shadow, sword and the
  tool in his hands with him. A knock-back, a lunge and walking are steps, not jumps. A fall that
  ends in another area and waking by the bed are a scene change: Godot resets a node by itself as
  it enters the scene, even moved the same frame (probed: drawn there on its first picture). The
  engine's lights (`AreaLighting`, a pool of nodes handed from one light to another) and the hero's
  reflection (`Reflections`) move by a JumpWatch too: further than a cell at once is a jump. The
  camera resets itself when its bounds change (a dungeon's new room is a cut, with its flash).
- **What moves every frame is left out** (`physics_interpolation_mode = OFF`): critters, the
  farm's animals, villagers (who walk in `_process()`), push blocks (slid every frame) and the mist
  (kept over the camera). They move as smoothly as the screen shows, as before. The HUD and every
  menu are Controls, which Godot leaves out by default. Nothing in the scenery moves.
- **A new tool, `tools/motion_film.gd`** (needs a window; saves nothing, slot 958): the hero walks
  north up the village's longest clear column where the camera scrolls, two seconds, and every
  picture records where the camera drew the world; then sixteen pictures in a row are filmed. With
  Godot's `--fixed-fps <rate>` (and `fixed` after the `--`) game time steps exactly 1/rate a
  picture, so the film is what a screen of that rate shows although reading a picture back takes
  about 25 ms. `interp=on|off` overrides the project for the run.

### The numbers (`tools/motion_film.gd`; raw in `polish-plan/c_numbers.json` and `.txt`)

Walking (72 game px a second; a game pixel is three of the screen's), the world's place picture by
picture. **Only one screen was plugged in** (the laptop's own, 120 Hz); **75 Hz was stood in for**
by `--fixed-fps 75` for the film and `Engine.max_fps` 75 with vsync off for real time.

| | Pictures that repeat the one before | Different places a second | Off a steady scroll (game px, RMS / most) |
|---|---|---|---|
| 120 Hz, before (interpolation off) | **50%** (every other) | 60 | 0.30 / 0.30 |
| 120 Hz, after | **0%** | **120** | **0.000** / 0.000 |
| 75 Hz, before | **19%** (one in five) | 61 | 0.34 / 0.50 |
| 75 Hz, after | **0%** | **75** | **0.000** / 0.000 |

Game time fixed (`--fixed-fps`): what a screen of that rate shows. In real time on this laptop
(the new build, interpolation off then on, so the same conditions): 120 Hz with vsync 50% repeats
and 0.30 px off steady, then **0%** and **0.023** (the frames' own timing, 7 to 10 ms); 75 Hz 20%
and 0.35, then **0%** and **0.074**. The old build, measured first in real time (the laptop
warmer), held only 84 pictures a second at 120 Hz with vsync and repeated 28%.

Pictures: `c_scroll_chart.png` (where the world is drawn, picture by picture, before and after,
against a steady scroll), `c_film_120hz_before_after.png` and `c_film_75hz_before_after.png` (eight
pictures in a row, before on the left: the world passes the pink line in steps of 1.2 game px with
repeats before, 0.6 or 0.96 every picture after), and the four whole films
(`c_before_120hz_film.png` and so on, sixteen pictures each).

### Known issues

- **Judged in films and numbers, not by eye on a real screen.** The user's eyes on the laptop at
  120 Hz are the test; a real 75 Hz screen was not plugged in.
- **The hero is drawn a step's fraction behind where the physics has him** (up to 1/60 s, at most
  2 game px running): what interpolation costs. Hits, pushes and what he faces are the physics'
  and didn't change; only the picture lags.
- **Things moved in `_process()` that follow the hero** (his reflection, a carried light) take his
  place after each physics step, so they keep with him while the game draws at least 60 pictures
  a second; below that they may trail him by a step.
- **A camera shake is sampled at the physics steps** (its offset is part of the camera's place),
  so it is drawn smoothed between them; it shakes as before, a little softer at 120 Hz.
- **The monsters' and lights' resets are tested by their count only** (the engine doesn't tell a
  script where it draws a canvas item); the hero's and the camera's by where the camera draws the
  world on the next picture. With the resets taken out, five of the ten tests fail.
- **New code must keep the rule:** a node moved in `_process()` sets its interpolation off, and a
  node put somewhere in one go moves by a JumpWatch (or calls `reset_physics_interpolation()`).
