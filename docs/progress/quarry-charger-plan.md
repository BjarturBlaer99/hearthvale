# Plan: a charging monster for the Old Quarry

The user's request, 2026-12-01: "add a new mob". They chose two things: it lives in **the Old
Quarry** (`quarry_1` to `quarry_9`, today slimes, bats, goblin archers and, on 7 to 9, Bogwisps),
and it **charges in a line**: it stands, winds up with a clear tell, rushes straight at the hero,
and is open to blows while it recovers. He dodges sideways and strikes it then.

**Approved as recommended (2026-12-01):** the user chose "Approve as recommended", so every
question Q1 to Q11 is answered as the "Recommended" column says, and the numbers are the table's.
Step 1 is next, in a session of its own.

This is a plan only: nothing in the game is built or changed. It is laid out as the Willowmere
plan was (the Bogwisp): the questions first, each with a recommendation, then the creature, its
numbers, its art, the steps (each stopped for review), the tests and the files.

A first look was drawn with PixelLab (10 generations, below): four creatures, sixteen candidates
each. The pictures are in `docs/progress/quarry-charger-plan/`: `candidates.png` (four picks of
each on the quarry's floor, beside the cat hero and a goblin archer) and `all-64.png` (every
candidate, numbered).

![The four creatures, four candidates each, on the quarry floor](quarry-charger-plan/candidates.png)

## Eleven things to decide

| # | Question | Recommended | Other ways |
|---|---|---|---|
| Q1 | Which creature? | **A, the stone boar**: a low, heavy boar of grey quarry stone, a ridge of rock spikes along its back with rust and copper ore in it, short pale tusks, amber eyes. Of the four it reads most as "this will run at you", from the front and from the side. Candidates 7 (front three-quarter) and 15 (side) are the look to aim for; 12 is already a charge. | B the stone horn beetle (16, 24: a clear horn, but a beetle reads as slow); C the stone ram (36, 40: a good butt, but close to Edda's sheep in shape); D the rock armadillo (49, 62: it could roll, a different fight). |
| Q2 | Its name | **Cragboar** (one word, as Bogwisp) | Quarry Boar, Rubble Boar; or the other creatures' names: Stonehorn (ram), Shellhorn (beetle). |
| Q3 | Which way does it rush? | **Along a row or a column only** (four ways): it shuffles to line up with the hero, then winds up. A line on the grid is easy to read and to step out of. | Straight at the hero at any angle, as the Bogwisp darts. |
| Q4 | Can it be hurt at any time? | **No: blows clink off its stone hide** (sword, arrows, bombs; the sound `clink`, a spark, no damage) **except while it skids or is dazed.** The fight is the dodge the user asked for, and never a dead end: every rush ends in a skid or a daze. | Blows land at any time like any monster, but don't stop a wind-up or a rush (it shrugs them off). |
| Q5 | What stops a rush, and what then? | **Anything that stops it short dazes it** (1.6 s): a wall, a rock, higher or lower ground, a pit's edge, the map's edge. **Reaching the hero** ends the rush in a short skid (0.6 s). **Running its full length** ends in a skid (0.8 s). A rock it runs into is not broken (only the pickaxe breaks rocks, as decided with the mine). | Only walls daze it; rocks and pits stop it with a skid. |
| Q6 | The Wooden Shield | **A rush taken on the raised shield, from the front, dazes it as a wall does** (and costs him the shield's usual `block` energy, no hearts). The shield gets a reason to be in the quarry. | A rush blocked like any blow, nothing more. |
| Q7 | Its touch | **One heart (2 half hearts) while it stands, winds up or rushes; nothing while it skids or is dazed** (its hit box rests), so striking it then is safe. The quarry's floors 4 to 6 keep their own numbers (damage x1). | The same touch at all times (as every monster now). |
| Q8 | Its numbers | **As in the table below** (wind-up 0.7 s, rush 150 px/s for up to six cells, health 6, which the deep floors make 9). | Say any number to change. |
| Q9 | Where, and how many | **One on each of floors 4, 5 and 6, in the place of that floor's slime** (three in all). These are the iron floors with long open rows; the dark floors 7 to 9 stay the Bogwisps', and a charge in the dark would be unfair. | Added beside the slime (floors grow to 5 or 6 monsters); or floors 2 and 3 too (copper); or two on floor 6. |
| Q10 | What it drops | **Iron ore x1 (weight 2), stone x3 (weight 2), a heart (weight 1), nothing (weight 1)**: data only, items that exist. Three a visit at most, so the ore Tilda buys barely moves. | Nothing but hearts and coins, as a slime; or coal in place of stone. |
| Q11 | The tell | **The head-down pawing picture, a one-pixel shake drawn in code, the goblin's "!" over it, and a scraping sound**, for the whole 0.7 s; the aim is fixed as it begins, so a step aside is always in time. | Without the "!" (the picture and the sound alone). |

Settled by the rules already in the game, unless the user says otherwise:
- **Combat skill:** a Cragboar beaten counts as any monster (the deed `monster`, 1 point). No skill
  number changes (CLAUDE.md: never without the user's word).
- **Night:** none. The quarry is underground: no night tint, never strengthened by `NightRules`,
  there at every hour. The floors' own `DungeonRules` (health x1.5, sight x1.2, speed x1.1 on its
  walk) apply, as to every monster there.
- **Back on every visit**, as every monster but the bosses: nothing is saved, no save version.
- **Sounds** are baked in code (`tools/audio/make_audio.gd`): three new ones (`charger_paw`,
  `charger_rush`, `charger_crash`); a blow off its hide is the existing `clink`, a daze the
  Warden's `stun`. PixelLab's sound tools need a higher tier and aren't used.
- **The crash** throws the existing `chips` burst at the wall (half a second, falls to the ground:
  the still-world rule allows a stroke's burst). A dazed Cragboar has three small sparks circling
  over its head, drawn in code as the goblin's "!" is.

## How it behaves (`behaviour: "charger"`)

A new `ChargerBrain` (`core/enemies/`, pure, an `EnemyBrain` like the others), listed in
`EnemyBrains` and `DataRegistry.ENEMY_BEHAVIOURS`. Its states:

1. **Idle**, then **wander** near home (as a slime) until the hero is within `sight`.
2. **Line up:** it walks (its `speed`, slow) to share his row or column, along the shorter way.
3. **Wind up** once he is in line (within `lane` px of its row or column) and within `reach`:
   it stops, faces him, and the aim is fixed (one of four ways). The tell lasts `windup`.
4. **Rush** along the aim at `rush_speed`, up to `rush_cells` cells. Its `GridBody` walks it; a
   step that covers less than asked has been stopped (a wall, a rock's cell, a ledge, a pit,
   the edge): **dazed**. Within `touch` px of the hero: **skid** (`recover_hit`). Its full length
   run: **skid** (`recover`).
5. **Skid** and **dazed:** still, its hit box resting. Blows land (`take_hit` accepts them only
   here); each costs a `HURT_TIME` flinch but **keeps it in the skid or daze** (it isn't knocked out
   of it, unlike the base brain's `HURT`). When the time is up: back to line up, after `rest`.
6. A rush taken on the shield (Q6): the hero's controller emits a new `EventBus.blow_blocked(at)`
   with the hit's source; the `Enemy` whose body is there and whose brain rushes is dazed
   (`ChargerBrain.daze()`). Systems talk through `EventBus`, as CLAUDE.md asks.

It loses him as every monster does (`sight` x 1.6) and walks home. Other monsters don't stop it
(no monster blocks another today); it never hurts another monster.

### Its data, `data/enemies/cragboar.json` (recommended numbers)

```json
{
  "id": "cragboar",
  "name": "Cragboar",
  "behaviour": "charger",
  "health": 6,
  "speed": 26,
  "sight": 96,
  "contact_damage": 2,
  "knockback": 40,
  "charge": { "reach": 80, "lane": 8, "windup": 0.7, "rush_speed": 150, "rush_cells": 6,
              "touch": 10, "daze": 1.6, "recover": 0.8, "recover_hit": 0.6, "rest": 0.8 },
  "drops": [
    { "type": "item", "item": "iron_ore", "count": 1, "weight": 2 },
    { "type": "item", "item": "stone", "count": 3, "weight": 2 },
    { "type": "heart", "weight": 1 },
    { "type": "nothing", "weight": 1 }
  ]
}
```

| Number | Value | Why |
|---|---|---|
| `health` | 6 (9 on floors 4 to 6) | The Wooden Sword does 2, the Iron 3: two dazes with the wooden, one with the iron (a 1.6 s daze holds three or four blows). |
| `speed` | 26 px/s (28.6 there) | Its walk while lining up: slower than the slime (44), far slower than his 72. |
| `sight` | 96 px (six cells; 115 there) | As the Bogwisp and the Warden. |
| `reach` | 80 px (five cells) | It winds up only when the rush can reach him. |
| `lane` | 8 px | Half a cell: he is "in line" when his feet are within it. |
| `windup` | 0.7 s | The Bogwisp's flare is 0.5; this is the lesson of the fight, so a little longer. He walks a cell in 0.22 s. |
| `rush_speed` | 150 px/s | Faster than his sprint (120): it can't be outrun along the line, only stepped out of. |
| `rush_cells` | 6 (96 px, 0.64 s) | Longer than its reach, so it overshoots a hero who stepped aside and crosses the room. |
| `touch` | 10 px | Its body and his meet: the rush ends there. |
| `daze` / `recover` / `recover_hit` | 1.6 / 0.8 / 0.6 s | The Warden's stun is 2.4; a monster met three times a floor stays shorter. |
| `rest` | 0.8 s | Between a skid or daze and the next lining up. |
| `contact_damage` | 2 (one heart) | A slime is 1; a rush should hurt. |
| `knockback` | 40 px | A slime's 24 is too gentle for a rush. |

The schema (`docs/data/enemy.schema.json`) gains `"charger"` in `behaviour` and the `"charge"`
object, each number with a default in `ChargerBrain.DEFAULTS` (as `wisp`).

## Its frames

One strip, `gameplay/art/cragboar.png`, listed in `art/sheets.json` (31 PNGs from 30):

| | |
|---|---|
| frame | 24 x 24 (the candidates are 20 to 24 px wide: about the hero's size, bigger than the goblin) |
| frames | `front`, `front_step`, `front_windup`, `front_rush`, `back`, `back_step`, `back_windup`, `back_rush`, `side`, `side_step`, `side_windup`, `side_rush`, `dazed` (13) |
| flash row | yes (the white silhouettes under the strip), so the PNG is 312 x 48 |
| pivot | (12, 23): its feet on the last row; the side frames face left, facing right is the mirror |
| names | `Enemy.CRAGBOAR_FRAMES` |
| palette | the master palette as it stands (175 colours). Its greys, rusts and ambers lie near the stone, ore and quarry colours already there; any it needs that aren't (eight at most) are added after a comment line "Cragboar", the colours there never changing |

Walking swaps the stand and step frames; the wind-up holds `*_windup` (with the shake and "!");
the rush alternates `*_rush` and `*_step`; skid and daze show `dazed` (one frame, from the front
for every facing: a stunned beast slumps the same way).

## Steps (each stopped for review, with pictures and films)

**Step 1, the behaviour with a placeholder picture.** `ChargerBrain` and its tests; the schema;
`cragboar.json`; `EnemyBrains`, `DataRegistry`; in `Enemy` a placeholder drawn in code (a grey
block with two pale tusks toward its facing, the "!", the circling sparks: no PNG, so nothing to
undo when the art comes); the clink off its hide; the shield's `blow_blocked`; the three sounds
in `make_audio.gd`. A playtest scenario `charger` (floor 5, one Cragboar on the long middle row)
to try it by hand, and capture films of a wind-up, a rush into a wall, a dodge and a daze. It
is placed on no floor yet. **Stop: the user tries it by hand.**

**Step 2, its art.** PixelLab, as `art/pixellab/prompts.md` and the PixelLab art plan say (the
style sentence, style pictures, no palette in the call, brought onto the palette by script):
1. The chosen candidate (Q1) as a style picture, with the hero and the goblin: 64 front views
   straight on, at 24 px (`create_1_direction_object`, 10).
2. The pick, laid in a 32 x 32 canvas, as the reference of `create_character` v3, quadruped,
   four directions (1 or 2 with a retry).
3. `animate_character` v3, south, north and west: walking, pawing with its head down, rushing
   with its head down and its legs stretched, dazed and slumped (about 1 per direction and
   motion: 12, with retries up to 20).
4. The fitting script cuts the 13 frames, stands each on its pivot, brings them onto the
   palette and makes the flash row; hand edits named in `prompts.md`. `docs/ASSETS.md`,
   `art/sheets.json`, the palette if it grows, and the probe's call (P1, below) written into
   `prompts.md` with the step's. **Stop: pictures in the quarry, before and after.**

**Step 3, placing it and balance.** One Cragboar on each of floors 4, 5 and 6 in the slime's
place (Q9), on a long open row: floor 4's rows 2 to 4 east of the rock line, floor 5's middle
band (rows 4 to 6, eighteen cells), floor 6's open rows 4 to 9. Its drops (Q10). A film of
each floor, and a count of what a visit to floors 4 to 6 costs in hearts and pays in ore against
today's (the tests' numbers, not a played day). **Stop: the user plays floors 4 to 6 by hand.**

## PixelLab: the cost

| | Generations |
|---|---|
| The probe (done, P1) | 10 |
| Step 2: front views, the character, the animations | about 25 |
| Retries, cap | up to 25 more |
| **The whole** | **about 35, at most 60** |

Before the probe the month had 1,470 left; after it, 1,460 (resets 2026-12-28). The polish
plan's step E draws on the same month at the same time.

### The probe's call (to be written into `art/pixellab/prompts.md` with step 2)

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| P1 | `create_1_direction_object` | description: "small stone beast monster of a cosy medieval farming RPG mine, low and heavy, built to charge," + the style sentence; 64 `item_descriptions` (below) | top-down, 24 px (64 candidates), six of the game's own sprites as style pictures, each laid at the foot of a clear 24 x 24 pad (`quarry-charger-probe/style-pads/`): the cat hero's `idle` facing down, the goblin's `front`, the slime's `rest`, the sheep's and the cow's first frames, the bat's `down`; no palette | 10 | object `3d781a55-1cd3-4f96-9b6c-6f85f3048814`, all 64 in `art/pixellab/quarry-charger-probe/P1/` (`frame_<i>.png`, a contact sheet `sheet.png`); left in review on PixelLab (nothing kept or fitted) |

**P1's words** (the numbers are the candidates): 0-3 "a stocky wild boar made of grey quarry
stone, its hunched back a ridge of cracked rock plates with rust-brown iron ore veins, two short
pale stone tusks, small glowing amber eyes, four stubby legs, standing facing the viewer, head
low"; 4-7 "a rock boar monster, a round body of rough grey stone boulders, a flat snout, two
curved tusks, a crest of jagged rock spikes along its back with copper ore glints, glowing amber
eyes, short legs, front view"; 8-11 the first boar's words "seen from the side facing left ...
body filling the width"; 12-15 "a rock boar charging, side view facing left, head down with stone
tusks forward, a ridge of rock spikes on its back, grey stone body with ore veins, legs stretched
mid run"; 16-19 "a big rhinoceros beetle with a domed shell of grey slate stone flecked with
copper ore, one thick blunt stone horn on its head, six short dark legs, small amber eyes, facing
the viewer"; 20-23 "a stone horn beetle, a heavy round carapace of rough brown and grey rock
plates, a big forward horn like a pick of stone, stubby legs, glowing amber eyes, front view";
24-27 the first beetle's words from the side facing left; 28-31 "a stone horn beetle charging,
side view facing left, horn lowered forward, rock carapace, legs scrambling"; 32-35 "a squat
mountain ram made of rough grey stone, two heavy curled horns of dark rock, a craggy stone
fleece, glowing amber eyes, four short sturdy legs, standing facing the viewer, head lowered";
36-39 "a stone ram golem, a blocky body of brown and grey quarry rock, big curling horns ridged
like ore seams, a lumpy boulder back, amber eyes, short legs, front view"; 40-43 the first ram's
words from the side facing left; 44-47 "a stone ram charging, side view facing left, head down
with curled rock horns forward, legs mid gallop, grey stone body"; 48-51 "a round rock armadillo
monster, curved armour bands of grey stone banded with copper ore, a small pointed snout, tiny
amber eyes, little claws, standing facing the viewer"; 52-55 "a mole-like quarry digger beast, a
heavy shell of cracked grey stone on its back, big digging claws, a pink snout, small amber eyes,
front view"; 56-59 the armadillo's words from the side facing left; 60-63 "a rock armadillo
curled into a rolling ball of grey stone armour bands with copper ore seams, side view".

**What it showed:** the boars came out best and most alike (0 to 15); the "front" candidates
are three-quarter views facing left, not straight on, so step 2 asks for the front again before
the four directions. A few side candidates (24, 27, 29 to 31, 61 to 63) have a stray pixel or two
above them, to be cleaned by the fitting script. No candidate was kept on PixelLab.

## Tests

New:
- `tests/core/enemies/charger_brain_test.gd` (pure, seeded): idles and wanders; notices within
  sight; lines up along the shorter way; winds up only in line and within reach; the aim is fixed
  as the wind-up begins (a hero who steps aside is missed); the rush is cardinal, at
  `rush_speed`, no longer than `rush_cells`; a wall, a rock's cell, a ledge, a pit and the map's
  edge each daze it for `daze`; reaching the hero ends in `recover_hit`; a full run in
  `recover`; `take_hit` refused but in a skid or daze, and a blow there keeps it there; dying in
  a daze; `daze()` from a block only while rushing; every number read from data, with defaults.
- `tests/world/charger_test.gd` (an area, `tests/support/area_steps.gd`): on floor 5 a rush into a
  rock dazes it and the rock stands whole; a sword blow outside the daze clinks (no damage, the
  sound `clink`), inside it lands; its touch takes a heart while it rushes and nothing while it is
  dazed; a rush taken on the raised shield dazes it and costs no hearts; beaten, it leaves a drop
  in its cell and Combat gains its point; the sounds `charger_paw`, `charger_rush`,
  `charger_crash`.
- Step 2: `tests/art/` hold `cragboar.png` to `art/sheets.json` and the palette (as every sheet).

That will change (they carry a count or a list): the data checks of every enemy file and every
behaviour; `Audio.SFX` and the audio tool's lists (three sounds); `art/sheets.json`'s count of
PNGs (31, step 2); a test that counts the monsters on floors 4 to 6, if one does (step 3);
`tools/capture.gd`'s shots (after 224).

## Files

| Step | Files |
|---|---|
| 1 | new `core/enemies/charger_brain.gd`, `data/enemies/cragboar.json`, the two tests; `core/enemies/enemy_brains.gd`, `autoload/data_registry.gd` (`ENEMY_BEHAVIOURS`), `docs/data/enemy.schema.json`, `gameplay/enemies/enemy.gd` (placeholder, sounds, clink, hit box at rest, `blow_blocked`), `autoload/event_bus.gd` (the signal), `gameplay/player/player_controller.gd` (emit it on a block), `tools/audio/make_audio.gd` and `audio/` (three WAVs), `autoload/audio.gd`, `tools/playtest.gd` (`charger`), `tools/capture.gd` (films) |
| 2 | new `gameplay/art/cragboar.png`, `art/pixellab/quarry-charger/` (raw output, the fitting script's notes); `art/sheets.json`, `art/palettes/hearthvale.gpl` (only if it grows), `art/pixellab/prompts.md`, `docs/ASSETS.md`, `gameplay/enemies/enemy.gd` (the frames in place of the placeholder) |
| 3 | `world/areas/quarry_4/5/6/*.tscn` (the slime's node becomes a Cragboar), the floors' tests |
| each | `docs/progress/LOG.md`; `docs/GDD.md` and `docs/TECH_DESIGN.md` §5 (enemies) as built; `docs/DECISIONS.md` (the answers to Q1 to Q11); what CLAUDE.md should say goes in the step's report (the coordinator edits it) |

No map is re-baked (the floors' monsters are nodes in their scenes, not in the sketches), no save
changes, no new item, no new area.

## Not in this

A second new monster; a monster that breaks rocks; ore rolled from a monster's own rock; any
change to the slime, bat, goblin or Bogwisp; a quarry boss; night rules underground; a new
burst, item or sound beyond the three named; anything on the homestead or above ground.

## Step 1 as built (2026-12-01)

Built as the plan's step 1 and "How it behaves" say, with the table's numbers; no PNG, placed on no
floor. Not played by hand: seen in tests, four films and four stills.

- **`ChargerBrain`** (`core/enemies/charger_brain.gd`, pure; listed in `EnemyBrains` and
  `DataRegistry.ENEMY_BEHAVIOURS`): states `idle`, `wander`, `chase` (lining up), `windup`, `rush`,
  `skid`, `dazed`, `rest`, `dead`. `DEFAULTS` for every number of `"charge"`; DataRegistry checks each.
  The signal `crashed(at)`; `is_open()`, `is_armoured()`, `touch_hurts()`, `windup_phase()`, `daze()`.
- **`data/enemies/cragboar.json`** exactly as the plan gives it; the schema gains `"charger"` and
  `"charge"`.
- **`Enemy`:** the stand-in drawn in code (a grey block, a darker ridge, amber eyes, two pale tusks
  toward its facing; the "!" and a one-pixel shake through the wind-up; a lean in the rush; slumped in
  a skid or a daze; three sparks circling while dazed); blows refused while armoured clink (`clink`, a
  `spark` burst, a white star); the HitBox follows `touch_hurts()`; `crashed` throws `chips`, plays
  `charger_crash` and shakes a little; `charger_paw`, `charger_rush` and `stun` with the states.
- **The shield:** `EventBus.blow_blocked(at)`, emitted by `PlayerController._on_hit_taken()` on every
  block with the hit's source; the Cragboar whose HitBox is there is dazed.
- **Sounds:** `charger_paw` (three gritty scrapes over a rising growl, 0.68 s), `charger_rush` (a
  heavy falling rumble, 0.6 s), `charger_crash` (a crack and a deep thud, 0.36 s), baked by
  `tools/audio/make_audio.gd -- charger_paw charger_rush charger_crash`, in `Audio.SFX`.
- **Tools:** `tools/playtest.gd -- charger` (floor 5, the hero at the west end of the middle row with
  the sword, the shield, the bow and arrows, a pickaxe and bread; one Cragboar at (16, 6) in the
  slime's place, the slime taken out; a scenario may now name `"enemies"` to put in and `"without"`
  to take out). `tools/capture.gd`: films `charger_windup`, `charger_wall`, `charger_dodge`,
  `charger_shield` (`-- <dir> film charger_wall ...`; the floor's own monsters taken out, wider
  pictures 0.08 s apart) and stills 226 to 229 (225 is the polish plan's).
- **Tests:** `tests/core/enemies/charger_brain_test.gd` (16) and `tests/world/charger_test.gd` (7);
  `data_registry_test.gd` lists the seventh enemy.
- **Pictures:** `quarry-charger-plan/step1_film_charger_*.png` (the four films, 0.08 s apart: the
  wind-up and a rush that reaches him; a rush into the rock at (9, 6) and the daze; a step out of
  the row, the rush past, a blow landing in the skid; the rush on the raised shield, the daze, two
  blows landing) and `step1_226` to `step1_229` (the stills).

![The wall film](quarry-charger-plan/step1_film_charger_wall.png)

**Small things decided while building** (none changes a number of the table):
- The rush ends on reaching him when nearer than `touch` (strictly), as touches are measured (his body
  and its touch are 5 px each), so the rush and its blow always come in the same frame.
- Its touch stays live for 0.1 s into a skid that came of reaching him (`REACH_CONTACT`): the area
  checks touches before monsters move, and the blow must land. A shield that meets that blow dazes it.
- A blow that clinks off it while it idles or wanders wakes it (as the Warden's).
- It is never knocked back: a blow in a skid or a daze is a flinch and nothing more.
- A Cragboar that loses him walks home; if something is in the way home, it settles where it stands.
- On the deep floors a daze holds three or four of the hero's slashes (one each half second), as the
  plan's table reckons; its own flinch (0.3 s) would allow five.

**Known issues:**
- The stand-in is a block: it shows the facing, the tell and the daze, not a boar. Step 2 replaces it.
- Lining up goes round nothing: with a wall between, it may stand pressing against it until he moves
  (it tries the other way when the shorter is blocked, no further).
- Two Cragboars and the slime, bats or goblins pass through each other (no monster blocks another), as
  the plan says; with one a floor that matters little.
- Not played by hand.

**Approved (2026-12-01).** The user said "Approve, start step 2", shown the summary, the four films
and the four stills. Not played by hand. Step 2, its art, is next.

## Step 2 as built (2026-12-01)

Built as the plan's step 2 says: PixelLab, five kinds of call, 23 generations (estimate about 25;
the month has 1,391 left). Every call, its words and which candidate became which frame are in
`art/pixellab/prompts.md`, "The Cragboar" (with the probe's call, P1, moved there from this plan).
Seen in four stills and four films, not played by hand.

- **The front view** (`create_1_direction_object`, 64 candidates at 24 px, the probe's candidates 7
  and 15, the cat and the goblin as style pictures): candidate 1, straight on and symmetrical; its
  candidate 9, from behind, became the back.
- **The character** (`create_character` v3, a reference, quadruped on the `bear` template, four
  directions): a first try drew it from behind tall and thin (28 rows) and was not used; the
  second was given candidate 9 as its north, and drew the sides with the crest along its back.
- **The animations** (`animate_character`): the template walk (only its side used: from the front
  and behind it drew a rounder, bear-like head), and v3 wind-up (pawing, head down), rush and daze.
- **`gameplay/art/cragboar.png`:** 13 frames, the plan's names, with the white flash row, fitted by
  `art/pixellab/quarry-charger/fit/fit_cragboar.py`: the specks round the rush frames taken off, each
  frame stood on its feet, the vibrant plan's change (as the cat hero's), onto the master palette
  (no colour added: 50 of its 187, worst 0.050). One hand edit in the script: two white pixels of
  dust left on the side rush's outline. Listed in `art/sheets.json` (33 PNGs) and `docs/ASSETS.md`.
- **`Enemy`:** the stand-in is gone; `cragboar_frame()` picks the picture (front, back or side by
  its facing; the walk swaps the stand and step pictures every 0.18 s, the rush its rush and step
  pictures every 0.08 s; the wind-up its pawing picture; a skid or daze `dazed`). The shake, the
  "!", the circling sparks and the clink's star are drawn in code over it, as before.
- **Tests:** `tests/art/cragboar_art_test.gd` (4: in the master palette, each frame on row 23 about
  the middle, the side frames long and low, the flash row its shape); `charger_test.gd` gains the
  pictures of what it does (8 in all); `art_sheets_test.gd` counts 33 and names its frames.
- **Pictures:** `quarry-charger-plan/step2_before_after.png` (the four stills, the stand-in above,
  PixelLab's below), `step2_226` to `step2_229`, the four films `step2_film_charger_*.png`
  (retaken with the art), and `step2_cragboar_strip_x6.png` (the strip, six times).

![Before and after](quarry-charger-plan/step2_before_after.png)

![The strip](quarry-charger-plan/step2_cragboar_strip_x6.png)

**Small things decided while building** (none changes timing, hits or collisions):
- **The frame is 32 x 24, not the plan's 24 x 24:** the character drew its side 30 px long (a boar
  is long), and squeezing it would have spoilt it. Its front and back are 18 px wide, 20 tall, the
  hero's height; the pivot is (16, 23).
- The front's and back's step pictures are frames of the rush and the wind-up (the template walk's
  front and back were a different beast), so its walk from the front is a shuffle of its legs.
- The "!" stands at -31 to -25 over its feet, over the frame's top; the sparks at -21.

**Known issues:**
- Side on, its picture reaches about 15 px ahead of its feet, so a boar dazed against a rock (or
  rushing past him) shows its snout over the rock's or his picture. What it touches is as before.
- The step pictures of the films were taken before the two dust pixels were taken off the side rush.
- Not played by hand.

**Approved (2026-12-02).** The user said "Approve, start step 3", shown the summary, the four stills
before and after, the strip and the films. Not played by hand. Step 3, placing it and balance, is next.

## Step 3 as built (2026-12-02)

Built as the plan's step 3 says. Seen in three films, not played by hand.

- **Placed:** the slime of floors 4, 5 and 6 (`SlimeDeep`) is gone, and a `Cragboar` stands in its
  place in each floor's `Interactables`: floor 4 at (16, 4), east of the rock line; floor 5 at
  (16, 6), in the middle band; floor 6 at (17, 8), the slime's own cell, on a row open from 3 to 18.
  No map was re-baked; the floors' rocks, ladders and other monsters are as they were. Floor 4 has
  three bats and the boar; floor 5 two bats, an archer and the boar; floor 6 two bats, two archers
  and the boar.
- **Its drops** are the data's (Q10), as step 1 wrote them: iron ore 2, three stone 2, a heart 1,
  nothing 1.
- **Tests:** `charger_test.gd` (9): the boar stands on floors 4 to 6 at those cells and on no other
  floor, with no slime left on the three; each floor's boar has at least 8 open cells along its row
  (a body walked west and east from it). `quarry_test.gd` counts each floor's monsters with it. `dungeon_monsters_test.gd` finds
  the boar, not the slime, as floors 4 to 6's monster more than floor 1.
- **Tools:** `tools/playtest.gd -- charger` starts on floor 5 with its own boar (it took the slime
  away and put a boar in until now); `tools/capture.gd` films `charger_floor4`, `charger_floor5` and
  `charger_floor6`: on each floor the hero lines up with its boar, steps out of the rush, and strikes
  it while it is dazed.

![Floor 4](quarry-charger-plan/step3_film_charger_floor4.png)

![Floor 5](quarry-charger-plan/step3_film_charger_floor5.png)

![Floor 6](quarry-charger-plan/step3_film_charger_floor6.png)

**What a visit to floors 4 to 6 costs and pays**, against today's (the slime): worked from the data
and the deep floors' rules (health x1.5, a heart's weight x0.5), not from a played day.

| | The slime (today's) | The Cragboar |
|---|---|---|
| Health on the floor | 3 (three blows) | 9 (nine blows, and only while it skids or is dazed) |
| A touch costs | half a heart | a heart |
| Drops, of their weights | a heart 0.5, a coin 2, nothing 2 (of 4.5) | iron ore 2, three stone 2, a heart 0.5, nothing 1 (of 5.5) |
| One beaten pays, on average | 0.44 coin, 0.11 heart | 0.36 iron ore, 1.09 stone, 0.09 heart |
| The three floors, one each | 1.33 coins, 0.33 hearts | 1.09 iron ore, 3.27 stone, 0.27 hearts |

- **In ore:** the three floors' rocks give 9 iron ore a day (3 each, before Mining's extra ore);
  the boars add about one more, worth about 3 coins at Tilda's (what the slimes' 1.33 coins were),
  and about 3 stone.
- **In hearts:** each touch costs twice the slime's, and the boar's rush reaches 6 cells; it is
  dodged by stepping off its line. The hearts it leaves are about a fifth fewer than the slimes'
  (0.27 against 0.33 over the three floors). Whether that is too dear is for the user's hand.

**Known issues:**
- Not played by hand: whether three boars, with the bats and archers about them, are too many for
  floors 4 to 6 is the user's to feel.
- The films show one approach each; a boar meeting the hero with an archer or two bats at once
  is not filmed.

**Approved (2026-12-02).** The user played floors 4 to 6 by hand (`tools/playtest.gd -- charger`) and said "feels right, approve step 3". The plan is finished: its three steps are built and approved.
