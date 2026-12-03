# Plan: a lava cavern below the Old Quarry

The user's request, 2026-12-01: "add a new area with a lava environment". They chose two things: it lies
**below the Old Quarry**, deeper than floor 9, and its reason to visit is **a rare ore found only there**,
worth more than gold and used for something. They did not pick fire monsters, a heat danger or a story:
here lava is scenery and a wall he can't cross, as water is. Those three are named below as options, not
planned in.

This is a plan only: nothing in the game is built or changed. It is laid out as the mining and crafting
plan was: the questions first, each with a recommendation, then the place, its tiles, the ore, the steps
(each stopped for review), the tests, the files and the save.

**Status: approved as recommended on 2026-12-01 (the user: "Approve as recommended"): all fifteen
decisions, L1 to L15, as the "Recommended" column says. Step 1 is built (2026-12-01; its approval
is not recorded). On 2026-12-02 the user asked to go on: "Lava cavern step 2". Step 2 is built
(2026-12-02) and approved the same day ("Approve step 2", shown the summary and the pictures).
On 2026-12-02 the user asked for the last: "Lava cavern step 3". Step 3, the check, is built
(2026-12-02): one deep day by `tools/play_days.gd`, reported in `docs/progress/ember-hollow-report.md`;
no number changed. It is approved the same day ("Approve, keep all", shown the report and its
pictures): the report's three findings are kept as they are. The plan is finished.**

A first look was drawn with PixelLab (11 generations, below): sixteen tiles in the quarry's own style, and
one cheap edge set. The pictures are in `docs/progress/lava-cavern-plan/`.

![A mock-up of the cavern from the probe's tiles](lava-cavern-plan/mockup.png)

*A: the probe's tiles laid out as the floor sketched below, with the cat hero for scale (the gold, coal
and plain rocks are the game's own `rocks.png`; the three glowing rocks are the probe's ore). B: the
same brought onto the master palette by nearest colour, under a warm dim light with a glow over the lava,
sketched by script to show the idea (not the game's lighting code).*

## Fifteen things to decide

| # | Question | Recommended | Other ways |
|---|---|---|---|
| L1 | One area, or several floors? | **One floor, `quarry_10`, one screen (20 by 11 cells) like every quarry floor.** It is the mine's tenth floor in `data/rules/mine.json`, so the day's roll, rocks broken until morning, the ladder up, the fall and the lift all work as they do on floors 1 to 9, unchanged. | Two lava floors (10 and 11), the ore only on the lower; or one bigger cavern (30 by 17) that the camera scrolls, unlike any quarry floor. |
| L2 | Its name | **"The Ember Hollow, Floor 10"** (the area name shown on arrival) | "The Cinder Deep", "The Molten Floor", "The Furnace of the Earth". |
| L3 | The way down | **Floor 9's ladder, rolled under one of its plain rocks each day, as on every floor.** Floor 9 stops being the last floor, so `MineRolls` gives it a ladder; no map changes on floor 9, and its heart piece stays where it is. | A fixed stair down cut into floor 9's wall (floor 9 re-baked; the way would always be in the same place). |
| L4 | The lift | **Stops at floor 10 once he has reached it** (the flag `quarry/lift/10`), as at 4 and 7. Without it every visit is three dark floors from the lift's 7. | No stop: the lava is always reached on foot from floor 7. |
| L5 | Light | **Dim and warm, not dark.** The floor is lit like the keep (the dungeon's plum-grey dimness, warmed toward red), and the lava glows. No Lantern is needed. A dark floor would hide the lava, the one thing worth seeing. | Dark like floors 7 to 9, with each pool of lava a real light (`LightRules`) that also makes a Bogwisp solid near it: the lava would then change play, which the user did not ask for. |
| L6 | Does the lava move? (CLAUDE.md, "A still world": only the water moves) | **Like the water: its tile plays four frames in a loop, a slow churn of its swirls (0.6 s a frame; the water's are 0.4 s). Its glow is steady.** No bubbles, sparks, smoke or embers rising: those are specks, and specks are banned. This is a second exception to the still world, and only the user can make it. | Still lava (one frame, glowing); or the four frames and a slow breathing of its glow (the light's strength rising and falling over about three seconds). |
| L7 | The floor's look | **Dark basalt walls and floor of their own, the floor lifted by script toward the quarry earth's lightness.** The probe's basalt (tiles 4 and 5) is near black: under a dim light it vanishes, and the ore rocks sink into it (see A and B above). | The quarry's own warm earth and rock walls, with lava pools in them (no new floor or wall tiles; the place reads as "more quarry"); or the basalt as dark as the probe drew it. |
| L8 | The ore | **Ember Ore** (`ember_ore`): red-orange crystals glowing in a lump of dark rock (the probe's tile 10). | Fire Opal or Cinderite as names; the probe's 11 (a thick red vein) or 12 (three small fire gems) as the look. |
| L9 | Its rock | **Four blows, and it wants the Iron Pickaxe:** the Iron Pickaxe breaks it in 2, an Ember Pickaxe in 1, and a lesser pickaxe is told "It wants a better pickaxe." and spends nothing, as a great boulder on the homestead does (`ToolUse.PICK_WEAK`). | Any pickaxe, 3 blows like gold. |
| L10 | What it is for | **Both: a fourth tool tier, and Tilda buys it.** Ember Ore is smelted to the Ember Bar, and the bars make the **Ember Hoe and the Ember Watering Can** (reach 4: the copper ones work 2 cells, the iron 3) and the **Ember Pickaxe** (`fewer_blows` 3). Tilda buys the ore and the bar, so what is left over is never dead weight, as with every ore. | Tilda only (data only: no tools, no new pictures in his hands); or, in place of the tier, one Ember Sprinkler that waters the eight cells round it, not four (a change to `Farm.watered_by()`). |
| L11 | The numbers | **As in "The ore" below:** 12 rocks a day on floor 10 (3 Ember Ore, 2 gold, 1 coal, 6 plain); Tilda pays 12 for the ore and 40 for the bar; the bar is 3 ore and a coal; the hoe and the can each want their iron one and 2 Ember Bars, the pickaxe its iron one and 3. | Say any number to change. |
| L12 | Monsters | **Two bats and two goblin archers** (floor 6's kinds), made stronger by the floors' own `DungeonRules` as every monster there. No Bogwisps: on a floor that isn't dark a Bogwisp still needs the Lantern's light to be struck, and that would be a puzzle without the Lantern's reason. | None (a quiet reward floor); or the Cragboar of `docs/progress/quarry-charger-plan.md` (being planned now by another session: a stone boar that rushes in a line), one or two here in place of the archers, **if that plan is approved and built first.** This plan does not wait on it. |
| L13 | Heat, fire monsters, a story | **None.** Lava is a wall: standing beside it costs nothing, and nothing pushes him into it (a solid cell can never be entered). No new enemy, no quest, no villager's words about it. | Heat that drains energy while he stands next to lava (a new rule in `EnergyRules`); a fire creature (a new enemy file and art: its own plan); a line from Henrik or Bram about "the warm deep" (dialogue only). Each is a plan of its own. |
| L14 | Music | **The quarry's tune, `mine`,** as on every floor. | A tune of its own, `ember` (deeper and slower), baked in code by `tools/audio/make_audio.gd`. |
| L15 | A check of the numbers | **Yes: at the end, one deep day played by `tools/play_days.gd` (floors 7 to 10, with the Iron Pickaxe and the Lantern handed to it, as the earlier reports did), and a short report of what it cost and paid.** Numbers are changed afterwards only on the user's word. | No check: the tests carry the numbers, and the user plays it. |

**Settled by the rules already in the game, unless the user says otherwise:**
- **Underground:** `AreaController.underground`, so the clock runs; a day spent there is a day gone, and
  at 02:00 he wakes at home.
- **A fall** on floor 10 ends in the quarry's entrance hall, whole, as on every floor (`fall_area`
  `quarry`). **The ladder up** leads to the hall, as every ladder up does.
- **Lava is solid, as water is:** never entered, never pushed into. Bats fly over it as over water, and
  an arrow treats it as water.
- **Rocks are back each morning,** in other places, as everywhere in the mine.
- **Mining practice:** a rock of Ember Ore is 1 point, as every ore (`"ore": 1`); no skill number changes.
  The Mining skill's chance of one more ore applies to it as to any ore.
- **Energy:** a blow is the mine's `mine` cost as for any rock (2, eased by Mining). The energy-150
  session is raising the energy maximum now; nothing here depends on the maximum.

## The Ember Hollow

**Where.** Below floor 9. Today's ladder on floor 9 lies under one of its plain rocks; he finds it by
breaking them, as on every floor. Arriving sets the lift's flag for floor 10.

**The floor** (20 by 11, the sketch the mock-up was laid from):

```
####################      #  basalt wall (its face where floor lies south of it)
#.....o.<.....#~~~~#      .  basalt floor
#.o..........,,~~~~#      ,  cooled crust: walkable, cracks glowing in it
#..~~~~..o....,,~~o#      ~  lava: solid
#.~~~~~~,....o..,..#      o  a rock (the day's roll says which hold ore)
#.~~~~~~,,.......o.#      <  the ladder up, to the hall
#..~~~~..,..~~~~...#
#o..,,......~~~~~..#      Bats and goblin archers stand in the open middle
#.o.....o...~~~~,o.#      and along the bottom (the scene's own nodes).
#~~..o....,,,..o..##
####################
```

Twelve rocks; every one can be reached on foot from the ladder (checked by a walk over the sketch), and
four cells of floor lie behind rocks until they are broken, as on the quarry's floors. Two
lava pools and the north-east lake are the walls of the room; the crust beside them is ground. The
sketch is the map's: `build_maps.gd` lays it with a legend of its own (as the homestead's does), and
the baker's `_cave_faces()` learns to take the map's own wall and face kinds (today it knows only the
quarry's).

**Light.** `Ambience` gains a warm dimness for this area (the dungeon's colour moved toward red, about
`(0.78, 0.60, 0.56)`). The lava glows through `AreaLighting`'s GLOW lights, for show only. A light for
every lava cell would be about forty, and the engine shows fourteen at most (`AreaLighting.MAX_LIGHTS`),
so the lava's glow is one light for each block of three by three cells that holds lava, at the middle
of its lava, reaching further the more lava it holds: about eight on this floor. Ember Ore's rock does
not glow (its picture is bright enough; a glow per rock would crowd the lights).

**Sound.** The quarry's `mine`. No sound of bubbling lava.

## The tiles

All new tiles go at the end of the atlas (`world/tiles/greybox_tiles.png`, today 38 rows): an older
tile never changes place.

| Row | Columns | What |
|---|---|---|
| 38 (`ROW_LAVA`) | 0 to 3 | lava, four frames (the first is the one maps use; the TileSet plays the rest, as water's row 11 does: `LAVA_FRAMES` 4, `LAVA_FRAME_TIME` 0.6) |
| 38 | 4 to 7 | basalt floor, the same floor solid (what props stand on: the map's `prop_ground`), basalt wall, basalt wall's face |
| 39 (`ROW_LAVA_DECOR`) | 0 to 3 | cooled crust (walkable ground), the ladder up in a basalt wall, ash (a decoration), an ember seam in a wall (a decoration, like the quarry's crystal vein) |

**Lava's edge.** Where lava meets ground, a rim: a lip of dark rock and a thin line of red glow on the
lava's side, the way the water's bank is drawn. It is pictures at the end of `ground_edges.png` (sides
and corners), cut by script from a PixelLab top-down tileset of lava and basalt, as phase D cut the bank
from D2. `HeightShading` finds lava's edges as it finds water's, and draws the shadows and the lip.
`WaterSurface` (glints, foam, swell) and `Reflections` are the water's alone: lava has neither.

**Making the four frames.** As phase D made the water's: the first frame from PixelLab, the other three
by script, its swirls moved along a few pixels a frame (the probe's tiles 1 and 2 are two drawings, not
two frames of one, and would jump).

**The palette.** About 13% of the mock-up's pixels lie far from the master palette (the lava's oranges
and yellows, the basalt's warm blacks). The fitting script adds about twelve colours after a
`# lava:` comment line (the 175 that are there never change), and every picture of the plan is brought
onto it, as each PixelLab phase did. The tests that hold the atlas to the palette then cover the new rows.

## The ore

| Thing | Stack | Tilda pays | From | Notes |
|---|---|---|---|---|
| Ember Ore (`ember_ore`, material) | 30 | 12 | floor 10's rocks, 3 a day | gold ore 7, a crystal 10 |
| Ember Bar (`ember_bar`, material) | 20 | 40 | the furnace: 3 Ember Ore and 1 coal, overnight | a gold bar 25; a bar is worth more than its three ore (36), as a test already holds for every bar |
| Ember Pickaxe (`ember_pickaxe`, tool) | 1 | | the workbench: the Iron Pickaxe and 3 Ember Bars | `fewer_blows` 3 |
| Ember Hoe (`ember_hoe`, tool) | 1 | | the workbench: the Iron Hoe and 2 Ember Bars | `reach` 4 |
| Ember Watering Can (`ember_watering_can`, tool) | 1 | | the workbench: the Iron Watering Can and 2 Ember Bars | `reach` 4 |

- **The rock:** `"ember_ore": { "blows": 4, "gives": "ember_ore", "wants": "iron_pickaxe" }` in
  `mine.json`'s rocks. `wants` is new to the mine's rules (the homestead's rocks have it already:
  `HomesteadRules.wants()`), so `MineRules` reads it and `AreaController._swing_pick()` asks it as it
  asks the homestead's. Floor 10's line: `{ "area": "quarry_10", "ores": { "ember_ore": 3, "gold_ore":
  2, "coal": 1 } }`, and `"lift": [4, 7, 10]`.
- **The furnace** smelts it like any ore: a new file `data/crafting/ember_bar.json`, one load a night,
  five bars at the most.
- **The tools** are "Make" recipes laid out as the iron ones, known once an Ember Bar is found (`unlock`
  `found`), at the end of the "Make" tab. A tool made from the one in his hand takes its place there and
  on the item bar, as the iron ones did.
- **What the Ember Pickaxe is worth, honestly:** the Iron Pickaxe already breaks every other rock in
  the quarry in one blow, so the Ember Pickaxe speeds only Ember Ore (2 blows to 1) and the homestead's
  great boulders. The hoe and the can are the tier's real gain: four cells a stroke where the iron work
  three. If the user would rather not have a pickaxe that does so little, the tier can be the hoe and
  the can alone (say so at L10).
- **The economy, as the reports measured it:** late in the game, with the Iron Pickaxe, Mining at its
  top and the Lantern, all nine floors paid 261 coins of ore for 115 energy (`mining-balance-report.md`,
  before the third off Tilda's prices); a plot of turnips 40 a day (`homestead-balance-report.md`).
  Floor 10 adds about 50 coins raw (3 Ember Ore 36, 2 gold ore 14) for about 20 energy and two more
  ladders. That is a small rise on a day already far ahead of the plot, on purpose: the reason to go is
  the tools. **Three days of floor 10 make the pickaxe, two each the hoe and the can:** seven visits
  for the whole tier, fewer with Mining's extra ore.

## What is reused, and what is new

**Reused as it is:** the mine's rules, rolls and day (`MineRules`, `MineRolls`, `MineState`); `Rock`,
the ladder hole, the ladder up, the lift's conversation, the fall to the hall; the sketch baker; the
furnace and the workbench and recipes as data; Tilda's `buys` list; tool tiers by `reach` and
`fewer_blows`; `ToolUse.PICK_WEAK`; bats and goblin archers from their data; `AreaLighting`'s glow
lights; the tile animation the water uses.

**New:**
- the area `quarry_10` (scene, sketch, nodes), and its line in `mine.json`;
- `MineRules.wants()` (pure, tested), asked by the pickaxe in the mine;
- lava as a solid kind with its own edges (`GreyboxTiles` rows 38 and 39, `HeightShading`'s lava edges,
  `build_tileset.gd`'s animated lava tile);
- the lava's glow lights (a small pure helper that turns lava cells into a few lights, tested);
- the baker's wall and face by map;
- five items, four recipes, two lines of Tilda's `buys`;
- pictures: the tiles, the rims, a rock frame at the end of `rocks.png` (frame 11, after the great
  boulder), five icons at the end of `items.png`, 18 frames at the end of `held_tools.png` (three tools
  in his hands, six poses each, as the axes were added).

## The save

**No new version: it stays 6.** Nothing new needs a section:
- The mine keeps today's broken rocks by area name (`mine.broken`), so `quarry_10` is one more key.
- The lift's stop is a flag (`quarry/lift/10`), as 4 and 7 are.
- The new items are items: in the pack, the chest, `found`. The tools are items.
- **An older save** loads as it does today. What changes for it: floor 9 now has a ladder down under one
  of its plain rocks. A test loads the fixture `tests/fixtures/saves/v6_buildings_before_animals.json`
  (or the newest v6 fixture), goes to floor 9, and finds the day's ladder.

## The steps

Each step ends with every test passing, a commit, and a stop with pictures and a short summary for the
user's review. Push only when asked.

**Step 1: the cavern** (the place, with the quarry's own ores)
- The tiles (rows 38 and 39) and the lava's rim, fitted onto the palette; lava animated if L6 says so.
- `quarry_10`: its sketch, its scene (the ladder up, the monsters, `underground`, the fall), its light.
- `mine.json`: floor 10 with gold and coal for now; the lift's stop. Floor 9 gets its ladder.
- A playtest scenario, `-- ember` (arriving on floor 10 with the Iron Pickaxe), and capture shots.
- **Done when** a hero can go down from floor 9 by the day's ladder, walk the cavern, never step onto
  lava, fall back to the hall, ride the lift to 10, and every test passes.

**Step 2: the ore and what it makes**
- Ember Ore's rock and its picture; `MineRules.wants()`; the Ember Bar in the furnace; Tilda buys both.
- The three Ember tools: recipes, icons, the pictures in his hands.
- **Done when** a hero with the Iron Pickaxe breaks Ember Ore on floor 10, a lesser pickaxe is told it
  wants a better one, the furnace makes Ember Bars overnight, the three tools can be made and work
  (reach 4, one blow), Tilda buys the ore and the bar, and every test passes.

**Step 3: the check** (if L15 says so)
- One deep day played by `tools/play_days.gd` (floors 7 to 10; the script is taught the ladder on
  floor 9 and the cavern), and a short report beside the earlier ones. Numbers change only on the
  user's word.

## Step 1 as built (2026-12-01)

![Before: the plan's mock-up. After: the Ember Hollow in the game](lava-cavern-plan/step1_before_after.png)

**What was built**
- **The area** `quarry_10` (`world/areas/quarry_10/quarry_10.tscn`), "The Ember Hollow, Floor 10":
  `underground`, not `dark`, `fall_area` quarry, the tune `mine`, the ladder up at (8, 0) to the hall,
  arrival at (8, 1), two bats and two goblin archers (with floor 9's numbers in `dungeon.json`). Baked
  from the plan's sketch with a legend of its own (`build_maps.gd`); **one change: the rock at (2, 2)
  is at (2, 3)**, out from under the HUD's corner, as on every floor. 45 cells of lava, 15 of crust, 12
  rocks, ash and two ember seams as looks.
- **`mine.json`:** floor 10 with 2 gold and 1 coal (Ember Ore is step 2) and `"lift": [4, 7, 10]`.
  Floor 9 now rolls its ladder under a plain rock; nothing else on floors 1 to 9 changed.
- **Lava** is solid at height 0 as water is (bats and arrows treat it as water), never a place to
  fill the can, no glints or reflections. Its tile plays four frames at 0.6 s (L6). Its rim is
  `HeightShading.RIM`, drawn from `EdgeAtlas.rim()` / `rim_corner()`.
- **Light:** `Ambience.OWN_AMBIENT` gives the floor the warm dimness `(0.78, 0.60, 0.56)`; `LavaGlow`
  (pure) gives one steady GLOW light for each 3 by 3 block holding lava (eleven here) and no pool, so
  the floor shows twelve lights with the hero's pool, under `AreaLighting.MAX_LIGHTS` (14).
- **The baker** takes a map's own `"wall"` and `"face"` for the faces.
- **Tiles:** atlas rows 38 (lava's four frames, basalt floor and its solid twin, wall, face) and 39
  (crust, the ladder up in basalt, ash, an ember seam). The rim is row 10 of `ground_edges.png`.
- **PixelLab:** 25 generations, LC1 (`create_tiles_pro`, style mode, 10) and LC2 (a pro
  `create_topdown_tileset` of lava and basalt, 15), as estimated. The probe's LP1 and LP2 moved to
  `art/pixellab/prompts.md`, with LC1 and LC2 and "What step 1 used". 12 colours after a `# lava:`
  line: the master palette is 187.
- **`-- ember`** in `tools/playtest.gd` (floor 10 by its ladder, the Iron Pickaxe, the Lantern, food,
  the lift open to 4, 7 and 10); **capture shots 230 to 233** (`lava-cavern-plan/shots/`): floor 9's
  ladder down, the cavern from its ladder and by its lava, the lift offering floor 10.
- **Tests:** `tests/world/ember_hollow_test.gd` (floor 9's ladder down to 10, an older v6 save finds
  it, the place and its light, the ladder up, lava a wall and the floor ground, every rock and monster
  reached and no way over lava, walking and sprinting into lava from five sides, the rim and no water
  surface, the glows under the cap, the fall, the clock, the lift), `ember_tiles_test.gd`,
  `lava_glow_test.gd`, the rim in `ground_edges_sheet_test.gd`; nine floors and two lift stops
  updated in `mine_rules_test`, `mine_save_test`, `quarry_test`, `quarry_favours_test` (coal on six
  floors), `doors_test` (42 exits), `decor_test`, `detail_test`.

**Done when, checked:** the ladder down from floor 9, the walk round the cavern, lava never entered,
the fall to the hall and the lift to 10 are each a test; the whole suite passes (1,522 test cases, 0
failures, 2026-12-01).

**Gaps and known issues**
- **Not played by hand:** seen in capture shots only.
- **The lava repeats cell by cell:** one tile everywhere, its swirls in a grid (the probe said so). The
  rim breaks its edges; the inside of a pool still shows the pattern. A second lava picture mixed by
  cell (as reeds are) would quiet it, for a few generations, at the user's word.
- **The basalt floor is made by script** from PixelLab's colours (its own floor tiles each show a
  framed square that grids), and its colours are a plain warm grey: quieter than the quarry's earth.
- **The rim's corners** are made by script from its north side (PixelLab's corner tiles keep their rim
  about the tile's middle), and its south side is the north's mirrored.
- **The lava's glow** is soft over the lava itself; beyond the rim the floor is lit by the ambient.
  The plan's "breathing" glow was not chosen (L6) and is not built.
- **The basalt floor has no ground details** (`GroundDetails` knows the quarry's earth, not basalt).
- **Shared files:** `tools/capture.gd`, `tools/playtest.gd`, `art/sheets.json` and the docs also
  carry other sessions' work in progress; this step's commit holds only its own hunks of them.

## Step 2 as built (2026-12-02)

The user's word, 2026-12-02: "Lava cavern step 2".

![The new pictures: Ember Ore, the Ember Bar, the three tools, the rock and the tools in his hands](lava-cavern-plan/step2_art.png)

![Before and after: floor 10's rocks, the furnace, the "Make" tab and Tilda's list](lava-cavern-plan/step2_before_after.png)

![In play: the Iron Pickaxe at Ember Ore, the Ember Hoe and the Ember Can at work](lava-cavern-plan/step2_in_play.png)

**What was built** (the plan's table and list, as written)
- **The rock:** `mine.json`'s rocks gain `"ember_ore": { "blows": 4, "gives": "ember_ore", "wants":
  "iron_pickaxe" }`; floor 10 is `{ "ember_ore": 3, "gold_ore": 2, "coal": 1 }`. `MineRules.wants(kind)`
  and `is_too_hard(kind, pick, wanted)` (pure: a pickaxe is too weak when its `fewer_blows` is under
  the wanted one's); `problems()` checks a `wants` that is no pickaxe, and blows the wanted pickaxe
  would take off entirely. `AreaController._is_too_hard()` asks the homestead's rules on the land and
  the mine's elsewhere, so a lesser pickaxe is told `ToolUse.PICK_WEAK` ("It wants a better
  pickaxe.") and spends nothing. The Iron Pickaxe breaks it in two blows, the Ember in one. One point
  of Mining, as any rock of ore. The rock is frame 11 of `rocks.png` (`Rock.FRAMES`).
- **The bar:** `data/crafting/ember_bar.json`, the furnace, 3 Ember Ore and 1 coal, overnight, with
  no `unlock` (as the gold bar: the furnace lists it from the start, its fourth line).
- **Tilda** buys Ember Ore for 12 (after the crystal) and the Ember Bar for 40 (after the gold bar).
- **The tools:** `ember_pickaxe` (`fewer_blows` 3), `ember_hoe` (`reach` 4), `ember_watering_can`
  (`reach` 4), made at the workbench from the Iron tool and 3, 2 and 2 Ember Bars, known once an
  Ember Bar is found, the last three lines of "Make" (orders 18 to 20: the hoe, the can, the
  pickaxe, as the iron ones). Made from the one in hand, it takes its place and its bar slot (the
  crafting that was already there).
- **Five items** at the end of `items.json`: `ember_ore` (stack 30), `ember_bar` (20) and the tools.
- **Pictures:** five icons after the shield in `items.png` (`ItemIcons.FRAMES` 81 to 85), the rock at
  the end of `rocks.png`, 18 frames at the end of `held_tools.png` (`HeldTools.LATER_METALS`, after
  the axes: hoe, pickaxe, can, each facing and pose). `art/sheets.json` names them all.
- **PixelLab:** one call, E1 (`create_1_direction_object`, 10 generations; balance 1,391 before,
  1,381 after). The ore, the bar and the rock are its candidates 3, 4 and 8, onto the master palette
  by nearest colour (worst 0.049, no colour added). **The three tools are the plain ones with their
  grey iron in the ember metal's colours,** as the copper and iron tiers are made (one shape for each
  tool's tiers): the colours are E1's own ember tools' (its 14 to 19), seven of the palette's lava
  reds and oranges by the grey's lightness. `art/pixellab/ember/fit/fit_ember.py`; every call in
  `art/pixellab/prompts.md`, "The lava cavern's step 2".
- **Capture shots 234 to 240** (`lava-cavern-plan/shots/`): the Iron Pickaxe at Ember Ore, a lesser
  pickaxe told, the furnace offering the Ember Bar, the "Make" tab with the three tools, Tilda buying
  ore and bars, the Ember Hoe and the Ember Can at work.
- **Tests:** `tests/world/ember_ore_test.gd` (the items, floor 10's three Ember Ore, a lesser pickaxe
  refused with no energy spent, the Iron Pickaxe's two blows, the drop and a point of Mining, the
  Ember Pickaxe's one blow, the furnace overnight, the tools known once a bar is found and at the end
  of "Make", made from the one in hand into its slot, the hoe tilling four, the can watering four,
  Tilda's lines), `tests/art/ember_art_test.gd` (the icons, the rock and the frames in their places,
  on the palette, the tools the plain ones recoloured), and `wants()` in `mine_rules_test.gd`; the
  counts carried in `shop_test`, `crafting_test`, `upgrades_test`, `data_registry_test`,
  `mine_save_test`, `ember_hollow_test`, `quarry_test`, `workbench_test`, `crafting_chain_test`,
  `held_tools_test`, `axe_art_test` and `shield_art_test`.

**Done when, checked:** the Iron Pickaxe breaking Ember Ore on floor 10, a lesser pickaxe told, the
furnace's Ember Bars overnight, the three tools made and working (reach 4, one blow) and Tilda buying
both are each a test; the whole suite passes (1,567 test cases, 0 failures, 2026-12-02: one count in
`held_tools_test.gd` was carried after the run, and that suite run again green).

**Gaps and known issues**
- **Not played by hand:** seen in capture shots and tests only.
- **The tools glow only by colour:** they are the plain shapes in reds and oranges; no light is
  drawn round them, and PixelLab's own ember tools (E1's 14 to 19) were not used whole, so that
  the tier keeps the tools' one shape.
- **E1 stays on PixelLab in its review state** (object `6ab0cda9-47bf-4adf-8468-1120c4054ff3`): the
  frames are saved in `art/pixellab/ember/E1/`.
- **What the pickaxe is worth** is as the plan said: Ember Ore (two blows to one) and the
  homestead's great boulders. Step 3 (a deep day by `tools/play_days.gd`) is not built.

## Step 3 as built (2026-12-02)

The user's word, 2026-12-02: "Lava cavern step 3".

![The report's run: floor 9's ladder found, the Ember Hollow on arriving, and worked](lava-cavern-plan/step3/deep_day.png)

**What was built** (the plan's list: the script taught, a deep day played, a short report)
- **`tools/play_days.gd -- <dir> ember`:** one deep day from a new game. Handed the Iron Pickaxe,
  a sword, the Lantern, four loaves, Mining at its top level and the lift's stops at 4 and 7 (not
  10), and two heart containers (the Warden's and the Shade's: the Lantern is the crypt's;
  `hearts=3` leaves them out). The lift to 7, floors 7 and 8, floor 9's plain rocks broken until its
  ladder down shows, floor 10's rocks of ore, up the ladder, home and to bed. It walks only where
  the terrain says a step is a walk, so never onto lava, and a watch counts the frames his feet
  stand on a lava cell (none in any run). The lift's stops are 4, 7 and 10; after a fall he goes
  back down only where the lift reaches the floor he fell on, so `deep`, `farm` and the ten days
  behave as before. Ember Ore and the Ember Bar join the script's ores and what Tilda buys.
- **Played:** the report's run at life's speed, four more at four times speed (five hearts), five
  with three hearts; `deep speed=4` and `days=2 speed=4` after the change. Slot 956, emptied
  before and after; the player's save unchanged.
- **The report:** `docs/progress/ember-hollow-report.md`, with the pictures, the run's log and
  `days.json` in `lava-cavern-plan/step3/`.

**What it found** (the report has the tables)
- Floor 10 pays 50 to 74 coins raw (61 on average: 3.6 Ember Ore, 2.6 gold ore, 1 coal) for 12 to
  17 energy (15 on average), about 30 seconds of play. The plan said about 50 for about 20.
- Floor 9's ladder costs 2 to 10 plain rocks, the first visit only: then the lift goes straight down.
- The tier is about six visits (21 Ember Ore at 3.6 a visit), seven at the worst; the furnace and
  coal are never the narrow place.
- Energy is not the limit (64 to 83 of 150 left at bed); hearts are: every touch on floor 10 is a
  full heart, 2 to 7 touches a visit, a fall there in two of five five-heart runs and three of
  five three-heart runs. A touch knocked him back up the ladder on arriving in two runs.
- Three findings with options, each recommended "keep" until the user has played it: floor 10's
  hearts (damage 2 to 1, or one archer), the knock up the ladder (arrive at (8, 2)), and the lift
  visit's cheap coins (Ember Ore 12 to 10).

**Done when, checked:** the script plays the deep day through to floor 10 and back in every run
(ten); the report is written with pictures; `deep speed=4` and `days=2 speed=4` play through; the
whole suite passes headless (1,567 test cases, 0 failures, 2026-12-02; no test was added: the
step changes a tool and writes a report).

**Gaps and known issues**
- **The script is not a player:** it never dodges an arrow, and its Combat was not handed (level 1
  to 2). How the floor feels, and how a person fares against its archers, want the user's hands.
- **The tier's visits are worked out,** not played through to the Ember tools.

## Tests

- **Pure:** `MineRules` with ten floors (`floor_count()`, `below(9)` is `quarry_10`, `is_last(10)`,
  `lift_floors()` is 4, 7 and 10, `wants()`); `MineRolls` gives floor 9 a ladder and floor 10 none,
  and floor 10 three Ember Ore; the lava glow helper (one light per block, never more than the cap);
  the recipes (`Crafting.problems()` clean, the tools known once an Ember Bar is found); the shop
  (Tilda's two new lines, a bar worth more than three ore).
- **Tiles and art** (`tests/art/`): the atlas's new rows on the palette, the lava's four frames, the
  rock frame, the icons, the held tools, `art/sheets.json`'s sizes and orders.
- **Terrain:** lava solid, crust and basalt floor walkable, the wall's face where floor lies south; a
  breadth-first walk from the arrival reaches every rock.
- **The area:** arriving from floor 9's ladder; the fall to the hall; the lift offers floor 10 once
  reached and not before; the clock runs; the area is dim, not dark; its lights never exceed the cap.
- **Mining:** the Copper Pickaxe at Ember Ore is refused and spends nothing; the Iron breaks it in two
  blows and the Ember in one; the ore lies in its cell; Mining gains a point.
- **The tools in use:** the Ember Hoe tills four cells, the Ember Can waters four.
- **Tests that carry today's numbers will change:** nine floors, two lift stops, Tilda's `buys` count,
  the "Make" tab's fifteen lines (eighteen with everything found), the items count, the last icons in
  `items.png` (the shield's is the last today; after this the Ember tools' are), the capture shots' end
  (225 today).

## Files

- `data/rules/mine.json`; `data/items/items.json`; `data/crafting/ember_bar.json`,
  `ember_pickaxe.json`, `ember_hoe.json`, `ember_watering_can.json`; `data/shops/tilda.json`.
- `core/mining/mine_rules.gd` (`wants()`); `world/areas/area_controller.gd` (the pickaxe asks it);
  `world/areas/ambience.gd` (the warm dimness, the lava's glow); a small pure helper for the glow;
  `world/areas/height_shading.gd` (lava's edges); `world/tiles/greybox_tiles.gd` (rows, kinds);
  `gameplay/interactables/rock.gd` (`FRAMES`).
- `tools/greybox/build_tileset.gd` (the lava's animation), `tools/greybox/build_maps.gd` (the sketch,
  the wall and face by map); `world/areas/quarry_10/quarry_10.tscn` (new).
- `world/tiles/greybox_tiles.png`, `ground_edges.png`, `gameplay/art/rocks.png`, `items.png`,
  `held_tools.png`, `art/sheets.json`, `art/palettes/hearthvale.gpl`, `docs/ASSETS.md`,
  `art/pixellab/prompts.md` (the calls, once no other session is writing it).
- `tools/playtest.gd` (`ember`), `tools/capture.gd` (shots), `tools/play_days.gd` (step 3).
- Docs: `docs/GDD.md`, `docs/TECH_DESIGN.md` (§27 and §28), `docs/DECISIONS.md`, `docs/progress/LOG.md`;
  CLAUDE.md is the coordinator's to edit.

## PixelLab

**Spent on the probe: 11 generations** (balance 1,460 before, 1,449 after; the month's allowance runs
to 2026-12-28).

**Estimated for the build: about 55, at most 90 with retries:**

| What | Tool | Generations |
|---|---|---|
| The final lava, basalt floor, wall, face, crust, ladder, ash, seam | `create_tiles_pro`, style mode, the quarry's tiles and the probe's best as style | 10 (a second try 10) |
| The lava's rim | `create_topdown_tileset`, pro, 16 px, a style picture of the cavern | 15 |
| Ember Ore's rock and the five icons | `create_1_direction_object`, 16 px, the game's rocks and icons as style | 10 |
| The three tools in his hands | `create_1_direction_object`, 16 px, as phase F's tools | 10 |
| The lava's three other frames | by script, as the water's | 0 |
| Retries | | up to 35 |

## The probe (2026-12-01)

Calls made for this plan only (recorded here and not yet in `art/pixellab/prompts.md`, which other
sessions are writing; they move there when the build starts). Raw output in `art/pixellab/lava-probe/`;
the style tiles cut from the game in `art/pixellab/lava-probe/style/`; the mock-up's script
`art/pixellab/lava-probe/mock.py`.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| LP1 | `create_tiles_pro`, style mode | 16 numbered tiles (below) | `style_images` six of the game's 16 px tiles: the quarry's earth, rock wall, wall face and outcrop (atlas row 25), and `rocks.png`'s gold ore and crystal rocks laid on the earth; `outline_mode` segmentation; no palette | 10 | tiles `69ab422b-3cae-47ef-820c-387af6b3cd5a`, `lava-probe/L1/tile_0..15.png`, `sheet_x8.png` |
| LP2 | `create_topdown_tileset`, standard | lower "molten lava pool, glowing bright orange and yellow with dark crust swirls"; upper "dark cave floor of cooled basalt, black-brown volcanic rock, cracked and dusty"; transition "a low rim of dark rock with a thin glowing red edge where it meets the lava" | 16 px, transition 0.25, raggedness 0.35, lava not walkable, floor walkable (standard takes no style picture) | 1 | tileset `3105f94e-ad68-436a-bc26-9784f2166fe2` (lava base tile `882d2dca-...`, floor `ef0ee49f-...`), `lava-probe/L2/sheet.png`, `metadata.json` |

**LP1's words:** 1). glowing molten lava, bright orange and yellow, a few dark crust swirls 2). the same
molten lava, the swirls and bubbles moved a little 3). cooling lava crust, dark basalt plates with thin
glowing orange cracks between them 4). dark cooled basalt cave floor, plain black-brown volcanic rock,
quiet 5). dark basalt cave floor with a few specks of grey ash 6). top of a rough dark volcanic rock wall
seen from above, cracked black stone 7). the face of a dark volcanic rock wall seen from the front, a
faint orange glow at its foot 8). the face of a dark rock wall with a thin glowing orange seam 9). a
pool's edge, dark rock rim across the top half, molten orange lava below 10). a rough dark grey rock
holding bright red-orange glowing ember crystals, on dark basalt floor 11). a dark rock with a thick vein
of glowing deep red ore, on dark basalt floor 12). a dark rock with three small bright orange fire gems,
on dark basalt floor 13). a narrow walkway of dark stone slabs crossing molten lava, seen from above
14). a cooled lava flow, ropy black rock with faint red glints 15). a dark round hole in basalt floor with
a wooden ladder going down 16). smooth black glassy obsidian floor with a dim purple sheen. (The files
count from 0: `tile_0` is 1).)

![The sixteen probe tiles, numbered as the words](lava-cavern-plan/probe_tiles.png)

**What the probe says:**
- **The style holds.** LP1's lava, crust (3), wall top (6), wall face (7) and the three ore rocks (10 to
  12) have the quarry's chunky shapes and dark outlines; the ore rocks sit beside the game's own rocks
  without looking borrowed.
- **The lava needs its rim and its frames.** Laid cell by cell it shows as a grid of squares, the swirls
  repeating; the rim and the alternating of two pictures (and the frames) break that up.
- **The basalt floor is too dark** (4, 5): under a dim light it is nearly black, and the ore rocks sink
  into it. Lift it (L7), or keep the quarry's earth.
- **The standard edge set (LP2) is flat and off-style** (purple-black floor, no outlines): it shows the
  shape of a rim only. The rim for the game wants the pro tileset with a style picture, as phase D's bank
  did (15 generations).
- **Not needed:** 9 (a half-lava tile: the rim does this), 13 (a walkway over lava: lava is a wall), 15
  (the ladder hole is the game's own), 16 (obsidian).

![The cheap edge set (LP2), for its shape only](lava-cavern-plan/probe_edge_set.png)

## Not in this plan

No fire monsters, no heat that hurts or tires, no story, quest or villager's words, no new heart piece,
no second lava floor, no lava anywhere but floor 10, no sparks or embers in the air. Nothing on floors 1
to 9 changes but floor 9's ladder. Ask before adding any of them.
