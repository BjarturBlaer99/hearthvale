# N5: people and monsters (the wasteland pivot)

Phase N5 of `docs/progress/wasteland-pivot-plan.md` (sections 3.3, 3.4, 4.1 "harsher nights", 7).
After it the people of the holdout and everything that fights him belong to "the engines stopped",
and being out after dark is a choice.

**Every choice here is a working choice** taken on the user's words "finish all milestones"
(2026-12-16) and "finish the game" (2026-12-22), **not the user's approval, and theirs to change.**
Pictures, shown names, a few nodes on three maps and one small rule. **No behaviour, hit box, speed,
health, damage or drop of a monster that exists changes; no word of a villager's, a quest's or a
sign's changes but a monster's name; no save changes.** Nothing of N6 or later is built.

## 1. The eight people, re-dressed
The same eight, each told apart at a glance by what told them apart before (in brackets), in the
holdout's clothes: patched, layered, scavenged; weary, not grim. Same frames, order, sizes, feet and
cells on `villager.png` (24 frames) and `villager_walk.png` (100 frames); `Villager.FIGURES` and
`Idling` untouched. Dark clothes rather than pale (N3: the rooms' floor is pale now).

| Who | Kept | New dress |
|---|---|---|
| Elder Bram | bald, long white beard, his staff | a long patched coat of dark moss green over grey, a rope belt, a scarf |
| Tilda | auburn hair in a bun | a dark work shirt with rolled sleeves, a patched rust-brown leather apron with a pocket |
| Wenna | long dark braid | a faded plum dress mended with odd squares, a grey woven shawl |
| Pip | small, messy blond hair | a patched rust-red jumper too big for him, short trousers, a scarf |
| Guard Rolf | helmet, beard, spear | a dented helmet, a faded blue tabard over a padded coat, one shoulder plate of old iron |
| Farmer Oda | wide straw hat | a frayed straw hat, a dull green shirt, patched brown overalls, a neckcloth |
| Shepherd Edda | straw hat, her crook | a grey wool wrap over a patched brown dress |
| Old Henrik | wide reed hat, grey stubble | a long patched olive oilcloth coat, a scarf, muddy boots |

How: one PixelLab call of 64 at 16 px (eight tries of each, their own pictures as PixelLab first drew
them as the style pictures); the best of each fitted as phase A's were (breath and blink by script).
The five who walk about (Pip, Rolf, Oda, Edda, Henrik) are made characters from their new fronts and
walked again, as the wandering villagers plan did (W2, W3). If a walk fails twice, that person keeps
the old walk recoloured to the new clothes, and the plan's "As built" says so.

## 2. The seven monsters, redrawn, with new shown names
Ids, frames, sizes, feet, flash rows, numbers, drops and behaviour all stay. Each frame keeps meaning
what the code picks it for.

| Id | Was | Now (shown name) | What it is | Its frames |
|---|---|---|---|---|
| `slime` | Slime | **Tamper** | a small squat engine that once pounded the roads flat: a dented iron pot on one sprung foot, one small lamp glass. It still hops | rest; wide (the spring pressed flat); hop (the spring long) |
| `bat` | Bat | **Lampmoth** | a big soot-grey moth of the ruins; they circled the lamps, and now come at anything warm | rest (wings folded); up; down |
| `goblin_archer` | Goblin Archer | **Breaker** | one of the people who break up dead engines for parts and guard their pickings with a bow: hooded, the face wrapped in cloth | front; front, bow drawn; back; side; side, bow drawn |
| `bogwisp` | Bogwisp | **Straylight** | a light that got loose from the old lamp lines and hangs over the marsh; no body until a lamp's light reaches it | a; b; flare |
| `cragboar` | Cragboar | **Ram Engine** | a low heavy quarry engine with a ram plate for a face, built to break rock; blows clink off its plate | the same thirteen: stand, step, wind-up (sunk back, ram lowered) and rush for front, back and side; dazed (slumped, its lamp dark) |
| `iron_warden` | Iron Warden | **Iron Vigil** | the one great watch engine that still keeps its watch: the dead watch engines' hooded lamp drum (its one glass is its gaze) on heavy braced legs. **Not a suit of armour, not a person's shape** | stand; step (a leg lifted); gaze (the lamp lit gold, where `Boss.EYE_AT` glows); stunned (sunk on its legs, the lamp dark) |
| `crypt_shade` | Crypt Shade | **Crypt Pall** ("the Pall") | the black smoke of the engines, gathered under the chapel: a hanging pall of soot, ragged at its hem, two pale lights in it | drift a; drift b; bound (drawn in tight, its lights shut) |

- **Words on the screen that name a monster change the name only** (the sentence stays): Rolf's
  slimes and goblins (tampers, breakers), the bounty's title, journal and objective, Henrik's
  Bogwisps and wisps (Straylights, the lights), the lanterns' quest, the Wisp Ember (**Stray
  Ember**), and the Warden and the Shade in Bram's words, the two inscriptions, the two endings and
  the main quest's journal (the Vigil, the Pall). Flags, ids and file names stay.
- **Drops:** none changes. A Tamper that leaves a chit or a heart is odd but not plainly wrong, and
  scrap has no use until N6; drops are N11's numbers.
- `Enemy.WISP_COLOR` follows the new light's pale core (a colour in code that matches the art).

## 3. Harder nights
With what exists: an enemy's data may say `"appears": "night"`. Two new entries of `data/enemies`,
each an old behaviour under the same picture, with the numbers the night's rules give its day kind
(so "its numbers are its night's already", as the Straylight's are):

| Id | Shown | Behaviour | Health, speed, sight | Why by night |
|---|---|---|---|---|
| `night_moth` | Lampmoth | flier | 2, 69, 83 (the Lampmoth's 1, 60, 64 as night makes them) | moths |
| `night_breaker` | Breaker | archer | 6, 37, 146 (the Breaker's 4, 32, 112); its chit drop's weight 4 | they strip the dead engines when the holdout's watch can't see |

Nine nodes, three a map, on the three countryside maps (never the village or the homestead;
Willowmere keeps its five Straylights): **two Lampmoths by the dead lamp posts and one Breaker by a
dead engine** on each of the South Field, the North Fields and the Old Wood. Each stands on a free
cell, clear of ways in, doors, the eighteen things to search, forage and the day's monsters; the
cells are listed in "As built". By day they lie low (out of sight, touching nothing), as a Straylight
does; they rise at 20:00 if he is there.
- **One small change in `Enemy.setup()`:** a monster met at night that is not a light is drawn in
  the night's tint, whether it is of the night or not (today only a strengthened day monster is), so
  the new ones show in the dark as the others do. A Straylight is never tinted.
- **`data/rules/night.json` stays as it is** (1.5, 1.15, 1.3, 2.0): nine more monsters is the
  change; the numbers are N11's.
- None of the nine carries the bounty's flag: "all three tampers" is still three.

## 4. Dead lamps
- **Found on the way:** only Hearthvale has lamp tiles (three, along its road). So "away from the
  holdout the lamps no longer burn" needs lamps away from it: **six dead lamp posts, two on the old
  road of each countryside map**, laid by `build_maps.gd` as the village's are (the same `lamp`
  prop: a solid cell on open ground beside the road, blocking nothing; a test walks each map's ways
  with them in). Baking those three maps again changes no other tile (tried first).
- **The rule, by data:** `data/rules/lamps.json`, `{ "lit": ["village"] }`, read by `LampRules`
  (`core/time/`, pure): the areas whose lamp tiles still burn. Anywhere else a lamp tile gives no
  light at any hour, and is shown as a dead post: `Ambience.darken_lamps()` puts the tile
  `prop_lamp_dead` (new, in the free cell at the end of the props' row) in its place as the area
  loads, the way the marsh lanterns are lit. A later phase relights a map by adding it to the list.
- Lamp posts he sets down on his own land, hearths, candles, torches and the marsh lanterns are not
  lamp tiles of this rule and burn as they did. Windows are lit as before. For show only: nothing in
  play reads a lamp's light (the crypt's dark is untouched).

## 5. Item icons
Not planned. The icons that are cosiest (cake, jam, tea, blossom) are cosy by name too, and the
names are N10's and N11's.

## 6. Every new name and creature, checked
*Would someone who knows the three games think this was taken from one of them?*

| Name or thing | Check |
|---|---|
| Tamper | A road-pounding engine on a spring. No such creature there. The old name and look (a green slime) were the closest thing in the game to two of the three games; gone |
| Lampmoth | A moth. One of the games has a rare moth and another a moth-man legend; a small soot-grey moth by a dead lamp is neither |
| Breaker | Named for breaking up engines. **Not "raider"**, and not that look: no spikes, leather armour, shaved heads, gas masks or face paint; a hooded figure in dusty cloth with a short bow. The old name and look (a green goblin archer) are an enemy of one of the games by that very name; gone |
| Straylight | Not "wisp" (a named thing in one of the games). A loose lamp's light |
| Ram Engine | An engine with a ram plate. Not a boar, a pig-beast or a horned charging beast of any of the games. "Ram Engine" and not "Quarry Ram", which reads as a sheep |
| Iron Vigil | **The old name fails the check:** one of the games has a famous hulking monster called the Warden, and an iron guardian besides. The new one is a lamp drum on legs, with no arms, head or face; "a robot" and "a suit of armour" are both ruled out by its shape |
| Crypt Pall, the Pall | Smoke and soot with two lights. Not a hooded ghost with arms |
| Stray Ember | The Straylight's ember (the item `wisp_ember`) |
| `night_moth`, `night_breaker` | The same two creatures; ids only |
| Dead lamp posts | A post with a dark lantern. Nothing of anyone's |

None of: ghouls, raiders, anything radioactive, zombies, skeletons, creepers, mutants, robots with
faces, walking armour.

## 7. PixelLab (about 110 generations; never more than 200)
No palette in any call; the style sentence is N1's ("tiny weathered survival RPG sprite, top-down
three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top
left"); style pictures from before N2's dust; each pick lifted, dusted and snapped onto the palette
as it stands, new colours in a block `# creatures:` before `# hud:`. Balance before: 1,209.

| Call | What | About |
|---|---|---|
| M1 | 64 at 16 px: Tampers, Lampmoths, Straylights, dead lamp posts | 10 |
| M2 | 64 at 32 px: Breakers from the front; Ram Engines from the front, behind and the side | 10 |
| M3 | 64 at 40 px: Iron Vigils and Palls | 15 |
| V1 | 64 at 16 px: the eight people, eight of each | 10 |
| clips | the moth's wings, the light's flicker, the Vigil's step and slump, the Pall's drift and binding | 6 |
| the Breaker | a four-way character from its front, the bow drawn facing down and to the side | 3 |
| the Ram Engine | a four-way character, its step, wind-up, rush and daze | 12 |
| the five walkers | five characters from their new fronts, each walking three ways | 20 |
| retries | | up to 25 |

If it runs short the order of worth is: the Vigil, the Tamper, the Lampmoth and the Breaker, the
eight people, the rest.

## 8. Tests
- **New:** `LampRules` (pure); lamps dead away from the holdout and lit in it, the dead post's
  picture in their place, no glow from one at midnight; the nine night monsters where they should
  be, lying low at noon, risen and tinted at night, none with the bounty's flag, each on a free cell
  clear of ways, searchables and forage; the six lamp posts blocking no way; the new sheets on the
  palette with their flash rows; the shown names.
- **Moved with what they hold:** the palette's blocks and count; the enemy list in the registry's
  test; any test that counts a countryside map's monsters or holds a monster's shown name or the
  ember's; `Enemy.WISP_COLOR` if the light's core moves.
- Checked by planting bugs in runtime code and seeing the new tests fail.

## 9. Pictures
`docs/progress/wasteland/N5/`: before-and-after sheets from `tools/capture.gd` of each person, each
monster, a night on each countryside map and a dead lamp; new shots after 304.

## 10. Order of work
1. This plan. 2. PixelLab's four big calls sent. 3. The lamps' rule, the lamp posts, the night's two
kinds and nine nodes, with tests. 4. Monsters fitted. 5. People fitted. 6. Names and words. 7. Tests
green, bugs planted. 8. Capture sheets. 9. "As built", the log, the decisions, the tech design, the
hand-over. Committed by explicit paths; not pushed.

## As built (2026-12-22)

Built on the user's words "finish all milestones" and "finish the game": **every choice a working
choice, not the user's approval, and theirs to change.** All tests pass (1,811; 1,788 before).
Seen in capture shots and in zoomed strips of the sheets (`docs/progress/wasteland/N5/`) and in the
tests; **not played by hand.** No save, number, drop, hit box, speed, health, damage or behaviour of
a monster that existed changed.

### What changed on the screen
- **The eight people** are the same eight in the holdout's clothes, darker, patched and layered:
  Bram's moss-green coat and rope belt, Tilda's dark shirt and patched leather apron, Wenna's faded
  plum dress with odd squares and a grey shawl, Pip's rust-red jumper too big for him, Rolf's dented
  helmet and faded tabard, Oda's frayed hat and patched overalls, Edda's grey wool wrap, Henrik's
  olive oilcloth coat. Each is told apart by what told them apart before (beard and staff, bun,
  braid, small and blond, helmet and spear, straw hat, crook, reed hat). The five who walk about
  walk in the same clothes.
- **The seven monsters** are things of "the engines stopped":
  - the **Tamper** (was the Slime): a dented iron pot on one sprung foot with a dark lamp glass,
    that still hops;
  - the **Lampmoth** (the Bat): a soot-grey moth, wings folded at rest and spread in flight;
  - the **Breaker** (the Goblin Archer): a hooded figure in dusty cloth, face wrapped, with a
    short bow;
  - the **Straylight** (the Bogwisp): a thin blue-white flame, a burst of light when it flares;
  - the **Ram Engine** (the Cragboar): a low riveted engine with a ram plate and a lamp, on
    wheels; its lamp brightens as it winds up, and dazed it lies slumped to one side;
  - the **Iron Vigil** (the Iron Warden): the dead watch engines' hooded lamp drum on braced
    struts; its gaze is its lamp lit amber;
  - the **Crypt Pall** (the Crypt Shade): a hanging clot of soot with two pale lights, drawn in
    tight when bound.
- **Words:** each monster's shown name, and the name only in the lines that named one (the list
  is below). The item Wisp Ember is the **Stray Ember**.
- **By night** each of the South Field, the North Fields and the Old Wood has two more Lampmoths
  and one more Breaker, out from 20:00 until morning. Everything met out of doors at night shows
  in the dark, as before.
- **Dead lamp posts:** two stand by the road on each of those three maps, dark at every hour, the
  glass broken and an arm of the crossbar hanging. Hearthvale's three still burn from dusk to dawn.

### Every new shown name
Tamper, Lampmoth, Breaker, Straylight, Ram Engine, Iron Vigil ("the Vigil"), Crypt Pall ("the
Pall"), Stray Ember. Ids, file names, flags, node names and class names are as they were (`slime`,
`SlimeA`, `south_field_slimes_beaten`, `keep_warden_beaten`, `wisp_ember`, `Boss`, `ShadeBoss`...).

**The lines that changed, a name for a name:**
| Where | Now |
|---|---|
| Rolf | "About those tampers...", "The tampers are dealt with.", "Mind the breakers on the high ground.", "Tampers have got into the South Field again" |
| the bounty (`slime_bounty`) | "Tampers in the South Field"; "the three tampers" in its journal and objective; "The tampers are beaten." |
| Henrik | "Straylights, we called them."; "kept the lights off the boards"; "The lights rise over the pools" |
| the lanterns' quest | "three stray embers" (journal and objective); "Straylights rise after dark"; "a straylight that drifts into their light" |
| Bram | "The keep is quiet. The Vigil fell."; "The Pall is gone."; "bound a Pall under our chapel, and set the Vigil to watch it. With the Vigil fallen" |
| the chapel's plaque | "BOUND THE PALL WITH LIGHT." "While the Vigil keeps its watch" |
| the keep's plaque | "THE VIGIL WAKES" |
| the two endings | "The Iron Vigil lies still"; "The Pall is gone" |
| the main quest's journal | "The Iron Vigil has fallen"; "The Pall is gone." |

**One line lost a word besides:** the lanterns' quest's first journal line was 149 letters and the
quest log's limit is 150; with the longer names it was 153, so "rise there after dark" is "rise
after dark" (147).

### Every number set
| What | Value | Where |
|---|---|---|
| Lampmoth of the night (`night_moth`): health, speed, sight | 2, 69, 83 | `data/enemies/night_moth.json` (the day Lampmoth's 1, 60, 64 as the night's rule makes them) |
| its touch, push and drops | 1, 20; a heart 1, nothing 2 | the day Lampmoth's own |
| Breaker of the night (`night_breaker`): health, speed, sight | 6, 37, 146 | `data/enemies/night_breaker.json` (the day Breaker's 4, 32, 112 as the night makes them) |
| its touch, push, shot | 1, 24; damage 1, speed 120, every 1.6 s | the day Breaker's own |
| its drops | 3 chits weight 4 (the day's 2, doubled as the night doubles it), 3 arrows 2, a heart 1, nothing 1 | |
| How many | 2 Lampmoths and 1 Breaker a map, 9 in all | the three scenes |
| Where lamps burn | `["village"]` | `data/rules/lamps.json` |
| Dead lamp posts | 6, two a map | `tools/greybox/build_maps.gd` |
| Where the Vigil's gaze glows | (0, -17) from its feet (was (0, -31.5)) | `Boss.EYE_AT`, draw only |
| `data/rules/night.json` | unchanged (1.5, 1.15, 1.3, 2.0) | |

**The cells** (each on open ground, more than five cells from where he arrives, on no cell of
anything else):
| Map | Dead lamp posts | Lampmoths | Breaker |
|---|---|---|---|
| South Field | (22, 10), (25, 16) | (23, 11), (24, 17) | (13, 12) |
| North Fields | (19, 23), (13, 8) | (18, 22), (12, 7) | (27, 9) |
| Old Wood | (17, 9), (12, 18) | (16, 10), (13, 19) | (25, 13) |

### In code
- `data/rules/lamps.json`, `LampRules` (`core/time/lamp_rules.gd`, pure), the rule set `lamps` in
  `DataRegistry` (checked as it loads: a list, of ids, each once, each an area).
- `GreyboxTiles`: `prop_lamp_dead` at the end of `PROP_KINDS` (atlas cell (7, 9), which was
  free), `LAMP_LIT`, `LAMP_DEAD`. `Ambience.darken_lamps(layer)`. `AreaController.lamps_burn_here()`
  and `dead_lamps`; `_add_ambience()` darkens before the tile lights are found.
- `Enemy.shows_in_the_dark()`: met out of doors at night and not a light of its own. `setup()`
  tints by it; strengthening is as it was (never one of the night's own).
- `Boss.EYE_AT`. Nothing else in the monsters' code: every frame table is as it was.
- `tools/greybox/build_maps.gd`: six `lamp` props; the tile set and the three maps baked again (the
  scenes differ only by the six tiles and the order Godot wrote some nodes in).
- `tools/capture.gd`: shots 305 to 328.

### What differs from the plan
- **One call was wasted.** The plan drew the people at 16 px; the game's villagers are 22 rows
  tall and were made at 24 px. V1 (10 generations) is not used; V2 drew them at 24 px.
- **The Ram Engine is not a four-way character with clips.** M2 drew it at 24 px (the plan: 32)
  and its sides read badly; M4 drew it again at 32 px, and its thirteen frames are single
  candidates, with the step and wind-up of its front and back made by script (the stand bobbed or
  sunk a row, the lamp brightened). **It came out on wheels**, though the words asked for none: a
  quarry engine on wheels is kept. Cheaper by about 12 generations.
- **No clips for the moth, the light, the Vigil or the Pall:** their frames are separate candidates
  of one call each, and one frame each by script (the Tamper squashed, the moth's wings sheared up).
- **The dead lamp post is the game's own lamp tile changed by script,** not one of M1's eight: so
  it is plainly the same post, dark.
- **`Enemy.WISP_COLOR` did not move:** its colour is still in the Straylight's core.
- **`Boss.EYE_AT` moved** (not in the plan): the Vigil's glass is lower on the picture than the
  Warden's visor was. It only says where the gaze's glow is drawn.
- **The plan's "a monster met at night that is not a light is tinted"** is `shows_in_the_dark()`,
  as written.
- **One word left a journal line** (above).

### What fits badly
- **By day the Lampmoth and the Tamper are harder to see than the bat and the slime were:** grey
  and rust on dry earth, where violet and green stood out. Each has a dark outline and moves; at
  night all show in the night's tint. If the user finds them hard to see, a paler wing or a
  brighter lamp glass is a small change by script.
- **The Ram Engine's side is 22 to 26 px long; the boar's was 30.** Its hit box and its touch are
  the data's and did not change, so from the side it reaches a pixel or two past what is drawn.
  Its "step" from the front and behind is a bob of one row, not turning wheels.
- **The Breaker's drawn bow is cut at the frame's edge** in the side view (16 px), as the goblin's
  nearly was.
- **Pip is three rows shorter than PixelLab drew him** (two rows of hair and one of jumper out, by
  script), so he is as small beside the others as he was.
- **Rolf's spear** was missing from one walking frame and was put back by script from the next.
- **A Tamper or a Ram Engine that leaves a chit or a heart is odd,** and so is a moth that leaves
  a heart: drops are N11's numbers, and scrap has no use until N6.
- **The tale's words are a name for a name:** "Sir Aldric bound a Pall under our chapel, and set
  the Vigil to watch it" is still the cosy game's tale; N10 writes the new story.
- **Old shots and tools keep their old names** (`12_south_field_slimes`, the playtest scenarios
  `warden`, `shade`, `charger`, node names like `BogwispA`): file and code names, never on screen.
- **The dead lamp post is a small picture** (one cell): at the outdoor zoom it is a thin dark post.

### Tests
- **New (23):** `tests/core/time/lamp_rules_test.gd` (5) and `tests/world/wasteland_nights_test.gd`
  (18): the lamps lit in the village and dead on the three maps, their picture, no light from one at
  night, no way blocked; the two monsters of the night as data, lying low at noon, out at night as
  their data says, tinted, clear of ways in and of everything else, rising if night falls while he
  is there; a Straylight never tinted; the bounty still three; every shown name; **no word the
  screen shows keeps an old name** (it reads every data file's words).
- **Moved with what they hold:** the palette's blocks and count (276, `creatures` 9); the registry's
  list of enemies (nine); the Cragboar art test (the sides longer and lower than the front, by less
  than the boar's); the names in `bogwisp_test`, `charger_test`, `friends_open_test`, `henrik_test`,
  `quests_test`, `story_test`, `story_days_test`, `crypt_test`, `ending_test` and `menus_test`; and
  four tests that took every monster of a countryside map to be out by day (`countryside_test`,
  `south_field_test`, `night_test`, `nature_test`) now pass over the ones lying low.
- **Checked by planting bugs:** thirty-one, one at a time, in `LampRules`, `Ambience`,
  `AreaController`, `Enemy`, `GreyboxTiles`, the registry, the two data files, the names and a
  scene. The tests caught all thirty-one.

### PixelLab
90 generations (the plan: about 110, never more than 200): 1,209 before, **1,119 left** (240 of the
pivot's 500 spent; the month refills on 2026-12-28). Every call, its words and which candidate became
which frame: `art/pixellab/prompts.md`, "Wasteland N5". No job said it failed.

### Every working choice (none is the user's approval; each is theirs to change)
1. The seven shown names and "Stray Ember".
2. What each monster is (the table in section 2), and that the Ram Engine rolls on wheels.
3. The eight people's new clothes.
4. Two kinds by night (a Lampmoth and a Breaker of the night), nine nodes, where they stand, and
   their numbers (the night's rule applied to the day kind, no stronger).
5. `data/rules/night.json` left as it is.
6. Six dead lamp posts on the three countryside maps, where they stand, and that only Hearthvale's
   burn (`lamps.json`).
7. The dead lamp post's picture.
8. No drop changed; no item icon changed.
9. One word dropped from a journal line to fit the quest log.

### For the phases after
- **N6 (gather and dig):** keep the six lamp cells and the nine night cells clear (the table
  above), or move them with the tests. `AreaController.enemies()` lists the night's monsters at
  every hour: by day they are `lying_low` with no brain. Scrap as a drop of the Tamper and the Ram
  Engine waits for scrap to have a use.
- **N8 (a new map):** its lamp posts are dead unless its id is in `lamps.json`; its night monsters
  are nodes with `enemy_id` `night_moth` or `night_breaker`.
- **N9 (weapons):** the Breaker carries a short bow; M2 has spare Breakers in other poses.
- **N10 (settlements and the story):** relight a map by adding it to `lamps.json`. **V2 has 56
  spare people at 24 px** (seven more of each of the eight) and M2 seven more Breakers: settlers
  and others without a new call. The tale, the quests' titles and every villager's words are still
  the cosy game's but for the names.
- **N11:** the night's numbers and the drops; a tip or a help line about the dark roads and the
  night, if wanted; the old capture shots' names.
