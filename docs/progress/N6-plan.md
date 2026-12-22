# N6: zones, part one: gather and dig (the wasteland pivot)

Phase N6 of `docs/progress/wasteland-pivot-plan.md` (section 4.2, points 1 to 3, 5 and 7; decisions
16 to 18). The first phase of the sandbox: on the three countryside maps he may clear what stands,
and dig. **Building there is N7's, and nothing of it is built here.**

**Every choice here is a working choice** taken on the user's words "finish all milestones"
(2026-12-16) and "finish the game" (2026-12-22), **not the user's approval, and theirs to change.**
Every new number is in data and listed in one table in "As built". No number that exists changes.

## 1. Zones
- **Three maps have a zone:** the South Field, the North Fields and the Old Wood. Not the village,
  the marsh, the quarry, any dungeon, or his own land (the homestead keeps its own rules: the field
  is for the hoe, and what is set down there is build mode's).
- **A zone is a mask of cells,** laid in the map's sketch in `tools/greybox/build_maps.gd` (the three
  maps are drawn in blocks; each gains a `"sketch"` that lays no tile, an empty `"legend"`, its
  `"marks"` and a new `"zone"`: the sketch's characters that are zone cells). The baker writes the
  mask into the scene as `AreaController.zone_rows` (a row of text for each row of cells), and the
  area reads it into a pure `Zone` (`core/land/zone.gd`) as it loads: `area.zone`.
- **What a zone leaves out** (worked out once by a script from each scene, then kept in the sketch,
  where a hand can change it):
  - everything that is not level open ground at height 0: roads and paths, water, walls, props,
    stairs, the plateaus;
  - **every cell with anything but open ground or road beside it, on all eight sides** (so no zone
    cell touches a bank, a cliff, a wall, a prop or a lamp post, and he can always walk round them);
  - a verge of one cell along every road;
  - every way in and out and the cells within two of it;
  - every thing of the scene (people, signs, chests, searchables, forage, pickups, heart pieces,
    doors, the day's and the night's monsters) and the cells round it; three cells round a person
    who walks about;
  - the old spawn markers' cells (branches, stumps, tall grass, pots);
  - the vegetable patch and the quarry's rails, flat pictures on open ground that are somebody's
    (added while building: see "As built");
  - ground he can't walk to without opening something (the Old Wood's walled shrine);
  - **and a way, a cell wide, from the road to everything the story, a quest or a day needs**, so that
    the promise below holds.
- **The promise, held by a test for each zone map** (`tests/world/zones_test.gd`): with every cell
  of the zone walled up, each way in still reaches every other, and every needed thing is still
  reached: every person, sign, chest, searchable, forage spot, pickup, heart piece, door and way out,
  every monster's place, the stairs to each plateau, and a bank to fill the flask at. "Reached" is
  the game's own rule for a step (`TerrainQuery.check_move`), with what can be cut down or bombed
  open counted as open in both floods. The test also names, map by map, the things that must be on
  that list at all (the keep's gate, the quarry's mouth, the cellar's stairs, the two heart pieces,
  the meadow chest, Shepherd Edda), so it can't pass by reaching nothing.
- **No zone cell holds anything else** (a test): not a searchable or a cell it is searched from, not
  a dead lamp post, not a night monster's or a day monster's cell, not a way in.

## 2. The `land` record on every zone map
- `Land` (`core/land/land.gd`) gains a fourth layer, **`dug`**: `is_dug()`, `dig()`, `dug_cells()`,
  `dug_count()`. Saved as `"dug": ["x,y", ...]` only when there is one; read with a default.
- `GameState` keeps a `Land` for each zone map beside the homestead's: `GameState.land_of(area)`
  (the homestead's for his own land, a zone map's, or null). Which maps have one is data:
  `data/rules/zones.json`, read by `ZoneRules` (`core/land/zone_rules.gd`, pure).
- **The save is still version 7.** `"land"` gains `"<area>"` for a zone map only once something has
  been done there, so a save with nothing done on the zones reads exactly as before. A fixture
  written by the game as it stood before N6 (`tests/fixtures/saves/v7_before_the_zones.json`, made
  first) loads with every cell where it was.
- **"Is this his land?" is split in two** where N6 needs it:
  - `GameState.has_land(area)`: a map whose ground he can change (his own land or a zone map);
  - `GameState.homestead_rules().is_land(area)`: his own land, as before;
  - and for one cell, `area.zone.has(cell)`.
  **Changed now:** what is cleared for good (`is_debris_cleared`, `clear_debris`), the rocks that are
  kinds by rule and gone for good (`roll_rocks`, `_is_too_hard`, `_on_rock_broken`), `debris()` and
  `debris_at()`, the ground details under what is cleared and dug, saving and loading.
  **Left for N7:** `set_down`, `take_up`, `move_placed`, `why_not_take_up`, build mode and the build
  bar (`AreaController._add_building`, `open_build`, `BuildMode`), `PlacedThings`. **His own land
  only, for good:** buildings, sites, kits, the herd, pastures, `land_map()`.

## 3. Gathering
What stands in the zones, from baked markers (the Spawns layer, as the homestead's overgrowth), all
by data. Per decision 18, what he clears for good never comes back; scrap heaps and timber do.

| Thing | What it is in code | Cleared with | Gives | Comes back |
|---|---|---|---|---|
| **Dead scrub** | the breakable `weeds` (its picture is dead scrub since N3) | the sword | 1 fibre | never (`Land.cleared`) |
| **Thorn** | the breakable `bush` (a thorn bush since N3) | the sword, 2 blows | 2 fibre | never |
| **Rubble** | a `Rock` of the zones' kind `rock` (`zones.json`'s `"rocks"`; frame 8 of `rocks.png`, pale rubble since N3) | the pickaxe, 2 blows | 2 stone | never |
| **Old timber** | a new breakable, `timber` (the fallen log's picture) | the axe, 3 blows | 3 wood | **after 4 mornings** |
| **Scrap heap** | N4's `Searchable` of kind `heap`, six more of them | a right click (searched, not broken) | N4's table | after 3 mornings (N4's number) |

- **A breakable's `"returns"` may be a whole number of days** (2 or more), beside `"daily"` and
  `"never"`: cut on day d, it is back on the morning of day d + n. `BreakableReturns`
  (`core/land/breakable_returns.gd`, pure) reads it; the flag `cut/<area>/<x>,<y>` keeps the day,
  as for a daily one.
- **Why the scrap heap is N4's searchable and not a kind to break:** the game already has a thing
  called a scrap heap, with that picture, searched by hand and back after three mornings. A second
  heap that looked the same and wanted a pickaxe would be two rules for one picture. Six more of the
  one kind is no new rule at all.
- **Why the scrub, the thorn and the rubble are the homestead's kinds:** N3 already redrew them as
  the wasteland's, their data already says "never", and their markers are in the atlas. Only the
  timber is new (one marker in the one free cell of the land's marker row).
- **How many** (a working choice; sparse, so each map still reads): on each map 6 dead scrub, 3
  thorn, 4 rubble, 3 old timber and 2 more scrap heaps: 54 things in all. The scrub, thorn and
  rubble stand on zone cells (cleared, the cell can be dug). The timber and the heaps stand outside
  the mask, as everything that comes back does.

## 4. Digging, flat (decision 16)
- **The shovel** (`shovel`, a tool of the new kind `dig`, on the item bar as the hoe is). **One plain
  shovel, no tiers.** It is **made at the workbench** ("Make": 4 Scrap and 2 Wood, known once he has
  found Scrap), which gives N4's scrap its first use; it is not found and not sold.
- **A use** (the item button, or a left click while he faces ground that can be dug; anywhere else a
  left click is the sword's, as with the hoe): the cell he faces. `ToolUse.decide_dig()` (pure) says
  what happens, in this order:

| He faces | Said |
|---|---|
| something standing (scrub, rubble, a heap) | "Clear this first." |
| any cell of a map with no zone | "The ground here is not for digging." |
| a road or a path | "That is the road." |
| water, a wall, a ledge | "You can't dig there." |
| open ground kept out of the zone | "This ground is kept clear." |
| dug earth | "This ground is dug already." |
| a zone cell | he digs |

- **Dug earth:** the cell is dug for good (`Land.dug`), still flat and walked on; drawn over the
  ground as tilled soil is, by a `DugEarth` node (two pictures, a dark rim where no dug earth lies
  beside it). Whatever grew on the cell (a tuft, a ground detail) is gone. **It can't be dug twice.**
  No pits, mounds, heights or layers; dug earth is a flat picture, not a block taken out.
- **What comes up** is rolled once for that cell from the zone's own table (`zones.json`,
  `"dig"`), from the save's own number and the place (`Digging.roll()`, pure, `core/land/`): the
  same save finds the same thing in the same cell whenever it is dug, and a test can know it. It
  lies in the cell as an `ItemDrop`, to be walked onto; what a full pack can't take stays lying and
  is kept through leaving and saving (the game's own rule, `keep_what_lies()`). Often nothing comes
  up but earth.
- **Energy:** `energy.json` gains `"dig": 3`; no skill eases it and digging is practice at nothing
  (as the axe).
- **One new material: Clay** (`clay`, stacks to 100). Nothing uses it in N6: N7's walls and fire are
  meant to. Earth itself is no item. Everything else that comes up exists already (stone, scrap,
  fibre, chits, wire, glass, copper ore, coal, seeds).

## 5. Words
- A tip the first time he holds the shovel; three lines in the "How to play" topic on building.
- The quest log and the story are untouched (N10).

## 6. Every new name and thing, checked
*Would someone who knows Fallout, Terraria or Minecraft think this was taken from one of them?*

| New | Check |
|---|---|
| A zone | Never shown or named on the screen. No border, no claim flag, no map screen |
| Shovel | An everyday tool, held and swung as the hoe is. No tiers named for those games' materials |
| Digging | The top off one flat cell he faces. **Not a block removed:** no hole, no cube, nothing to fall into, nothing under it. Nothing is pointed at with the mouse |
| Dug earth | A flat patch of turned earth, like the field's soil |
| What comes up | A thing lying on the ground and a line of words. No list of a block's drops, no ores of those games (our copper and coal only, rarely) |
| Clay | An everyday word; nobody's own |
| Dead scrub, thorn, rubble, old timber | Plain words for plain things |
| "Shovel (4 Scrap, 2 Wood)" at the workbench | A line of the workbench's own list. **No crafting grid** |
| "The ground here is not for digging." and the other refusals | Plain words |

Nothing in N6 is an atomic war, a numbered shelter, a wrist computer, bottle tops, walking armour, a
creature, group, ore, boss or place of those games, a world of cubes, a crafting grid or slowed-time
aiming.

## 7. Art
- **Paid for already:** the shovel's icon (N4's I1, candidate 54).
- **PixelLab, one call of about 10 generations** (never more than 60 in the phase): clay, dug earth
  seen from above, an upright shovel for his hands. Fitted by script: lifted, dusted and snapped
  onto the palette as it stands, new colours in a block `# zones:` before `# hud:`.
- New frames go at the end of their sheets: `items.png` (the shovel, clay), `held_tools.png` (the
  shovel's six), `soil.png` (dug earth, two). The timber's marker is the last free cell of the
  atlas's land marker row. No older tile, icon or frame moves.

## 8. Tests
- **New:** `Zone`, `ZoneRules`, `Digging`, `BreakableReturns`, `Land`'s dug layer, `ToolUse.decide_dig`
  (pure); the zones in the three scenes (the promise, nothing else on a zone cell, the mask the
  baker wrote); gathering in play (each kind cleared for good or back after its days, on a zone
  map, kept through a save); digging in play (each refusal, the cost, the roll lying there, a full
  pack, dug for good through a save, no second dig, the left click); the pre-N6 fixture; the
  recipe; the art.
- **Moved with what they hold:** counts of items, recipes, energy costs, tips, searchables, capture
  shots, sheets' frames, the palette's blocks, the three maps' markers.
- New tests are checked by planting bugs in the new runtime code and data, one at a time.

## 9. Order of work
1. The fixture, this plan. 2. `Zone`, `ZoneRules`, `Land.dug`, `GameState`, the save. 3. The baker,
the three sketches, the heaps' nodes. 4. Gathering. 5. The shovel and `DugEarth`. 6. Art. 7. Tests,
planted bugs. 8. Capture shots, a playtest scenario. 9. "As built", the log, the decisions, the tech
design, the assets, the hand-over. Committed by explicit paths; not pushed.

## As built (2026-12-22)

Built on the user's words "finish all milestones" and "finish the game": **every choice a working
choice, not the user's approval, and theirs to change.** All tests pass (1,865; 1,811 before). Seen
in capture shots (`docs/progress/wasteland/N6/`) and in the tests; **not played by hand.** Nothing of
N7 is built: nothing can be set down off his own land. No number that existed changed, and no save
written before N6 reads differently.

### What changed in play
- **On the South Field, the North Fields and the Old Wood** stand dead scrub, thorn and pale rubble
  (thirteen on each map). The sword clears scrub and thorn, the pickaxe breaks rubble, and what is
  cleared **never comes back**: a save keeps it, map by map.
- **Old timber** lies in three places on each map. The axe cuts it for 3 wood, and it is back
  **four mornings later**.
- **Two more scrap heaps** on each map (three with N4's), searched with a right click as before.
- **A shovel** is made at the workbench from 4 Scrap and 2 Wood, once he has found Scrap. In hand,
  a left click (or the item button) digs the cell he faces, on those three maps, where the ground
  is open: the earth turns dark and stays so, for good. **What comes up lies on the dug cell** to
  be walked onto: clay, a stone, scrap, fibre, a few chits, now and then wire, glass, copper ore or
  coal; a little under half the time nothing but earth. A full pack loses nothing: it stays lying.
- **Where he may not dig, he is told why in a few words** and nothing is spent.
- **Clay** is new. Nothing uses it yet (N7).
- A tip the first time he holds the shovel, and a line in "How to play" under "Your land:
  building".
- **Nowhere else changed:** the village, the marsh, the quarry, the dungeons, the houses and his
  own land are as they were. His own field is still the hoe's; the shovel says "The ground here is
  not for digging." there.

### Every new shown name and word
| Shown | Where |
|---|---|
| Shovel | the item, the workbench's list, the item bar |
| Clay | the item |
| Old timber | the breakable's name in data (not shown on the screen today) |
| "You dig up Clay x2." (and so on) | when a dug cell gives something |
| "Clear this first." | facing scrub, thorn, rubble or timber (the hoe's own words) |
| "The ground here is not for digging." | on any map with no zone |
| "That is the road." | facing a road or path (build mode's own words) |
| "You can't dig there." | facing water, a wall, a ledge, stairs or a thing that stands |
| "This ground is kept clear." | open ground left out of the zone |
| "This ground is dug already." | dug earth |
| "Face open ground in the wilds; Left click digs. / Dug earth stays dug, and may hold something." | the tip `the_shovel` |
| "Out in the fields a shovel digs open ground: Left click." | the last line of the help topic `building` |

"Zone" is never shown. Each was checked against section 6's question; none is taken from the games
the user named. Scrub, thorn and rubble keep the names N3 gave their pictures.

### Every number set (all in data; all working choices)
| What | Value | Where |
|---|---|---|
| Maps with a zone | `south_field`, `north_fields`, `old_wood` | `data/rules/zones.json` `"areas"` |
| Zone cells | 295 of 1,120; 243 of 1,200; 430 of 1,200 | each map's sketch in `build_maps.gd` |
| Kept clear round a way in or out | 2 cells | the mask's script (`zone_mask.gd`) |
| Kept clear round a thing | 1 cell (a walking villager: her reach and 1) | the same |
| Smallest patch of zone | 8 cells | the same |
| Dead scrub / thorn / rubble / old timber / more heaps on each map | 6 / 3 / 4 / 3 / 2 | the sketches' marks; the scenes |
| Rubble | 2 blows of any pickaxe, 2 stone | `zones.json` `"rocks"` |
| Old timber | 3 blows of the axe (2 of the Copper, 1 of the Iron), 3 wood, back after 4 mornings | `data/breakables/timber.json` |
| Dead scrub, thorn | as on the homestead: 1 and 2 blows, 1 and 2 fibre, never back | `weeds.json`, `bush.json` (unchanged) |
| A scrap heap | N4's: 2 picks, back after 3 mornings | `data/searchables/heap.json` (unchanged) |
| The shovel | 4 Scrap, 2 Wood; known once Scrap is found; the last line of "Make" (order 21) | `data/crafting/shovel.json` |
| A stroke of the shovel | 0.4 s, 3 energy, eased by no skill | `items.json`, `energy.json` `"dig"` |
| Clay | stacks to 100 | `items.json` |
| What a dug cell gives (weights of 100) | nothing 46; clay (1 or 2) 20; stone 12; scrap 8; fibre 5; chits (1 to 3) 4; wire 2; glass 1; copper ore 1; coal 1 | `zones.json` `"dig"` |

**Where everything stands** (cells; the zone itself is each map's sketch):

| | South Field | North Fields | Old Wood |
|---|---|---|---|
| Dead scrub | (4, 1) (11, 5) (7, 12) (19, 19) (37, 20) (24, 21) | (24, 2) (29, 5) (8, 6) (1, 7) (16, 21) (27, 27) | (1, 1) (33, 5) (21, 17) (2, 18) (7, 23) (8, 28) |
| Thorn | (3, 18) (12, 19) (17, 25) | (34, 1) (33, 6) (31, 27) | (37, 2) (2, 9) (3, 24) |
| Rubble | (1, 13) (34, 14) (2, 23) (28, 26) | (6, 2) (12, 4) (17, 25) (10, 27) | (15, 15) (27, 16) (24, 27) (35, 28) |
| Old timber | (13, 3) (12, 25) (31, 26) | (10, 2) (32, 12) (36, 27) | (4, 4) (35, 7) (26, 27) |
| Scrap heaps (N4's first) | (23, 25) (4, 6) (37, 14) | (30, 14) (27, 3) (15, 27) | (6, 10) (34, 20) (4, 26) |

### In code (the whole account: `docs/TECH_DESIGN.md` section 32)
- **New, pure, in `core/land/`:** `Zone`, `ZoneRules`, `Digging`, `BreakableReturns`; `Land` gained
  its `dug` layer.
- **`GameState`:** `zone_rules()`, `has_land()`, `land_of()`, `rock_rules()`, `is_dug()`, `dig()`,
  `dig_find()`; `is_debris_cleared()` and `clear_debris()` ask `land_of()`. `EventBus.land_changed`.
- **The area:** `zone_rows` (written by the baker), `zone`, `dug` (`DugEarth`), `dig_ground()`,
  `dig_use()`; the left click digs where the shovel can.
- **The baker:** a map's `"zone"`; the three maps' sketches, marks and masks.
- **Data:** `rules/zones.json`, `breakables/timber.json`, `crafting/shovel.json`, two items, the
  energy cost `dig`, a tip, a help line; the schemas with them.
- **Tools:** `tools/playtest.gd -- dig`; `tools/capture.gd` shots 329 to 342;
  `tools/zone_picture.gd`.
- **"Is this his land?" split** as section 2 says. The places that changed are listed there and in
  the tech design; **`set_down`, `take_up`, `move_placed`, build mode, the build bar and
  `PlacedThings` still ask "his own land" and are N7's to open.**

### What differs from the plan
- **The promise is stronger than planned.** The plan listed what must still be reached; the test
  holds that **walling up the zone cuts off no cell outside it at all**, so no list can be short.
  The test also names, map by map, things that must be among what is reached.
- **`Digging.decide()`**, not `ToolUse.decide_dig()`: digging's rules are a class of their own.
- **No seeds come up** (the plan said they might): a seed from the ground would step round the
  lean shops N4 set.
- **Rubble gives 2 stone** (the plan's table said so; a rock of his own land still gives 1). The
  zones have rock rules of their own in `zones.json`.
- **The shovel's icon is the new call's**, not N4's spare: it matches the upright shovel in his
  hands.
- **No colour joined the palette** (the plan expected a block `# zones:`): every new pixel snapped
  within the limit. The palette is still 276 colours and its test is untouched.
- **A zone cell never touches the map's edge,** nor anything that is not level open ground.
- **The North Fields' zone was drawn twice.** The first (262 cells) ran over the fenced vegetable
  patch and the rails before the quarry's mouth, which are flat pictures on open ground: the
  picture of the zone showed it. The mask now leaves both out (243 cells), and the test holds
  that no zone cell is a vegetable patch or a rail.
- **The mask also drops ragged ends**: a zone cell has at least two zone cells beside it, and no
  patch is under eight cells.
- **Twenty-one lines on "Make"** with everything found (the shovel is the last).
- **One fixture test changed its rule:** `bar_state_test` loads every old save "written before the
  bar's columns"; the new version 7 fixture is not one, and is skipped there by name.
- **A fixture's bad tool changed** from `"dig"` to `"delve"`: `dig` is a real tool now.

### What fits badly
- **Not played by hand.** How digging feels (the stroke, three energy a cell, how often something
  comes up) is a guess until someone plays it.
- **The zones are in patches, and nothing on the screen shows where they are.** A player finds the
  edge by being told "This ground is kept clear." That is honest but may feel arbitrary, most of
  all on the North Fields, where the zone is smallest and the middle of the map is kept for the
  road, the pasture and the shepherd. If it grates, the choices are a faint mark on the ground at
  a zone's edge while the shovel is in hand, or wider zones.
- **Dug earth is dark**, as dark as the field's tilled soil, against pale dry ground: a large dug
  patch is a strong mark on the map. It is drawn flat with a thin rim; it has no edge pieces.
- **Clay has no use yet,** and the other things that come up are small. Until N7, digging is
  mostly its own reward.
- **Scrub, thorn and rubble share the homestead's pictures**, and old timber is the fallen log's
  picture: on the countryside they stand among the map's own branches, stumps and stones (which
  come back each morning), and only the data tells them apart. Z1 has ten spare rubble heaps and
  ten spare piles of timber if they should look their own.
- **The South Field and the North Fields look busier**: thirteen things more, and three heaps
  where one was.
- **Scrap heaps were not made a thing to break** (the task named them among kinds to gather):
  they are N4's searchable, more of them, for the reason in section 3.
- **The shovel does nothing on his own land, the marsh or the village.**
- **The tutorial quest's box** (the cosy story's "Take the hoe") is still what a new game shows:
  the story is N10's.
- **The Old Wood's zone picture** was taken with the mist hidden; the mist is in the game as it was.
- **`CLAUDE.md` is three phases behind** (it stops at N3): the coordinator's to bring up.

### Tests
- **New (54), 1,865 in all:** `tests/core/land/zone_test.gd` (4), `zone_rules_test.gd` (5), `digging_test.gd` (8),
  `breakable_returns_test.gd` (5), two more in `land_test.gd`; `tests/autoload/zones_save_test.gd`
  (6: still version 7, a land for each zone map and for no other, kept by map and told, the find
  the save's own, **the fixture from before N6**, a land that makes no sense);
  `tests/world/zones_test.gd` (8: the three maps' masks, counts and marks, nothing else on a zone
  cell, **each map's zone walled up cuts off nothing**, the other maps have none);
  `tests/world/gathering_test.gd` (6); `tests/world/digging_test.gd` (10).
- **The other checks:** `--import` and `--quit-after 30` end with exit code 0. The boot's warning
  at shutdown ("ObjectDB instances were leaked") was there before N6 with 25 and says 26 now: one
  more rules object held by `GameState`, as the others are. Harmless, and not N6's to mend.
- **Moved with what they hold:** the registry's lists of items (107) and breakables (10); the
  energy costs (12); the tips (14); the things to search (24); the tools held (17); the "Make" list;
  the Ember frames of `held_tools.png` (no longer the last); the bad tool's words; the words for a
  bad `returns`; what gives scrap (`crafting_chain_test`).
- **Checked by planting bugs: 109, one at a time, each put back** (the script and its result are
  with the session's notes, `wasteland-n6-scripts/n6_mutate.py` and `mutations.txt`): 20 in the
  area's own code (the dig, the left click, what lies, the zone read from the scene), 12 in
  `Digging`, 12 in `GameState` (the lands, the save, the find), 9 in `ZoneRules`, 8 in
  `BreakableReturns`, 5 each in `Zone` and `Land`, 4 in `DugEarth`, 3 in `Breakable`, the rest in
  the registry, the tools' and the energy's rules, the ground details, the atlas's marker, **19 in
  the data** (the dig table, the timber, the shovel's recipe, the items, the energy cost, the
  tip) **and 7 in the South Field's scene** (six of them a zone cell put where it must not be: on
  the road's verge, by a way in, at the map's edge, beside a sign, on the one way to a monster's
  ground, beside water). **The tests caught 105 at the first run and 109 after four tests were
  made stricter:** a roll that always gave the most, a find that always lay as one, rubble that
  was not "clear this first", and a ground detail left on dug earth (each test now asks for the
  case that was missing: clay by ones and by twos, a cell that gives two, rubble faced with the
  shovel, the dug cell on the next visit). **Not checked this way:** the rule that keeps the zone
  off the vegetable patch and the rails (a mask that breaks it breaks the count too).

### PixelLab
One call, 10 generations (the budget: about 20, never more than 60): 1,119 before, **1,109 left**
(250 of the pivot's 500 spent; the month refills on 2026-12-28). The call, its words and which
candidate became which frame: `art/pixellab/prompts.md`, "Wasteland N6". No job said it failed.

### Every working choice (none is the user's approval; each is theirs to change)
1. Which three maps have a zone, and that his own land has none.
2. Where each zone lies (the sketches), and what a zone keeps clear.
3. That a zone is never shown on the screen.
4. The strong promise (a zone walled up cuts off nothing).
5. Scrub, thorn and rubble as the homestead's kinds; rubble's 2 stone.
6. Old timber: the axe, 3 blows, 3 wood, back after 4 mornings; "returns" as a number of days.
7. Scrap heaps as N4's searchable, two more a map.
8. How many of each stand, and where.
9. One plain shovel, made from 4 Scrap and 2 Wood, known once Scrap is found.
10. 3 energy a stroke, no skill.
11. The dig table, and that nothing comes up a little under half the time.
12. Clay, with no use yet.
13. Every refusal's words, their order, the tip and the help line.
14. Dug earth's look (two tiles, a thin rim), and that it can't be dug twice.
15. No seeds from the ground.

### For the phases after
- **N7 (build in the zones) needs, and has:**
  - **The mask:** `area.zone.has(cell)`; `GameState.zone_rules().has_zone(area)`; a map's rows in
    its scene (`zone_rows`), drawn in `build_maps.gd`'s sketch.
  - **The promise:** `tests/world/zones_test.gd`. Because a zone walled up cuts off nothing,
    **anything may be built on any zone cell without a check of the way through.** If N7 lets him
    build off the zone, or changes a mask, that test is the one to keep green.
  - **A `Land` for each map** with `lying` and `standing` layers already in it and in the save
    (`GameState.land_of(area)`); only `cleared` and `dug` are used off his land today.
  - **Where "his own land" is still asked, for N7 to open to `has_land()` and the zone:**
    `GameState.set_down()`, `take_up()`, `move_placed()`, `why_not_take_up()`;
    `AreaController._add_building()` and `open_build()` ("You can only build on your own land.");
    `BuildMode` and `Placement.site()` (which must also ask `zone.has(cell)`); `PlacedThings`
    (made only on the homestead); `GroundDetail`'s held cells; lamp posts' lights.
  - **What N7 must add:** build mode off his land; the zone as a reason in `Placement.why_not`
    ("This ground is kept clear."); what stands blocking as on the homestead; whether dug earth
    may be built on (nothing stops it today: `Land.dug` and `Land.standing` are separate layers);
    whether a thing may stand on a cell where scrub or rubble still stands (the homestead says
    no); night monsters walking round what he builds (they stand outside the zone, and N5's nine
    cells are clear of it); a use for clay.
  - **Kept as his own land only:** buildings, kits, sites, the herd, pastures, `land_map()`.
- **N8 (a new map):** give it a `"zone"` in its sketch and add its id to `zones.json`; the tests
  in `zones_test.gd` take a map by a row in `MAPS`. `wasteland-n6-scripts/zone_mask.gd` works a
  first mask out from a scene.
- **N9:** nothing here.
- **N10:** the story may send him to dig or gather; the quest log's first box still says "Take the
  hoe". Timber, rubble and scrub could be named on the screen if a quest needs them.
- **N11:** the dig table, the shovel's cost and energy, the timber's days and how much stands are
  all first guesses; ten days by script should dig and gather. The tip and the help line may want
  better words once the zones can be built on.
