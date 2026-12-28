# N7: zones, part two: build (the wasteland pivot)

The plan for the seventh phase of the wasteland pivot (`docs/progress/wasteland-pivot-plan.md`,
section 4.2 points 4 to 9, and the N7 row), written before any code on 2026-12-22. Built on the
user's words "finish all milestones" and "finish the game": **every choice below is a working
choice, not the user's approval, and theirs to change.** Nothing of N8 (a new map) or later.

It is the pivot's riskiest phase. The three risks, and what answers each:
- **performance:** measured with `tools/perf.gd` on a zone map with 500 things, before and after
  the drawing is changed (section 6);
- **the save:** still version 7, a fixture written by the game before this phase, and the size and
  time of a save with a few thousand cells measured (section 7);
- **what a player does with walls:** section 5, each case with a test.

## 1. Build mode in a zone
- **B opens build mode on the South Field, the North Fields and the Old Wood** as it does on his own
  land: the hero and the clock stand still, the mouse points at a cell, the ghost is green or red
  with the reason in words, the build bar takes the item bar's place, the hand lifts and moves.
  The question asked is `GameState.has_land(area)`, not "his own land".
- **A thing may be set down only on a cell of the zone** (`area.zone.has(cell)`). Off the zone the
  ghost is red and says N6's words, **"This ground is kept clear."** On his own land every cell is
  his, as before. `Placement.site()` gains `zone` (true unless said), asked after the road, the
  doorstep and the field and before "Clear this first."
- **Everywhere else** B still refuses. The words change only as far as they became untrue:
  "You can only build on your own land." becomes **"You can only build on your own land or out in
  the wilds."** ("the wilds" is N6's word in the shovel's tip.)
- **All fifteen placeables may be set down in a zone.** I looked for a reason against each and
  found none: paths, floors and flower beds lie flat; fences, gates, hedges and benches stand;
  a lamp post he made burns from dusk to dawn (N5's dead lamp posts are the map's, not his); a
  sapling grows there as on his land (a grown tree fills only its own cell, and a morning comes to
  every land).
- **Buildings, kits, sites, the herd and pastures stay on his own land.** A kit chosen in a zone
  shows red over every cell with **"A building wants your own land."** The sprinkler is as it was
  (the item bar, his own field).
- **`GameState.set_down()`, `take_up()`, `move_placed()` and `why_not_take_up()`** work on any map
  with land (`land_of(area)`), and tell `EventBus.homestead_changed` on his land and
  `EventBus.land_changed(area)` elsewhere, as N6's digging does. They still don't ask whether the
  ground fits: build mode asks `Placement` first, and play never calls them but through build mode.
- **A morning comes to what grows on every land** (saplings), not only his own.

## 2. New things to set down (data and pictures)
Five items of type `placeable`, each a recipe on the workbench's "Place" tab after the nine there
(orders 10 to 14). Each is one flat piece in one cell, as a fence is: nothing is stacked, nothing
has height, and there are no roofs.

| Id | Shown name | What it is | Made from (working choices) | Makes | Known |
|---|---|---|---|---|---|
| `clay_wall` | Clay Wall | a low wall of packed clay; fills its cell; joins walls and doors | 2 Clay, 1 Stone | 2 | once Clay is found |
| `plate_wall` | Plate Wall | scrap plate on timber posts; fills its cell; joins walls and doors; only its look differs | 2 Scrap, 1 Wood | 2 | once Scrap is found |
| `plank_door` | Plank Door | a door in a run of wall; never blocks him (a gate that looks like a door) | 3 Wood, 1 Scrap | 1 | once Clay is found |
| `field_chest` | Field Chest | a chest that keeps things where it stands; 12 stacks | 6 Wood, 2 Scrap | 1 | once Scrap is found |
| `watch_fire` | Watch Fire | a ring of stones with a fire; fills its cell; gives light at every hour; boils water | 4 Stone, 3 Wood, 2 Fibre | 1 | from the first day |

The Plate Wall is the "second, sturdier-looking kind": it is kept only if its pictures come
cheaply, else **it is left out** and the table has four (said in "As built").

- **Joining.** `"joins"` may name a group: `"joins": "wall"`. A thing joins the neighbours of its
  own group, so a wall runs on to walls and doors, never to a fence, and a fence never to a wall.
  `true` is the fences' group, as before.
- **The chest.** Its stats say `"use": "store"` and `"slots": 12`. A right click in play, facing
  it, opens the two lists every chest has (`StoreMenu`), which never take coins, keys, quest
  things, kits, the flask or water. Its contents are kept **by map and cell**. It can be taken up,
  or lifted by the hand, **only when empty** ("The chest still holds things. Empty it first."),
  as the shed's chests can only be pulled down empty.
- **The fire.** Its stats say `"use": "boil"` and a `light` marked `"always": true` and
  `"flickers": true`: it burns at every hour, its light breathes as the game's torches do and no
  more (one picture; nothing rises from it), and the look over the screen glows round it as round
  any flame, without moving. A right click in play, facing it, opens the hearth's conversation with
  the plain recipes only (boiling Ditch Water into Sweet Water, which is a recipe already): this is
  the stats' one line and a few lines of code that the chest's right click needs anyway. No dish
  is cooked at it: cooking stays at the hearth.
- **A use for Clay:** the Clay Wall. **For Scrap:** the Plate Wall, the door and the chest.
  Engine Wire and Lamp Glass get no use here; nothing in a camp wants them yet (N9's to use).
- **Nothing is ever set down with the mouse in play,** and no placeable is on the item bar: the
  new right clicks only open what stands there.

**Every new name, checked** (would someone who knows the games the user named think it was taken
from one of them?): Clay Wall, Plate Wall, Plank Door (plain descriptions of what they are made
of; flat pieces, not blocks; no); Field Chest (the game has a Storage Chest already; no); Watch
Fire (the valley's own: a fire kept through the night; two of those games call theirs by another
single word, which is why this is not that word; no). No screen is new: the chest's lists and the
hearth's conversation are the game's own. No grid to craft in, no cubes, no height.

## 3. What stands, and what can't be built on
- **What stands blocks at once,** as on the homestead (`terrain.is_occupied`): walls, the chest
  and the fire fill their cells; a door, like a gate, and everything that lies never do.
- **Dug earth may be built on** (both layers): it is flat ground.
- **Nothing is set down** on a cell where scrub, thorn, rubble, a stump, a branch or old timber
  stands ("Clear this first."), where anything else stands that is not his (a sign, a heap, a
  chest of the map's: "Nothing can stand there."), or, for a standing thing, where something lies
  to be picked up ("Something is there already.") or where the hero, a person, a monster, a
  critter or an animal is ("Someone is standing there.").
- **What comes back never comes back onto what he built.** Old timber and the map's own branches
  and stumps stand outside the zones (a test holds it), so nothing can be built where they return.
  As a second lock, a returning breakable whose cell has something lying or standing on it is
  left out as the map loads and is back on the first visit after the cell is free (what the
  meadow's grass does on his land since the Homestead's phase 3, made general).
- **Night monsters** rise at cells outside every zone (N5's nine; a test holds it), so none is
  ever walled into the cell where it lies by day.
- **Arrows and bats pass over what he builds,** as they pass over everything that only stands in
  a cell; walls stop those that walk. No monster's behaviour changes (section 10 of the pivot's
  plan), and none breaks or raids.

## 4. Nothing locks him in or out
N6's test holds that the whole zone walled up cuts off no cell outside it. What building adds:
- **He walls himself into a pocket.** Build mode opens wherever he stands, the ghost begins on the
  cell he faces and reaches every cell in view, and a right click takes a wall up. A test walls
  him into one cell, opens build mode, takes a wall up and walks out.
- **With a pack that can take no more of that wall,** the hand still moves it (nothing goes
  through the pack). A test does it.
- **Chests with things in them all round him** can't be lifted, but each can be opened and emptied
  (the Pack list drops a stack at his feet to make room). And **02:00 always takes him home**: the
  day's end wakes him by his bed whatever stands round him.
- **Arriving on a map** is always outside the zone (every way in and the two cells round it are
  kept clear; a test holds that no arrival cell is a zone cell). **A collapse wakes him at home.**
  **A save keeps his cell,** and build mode never sets a standing thing where he stands; as a last
  lock, an area that loads with something built in his cell puts him on the nearest free cell.
- **A monster may be walled in or out.** What it drops, and anything else lying behind a wall, is
  kept as every drop is and is there when he takes the wall up.

## 5. Drawing and performance
Today each standing thing is a node of its own in `Interactables`, with its own shadow, listening
to the clock; and many of the area's questions walk every child of `Interactables`.
- **Measured first** with the code as it stands, opened to zones: `tools/perf.gd`'s new spots
  `old_wood_500` (the Old Wood's zone with 500 things: 430 standing, 70 lying) and
  `old_wood_500_night`, against `old_wood` with nothing set down.
- **Then changed:** plain standing things (no light, no growing, no use: walls, doors, fences,
  gates, hedges, benches) are drawn **by row**: one node for each row of the map that has any, at
  that row's place among everything sorted by depth, drawing the row's shadows and then its
  pictures. **Nodes are kept only for what gives light, grows or is used** (lamp posts, saplings,
  chests, fires). What lies is drawn by one node, as now.
- **Lights:** `AreaLighting` shows at most `MAX_LIGHTS` (14), the widest first. A lit thing beyond
  that shows its burning picture and no engine light. A test holds it with twenty fires.
- **What must hold with 500 things** (the polish plan's numbers for the Old Wood: 84 draw calls,
  scripts 0.68 ms a frame, a load of 81 ms; frame times swing twofold on this laptop and are not
  what is compared): draw calls within 40 of the empty map, the scripts' time within 0.3 ms, the
  load under 120 ms (the polish plan's line for every outdoor area), a thing set down or taken up
  under 4 ms.
- **If a number can't be held,** a limit on things per map, in data
  (`zones.json` `"most_things"`), said in build mode in words ("This ground holds all it can.").
  The limit's machinery is built either way (N8's wide map will want it); its number is set from
  the measurements.

## 6. The save (still version 7)
- `land.<area>` gains **`"chests": { "x,y": [stacks] }`**, written only for a chest that holds
  something, read with a default. Nothing else is new: `lying` and `standing` were in every
  `Land` since N4.
- **A fixture written before this phase** (`tests/fixtures/saves/v7_before_building_in_the_zones.json`,
  by the game at commit 918a0d1: a yard, three buildings, hay, hens, the shed's chest and furnace,
  the farmhouse's chest, cells cleared and dug on two zone maps) loads with all it had; the
  homestead's own things read exactly as before.
- **Measured:** the size of a save with about 3,000 cells in `land`, and the time
  `SaveSystem.save_to_slot()` takes to write it and read it back, on a test slot.
- A chest's contents in a save where no chest stands in that cell are left out.

## 7. Words, help and a tip
- Build mode's words in a zone are its own, with the two new refusals and the chest's.
- Prompts: "Open the chest", "Use the fire".
- The fire's conversation: "The fire burns low and steady. What will you boil?"
- The help topic `building` gains a line on building in the wilds; one tip, `the_camp`, the first
  time he stands on a zone map carrying something to set down.

## 8. Art
Frames at the end of `gameplay/art/placed.png` (older frames never move): the Clay Wall's post and
its runs east, north and south, the Plank Door seen in a run across and in a run down, the Field
Chest, the Watch Fire, and the Plate Wall's four if it is kept. No icon in `items.png`: a
placeable's frame is its icon. PixelLab: the spares already paid for are looked at first
(`art/pixellab/wasteland-n3` to `-n6`); the budget is about 30 generations and never more than 70.
Every new picture is lifted, dusted and snapped onto the palette as N2 to N6 did, and logged.

## 9. Tools
- `tools/playtest.gd -- camp`: the South Field with the makings of walls, a door, a chest and a
  fire, and some of each made.
- `tools/perf.gd`: the spots above (a scenario may say `"fill"`, a count of things laid over the
  zone by script, through `GameState`; it saves nothing).
- `tools/capture.gd`: shots after 342 (build mode in a zone green and red, a walled camp with a
  door, the chest open, the fire by night, a camp on dug earth, the 500-thing field, the refusal
  off the zone).

## 10. Tests
New pure tests for `Placement` (the zone's reason and its place in the order, the join groups, a
thing's use, slots and light) and for whatever is new in `core/`; the save (the fixture, chests by
map and cell, a land that makes no sense); the world (each bullet of sections 1, 3 and 4; the row
nodes; the light budget; the limit). Then bugs planted one at a time in the new runtime code and
data, each put back.

## 11. Order of work
The fixture (done before this plan was written) -> this plan -> build mode opened to zones with
today's drawing -> the "before" measurement -> the new things as data with stand-in pictures ->
the chest and the fire in play -> the lock-in cases -> drawing by row -> the "after" measurement
and the limit -> the art -> tests and planted bugs -> tools and pictures -> documents -> commits.

## Not in this phase
A new map (N8); weapons (N9); settlements, the story, renaming places (N10); tunes and balance
(N11). Not in the pivot at all: roofed rooms off his land, monsters that break or raid, wear on
what is built, a carrying limit, height, layers.

---

# As built (2026-12-22)

**Every choice here is a working choice, not the user's approval, and theirs to change.** Seen in
tests and in capture shots (`docs/progress/wasteland/N7/`), and measured by `tools/perf.gd`; **not
played by hand by anyone.**

## What changed in play
- **B opens build mode on the South Field, the North Fields and the Old Wood,** as on his own land.
  A thing is set down only on a cell of the map's zone (the same cells the shovel digs); open
  ground the zone leaves out shows a red ghost and "This ground is kept clear."
- **Anywhere else** B still refuses, now with "You can only build on your own land or out in the
  wilds."
- **Everything that could be set down on the farm can be set down in a zone** (the fifteen):
  paths, floors, flower beds, fences, gates, hedges, benches, lamp posts, saplings. A lamp post he
  made burns there from dusk to dawn; a sapling grows there morning by morning.
- **Five new things,** made at the workbench's "Place" tab (its lines 10 to 14): the **Watch
  Fire**, the **Clay Wall**, the **Plank Door**, the **Plate Wall** and the **Field Chest**. They
  can be set down on his own land too.
  - **Walls** fill their cell at once and run on to each other and to doors (never to a fence).
  - **A door** stands in a run of wall and never stops him, or anything else.
  - **The Field Chest** keeps 12 stacks where it stands. Facing it, a right click opens the two
    lists every chest has, headed "Field Chest". It keeps what is in it through leaving the map
    and through a save. It can be taken up or moved only when empty ("The chest still holds
    things. Empty it first.").
  - **The Watch Fire** burns at every hour, its light breathing as a torch's does; one picture,
    nothing rising. Facing it, a right click asks "The fire burns low and steady. What will you
    boil?" and boils Ditch Water into Sweet Water, as the hearth does. It cooks no dish.
- **Buildings stay on his own land:** a kit chosen in a zone is red over every cell, "A building
  wants your own land." The animals and their pastures are as they were.
- **Dug earth is built on.** The shovel does not dig under what he has set down ("Clear this
  first."): it is taken up first.
- **Nothing is set down** where scrub, thorn, rubble or timber stands ("Clear this first."), where
  a thing lies to be picked up or a creature or the hero stands (for a thing that stands), or
  where the map's own things are.
- **A zone map holds 500 things.** At the limit the ghost is red: "This ground holds all it can.
  Take something up first." The hand still moves things. His own land has no limit.
- **Nothing locks him in.** Walled into one cell he opens build mode where he stands and takes a
  wall up (or, with a full pack, moves it with the hand). No way onto a map is a zone cell, so he
  never arrives inside a wall; a collapse and 02:00 take him home; and a save that somehow stood
  him inside something built puts him on the nearest free cell as it loads.
- **Monsters:** those that walk are stopped by walls, as he is; a monster may be walled in or
  out. What flies, an arrow and a sword's blow pass over a wall as over a fence. No monster breaks
  or raids. What a monster drops behind a wall lies there until he takes it.
- **One tip** (`the_camp`, the fifteenth), the first time he stands on a zone map carrying
  something to set down; the help's building page says build mode works out in the wilds.
- **On his own land nothing changed in play.** How its things are drawn changed (below); a test
  holds that what is shown after any run of changes is what a fresh load shows.

## Every new shown name and word, checked
Would someone who knows the games the user named think it was taken from one of them?

| Name or words | What it is | Verdict |
|---|---|---|
| Clay Wall, Plate Wall | flat wall pieces named for what they are made of; one cell, no height, nothing stacked | no |
| Plank Door | a door named for what it is made of | no |
| Field Chest | the game has a Storage Chest already; this one stands in the field | no |
| Watch Fire | the valley's own: a fire kept through the night. Chosen because it is not the single word two of those games use for theirs | no |
| "This ground holds all it can. Take something up first." | the limit | no |
| "You can only build on your own land or out in the wilds." | the old refusal, made true | no |
| "A building wants your own land." | a kit in a zone | no |
| "The chest still holds things. Empty it first." | a full chest lifted | no |
| "Open the chest", "Use the fire" | prompts | no |
| "The fire burns low and steady. What will you boil?" | the fire's question | no |

No screen is new. There is no grid to craft in, no cube, no block on a block, no roof.

## Every number set (all working choices)

**What each thing costs and makes** (workbench, "Place" tab):

| Thing | Order | Made from | Makes | Known | Stack |
|---|---|---|---|---|---|
| Watch Fire | 10 | 4 Stone, 3 Wood, 2 Fibre | 1 | from the first day | 20 |
| Clay Wall | 11 | 2 Clay, 1 Stone | 2 | once Clay is found | 198 |
| Plank Door | 12 | 3 Wood, 1 Scrap | 1 | once Clay is found | 40 |
| Plate Wall | 13 | 2 Scrap, 1 Wood | 2 | once Scrap is found | 198 |
| Field Chest | 14 | 6 Wood, 2 Scrap | 1 | once Scrap is found | 20 |

**The rest:**

| Number | Value | Where |
|---|---|---|
| Stacks a Field Chest keeps | 12 | the item's `slots` |
| Things a zone map holds, lying and standing together | 500 | `zones.json` `"most_things"` (0 means no limit) |
| Things his own land holds | no limit | as before |
| The Watch Fire's light | radius 30, strength 0.34, at (8, 9) of its cell, every hour, breathing | the item's `light` |
| What the fire boils | 1 Ditch Water into 1 Sweet Water (the hearth's recipe, unchanged) | `Cooking.plain()` |
| Engine lights an area shows | 14, as before | `AreaLighting.MAX_LIGHTS` |
| Tips | 15 (was 14) | `tips.json` |
| "Place" tab lines | 14 (was 9) | `data/crafting/` |
| `placed.png` frames | 42 (was 29) | `PlacedArt.FRAMES` |
| Palette | 278 colours (was 276) | `# camp:` |

No price was set: nobody sells or buys the five.

## Performance, before and after
`tools/perf.gd` on the Old Wood (the largest zone, 430 cells), the same 500 things laid by script
(`tools/camp_fill.gd`: 360 standing, 140 paths), on this laptop. "Before" is build mode opened to
zones with the homestead's drawing as it was (a node, a shadow and a clock listener for each
standing thing). Frame times swing on this machine; draw calls and node counts don't.

| | Nothing set down | 500 before | 500 after | 500 by night, before | 500 by night, after |
|---|---|---|---|---|---|
| Nodes | 292 | 652 | **347** | 666 | **361** |
| Draw calls | 101 | 1,158 | **128** | 1,169 | **146** |
| A frame | 2.98 ms | 7.6 ms | **2.96 ms** | 11.2 ms | **6.09 ms** |
| Scripts in a frame | 1.12 ms | 2.08 ms | **0.96 ms** | | **1.27 ms** |
| The map's load | 125 ms | 165 ms | **115 ms** | | **140 ms** |
| A thing set down | | 11.3 ms | **2.96 ms** (worst 4.25) | 12.1 ms | **3.17 ms** |
| The frame after it | | 132 ms | **9.3 ms** (worst 30.5) | 164 ms | **10.4 ms** |

(The empty map measured again with the new code: 294 nodes, 101 draw calls, a frame 2.93 ms,
scripts 1.04 ms, load 102 ms. The polish plan's figures for the Old Wood were 84 draw calls,
scripts 0.68 ms and a load of 81 ms, measured before the wasteland's scrub, rubble and ruins.)

**Against the plan's four lines, with 500 things:** draw calls within 40 of the empty map: **held
by day (27 more); by night 45 more** (the lit lamp posts' lights among them; the empty map was
not measured by night); scripts
within 0.3 ms: **held** (less than the empty map by day, 0.15 ms more by night); load under
120 ms: **held by day (115), not by night (140)**; a thing set down under 4 ms: **held** (the
worst single one 4.25).

**The worst case tried,** 120 Watch Fires, 20 lamp posts and 20 chests among 500 things, at 22:00
(`old_wood_fires`): 496 nodes, 14 engine lights, 146 draw calls, a frame 6.8 ms, **scripts
3.97 ms**, load 143 ms, a thing set down 2.7 ms, the frame after it 19.6 ms (worst 50). Every fire
keeps a node and works out its own flicker each frame, and the area gathers the lights each
frame. The frame is still well inside 16.7 ms; the scripts' line is not held in this case. It
costs 480 Stone, 360 Wood and 240 Fibre to build.

**The limit: 500 things a zone map,** the number measured. It is enough to wall or to pave the
whole of the largest zone once, not both.

## The save, measured
Still **version 7**. `scripts` in the shared notes: `measure_save.gd`, through `SaveSystem` on a
tool slot (947), emptied before and after.

| Save | Size | Written and read back to check | Loaded |
|---|---|---|---|
| A new game | 664 bytes | about 6 ms | about 2.5 ms |
| The three zones at their limits: 1,500 things, 1,080 cells dug or cleared, 30 chests of 12 stacks | 88.5 KB | 51.7 ms (worst 64.3) | 61.0 ms |
| The same, and 600 things on his own land (2,100 in all) | 107.5 KB | 64.8 ms (worst 71.0) | 70.0 ms (worst 93.6) |

Each read back the same as it was written. A save is written when he sleeps, travels or quits:
a twentieth of a second is not felt there.

The fixture `tests/fixtures/saves/v7_before_building_in_the_zones.json` (written by the game at
commit 918a0d1, before any of this) loads with all it had, and the farm shows as it did.

## In code
(`docs/TECH_DESIGN.md` section 33 has it in full.)
- **`Placement`** (pure): `site()` takes `zone` and `full`; the refusals in order are no land, not
  a placeable, no ground, the road, a doorstep, the field, off the zone, debris, the layer taken,
  a thing lying, someone there, the map full. `joins` may name a group; `use_of()`, `slots_of()`,
  `shines()` (a light that is `always`), `is_plain()`.
- **`GameState`**: `set_down()`, `take_up()`, `move_placed()` and `why_not_take_up()` work on any
  map with a land; `most_things()`, `is_land_full()`; `chest_key(area, cell)`
  (`land/<area>/<x>,<y>`), `chest_holds()`, `chest_name()`; saplings grow on every land.
- **`Land`** keeps a short journal of what changed (`serial()`, `touched_since()`), so what draws
  it does only the changed cell's work.
- **`ZoneRules.most_things()`**, from `data/rules/zones.json`.
- **Drawing:** `PlacedThings` rewritten. Plain standing things are drawn by one `PlacedRow` for
  each map row; every shadow below the first row by one `PlacedShadows`; what lies by rows too.
  A `PlacedThing` node only for what gives light, grows or is used.
- **`BuildMode`** asks `GameState.has_land()`, the zone, the limit, who stands there and what of
  the map stands there.
- **`AreaController`**: the chest's and the fire's right click and prompt; the shovel's refusal
  under what is built; what comes back left out where something is built; the step out of a wall
  as an area loads.
- **`StoreMenu`** is headed by the chest's name. **`Cooking.plain()`** gives the fire its list.
- **Data:** five items, five recipes, a tip, the help page, `most_things`; the schemas with them.

## What differs from the plan
- **The limit's words are longer** than the plan's ("This ground holds all it can. Take something
  up first."), so they say what to do.
- **The limit is set, not left open:** the plan set one only "if a number can't be held". Two
  were not held by night (draw calls by 5, the load by 20 ms), and the measure was made at 500,
  so 500 is the limit: nothing beyond it was measured.
- **The shovel refuses a cell with something set down on it.** The plan did not say; a test found
  he could dig under a laid path.
- **A fourth measuring spot,** `old_wood_fires`, for the worst lit case.
- **The filled scenarios lay 499 and the measure sets the 500th,** so the limit doesn't refuse it.
- **The Plate Wall was kept:** its pictures came from the same one call.
- **A field chest's lists are headed "Field Chest"** (the menu said "Storage Chest" for every
  chest; seen in the first pictures).
- **The help's building page was reworded whole** rather than given one more line: with a line
  more it ran out of its box (the test of that caught it).
- **A shadow is drawn before every row's things,** where each thing drew its own just before
  itself. A shadow lies inside its own cell, so nothing was seen to change; a thing in the map's
  first row still draws its own.
- **PixelLab:** 10 generations, not about 30.

## What fits badly
- **A sword's blow, an arrow and what flies pass over a wall,** as over a fence. A camp's wall
  keeps out the slimes and the Ram Engine's kind, not bats or an archer's arrow. To make a wall a
  wall of the map would change what arrows, blows and fliers do everywhere a thing stands: left
  for the user to ask for.
- **A door is always open to everyone:** monsters that walk come through it. It is a gap that
  looks like a door.
- **Nothing breaks or wears what he builds,** so the two walls differ only in look and makings.
- **Engine Wire and Lamp Glass have no use yet** (N9).
- **Many fires cost script time** (above): 120 fires are 3 ms a frame more.
- **By night a full map loads in 140 ms,** over the polish plan's 120.
- **The 500 limit is one number for every zone map.** A wide new map (N8) may want its own.
- **Old timber, branches and stumps stand outside the zones,** so the second lock (nothing comes
  back onto what he built) is reached only by a save from elsewhere; it is tested by laying the
  thing by hand.
- **The fire boils water anywhere,** so a camp by a ditch never wants for water. That is the
  point of it, and it makes the wilds easier than N4 left them.
- **A camp has no roof and no bed:** he can't sleep there. 02:00 still takes him home.
- **The Clay Wall and the door are learnt together** (on finding Clay), the Plate Wall and the
  chest together (on finding Scrap): two lessons, not five.
- **Nobody has built a camp by hand.**

## Tests
**1,920 tests pass headless** (1,865 before). 55 are new: `tests/world/camp_test.gd` (27: each bullet of the plan's sections 1, 3 and 4, the chest, the fire, the light budget with twenty fires, the limit, the tip and the help), `tests/world/placed_rows_test.gd` (6: the row nodes, the one shadow node, and a run of 260 seeded changes that must show what a fresh load shows), `tests/core/homestead/camp_placement_test.gd` (8), `tests/core/land/land_journal_test.gd` (6), `tests/autoload/camp_save_test.gd` (4: version 7, built things kept by map, a chest named where none stands, the fixture from before N7), `tests/art/camp_art_test.gd` (3) and one in `zone_rules_test.gd`. Nine older test files carry the new counts and words (`build_mode_test`, `placeables_test`, `plans_test`, `placement_test`, `crafting_chain_test`, `data_registry_test`, `tips_test`, `zone_rules_test`, `wasteland_palette_test`). `--import` and `--quit-after 30` are clean (the warning of leaked objects at exit was there before: 26 after N6, 23 now).

**Planted bugs: 109, one at a time, in the new runtime code and data, each put back; all 109 are caught.** (`wasteland-n7-scripts/plant_bugs.py`, its results beside it; run in four scratch copies of the project at once, since one bug takes over two minutes in the main tree.) At the first run of 107: 101 caught, 5 missed, and one run timed out (the help's bug had been given the whole `ui` folder; with the help's own tests it is caught). The five missed, each caught since by a new or stricter test:
- a thing could be set on what stands on the map (`test_nothing_is_set_down_where_a_thing_of_the_map_stands`, new);
- a monster lying low by day counted as someone standing there (the creature test, stricter);
- the step out of a wall could put him into a wall of the map (the save test, stricter);
- old timber came back under a wall (`test_what_comes_back_never_comes_back_onto_what_he_built`, new);
- the tip left out the Old Wood (the tip's test now tries every zone map).
Two bugs for the chest's heading were planted after it was added; both caught.

## PixelLab
One call, C1: 64 candidates at 16 px, N4's eight style pictures, no palette, **10 generations**.
Five used (Clay Wall 0, Plate Wall 17, Plank Door 20, Field Chest 31, Watch Fire 39), fitted by
`wasteland-n7-scripts/n7_build.py`. Balance 1,109 before, **1,099 after**; 260 of the pivot's 500
spent. No job failed. `art/pixellab/prompts.md` "Wasteland N7" and `docs/ASSETS.md` have it all.

## Every working choice
`docs/DECISIONS.md`, "The wasteland pivot, N7", lists each: where build mode opens; the reworded
refusal; all fifteen allowed in a zone; buildings and the herd on his own land; the five things
and that there are two walls; walls join walls and doors; a door never blocks; the chest's 12
stacks, kept by map and cell, moved only empty; the fire at every hour, boiling water and cooking
nothing; every cost, what unlocks each, every stack; Clay's and Scrap's uses; what blocks and what
passes over; the shovel under what is built; what comes back; the locks against being shut in;
monsters walled in or out; the drawing; the limit of 500 and its words; the save's fields; the
chest's heading; the help and the tip; the art.

## For the phases after
- **N8 (a new map).** For a map to be built on it needs: a zone mask in its sketch (`"zone"` in
  `build_maps.gd`) and its id in `zones.json`'s `"areas"`, which gives it a land of its own in the
  save with no new version. **Keep every way in, and two cells round it, out of the zone** (the
  test `no_way_in_and_no_waking...` reads every zone map and will hold a new one to it). **Stand
  night monsters, old timber and anything else that comes back outside the zone** (the test
  `monsters_and_what_comes_back...`). **Think about the limit:** `most_things` is one number for
  all zone maps; a map with a zone much over 430 cells wants either a number of its own (a few
  lines in `ZoneRules`) or a measure at its size with `tools/perf.gd` (add a spot with `"fill"`).
  Things are drawn by map row, so a wide map costs draw calls by its rows in view, not by its
  things. `AreaLighting.MAX_LIGHTS` (14) is shared with the map's own lights.
- **N9 (weapons):** Engine Wire and Lamp Glass are still without a use. If a weapon should break
  a wall, or a wall should stop an arrow, that is new behaviour (see "What fits badly").
- **N10 (settlements):** 59 spare candidates of C1 (doors, door frames, a plank wall, a rubble
  wall, cold fire rings, a crate). A settlement drawn on a zone map should keep its people's
  places off the zone: nothing is set down where a person stands ("Someone is standing there."),
  and a wall across a person's cell would shut them in.
- **N11 (ten scripted days):** `tools/play_days.gd` should, on one of its days in the wilds, make
  a Watch Fire and two Clay Walls at the workbench, carry them out, open build mode with the real
  B key and set them down with real clicks; boil Ditch Water at the fire and drink it; make a
  Field Chest once Scrap is found, put the day's finds in it and take them out another day; and
  report how many things stand at the end. It should try a wall across a slime's path. **The
  numbers to settle:** every cost in the table, the chest's 12 stacks, the limit of 500, and
  whether a fire out in the wilds makes thirst too easy.
- **The tools:** `tools/playtest.gd -- camp` (a half-made camp on the South Field, with the
  makings), `-- crowd` and `-- fires` (the Old Wood one short of full); `tools/perf.gd`'s spots
  `old_wood`, `old_wood_500`, `old_wood_500_night`, `old_wood_fires`; capture shots 343 to 358.
