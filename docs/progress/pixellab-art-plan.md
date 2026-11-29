# All of Hearthvale's art from PixelLab — the plan

The user's word, 2026-11-28: "Lets ditch the pack and use pixellab to generate all the art." Every
picture the game shows today (the Ninja Adventure pack's, and the few still the game's own) is
replaced by art made with PixelLab, in one look. The user's plan is **Pixel Apprentice** ($12 a month):
2,000 generations until 2026-12-28, eight jobs at once, the paid tools open. PixelLab's music and sound
tools are not in the plan, and the game's sound stays made in code anyway.

This file is step 1: the plan and a few style probes. **Nothing in the game has changed.** Step 2 is
seven phases (A to G), each built by a session of its own and stopped for the user's review.

## What the user has decided

**2026-11-28, shown the plan, the probe pictures, the budget and the fourteen questions: "Approve as
recommended".** All fourteen stand as section 8 recommends them:

- **P1** people stay 16 px, one cell; **P2** the hero is the trial's 16 px wanderer
  (`ecd21e1f-f700-4213-abcb-37216b39fca6`); **P3** the style pictures are the wanderer, then the
  approved people, then the approved items; **P4** a new master palette of about 48 colours from the
  approved art replaces the pack's 53; **P5** no frame size or pivot changes.
- **P6** the ground is made with the pro tilesets, one shown to the user first; **P7** the pack's
  folder is removed from the working tree at the end of phase G, kept in git history; **P8** the
  coordinator changes CLAUDE.md's pack rules at each phase's end and replaces them after phase G.
- **P9** `docs/ASSETS.md` gets a PixelLab section (plan, dates, terms as read), and the game's credits
  say "Art made with PixelLab"; **P10** what is drawn in code stays drawn in code; **P11** villagers
  face the viewer only, breathing and blinking by script; **P12** a new title picture, the places in
  `TitlePicture` moved to it; **P13** a phase that would spend more than half again its estimate
  stops and asks; **P14** near misses are put right by hand edits, and `docs/ASSETS.md` says so.

**How far it has come:** step 1 (this plan and the probes) written and committed (`f249833`), approved
2026-11-28. **Phase A (the hero and the villagers): built on 2026-11-28 (`a5c42a7`) and approved the same day.** Shown the summary and the before-and-after pictures, the user said: "Approve, start B". **Phase B (monsters, animals and critters): built on 2026-11-28 (`87e5bfc`) and approved the same day.** Shown the summary and the before-and-after pictures, the user said: "Approve, start C". **Phase C (items, crops and the small things of the world): built on 2026-11-28 (`2c14495`) and approved the same day.** Shown the summary and the before-and-after pictures, the user said: "Approve, start D". **Phase D (the ground, the water, the edges and the trees): its first stop shown on 2026-11-28 (one pro tileset in a mock scene), the user said "Yes, quiet grass"; built the same day (`e5a487e`) and approved the same day.** Shown the summary and the before-and-after pictures, the user said: "Approve, start E". **Phase E (buildings, interiors and the walls' relief): built on 2026-11-28 in the phase D session, at the user's word ("start phase E here") (`6036aef`), and approved the same day.** Shown the summary and the before-and-after pictures, the user said: "Approve, start F". **Phase F (the tools in his hands): built on 2026-11-28 in the same session (`39dc010`) and approved the same day.** Shown the summary and the before-and-after films, the user said: "Approve, start G". **Phase G (the title, the UI, and the pack taken out): built on 2026-11-28 in the same session and waiting for the user's review; with it every phase of the plan is built.**

## 0. In short

- **The probes say it can be done in one look.** 24 generations bought a hero, 64 people, creatures
  and animals, 64 items and props, a 24 px hero to compare, a walk, and a grass-and-path tileset
  (section 3). The people, creatures, items and props sit together as one hand's work.
- **It is far cheaper than first feared.** The object tool draws **64 different 16x16 things for 10
  generations**, each from its own words, in the style of the pictures it is given. The estimate for
  the whole game is **about 550 generations, about 800 with retries, 1,150 if every phase hits its cap**, of the 2,000 this month
  (section 7).
- **Nothing in play changes.** Every sheet keeps its size, frames, order, pivot and flash row; every
  tile keeps its place in the atlas. Art never changes timing, hits or collisions (section 9).
- **Three things the probes found that the plan must answer:**
  1. **At 16 px the walk barely moves.** PixelLab's walk template on the 16 px hero gives six frames
     that are nearly one picture. The hero's poses need its custom animations or a hand's edit
     (phase A, section 5).
  2. **A 24 px hero is another person.** Asked for the same wanderer at 24 px, the tool drew a
     long-haired girl with a green bedroll on her head. People stay at 16 px (P1).
  3. **The pack's palette muddies the new art.** The items laid on the pack's 53 colours lose their
     yellows and their greys turn teal. A new master palette is made from the approved probes (P4).
- **Fourteen questions for you** in section 8. The four that decide the rest: people at 16 px (P1),
  the style anchor (P3), the palette (P4), and the terrain's tool (P6).

## 1. What the game's art is today

30 PNGs, each in `art/sheets.json` and checked by `tests/art/`. "Pack" is Ninja Adventure (the farm
look, 2026-11-25/26), "own" is the game's own (drawn by its retired tools, or by a script from the
user's PixelLab sheets of 2026-11-20).

| Sheet | Frame | Pictures | Pivot | Flash row | Whose today |
|---|---|---|---|---|---|
| `gameplay/player/player_sheet.png` | 32x32 | 75: 25 poses x 3 rows (down, up, side facing left) | his feet (16, 24) | no | pack (its ninja, recoloured) |
| `gameplay/art/held_tools.png` | 40x56 | 75: hoe, pickaxe, can, axe in three tiers, the sprinkler, by facing and pose | his feet (20, 40) | yes | pack; the sprinkler own |
| `gameplay/art/villager.png` | 16x32 | 24: eight figures, each rest, breathe, blink | (8, 31) | yes | pack |
| `gameplay/art/slime.png`, `wisp.png`, `bat.png` | 16x16 | 3 each | (8, 15), (8, 18), (8, 8) | yes | pack |
| `gameplay/art/goblin.png` | 16x24 | 5: front, front draw, back, side, side draw | (8, 23) | yes | pack |
| `gameplay/art/warden.png` | 32x40 | 4: stand, step, gaze, stunned | (16, 39) | yes | own |
| `gameplay/art/shade.png` | 32x40 | 3: drift a, drift b, bound | (16, 42) | yes | own |
| `gameplay/art/animals.png` | 24x20 | 8: sheep and cow, stand, walk, graze, blink | (12, 18), face left | yes | the cow pack, the sheep own |
| `gameplay/art/critters.png` | 16x16 | 8: hen x 4, two butterflies x 2 | (8, 14); butterflies (8, 8) | yes | the hens pack, the butterflies own |
| `gameplay/art/items.png` | 16x16 | 80 icons | the cell | yes | pack; five own (shuttle, cattail root, wisp ember, sprinkler, sheep) |
| `gameplay/art/crops.png` | 16x16 | 13 | the cell | yes | pack |
| `gameplay/art/soil.png` | 16x16 | 4 | the cell | yes | pack |
| `gameplay/art/forage.png` | 16x16 | 12: six plants, full and picked | the cell | yes | pack |
| `gameplay/art/rocks.png` | 16x16 | 11: ores, ladder, lift, rock, boulders | the cell | yes | pack |
| `gameplay/art/breakables.png` | 16x16 | 8 | the cell | yes | pack |
| `gameplay/art/crafted.png` | 16x16 | 9 furnishings | the cell | yes | pack; the sprinkler own |
| `gameplay/art/placed.png` | 16x16 | 25 placeables | the cell | yes | pack; the hand own |
| `gameplay/art/crystal.png` | 16x16 | 3 | (0, 1) | yes | own |
| `gameplay/art/torch.png` | 16x24 | 3 | (0, 9) | yes | pack |
| `gameplay/art/dummy.png` | 16x24 | 1 | (8, 23) | yes | own |
| `gameplay/art/brambles.png` | 16x16 | 1 | the cell | yes | own |
| `world/tiles/greybox_tiles.png` | 16x16 | 8 x 34 tiles; rows 12 and 27 are markers, never seen | the cell | no | pack, but the markers |
| `world/tiles/scenery.png` | 48x48 in cells of 56 | 7 trees | the trunk's foot (24, 45) | no | pack |
| `world/tiles/relief.png` | 96x112 | wall faces and tops, the pillar, roof ridges (`ReliefAtlas`) | as placed | no | pack |
| `world/tiles/ground_details.png` | 16x16 | 26 | the cell | no | pack |
| `world/tiles/ground_edges.png` | 304x160 | grass over a path at 8 heights, the water's bank (19 pieces a row), two cliff faces (`EdgeAtlas`) | the cell | no | pack |
| `ui/title/backdrop.png` | 640x360 | 1 | the screen; the window, 14 stars, 7 cherry feet are places in `TitlePicture` | no | own |
| `ui/art/ui_parts.png` | 104x32 | the box's frame in nine pieces, the clock's dial | `UiParts` | no | the frame pack, the dial own |

**About 860 pictures** in all: 380 framed sprites, about 256 tiles, about 180 edge pieces, 26 details,
7 trees, the relief, the title and the UI. Many are not drawn by PixelLab at all: every flash row is
made by a script from the frame's shape, the copper and iron tools are the plain ones recoloured, the
grass's eight heights are one grass in eight tones, and a "picked" forage spot is its full picture
with the fruit taken off.

**What stays drawn in code, unchanged** (F9 of the farm look, carried over as P10): shadows, cast
shadows and soft edges (`HeightShading`), bursts and sparks, the sword's blade, lights and darkness
(`AreaLighting`, `Ambience`), the water's movement and reflections, mist, fireflies, the boxes' frames
built from `ui_parts`' pieces (`PanelFrame`), the hearts, the energy bar and the item bar's slots, the
dial's hand, the title's stars, window and petals, a site's string and pegs, lit windows, and the
things outlined in `PixelGrade.INK` (chests, dungeon doors, signposts, pickups, plates, push blocks).
The fonts and all sound stay made in code.

**Colours in code that match the art** and change in the phase that changes their art:
`GreyboxTiles.GROUND_COLORS` (phase D), `WaterSurface` (D), `Enemy.WISP_COLOR` (B), `FarmPlot.RIM`
(C), `HeartsBar`, `EnergyBar`, `ItemBar`, `PanelFrame.GOLD` (G), `TitlePicture.SKY_TOP` (G),
`PixelGrade.INK` (checked in C, kept if the new outlines are near it).

## 2. What PixelLab offers for each kind of picture

Read on 2026-11-28 with `search_help` (free). Prices are in generations.

| Tool | What it makes | Cost | Takes a style picture / a palette |
|---|---|---|---|
| `create_1_direction_object` | **many different objects in one call**, each from its own words (`item_descriptions`): 64 at up to 32 px, 16 at 43 to 64 px, 4 at 86 to 128 | 10 (15 at 33 to 42 px and 65 to 85 px) | yes (up to 8 pictures) / yes |
| `create_character` v3 | a person in 8 directions | 2 (16 to 90 px); with a sprite of ours as the front, 1 | no / no |
| `create_character` pro | a person in 8 directions matched to another | 10 | yes (`style_character_id`) / yes |
| `animate_character` template | a stock clip (walk, run, idle, hurt, death, pick up...) | 1 a direction | no / no |
| `animate_character` v3, pixminimax | a motion from words, 4 to 16 frames | 1 a direction at this size | / yes |
| `create_topdown_tileset` standard | two grounds that join, 16 corner tiles | 1 | no / no |
| `create_topdown_tileset` pro | the same, painted richer, banks and cliffs | 15 | yes / yes |
| `create_tiles_pro` | 16 separate tiles, or a joining set | 10 | yes / yes |
| `create_building_kit` | walls, roofs, floors as tiles | 10 to 25 | no / yes |
| `create_image_pro` | one picture, any size; 640x360 | 25 at that size | yes / yes |
| `create_ui_asset` | frames, panels, dials | 10 | yes / yes |
| `reduce_colors` | a picture brought onto a palette | 0.1 | / a palette picture |
| `pixelart_workbench` | exact edits, mirroring, splitting, checking | free | |

## 3. The style probes (2026-11-28, 24 generations)

All in `art/pixellab-trial/probes/` (Godot ignores `art/`). The contact sheets are 4x, the scene 3x.

| Probe | Tool | Cost | What it showed |
|---|---|---|---|
| 64 people, creatures, animals (`people/`, `sheet_people_creatures.png`) | `create_1_direction_object`, 16 px, the wanderer's front and side as style | 10 | **The eight villagers each read as themselves** (Bram's beard and staff, Tilda's apron, Rolf's helmet and spear, Henrik's reed hat); the slime, bat, wisp, goblin, hen, sheep, cow and butterfly are one family with them. 32 slots were named; the tool filled the rest with more creatures in the same look |
| 64 items and props (`items/`, `sheet_items_props.png`) | the same, the wanderer's front as style | 10 | Nearly every icon is right at the first try: tools, crops, food, ores, bars, rocks, bush, stump, chest, workbench, furnace, fence, bench, lamp post, soil. **One miss:** the sprinkler came out a scarecrow. Some props drawn "seen from above" are seen from the front, which is what the game wants |
| the hero at 24 px (`wanderer-v3-24/`) | `create_character` v3, the same words | 2 | Another person: long hair, a girl's face, the bedroll on the head. A third taller than everyone else |
| a walk at 16 px (`walk-16/`) | `animate_character`, the `walking` template, facing down | 1 | **Six frames that are nearly one picture:** at 16 px the template hardly moves the legs |
| grass and a path (`tileset/`) | `create_topdown_tileset` standard, 16 px | 1 | It joins, but the grass is flat and bright beside the sprites, and the path plain: the standard tool is too plain for this game (P6) |

`sheet_heroes_16_24_walk.png` sets the 16 px hero (the trial's, 2026-11-27) beside the 24 px one and
the walk. `mock_scene.png` lays the probes on the tileset: the hero at 16 and 24 px on the path, the
villagers, creatures, animals, rocks, plants and furnishings round it. `sheet_items_props_in_pack_palette.png`
is the items forced onto the pack's 53 colours by a script (no generation): the golds go brown, the
greys teal, the cream of the egg and wool goes yellow.

The trial of 2026-11-27 (`art/pixellab-trial/prompts.md`, `wanderer-*`) is the hero used as the anchor
here: character `ecd21e1f-f700-4213-abcb-37216b39fca6`, v3, 16 px, 8 directions. The pictures made in
these probes are kept on PixelLab under the user's account and in the folder; none is in the game.

## 4. Locking the style first

One look across ~860 pictures from a tool with no seed for characters needs four things fixed before
the first sheet is made, and kept for every call after:

1. **The anchor.** The 16 px wanderer (front and side) is the first style picture of every call that
   takes one. Once phase A is approved, the approved hero and villager frames join it, and from phase
   C the approved items sheet too: up to eight pictures, always the same ones, saved in
   `art/pixellab/style/` with a list of which calls used which (P3).
2. **The palette.** A new master palette is made from the approved probes and phase A's art: their
   colours gathered and brought down to about 48 by a script (free), saved as
   `art/palettes/hearthvale.gpl` over the pack's. Every call that takes a `palette` gets it; what came
   from a tool that doesn't is brought onto it with `reduce_colors` (0.1) or the fitting script (P4).
   The test that reads the master palette (`tests/art/axe_art_test.gd`, "every colour is the palette's
   or its pickaxes'") is rewritten in phase F with the axes; the sheets' own palettes
   (`art/palettes/<sheet>.gpl`) are written again by each phase for the sheets it changes. Phase A
   makes one call both with and without the palette and keeps the better (10 generations).
3. **Proportions.** People are 16 px, one cell, as today (F3 of the farm look): a round head about
   half the body, the feet on the frame's foot row. Villagers are drawn facing the viewer only (they
   never turn); the hero in three facings. Animals stay in their 24x20 frame, creatures in 16x16.
4. **The words.** One sentence of style is added to every description, kept in
   `art/pixellab/prompts.md` with every call's exact words, tool, settings, cost and result (so a
   later picture can be made to match):
   > tiny cosy medieval farming RPG sprite, top-down three-quarter view, chunky readable shape, dark
   > outline, warm earthy colours, light from the top left.

**The rule for every phase:** a picture that clashes with the anchor is made again, not kept. Cheap
calls are spent first; a dear tool (pro tilesets, pro characters, the title) only once the cheap one
has shown its limits.

## 5. Step 2: seven phases, a stop after each

Ordered so the style is set by the people first, the small things next (which then join the anchor),
and the large surfaces after, when the look is fixed. Between phases the game is a mix: new people on
the pack's ground until phase D, as the farm look was.

**At every stop:** all tests pass (`--continue`); every changed PNG fits `art/sheets.json` (size,
frames, order, pivot, flash row) and the atlas's places; `docs/ASSETS.md` names each changed PNG's
source (PixelLab, the tool, the date, the plan) and the probes or calls it came from; the sheets' own
palettes are written again; before-and-after capture shots from the same spots
(`tools/capture.gd`); a list of what fits badly; the generations spent against the estimate; the
work committed and not pushed; the session stops for the user's review. A phase that would spend more
than half again its estimate stops and asks (P13).

**How a picture is fitted** (the same in every phase): PixelLab's output is downloaded into
`art/pixellab/<phase>/` (Godot ignores `art/`), never into the game's folders. A one-off fitting script
for the phase (kept with the session's notes, not in the project, as the farm look's were) lays each
chosen picture into its sheet: trimmed or padded to the frame, stood on the pivot, every pixel fully
clear or fully solid (the test "no sprite has half-clear pixels"), brought onto the palette, mirrored
where a sheet faces left, and the flash row made from the shape. A wrong pixel is put right with
`pixelart_workbench` (free) or by hand in Aseprite, never left. The PNG is the source, as now.

### Phase A. The hero and the villagers (about 100 generations; up to 150)

- **The hero** (`player_sheet.png`, 75 frames). The anchor character is the hero; a new one is made
  only if the user says so (P2). His 25 poses in three facings (south, north, west), each frame's
  source:

  | Columns | Source | Cost |
  |---|---|---|
  | idle | the character's own rotation | 0 |
  | breathe | `breathing-idle` template, its second frame | 3 |
  | blink | idle with the eyes shut, by an edit | 0 |
  | walk 1 to 6 | a custom walk (v3 or `skeleton-v3`, the template moved too little); else the template's six with the legs set apart by an edit | 3 to 9 |
  | run 1 to 6 | `running-6-frames` template, or a custom run | 3 to 9 |
  | windup, slash, follow | a custom swing with empty hands (the blade is drawn in code), three of its frames | 3 |
  | hold | a custom pose, both hands up, facing the viewer in every row (as now) | 1 |
  | fallen | `falling-back-death`, its last frame, the same in every row | 1 |
  | hurt | `taking-punch`, its first frame | 3 |
  | raise, strike | a custom two-handed chop overhead and down, empty hands, two of its frames | 3 |
  | pour | a custom pose, arms held out low before him | 3 |
  | reach | `picking-up`, its lowest frame | 3 |

  About 30 generations, 60 with retries. Each frame stands in the 32x32 frame with his soles on row 23
  and his middle at column 16, as today; a lunge or a fall at most three rows lower (the test holds
  it). `Sword.HAND`, `PlayerController.HOLD_OFFSET` and his reflection are moved only if the new
  figure's hands or belt sit elsewhere: slicing, never reach or timing.
- **The villagers** (`villager.png`, 24 frames): one object call with each villager in several
  versions (eight descriptions, the probe's words, the rest of the 64 slots more of the same), the
  best of each picked with the user's eye (10, 20 with a second try). Breathing and blinking by
  script (the head a row lower; the eyes shut), as phase D of the farm look did. Each 16 px figure at
  the foot of its 16x32 frame.
- **Tests:** `tests/art/art_sheets_test.gd` (sizes, frames, feet, no half-clear pixels, eight
  villagers each their own), `tests/gameplay/player_animator_test.gd`, `tests/world/hero_test.gd`,
  `tests/world/characters_test.gd`, `tests/world/nature_test.gd` (the reflection), as they stand.
- **The palette** is made at the end of this phase from the probes and the approved people (section 4).

### Phase B. Monsters, animals and critters (about 70; up to 110)

- One object call at 16 px: the slime's three (rest, wide, hop), the bat's three (rest, wings up, wings
  down), the wisp's two and its flare, the hen's four (stand, peck, walk, blink by edit), two
  butterflies open and closed, the training dummy and the brambles (dummy at 16x24: drawn in the 16
  cell and stood on its foot, or a call at 24): 10, 20 with retries. A frame of a creature's movement
  that does not match its first is redrawn from it with `edit_image` or by hand.
- One call at 24 px: the goblin archer's five (front, front drawing, back, side, side drawing; side
  faces left), the sheep and the cow (stand, walk, graze; blink by edit) in their 24x20 frames: 10, 20.
- One call at 40 px (64 candidates, 15): the Iron Warden (stand, step, gaze, stunned) and the Crypt
  Shade (two drifts, bound), each 32x40; the frames after the first by `edit_image` from it, or by
  `animate_object` if the edit can't hold the shape (up to 40).
- `Enemy.WISP_COLOR` set to the new wisp's light blue.
- **Tests:** `tests/art/art_sheets_test.gd`, `tests/art/animal_icons_test.gd` (rewritten in phase C:
  it compares the icons with the pack's own frames), the enemy, boss, critter and animal scene tests
  as they stand. Hit areas are code and data: a creature is kept within a pixel or two of today's
  size, or it would look hittable where it is not.

### Phase C. Items, crops and the small things of the world (about 90; up to 140)

- **Items** (80 icons): two object calls of 64 descriptions (the plain tools, food, crops and their
  seeds, ores, bars, gems, the animals' icons, the kit...), 20; the misses again, 10 to 20. The copper
  and iron tools are the plain ones recoloured by the script (as now), so they stay one shape. The
  bomb's dim frame is the bomb darker. The axe's three keep the last places (`tests/art/axe_art_test.gd`
  rewritten here for the icons).
- **Crops** (13), **soil** (4), **forage** (12, the picked ones by edit), **rocks** (11), **breakables**
  (8), **crafted** (9), **placed** (25; the fence's joins and the gate's two sides cut from one fence
  by the script, as now; the saplings' three ages one call each), **crystal** (3), **torch** (3 at
  16x24): two to three calls, 30; retries 30.
- The approved items sheet joins the style pictures (section 4).
- `FarmPlot.RIM` matched to the new soil; `PixelGrade.INK` checked against the new outlines.
- **Tests:** `art_sheets_test.gd`, `farm_look_ui_and_soil_test.gd` (soil darker as it is worked),
  `animal_icons_test.gd` and `axe_art_test.gd` rewritten to hold the new icons in their places
  instead of the pack's.

### Phase D. The ground, the water, the edges and the trees (about 230; up to 330)

The phase that decides how the world looks. **It opens with one pro tileset (15) shown to the user
before the rest is made.**

- **The ground by height** (rows 0, 2, 8, 10 of the atlas: grass, path, solid grass, ledge, 8 columns
  each) and the stairs (row 1): pro tilesets at 16 px with the style pictures (P6): grass to path,
  grass to water, and the dungeon's ledge to its floor, each 15. The heights are one ground in eight
  tones by script (as now); the solid grass is the grass.
- **The edges** (`ground_edges.png`): cut from those tilesets' own corner tiles, as phase A of the farm
  look cut the pack's: grass over a path at eight heights, the water's bank; the cliff faces from a
  pro set with a raised bank (`transition_size` 0.25 or 0.5, 15 each, earth and stone).
- **The water's four frames** (row 11): its middle tile and three by edit; `WaterSurface` and its
  `BANK` matched.
- **The dungeon, the quarry, the marsh** (floors, walls, pits, stairway, cave earth, rock walls, the
  mine's mouth, the marsh's ground, boardwalks, reeds, lily pads): `create_tiles_pro` in style mode,
  16 tiles a call, about 6 calls, 60.
- **The ground details** (26): one object call at 16, 10; each checked by
  `tests/art/ground_details_sheet_test.gd` (small, quiet, the ground's own colours).
- **The trees** (`scenery.png`, 7 at 48x48: broadleaf, oak, pine, two cherries, two willows): one
  object call at 48 (16 candidates, 10), two with retries. Each tree's trunk foot at (24, 45).
- `GreyboxTiles.GROUND_COLORS` from the new grass.
- **Tests:** `ground_tiles_test.gd`, `ground_edges_sheet_test.gd`, `ground_details_sheet_test.gd`,
  `art_sheets_test.gd` (trees in their cells), the height-shading and water tests as they stand.

### Phase E. Buildings, interiors and the walls' relief (about 140; up to 200)

- **The houses** (rows 16 to 20: clay, thatch and board roofs with ridges, eaves and gables, the
  half-timbered upper floor, stone below, windows, doors, chimney, the chapel, the shop's sign) and
  **the farm's buildings** (rows 28 to 32: the site, the barn's wall and doors, the silo's quarters, the
  coop's shingles, the big barn's boards): `create_building_kit` with the palette (10 to 25 a kit),
  about five kits, and `create_tiles_pro` for the pieces a kit doesn't make. Each piece into its old
  place; the window's glass where `WindowGlow.GLASS` says (6 by 4 at (5, 5)), or that rectangle moved.
- **Interiors and props** (rows 3 to 7, 9, 13 to 15, 21 to 26 and 33: furniture, decorations, the
  market stall, the washing line, crates, kegs, the well, the smoke): object calls at 16, 64 at a
  time, about two, 20.
- **The relief** (`relief.png`: wall faces and tops in three materials, the pillar, the roof
  ridges): from the same kits' wall pieces, or `create_tiles_pro`, 20.
- **Tests:** the atlas's places as they stand (`GreyboxTiles`, `ReliefAtlas`), `art_sheets_test.gd`,
  the building and room tests, the window-glow test.

### Phase F. The tools in his hands (about 40; up to 70)

After the hero (A) and the items (C), so the tools are the icons' tools in his hands.

- The hoe, the pickaxe, the axe, the can and the sprinkler drawn as objects at 24 px in the angles his
  poses need (raised and struck, facing down, up and to the side; the can level and tipped): one or
  two calls, 20. The fitting script lays each at the hand of the matching hero frame in the 40x56
  frame, his feet at (20, 40), as the pack's layers were laid. Copper and iron by recolouring the
  plain ones (as now). If a drawn tool won't sit in his hands, the fallback is to animate the hero
  with it and cut the tool's pixels out (`animate_character` v3, 1 a direction).
- **Tests:** `art_sheets_test.gd`, `axe_art_test.gd` (the held frames last, in order), the held-tool
  and hero tests as they stand.

### Phase G. The title, the UI, and the pack taken out (about 70; up to 110)

- **The title** (640x360): `create_image_pro` with the style pictures, 25, a second try 25. The
  keep's window, the 14 stars and the seven cherry trees' feet are places in `TitlePicture`: the
  picture is asked for with them where they are, and where it puts them elsewhere the constants move
  (only where things are drawn: P12). `TitlePicture.SKY_TOP` matched.
- **The UI** (`ui_parts.png`): the box's frame in nine pieces and the clock's dial, `create_ui_asset`
  with the palette, 10 each, a retry each. `F8` of the farm look ("Dark wood, light text") holds. The
  colours in code of the hearts, the energy bar, the item bar's slots and `PanelFrame.GOLD` matched.
- **The pack taken out** (P7): when no test, tool or script reads `art/packs/ninja-adventure/`
  (phases C and F rewrite the two tests that do), the folder is removed from the working tree; it
  stays in git history. `art/README.md`, `docs/ASSETS.md`, `art/sheets.json`'s words and the master
  palette's comment no longer name the pack. `art/incoming/` (the user's PixelLab sheets of 2026-11-20
  and 2026-11-23) is kept, as it is the user's.
- **The check of the whole:** capture shots of every area by day and by night, and
  `tools/play_days.gd -- <dir> days=2 speed=4` (a window plays by itself for a few minutes: say so
  before) to see nothing in play changed.

## 6. Who builds each phase

Each phase is built by **a session of its own, with a fresh context** (the user's rule, as in the
Homestead and the farm look), given this plan and the decisions. It writes its results into a section
of this file ("Phase A as built", ...), with what fits badly and what it spent, appends to
`docs/progress/LOG.md`, commits, and stops. **CLAUDE.md is the coordinator's to edit**: a phase says in
its report what should change there. The PixelLab jobs of a phase run eight at a time at most (the
plan's limit), and `wait_for_jobs` (free) is used instead of polling.

## 7. The budget

| | Estimate | With retries |
|---|---|---|
| Style probes (spent, 2026-11-28) | 24 | 24 |
| Phase A, people | 50 | 100 (cap 150) |
| Phase A, the palette check | 10 | 10 |
| Phase B, monsters and animals | 45 | 70 (cap 110) |
| Phase C, items and small things | 60 | 90 (cap 140) |
| Phase D, ground, edges, trees | 160 | 230 (cap 330) |
| Phase E, buildings and interiors | 100 | 140 (cap 200) |
| Phase F, tools in his hands | 25 | 40 (cap 70) |
| Phase G, title and UI | 70 | 90 (cap 110) |
| **Total** | **about 545** | **about 800 (caps 1,150)** |

Of 2,000 this month, until 2026-12-28. Even with every phase at its cap there are about 850 to spare.
The month's allowance does not roll over; if the work runs past 2026-12-28 a new 2,000 begins (and a
small daily bonus is kept for when the month's run out). **Nothing here is ever paid in money** beyond
the plan the user has; a phase that wants more stops and asks.

## 8. Questions for you

1. **P1. People's size.** *Recommended: 16 px, one cell, as now* (the probes' people all fit and
   match; frames, feet and collisions unchanged). Or taller, about 24 px: the 24 px probe drew another
   person, every person would be redrawn, and the villagers' 16x32 frame is too narrow for one.
2. **P2. The hero's look.** *Recommended: the 16 px wanderer of the trial* (brown hood, dusty blue
   tunic, a pack with a green bedroll), the anchor of every probe. Or a new one now (2 a try).
3. **P3. The style anchor.** *Recommended: the wanderer's front and side, then the approved people,
   then the approved items,* passed as style pictures to every call that takes them (section 4).
4. **P4. The palette.** *Recommended: a new master palette of about 48 colours made from the approved
   probes and people,* passed to every call, over the pack's in `hearthvale.gpl`. Or keep the pack's
   53 (the probe shows it muddies the new art), or no palette at all (cheaper to work with, but the
   look drifts across 800 pictures).
5. **P5. Frame sizes and pivots.** *Recommended: none changes.* If a picture must be larger (a
   swing, a boss), only the slicing changes, as phase E of the farm look did for the hero: never feet,
   collisions, reach or timing.
6. **P6. The ground's tool.** *Recommended: the pro tilesets (15 each) with the style pictures,*
   after one is shown to you at the start of phase D. The standard one (1 each) joins but is flat
   and plain beside the sprites (the probe).
7. **P7. The pack's folder.** *Recommended: removed from the working tree at the end of phase G,
   kept in git history,* once nothing reads it. Or kept beside the game for good.
8. **P8. CLAUDE.md's rules that name the pack** ("Most of the art is the pack's", the list of gaps,
   the 53 colours, the pack's short people and its pickaxe layer). *Recommended: the coordinator
   changes the list of what is the pack's at each phase's end, and at the end of phase G replaces the
   section with one on PixelLab's art* (the anchor, the palette, `art/pixellab/prompts.md`).
9. **P9. Credit and terms.** PixelLab's Terms of Service, read on 2026-11-28 (pixellab.ai/termsofservice,
   "Last Updated: 2026-10-30", unchanged since the 2026-11-20 reading in `docs/ASSETS.md`): you own the
   copyright of what you make and may use it commercially "with no need for permission" (1.3, 3.3); no
   credit is asked for; you must follow the Open RAIL-M licence's use rules (4.1) and not use the
   pictures to train other models (1.2, 3.3); you are responsible for what you make not infringing
   anyone (3.3). *Recommended: `docs/ASSETS.md` gets a PixelLab section with the plan, the dates, the
   terms as read and each sheet's calls; the game's credits say "Art made with PixelLab" though it is
   not required.* One thing to know, not legal advice: in some countries (the United States, for one)
   art made by an AI may not be protected by copyright at all, so others could copy the pictures
   freely; the game's code and its own edits are unaffected.
10. **P10. What is drawn in code** stays drawn in code (as F9 of the farm look). *Recommended.*
11. **P11. Villagers** drawn facing the viewer only, with breathing and blinking by script, as now.
    *Recommended* (they never turn; a full 8-direction character for each costs more and is never
    seen).
12. **P12. The title picture** made new and the places in `TitlePicture` (window, stars, cherry
    feet) moved to it where it differs. *Recommended.* Or the old picture kept.
13. **P13. A cap per phase:** a phase that would spend more than half again its estimate stops and
    asks. *Recommended.*
14. **P14. Hand edits.** A picture PixelLab nearly gets right (a walk that doesn't move, an eye to
    shut, a stray pixel) is put right by an edit (`pixelart_workbench`, Aseprite, or the fitting
    script), and `docs/ASSETS.md` says so. *Recommended*: the probes show the walk at 16 px will need
    it.

## 9. The rules carried over

- **Art never changes timing, hits or collisions.** A picture is cut, moved, mirrored, recoloured and
  stood on its pivot; where that cannot work, only the slicing changes (`art/sheets.json`, the frame
  size in the script that draws it, and their tests), never a map, `data/`, a motor or a hit area.
- **A still world.** One frame of anything PixelLab gives moving (grass, smoke, leaves, a windmill):
  only the water moves. A lamp post's light is steady, a sapling never sways. Creatures, people,
  pickups and fires move as now.
- **Every sheet as it is:** size, frames in their order, rows, pivot and the white flash row under
  every sheet of `gameplay/art/`; an atlas tile never changes place, new tiles go at the end.
- **Every picture listed in `docs/ASSETS.md`** with where it came from: PixelLab, the tool and call,
  the plan (Pixel Apprentice), the date, the terms on that date, and any hand edit.
- **No other game's art.** Descriptions name what a thing is, never another game, its characters or
  its look; no picture of another game is ever given as a style picture. The pack's art is not used
  as a style picture either: the new look is the probes'.
- **A phase is built by a session of its own**, stops for review, commits, never pushes unless asked.
- **Never touch the player's own save**; scenarios use their own slots, as now.

## 10. Sources (read 2026-11-28)

- PixelLab tools and prices: `search_help(tool=...)` for `create_character`, `animate_character`,
  `create_image_pixen`, `create_tiles_pro`, `create_topdown_tileset`, `create_1_direction_object`, and
  a question on the rest (free).
- PixelLab's account: `get_balance` (2,000 generations, Pixel Apprentice, until 2026-12-28) before
  the probes; 24 spent on them.
- PixelLab's Terms of Service: https://www.pixellab.ai/termsofservice, "Last Updated: 2026-10-30".

## Phase A as built (2026-11-28): the hero and the villagers

Built in a session of its own, from this plan as approved (P1 to P14). **Two PNGs changed:**
`gameplay/player/player_sheet.png` (75 frames, no flash row) and `gameplay/art/villager.png` (24
frames with the flash row made from their shape), with their own palettes, and the master palette
`art/palettes/hearthvale.gpl` written anew. Every call is in `art/pixellab/prompts.md` (A1 to A15),
the raw output under `art/pixellab/phase-a/`, the style pictures in `art/pixellab/style/` (the
anchor's eight rotations and the two approved probe sheets). The fitting script is kept with the
session's notes (`pixellab-phase-a/fit_phase_a.py`, with `palette.py`), not in the project.

**Generations: 50** of the estimate's 100 with retries (cap 150): 30 on the hero's animations, 20
on the villagers (one call without a palette, one with). The balance is 1,926 of 2,000.

**The hero** is the anchor (P2), 16 px, in the 32x32 frame with his soles on row 23 and his middle
on column 16, as before; nothing in play changed. Each clip was laid over his idle by its shape (one
shift for the whole clip), then stood on his soles: exactly for idle, walk and run, a lunge or a fall
up to three rows lower. Where each column came from is the table at the end of `prompts.md`:

- **idle** the character's rotations; **blink** and **breathe** by script (the eyes shut to the
  face's darker tone; the head a row lower), as the farm look did. PixelLab's `breathing-idle`
  drifts in colour at 16 px (the north one turns the tunic red), so it is not used.
- **walk**: facing down and to the side a v3 walk asked for "big clear steps" (its legs move, where
  the probe's template hardly did); facing up the skeleton-v3 walk with the stride at 1.5 (the v3 one
  only moved the arms).
- **run** the `running-6-frames` template; **hurt** `taking-punch`; **fallen** `falling-back-death`'s
  last frame and **hold** a v3 pose, both seen from the front in every row, as before; **swing** a
  v3 slash with an empty hand; **raise, strike** a v3 two-handed chop; **pour** a v3 pose; **reach**
  the `picking-up` template's crouch.
- **Hand edits (P14), by the script:** the pale blade PixelLab drew in the swing frames taken out
  (each pale pixel the idle's own where his body is, else clear, and the outline left round it
  cleared): the game draws the blade itself. The green bedroll that shows in the hurt frame facing
  down and a red patch in a side run frame turned to the pack's browns.
- **In code:** `Sword.HAND` (0, -4), was (0, -6): the wanderer's hands and belt are four rows above
  his soles. Only where the blade is drawn from; its reach (`CombatRules.SWORD_REACH`) and timing are
  as they were. `PlayerController.HOLD_OFFSET` (-8, -31) is unchanged: the hold pose's hands top out
  on row 9, as the pack's did. His reflection is laid from his soles, unchanged.

**The villagers** (P11): one `create_1_direction_object` call of 64 at 16 px, eight versions of each
of the eight, the wanderer's front and side as style. The best of each: Bram 1, Tilda 9, Wenna 16,
Pip 24, Rolf 33, Oda 42, Edda 49 (with her crook), Henrik 57 (`art/pixellab/phase-a/villagers-nopal/`
has all 64). Each stands at the foot of its 16x32 frame; blinking by script, and breathing by script
as a breath in (the head a row higher, the row under it doubled): PixelLab's people are 14 rows
tall, a row or two shorter than the pack's, and a head lowered for the breath sank to row 19, below
the middle rows `tests/world/characters_test.gd` holds a short person's head to (16 to 18). **Tilda
was drawn with no eyes:** two are put in by hand, so she can blink. Pip's eyes are named for the
script, which found only one.

**The palette (P4, section 4).** The villager call was made twice, without a palette and with a
provisional one of 48 colours brought down from the probes (10 generations each). **Without is
better** and kept: with the palette the figures are noisier (Bram's robe dithered like camouflage),
more of them turn from the viewer, and Wenna loses her lavender. So later calls go without a
palette and the fitting script brings what is picked onto the master palette. **The master palette**
is 48 colours brought down by the script (weighted k-means in a perceptual space, each colour one
actually drawn, the darkest kept) from the two probe sheets, the anchor, and phase A's fitted hero
and villagers weighted 25 times, so their colours hold (Wenna's lavender did not, at first, with the
people weighted as the probes). The pack's 53 are kept as `art/palettes/ninja_adventure.gpl`, which
`tests/art/axe_art_test.gd` now reads (the axes are still the pack's) until phase F rewrites that
test with the axes.

**Gaps.**

1. **Hold** spreads his arms up and out from the shoulders rather than straight up: two v3 tries
   (A4, A8) both came out so. What he holds still rests on his hands.
2. **The villagers are 14 rows tall,** a row or two shorter than the pack's people and the same as the
   hero; their heads start on rows 17 and 18 of the frame, not 16.
3. **Blink facing up** changes nothing (seen from behind), as with the pack's hero.
4. **Reach** is a crouch from the template; the frame where he lies on the ground (the template's
   middle) is not used.
5. The template clips (run, hurt, reach) wobble a pixel or two in colour between frames.

**What fits badly, said plainly.**

- **The world is still the pack's.** The new people are softer and browner than the pack's ground,
  trees and houses, with near-black outlines where the pack's are its dark teal-black; it looks a
  mix until phases D and E, as the plan said.
- **The swing is small.** Empty-handed at 16 px the arm moves a pixel or two; the blade drawn in
  code carries the stroke, as it did on the pack's hero.
- **The walk is gentle**, two or three pixels of leg; the game's own bob adds to it.
- **The villagers are busier than the hero:** PixelLab's object tool draws more colours and small
  noise than its character tool, Wenna and Pip most. The hero is the cleaner of the two.
- **The tools in his hands are still the pack's** (`held_tools.png`, phase F), laid for the pack's
  hero, whose head was bigger and higher: raised, the pickaxe, hoe and axe float a few pixels above
  the wanderer's head, and struck they reach from where the pack's hands were. Phase F redraws them
  for him (the capture films `hoe_down`, `can_pour_side`, `pick_rock` show it).
- **Oda and Edda both wear a straw hat**, as the words asked; Oda in green, Edda in grey with a crook.

**Verified:** the whole suite, 1,339 cases, exit 0 (headless, `--continue`). Seen in 16 capture
shots and three films before and after, from the same spots (the village, Bram, Tilda, Wenna, Pip,
Edda, Oda and Henrik talking or standing, the swing, the hold, the walk, the fall, the hurt); kept
with the session's notes (`pixellab-phase-a/compare/`). Not played by hand.

**Tests:** the whole suite with `--continue` (see `LOG.md`). Changed: `tests/art/axe_art_test.gd`
reads `ninja_adventure.gpl` (above). No other test changed: the sheets keep their sizes, frames,
pivots, the flash row, and every test of the hero and the villagers passes as it stands.

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", `villager` and
`player_sheet` are no longer the pack's but PixelLab's (phase A); the master palette is no longer
"the art pack's own 53 colours" but PixelLab's 48 (`ninja_adventure.gpl` keeps the pack's for the
axes' test); "the hero is the art pack's short character (farm look, phase E)" becomes PixelLab's
16 px wanderer in the same frame and feet; `Sword.HAND` is (0, -4); "Villagers are the pack's short
people" becomes PixelLab's; and the plan's status (phase A built, waiting for review).

**For the review:** whether the hero's poses and the eight villagers suit (any villager can be
another of the 64: a number in the script; any pose another frame of its clip), and whether to go
on to phase B.

## Phase B as built (2026-11-28): monsters, animals and critters

Built in a session of its own, from this plan as approved and phase A's findings. **Ten PNGs
changed,** each with its flash row made from the new frames' shape and its own palette written
again: `slime`, `bat`, `wisp`, `goblin`, `warden`, `shade`, `animals`, `critters`, `dummy` and
`brambles.png`. Every sheet keeps its size, its frames in their order and its pivot; no map, data,
hit area, timing or collision changed. Every call is in `art/pixellab/prompts.md` (B1 to B18), the
raw output under `art/pixellab/phase-b/` (the candidates, each picked creature with its clips, the
goblin character, the style pads). The fitting script is kept with the session's notes
(`pixellab-phase-b/fit_phase_b.py`, reusing phase A's `palette.py`), not in the project.

**Generations: 51** of the estimate's 70 with retries (cap 110): three object calls (10 at 16 px,
10 at 24 px, 15 at 40 px), thirteen `animate_object` clips at 1 each, the goblin made a character
(1) and its bow drawn (2). The balance is 1,875 of 2,000.

**How.** Three `create_1_direction_object` calls of 64, without a palette (phase A's finding), the
wanderer and phase A's villagers as style pictures: at 16 px the slime, bat, wisp, hen, two
butterflies, brambles, goblin and dummy; at 24 px (the people laid at the foot of a clear 24x24
canvas, so the call is 24 px and shows their scale) the sheep, the cow, the dummy and the goblin
again; at 40 px the Warden and the Shade. The best of each was picked, and its other frames are
`animate_object` v3 clips of that same object, so each creature stays one shape. The goblin's back
and side come from making B2's goblin a 4-direction character (`create_character` v3 with it as the
front, 1 generation), its two drawing frames from `animate_character` v3 on it. Asked to face left,
the hen and the animals faced right: the script mirrors them.

| Sheet | Now | Before | What |
|---|---|---|---|
| slime | 14x13 at rest | 14x13 | a round green slime with a glossy highlight |
| bat | 12x10 resting and wings up, 16x10 wings down | 16x15 | a dark violet bat |
| wisp | 9x14 | 12x14 | a pale blue flame with a curling tip and two dark eyes |
| goblin | 15x14 front; 15 to 20 tall with the bow's tips | 16x16 | a green goblin with big ears, a red tunic and a short bow |
| warden | 28x36; stunned 30x30 | 28x38 | a hulking suit of dark iron, a great helm with a T visor |
| shade | 31x28 drifting, 26x27 bound, its foot on row 38 | 32x38, 25x34 | a violet hooded wraith with short arms and pale eyes |
| animals | sheep 18x16, cow 18x15 | 23x15, 24x16 | a cream sheep with a dark face; a brown-and-white cow |
| critters | hen 13x14; butterflies 6x6 open, 4x7 closed | 16x16; 10x5, 5x4 | a cream hen with a red comb; an orange and a blue butterfly |
| dummy | 14x19 | 16x20 | a straw dummy on a post |
| brambles | 14x13 | 14x13 | a thorny green clump with red berries |

Each smaller picture still covers its hit area (the Warden's and the Shade's circle of 13 at
(0, -16) lies inside them), so nothing looks hittable where it is not.

**Hand edits (P14), by the script:** the slime's wide and hop (body rows and columns taken out or
doubled: PixelLab's hop clip hardly moved), the wisp's flare (its colours lifted toward white), the
Warden's gaze (its two visor slits lit gold), the blinks of the hen, the sheep and the cow (each eye
painted the face's own colour), the butterflies' closed frames (the wings folded to the body's four
middle columns), and the brambles lightened (PixelLab drew them half in black, and in the game they
read as holes in the grass: each black pixel inside the clump a dark leaf green, every green a step
lighter).

**In code:** `Enemy.WISP_COLOR` is the new wisp's pale core, `d1f6f8` (was `b8dce5`; its mid blue
`abc9d5` was tried first and its glow came out greyer and dimmer than before). Nothing else:
`Boss.EYE_AT` (0, -31.5) still lies on the new visor's slits (row 7 of the frame), so the gaze's glow
is where it was.

**The palette (P4).** The creatures' violets, pale blues, greens and creams lie far from phase A's
48 (on them the slime turned olive, the wisp grey, the sheep's wool and the hen beige): the script
adds 24 colours they draw, brought down by the same k-means (each colour weighed by how often it is
drawn) from those lying more than about 8 units from the 48, after phase A's 48, which stay as they
were. `hearthvale.gpl` is 72 colours; a comment line says where phase B's begin.

**Gaps.**

1. **PixelLab's hop is no hop:** the slime's wide and hop are its rest squashed and stretched by
   script.
2. **The butterflies' closed wings** are a fold by script, not drawn.
3. **Oda's list still shows the old icons** of the hen, the sheep and the cow (`items.png` is phase
   C's).

**What fits badly, said plainly.**

- **The world is still the pack's,** brighter and flatter than the new creatures, as after phase A:
  the slime is a softer green that sits close to the grass's, where the pack's was a yellow-green
  with a red eye; the Warden is dark iron on the keep's dark floor, where the old one was pale.
- **The animals are 5 or 6 pixels narrower** than the old sheep and cow (18 wide in their 24x20
  frame, the same height), chunkier and closer to the hero's scale. They fill no cell, so nothing in
  play changes.
- **The goblin's drawing frames are busy** at 16 px: the bow and the string cross its face facing
  down, and its bow's tips stand above its head facing up and to the side.
- **A Bogwisp with no body is fainter** than the old one: the new flame has a blue rim, not a white
  one, and fades into its own glow until a light reaches it.
- **The bat is smaller** (10 tall where the pack's was 15) and dark violet, harder to see by night.
- **The hen is a buff, brown-shaded hen,** not white; the Shade is shorter (28 tall, its hit area
  inside it) and hooded rather than an egg with eyes.

**Verified:** the whole suite, 1,339 cases, exit 0 (headless, `--continue`), before and after the
last change. Seen in 18 capture shots before and after, from the same spots (shots 4, 11 to 14, 37
to 39, 53, 57, 79, 80, 142, 193 to 197: the slimes, the goblin, the bats, the Warden awake, gazing
and beaten, the hens, the dummy and the brambles, the butterflies, the Shade haunting and bound,
the Bogwisps by night, the herd in its pastures and rooms), kept with the session's notes
(`pixellab-phase-b/compare/`, and `sheets_before_after.png` for the ten sheets side by side). Not
played by hand.

**Tests:** none changed. The sheets keep their sizes, frames, pivots and flash rows, and the art,
enemy, boss, critter and animal tests pass as they stand; `tests/world/bogwisp_test.gd` reads
`Enemy.WISP_COLOR` itself.

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", `slime`, `bat`, `wisp`,
`goblin`, the hens of `critters` and the cow of `animals` are no longer the pack's but PixelLab's
(phase B); "Still today's (gaps)" loses the sheep, the butterflies, the Iron Warden and the Crypt
Shade (the sheep's icon in Oda's list stays until phase C); the master palette is 72 colours (phase
A's 48 and phase B's 24); "Colours in code that match the art" names a Bogwisp's light, now
`d1f6f8`; and the plan's status (phase B built, waiting for review).

**For the review:** whether the creatures suit (any can be another of its call's 64 candidates: a
number in the script, and a new clip costs 1); the slime's softer green; the animals' narrower size;
and whether to go on to phase C, the items, crops and the small things of the world.

## Phase C as built (2026-11-28): items, crops and the small things of the world

Built in a session of its own, from this plan as approved and phases A's and B's findings. **Ten
PNGs changed,** each with its flash row made from the new frames' shape and its own palette written
again: `items` (80 icons), `crops` (13), `soil` (4), `forage` (12), `rocks` (11), `breakables` (8),
`crafted` (9), `placed` (25), `crystal` (3) and `torch` (3 at 16x24). Every sheet keeps its size, its
frames in their order and its pivot; the axe's three icons are still the last three, and the hen,
sheep and cow still follow the custard. No map, data, hit area, timing or collision changed. Every
call is in `art/pixellab/prompts.md` (C1 to C3, with each slot's words and what each frame came
from), the raw output under `art/pixellab/phase-c/` (`C1/`, `C2/`, `C3/`, 64 candidates each). The
fitting script is kept with the session's notes (`pixellab-phase-c/fit_phase_c.py`, reusing phase
A's `palette.py`; `words.py` holds the 192 descriptions), not in the project.

**Generations: 30** of the estimate's 90 with retries (cap 140): three object calls at 16 px, 10
each, and nothing made again. The balance is 1,845 of 2,000.

**How.** Three `create_1_direction_object` calls of 64, without a palette (phase A's finding), with
eight style pictures: the wanderer's front and side, three of phase A's villagers (Bram, Tilda, Oda)
and three of phase B's creatures (the slime, the hen, the brambles), all as drawn, 16x16. C1 held
64 icons; C2 the last seven icons, the crops, soil, forage, rocks, breakables and furnishings, and
six second tries; C3 the placeables, the crystal switches, the torch, and 37 second tries of what
seemed hard (the sprinkler, the kit, the hand, the soil, the ladder, the lift, the fence, the gate,
the rug, the animals, the tools, the lanterns). Nearly everything was right at the first try; the
second tries gave the heart piece, the pickaxe, the sprinkler, the lamp, the blanket, the lit lamp
post and the torch's flames. Each frame is used as drawn, in PixelLab's own place in the 16x16 cell,
but for the edits below.

| Sheet | Now | Before |
|---|---|---|
| items | 71 icons drawn, nine by script (the dim bomb; copper and iron pickaxe, hoe, can and axe) | the pack's, four `make_sprites.gd`'s, the sheep cut from the old sheep |
| crops | a seed mound, sprout, withered seedling; each crop growing and ripe on a small mound | the pack's plants standing in |
| soil | sandy bare soil (plain and with pebbles), tilled in furrows, watered almost black | the pack's dirt, darkened |
| forage | berry bush, mushrooms, fallen blossoms, cattails, marsh shrub, bog mushrooms, and each picked | the pack's flowers, leaves and pebbles |
| rocks | grey cave rock and five ore rocks of one family, the ladder in its hole, the lift's gate, the field rock, boulder, great mossy boulder | the pack's rock with coloured spots |
| breakables | tall grass, stubble, a clay pot, a branch, a stump, weeds, a bush, a log | the pack's |
| crafted | workbench, stone furnace cold and lit, chest, candle lamp, striped rug, sprinkler, wool blanket | the pack's desk, oven, chest, oil lamp, mattress and quilt |
| placed | dirt, cobble and plank paths, wooden and stone floors, a rail fence and gate, hedge, bench, lamp post, three flower beds in boxes, two saplings at three ages, the hand | the pack's, the hand `make_sprites.gd`'s |
| crystal | a red, a blue and a white crystal on a stone pedestal | `make_sprites.gd`'s gems on a slab |
| torch | a stone brazier, cold and with two flames | the pack's stone lamp |

**Hand edits (P14), by the script:** the soil, the paths and the floors made whole (PixelLab drew
each with a clear rim: its opaque middle repeated to fill the cell; the wood path's bluish edge
column replaced); the bomb's dim frame darker; the copper and iron tools the plain ones with their
grey iron in copper's and a blue steel's colours (so each tool's three tiers keep one shape); the
furnace lit the cold one with its mouth filled from the lit one's fire (one shape); the lamp post
unlit the lit one with its yellow panes dark glass (one shape); the rug made two cells wide by
repeating its middle columns; the fence's post, rails and north and south pieces cut from one drawn
section, and the gate in a north-south run from the same wood, as the pack's were cut; the grass,
stubble, weeds, bush, berry bush and marsh shrub lightened (PixelLab drew them nearly black, as it
did the brambles) and the berries brightened; picked, the berries turned to the leaves beside them,
the cattails' heads taken off, the blossoms left as two petals, and both mushroom spots a drawn patch
of moss with cut stalks; the brazier stood on the frame's foot and each flame stood in its bowl.

**In code:** `FarmPlot.RIM` is `593e2c`, the new furrow brown (was `695953`, the pack's watered
soil). `Rock.chip_colours()` keeps a rock's ore colour among its four chip colours (the most
saturated colour drawn at least four times: `ORE_PIXELS`, `ORE_SATURATION`): PixelLab's ore rocks
are mostly grey, and copper's orange had fallen to fifth, so its chips no longer flecked orange
(`tests/gameplay/stroke_bursts_test.gd`). For show only. **`PixelGrade.INK` is kept** (`3b2936`):
the new outlines are dark warm browns and greys (`2c1917`, `242123`, `372517` are the commonest edge
colours), near it and a little darker; what it outlines in code (dungeon chests, doors, signposts,
plates, push blocks) stands on the pack's tiles until phase E, which should look at it again.
`Furnishing.LAMP_AT` (8, 3), `FIRE_AT` (8, 9), `Torch.FLAME_AT` (8, 2) and the lamp post's light
(`"at": [8, 3]` in its data) still lie on or within a few pixels of the new flames and lanterns, so
none moved (the lamp post's lantern is about three rows lower: its glow's middle sits at the
lantern's top).

**The palette (P4).** The items' reds, pinks and yellows, the pale blues of water and ice, and more
of the soil's, the wood's and the plants' browns and greens lie far from the 72: the script adds 32
colours they draw (the same k-means, each weighed by how often it is drawn, from those more than
about 8 units from the 72), after a `# phase C:` line. `hearthvale.gpl` is 104 colours; the first 72
are as they were. **The items sheet joins the style pictures** (P3, section 4) as
`art/pixellab/style/items.png` (a row of 80) and `items_grid.png` (ten to a row), for the phases
after this one once it is approved.

**Gaps.**

1. **A picked spot is an edit, not a drawing,** but for the mushrooms: both mushroom spots picked
   show the same drawn moss patch, as the pack's two showed one pebble.
2. **The fence's joins are cut by script:** a north-south run is a plain beam of the post's wood,
   thinner and plainer than the drawn rails east and west; the gate in such a run is the same beam.
3. **The rug is one drawing stretched,** its stripes repeated across the two cells.
4. **The saplings' three ages are three drawings** (as section 5 asks), not one tree growing: the
   oak's leaves and the cherry's stem differ a little from age to age.
5. **The held tools are still the pack's** (phase F): the icons' hoe, pickaxe, can and axe are not
   the ones in his hands.

**What fits badly, said plainly.**

- **The world is still the pack's** (phases D and E): the new things are browner and darker than
  the pack's bright ground, and their near-black outlines stand out on it.
- **The overgrowth is darker:** weeds, bushes and logs on the homestead read as dark clumps on the
  bright grass, where the pack's were light green and orange; the field looks more overgrown.
- **The quarry's rocks are dark grey on its dark floor,** and the ore shows as a few specks: copper
  and iron read less than the pack's coloured spots did; coal and crystal read well.
- **The bare soil is sandy and light,** lighter than the pack's dirt; tilled and watered are a clear
  step darker each (the test holds it).
- **The crops stand on little mounds of their own,** drawn over the soil.
- **The lamp post is thinner,** its lantern smaller, and by night its light is where it was.
- **The berry bush and the marsh shrub stay dark** after lightening, the berries small.
- **The icons are busier** than the pack's flat ones, and some food (the soup, the shepherd's pie)
  reads less at once.

**Verified:** the whole suite, 1,344 cases, exit 0 (headless, `--continue`), after the last change
(see `LOG.md`). Seen in 32 capture shots before and after from the same spots (16, 24, 34, 72, 80,
102 to 104, 111, 114, 116, 119 to 121, 141, 145, 146, 149 to 151, 153, 155, 163, 164, 170, 172,
173, 176, 188, 192, 210, 212: the item bar, the Tab menu's Pack, Tilda's lists, Oda's list, the
workbench, the crops on the plot, the soil, the forage, the quarry, the overgrowth, the fenced
yard by day and night, the saplings, the farmhouse and the shed furnished, the crystal switches,
the torches), and shot 202 (the blanket) after; kept with the session's notes
(`pixellab-phase-c/compare/`, and `sheets_before_after.png` for the ten sheets side by side). Not
played by hand.

**Tests:** rewritten, `tests/art/animal_icons_test.gd` (the three icons follow the custard, are drawn
in the master palette, whole with their flash, and read as their animals: the sheep mostly light
wool, the cow white and brown, the hen a light buff) and `tests/art/axe_art_test.gd` (the icons in
the master palette, the copper and iron icons the plain one's shape with only its grey iron changed;
the held frames still the pack's, checked as before against `ninja_adventure.gpl`). Added to
`tests/art/art_sheets_test.gd`: the ten sheets drawn in the master palette, every frame with a
picture, and the soil, paths and floors whole. `farm_look_ui_and_soil_test.gd` passes as it stands
(the soil darker as it is worked).

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", `crops`, `soil`, `items`,
`placed`, `crafted`, `rocks`, `breakables`, `forage` and `torch` are no longer the pack's but
PixelLab's (phase C), with `crystal`; "Still today's (gaps)" loses the sheep's icon in Oda's list,
the four icons (the shuttle, the cattail root, the wisp ember, the sprinkler), the sprinkler and the
hand on the ground; the master palette is 104 colours (A's 48, B's 24, C's 32); "Colours in code
that match the art" names the plot's rim, now `593e2c`; the axe's icons are PixelLab's (the
paragraph on the axe's pictures still says "three icons at the end of `items.png`", but they are no
longer the pack's), and `axe_art_test.gd` reads `ninja_adventure.gpl` for the held frames only;
`Rock.chip_colours()` keeps a rock's ore colour; and the plan's status (phase C built, waiting for
review).

**For the review:** whether the icons and the small things suit (any can be another of its call's
candidates: a number in the script, no generation); the darker overgrowth and quarry rocks (a
lightening by script, as the brambles had, costs nothing); the sandy bare soil; and whether to go on
to phase D, the ground, the water, the edges and the trees, which opens with one pro tileset shown
to you first.

## Phase D as built (2026-11-28): the ground, the water, the edges and the trees

Built in a session of its own, from this plan as approved and phases A to C's findings, in two
stops. **At the first stop** one pro tileset (D1, grass to path, 15 generations) was laid into a mock
scene with phases A to C's people, creatures and props, beside today's ground. The user chose its
grass with the tufts' two dark marks taken to the mid green: **"Yes, quiet grass"** (the grass as
drawn showed its tufts in a grid every 16 pixels; a flat colour, as the pack's was, looked odd
beside the textured edges). **At the second stop** the rest was made and fitted.

**Four PNGs changed,** each in its old size and places, with its own palette written again:
`world/tiles/greybox_tiles.png` (the ground's own places only: the rest of the atlas is phase E's),
`ground_edges.png`, `ground_details.png` and `scenery.png`. No map was re-baked, and no map, data,
hit area, timing or collision changed. Every call is in `art/pixellab/prompts.md` (D1 to D6, with
each slot's words and the table of what each place came from), the raw output under
`art/pixellab/phase-d/` (`D1/` and `D2/` the tilesets' sheets and metadata, `D3/` and `D4/` the
tiles, `D5/` and `D6/` the candidates, `style_tiles/` the style pictures). The fitting script is
kept with the session's notes (`pixellab-phase-d/fit_phase_d.py`, reusing phase A's `palette.py`),
not in the project.

**Generations: 70** of the estimate's 230 with retries (cap 330): two pro tilesets (15 each), two
`create_tiles_pro` calls in style mode and two object calls (10 each); nothing made again. The
balance is 1,775 of 2,000.

**How.**

- **The style picture** of the pro tilesets is phases A to C's art as drawn, standing on a plain
  field of the palette's green with a path of plain earth (`phase-d/style_d.png`, made by script);
  no pack art. D2 (grass to water) takes D1's grass as its upper terrain (`upper_base_tile_id`), so
  the two sets share the same grass, pixel for pixel.
- **The ground by height:** the meadow is D1's whole grass tile, quieted; heights 1 to 7 are the
  same tile with every colour brought by one ratio a height (a little lighter on each rise, then
  olive, sand and pale stone above, where no map goes), as the pack's were toned. The path is D1's,
  the stairs and the ledge D3's, the same at every height, as before.
- **The edges** (`ground_edges.png`, laid out by `EdgeAtlas` as before): each piece made from the
  tilesets' corner tiles by quarters, each quarter from the Wang tile of its own two sides moved
  out toward them (by how far that tile's grass reaches), so the grass laps about five pixels over a
  path, as the pack's did; the bank's earth begins on the water's edge and is never deeper than
  five pixels. The cliff faces are D4's earth bank and D3's cut stone face, their lowest twelve rows.
- **The water** is D2's, `5984a6` with a few soft ripples; its three later frames move the ripples
  along four pixels a frame (only the water moves).
- **The dungeon, the quarry and the marsh:** two `create_tiles_pro` calls of 16 in style mode, D1's
  tiles and phase C's stone path and floor as style; each tile made whole and put in its place.
- **The ground details:** one object call of 64 at 16 px; each detail's outline (or the square of
  ground it was drawn on) taken off, shrunk to 44 pixels at most in the cell's middle, and brought
  onto its own ground's colours.
- **The trees:** one object call of 16 at 48 px (the style pictures padded to 48x48, the wanderer
  and Bram at their foot for scale); each stood with its trunk's foot on (24, 45). The closed canopy
  of thick woods is a square of the oak's crown.

| Place | Now | Before |
|---|---|---|
| grass (rows 0 and 8) | a soft olive green `86a151` with a fine grain, lighter on each rise (`98af58`, `aabc64`), then olive, sand and pale stone | the pack's flat bright green `74a334`, yellow-green, then peach |
| path (row 2) | packed earth `b18960` with pebbles | the pack's orange dirt |
| stairs (row 1) | grey stone steps | the pack's steps |
| ledge (row 10) | pale grey flagstones | the pack's cobbles, a step lighter |
| dungeon (row 4, 5) | dark grey flagstones, a stairway down, a pit of darkness, the pit's far wall, a stone wall top, a square pillar | the pack's brown cobbles |
| water (row 11) | slate blue with soft ripples | the pack's flat cyan |
| marsh (row 23) | dull moss green with damp spots, plank boardwalks, reeds and cattails | the pack's flat dark green, orange boards, reed blocks |
| quarry (row 25) | brown earth with grit, grey rock walls and faces, a grey outcrop, a timbered mine mouth, a ladder on rock | the pack's peach earth and walls |
| edges | the grass's own fringe; a bank of earth `76472d` and foam `dbd8cd`; earth and stone faces | the pack's |
| details | small clover, daisies, buttercups, blades, pebbles, ruts, cracks, moss, grit, sprigs | the pack's marks, petals and gravel |
| trees | a round broadleaf, a great oak, a fir, two blossoming cherries, two willows | the pack's |

**Hand edits (P14), by the script:** the grass quieted (the user's choice); the heights toned; the
edges cut by quarters from the Wang tiles, the corner pieces half as far, the grass made to reach
the very corner of its corner piece; the bank brought to two colours, a south bank (one row of
earth in D2) given a broken line of foam; the water's brightest ripples taken to its soft one (the
glints are drawn in code) and its frames moved along; **the pit made plain darkness** (PixelLab's
own pit, D3's 7, is one round hole with a rim, and a crypt's trench of them read as a chain of
holes); the canopy a square of the oak's crown with its clear corners filled; the details shrunk
and brought onto their ground's colours (the dust a dark floor's own grey, the moss the marsh's dark
green, the quarry's marks its earth's browns: at first they were pale specks and bright green on
the dungeon floor and near-black scribbles on the quarry's earth); the lily pad's outline taken
off; every tile made whole; the trees stood on their foot.

**In code:** `GreyboxTiles.GROUND_COLORS` is the new grass at each height (`86a151`, `98af58`,
`aabc64`, `b4b46c`, `baaa7c`, `c8b48e`, `d6c2a2`, `e2d2b6`; was `74a334` ... `ffcba9`), so the
details on a rise are tinted to match (`GroundDetail.tint_of()`); `STAIRS_COLOR` is `7e756c` and
`PATH_COLOR` `b18960` (neither is read by anything). `WaterSurface`'s glint is the water's ripple
`abc9d5`, its foam the bank's `dbd8cd`, its swell a deeper blue (`456f99` at 0.35); `BANK` stays 4
(the north bank's picture is four rows of earth and one of foam). `HeightShading`'s shadows, lip
and edges are as they were.

**The palette (P4).** The ground's greens, the water's blues, the stone's greys and the blossoms'
pinks lie far from the 104: the script adds 32 colours they draw (the same k-means), after a
`# phase D:` line. `hearthvale.gpl` is 136; the first 104 are as they were. Every new picture is in
it but the grass at heights 1 to 7, which is the meadow's tile in another tone.

**Gaps.**

1. **The rest of the atlas is the pack's** (phase E): houses, walls, furniture, props, the
   decorations of row 6 (but the lily pad), the marsh's and quarry's props (rows 24 and 26), the
   ruined hut, the well, the tree tiles of row 22 that only mark where trees grow, and the props'
   trees and rocks of rows 3 and 9.
2. **The edges are cut, not drawn:** every straight edge of one side is the same piece, and where
   two sides meet the corner is two straight pieces joined (a little square). A path one cell wide
   between grass on both sides keeps about four pixels of earth.
3. **The bank's corner pieces are small** (a curve of three or four pixels), and a south bank is a
   single row of earth with a broken line of foam.
4. **The canopy is cut from a tree:** it repeats every 16 pixels.
5. **Two ground details came back empty** (D5's slots 42 and 47): the sand is slot 13, the dust 18.

**What fits badly, said plainly.**

- **The ground is darker and greener-grey** than the pack's bright lime and orange: the world reads
  calmer and one look with phases A to C's art, but less sunny. The water is a slate blue, no longer
  cyan.
- **The quarry is grey now,** its walls rough grey rock over brown earth where the pack's were warm
  peach: the floors are darker, and the dark rocks of phase C read on the earth but not on the walls.
- **The dungeon floor is a plain grid of grey flagstones,** cooler than the pack's brown cobbles;
  the keep's and the cistern's walls and pillars (phase E's) are still the pack's warm brown on it.
- **The rises are a gentle step lighter** than the meadow, where the pack's were a strong
  yellow-green; a rise reads by its cliff's shadow and its lighter green.
- **The details are small and quiet;** some (the shaded drift, the marsh's moss) are dark patches.
- **The houses, fences and props on the new ground are still the pack's** (phase E), brighter and
  more orange than it.

**Verified:** the whole suite, 1,345 cases, exit 0 (headless, `--continue`), after the last change
(see `LOG.md`). Seen in 33 capture shots before and after from the same spots (1, 2, 4, 5, 12, 13,
19, 22, 24, 28, 30, 41, 42, 44, 46, 57, 60, 67, 68, 92, 94, 141 to 146, 149, 159, 162, 164, 165,
167: the village by day and at night, the north rise, the east meadow, the field and pond, the
South Field and its plateau, the ruin's stairway, the cistern, the keep, the North Fields' bridge,
river and plateau, the Old Wood, the crypt's narthex and trench, the fields at night, Willowmere by
day and night, the quarry's mouth, hall and floors 1, 5 and 9, the farm arriving, the pond, the
overgrown land, the farm at night and the field), kept with the session's notes
(`pixellab-phase-d/compare/`, and `sheets_before_after.png` for the four sheets side by side). Not
played by hand.

**Tests:** rewritten, `tests/art/ground_tiles_test.gd` (the grass and the marsh are quiet: a plain
colour of at least 190 of 256 pixels and two to four colours, each its own, where they were one
flat colour), `ground_edges_sheet_test.gd` (a fringe piece is the grass and its marks, at most five
colours, where it was two) and `ground_details_sheet_test.gd` (the petals' colours are the master
palette's white and yellow, where they were the pack's). Added to `art_sheets_test.gd`: the trees,
the details and every tile phase D painted are in the master palette. As they stand:
`art_sheets_test.gd` (the trees in their cells, the trunk at the foot), the height-shading, water
and pixel-grade tests (`GROUND_COLORS` is most of each grass tile).

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", the ground, the trees, the
ground details and `world/tiles/ground_edges.png` are no longer the pack's but PixelLab's (phase D),
and of the atlas only the ground's places (rows 0, 1, 2, 8, 10, 11, the dungeon's floor, pits,
wall and pillar, the marsh's and quarry's tiles, the lily pad and the canopy); "The grass and the
marsh's ground are flat colour: the ground details carry the texture" becomes "a quiet grain on a
plain colour"; the master palette is 136 colours (A's 48, B's 24, C's 32, D's 32); "Colours in code
that match the art" keeps `GROUND_COLORS` and `WaterSurface` (now PixelLab's grass and water); the
trees are PixelLab's at 48x48 with the trunk's foot at (24, 45); the farm look's "Testing gotchas"
on the ground's edges still hold; and the plan's status (phase D built, waiting for review).

**For the review:** whether the ground suits (any tile can be another of its call's 16, a tree
another of the 16, a detail another of the 64: a number in the script, no generation); the darker,
calmer greens and the slate water; the grey quarry; and whether to go on to phase E, the buildings,
interiors and the walls' relief.

## Phase E as built (2026-11-28): buildings, interiors and the walls' relief

Built in the phase D session, at the user's word ("start phase E here"), from this plan as
approved and phases A to D's findings. **Two PNGs changed,** each in its old size and places, with
its own palette written again: `world/tiles/greybox_tiles.png` (every place phase D left, but the
marker rows 12 and 27: 142 tiles) and `world/tiles/relief.png` (the three materials' faces and
tops, the pillar, the five roofs' ridges). No map was re-baked, and no map, data, hit area, timing,
collision or window place changed. Every call is in `art/pixellab/prompts.md` (E1 to E5, with each
slot's words and the table of what each place came from), the raw output under
`art/pixellab/phase-e/` (`E1/` and `E2/` the tiles, `E3/` to `E5/` the candidates, `style_tiles/`
the style pictures). The fitting script is kept with the session's notes
(`pixellab-phase-e/fit_phase_e.py`, reusing phase A's `palette.py`), not in the project.

**Generations: 50** of the estimate's 140 with retries (cap 200): two `create_tiles_pro` calls
in style mode and three object calls (at 16, 32 and 48 px), 10 each; nothing made again. The
balance is 1,725 of 2,000. **No building kit was used:** `create_building_kit` makes walls that
follow a floor's outline and roofs that slope from every eave, where the game's houses are front
views laid in rows of named pieces; one roof surface a style, and its edges drawn by script, keep
each roof's nine pieces one shape.

**How.**

- **Roofs** (clay, slate, thatch, the coop's shingles, the big barn's green boards): each from one
  surface tile; the gable ends, ridge row, eave row and corners drawn on it by script in the roof's
  own colours, and the ridge strip of `relief.png` the same cap with its ends sloped.
- **Walls, windows and doors:** the half-timbered upper floor, its window, the stone ground floor,
  its window and door, the chapel's wall, arched window and doors, the barn's planks, loft and door,
  the inner walls; each window's glass painted where `WindowGlow.GLASS` and `BUILDING_GLASS` say, so
  the lit windows at night fall on the glass as before.
- **Interiors and props:** one object call of 64 at 16 px for the furniture, decorations and props
  (the furniture stood on the new wooden floor, the solid props of row 3 on the meadow's grass, the
  rest on clear ground); one of 64 at 32 px for the well, the silo and the chapel's cross, each laid
  in its quarters; one of 16 at 48 px for the market stall, in its six quarters.
- **The relief:** each material's face 24 pixels tall (its own top rows above it, lit along its top
  and dark at its foot, as the buildings test holds), its top, its short face; the pillar a column
  stood on its foot.

| Place | Now | Before |
|---|---|---|
| houses | thatch, clay or slate roofs with barge boards and a ridge cap; a half-timbered upper floor of cream plaster and dark beams; a ground floor of pale stone with small windows and a plank door | the pack's orange and teal roofs, its paper panels and clay |
| the chapel | grey cut stone, tall arched windows, an arched plank door, a wooden cross | the pack's pale green stone |
| the farm's buildings | the coop's brown shingles, the barn's red planks, loft and braced door, the big barn's green boards, a round plank silo, a stone well with a little roof | the pack's |
| interiors | wooden plank floors, cream plaster walls above a skirting, a striped rug, a straw doormat; the furniture PixelLab's | the pack's orange wood |
| the dungeons' walls | dark grey stone faces and tops, grey stone columns | the pack's plum stone and pale pillars |
| props and decorations | the village's crates, kegs, hay, logs, lamps, standing stone, bucket, washing line, market stall, flowers, mushrooms, the marsh's lanterns and reeds, the quarry's rails and timber | the pack's |

**Hand edits (P14), by the script:** each roof's edges, ridge and eave (above); each window's glass;
the chapel's right door the left one mirrored and the second upper wall the first mirrored; the
furniture stood on the floor and the solid props on the grass; the marsh lantern dark its lit
picture with the warm glass darkened (one shape); the smoke's frames the same puff a pixel higher
each; the tree marks of row 22 phase D's trees shrunk to a cell (never seen); **the inner walls'
top** the new floor's planks in a dark stain (PixelLab's beam top repeated round a room as a busy
grid of crosses); the relief's faces made 24 tall; the pillar cut to 27 rows.

**In code:** nothing. `WindowGlow.GLASS` and `BUILDING_GLASS` are as they were (the glass is
painted to them); `Furnishing`, `Torch` and the lamp post's lights are not this phase's.
**`PixelGrade.INK` is kept** (`3b2936`): the commonest edge colours of the new pictures are
`372517` and `3b2b2b`, dark warm browns and greys beside it, as phase C found.

**The palette (P4).** The roofs' reds, slates and straw, the plaster's creams, the barn's reds and
the furniture's woods lie far from the 136: the script adds 32 colours they draw, after a
`# phase E:` line. `hearthvale.gpl` is 168; the first 136 are as they were. The whole atlas but
the marker rows and the grass at heights 1 to 7, and `relief.png`, are in it (a test holds it).

**Gaps.**

1. **The roofs' edges are drawn by script,** not by PixelLab: a gable end is a straight board, the
   ridge a cap of the roof's own shades.
2. **The well, the silo and the market stall are smaller than their cells:** PixelLab drew them at
   about two thirds of the canvas, and they stand at the foot of their 32x32 or 48x32 places.
3. **Every upper-floor wall tile is one of two pictures** (a drawn panel and it mirrored), so a long
   house front repeats its beams every cell.
4. **The tree marks of row 22 are shrunk trees,** never seen in play.
5. **The pack's art left in the game:** the tools in his hands (phase F) and the boxes' frame (phase G).

**What fits badly, said plainly.**

- **The houses are a different kind of house:** the pack's were flat, bright orange and teal with
  paper panels; PixelLab's are half-timbered, with thatch or clay, pale stone below. The village
  reads more European medieval and less bright.
- **The upper walls are busy:** the beams' V's repeat along a house front.
- **The dungeons are darker and colder:** dark grey stone where the pack's was plum; the keep's wall
  tops are a mottled stone pattern round the rooms.
- **The furniture is small on its floor,** standing at the foot of its cell; the shop's back wall is
  a row of bookshelves of colourful books.
- **The marsh's lanterns are thin posts** by day, their lanterns small.

**Verified:** the whole suite, 1,345 cases, exit 0 (headless, `--continue`), after the last change
(see `LOG.md`). Seen in 39 capture shots before and after from the same spots (1, 2, 7, 9, 10, 14,
15, 19, 21, 24, 28, 30, 45, 46, 52, 54, 65, 67, 71, 92, 95, 97, 109, 141 to 145, 151, 160, 180, 181,
185 to 189, 195, 208: the village by day and night, the north rise and chapel, Bram's and Wenna's
houses, the training yard, the ruin, Tilda's shop, the cellar, cistern, keep and crypt, the Old
Wood's gate and shrine, the market, the washing line, the chapel's door, a house at night, the
farmhouse inside, the lit windows, Willowmere by day and night, the quarry's mouth, hall and floor,
a building site, the farm with every building, the coop, barn and shed inside, the big coop and
barn, the farm's windows at night), kept with the session's notes (`pixellab-phase-e/compare/`, and
`sheets_before_after.png` for the two sheets side by side). Not played by hand.

**Tests:** the phase D test in `tests/art/art_sheets_test.gd` widened: the world (every atlas tile
but the marker rows and the grass's upper heights, `relief.png`, the trees and the details) is in
the master palette. As they stand: `buildings_test.gd` (the relief's places, a face lit along its
top), `rooms_test.gd`, the window-glow and night tests, `unfinished_looks_test.gd`.

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", the atlas's buildings,
furniture and props and `relief.png` are no longer the pack's but PixelLab's (phase E): with phase
D, no picture of the world is the pack's; what is left of the pack is `held_tools` and the boxes'
frame in `ui_parts`; the houses are "PixelLab's thatch, clay and slate roofs over half-timbered
upper floors and stone below" (no longer "the pack's clay, thatch and board roofs, stone below and
paper panels above"), the window glass (`WindowGlow`) did not move; the master palette is 168
colours (A 48, B 24, C 32, D 32, E 32); and the plan's status (phase E built, waiting for review).

**For the review:** whether the houses, interiors and props suit (any piece can be another of its
call's candidates: a number in the script, no generation; a roof's edges are a few lines of the
script); the half-timbered houses where the pack's were flat and bright; the darker dungeons; and
whether to go on to phase F, the tools in his hands.

## Phase F as built (2026-11-28): the tools in his hands

Built in the phase D session, at the user's word ("Approve, start F"), from this plan as approved.
**One PNG changed:** `gameplay/art/held_tools.png` (75 frames of 40x56 and the flash row made from
their shape), with its own palette written again. It keeps its size, its frames in their order and
its pivot (his feet at (20, 40)); no timing, hit, reach or code changed (`held_tools.gd` only says
whose the pictures are). The call is in `art/pixellab/prompts.md` (F1, with each slot's words and
the table of what each frame came from), the raw output under `art/pixellab/phase-f/F1/`. The
fitting script is kept with the session's notes (`pixellab-phase-f/fit_phase_f.py`, with
`composite.py`, which lays each frame over the hero's matching work pose), not in the project.

**Generations: 10** of the estimate's 40 with retries (cap 70): one object call of 64 at 16 px.
The balance is 1,715 of 2,000.

**How.** The plan's way was the tools drawn at 24 px in every angle; phase C's icons are already
the tools in the right size and style, so they are used themselves where a turn serves, and one
16 px call drew what a turn cannot: the hoe, pickaxe and axe held straight up (F1's 15, 18, 22),
the can tipped seen from the side (0, 11), from the front (4) and from behind (9). Each picture is
laid in the frame by its middle at the new hero's hands for its pose (`composite.py` shows them
together): the tools raised over his shoulder and brought down before him facing down, over his
head and out before him facing up (behind him), behind his back and to the ground before him to
the side (the icon as drawn, and turned round); the can before him, tipped; the sprinkler (its
icon) low before him. **The copper and iron frames** are the plain ones with each grey taken to the
metal colour phase C's icons give it, so the three tiers are one shape.

| Tool | Now | Before |
|---|---|---|
| hoe, pickaxe, axe | the icons' tools, held upright over his shoulder and brought down before him, about 16 pixels long, at his hands | the pack's tool layers, laid for its bigger hero: raised, they floated a few pixels above the wanderer's head |
| can | the icon's grey tin can, tipped and pouring, from the side, the front and behind | the pack's can |
| sprinkler | the icon's brass sprinkler, low before him | `make_sprites.gd`'s |

**Hand edits (P14), by the script:** the upright tools turned upside down for the blow facing down;
the icons turned round for the blow to the side; the cans mirrored to pour to the left; every
picture placed at his hands; the copper and iron tiers recoloured from the icons' own recolouring;
the flash row from the shape.

**The palette (P4).** No colour added: every pixel is the master palette's (168), and the test of
the small things now holds `held_tools` too. `art/palettes/ninja_adventure.gpl` is no longer read
by any test (phase G takes the pack out).

**Gaps.**

1. **The strokes facing up and down are upright tools, not foreshortened:** PixelLab's tools seen
   head-on read as a stick with a blob, so a blow toward or away from the viewer is the tool upright
   or upside down.
2. **The side poses are the icon's own angle** (its handle diagonal), not drawn for the pose.
3. **The sprinkler is its icon,** the same in his hands as on the item bar.

**What fits badly, said plainly.**

- **The tools are as long as he is tall:** at 16 px a tool the icon's size reaches from his hands
  to above his head; smaller would not read.
- **Facing up, the tools are mostly behind him** and show only above his head, as before.
- **The can tipped toward the viewer** is a grey shape over his body, seen from the front.

**Verified:** the whole suite, 1,344 cases (one fewer: the axe test's three checks against the pack became two), exit 0 (headless, `--continue`), after the last change
(see `LOG.md`). Seen in 14 capture films before and after, from the same spots (the hoe to the side,
down and up; the can pouring to the side, down and up, and filling at the pond; the sprinkler set
down and facing down; the pickaxe at a rock and at a boulder; the axe at a stump to the side and at
logs up and down), kept with the session's notes (`pixellab-phase-f/compare/`), and every frame
over its pose (`pixellab-phase-f/view/after.png`). Not played by hand.

**Tests:** `tests/art/axe_art_test.gd` rewritten for the held frames (the held axes in the master
palette; the copper and iron ones the plain one's shape with only its grey iron changed, as the
icons are), where it checked them against the pack's axe layer; `held_tools` added to the master
palette test of `art_sheets_test.gd`. As they stand: the order of the frames (`axe_art_test.gd`),
`art_sheets_test.gd` (sizes, flash rows), the held-tool and hero tests.

**For CLAUDE.md (the coordinator's):** in "Most of the art is the pack's", `held_tools` is no longer
the pack's but PixelLab's (phase F): with it the only pack art left in the game is the boxes' frame
in `ui_parts` (phase G); the axe's paragraph ("18 frames at the end of `held_tools.png`") stands, the
frames now PixelLab's; "The tools in his hands are 40x56 with his feet at (20, 40)" stands;
`axe_art_test.gd` no longer reads `ninja_adventure.gpl`; and the plan's status (phase F built,
waiting for review).

**For the review:** whether the tools in his hands suit (any can be another of F1's candidates, or
placed a pixel elsewhere: numbers in the script, no generation); and whether to go on to phase G,
the title, the UI, and the pack taken out.

## Phase G as built (2026-11-28): the title, the UI, and the pack taken out

Built in the phase D session, at the user's word ("Approve, start G"). **Two PNGs changed:**
`ui/title/backdrop.png` (640x360) and `ui/art/ui_parts.png` (the box's frame in nine pieces and the
clock's dial, each where `UiParts` says). **The pack is out:** `art/packs/ninja-adventure/` (2,046
files), `art/packs/README.md` and `art/palettes/ninja_adventure.gpl` are removed from the working
tree and stay in git history (P7). With this phase every picture the game shows is PixelLab's.
Every call is in `art/pixellab/prompts.md` (G1 to G3), the raw output under `art/pixellab/phase-g/`;
the fitting script is kept with the session's notes (`pixellab-phase-g/fit_phase_g.py`).

**Generations: 45** of the estimate's 70 with retries (cap 110): the title 25, the panel 10, the
dials 10. The balance is 1,670 of 2,000; **the whole plan spent 330** (the probes 24, A 50, B 51,
C 30, D 70, E 50, F 10, G 45) of the estimate's 800 with retries.

**The title (P12).** `create_image_pro` at 640x360, the old picture as its layout and a shot of the
new village as its style: an evening over Hearthvale, a night-blue sky over warm light on the
purple hills, the old keep on its hill to the right, dark woods, the half-timbered village with
thatch, clay and slate roofs, the road, cherry trees in blossom. **By script (P14):** the keep's lit
windows painted its own dark (the screen lights the one it names), fourteen dim stars painted in
the dark sky. `TitlePicture` moved to it: `SKY_TOP` `1c1b47` (warmed, the painted top row), `HORIZON`
130, `WINDOW` (537, 91, 3, 4) in the right tower, the stars, and the cherry trees' feet (eight now,
where there were seven). The title test's point of "the last light low in the sky" moved from
(40, 168) to (40, 110): the new picture's woods begin higher than the old sky reached.

**The UI.** `create_ui_asset` drew a dark wooden panel with a gold trim and gold corner caps; the
nine pieces are drawn by script in its layers (each edge the outline, two woods, the gold and its
dark, outline outermost; each corner a gold cap), since the game's frame is five pixels deep and the
panel's border twice that. The dial is one of 64 drawn at 32 px: a brass rim, day with a sun on its
left half and night with a moon on its right, as before. "Dark wood, light text" (F8) holds.

**In code (colours only):** `PanelFrame.GOLD` `dda121`, `GOLD_LIGHT` `fedb60`, `RULE` the gold at
0.6, `WOOD` `2d1a11` (the panel's own); `HeartsBar` the heart icon's red `b9301a` and the master
palette's nearest to the rest; `EnergyBar` green `63a148`, its gold frame `dda121`, its red the
hearts'; `ItemBar` the master palette's greys and the gold light. Every one is a master palette
colour. Nothing else changed.

**The pack taken out.** No test, tool or script read it any more (phases C and F rewrote the two
tests that did). `art/README.md` ("Art from PixelLab" in place of "Art from a pack"),
`docs/ASSETS.md` (each row, and the pack's section says when it was taken out), `art/sheets.json`'s
words and the comments of `UiParts`, `HeldTools`, `SceneryAtlas`, `EdgeAtlas` no longer say the
pack's art is in the game. **The pack's `Audio` folder** (188 files, 96 MB) was never in git (it was
`.gitignore`d); at the user's word ("Yes, delete it", 2026-11-28) it is deleted from the disk too, and
`art/packs/` is gone with its `.gitignore` lines. `art/incoming/` (the user's own PixelLab sheets) is kept.

**Gaps.**

1. ~~The pack's `Audio` folder still on disk~~: deleted at the user's word (above).
2. **The frame is drawn by script** in the panel's colours, not cut from it: the panel's border is
   twice the frame's depth.
3. **CLAUDE.md still describes the pack** ("Most of the art is the pack's") until the coordinator
   replaces that section (P8).

**What fits badly, said plainly.**

- **The title's village is busier** than the old one: more houses and trees, the menu's box over
  them.
- **The boxes' frame is gold where it was orange-brown,** brighter at the corners.
- **The dial's halves are its own drawing,** a little rounder and softer than the old one.

**Verified:** the whole suite, 1,344 cases, exit 0 (headless, `--continue`). Seen in 17 capture shots
before and after (1, 8, 15, 16, 48 to 51, 61, 87, 92, 101, 135, 150, 210, 222, 223: the title before
and after the ending, the pause menu, settings, the ending, a conversation, Tilda's shop, the item
bar, the quest log, the friends page, the workbench, the Tab menu, the bar's screen, the village by
day and night, out of energy), kept with the session's notes (`pixellab-phase-g/compare/`). **The check
of the whole:** `tools/play_days.gd -- <dir> days=2 speed=4` played two days from the title's New game by real
keys in about two and a half minutes (Tilda's lists, the tools taken, five turnips, the quarry's hall
and floors 1 and 4, ore mined, the furnace made and lit, a night's sleep), with nothing failed
(`pixellab-phase-g/play_days.log`), and phases D and E's shots cover every area by day and by night. Not played by
hand.

**For CLAUDE.md (the coordinator's, P8):** replace "Most of the art is the pack's" with a section on
PixelLab's art: every picture is PixelLab's (the plan's phases A to G, every call in
`art/pixellab/prompts.md`), fitted by one-off scripts kept with the sessions' notes, the style
pictures in `art/pixellab/style/`, the master palette `hearthvale.gpl` 168 colours (A 48, B 24, C 32,
D 32, E 32; each phase's after a comment, the first never changed), a new picture made with the style
pictures and no palette, then brought onto the palette; the pack is out of the working tree (its
`Audio` folder still on disk until the user says); "Still today's (gaps)" is empty; "Colours in code
that match the art" keeps its list with the new values (the hearts, the energy bar, the item bar,
`PanelFrame.GOLD` `dda121`, `TitlePicture.SKY_TOP` `1c1b47`); the rules naming `art/packs/` ("never
edit it or run anything in it") go; and the plan's status (phase G built, waiting for review: the
plan's last phase).

**For the review:** whether the title, the frame and the dial suit; whether to delete the pack's
`Audio` folder from the disk; and the plan as a whole.

## After the plan (2026-11-28): a bigger hero without his pack, the villagers at his size

The user played the game with every phase built and said: "the main charachter is to small and take
the backback of him". Asked, they chose "About 20 px" and "Villagers too" (P1, people at 16 px, is
changed by this), and approved the new hero and villagers shown as stills before the animations
("Yes, go ahead"). **The hero** is a new PixelLab character (`create_character` v3 at 24 px), the
same wanderer, 22 px tall (the 20 px canvas drew another person), his pack gone: from behind his
hood and a short cape. His 25 poses in three facings are phase A's clips made again on him (hurt and
reach as written motions: the templates drew him without his hood and, from the side, with a pack)
and fitted by phase A's script; his frame (32x32), feet (16, 24), collisions, reach and timing are as
they were. `Sword.HAND` is (0, -8), his belt (was (0, -4)); `PlayerController.HOLD_OFFSET` is (-8, -37),
on his raised hands (was (-8, -31)). **The villagers** are drawn again at his height (one call of 64
at 24 px, the new hero as style), each in its 16x32 frame with its feet on the last row, breathing
and blinking; Pip three rows shorter by script, a child. **The tools in his hands** are re-laid
about four rows higher. 50 generations (balance 1,620). Tests: `characters_test.gd` and
`art_sheets_test.gd` hold the villagers at the new height (the head 8 to 14 rows down the frame,
nothing in its top quarter), where they held them short; the whole suite passes, 1,344 cases. Seen
in 14 capture shots and five films before and after. Merged into `main` (pull request 3). **The
user played it by hand on 2026-11-29: "he feels right".** Every call is in
`art/pixellab/prompts.md` ("After the plan"); the scripts are kept with the session's notes
(`hero-bigger/`).
