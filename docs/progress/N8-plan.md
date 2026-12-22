# N8: one wide new map (the wasteland pivot)

The plan for the eighth phase of the wasteland pivot (`docs/progress/wasteland-pivot-plan.md`, the
N8 row: "a new stretch of the wastes about four screens big, almost all zone, with ruins to
search. Its plan lists its cells first"), written before anything was built on 2026-12-22. Built
on the user's words "finish all milestones" and "finish the game": **every choice below is a
working choice, not the user's approval, and theirs to change.** One map only: no second map, no
insides, no dungeon, and nothing of N9 (weapons), N10 (people, quests, story) or N11 (tunes,
help, balance).

## 1. The map, and where it joins
- **Id `ploughlands`, shown name "The Ploughlands".** Where the great ploughing engines stopped in
  their furrows, east of the village. 80 by 45 cells (two screens by two: 3,600 cells, three times
  a countryside map).
- **It joins Hearthvale at the village's south-east corner.** A new stretch of road, two cells wide,
  leaves the south road and runs east along rows 32 and 33 to the map's edge (cells 26..47, 32..33).
  Nothing stands there today: open ground south of the pond and of the east meadow's stairs. The
  village has no zone and no monsters, so no zone, monster or thing of an old map is touched. I
  looked at every other edge first: each either cut zone cells of an old map, met something that
  stands, or ran within sight of a Breaker.
  - In the village: the exit `EastRoad` at (47, 32), two cells tall, to `ploughlands` /
    `west_road`; the entry `east_road` at (46, 32), facing west; a road sign `EastSign` at (27, 31)
    where the new road leaves the south road.
  - On the new map: the exit `WestRoad` at (0, 21), two cells tall, to `village` / `east_road`;
    the entry `west_road` at (1, 21), facing east.
  - **The village is baked again** (`build_maps.gd -- village`) for the 44 road cells, and only for
    them: I check first that baking it with nothing changed leaves the scene as it is. Its
    reachable cells do not change in number (road for ground); tests that count its exits, entries
    or signs move by one each.
- **One way in.** The story, the quests and a day never need this map.
- **Tune:** `countryside` by day, the game's `night` by night (no tune of its own: N11).

## 2. Its cells
`.` ground kept clear, `#` zone, `w` dead scrub, `b` thorn, `r` rubble (all three on the zone),
`t` old timber, `=` road and tracks, `~` water, `+` the Lookout (one step up), `^` its stairs,
`S` stone wall, `U` fallen hut, `f` fence, `c` crate, cask or timber stack, `L` dead lamp post,
`E` dead watch engine, `H` a great hulk's foot, `h` a hulk searched, `u` a hut searched, `T` trunk,
`K` engine husk, `P` scrap heap, `o` pot, `!` the sign, `@` where he arrives, `1` Tamper,
`2` Lampmoth, `3` Breaker, `4` night moth, `5` night breaker.

```
    00000000001111111111222222222233333333334444444444555555555566666666667777777777
    01234567890123456789012345678901234567890123456789012345678901234567890123456789
 0  ................................................................................
 1  ................#######..........t...........................####.t.###########.
 2  ..........UUUU..#b#####.~~~~~~~~~~~~~~~~~~~~.................####...###########.
 3  ...UUUU...UUUU..#######.~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.#################w.
 4  ...UUUUc..UuUUc.#######...................~~~~~~~~~~~~~~~~~~...########b####....
 5  ...UuUU..T....f.#########################....................1.#############.E..
 6  ............1.f.############b############........####b######...#############....
 7  ...c..1...fffff.######################...........##############################.
 8  ..ffff..=.......######################.+++++++++.###############r##############.
 9  ........=.......#####w################.++E+++T++.############################...
10  ...####.=..###########################.+++++++++.############################.t.
11  ...####.=..###########################.++++3++++.##########b#################...
12  .t.####.=4.##...........##############.+++++++++.############################...
13  ...####.=..#r.SSSSSSSSS.##############.+++++++++.###########################....
14  .######.=.....S...S...S.b#############.....^^....###########################.E..
15  .######.=.HH..S.T.S.T.S.##################.=..##############################....
16  .######.=.....S.......S.##################.=.#w################################.
17  .######.=.....S.2...2.S.##########r#######.=.####################r#############.
18  .######.=.....So.....oS.##################.=.####...###...###...........r######.
19  ........=.....S.......S....###############.=.####.P.###.K...............#######.
20  ...!L...=...L............L.....###########.=.####.........L.............#######.
21  =@============================.###########.=.#####w.==========.HHHHHHHh.#######.
22  ==============================.###########.=.######.==========.hHHHHHHH.####....
23  ................=.....4.....==.####r######.=.#####..==..4...=...........####.E..
24  ....##########r.=.###.....P.==..##########.=.#####.L==......=.##############....
25  ....###########.=.#######...==L.#####...##.=.##.....==.####.=.######r##########.
26  ..P.###########.=.#########.==........L....=....L...==.####.=..##############w#.
27  ....###########.=.#########.==========================.#w##.=5.##############...
28  .########b#####.=.#########.==========================.####.=..##############.P.
29  .##############.=.w########.............=....4.........####.=.##########w####...
30  ...############.=.######b##############.=......#####w######.=.###############...
31  .t.####......##.=.###############w#####.=5.################.=.##############....
32  ...#b...~~~~....=.#####################.=..################.=.######r#######.E..
33  .####.~~~~~~~~..=.###############...###.=.....#############.=.##############....
34  .####.~~~~~~~~..=.###############.c.........K..############.=.###.........#####.
35  .####.~~~~~~~~===.###############....1.........############.=.........T.c.#####.
36  .####.~~~~~~~~....#########r######.....P...hH..############.=======.hH....##w...
37  .####.~~~~~~~~.1.#################..HhH........############...............###.t.
38  .####.~~~~~~~~...#################......1......#r################..3...HH.###...
39  .##w#..~~~~~...###################...........P.##################.K.......###...
40  .#####.......#####################.HH.K..HH.....################w.....2...##....
41  .##########..#####################............c.######w##############...####.E..
42  .##########...###############...#############...######...###################....
43  .##########.t.####r######w###.t.##w#######w##...######.t.###########w#######....
44  ................................................................................
```

- **The road** (two wide): in from the west at rows 21 and 22, south at columns 28 and 29, east along
  rows 27 and 28, north at columns 52 and 53, and east again to its end at column 61 before the Great
  Plough. **Tracks** (one wide) leave it for the far steading (column 8), the Sump (column 16), the
  Lookout (column 43), the breaking yard (column 40) and the dry tower (column 60, then row 36).
- **Water:** the Cut, a long ditch in two reaches along rows 2 to 4, and the Sump, a pond in the
  south-west. Both are Ditch Water to a flask, as every pond is. There is no well here.
- **Heights:** flat, but for the Lookout (39..47, 8..13), one step up, with stairs on its south side.
- **The zone:** every cell of plain level ground with plain level ground on all eight sides, none
  of them road or track, outside the yards kept clear (the steading, inside the waystation, round
  the Great Plough, the breaking yard, the dry tower) and the cells round everything that stands,
  with no ragged ends, **no strip one cell wide** (a rule of this map's own) and no patch under
  twelve cells. **1,847 cells, 51 % of the map**, against 968 on the three old maps together. The
  roadmap's "almost all zone" is not reached: the road and tracks with their verges, the yards, the
  water, the Lookout and the map's edge take the other half, and N6's rules are kept whole.
- **The promise holds by the way it is laid out:** every yard and every thing hangs off the road's
  verge, a track or the map's edge, so the zone walled up cuts off no cell outside it. A script
  checks it before the bake and a test after.
- The drawing was laid out by hand as rectangles and cells in a one-off script
  (`wasteland-n8-scripts/n8_map.py`, with the session's notes), which works out the zone by the
  rules above, checks the promise, and scatters the 39 pieces of scrub, thorn and rubble over the
  zone from a fixed seed. **Nothing is generated in the game:** what the script printed is fixed
  text in `tools/greybox/build_maps.gd`, changed by hand like any map.

## 3. What stands on it
| Place | Where | What |
|---|---|---|
| The west gate | (0..4, 20..22) | the way in, the sign "THE PLOUGHLANDS", the first dead lamp post |
| The lamp line | along the road | eight dead lamp posts (`lamps.json` lights only the village's) |
| The waystation | (14..22, 13..19) | roofless stone walls open to the south, two trunks, two pots, two Lampmoths |
| The far steading | (1..15, 1..9) | two fallen huts to search, what is left of a fence, a trunk, two Tampers |
| The Cut | rows 2..4 | the long ditch; a Tamper at its east end |
| The Lookout | (39..47, 8..13) | a rise with a dead watch engine, a trunk and a Breaker on top |
| The Watch Line | column 77 | five dead watch engines down the east edge |
| The Great Plough | (63..70, 21..22) | the map's landmark at the road's end: one great dead engine, searched at both ends |
| The breaking yard | (34..46, 34..41) | a digging wheel, a great gear, a split boiler and a crane; two heaps, two husks, two Tampers |
| The dry tower | (65..73, 34..40) | a water tower and a tank, both dry; a trunk, a husk, a Breaker, a Lampmoth |
| The Sump | (6..13, 32..39) | the pond; a Tamper on its bank |

- **To search (22):** 5 trunks, 4 engine husks, 6 scrap heaps (the heaps come back after three days,
  as everywhere), 2 fallen huts, and **5 great hulks, a new kind** (data and pictures only, section 5).
- **On the zone, cleared for good:** 18 dead scrub, 9 thorn, 12 rubble (the old maps have 6, 3 and 4).
  **Off the zone, back after their days:** 9 old timber, 2 pots.
- **By day (11):** 6 Tampers, 3 Lampmoths, 2 Breakers, each at a place of its own and none within a
  Breaker's sight of the road. **By night (6 more):** 4 night moths and 2 night breakers by the road
  and the tracks. All are today's kinds, all nodes in the scene, all off the zone with the cells
  round them. The night's rules strengthen the day's monsters as on every outdoor map.
- **Not here:** villagers, forage, critters, chests, pickups, heart pieces, quest things, doors,
  a well, anything of the story.
- **Sparser ground:** the scatter is half the old maps' (tufts 5 in a hundred cells, pebbles 2,
  rusted iron 1).

## 4. Every new name, checked
Asked of each: would someone who knows Fallout, Terraria or Minecraft think it was taken from one?
| New | What it is | Verdict |
|---|---|---|
| The Ploughlands | the map | no: a plain farming word. ("The Fallows" was dropped: too near one of the three names.) |
| the waystation, the far steading, the Cut, the Sump, the Lookout, the Watch Line, the breaking yard, the dry tower | places, named only in documents and tests (the sign names the map alone) | no: plain words |
| the Great Plough | the landmark; shown name of the hulk kind is "great hulk" | no: a farm engine, no vehicle to ride, no walking machine |
| great hulk (`hulk`) | the new kind of thing to search | no |
| digging wheel, great gear, split boiler, crane, water tower, tank | pictures of dead ironwork | no; **no tyres, no motor cars, no warning signs** are used from the spare pictures |
No new creature, item, money, screen or rule.

## 5. New data, code and pictures
- **`data/searchables/hulk.json`:** "great hulk", 4 picks, never returns, no picture of its own (it is
  searched on a solid cell of the hulk, as a fallen hut is); its table is the husk's, richer in
  scrap and wire. No new item.
- **`Hulk`** (`world/areas/hulk.gd`), the one new script: a picture taller and wider than a cell,
  standing in the scene's `Interactables` at its footprint's bottom-left cell and sorted by depth
  with the hero, as a dead watch engine is. It only shows: the cells under it are solid by the map.
  **`HulkArt`** (`world/tiles/hulk_art.gd`, pure) names each look's frame, size and footprint.
- **Pictures:** `world/tiles/hulks.png` (seven looks in 48 by 48 frames, from N3's spare
  candidates already paid for: R3 13, 14, 24, 25, 31, 36 and R4 13) and
  `world/tiles/great_plough.png` (**one PixelLab call**, 128 px, 4 candidates, 10 generations). Both
  lifted, dusted and snapped onto the palette as N2's and N3's were; a colour too far from the
  palette goes in a new block `# ploughlands:` before `# hud:`. `art/sheets.json` lists 37 PNGs.
  **About 10 to 20 generations in all; never more than 70.**
- **`ZoneRules.most_things(area)`:** a map may have a limit of its own
  (`zones.json`'s `"most_by_area"`), else the one number as before.
- **`zones.json`** names `ploughlands` fourth; the `the_camp` and shovel tips name it where they
  list the zone maps; the sign's words are `data/dialogue/sign_ploughlands.json`, and the village's
  `sign_east_road.json`.
- **Nothing on the screen shows the zone,** as on the old maps.
- **The save stays version 7.** `land.ploughlands` is written only once something is done there.
  A fixture written by the game before this phase (`v7_before_the_wide_map.json`, the hero standing
  in the village on what becomes the new road) loads with all it had.

## 6. The limit
The other zone maps hold 500 things each. This map has four times their zone, so the question is
how many it can hold. Measured with `tools/perf.gd` (new spots, a `"fill"` each) on the new map:
empty, and filled to 500, 1,000 and 1,500, by day and by night, with the load, one thing set
down, and the camera crossing the map; and the save with this map full (as N7's measure). **The
limit is the largest fill that keeps a frame under 4 ms of the 16.7 and a thing set down under
5 ms** (N7's 500 on the Old Wood cost 2.96 ms a frame); if even the empty map is too heavy, the map
shrinks. The number goes in `zones.json` as this map's own.

## 7. Tools and pictures
- `tools/playtest.gd -- ploughlands`: on the new road by the west gate with what a camp needs.
- `tools/capture.gd` shots from 359: the way in from both sides, the map by day and by night,
  each landmark, digging and a camp there.
- `tools/zone_picture.gd` for the zone tinted, and a picture of the whole map.
- All in `docs/progress/wasteland/N8/`.

## 8. Tests
- `tests/world/ploughlands_test.gd`: the map as section 2 draws it (size, road, water, the rise),
  everything reached from the way in, the way in and back from both sides, the landmarks and their
  hulks on solid cells, what is to be searched, the day's and the night's monsters, the dead lamps,
  the engines, the tune, no villagers or forage.
- `tests/world/zones_test.gd`: a fourth map held to every rule and to the promise (its counts its
  own), and the rule against one-cell strips for this map.
- The limit (`zone_rules_test.gd`, `camp_test.gd`), the fixture (`save_system` tests), `HulkArt`
  and the hulk kind's data, the village's new road, exit, entry and sign.
- Tests that count areas, exits, signs, searchables, monsters, lamps, engines, zone maps, sheets,
  shots or tips get the new numbers, each named in "As built".
- **Bugs planted one at a time** in the new code and data, as N6 and N7 did.

## 9. Order of work
1. This plan, and the fixture written by the game as it stands.
2. The village's road, exit, entry and sign; the new map's sketch, scene and bake; the zone rules.
3. The hulks' pictures and the Great Plough.
4. Tests; planted bugs.
5. Measures and the limit; the playtest scenario, the shots, the pictures.
6. The documents, the full test run, the commits, the hand-over note.

---

# As built (2026-12-22)

**Every choice here is a working choice, not the user's approval, and theirs to change.** Seen in
tests and in capture shots (`docs/progress/wasteland/N8/`), and measured by `tools/perf.gd`; **not
played by hand by anyone.**

## What changed in play
- **A road leaves Hearthvale to the east.** From the south road, by the pond, a new stretch of
  packed road runs east along rows 32 and 33 to the village's edge. A sign stands where it
  leaves the south road: "East: the Ploughlands. Nobody farms them now. Mind the road after
  dark." Nothing in the village moved; the road lies where open ground lay.
- **The Ploughlands.** At the road's end he steps onto a new map, four screens big (two by two):
  flat dry ground where the great ploughing engines stopped. The old road comes in by the west
  gate, bends south, east and north round the middle of the map and ends before **the Great
  Plough**, a dead engine eight cells long. Tracks leave the road for a far steading with two
  fallen huts, a roofless waystation, a rise with a dead watch engine on it (the Lookout), a
  breaking yard of dead ironwork, a dry water tower, and a pond (the Sump). A long ditch (the
  Cut) lies along the north, and five dead watch engines stand in a line down the east edge.
- **Twenty-two things to search,** the most on any map: five trunks, four engine husks, six scrap
  heaps (back after three days, as everywhere), two fallen huts, and **five great hulks**, a new
  kind: the Great Plough at both its ends, the digging wheel, the great gear and the dry tower. A
  hulk is searched once and never again; it gives four finds of scrap, wire, glass, coal and ore.
- **Half the map is his to dig, clear and build on:** 1,847 cells, nearly twice the three old
  countryside maps together (968). Thirty-nine pieces of dead scrub, thorn and rubble stand on
  it, cleared for good. Everything of N6 and N7 works there as on the old maps: the shovel, clay
  and stones, the camp's walls, door, chest and fire, the fifteen things of the farm.
- **It holds a thousand things** where an old map holds five hundred.
- **Monsters:** by day six Tampers, three Lampmoths and two Breakers, each at a place of its own
  (the steading, the waystation, the Lookout, the breaking yard, the dry tower, the Sump, the
  Cut's east end), none by the way in. By night four night moths and two night breakers more, by
  the road and the tracks. All are kinds the game had.
- **Water:** the Cut and the Sump fill the can and the flask with Ditch Water. There is no well.
- **By night** the tune is the game's `night`; by day `countryside`. Its eight lamp posts are dead.
- **Nobody lives there,** and no quest, favour or line of the story sends him there. Nothing
  grows to gather, and there is no chest, key, heart piece or door.
- **Nothing else in the game changed:** no price, no cost, no rule, no timing, no monster's
  numbers, no save version.

## Every new shown name and word, checked
Would someone who knows the games the user named think it was taken from one?
| Shown | Where | Verdict |
|---|---|---|
| "The Ploughlands" | the corner box, both signs | no: a plain farming word |
| "THE PLOUGHLANDS. The great ploughs stopped in their furrows. East: the road's end. West: Hearthvale." | the sign at the west gate | no |
| "East: the Ploughlands. Nobody farms them now. Mind the road after dark." | the village's new sign | no |
| "great hulk" | the hulk kind's name in data (the search's words use the game's own lines) | no |
The places' names (the waystation, the far steading, the Cut, the Sump, the Lookout, the Watch
Line, the breaking yard, the dry tower, the Great Plough) are in documents, tests and tools only;
nothing on the screen says them. The pictures are dead farm and yard ironwork: a plough, a wheel
with teeth, a gear, a boiler, a crane, a water tower, a tank. **No tyres, motor cars, warning
signs, bunkers, numbers on doors or walking machines.** No new creature, item, money, screen,
rule or tune.

## Every number set (all working choices)
| What | Number |
|---|---|
| The map | 80 by 45 cells (3,600); an old countryside map is 40 by 30 |
| The zone | 1,847 cells in 5 pieces (930, 392, 324, 155 and 46), 51 % of the map |
| Road and tracks | 213 cells (148 of road, two wide) |
| Water | 131 cells (the Cut 74, the Sump 57) |
| The Lookout | 9 by 6 cells, one step up, stairs two wide on its south side |
| To search | 22: trunk 5, husk 4, heap 6, hut 2, hulk 5 |
| A great hulk | 4 picks, never comes back; scrap 2 to 5 (weight 6), wire 1 to 3 (4), glass 1 to 2 (2), coal 1 to 2 (1), copper ore 1 to 2 (1), iron ore 1 (1) |
| On the zone, for good | dead scrub 18, thorn 9, rubble 12 |
| Off the zone, back after their days | old timber 9, pots 2 |
| By day | Tamper 6, Lampmoth 3, Breaker 2 |
| By night, more | night moth 4, night breaker 2 |
| Dead lamp posts | 8 |
| Dead watch engines | 6 (five on the Watch Line, one on the Lookout) |
| Great hulks standing | 8 (the Great Plough and seven others), on 31 solid cells |
| **The limit** | **1,000 things, lying and standing together** (`zones.json`'s `"most_by_area"`); the old maps keep 500 |
| Ground details | half the old maps' scatter (tufts 5 in a hundred cells, pebbles 2, rusted iron 1) |
| The village's new road | 44 cells (26..47, 32..33) |

## Performance, before and after
Measured by `tools/perf.gd` on this machine (medians; the worst frame in brackets), the game at
3x in a window. "Before" is an old zone map as N7 left it, measured again in the same run.

| Place | Load | Frame | Scripts | Draw calls | A thing set down | The frame after |
|---|---|---|---|---|---|---|
| Old Wood, empty, noon | 108 ms | 2.77 ms | 0.98 ms | 101 | | |
| Old Wood, 500 things, noon | | 3.34 ms | | 128 | 3.08 ms (4.89) | 9.2 ms (29) |
| **Ploughlands, empty, noon** | **211 ms** | **2.50 ms** | 0.73 ms | 77 | | |
| Ploughlands, empty, 22:00 | 213 ms | 2.96 ms | 0.87 ms | 83 | | |
| Ploughlands, 500 things, noon | 248 ms | 2.70 ms | | | 6.12 ms (7.69) | 12.2 ms (30) |
| **Ploughlands, 1,000 things, noon** | **244 ms** | **3.02 ms** | 1.04 ms | 75 | 6.61 ms (11.7) | 16.2 ms (59) |
| **Ploughlands, 1,000 things, 22:00** | **268 ms** | **3.72 ms** | 1.66 ms | 83 | 6.57 ms (7.4) | 18.8 ms (44) |
| Ploughlands, 1,500 things, noon | 298 ms | 3.08 ms | 1.10 ms | 83 | 9.11 ms (10.3) | 21.8 ms (47) |
| Ploughlands, 1,500 things, 22:00 | 307 ms | 5.00 ms | 2.20 ms | 89 | 9.13 ms | 24.0 ms (52) |
| Ploughlands, 1,000 with 240 fires, 22:00 | 278 ms | 10.8 ms | 6.6 ms | | 5.6 ms | 38 ms (60) |

**The camera taken across the whole map** (corner to corner, the hero placed along a line):
empty 2.47 ms a frame by day (worst 5.1) and 2.72 by night (worst 6.7); with 1,000 things 3.00 by
day (worst 5.8) and 4.12 by night (worst 9.9); with 1,500 by night 4.83 (worst 11.5). No frame
of a crossing went over the 16.7 ms a picture has.

**The limit is 1,000.** The plan's rule was the largest fill that keeps a frame under 4 ms and
a thing set down under 5 ms.
- **The frame's line is held at 1,000** (3.0 ms by day, 3.7 by night) **and not at 1,500** (5.0
  by night). That set the number.
- **The set-down's line is not held at any fill on this map:** setting a thing down costs about
  6.1 to 6.6 ms here, whether 500 or 1,000 things lie there, against 3.1 ms on the Old Wood.
  Things are drawn by map row, a change draws its row and the two beside it again, and this
  map's rows are twice as wide. It is one frame, once, as a thing is set down; the frame after
  is 16 to 19 ms at 1,000 (one picture's time), and worse at times (59 ms once). A person
  setting things down one click at a time would see, at the worst, one picture held a moment.
  Not put right here: it is N7's drawing, and changing it is no part of a map (see "For the
  phases after").
- **The load is 211 ms empty and 244 to 268 ms full,** against 108 ms for the Old Wood and the
  polish plan's line of 120 ms for an outdoor map. The map has three times the cells, and the
  ground's shading and its details are worked out for every cell as it loads (62 ms each). The
  map was **not shrunk**: a fifth of a second as he steps through the gate, once, under the
  fade. Theirs to change: a smaller map would load sooner (by my reckoning, not measured,
  one of 60 by 34 in about 120 ms) and would hold about half the zone.
- **Many fires cost more than many walls:** 240 Watch Fires among 1,000 things take 6.6 ms of
  script a frame at night (10.8 ms a frame in all, still under 16.7). Twenty fires, as N7
  measured, cost nothing to speak of. Nobody builds 240 fires; nothing stops it.

## The save, measured
Slot 944 (a test slot, emptied after), by `wasteland-n8-scripts/measure_save.gd`:
| What is saved | Size | Written and checked | Read |
|---|---|---|---|
| A new game | 0.6 KB | 4.4 ms | 1.7 ms |
| The three old zones full (1,500 things, 1,080 cells dug or cleared, 30 chests) | 86.4 KB | 44 ms (worst 54) | 47 ms (worst 61) |
| **And the Ploughlands full (1,000 things there, 639 cells dug or cleared, 10 chests, 22 searched)** | **136.8 KB** | **64 ms (worst 67)** | **73 ms (worst 84)** |
| And 600 things on his own land (3,100 in all) | 157.8 KB | 77 ms (worst 85) | 85 ms (worst 91) |
Each read back the same as written. The Ploughlands full add 50 KB and 20 ms to a save. A save
is written when a day ends, on "Save" and on leaving: a twelfth of a second at the very worst.
**The save is still version 7:** the map's part is `land.ploughlands`, in the shape N6 and N7
gave every zone map, written only once something is done there. The fixture
`tests/fixtures/saves/v7_before_the_wide_map.json`, written by the game as it stood before this
phase with the hero standing on what is now the new road, loads with all it had, saves back the
same, and its hero walks east into the Ploughlands.

## In code
- **`tools/greybox/build_maps.gd`:** the map `ploughlands` (blocks, the Lookout, the water, the
  walls, the props, its sketch of marks and its zone), and one line in the village: the road's
  block `[26, 32, 22, 2, 0, "path"]`. Both baked; the village's bake changed its 44 road cells
  and nothing else of its tiles (it also wrote the scene's hand-added nodes in another order).
- **`world/areas/ploughlands/ploughlands.tscn`:** the baked scene, with its exit, entry, sign,
  22 searchables, 17 monsters and 8 hulks added as nodes.
- **`world/areas/village/village.tscn`:** `EastRoad` (47, 32..33), `EastSign` (27, 31), the entry
  `east_road` (46, 32) facing west.
- **`Hulk`** (`world/areas/hulk.gd`) and **`HulkArt`** (`world/tiles/hulk_art.gd`, pure): the one
  new script and its table of pictures. A hulk only shows; the map makes its cells solid.
- **`ZoneRules.most_things(area)`** and `zones.json`'s **`"most_by_area"`**: a map may hold a
  number of its own, else `"most_things"` as before. `GameState.most_things(area)` passes the
  map; `ZoneRules.problems()` reports a limit that is no number or names a map with no zone.
  `docs/data/rules.schema.json` and the example file have it.
- **Data:** `data/searchables/hulk.json`; `data/dialogue/sign_ploughlands.json` and
  `sign_east_road.json`; `zones.json` names `ploughlands`; the tip `the_camp` shows there too.
- **Tools:** `tools/playtest.gd -- ploughlands` (on the road by the west gate with a camp's
  makings), `plough_full` and `plough_fires` (for the measures); `tools/perf.gd` has five spots
  for the map and a new measure, the camera crossing a map (a scenario's `"cross"`);
  `tools/camp_fill.gd` keeps its share of standing things at a bigger limit; `tools/capture.gd`
  shots 359 to 380; `tools/zone_picture.gd` knows the map and writes it plain too.
- **Pictures:** `world/tiles/hulks.png`, `world/tiles/great_plough.png`; `art/sheets.json` lists
  37 PNGs. The palette did not change (278).

## What differs from the plan
- **The Great Plough stands on two rows, not three** (63..70, 21..22): the picture PixelLab drew
  is 72 high, and a third solid row would have been bare ground he could not walk on.
- **No colour joined the palette:** every pixel of the new pictures lay within reach of a colour
  already there, so there is no `# ploughlands:` block.
- **The limit's second line is not held** (a thing set down under 5 ms); see above. The number
  was set by the frame's line alone.
- **The plan's 500, 1,000 and 1,500 were measured, and the limit is the middle one.** The spots
  for 500 and 1,500 were taken out of the tools again; the three kept are the empty map, the
  full one and the full one with fires.
- **The shovel's tip was left alone:** it names no maps. Only `the_camp` lists the zone maps.
- **The fixture's test is a suite of its own** (`tests/autoload/wide_map_save_test.gd`), not in
  the save system's.
- **The village's bake wrote more than the road:** the same tiles but for the 44 cells, yet the
  scene's text lists N4's hand-added nodes in another order and gained an empty `zone_rows`.
  Nothing in play reads either; the village's tests pass as they were.

## What fits badly
- **"Almost all zone" is half.** The roadmap's words are not met: 51 % of the map is zone. The
  road and tracks with their verges, the yards, the water, the Lookout and the edge take the
  rest, because N6's rules (a zone cell has plain level ground on all eight sides; no way in,
  road or thing near it) were kept whole. More zone would mean fewer landmarks or looser rules.
- **A thing set down costs twice what it does on an old map,** and the map loads in twice the
  time. Both come from its size. Neither was put right.
- **The furrows are not drawn.** The sign says the ploughs stopped in their furrows, and the
  ground is the same dry earth as everywhere: no furrow tile was made (it would be a new ground
  tile over half a map, and N2's ground is one look). The name carries it alone.
- **The fallen huts are the marsh's huts,** with their straw roofs: the brightest things on a
  dusty map.
- **The waystation's walls are the old ruin's stone,** mossy and greener than anything else
  there; no dry wall was drawn for it.
- **The hulks cast no shadow of their own** and are not lit differently at night; a hulk is one
  still picture.
- **A hulk's search has no picture of its own:** he faces the hulk and searches, as at a fallen
  hut; nothing on the hulk shows it has been searched, as nothing does on a hut.
- **Nothing walks there but what the game had:** no Ram Engine (the Cragboar's new look), since
  the plan kept monsters "modest" and a charger on open ground was never tried.
- **The map is quiet by day.** Eleven monsters on 3,600 cells is a third of an old map's
  crowding. It suits a place to build; it may feel empty to walk.
- **The way there is long:** from his farmhouse it is the lane, the village square, the south
  road and the road east, before the map's own length.
- **One way in** means a camp at the far end is three screens from the gate.
- **Nobody has walked it by hand.**

## Tests
**1,959 tests pass headless** (1,920 before). 39 are new: `tests/world/ploughlands_test.gd` (24:
the map's size, name and tunes; the road and the tracks cell for cell; the water, and the can
filled at the Sump; the Lookout and its stairs; every open cell reached from the way in and no
ground shut away; the village's road east, its exit and entry; the way back; both signs and
their words; the eight hulks on their cells, hiding nothing that matters; the five searched
once and never again, and what they give; the 22 things to search; the monsters by day and by
night; the dead lamps; the engines; nobody living there; the scrub, thorn, rubble and timber;
digging; a camp built and saved; the limit of a thousand and its words; the tip),
`tests/art/hulks_art_test.gd` (6: the sheet's seven frames on the palette, with no green and no
half-clear pixel, each on its foot; the plough's picture; the list of art; `HulkArt`'s frames,
offsets and cells; a `Hulk` node's cells), `tests/autoload/wide_map_save_test.gd` (4: the save
is still version 7 and a new game writes nothing of the map; what is done there reads back; the
fixture from before N8 loads with all it had and saves back the same; its hero walks east from
the new road into the Ploughlands and builds), three more in `tests/world/zones_test.gd` (the
fourth map held to every rule of N6's, its zone half the map and more than the old three
together, and the zone walled up cutting nothing off) and two more in
`tests/core/land/zone_rules_test.gd` (a map's own limit; the game's own numbers).

**Older tests that carry new numbers:** `tests/core/scavenge/scavenge_test.gd` (five kinds of
searchable thing, `hulk` among them), `tests/world/detail_test.gd` (the new map's size in its
list of areas: 29 area folders), `tests/world/doors_test.gd` (the map in its list of areas; 44
exits, the village's road east both ways), `tests/art/art_sheets_test.gd` (37 sheets),
`tests/core/land/zone_rules_test.gd` and `tests/world/zones_test.gd` (four zone maps),
`tests/world/camp_test.gd` (four zone maps; the limit read for the map it fills). No test of
the village, of the old zone maps or of the save had to change.

**Planted bugs: 91, one at a time, in the new runtime code, data and scenes, each put back; all
91 are caught.** (`wasteland-n8-scripts/plant_bugs.py`, its results beside it; run in four
scratch copies of the project at once, deleted afterwards.) In `HulkArt` and `Hulk` 18, in
`ZoneRules` and `GameState` 10, in the data 21 (the zone rules, the hulk's table, the tip, the
signs, the list of art), in the map's scene 33 (its name, tune and id, the way back, where he
arrives, the sign, hulks moved or gone, things to search moved or changed, monsters changed,
moved onto the zone or beside the way in, zone cells added and taken away) and in the village's
scene 9 (the exit, the entry, the sign). At the first run 87 were caught and **4 missed, each
caught since by a stricter test:** a hulk giving one scrap, a hulk giving mostly glass (the
test now holds every amount and weight of its table), and each sign losing its second line (the
test now holds each sign's whole words). **Not planted, because no test can see them:** the
baker's data for the map (it shows in tests only through the baked scene, which the scene's
bugs stand for) and the tools.

## PixelLab
The spares already paid for were looked at first: N3's two calls of larger things (80
candidates) held seven pieces fit to stand as great hulks, used as they are. **One call** was made for the
Great Plough, which no spare held: P1, four candidates at 128 px, one style picture made of
eight of N3's raw pieces, no palette, **10 generations**. One used (candidate 0); the other
three are spares. Fitted by `wasteland-n8-scripts/n8_build.py`. Balance 1,099 before, **1,089
after**; 270 of the pivot's 500 spent. No job failed. `art/pixellab/prompts.md` "Wasteland N8"
and `docs/ASSETS.md` have it all.

## Every working choice
`docs/DECISIONS.md`, "The wasteland pivot, N8", lists each: the id and the name; the join at
the village's south-east corner and that the village was baked again; one way in; the size
kept though it loads slowly; the zone at half and N6's rules kept whole; the rule against
strips one cell wide; what stands there and where; the hulks as a new kind to search and as
pictures; seven spare pictures and one call; no furrow tile; the monsters' kinds, numbers and
places; no well, forage, people or chests; half the scatter; the tunes; the limit of 1,000 and
how it was set; the signs' words; the save's shape; the tools.

## For the phases after
- **N9 (weapons).** The Ploughlands are the place a scavenged weapon's parts would come from:
  the hulk kind's table is data (`data/searchables/hulk.json`), and Engine Wire and Lamp Glass,
  still without a use, are what a hulk gives most after scrap. The Lookout is the one high
  ground on a zone map with a Breaker on it: a place to try a thrown or shot weapon uphill.
- **N10 (settlements and the story).** The map has no people and no part in any quest, by
  choice: it is open for a second settlement, a camp of scavengers or the story's far end. Where
  to put people: the waystation (walled on three sides, off the zone), the far steading (two
  huts and a fence), and the yard round the Great Plough. **Keep people's cells off the zone**
  (the zone test holds a new node to that). The homestead is still "Your farm". Spares: P1's
  candidates 1 to 3 (a tilted, half-sunk plough is the best of them) and what N3's and N7's
  calls left. If the story wants a second way in (from the South Field's east edge, say), the
  map's west edge has room north and south of the gate; the test of the ways in reads the scene.
- **N11 (tunes, help, ten days, the numbers).** The map plays `countryside` and `night`: it
  wants a tune of its own if any map does. `tools/play_days.gd` never goes there; a day of its
  ten should walk the road east, search the Great Plough and the breaking yard, and build a
  fire by the Sump. The help's pages do not name the map. **Numbers to settle:** the limit of
  1,000; whether a hulk should give 4 finds; whether 22 things to search on one map make scrap
  too easy to come by (the rest of the game has 24 on seven maps); the night's six.
  **The drawing of what is set down** could be made cheaper on a wide map by cutting each row
  into halves (a change to `PlacedRow`, N7's code): it should bring a set-down back to about
  what an old map's costs (not tried) and is the one thing that would let the limit rise.
- **Capture and perf:** shots end at 380. `tools/perf.gd`'s spots `ploughlands`,
  `ploughlands_night`, `ploughlands_full`, `ploughlands_full_night` and `ploughlands_fires`
  measure the map again after any change to the drawing.
