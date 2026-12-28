# N4: thirst and scarcity (the wasteland pivot)

Phase N4 of `docs/progress/wasteland-pivot-plan.md` (sections 4.1, 4.2 points 5 and 6, 4.4). The first
phase of the pivot that changes play: N1 to N3 were pictures and a few words.

**Every choice here is a working choice** taken on the user's words "finish all milestones"
(2026-12-16) and "finish the game" (2026-12-22), **not the user's approval, and theirs to change.**
Every new number is in data, gentle to start with, and listed in one table at the end ("As built").
No number that exists today changes (energy's costs and its bar, prices, crops, the day's length).

## 1. What is built

### 1.1 The save: version 7, in a place of its own
- **Where:** the new game's saves are in `user://saves/wasteland/` (the folder the game has always
  used, `%APPDATA%/Godot/app_userdata/Hearthvale/`, is not renamed). Every slot the game and its tools
  use is there: 1, 900, 901, 956, 957 and the tests' own. `SaveSystem.SAVE_DIR` is that folder;
  `SaveSystem.save_dir` is the folder in use, which a test may point elsewhere.
- **The cosy save** (`user://saves/slot_1.json`, its `.backup.json` and its `.json.tmp`) **is never
  written, moved or removed.** Two guards: the game no longer names that folder for any slot, and
  `SaveSystem` refuses to write, move or remove any file that lies directly in the cosy game's
  folder (`SaveSystem.cosy_dir`, `SaveFiles.is_kept_apart()`). A test plants three stand-in files in a
  folder of its own and saves, saves again, loads, erases and quits beside them, then with the save
  folder pointed straight at them: the three files are the same bytes afterwards.
- **The title** offers only the new game's saves (it reads the new folder and nothing else).
- **Version 7.** A save gains:

```json
{ "version": 7, "game": "wasteland",
  "thirst": 82.5, "ate": true,
  "searched": { "south_field/17,8": 3 },
  "shops": { "day": 3, "bought": { "tilda": { "bread": 2 } } },
  "land": { "homestead": { "cleared": ["3,4"], "lying": { "30,12": "path_stone" },
                           "standing": { "33,12": { "item": "fence", "age": 0 } } } },
  "homestead": { "buildings": {}, "hay": 0, "animals": [], "furnaces": {}, "chests": {} } }
```

  - `game`: the mark that this is a wasteland save.
  - `thirst`: the thirst bar. `ate`: whether he has eaten today.
  - `searched`: place ("area/x,y") to the day it was searched.
  - `shops`: what was bought today of each ware with a daily limit (forgotten at the next morning).
  - **`land`** in its final shape: a record for each map he can change, of which only the homestead
    exists yet. The homestead's cleared, lying and standing cells move there; `homestead` keeps what
    only it has (buildings, hay, animals, the rooms' furnaces and chests). N6 adds `dug` and more maps,
    N7 more kinds of thing: fields read with defaults.
- **6 to 7:** `SaveSystem._v6_to_v7()` moves the three cell layers under `land.homestead`, marks the
  save, and gives it a full thirst bar, a hero who has eaten, nothing searched and nothing bought. A
  test loads both real version 6 fixtures and finds every cell where it was. The older migrations and
  their tests stay.
- **In memory:** a new pure class `Land` (`core/land/`) keeps a map's three cell layers; `Homestead`
  holds one (`homestead().land`) and its own methods go through it, so nothing that asks the homestead
  changes. The 22 places that ask "is this his land?" and a `Land` for each zone map are N6's.

### 1.2 Thirst
- **The rules** are `data/rules/thirst.json`, read by `ThirstRules` (`core/thirst/`, pure, with unit
  tests). `GameState.thirst` is the bar: full when he has drunk, running down
  - with the day, while the clock runs (so not in the keep, the crypt, the cellar or the cistern, in
    a conversation or a menu),
  - with work: every point of energy he spends takes a little water with it,
  - and a night's sleep takes a little.
- **Thirsty** (under a line) everything that costs energy costs more; **parched** (at nothing) more
  still. **Thirst never costs hearts and never kills.** `GameState.energy_cost()` carries it, and
  sprinting asks the same factor.
- **The flask** (the item `flask`, of a type of its own: carried, never on the item bar, never
  dropped, never in a chest) lies in the farmhouse with the tools, at (3, 7). It holds a few drinks
  of two kinds, which are items as the can's water is:
  - **Sweet Water** (`sweet_water`), fit to drink, from a well.
  - **Ditch Water** (`ditch_water`), from a pond, a stream or the marsh: **it must be boiled.**
- **A right click facing water** (after everything else a right click does):
  - at a **well** (the village's, and the Well on his land once built) he drinks his fill and fills
    the flask with Sweet Water; any Ditch Water in it is poured out first;
  - at **any other water** the flask's room is filled with Ditch Water; with no flask he is told the
    water is foul and wants boiling.
- **Drinking:** R (the new action `drink`; a pad's right trigger) drinks one Sweet Water; the Tab
  menu's Food list shows both waters, and a click drinks or says why not.
- **Boiling** is a recipe at the hearth, known from the start: one Ditch Water makes one Sweet Water.
  It is no practice at cooking (a recipe may say `"plain": true`).
- **Some food quenches a little** (a food's `stats` may say `thirst`): milk, the two teas, the soup
  and the two stews.
- **The HUD:** a short blue bar under the energy bar, drawn in code as the energy bar is
  (`ThirstBar`), pale when he is thirsty; a line of words when he becomes thirsty and when parched.

### 1.3 Searching
- **A thing to search** is a `Searchable` node in an area's `Interactables` (`kind`, and where it
  stands). Faced, the prompt says "Search the ..."; a right click searches it. What it gives is
  rolled from its kind's table **from the save's own number (the mine's), the day and the place**
  (`Scavenge.roll()`, pure, `core/scavenge/`), so a test can know it. Everything found is given the
  way a reward is (`GameState.give_item()`): what a full pack can't take lies at his feet.
- **Kinds are data** (`data/searchables/<kind>.json`: its name, how many picks, its table, whether it
  comes back and after how many days, its picture). Four kinds:

| Kind | Shown as | Comes back | Mostly gives |
|---|---|---|---|
| `crate` | a patched crate | never | bread, arrows, chits, a little scrap, fibre, a bomb |
| `heap` | a scrap heap | after 3 days | scrap, wire, glass, stone, wood |
| `husk` | an engine husk (a fallen engine's casing) | never | more scrap, wire, glass, coal, copper ore |
| `hut` | no picture of its own (the fallen hut's wall) | never | a crate's things, and the marsh's |

- **What has been searched** is `GameState.searched` (place to day), asked through
  `GameState.is_searched()` and changed through `GameState.search()`.
- **Collision:** one on open ground fills its cell, as a chest does; one on a prop or a wall that is
  solid already adds nothing. A test walls each one's cell and finds that every way in and out of its
  map, and everything that could be reached before, is still reached.
- **Where they stand** (18):

| Area | Kind and cell |
|---|---|
| The ruin's cellar | crate (1, 23), heap (13, 23), crate (13, 12) |
| The cistern | crate (16, 23) (the hidden room), heap (28, 12) |
| Willowmere | hut (17, 12) (the fallen hut's front wall, faced from (17, 13)), heap (16, 23) |
| Hearthvale | crate (5, 13) and heap (12, 12): the locked cottage's yard |
| The South Field | husk (17, 8) by the dead watch engine, crate (28, 19) in the ruin, heap (22, 25) |
| The North Fields | crate (5, 19) in the old pen, husk (25, 9) by the engine, heap (30, 14) |
| The Old Wood | crate (14, 4) under the keep's wall, husk (25, 11) by the engine, heap (6, 10) |

- **Three new materials:** **Scrap** (`scrap`), **Engine Wire** (`wire`) and **Lamp Glass**
  (`glass`). Nothing uses them until N6, N7 and N9; Tilda does not buy them.

### 1.4 Lean shops, and the coin's name
- **A ware may say `"daily"`**: how many deals of it can be made a day. A shop may say
  `"seeds_daily"` for each of its seeds. `Shop` says "Sold out until tomorrow." and the list shows
  what is left; `GameState` counts and forgets at each morning. Prices are untouched.
- **The coin is a chit.** The id stays `coin`; the item is shown as "Chit", and every word on the
  screen that said coin says chit. *Why this name:* a chit is a small stamped token of payment. The
  engine yards paid a day's work in brass chits; nobody can stamp new ones, so the old ones still
  pass from hand to hand. It is a made thing of payment, not found rubbish used as money, which keeps
  it clear of bottle tops and the like; and it is as long as "coin", so no box on the screen needs to
  grow.

### 1.5 Food that is needed
One rule: **a night's sleep after a day with nothing eaten gives back only part of his energy**
(`energy.json`, `"sleep": { "unfed_share": ... }`). The area tells him as he wakes. A drink is not
food. A collapse and staying up cost what they did.

### 1.6 What goes with it
- The controls hint names R; one tip for thirst, one for the flask, one for searching; a "How to
  play" topic, "Water and searching". (The rest of the help is reworded in N11.)
- `tools/playtest.gd`: every scenario's hero carries a full flask; two new scenarios (`thirst`,
  `search`). `tools/capture.gd`: shots of what is new. `tools/play_days.gd`: the hero drinks at the
  well and from his flask, boils at the hearth and eats, so its days still run.
- Sounds baked by `tools/audio/make_audio.gd`: `drink` and `search`.

## 2. The numbers (all working choices)
The table is at the end of "As built". In short: a bar of 100; about half a bar gone in a whole day
of standing about, and a hard day's work about a third more; thirsty under 30 (energy costs a
quarter more), parched at nothing (half more); a drink gives 35; a flask of 4; an unfed night gives
back three quarters; a heap comes back after 3 days; Tilda's wares one to four deals a day each.

## 3. Art
PixelLab, about 10 generations (one sheet of 16 px candidates, as N3's R2 was): a flask, scrap, wire,
glass and two waters as item icons, and a crate, a heap and a husk, each whole and searched. N3's
spares are used where one fits. Each picture is lifted, dusted and snapped onto the palette as it
stands (`onto_dust.py`); icons at the end of `items.png`; a new sheet `gameplay/art/searchables.png`
in `art/sheets.json`; every call in `art/pixellab/prompts.md`, every picture in `docs/ASSETS.md`.
The thirst bar and its drop are drawn in code, in colours already on the palette.

## 4. Every new name, thing and screen, checked
The question: would someone who knows Fallout, Terraria or Minecraft think this was taken from one?

| New | Verdict |
|---|---|
| A thirst bar under the energy bar | A plain bar with a drop. No dial, no wrist screen, no row of icons. Ours |
| The flask | An everyday word and thing. Ours |
| **Sweet Water**, **Ditch Water** | The first game named has its own names for clean and unclean water; these are neither. Country words of our own |
| Boiling at the hearth | A line of the hearth's own list, as every dish is. No new screen |
| Things to search: a patched crate, a scrap heap, an **engine husk**, the fallen hut | Searched with one click, and what was found is said in a line of words. **No list or grid of a container's contents.** Ours |
| **Scrap**, **Engine Wire**, **Lamp Glass** | "Scrap" is the plan's own word; the other two are named for our engines and our lamp lines rather than left as bare "wire" and "glass" |
| **Chit**, the money | Not bottle tops or anything found: a stamped token of payment. No named game uses the word for money. Ours |
| "Sold out until tomorrow." | Plain words |
| The empty-stomach rule | No bar, no icon: one line of words in the morning |
| The save folder `wasteland` | Never shown |
| The sounds `drink` and `search` | Made in code |

Nothing in N4 is an atomic war, a numbered shelter, a wrist computer, a walking suit, a world of
cubes, a crafting grid or a slowed-time aiming screen.

## 5. Tests that will move, and new ones
- **Moved with their rule:** every test that reads a save's version (6 becomes 7) or the homestead's
  cells in a save (now under `land.homestead`); the test of where slot 1 is on the disk; tests that
  hold a full bar after any night (now after a day he ate); tests that hold endless stock; every
  expected word with "coin" in it; counts of items, recipes, rule sets, tips, help topics, capture
  shots, sounds, pictures listed in `art/sheets.json`, the energy rules' fields.
- **New:** `ThirstRules`, `Land`, `Scavenge`, the shop's limits, the migration from both version 6
  fixtures, the cosy save untouched, thirst in play (the flask, the wells, the pond, boiling, R, the
  bar, costs when thirsty), searching in play (each kind, a full pack, coming back, the walled-cell
  test for all 18), the unfed night, the HUD and the help.
- New tests are checked by planting bugs in the runtime code and seeing them fail.

## 6. Order of work
1. The save: its place, the guard, version 7, `Land`, the migration. Commit.
2. Thirst, the flask, the unfed night. 3. Searching and the three materials. 4. The shop's limits and
   the chit. Commit. 5. The HUD, the help, the tools, the sounds, the pictures. 6. Capture shots,
   the documents, the hand-over note. Commit.

## As built (2026-12-22)

Built on the user's words "finish all milestones" and "finish the game": **every choice a working
choice, not the user's approval, and theirs to change.** All tests pass (1,788; 1,729 before).
Seen in capture shots (`docs/progress/wasteland/N4/`), in the tests and in a trial of
`tools/play_days.gd`; **not played by hand.**

### What is new in play
- **Thirst.** A short blue bar under the energy bar. The day runs it down (while the clock runs),
  work runs it down (with every point of energy spent) and a night takes a little. Under 30 he is
  thirsty: the bar turns red, he is told once, and everything that costs energy costs a quarter
  more; at nothing he is parched and it costs half more. **Thirst never takes a heart, never ends a
  day and never kills.**
- **The flask** lies in the farmhouse at (3, 7), west of the axe. It holds four drinks. A right
  click at a well (the village's; his own Well once it stands) drinks his fill and fills it with
  Sweet Water; at a pond, a stream or the marsh it takes Ditch Water, which is never drunk: the
  hearth boils it, one for one ("Sweet Water (1 Ditch Water)", known from the start, no practice at
  cooking). **R drinks** from the flask (a pad's right trigger); the Tab menu's Food list shows both
  waters. Milk, the two teas, the soup and the two stews quench a little.
- **Searching.** Eighteen things to search on seven maps: old trunks, scrap heaps, engine husks and
  the fallen hut in Willowmere. A right click searches; what is found is said in a line and the
  first of it held up; a full pack finds the rest at his feet. Trunks, husks and the hut are
  searched once in a game; a scrap heap is worth another look after three mornings. One not yet
  searched has a small glint; searched, it is duller. Three new materials: **Scrap**, **Engine
  Wire** and **Lamp Glass**. Nothing uses them yet and Tilda does not buy them.
- **Lean shops.** Tilda has only so much a day of each ware (the table below); her list says how
  many are left and "sold out", and a deal past that is refused with "Sold out until tomorrow."
  Her shelves are full again each morning. No price changed. Farmer Oda's stall has no limits.
- **The coin is a chit.** Every word on the screen that said coin says chit, and its icon is a
  square stamped brass token. The id is still `coin`.
- **Food that is needed.** A night's sleep after a day with nothing eaten gives back three quarters
  of the bar (225 of 300), and the morning says "You went to bed hungry, and wake less than
  rested." A drink is not food. A collapse and staying up cost what they did.
- **The save is version 7, in a folder of its own** (`user://saves/wasteland/`). The cosy game's
  save in `user://saves/` is never written, moved or removed: `SaveSystem` refuses any such act on
  a file lying directly in that folder, and a test holds it (in a folder of the test's own). The
  title offers only the new game's saves. A version 6 save put in the new folder loads (both
  fixtures are tested), with its cleared, lying and standing cells under `land.homestead`.
- **Help:** the controls hint ends "R: drink"; three tips (the flask, thirsty, something to search
  close by); an eighth "How to play" topic, "Water, food and searching".

### The numbers (every one a working choice)

| What | Value | Where |
|---|---|---|
| A full thirst bar | 100 | `data/rules/thirst.json` `maximum` |
| Thirst lost in an hour of the day | 2.5 (50 in a whole day of 20 hours) | `per_hour` |
| Thirst lost for each point of energy spent | 0.15 (a full bar of 300 energy spent: 45) | `per_energy` |
| Thirst lost in a night | 10 | `night` |
| Thirsty under | 30 | `thirsty.below` |
| Energy costs while thirsty | x1.25 | `thirsty.cost` |
| Energy costs while parched (the bar empty) | x1.5 | `parched.cost` |
| Drinks the flask holds, both waters together | 4 | `flask` |
| A Sweet Water gives | 35 | `data/items/items.json`, `sweet_water` `thirst` |
| Milk gives | 20 | `milk` `thirst` |
| Cherry Blossom Tea, Ember Tea give | 25 each | their `thirst` |
| Mushroom Soup, Vegetable Stew, Marsh Stew give | 15 each | their `thirst` |
| Boiling | 1 Ditch Water makes 1 Sweet Water | `data/recipes/boiled_water.json` |
| A night with nothing eaten gives back | 0.75 of the bar (225) | `data/rules/energy.json` `sleep.unfed_share` |
| Tilda's arrows (10 a deal) | 2 deals a day | `data/shops/tilda.json` `daily` |
| Tilda's bombs (3 a deal) | 1 | the same |
| Tilda's bread | 2 | the same |
| Tilda's fibre (5 a deal) | 2 | the same |
| Tilda's hedges | 4 | the same |
| Tilda's flower beds | 2 of each colour | the same |
| Tilda's oak saplings, cherry saplings | 2, 1 | the same |
| Tilda's seeds | 6 of each crop | `seeds_daily` |
| Tilda's pickaxe | no limit (he can only carry one) | no `daily` |
| An old trunk | 2 picks, never again: bread (weight 3), 5 arrows (2), 3 to 8 chits (3), 1 or 2 scrap (4), 2 or 3 fibre (2), a bomb (1), a lamp glass (1), 1 or 2 turnip seeds (1) | `data/searchables/trunk.json` |
| A scrap heap | 2 picks, again after 3 mornings: 1 to 3 scrap (5), an engine wire (2), a lamp glass (1), 1 or 2 stone (2), 1 or 2 wood (2) | `heap.json` |
| An engine husk | 3 picks, never again: 2 to 4 scrap (5), 1 or 2 wire (3), 1 or 2 glass (2), a coal (1), 1 or 2 copper ore (1) | `husk.json` |
| The fallen hut | 3 picks, never again: 1 or 2 cattail roots (2), 2 to 4 fibre (3), 1 to 3 wood (3), a glass (2), 1 or 2 scrap (3), 4 to 10 chits (2) | `hut.json` |
| Scrap, Engine Wire, Lamp Glass stack to | 100, 60, 60 | `items.json` |
| A thing to search is "close by" for its tip within | 3 cells | `AreaController.NEAR_CELLS` (code) |

No number that existed changed: every energy cost, the bar of 300, every price, the crops and the
day's length are as they were.

### What differs from the plan above
- **The crate is an old trunk** (`trunk`, "old trunk"): the game already has crates as plain props
  that hold nothing, and a searchable had to look unlike them. Where the tables above say "crate",
  an old trunk stands.
- **Three stand a cell or two from where the plan put them,** because a Decor tile lay there
  (`tests/world/decor_test.gd` forbids one under anything he uses): the South Field's heap at
  (23, 25), the North Fields' trunk at (3, 19), the Old Wood's husk at (23, 11).
- **The pickaxe has no daily limit.** He can only ever carry one, and with a limit a second try
  was refused as "sold out" before the truer "you have no room".
- **The thirst bar turns the energy bar's red when he is thirsty,** not pale: one meaning for one
  colour on the HUD.
- **The searching tip waits until one is within three cells** (a new check for tips, `near`), not
  for the first map that has one: shown on arrival it crowded the map's own first tips.
- **The help topic is "Water, food and searching"**, since the unfed night and the lean shelves
  needed a line somewhere.
- **The test of "blocks no way"** does not wall the cell and flood the whole map twice: for each
  of the eighteen it checks that the open cells round it still reach one another without it, that
  it can be faced from a cell he can stand in, that nothing else is in its cell and that no way in
  arrives on it.
- **`tools/play_days.gd` does not boil.** It picks up the flask, drinks from it on the way, stops
  at the village's well when the flask or the hero runs dry, and eats before bed if he has not
  eaten. Boiling at the hearth is played by the tests.
- **A playtest argument, `thirst=<n>`,** beside `energy=<n>`.
- **The things to search are one cell each** (16 px), not the 32 px pictures first fitted: the
  capture shots showed a trunk as big as the well beside the hero. The pictures are this phase's
  own candidates (I1's 44, 45, 49, 50 and 51), and the sheet has five frames: the trunk, the trunk
  open and empty, the heap, the heap picked over, the husk. A searched husk is dimmed.
- **The Tab menu's box is 60 px wider:** "Mushroom Soup x20 (+35 energy, +half a heart, +15 water)"
  ran out of the old one. A test holds every food's line inside it.
- **A fix in the title that is not N4's own** (`TitleScreen._keep_area_of()`): with a save made in
  the village, the title read the village plainly while its own background read of the same scene
  was still running, and the two could wait on each other for ever. It was a race from before N4
  that the UI tests, run alone, now lost every time. The title takes the scene from its own
  background read (`scene_at()`); a test holds it.

### What fits badly, or was not done
- **Nobody has played it.** Whether 2.5 an hour and a flask of four feel like a need or a chore is
  for a hand to say; the numbers are gentle on purpose and N11 settles them.
- **Only one clean well a new game can reach:** the village's. The homestead has a pond (foul) until
  the Well is built. That makes the Well worth building, but a day on the farm or in the quarry
  runs on the flask.
- **The clock does not run in the keep, the crypt, the cellar or the cistern, so the day's thirst
  stops there too;** work there still dries him.
- **Scrap, wire and glass do nothing yet** (N6, N7 and N9 use them), and cannot be sold. A player
  will carry them for a while without a use.
- **Tilda's limits are per ware, not by what she "has in":** she never says why. Her words are
  N10's to change.
- **Words not changed:** the villagers, quests, help and tips still speak of the cosy game apart
  from "chit" for "coin" (N10 and N11). Developer error messages still say "coins".
- **The chit on the HUD's corner box** is the same icon everywhere, 16 px: at that size the stamp
  is a few pixels.
- **The PixelLab object is still marked "review"** on the account (nothing selected or dismissed).
- **The ten days of `tools/play_days.gd` were not played in full** with thirst (40 minutes): a
  two-day trial at four times speed was run. In it he took the flask, drank and filled it at the
  village's well on his way through, went to bed on day 1 with nothing eaten (he had no food and
  5 chits) and woke with 225; on day 2 he bought bread, drank once from the flask, ate before bed
  and woke with 300. Thirst stood at 75 and 71 at bedtime: a morning in the quarry and the walk
  cost about a quarter of the bar.

### What N5 and N6 need to know
- **N5 (people and nights):** nothing here is in its way. Thirst does not strengthen or weaken a
  monster. If dead lamps come, a searchable's glint is drawn in code and needs no light.
- **N6 (zones: gather and dig):**
  - `Land` (`core/land/land.gd`) is the record of one map's changed ground; only the homestead has
    one (`GameState.homestead().land`). Give each zone map one, saved under `land.<area>`; add
    `dug` to it as a field read with a default. The save needs no new version for that.
  - `GameState.to_dict()` writes `land` from the homestead only; `from_dict()` reads
    `land.homestead`. Both want a loop over the maps that have a `Land`.
  - **A zone's mask must leave out every searchable's cell** and the cells beside it that he
    searches from (the table above, with the three moved), or digging could wall one in.
  - Scrap heaps that come back (N6's gathering) can be `Searchable`s of kind `heap`, or a kind of
    their own: a kind is a file in `data/searchables/`, and a frame of `searchables.png` if it has a
    look of its own.
  - PixelLab's I1 has spares for it: two shovels (candidates 54 and 55), three small heaps and
    three husks at 16 px.
- **N11 (the numbers):** the table above is the list to settle; a fall in a fight still costs what
  it did.
