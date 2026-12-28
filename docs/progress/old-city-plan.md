# The old city and the Hollows

**The user's request (2026-12-28), word for word:** "i want the game to be very similiar to fallout so
the dungeons are vaults and the buildings are from an old city suprise me".

Before it they asked for a study of Fallout 4, and read it. "Suprise me" is taken as: make the choices,
don't ask. **So every choice below is a working choice, not the user's approval, and theirs to change.**
What they did ask for, in so many words, is: dungeons that are sealed underground shelters, buildings of
an old city, and a game that feels close to Fallout.

Concept pictures (what the look aims at; not in the game):
`art/pixellab/old-city/concepts/street.png`, `hollow_door.png`, `garden_hollow.png`.

## 1. What changes, in short

- **The valley was a city.** Hearthvale is the last lit street of an old brick city, not a farming
  village: tenements with flat tar roofs, boarded shop fronts, cobbles, tram rails, a dead tram.
- **The dungeons are Hollows:** steel shelters the city dug under itself. When the engines stopped,
  people went down and the round doors were shut. Nobody knows what became of most of them.
- **The surprise: the game's own name.** One Hollow is on no list. Its doors are the size of a cat.
  It is **the Tabby Hollow**, and it is where the hero comes from (step 5).

## 2. Near to Fallout, and still its own game

The user wants it very similar, and it is near in what matters: a dead city, sealed shelters each with
a story of its own, searching, scrap that becomes something, a warm light in a ruined place. **What is
someone else's stays out,** so the game can always be shown and shared as the user's own:

| Theirs, never used | Ours |
|---|---|
| The name of their shelters and the company behind them; numbered shelters | **Hollows**, each with a name and no number |
| A door shaped like a cog | A round, smooth plug door with a hand wheel and **two amber lamps like eyes** |
| Blue and yellow suits, the smiling mascot, the wrist computer | Copper stripes, a painted cat's face, notes on paper |
| Atomic war, radiation, the 1950s | The engines stopped; trams, brick, brass and gas lamps, about 1920 |
| Their creatures, groups, drinks, money and places | The seven monsters, the gleaners and chits, as they are |

**The word "vault" is not shown on the screen**: people in the game say "Hollow". It is the one place this
plan reads the user's words loosely (they said "vaults"); the thing itself is what they asked for.

**A rule of `CLAUDE.md` is changed by the user's word:** "numbered shelters ... in any form" was on the
list of things never made. Shelters are in now; numbers on them are still out. The rest of that list
stands.

## 3. The four Hollows of today's dungeons

Ids, scenes, rooms, puzzles, monsters, numbers, flags and saves stay exactly as they are.

| Id | Shown name now | Shown name | What it was for | What went wrong (told in its notes) |
|---|---|---|---|---|
| `ruin_cellar` | Ruin Cellar | **The Doorstep Hollow** | the small one, for whoever came late | they waited for one more family, with the door open |
| `cistern` | The Cistern | **The Water Hollow** | the city's drinking water | the pumps were engines too |
| `keep` | The Old Keep | **The Watch Hollow** | the wrights and their watch engines | the Iron Vigil still guards an empty house, and lets nobody out |
| `crypt` | The Chapel Crypt | **The Quiet Hollow** | under the chapel, for the old and the sick | the lamps went out one by one: the Pall |

Aldric, the four flames, the Vigil and the Pall (N10's story) stand as they are: the Quiet Hollow is
where he bound it.

## 4. The steps

Each ends with all tests green, a commit, before-and-after pictures and its "As built" here.

### Step 1: the old city, by picture (the whole village at once)
As N3 did it: atlas cells repainted **in place**, so no collision, reach, timing, map or save changes.
- **Roofs:** clay, slate and thatch become three flat city roofs with brick or stone parapets: tar with
  a hatch, grey felt with a vent, rusted sheet. Nine pieces each that must join.
- **Walls:** the stone ground floor becomes boarded shop fronts and brick; the timbered upper floor
  becomes brick with sash windows and a piece of fire stair. **The window glass stays where
  `WindowGlow` lights it** (`tests/art/ruins_art_test.gd`).
- **The chapel:** soot-dark city stone, still a chapel.
- **Ground:** the path is cobbles, worn; the dry earth stays outside the city, so the countryside is
  what the city's edge has turned back into.
- **Props in their cells:** the lamp post is a bent iron street lamp (still lit at night); the well a
  street pump; crates, casks, bales and logs become bins, a milk crate, a stack of bricks, planks; the
  fences iron railings; the washing line stays; chimneys as stacks and a water tank.
- **Rooms:** cracked tile and boards, peeling wallpaper on the back wall, furniture of a flat.
- **The farm's own buildings** (coop, barn, shed, silo) stay as they are: he builds those himself.

### Step 2: the Hollows, by picture and by name
- **Tiles in place:** `dungeon_wall`, `dungeon_floor`, `pillar`, `ledge`, `stairway`, the pit and the
  pieces of `relief.png` that stand on them: riveted green-grey steel, floor plates with a worn copper
  stripe, pipe columns, a grating for a ledge, steel steps, a broken floor for a pit.
- **Doors:** the locked door, the bars and the boss door as steel doors; **the boss door is the round
  door with two eyes**, dead while locked and lit amber once its key is his. In code where they are
  drawn in code (`PixelGrade.INK`), for show only: when each opens does not change.
- **Things in rooms:** torches become shelter lamps (the lighting puzzles and their seconds as they
  are), pots become tins and jars, chests steel lockers, push blocks crates on runners, crystals
  signal lamps, plates floor switches. Any of these that reads worse than it does now stays.
- **The names in section 3,** and every sign, plaque, quest line, tip and help page that says keep,
  crypt, cellar or cistern, so no line names a place that isn't there. The chapel stays.
- **The two walks in** (the keep's gate in the Old Wood, the stairway in the South Field) get the round
  door or a hatch, by picture.

### Step 3: the dead streets (the maps change here)
- **More city than ten houses.** Dead tenement fronts, a tram that never moved on, a fallen street lamp
  and rubble, on open ground of Hearthvale's edges and the South and North Fields; tram rails under the
  old road.
- **Held by tests:** nobody is locked in or out; every door, person, chest, sign, thing to search, way
  in and zone cell is reached as before; what stands is solid and says so on the Height layer. A save
  that stood him where a wall now is steps him out as it loads (N7's rule).

### Step 4: something to find
- **Each ruin says something.** The first search of a place gives a line or two of who lived there,
  beside what he takes (data: a `words` list in `data/searchables/`, by place). In each Hollow three or
  four notes tell its story in the order he goes.
- **Scrap becomes something.** Fittings made at the workbench from Scrap, Engine Wire and Lamp Glass and
  put on a blade or a bow, one to each: the balance report shows all three piling up unused. Its own
  short plan first, with every number.

### Step 5: the Tabby Hollow (one new area)
After the ending's Pall is gone, a third stripe on the Quiet Hollow's wall leads to a small round door.
Inside: a hall with a garden gone wild, one tree in blossom under a broken skylight, and a row of doors
the size of a cat. No monsters and no boss: a quiet place, its notes, and why a cat has a pack on his
back. **One new area, and it wants the user's word after step 4,** because `CLAUDE.md` says no area is
added unless they ask, and because the end of the story is theirs to like or not.

## 5. Not in this
Guns, a slowed-time aim, perks, sides to choose, raids, companions, new monsters, a generated city,
a change to any puzzle, price or number (but step 4's own plan), and anything in section 2's left column.

## 6. Risks
- **Steps 1 and 2 share the atlas and the palette:** one session at a time.
- **Brick is loud.** On dusty ground the whole village could shout; the reds are taken from the dusty
  palette and judged in the game's own shots, by day and by night.
- **The crypt's dark is play, not looks:** its light rules are not touched, and steel must read there.
- **PixelLab:** 3 generations spent on the concepts; 3,041 left until 2027-01-28. About 120 for steps
  1 and 2 is the aim, 200 the most.

## 7. Step 1 as built (2026-12-28)
Every choice here is a working choice, not the user's approval, and theirs to change. Pictures in
`docs/progress/old-city/step-1/` (before on the left, after on the right; 439 to 443 are new shots).

**Made.** Hearthvale's houses are brick tenements with flat roofs behind a stone parapet: tar with a hatch,
grey felt with a vent, rusted sheet with a water tank, each with a brick stack and its pots; sash windows,
iron fire stairs, boarded shop fronts, green doors. The chapel is soot-dark stone under a grey roof. The road
is worn setts; the lamp a bent iron street lamp (still lit at night), the dead ones with their hood hanging;
the well a hand pump; the fences iron railings; the crate, cask, bale and logs a milk crate, a dustbin, a
stack of bricks and planks. Indoors: green striped paper peeling under the windows, a cracked checkered floor
where the rug lay, greyer boards, a flat's furniture. The window glass is where it was.

**Held by tests** (`tests/art/old_city_art_test.gd`, 10 tests; five older ones follow the change): the nine
roof pieces join, the three roofs differ, the brick is quiet, the road keeps its colour, the railings run on
from cell to cell, the lamp's glass is at its light, no map uses the farm's copies. Thirteen planted bugs, all
caught (two only after the tests were tightened).

**What differs from the plan.**
- The farm's coop, barn, shed and well were laid of the same tiles as the houses, so those tiles were copied
  to four new rows at the end of the atlas and their data names the copies. The TileSet was built again for
  the new rows; **no map was baked.**
- **His farmhouse became a brick tenement and its room a flat** (it is laid on the map of the village's tiles).
- The setts, railings and props are on every outdoor map, not only in Hearthvale, for the same reason.
- The washing line, the market stall and the loom are as they were.

**What fits badly.** A brick house alone on the farm looks like the end of a row that was pulled down. The
houses are three cells of wall high at most, so they read as low tenements, not towers. All four houses share
one front. The old round casks of the search spots and the pots are still the countryside's. The wooden walls
seen from above indoors are still timber.

**Spent:** 50 generations for both steps' pieces, about 2,991 left. The palette gained 15 colours (293).

**For step 3:** `T1`'s shop front with a pane, cornice and cobbles and `O1`'s hydrants, bollards, post box,
clock and bench are made and unused; a tram and dead fronts are not made.
