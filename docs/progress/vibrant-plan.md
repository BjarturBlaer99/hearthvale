# A vibrant look, and the woods round the maps taken away (plan)

The user's request, 2026-11-29: "make the colors much brighter the atmoshpere should be vibrant and
also remove all the trees that surround the map".

Two parts, built as two steps, each stopped for review with before-and-after shots: **V1 the
colours** and **V2 the trees**. Nothing else changes: no timing, hit, reach, price or data but the
maps' trees. The crypt's dark stays the only light that matters to play.

## What the user has decided

Asked on 2026-11-29, after seeing the mock-ups; each answer was the recommended one:

- **V-1 "B vibrant":** colours x1.5 richer, middle tones lighter (gamma 1.3), olive greens nudged
  8° toward fresh green, for every picture of the world and the title; not the HUD.
- **V-2 "Keep it":** the Old Wood keeps its trees; the other five outdoor maps lose their ring.
- **V-3 "Nothing":** nothing stands at the map's edge; the edge and the camera's limit keep the
  hero in, as they already do.
- **V-4 "Daylight only":** noon is plain white light; dawn, dusk, night, rooms and dungeons as
  they are.

## 1. The colours (step V1)

### Why it looks dull today

Phase D chose a "quiet grass" (`86a151`, a soft olive) and a slate-blue water, and phase E's houses
and stone are pale and grey. On top of that, the noon light outdoors is not white: it is
`(1.0, 0.98, 0.93)` (`data/rules/time.json`), which dims and yellows every picture a little all
day. The colours themselves are only middling in richness (the grass's chroma is 0.11 in OKLab).

### The mock-ups

Made from real capture shots of the village at noon (`tools/capture.gd` shots 1 and 54), each pixel
put through the same colour change the build would make, with the noon light taken out. Kept with
the session's notes (`vibrant/mock/`):

- `1_village_square__grid.png` and `54_village_washing_line_and_nook__grid.png`: before, A, B and C
  side by side.
- one full-size picture per strength: `<shot>__A_brighter.png`, `__B_vibrant.png`, `__C_vivid.png`.

| Strength | Richer colours (chroma) | Lighter middle tones | Greens | Reads as |
|---|---|---|---|---|
| A, brighter | x1.25 | a little (gamma 1.15) | as they are | the same world on a sunny day |
| **B, vibrant** (recommended) | x1.5 | clearly (gamma 1.3) | olive nudged 8° toward fresh green | bright grass, warm orange path, sky-blue water; the houses and people still read |
| C, vivid | x1.8 | strongly (gamma 1.45) | nudged 14° | lime grass and orange earth, close to a toy's colours; the cream walls and pale stone start to wash out |

The change is made in OKLab (a colour space where "lighter" and "richer" look even to the eye), so
black outlines stay black and white stays white: the dark warm outlines that hold the pixel art
together barely move, and the middle tones (grass, earth, roofs, water, clothes) do. A colour that
would leave the screen's range is made a little less rich, never clipped, so no hue shifts.

### What it touches

1. **Every picture of the world and everything in it**, by one script: the atlas
   (`world/tiles/greybox_tiles.png`), `ground_edges.png`, `ground_details.png`, `scenery.png`,
   `relief.png`, every sheet in `gameplay/art/` (creatures, people, items, crops, placed things,
   tools in his hands), the hero's sheet, and the title picture (`ui/title/backdrop.png`). One
   change for all, so the people, creatures and props stay in one look with the ground.
2. **The colours in code that match the art**, through the same change, so no seam shows:
   `GreyboxTiles.GROUND_COLORS`, `WaterSurface` (glint, foam, swell), `FarmPlot.RIM`,
   `Enemy.WISP_COLOR`, `TitlePicture.SKY_TOP`.
3. **The daylight:** noon outdoors becomes plain white `(1, 1, 1)` from 07:30 to 17:00, so the
   pictures show their own colours. Dawn and dusk keep their warm tints (lightened as far as
   question 4 says).
4. **Not touched (recommended):** the boxes' frame and the clock's dial (`ui/art/ui_parts.png`,
   the user's F8 "Dark wood, light text"), the hearts, the energy bar and the item bar's slots: the
   HUD stays a dark frame over a bright world, which reads best. `PixelGrade.INK` stays.

### The palette and the tests

The rule "the colours already there never change" in `art/palettes/hearthvale.gpl` is overridden
by this request. **The master palette is brightened as a whole, colour by colour,** in its order
and with its comment lines, and every PNG is remapped one-to-one through that same table (the 168
colours stay 168 distinct ones at every strength: checked). Pixels outside the palette (the grass
at heights 1 to 7, soft edges) go through the same change directly. Each sheet's own `.gpl` is
written again. So `tests/art/` holds the new art to the new palette exactly as it held the old.
Tests that name a colour of the art (`GROUND_COLORS` is most of each grass tile, the water's
glint, the ground details' petals) follow it. After V1, "the colours already there never change"
holds again, for the new palette. `art/README.md`, `docs/ASSETS.md` and `CLAUDE.md` say so.

No PixelLab generation is needed: it is a recolouring, by script (kept with the session's notes,
reusing phase A's `palette.py`).

### Lighting

Question 4. Recommended: **daylight only** (white noon, dawn and dusk as they are). The nights,
the rooms' dimness and the dungeons stay as they are (the night is a time of lamps and lit
windows, and the brighter art already lifts them a little).

## 2. The trees round the maps (step V2)

### Where they are

Every outdoor map is baked from `tools/greybox/build_maps.gd`; the woods round the edge are
`"tree"` blocks (the homestead's sketch says `T`). Trees inside the maps (the cherry trees, the
meadow's oaks, the homestead's old trees `t`, the willows) are not the ring and stay.

| Area | The ring | Becomes |
|---|---|---|
| Hearthvale (48x36) | north rise, rows 0-1 (height 2, the north road's gap at 36-37); west, columns 0-1 from row 8 (gaps: the lane west, the heart piece's nook); east, (46-47, 8-11) and column 47 from row 12 (gap: the planks to Willowmere); south-east (44-47, 30-33); south, rows 34-35 (gap: the south road) | grass at the height beside it: the north rise's own height 2; **column 47 by the east meadow is made part of the meadow (height 1)**, or it would be a one-cell trench below its edge |
| North Fields (40x30) | rows 0-1 and 28-29, columns 0-1 and 38-39 (gaps: the road in and out; the quarry's rock outcrop stays) | grass. **The thicket in the north-west** (2-12, 2-8) that hides the meadow is a grove, not the ring: it stays, or the secret meadow is open |
| South Field (40x28) | rows 0-1 (gap: the road), 26-27, columns 0-1 and 38-39 | grass |
| Willowmere (40x30) | rows 0-1 and 28-29, columns 0-1 and 38-39 (gap: the walk in from the west) | **open water** (the marsh's base): the marsh stays closed by its pools, and the nook behind the willows stays a nook |
| The Homestead (40x30) | `T` rows 0-1 and 28-29, columns 0-1 and 38-39 (gap: the lane east) | grass. **The farm gains its rim** (a band two cells wide all round) to build, fence and graze on |
| The Old Wood (40x30) | the whole map is trees, with the road and clearings cut out of it: there is no ring apart from the wood itself | question 2 |

No other area is out of doors (the quarry is underground; the rest are rooms and dungeons).

### What keeps the hero in

**Already the map's edge does:** `TerrainQuery` refuses a step out of bounds, and the camera never
shows past the map's edge (`PlayerController.set_camera_bounds`). With the trees gone, the ground
runs to the edge of the screen and he stops there, as he stops at the screen's edge in many
farming games. The ways out (the roads' ends, the lane, the planks, the walk into the marsh) stay
where they are, at the end of their roads. Question 3 offers a low hedge along the edge instead.

### What it disturbs, and how it is put right

- **Hearthvale's heart piece** lies in a nook cut into the west woods at (0, 30), behind one tuft
  of tall grass at (1, 30). With the woods gone it would lie in the open. **Recommended:** two more
  tufts of tall grass at (0, 29) and (0, 31), so it is still reached only by cutting the grass.
- **The North Fields' hidden meadow** stays hidden by its thicket (above).
- **Willowmere's nook** stays closed by the water.
- **The Homestead:** the rim becomes land. The overgrowth (145 things) does not change; `is_land`,
  build mode, pastures and the land map read the new cells. Tests that count the farm's open cells
  or pastures near the edge may follow.
- **Re-baking** (`build_maps.gd -- village north_fields south_field willowmere homestead`, and the
  Old Wood if question 2 says so) re-writes those maps' Height and Decor layers from their sketches,
  overwriting any painting by hand. Every map is baked from its sketch already; the diff of each
  scene is checked to be the trees only. Then `build_maps.gd`'s tree kinds (broadleaf, oak, pine,
  canopy) need nothing new.
- **Things placed near the edges** (exits, `ForageSpot`s, branches, stumps, butterflies, fireflies,
  heart pieces, capture spots, `play_days.gd`'s walks) are checked; none needs to move unless a test
  says so. Enemies stay where they are; they too stop at the map's edge.
- **Tests** that count trees, `Scenery` nodes, solid cells or the cherry trees (`nature_test.gd`,
  `willowmere_test.gd`, `homestead_test.gd`, the scenery tests) follow, each change named in the
  log.

## 3. The steps

- **V1, the colours.** First, as a commit of its own, the brightened master palette with every
  PNG remapped through it (the cat-hero session, local_299b572b, fits the new hero onto that
  palette; the current hero's sheet is remapped only so the tests stay green). Then every picture listed above, the code colours and the noon
  light; tests; before-and-after capture shots of every outdoor area by day, dusk and night, a
  room, a dungeon, the title, and the HUD. Commit, stop for review.
- **V2, the trees.** The sketches, the re-bake, the heart piece's tufts (and the hedge, if chosen);
  tests; before-and-after shots of each area's edges; `tools/play_days.gd -- <dir> days=2 speed=4`
  as the check of the whole. Then `CLAUDE.md`, `art/README.md`, `docs/ASSETS.md`,
  `docs/DECISIONS.md` and `LOG.md`. Commit, stop for review.

At each stop all tests pass (`--continue`). Nothing is pushed or merged until asked.

## 4. Questions for you

1. **How strong?** A brighter, **B vibrant (recommended)**, or C vivid (the mock-ups).
2. **The Old Wood is a forest, not a ring.** **Keep it as it is (recommended)**: its trees are the
   walls of its winding road and hide the shrine. Or take away only its outer two cells (a lane
   round the edge, which opens a short way past the road), or thin it everywhere.
3. **At the map's edge:** **nothing, the ground runs to the screen's edge (recommended)**, or a low
   hedge one cell wide all round (it says "the land ends here", but is a border of green again).
4. **The light:** **daylight only (recommended)**, or also lighter dusks, nights and rooms.

## 5. Risks

- **Brighter washes out the pale things:** the cream plaster, pale stone and white petals are near
  white already; at C they lose their shading. B keeps them.
- **A bright ground under a dark HUD** is a stronger contrast than today; the HUD is left as it is.
- **The edges of the maps are plain** once the woods are gone: a road meets the screen's edge with
  no woods round its gap.

## V1 as built (2026-11-29): the colours

- **Commit 6e19e09:** `hearthvale.gpl` brightened colour by colour (168 in, 168 distinct out, the
  order and comments kept, a comment after `Columns:` saying so); the 29 PNGs of `art/sheets.json`
  but `ui_parts.png` remapped through it; colours outside the palette (the grass on the rises,
  soft edges, the title's painting) by the same change; each sheet's `.gpl` written again; the
  code colours: `GROUND_COLORS` (`8bc74c` ... `fde4b9`, was `86a151` ...), `STAIRS_COLOR`,
  `PATH_COLOR`, `WaterSurface` (glint `b5e3f6`, foam `efeada`, swell `478cce`), `FarmPlot.RIM`
  `7b5033`, `Enemy.WISP_COLOR` `e5fdff`, `TitlePicture.SKY_TOP` `29246c`. The keep's window in the
  title (`TitlePicture.WINDOW`, 12 pixels) keeps its old dark: the screen draws the lit window
  over it, and the title test holds it dark.
- **Commit 76bf5f5:** daylight `(1, 1, 1)` at 07:30 and 17:00 (`data/rules/time.json`); the day's
  test holds it white.
- **Not changed:** `ui_parts.png`, `PanelFrame`, `HeartsBar`, `EnergyBar`, `ItemBar` (their colours
  are the palette's from before V1, no longer in it: no test asks), `PixelGrade.INK`, the lights.
- **The scripts** are kept with the session's notes (`vibrant/vivid.py`, `remap_art.py`,
  `title_window.py`, the old-to-new table `palette_table.json`).
- **Seen:** 23 capture shots before and after (`vibrant/v1/compare/`): the village by day, dawn,
  dusk and night, the east meadow and the nook, the North Fields, the Old Wood, the South Field,
  Willowmere by day and night, the farm by day and night with its animals, a house, the cistern,
  the keep, the quarry, the title, the item bar and the Tab menu.
- **What fits less well, said plainly:** the dark outlines and the night are lifted a little with
  the rest (an outline `2c1917` is now a little lighter); the cream walls are a touch paler; the
  HUD's gold is now a step duller than the world's golds beside it.
- **Tests:** the whole suite, 1,344 cases, exit 0.

## V2 as built (2026-11-29): the woods round the maps taken away

- **The sketches** (`tools/greybox/build_maps.gd`): Hearthvale's north rise row and its ring blocks
  gone, the east meadow one column wider (to the edge, at height 1), the two opened gaps and the
  nook's block no longer needed; the North Fields', the South Field's and Willowmere's four or five
  ring blocks gone (Willowmere's edge is its base, open water); the homestead sketch's `T` are `.`
  and the legend's `T` gone. The Old Wood, the North Fields' thicket, the meadow's and the farm's
  old trees, the cherries and the willows stay. The five maps re-baked: only their tile layers
  changed (and Pip's `figure` line, its default, dropped by the save: nothing changes).
- **The heart piece** in Hearthvale's west edge at (0, 30): two more tufts of tall grass, (0, 29)
  and (0, 31), so it is still reached only by cutting (he moves one axis at a time, so the corner
  between two tufts is closed).
- **Pastures:** the edge of the map closes a pasture as a fence does (`Pasture._kind()` and
  `GameState.pasture_kind()` answer `WALL` off the map, where they answered `OPEN`), so a pen
  fenced against the woods in a save stays a pen, and gains the rim's grass. `docs/DECISIONS.md`
  says why.
- **Tests that followed:** `village_test.gd` (the edge is open and keeps him in; the east meadow at
  height 1 to the edge; a house's roof for the wall a save left him in), `home_test.gd` and
  `nature_test.gd` (266 more cells reachable), `homestead_test.gd` (the village's west edge open;
  the farm's edge open, no tree on it, and the edge keeps him in), `willowmere_test.gd` (the meadow
  to the edge, the way out only at the planks), `quarry_test.gd` (the outcrop on an open edge),
  `decor_test.gd` (every kind of tree only in the Old Wood), `animals_state_test.gd` and
  `build_mode_test.gd` (the land at the edge is grass and can be built on). **Added:**
  `pasture_test.gd`, a pen against the map's edge is closed.
- **Seen:** 15 capture shots before and after (`vibrant/v2/compare/`): the north rise, the east
  meadow, the keep road, the washing line and the nook, the North Fields' road, hidden meadow,
  stream and quarry mouth, the South Field and its ruin, Willowmere by day and night, the farm by
  day and night, the sheep and cows. `tools/play_days.gd` days=2 speed=4: two days, nothing failed
  (`vibrant/v2/play/`).
- **What fits less well, said plainly:** the maps end at the screen's edge with nothing to say
  so: a road's end and any other cell of the edge look alike; the North Fields' thicket and the
  quarry's outcrop now stand alone at their edges; the Old Wood is the one map still ringed.
- **Tests:** the whole suite, 1,345 cases, exit 0.
- **Approved** by the user on 2026-11-29 ("Approve V2"), shown the summary and the before-and-after
  shots. Both steps are built and approved: the plan is finished.
