# N2: the ground and the sky (plan)

Phase N2 of the wasteland pivot (`docs/progress/wasteland-pivot-plan.md`, section 7): the look tried
in N1's stills put into the game itself. **Pictures, colours and light only: no collision, map, rule
or save changes.** No map is baked again; no tile, frame or sheet changes its place or its size.

**The look is Look B, "dust"** (`docs/progress/N1-plan.md`): bare dry earth, an old road, low murky
water, the whole palette remapped dustier as one, a pale warm haze at noon and an eased dusk. It is
**a working choice, taken on the user's word "finish all milestones" (2026-12-16), not picked by
their eye, and theirs to change.** So N2 is built to be easy to turn:
- the remap is **one script run from the pictures and the palette as they stood before N2** (commit
  77533a9), with its numbers at its head; kept with the hand-over notes, not in the project;
- the light's and the grade's numbers are in data (`data/rules/time.json`, `data/rules/screen.json`).

**Two earlier words of the user's are set aside by this phase,** both inside the approved plan's N2,
both recorded in `docs/DECISIONS.md` as working choices that are theirs to turn back:
1. **"Daylight only"** (the vibrant plan's V-4, 2026-11-29: noon is plain white light). N2's noon is
   a pale warm haze. The numbers that turn it off: the two `light` lines at 07:30 and 17:00 in
   `data/rules/time.json`, back to `[1.0, 1.0, 1.0]`.
2. **"The colours already there never change"** (`art/palettes/hearthvale.gpl`): set aside a second
   time (the first was the vibrant plan, at the user's word). Every colour is remapped one-to-one;
   after N2 the rule holds again for the palette as it then stands.

## 1. What changes

### 1.1 The palette and every picture, as one
As the vibrant plan's V1 did (`docs/progress/vibrant-plan.md`), the other way:
- **`art/palettes/hearthvale.gpl`:** each of its 187 colours through N1's function `dust`, in OKLab
  (L lightness, a and b the colour): `mid = 4L(1-L)`, `L' = L + 0.035(1-L)`, `a' = 0.60a + 0.010 mid`,
  `b' = 0.60b + 0.030 mid`; a colour that leaves the screen's range is made less rich, never clipped.
  Order and comment lines kept, a comment saying so; 187 in, 187 distinct out (two that land on one
  are nudged apart by hand, and the plan's "As built" says which).
- **Every PNG the game shows but `ui/art/ui_parts.png`** (32 of the 33): each pixel that is a palette
  colour goes to that colour's new one; a pixel off the palette (the ground on the rises, the title's
  painting, soft edges) goes through the same function. Each sheet's own `.gpl` is written again.
- **Tried by eye before it is baked** (N1's note): the richness at x0.60 (N1's stills) and at x0.70,
  on the real maps through N1's in-memory wrapper. x0.60 is what the stills show and is taken unless
  x0.70 is clearly the better picture; "As built" says which and why.
- **What grows stays green.** The crops (`crops.png`), the vegetable patch of the maps (atlas (6, 6)),
  the trees and saplings he plants (`scenery.png`, the sapling and hedge frames of `placed.png`) and
  the one green sprout among the ground's details are remapped **more gently** (their greens keep
  more of their richness), so the tended field is the richest thing on the screen. Their greens are
  new palette colours, added after the last block under `# wasteland:`. If the plain remap already
  leaves them the richest thing in the stills, this is not done; "As built" says.
- **The hero** (N1 found the cat a little greyer): he is remapped with everything else first and
  looked at on the new ground, front, back and side. If he sinks into it, his sheet takes the gentler
  remap (his darks kept dark, his cape and jerkin most of their colour), his colours added under
  `# wasteland:`. His frames, feet and sizes do not change.
- **The people and the monsters:** remapped with the palette and otherwise left (N5 redraws them).
- **The HUD:** `ui_parts.png` (the boxes' frame, the clock's dial), the hearts, the energy bar, the
  item bar's slots and `PanelFrame` **stay as they are** (N1's stills show them so: a bright frame
  over a dusty world reads well, and the UI's frame is its own line in the pivot's plan). The eleven
  palette colours the HUD draws in code are kept in the palette file, after the wasteland's, under
  `# hud:`, so `tests/ui/hud_colours_test.gd` still holds them to it. Item icons are art and go with
  the art.
- **The title's picture** (`ui/title/backdrop.png`) is remapped with everything, with
  `TitlePicture.SKY_TOP`, so the title is one look with the game until N3 repaints it; the keep's
  window stays dark in the picture (the screen lights it), as the vibrant plan kept it.

### 1.2 The ground, painted again in its own places
No tile moves; a map shows the new picture where it showed the old.

| Place | Today | Becomes | From |
|---|---|---|---|
| Atlas rows 0 and 8 (the ground and the same ground solid), heights 0 to 7 | quiet grass, lighter on each rise, then sand and pale stone | **dry earth**: a quiet grain on a plain colour, a little paler on each rise; heights 4 to 7 (where no map goes) the same pattern in today's sand and pale stone, remapped. One pattern in eight sets of colours, each height's colours the first's by one ratio, as today (`GroundDetail.tint_of()`) | N1's W1 tile 14 |
| Atlas row 2, the path, heights 0 to 7 | orange earth with dots | **the old road**: packed grey-brown earth, a few flat stones, quiet (the plain colour still most of the tile, as the test asks) | a new call (W5), else N1's W1 tile 2 |
| Atlas (5, 3) and row 11's four frames | blue water | **low murky water**, the movement kept | today's frames recoloured |
| Atlas (7, 6) | lily pads | dried | recoloured |
| Atlas row 6: the three flowers and the tuft | flowers | dead scrub, tall dry grass, a thorn bush, a withered tuft | N1's W4 21, 23, 22, 2 |
| Atlas row 3's rock and fence (the old solid tiles with ground under them) | on grass | on the new ground | the props over the new tile |
| Atlas row 23, the marsh's ground and its twin | mossy ground | a drying fen: the same quiet pattern, duller and browner (a new picture only if W5 gives a better one) | recoloured, or W5 |
| `ground_edges.png` rows 0 to 7, the fringe over a path | grass lapping over the path | the dry ground lapping over the road: the same shapes, filled with the new ground's own pixels, a darker line at the lip | by script |
| `ground_edges.png` row 8 (the bank), 9 (the faces), 10 (the lava's rim) | | remapped only | |
| `ground_details.png` frames 0 to 9 (the grass's) | clover, flowers, blades, patches, pebbles, a worn spot | a thin crack, a forked crack, a dry tuft, a green sprout (rare: the hopeful one), straw blades, a dead tuft, dust specks, a net of cracks, two pebbles, a rusted bolt | N1's W4 3, 43, 0, 48, 1, 40, 7, 4, 5, 8, made small and quiet as the test asks |
| `ground_details.png` frames 10 to 15 (the path's) | | the same pictures brought to the new road's colours | by script |
| `ground_details.png` the rest (floor, ledge, cave, marsh) | | remapped only | |
| `breakables.png` frames 0, 1, 5, 6 | tall grass, cut grass, weeds, a bush | withered | recoloured |

- **The details' names** in `GroundDetails.FRAMES`, `data/rules/ground_detail.json` and
  `art/sheets.json` change with their pictures (`clover` becomes `crack`'s like and so on), so no
  name lies about what it shows; the frames' numbers, the chances and the drifts' rule do not change,
  but for the two crack details' weights, which N1 found a little many: tried at half, by eye.
- **Not laid anywhere:** N1's note of "the meadow's tile" as dried grass. There is no such tile: the
  ground on a rise is the meadow's own tile in another tone. Dried grass as a ground of its own would
  want a map baked again, which is not N2's.
- **Not N2's** (remapped with the palette and otherwise left; N3's): houses, roofs, walls, windows,
  doors, insides, the relief, props, lamp posts, hulks, the lamp line, the title's new picture,
  names and signs. People and monsters are N5's.

### 1.3 The colours in code that match the art
Each changed with the art, through the same function or to the new picture's own colour:
`GreyboxTiles.GROUND_COLORS` (the new ground's plain colour at each height), `STAIRS_COLOR`,
`PATH_COLOR` (the road's plain colour), `WaterSurface`'s glint, foam and swell (the murky water's
own), `FarmPlot.RIM`, `Enemy.WISP_COLOR`, `TitlePicture.SKY_TOP`, `BuildingArt.TWINE` and `PEG`, and
the burst of leaves a cut tuft throws (`Burst`, green today: straw). **Left:** `PixelGrade.INK`
(the vibrant plan left it too), every light's colour (`Ambience`, `LavaGlow`, `WindowGlow`), the
shadows, the petals (the village's blossom is N3's), and the HUD's colours.

### 1.4 The light and the grade
`data/rules/time.json`, the hour's light outdoors (N1's numbers):

| At | Today | N2 |
|---|---|---|
| 06:00 | 1.0, 0.84, 0.74 | 1.0, 0.82, 0.68 |
| 07:30 and 17:00 | 1.0, 1.0, 1.0 | **1.0, 0.965, 0.90** (the haze) |
| 18:30 | 1.0, 0.76, 0.58 | 1.0, 0.80, 0.64 (eased, so warm ground does not turn red) |
| 19:45 | 0.72, 0.58, 0.80 | 0.72, 0.56, 0.70 |
| 21:00 | 0.54, 0.56, 0.80 | 0.54, 0.54, 0.74 |
| 02:00 | 0.48, 0.50, 0.76 | 0.48, 0.48, 0.70 |

`data/rules/screen.json`: the vignette and the glow as they are. The grade's warm shift by day now
lies on warm ground under warm light: tried by eye at today's numbers and at half by day; the choice
and the numbers in "As built". The grade's own rule (white stays white, black stays black) stands.
Rooms, dungeons, the quarry and the crypt keep their light.

## 2. PixelLab
The balance before: **1,319 of 2,000** (the month refills on 2026-12-28). **At most 70 generations.**
Each call logged in `art/pixellab/prompts.md` under "Wasteland N2", raw output in
`art/pixellab/wasteland-n2/`. Made the usual way: the game's own tiles as style pictures, the
wasteland's style sentence, no palette in the call, then brought onto the palette by script.

| # | Tool | What | Cost |
|---|---|---|---|
| W5 | `create_tiles_pro`, style mode, segmentation, 16 px | 16 ground tiles: the old road six ways (packed earth, a few flat stones, quiet), the dry ground four ways (in case a quieter one than W1 14 comes), drying marsh mud two ways, low murky water two ways, wind-swept dust, an old field's faint furrows | 10 |
| spare | one more tiles call or one small-pieces call | only if the road or the details want it | up to 20 |

N1's raw pieces (`art/pixellab/wasteland-n1/`) are used where they serve: W1 14 (the ground), W4
(the details and the scrub).

## 3. Tests that will move
- `tests/core/time/day_clock_test.gd`: noon white becomes the data's haze (warm, pale, not white).
- `tests/art/ground_edges_sheet_test.gd`: the bank's four colours, remapped.
- `tests/art/ground_details_sheet_test.gd`: the two petal colours give way to the sprout's greens.
- `tests/core/art/ground_details_test.gd` and whatever names a ground detail: the new names.
- `tests/ui/polish_test.gd` (the title: night at the top, last light low, grass at the foot) and
  `tests/core/art/screen_look_test.gd`, if their bounds are crossed.
- Any test that names a colour of the art by its hex: followed, each named in the log.
- **New:** `tests/art/wasteland_palette_test.gd`: the palette's blocks (187 remapped and distinct,
  the wasteland's, the HUD's kept eleven), the ground dry (its plain colour warm, not green) and
  quiet, the tended crop greener than the ground, and noon's haze the data's own.
- The whole suite, `tests/art` after the import, and `tools/screen_check.gd`.

## 4. Pictures
A game window opens for under a minute at a time for these. Before and after, in
`docs/progress/wasteland/N2/`: the village (noon, the east meadow, the field and pond, the nook,
dawn, dusk, night), the North Fields (the road in, the bridge, night), the South Field, the Old
Wood, the homestead (the plot, crops, the yard, the overgrown land, the pond, the hens, night),
Willowmere by day and night, a room, the quarry's floor 1, the Ember Hollow, a dungeon, the crypt,
the title, the pack and the hero; and side-by-side sheets.

## 5. Every new thing drawn, checked
The pivot's rule: *would someone who knows the games the user named think this was taken from one of
them?* N2 names nothing in the game (the details' names are code's, never shown).

| Thing | What it is here | The check |
|---|---|---|
| Dry earth, paler on the rises | A quiet grain on a plain tan | Plain ground of any dry land. Not cracked desert hexagons, no craters, no scorch |
| The old road | Packed grey-brown earth with a few flat stones | A cart road. No tarmac, no road markings, nothing of our own world's roads |
| Low murky water | Today's water, duller and browner, still moving | Plain. Not green or yellow "bad" water, nothing that glows |
| Cracks, dry tufts, dust, pebbles, a green sprout | Small still touches on the ground | Plain |
| A rusted bolt (one detail) | A bolt and nut, a few pixels | Scrap of the valley's own engines. Not a bottle top, a coin or a can; nothing to pick up |
| Dead scrub, tall dry grass, a thorn bush | Where flowers were | Plain. No mutated plants, no glowing fungus |
| The colours | The game's own palette, remapped as one | Not a green or sepia filter over the screen: each picture's own colours change, and the grade's rule (white stays white) stands |
| The hazy noon | The day's light a pale warm tint | A dusty sky's light. Not a green or yellow "poisoned" sky |

Not drawn at all: craters, warning signs, barrels, glowing anything, shelters, cars, guns, anything
of another game.

## 6. Order of work
1. Before pictures. 2. The remap script, tried through N1's wrapper (nothing written). 3. W5 and the
ground's pieces. 4. The build written into the project: palette, PNGs, sheet palettes. 5. The colours
in code, the light and the grade, the details' names. 6. Tests. 7. After pictures and sheets.
8. Documents, the hand-over note and script, commits by explicit paths. Nothing is pushed.

## As built (2026-12-16)

**Look B, "dust", is in the game on every outdoor screen.** It is a working choice taken on the
user's word "finish all milestones", not picked by their eye, and theirs to change. No collision,
map, rule or save changed; no tile moved in the atlas and no map was baked again.

### The two earlier words of the user's that this sets aside
1. **"Daylight only"** (plain white light by day). By day the light is now a pale warm haze,
   `[1.0, 0.965, 0.90]`. **To turn it off:** in `data/rules/time.json`'s `"light"` list, the
   `"color"` of the lines at `"07:30"` and `"17:00"` back to `[1.0, 1.0, 1.0]`; the test that holds
   the haze is `tests/core/time/day_clock_test.gd` (`test_the_light_follows_the_hour`).
2. **"The colours already there never change."** All 187 colours of the master palette and every
   picture held to it were remapped as one. **To turn it back:** `git checkout 77533a9 -- art/palettes 'gameplay/art/*.png' gameplay/player/player_sheet.png 'world/tiles/*.png' ui/title/backdrop.png`
   brings back the palette and every picture as they were (then the code colours of section 1.3
   and the tests of this commit go back with `git revert`); or run the script again with
   `CHROMA = 1.0`, `LIFT = 0`, `CAST_A = CAST_B = 0` to keep the dry ground and the road on the
   palette's old richness (the script takes those numbers; that build was not tried).

### What was made
- **The palette** (`art/palettes/hearthvale.gpl`): its 187 colours remapped one-to-one in their
  places (OKLab: chroma x0.60; lightness `L + 0.035 (1 - L)`; a cast of `+0.010` and `+0.030` on
  the two colour axes times `4 L (1 - L)`, so none at black or white). No two landed on one. Then
  62 under `# wasteland:` and 11 under `# hud:`: **260**. Every sheet's own `.gpl` written again.
- **Every PNG but `ui/art/ui_parts.png`** through the remap (31 files), and on top of it:

| Where | Now | From |
|---|---|---|
| Atlas rows 0 and 8, heights 0 to 7 | dry earth, a quiet grain, three colours; plain `dbae76`, then `e4b77f`, `eec087`, `ebc69a`, `dec58f`, `e8cea1`, `f2d9b5`, `f9e6c7` | N1's W1 tile 14; each rise the same tile by one ratio |
| Atlas row 2, heights 0 to 7 | the old road: packed grey-brown earth, a few flat stones, four colours; plain `9c8468` | W5 tile 0 |
| Atlas row 3: tree, rock, fence | the prop over the new ground | script |
| Atlas (5, 3) and row 11 | low murky water (`747968`, ripple `80846d`), four frames still moving | the old water, recoloured |
| Atlas row 6, columns 0 to 3 | a dead bush, tall dry grass, a thorn bush, a withered tuft | N1's W4 21, 23, 22, 2 |
| Atlas (7, 6), rows 23 and 24 | withered lily pads; the marsh half withered (olive-brown ground, straw reeds) | recolour |
| `ground_edges.png` rows 0 to 7 | the fringe in the new ground's pixels, one darker lip | script |
| `ground_details.png` 0 to 9 | `hairline`, `forked_crack`, `dry_tuft`, `sprout` (green), `straw`, `dead_tuft`, `dust_specks`, `crack_net`, `pebbles`, `bolt` | N1's W4 3, 43, 0, 48, 1, 40, 7, 4, 5, 8 |
| `ground_details.png` 10 to 15 | the road's pebbles, ruts, sprig, sand, flat stone, specks in the road's colours | recolour |
| `breakables.png` | tall grass, cut grass, weeds and the bush withered | recolour |
| `crops.png`, `scenery.png`, the vegetable patch, the hedge, flower beds and saplings of `placed.png` | **still green** (the gentle remap: chroma x0.86) | recolour |
| `player_sheet.png` | the gentle remap: a warm grey cat, his cape still blue | recolour |
| `ui/title/backdrop.png` | the same painting, dustier; the keep's window kept dark | recolour |

- **In code:** `GreyboxTiles.GROUND_COLORS`, `STAIRS_COLOR` (`a9937a`), `PATH_COLOR` (`9c8468`);
  `WaterSurface`'s glint, foam and swell; `FarmPlot.RIM` (`7f5733`); `Enemy.WISP_COLOR`
  (`eefbfa`); `TitlePicture.SKY_TOP` (`39324f`); `BuildingArt.TWINE` and `PEG`; `Burst`'s `leaves`
  (straw). The ten details' names in `GroundDetails.FRAMES`, `art/sheets.json` and
  `data/rules/ground_detail.json` (weights: cracks 2 and 1, tufts and straw 3, the sprout 1,
  pebbles 2, the bolt 1; drifts of `dust_specks` and `crack_net`).
- **In data:** `time.json`'s light as section 1.4 says; `screen.json`'s grade at 07:30 and 17:00
  halved (`[0.018, 0.006, -0.015]`).
- **PixelLab:** one call, W5, 10 generations (`art/pixellab/prompts.md`, "Wasteland N2"). 1,319
  before, **1,309** left; 50 spent in the pivot so far of the plan's 500.

### What was tried, and what was not
- **The grade by day at half** was captured beside the full shift (the village at noon): at full
  the ground read as orange, at half as sand. Half is kept.
- **The cracks** were drawn first as N1's stills had them, where they read as dark twigs; they are
  now brought 35% toward the ground's colour.
- **Chroma x0.70 was not captured beside x0.60,** and **W5's pale cracked earth (tile 8) was not
  tried as the ground:** the first build matched N1's look B still closely (the village at noon and
  at dusk, side by side), and that still is what the working choice was made from.
- **N1's wrapper was not used** (section 6's step 2): the build was written into the working tree
  and looked at there, with git and a copy of the pictures as they were (`n2_orig.py`) to go back to.
- **The crack details' weights** are the new ones above, not "half": a quarter of the dry earth's
  details are cracks (they were N1's two most common).

### Tests
- New: `tests/art/wasteland_palette_test.gd` (six tests: the palette's blocks and its 260 colours,
  the remapped colours dusty and warm, the ground dry at every height and the road greyer and
  darker, the water murky and still moving, what grows still green, the hero still grey and blue).
- Moved with the look: `day_clock_test.gd` (the haze by day), `ground_edges_sheet_test.gd` (the
  bank's four colours), `ground_details_sheet_test.gd` (no petal colours), `ground_details_test.gd`
  (the details' names), `axe_art_test.gd` and `ember_art_test.gd` (the plain tools' iron is a warm
  grey now: its saturation bound 0.5, it was 0.3), `polish_test.gd` (the title's night sky under
  0.25 bright, it was 0.2: the remap lifts the darks).
- `tools/screen_check.gd`: every check holds.

### Pictures
`docs/progress/wasteland/N2/`: 32 side-by-side sheets (`sheet-<shot>.png`: before on the left, after
on the right, each at half size) and the 32 after shots at full size in `after/`. The same capture
shots both times: the village (1, 4, 5, 54; dawn 89, dusk 90, night 92), the North Fields (40, 41;
night 94), the South Field (12, 14), the Old Wood (44, 45), the homestead (110, 116, 160, 162, 164,
193; night 165), Willowmere (141; night 142), the farmhouse (97), Elder Bram's house (7), the
quarry's floor 1 (145), the Ember Hollow (232), the cellar (20), the crypt (71), the title (245),
the pack (211) and the hero (246). The before shots at full size are not kept in the project: they
are the game at commit 77533a9.

### What fits badly
- **Everything N3 and N5 will redraw is the cosy picture in dusty colours:** whole roofs and clean
  plaster, the red and white stalls, clay pots, hay, the washing line, lit lamp posts, the scarecrow,
  green slimes, the people's clean clothes. On dry ground they look more out of place than they did
  on grass.
- **The title** is the cosy village at dusk, cherry trees in blossom on green grass, only dustier,
  and still says "An old farm, a field gone wild, and lights over the old keep." N3's.
- **The HUD is the brightest thing on the screen now.** Its gold frame, red hearts and green bar
  were made for the vibrant world and kept as they were.
- **Every grey went warm.** The remap's cast takes the cool out of the tools' iron, the slate roof,
  the dungeons' stone and the quarry's rock: iron reads as a brown-grey. Right for rust and dust,
  wrong if the engines are to be cold iron: N3 will want greys of its own.
- **The hero's fur is a warm grey,** nearer the ground's colour than it was on grass. He is found
  by his dark outline and blue cape; from the front, where little cape shows, he is the least clear.
- **Indoors and underground are paler and flatter** (the farmhouse, the quarry, the cellar): they
  went through the remap with no repainting. The Ember Hollow's lava is duller than it was.
- **The ground is one plain tan from edge to edge.** With the woods gone (2026-12-06) and the grass
  gone now, the outdoor maps are wide and empty until N3's ruins and hulks stand on them. The rises
  are told from the valley floor only by a paler tone and their lit edges.
- **The pond and the stream read as dull grey-green slabs** with a hard brown rim. Low and murky as
  asked, but the bank was cut for blue water on grass.
- **The marsh kept more green than the rest** (half withered by recolour), so Willowmere is the
  one outdoor map that does not look dry. That may be right for a fen; it was not chosen by eye
  against a drier one.
- **Some forage is still cosy:** the pink fallen blossom, red mushrooms, berries.
- **The ground is "grass" and the road "path" everywhere in code and data,** and the maps' dead
  bushes are still `flowers_red`, `flowers_yellow` and `flowers_blue`.
- **Which cell shows which ground detail changed on every map** (the details are picked by name
  order and were renamed). Nothing in play reads them.

### What N3 needs
- The scripts and a note are with the session's notes (`wasteland-n2-handover.md`,
  `wasteland-n2-scripts/`): `n2_build.py` (the whole build, from the pictures as they were),
  `n2_orig.py` (those pictures, from commit 77533a9), `onto_dust.py` (a new PixelLab picture
  brought onto the palette as it stands).
- **A new picture goes: lifted, dusted, snapped** (`onto_dust.py`); what grows and the hero go
  through the gentle remap instead. New colours go in a block of the phase's own before `# hud:`,
  and `tests/art/wasteland_palette_test.gd`'s `BLOCKS` names it.
- **Do not run `n2_build.py` again after adding colours to the palette by hand:** it writes the
  palette from the one at commit 77533a9.
- N1's unused pieces are still there: W2 (roofs, walls, windows, the door), W3 (hulks, poles,
  heaps), most of W4 (small scrap and props), and W5's fifteen spare ground tiles.
- `TitlePicture.SKY_TOP`, `WINDOW`, `STARS`, `HORIZON` and `CHERRY_FEET` describe today's title
  picture; a new one moves them (and the title test's bounds).

### For the coordinator
- **`CLAUDE.md`:** N2 is built (commit df4cc2b, the game; the documents and pictures in the commit after it), look B "dust" still a working choice. The palette is
  260 colours (187 remapped as one a second time, then `# wasteland:` 62 and `# hud:` 11), and its
  rule now reads "the colours there never change but by a remap of them all". "Noon plain white
  light (Daylight only)" no longer holds: by day a pale warm haze, turned off by two lines of
  `time.json`. The grade by day is half what it was. The ground's ten details have new names. The
  ground's colours in code (`GROUND_COLORS`, `PATH_COLOR`, the water's) are the dry ones. "The grass
  and the marsh's ground are a quiet grain" now reads "the dry earth". `tools/capture.gd`'s shots
  are unchanged (still ending at 284). Generations: 1,309 of 2,000 left.
- **`docs/ROADMAP.md`:** N2 done, with its commit; N3 next.
- **`docs/GDD.md`:** where it marks the look *(N2)*: the valley floor is dry tan earth, the roads
  packed grey-brown earth, the water low and grey-green, the tended field and what he plants the
  only rich green; the day is hazy and warm, dusk eased, the night a little less blue.
