# Villagers who walk about (plan)

The user's request, 2026-11-29: "make all npcs that are not in houses walk around".

Three steps, each stopped for review with before-and-after shots or films: **W1 the wander** (the
rule and the node, with today's pictures), **W2 the five figures** (PixelLab characters made from
their pictures, shown as stills), **W3 walking and turning** (their walks in play). Nothing else
changes: no conversation, favour, friendship, price, hour or map. The indoor villagers stay where
they stand.

## What the user has decided

Asked on 2026-11-29; each answer was the recommended one:

- **WV-1 "Four-way walking":** each outdoor villager becomes a PixelLab character made from their
  own picture, with a walk facing down, up and to the side (east is the west mirrored) and a
  standing frame each way, so they also turn to face the hero when spoken to. About 8 generations
  each, about 40 for five, under 90 with retries (the balance on 2026-11-29: 1,545 until
  2026-12-28). Shown as stills first.
- **WV-2 "All five":** everyone out of doors wanders. Farmer Oda and Old Henrik on a short leash,
  so Oda stays by her stall and Henrik on his boards.
- **WV-3 "About 3 cells":** a small patch round where each stands now.

## Who is where today

Out of doors (these wander):

| Node | Area | Figure | Conversation | Cell | Reach |
|---|---|---|---|---|---|
| `Pip` | `village` | `pip` (the default) | `pip` | (27, 24) | 3 |
| `GuardRolf` | `village` | `rolf` | `guard_rolf` | (35, 5) | 3 |
| `FarmerOda` | `village` | `oda` | `farmer_oda` | (15, 31), beside her stall (16..18, 30..31) | 2 |
| `ShepherdEdda` | `north_fields` | `edda` | `shepherd_edda` | (25, 21) | 3 |
| `OldHenrik` | `willowmere` | `henrik` | `old_henrik` | (18, 13), before his hut | 2 |

Indoors (these stay put, as they are): `Bram` in `elder_house`, `Tilda` in `shop`, `Wenna` in
`weaver_house`. The homestead has no villagers. Animals and critters already move
(`AnimalMotion`, `CritterMotion`) and don't change.

## How a villager wanders

- **Their patch.** As the area loads, each wandering villager's patch is worked out once: the cells
  within their reach of where they stand (a square, `reach` cells each way), joined to that cell by
  steps up, down, left and right, at the same height (no stairs or ledges), and none of these:
  solid, water, a pit, a cell something stands in as the area loads (signs, the stall, forage
  spots, breakables that fill a cell, chests), the cell of a way out or a door, the doorstep below
  a door, an entry the hero arrives on. Where they stand is always in it.
- **Their pace.** They walk a cell at a time, up, down, left or right, at about 24 px a second (the
  hero walks at 72): two thirds of a second a cell. A walk is one to three cells to a cell of the
  patch, by the shortest way through it; then a pause of two to six seconds. Each starts with a
  pause, so a villager just arrived is where the scene puts them.
- **Never through anything.** Before a step they claim the next cell (the area marks it occupied)
  and keep the one they leave until they are in; then it is freed. A step into a cell that is
  occupied now (a drop lying, a pushed block, anyone), into the hero's cell or the cell before him,
  is not taken: the walk ends there and they pause. The hero can't walk through them, as now.
- **They hold still** while the hero stands within a cell of them (a square round each cell they
  hold), while a conversation, a menu or build mode is open, or while the clock is stopped. A
  step already begun is finished first, so they always come to rest in a cell.
- **No state kept.** Where a villager is is not saved: they stand where the scene puts them each
  time an area loads, as animals take a new cell each load.

## Talking while they move

- They are found as now: by the cell in front of the hero (`talkable_in_front()`,
  `Talkable.covers()`); while stepping they cover both cells they hold.
- Since they hold still when he comes near, he talks to someone standing. Spoken to, they turn to
  face him (from W3; until then the front picture shows) and stay turned a few seconds after the
  conversation ends, then go on.

## At 20:00 and 06:00

- At 20:00 they go home as now (`Villager.present`, `Hours.villagers_out()`), from wherever they
  stand, and every cell they hold is freed. Nobody leaves in the middle of a conversation, as now.
- At 06:00 they are back where the scene puts them, unless the hero stands there (as now: they wait
  until he moves).

## What collides with what

- A villager fills the cell they stand in (and while stepping, both), as now: the hero is stopped
  by them; monsters, critters and pushed blocks by the terrain's occupied cells, as now.
- They are stopped by the terrain (solid, water, heights, occupied cells), by their patch and by
  the hero. Animals and critters neither block nor are blocked by them (critters walk by the
  terrain, so a chicken goes round a villager as round anything).
- Nothing here changes timing, hits or the hero's collisions.

## Pure logic and the thin node

- **`Wander`** (`core/villagers/wander.gd`, `RefCounted`, pure): made from the home cell, the patch,
  the pace and a random number generator. `step(delta, blocked, hold)` moves it; it answers
  `position`, `cell()`, `held_cells()`, `facing`, `is_walking()`, and `face_toward(cell)`.
  `Wander.patch(home, reach, can_stand)` is the flood fill. The numbers (pace, pauses, the walk's
  length) are constants on it, decided here.
- **Unit tests** (`tests/core/villagers/wander_test.gd`): it never leaves its patch; never enters a
  blocked cell or the hero's; claims the next cell before it enters and frees the last after;
  finishes a step before it holds; comes to rest in a cell; goes round a blocked cell by its patch;
  faces the way it walks and turns to a cell it is told to; is the same walk for the same seed. And
  the patch: within reach, joined, never on a door, a way out, water or another height.
- **`Villager`** gets `@export var reach: int = 0` (0 stands still: the indoor three), set in the
  five scenes. Given the terrain (`set_terrain()`, which the area already calls), it makes its
  `Wander`, steps it in `_process`, draws from it, and tells the area which cells it holds (a
  signal); the area marks them in the terrain, as it does for blocks. `cell()` is the cell it
  stands in, or is leaving while it steps.
- **Area tests** (`tests/world/wandering_villagers_test.gd`): each of the five wanders in its patch
  over a minute of frames and never stands on a door, a way out or the hero; the indoor three never
  move; one near the hero holds still and is talked to; at 20:00 every cell they hold is freed.

### Tests and tools that must still pass

Most tests find a villager by `cell()` and stand the hero before them, so they hold still; on
loading, each is where the scene puts them (`oda_stall_test.gd` asserts (15, 31)). `tools/capture.gd`
places the hero beside them. `tools/play_days.gd` walks to Oda by her node: it aims at her cell as
she stands when he sets out, and again when he is close. Any test that awaits frames with the hero
far away and then reads a villager's cell is put right in W1.

## The pictures (W2, W3)

- **W2, the five figures.** Each outdoor villager's standing picture (their 16x32 frame of
  `villager.png`, laid in a 32x32 canvas, as phase B made the goblin) as the reference of a
  PixelLab `create_character` v3, 24 px, low top-down, with the words of their picture (H5's) and
  the style sentence: four directions, 2 generations each, about 10. Fitted onto the master palette
  by script, as every picture is. **Shown to the user as stills** beside today's pictures, in the
  village: their word decides whether the new front replaces today's (it should, or the walk and
  the standing front won't match) and whether any is made again.
- **W3, walking and turning.** Each approved character walks (`animate_character` v3, phase A's
  walk words, south, north, west, 6 frames: 3 generations each, about 15); east is the west
  mirrored. A new sheet, `gameplay/art/villager_walk.png` (32x32 frames, feet at (16, 24) as the
  hero's, one row a figure: a walk each way and a standing frame up and to the side), listed in
  `art/sheets.json` with the flash row the sheets of `gameplay/art/` have, its colours from the
  palette (any new colours added after the cat hero's, with a comment line), every call logged in
  `art/pixellab/prompts.md` and its source in `docs/ASSETS.md`. `villager.png` keeps its 24 frames
  in their order; the five fronts are replaced in place if the user chose so in W2. The walk's
  frame follows the distance walked; standing, the front breathes and blinks as now, the other
  facings stand still. A villager spoken to turns to the hero.
- Budget: about 25 generations without retries, a cap of 90.

## Steps

1. **W1 the wander.** `Wander` and its tests, the node and the area, the five scenes' `reach`, the
   area tests; today's front picture slides with a small bob while walking. Films of each of the
   five (`tools/capture.gd ... film` or a new shot). Stop for review.
2. **W2 the five figures.** Five characters, fitted, shown as stills. Stop for the user's pick.
3. **W3 walking and turning.** The walks, the sheet, the node drawing them, turning to the hero,
   the art tests; films before and after. Stop for review.

Each step: all tests pass (`--continue`), new logic has tests, the work is committed, then a short
summary with pictures. Push or merge only when asked.

## Out of scope

Indoor villagers moving; villagers walking between areas or to their homes; schedules by the hour;
new conversations; animals or critters changing; any change to the maps.
