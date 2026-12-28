# Tabbyhollow — Roadmap

# The main game (`prototype/`)

The main game since the user's word of 2026-12-28: "Yes, make it main".

| Step | What | State |
|---|---|---|
| **S1** ✅ | The small version: the bunker, the garden, the street, and one of every kind of mechanic (`docs/progress/prototype-plan.md`) | Built 2026-12-28 (b929553). The user played it into day 2: "it looks so good!" |
| **S2** ✅ | It becomes the main game: `CLAUDE.md`, the GDD and this roadmap say so; it calls itself Tabbyhollow | Done 2026-12-28 |
| **S3** ✅ | The cat world, step 1: the new story, the crew as cats, the enemies, the weapons and things, the street with future ruins, the machine sun, in the three zones there are (`docs/progress/cat-world-plan.md`) | Built 2026-12-28, on "Yes, build it". The user has not said yet how it came out |
| **S4** ✅ | The cat world, step 2: the crew live and work in the bunker, and one comes along and fights beside him (`docs/progress/crew-plan.md`) | Built 2026-12-28, on "start on the crew in the bunker". "it looks good and feels good but lets focus on the gameplay" |
| **S5** ✅ | The cat world, step 3: the plan table, the works that rebuild the bunker into a society, the new ending (`docs/progress/society-plan.md`) | Drawn up 2026-12-28 on "Yes, draw it up", and built the same day in three pieces: the table, the water, the kitchen with Hazel and the food pot, on "With the food pot"; the star forge with Soot, the closed room with Fern and the sun as a part of the plan, on "Build the next group"; the light with Dot and Button, the school, and the feast that ends it, on "Build the last group". The user has not played any of it yet |
| **S6** | The cat world, step 4: new places for missions, one at a time, each drawn and tested | Waits for the user's word |

S4 to S6 follow from the story the user asked for on 2026-12-28 and from what they chose ("One comes with
you", "In new places too"); how each is done is a working choice.

**Beside those, ideas to choose from,** not plans; none is built before the user asks for it:
- **Settle the feel:** the user plays on to the Tall One and the ending, and says what is too hard, too easy
  or too slow, and how it sounds.
- **A game that runs without Godot,** to give to a friend. (On the user's own computer "Play Tabbyhollow", a
  shortcut in the project folder, opens it with a double click since 2026-12-28. It is not in git, and it
  names one version of Godot: make it again after Godot is upgraded.)
- **New sounds for the new things:** the Tall One and the pulse caster still sound like a clock and a bow.
- **More in the three zones:** more cats, errands, enemies, dishes, things to build.

---

# The big game

Finished as far as it was planned, and kept as it stands. Nothing more is planned for it. The rest of this
file is its roadmap, unchanged.


*Called Hearthvale until 2026-12-04; the village in it keeps that name.*

Goal: a **vertical slice**: Hearthvale, the countryside beyond it, and the first dungeon with its boss. It
should prove that exploring, fighting and solving puzzles is fun. Everything uses placeholder art.

Milestones are **H0–H9** (the earlier M1–M4 in `docs/progress/LOG.md` belong to the abandoned water-level
design, kept on the `water-version` branch). Work in order; stop after each and report against its acceptance
criteria.

---

## H0 — Land reset ✅
Water, boat, sea and Network Key removed; land-only terrain (stairs, one-way ledges, solid tiles); hearts in
GameState and on the HUD; the Hearthvale village greybox as the start.
**Done when**: tests green; the game starts in the village with 3 hearts; stairs and ledges work; buildings are solid.

## H1 — Village life ✅
- Doors into house interiors and back (area transitions with entry points; GameState remembers the area).
- Villagers with data-driven dialogue (DialogueRunner + text box), signs to read.
**Done when**: you can enter two houses and come out the same door; a villager's dialogue (with a choice that sets
a flag) plays from data; the flag survives leaving the area.

## H2 — Sword & hearts ✅
- The Wooden Sword (picked up in the village), an arc swing, hitboxes and hurtboxes.
- Taking damage: knockback, brief invincibility, hearts going down; heart pickups; death and respawn.
- A training dummy to hit.
**Done when**: the sword hits the dummy only in front of the hero; touching a hazard costs half a heart with
knockback and invincibility frames; at zero hearts the hero respawns at the area entrance with full hearts.

## H3 — Enemies ✅
- Slime, goblin archer and bat from `data/enemies/*.json` (health, speed, damage, behaviour, drops).
- An AI state machine (idle, wander, chase, attack, hurt); grid-checked movement like the hero's.
- Drops: hearts and coins.
**Done when**: each enemy patrols, notices, attacks and can be beaten; drops follow data; enemies respect cliffs,
ledges and solid tiles.

## H4 — Items & weapons ✅
- Inventory and equipment: one item on the item button, an item menu.
- Bow and arrows (ammo), bombs (fuse, blast); coins and the village shop.
**Done when**: arrows and bombs hurt enemies and run out; the shop sells them for coins; the equipped item survives
a save.

## H5 — Dungeon framework ✅
- Rooms with a camera per room and doors between them; small keys and locked doors; the big key and boss door;
  shutter doors.
- Dungeon state (opened doors, keys held, chests opened) in GameState.
**Done when**: a three-room test dungeon needs a small key to progress, remembers opened doors after leaving, and
the boss door needs the big key.

## H6 — Puzzles ✅
- Push blocks, pressure plates, switches (sword or arrow), cracked walls (bombs).
**Done when**: one room per mechanic works, and one room combines two mechanics with more than one solution.

## H7 — The first dungeon & boss ✅
- The keep: 8–12 rooms using H5/H6, the bow as its item, a boss whose weak point needs the bow, a heart container.
**Done when**: the dungeon can be finished start to end; beating the boss adds a heart.

## H8 — The countryside ✅
- Fields and forest between Hearthvale and the keep, enemies, a secret or two, a heart piece.
**Done when**: you can walk from the village to the keep and back, with at least one optional secret.

## H9 — Save, menus & playtest ✅
- Title screen, save/load from a menu, pause, settings; fixes from playtesting.
**Done when**: a new player finishes the slice in 30–60 minutes with no developer help.

---

# Phase 2 — From slice to small game (approved 2026-11-08)

Goal: grow the slice into a small, complete game of about **2 hours**:
- it feels and sounds good
- it looks good: a blue-suited hero and pixel art everywhere
- the world we have is richer and more detailed, rather than bigger
- villagers give small quests
- a second dungeon is built around a new item
- a light story leads to an ending

Same rules as the slice:
- Work milestone by milestone, H10 onwards; stop after each and report.
- No external assets. Sound, music and art are made in code, the way the hero's sprite and the tiles already are.
- Change the GDD before adding a mechanic it doesn't describe.

## H10 — Feel & sound ✅
- **Sound effects**, made in code (a small synth in `tools/`, baked to WAV files the way the tiles are baked to a
  PNG):
  - swings and hits; enemies hurt and beaten
  - pickups; doors, chests and keys
  - arrows, bombs, crystals and blocks
  - the Warden's stomp, clink, gaze and fall
- **Music:** a short looping tune each for the village, the countryside, dungeons and the boss, from a code
  sequencer.
- **Juice:**
  - a brief freeze when a hit lands
  - screen shake for bombs and the Warden
  - dust and sparkle particles
- **Settings:** music and effects volume, kept with the other settings.

**Done when**: every action above makes its sound, each area plays its tune and the boss fight its own, volume
settings work and persist, and a playtest says the game feels better, not noisier.

## H11 — Hero & graphics ✅
- **A new hero sprite** with a **blue suit** (hood and tunic, gold trim, belt and buckle), more detail and shading,
  and arms that swing on the walk. Still painted in code from ASCII art. The leftover "Network Key" from the old
  design goes.
- **Pixel art for every actor**, painted in code like the hero, replacing the placeholder shapes: villagers,
  slimes, goblin archers, bats, the Iron Warden, items and pickups, chests, doors and puzzle pieces.
- **Better tiles:** a raised-floor dungeon tile (no more dirt-path ledges), richer walls and floors, and gently
  animated water.

**Done when**: no placeholder shapes are left, screenshots of every area read clearly, the hero wears blue, and
tests stay green.

## H12 — A more detailed world ✅
More to see and do in the areas we have, instead of new ones:
- **Denser, livelier places:**
  - Hearthvale gets a market stall, crates and barrels, a washing line, a well bucket, more fences and paths.
  - Interiors get furnished.
  - The fields and the wood get more props and decoration.
- **Ambient life:** butterflies over flowers, chickens in the village, fireflies in the wood, drawn in code.
- **Grass and pots** to cut and break, with data-driven drop tables (hearts, coins, arrows, bombs), as GDD §5 and
  §8 promise.
- **More villagers** with something to say, and three more heart pieces hidden in the existing areas (four make a
  heart), with a HUD counter.

**Done when**: every outdoor area and interior has new detail in its screenshots; grass and pots drop what their
data says; all four heart pieces can be found; and the map is no bigger than before.

## H13 — Quests ✅
- `QuestRunner` (TECH_DESIGN §7): quests as JSON stages with objectives, using the existing conditions and
  effects. Adding a quest needs no new code.
- Two or three small villager quests with rewards, for example a lost item found in the countryside, or a
  delivery. A bigger quiver or a heart piece are possible rewards.
- A quest log in the pause menu. Quest progress is saved.

**Done when**: each quest starts, advances and finishes from data alone; the log shows where each stands; progress
survives a save; and a new quest can be added by writing only a JSON file.

## Art pass 2 ✅ (user's request, between H13 and H14)
Better graphics, a better-looking hero with better animation, and houses that look more medieval. No new
mechanics, areas or content. Plan and checklist: `docs/progress/art-pass-2-plan.md`.

## H14 — The second dungeon & boss ✅
Built as the **Chapel Crypt**, with the **Lantern** as its item and the **Crypt Shade** as its boss (choices and
reasons in `docs/progress/H14-plan.md` and DECISIONS).

- A second dungeon of 10–14 rooms, entered from somewhere in the existing world (no new region), built around a
  **new item** chosen in this milestone's plan: a boomerang that stuns and fetches, or a lantern for dark rooms
  and torches.
- **Pits** (deferred since H6): falling costs half a heart and puts the hero back at the edge. Blocks can fill
  them.
- A second boss whose weak point needs the new item. The **Iron Sword** (GDD §5) is a reward.

**Done when**: the dungeon can be finished start to end, its puzzles need the new item, the boss can only be
beaten with it, pits work, and the Iron Sword does more than the wooden one.

## H15 — Story, ending & playtest (built; the playtest is still to run)
The story and the ending are in. The "done when" below needs new players: `docs/progress/H15-playtest.md` is the
guide for running it, and what it finds gets fixed afterwards.

- A light story that ties the two dungeons together (still short: GDD §11), told through villagers and signs, and
  a real ending after the second boss.
- Fixes from a full playtest with new players.

**Done when**: a new player finishes the game in about 2 hours with no developer help.

---

## Art pass 3 (user's request, after H15): step 1 ✅
A warmer, softer look, everywhere at once: colour and outlines. No new mechanics, areas or content. Later steps
(bigger trees, richer ground, the menus' look, the villagers) only if wanted. Plan and checklist:
`docs/progress/art-pass-3-plan.md`.

---

# The pivot (P1–P4)
On 2026-11-12 the user changed the game's direction: a story-driven RPG with survival and farming, in a modern
pixel-art look, with cherry blossom trees in the village. The audit, the options and the nine decisions the user
approved are in `docs/progress/pivot-plan.md`. H15's "done when" (a new player finishes in about two hours) is
replaced by P4's.

Rules for every step: the architecture stays (pure logic with tests, thin scenes, state in `GameState`, signals
on `EventBus`, content as JSON); no external assets; a save format change needs a version and a migration; each
step ends with tests green, a commit, screenshots and a stop.

## P1 — Visual overhaul
A modern, cosy pixel-art look of the game's own. **No collision or hitbox changes**, except the cells of the new
cherry trees, which are listed and approved before they are baked. Every area is photographed before and after.

- **1a — The frame.** 640x360 on the same 16-pixel grid; indoors and in dungeons the camera shows the room at
  twice the size; every screen laid out again; a HUD with room for hearts and an energy bar (hidden until P2);
  window sizes of 2x, 3x and 4x.
  **Done when**: every area and screen fits the new frame, rooms sit in the middle at twice the size, and all
  earlier tests pass.
- **1b — Light.** One ambient colour per area and a real light at each lamp, hearth, candle, torch, crystal and
  the lantern, in place of the glow sprites and the show-only gloom; soft shadows. The crypt's dark stays a rule
  (`LightRules`), drawn with the same lights.
  **Done when**: what the crypt's rule says is lit is what is drawn lit, and the frame cost is measured.
- **1c — Ground and nature.** A new palette and selective outlines; terrain; tall trees the hero walks behind;
  cherry blossom trees with drifting and settled petals; wind in grass, leaves and cloth; water with ripples,
  foam and reflections; mist in the Old Wood.
  **Done when**: the hero is never hidden behind a tree, and reachability is unchanged but for the listed cells.
- **1d — Buildings, interiors and dungeons** in a taller three-quarter view.
- **1e — Characters.** The hero taller, hood down, with six-frame walk and run and a drawn three-frame attack;
  idle animations for villagers and animals (villagers breathe and blink; a chicken standing still blinks);
  enemies in the new palette (theirs since 1c; not redrawn).
  **Done when**: swing timing, hits, speed and collisions are untouched.
- **1f — UI polish.** Frames, a second larger letter face for headings, the title screen; and the HUD's corner
  slimmed (carried over from 1a, where it covered the corners of dungeon rooms).

## P2 — Energy, food and time
Energy apart from hearts (GDD §5); food and cooking at the hearth; a day of 14 real minutes with light that
follows the hour; sleeping ends the day, refills and saves; shop and villager hours; tougher monsters at night;
the hero's home (the thatched cottage, a door and a one-room interior). The HUD shows hearts, energy, the clock
and the day. Save version 2, with a migration from version 1.
**Done when**: the energy rules, food effects, recipes and the clock are unit-tested, an old save loads, and a
day can be played from waking to sleeping.

## P3 — Farming
A plot of 18 cells by the hero's home; a hoe, a watering can and seeds on the item button; crops that grow by
the day and wither unwatered; five crops as data; a buy-and-sell list at Tilda's shop.
**Done when**: growth is unit-tested, and a crop can be planted, raised, harvested, eaten, cooked and sold.
Built in three steps (`docs/progress/P3-plan.md`): **3a** the plot and the tools (save version 3), **3b** seeds
and crops, **3c** the shop's list and the meals. **Done on 2026-11-13**: growth is unit-tested, and one test
plants, raises, harvests, eats, cooks and sells a crop (`tests/world/farm_round_test.gd`).

## P4 — RPG and story
Proposed in full before it is built, and kept small: the story spread over days (Elder Bram's quest opens after
the first crop), three skills that rise with use, friendship through talk and gifts, more side quests in the
quest data format, and an ending screen with days, crops and friendships.
**Done when**: a new player finishes the main story in six to eight in-game days with no developer help.

The proposal (`docs/progress/P4-plan.md`) was approved as written on 2026-11-13. Four steps:
- **4a — The story over days.** *Built 2026-11-13.* A main quest from the first morning, Bram's quest after the
  first crop, the keep's gate chained until then, the crypt open the morning after the keep. Save version 4.
- **4b — Skills.** *Built 2026-11-13.* Combat, farming and cooking rise with use and make their work cheaper
  (cooking: dishes richer). Shown in the pause menu.
- **4c — Friendship and gifts.** *Built 2026-11-13.* Villagers as data, a point for the day's first talk,
  one gift a villager a day, five marks, and a Friends page in the pause menu.
- **4d — Side quests, recipes and the ending.** *Built 2026-11-14.* Four favours and three recipes at two
  marks, a present at four, a quest log that scrolls, and the ending's three new lines.

All four steps are built, and **P4's "done when" was met on 2026-11-16:** the user played a whole game from
the title to the ending (on day 5, a day sooner than the six to eight aimed at; the user knows the game, so
a player new to it is still untried). The roadmap is finished.

## After the roadmap: Willowmere
One new area and one new enemy, at the user's request of 2026-11-17 (`docs/progress/willowmere-plan.md`,
approved as written). Three steps:
- **W1 — The marsh by day.** *Built 2026-11-17.* The map and its tiles, the way from Hearthvale, forage,
  Marsh Stew, a heart piece, mist, fireflies and a tune.
- **W2 — The marsh by night.** *Built 2026-11-17.* The Bogwisp: it drains energy, and only light makes it
  solid. Thicker mist after dark.
- **W3 — Old Henrik.** *Built 2026-11-17.* An eighth villager, his favour, the marsh lanterns and Ember
  Tea. The fight and the favour were played through in a real window by a script. The user played the marsh
  by day and by night on 2026-11-17 ("feels right" both times); the favour has been finished only by the script.

## After the roadmap: mining and crafting
At the user's request of 2026-11-17 (`docs/progress/mining-crafting-plan.md`, approved as written), in
three phases with a stop after each:
- **Phase 1 — Mining.** *Built 2026-11-17.* The Old Quarry (an entrance hall and nine floors in three
  bands), the Pickaxe, rocks and ore rolled anew each day, the lift, the Mining skill, a tune.
- **Phase 2 — Crafting.** *Built 2026-11-17.* The workbench and its list of thirteen recipes, the furnace
  (ore to bars overnight), the storage chest, a standing lamp and a woven rug, wood from branches and
  stumps, copper and iron hoes, cans and pickaxes, the sprinkler, the Miner's Lantern. The user tried
  the workbench the same day ("feels right"); the chest in use, a night of the furnace and the plot
  with the new tools have been played only by the tests.
- **Phase 3 — Balance.** *Built and tuned 2026-11-17.* Tilda buys ore, bars and
  crystals. Wenna and Shepherd Edda each ask a favour at three marks (five coal; two iron bars). A script
  that presses real keys played eight days from a new game (`tools/play_days.gd`), and its report
  (`docs/progress/mining-balance-report.md`) sets a day in the quarry beside a day on the plot, early and
  late, and proposes which numbers to change. The user took all three proposals: a third off what Tilda
  pays, a slower Mining skill, and half the coal on floors 4 to 6. The days have not been played again
  with the new numbers.

## After the roadmap: the Homestead
At the user's request of 2026-11-17 (`docs/progress/homestead-request.md`; the plan,
`docs/progress/homestead-plan.md`, approved as written), a farm of the hero's own west of the village, in
five phases with a stop after each:
- **Phase 1 — The homestead and the home's move.** *Built 2026-11-18 and 19, in three steps.*
  - **1a, the move:** the lane's west end opened, the farm's map (40 by 30), the farmhouse as the hero's
    home (the same room the cottage was), the old cottage locked, the field of 12 by 6 with the old plot
    as its clear corner, a pond, save version 6, and the story's words.
  - **1b, the overgrowth:** 145 weeds, bushes, logs, stumps, rocks, boulders and great boulders, as data;
    cleared for good by the sword and the pickaxe; fibre; boulders that want a better pickaxe; no tilling
    under any of it.
  - **1c, the rest:** the farm's two tunes; the playtest scenarios `homestead` and `farm`; the capture
    shots moved and nine added; `tools/play_days.gd` taught where home and the plot are.
  - **Not played by a person:** by the tests, and for two days by `tools/play_days.gd` at four times
    speed. The user reviews before phase 2.
- **Phase 2 — Placing things.** *Built 2026-11-19, in two steps.* Build mode and fifteen things to
  set down.
  - **2a, the rules and the mode:** *built.* `Placement` and its refusals; what is set down kept in
    the homestead and the save (still version 6); build mode (B, the ghost, the build bar, a left
    click to set down and a right click to take up); the three paths, the fence and the gate;
    collisions and sorting.
  - **2b, the rest of the list:** *built.* The two floors, the hedge, the lamp post (lit from dusk to
    dawn), the bench, the three flower beds, and the oak and cherry saplings, which grow into trees;
    the hand, which lifts a thing and sets it down elsewhere; the workbench's "Make" and "Place"
    tabs; Tilda's hedges, flower beds, saplings and fibre.
  - **Not played by a person:** by the tests, the pictures, and a second of real keys and mouse sent
    by a script. The user reviews before phase 3.
- **Phase 3 — Buildings.** *Built 2026-11-19, in three steps.* A Well, a Silo, a Coop, a Barn and a
  Shed, and the Big Coop and the Big Barn.
  - **3a, plans:** the workbench's "Build" tab; kits; building sites that stand the next morning; the
    Well; the Silo; the meadow's tall grass and hay.
  - **3b, rooms:** the Coop, the Barn and the Shed with their insides and doors that follow them; the
    shed's two chests and second furnace; the two upgrades.
  - **3c, moving and pulling down:** the hand moves a building with what is in it; an empty one is
    pulled down for half its materials.
  - **Not played by a person:** by the tests and the pictures. The user reviews before phase 4.
- **Phase 4 — Animals.** *Built 2026-11-19, in three steps.* Chickens, sheep and cows.
  - **4a, the rules:** animals as data; the herd's morning and pastures; Farmer Oda's stall and list;
    the save (still version 6).
  - **4b, in the world:** the three animals out in their pastures by day and in their rooms by night;
    one right click pets and takes; their sounds.
  - **4c, into the rest:** the egg, the wool and the milk sold, cooked (three dishes), given and woven
    (cloth, a wool blanket); Farming rises by tending.
  - **Not played by a person:** by the tests and the pictures. The user reviews before phase 5.
- **Phase 5 — Balance.** *Not built.* Two favours, ten days played, and the numbers settled.

---

# The wasteland pivot (N0–N11)
On 2026-12-16 the user changed the game's direction again: a post-apocalyptic survival game with sandbox
digging and building, top-down, reworked from what is built. The audit, the user's four choices, the
three settings, the twenty decisions (all approved as recommended, the same day) and the risks are in
`docs/progress/wasteland-pivot-plan.md`. Everything above this part is the cosy game, finished, and kept
on the branch `cosy-version`.

Rules for every phase: the architecture stays (pure logic with tests, thin scenes, state in `GameState`,
signals on `EventBus`, content as JSON); art is PixelLab's on the master palette, each call logged; a
save format change needs a version and a migration; each phase begins with a short plan of its own
(`docs/progress/N<n>-plan.md`), which lists every new name, creature, thing and screen and checks that
none is another game's; each ends with tests green, a commit, pictures and a stop; **a phase begins only
on the user's word.** A phase's "done when" is written in its own plan and copied here when the plan is
approved.

| Phase | What | Size | Save |
|---|---|---|---|
| **N0** ✅ | Housekeeping: the cosy game kept on `cosy-version`; `CLAUDE.md`, the GDD and this roadmap rewritten. Done 2026-12-16 | small | none |
| **N1** ✅ | *Built 2026-12-16 (0762efb): Look B, "dust", the working choice, not picked by the user's eye.* The look, in stills: two or three looks of one village screen and one field screen for "the engines stopped", the vibrant and a dustier palette both shown. The user chooses by eye. Nothing in the game changes | small | none |
| **N2** ✅ | *Built 2026-12-16 (df4cc2b, baa20ee): the dust look on every screen, a working choice; seen in capture shots, not played by hand.* The ground and the sky: the chosen look in the game (ground, edges, water, ground details, the palette if remapped, the hour's light and the grade). No collision, map or rule changes | medium | none |
| **N3** ✅ | *Built 2026-12-22 (04c9327, 48e384d): patched houses, poor rooms, scavenged props, dead watch engines where the standing stones were, rubble on the land, a new title and two road signs; a working choice; seen in capture shots, not played by hand. Left for later: dead lamps (N5); great hulks, scrap heaps and roof patches one by one (N6, N8); the homestead's name (N10).* Ruins: houses, insides, walls and props repainted in place; the homestead's overgrowth as rubble and scrub; the title; the areas' names and the signs' words | medium | none |
| **N4** ✅ | *Built 2026-12-22 (912a7a7, 0c6a294, cc0ad85, fdba33e): thirst and the flask, eighteen things to search, Tilda's daily limits, the coin shown as a chit, the unfed night, save version 7 in a folder of the new game's own; every number a working choice; seen in tests, capture shots and a two-day scripted trial, not played by hand.* Thirst and scarcity: the flask and the thirst bar, things to search in the ruins that exist, the shops' daily limits, the empty-stomach rule. Every number put to the user. The new game's own save place | medium | **v7** |
| **N5** ✅ | *Built 2026-12-22 (2c6250b, bdaa2f5, ad877cf, fe3d679): the eight people in patched clothes on their own frames; the seven monsters redrawn and shown as the Tamper, the Lampmoth, the Breaker, the Straylight, the Ram Engine, the Iron Vigil and the Crypt Pall (ids kept, no number or behaviour changed); two Lampmoths and a Breaker out by night on each of the three countryside maps; six dead lamp posts there, Hearthvale's still lit; every name, picture and number a working choice; seen in capture shots, not played by hand.* People and monsters: the eight re-dressed, the seven monsters redrawn on their own frames with new names, more that appear at night | medium | none |
| **N6** ✅ | *Built 2026-12-22 (4c131c9, e1957ad, 2a5a708, 292a22b, 8285e68): a zone on each of the South Field, the North Fields and the Old Wood (295, 243 and 430 cells, never shown), with a test that the whole zone walled up cuts off nothing; scrub, thorn and rubble to clear for good, old timber that is back after four mornings, two more scrap heaps a map; the Shovel (4 Scrap, 2 Wood) and dug earth, with what comes up rolled once a cell; Clay; still save version 7; every number and place a working choice; seen in tests and capture shots, not played by hand.* Zones, part one: gather and dig on the three countryside maps (scrap heaps and rubble as data, the shovel, dug earth) | **large** | fields with defaults |
| **N7** ✅ | *Built 2026-12-22 (47c4f94, 5fea956, 39221c9, 7888489, f5ac60d): build mode on the South Field, the North Fields and the Old Wood, only on the zone's cells; the farm's fifteen placeables and five new things (the Watch Fire, the Clay Wall, the Plate Wall, the Plank Door, the Field Chest of 12 stacks); buildings and animals stay on his own land; tests that he is never locked in; a zone map holds 500 things, measured on the Old Wood (draw calls 1,158 before the drawing was reworked, 128 after, 101 empty; by night a load of 140 ms, over the line of 120); still save version 7; every number and name a working choice; seen in tests and capture shots, not played by hand.* Zones, part two: build there (walls, a door, a chest, a fire), with a test on every map that nothing built can lock him in or out, and performance measured | **large, the riskiest** | fields with defaults |
| **N8** ✅ | *Built 2026-12-22 (47e8422, 010d12a, 328b5c9, 49ae9c9, 237fd53), on the user's "finish all milestones": the Ploughlands (`ploughlands`), 80 by 45 cells, east of Hearthvale by a new road from the south road; a zone of 1,847 cells (half the map, not "almost all"); the old road, a waystation, a far steading, the Cut, the Sump, the Lookout, six dead watch engines, a breaking yard, a dry tower and the Great Plough; 22 things to search, five of them great hulks (a new kind, data only); 11 monsters by day and 6 more by night, all kinds the game had; it holds 1,000 things; it loads in about 210 ms and a thing set down costs about 6.5 ms, both twice an old map's; still save version 7; every name, number and place a working choice; seen in tests and capture shots, not played by hand.* One wide new map, only on the user's word after N7's numbers | large | none |
| **N9** ✅ | *Built 2026-12-23 (b4af982, 9ab5c3f, 7318c99, 9d461ad, bbedaa0, 443d621): the Plough Blade (hits 4, shorter, slower, twice the energy), the Harrow Pike (hits 3, reaches 28 px where a sword reaches 20, two cells to the left and right) and the Spring Bow (hits 3, a longer draw, its own Shard Arrows headed with Lamp Glass); four lines on the workbench's "Make" tab, made from Scrap, Engine Wire, Lamp Glass, wood and iron bars; one of each lying in the Ploughlands; each blade a slot of its own on the item bar, swung with the left click and Space while in hand; no old weapon's, attack's or monster's number changed; nothing sold, and no person or quest names them; still save version 7; every name and number a working choice; seen in tests, capture shots and films, not played by hand.* Scavenged weapons: two melee and one ranged, found and made | medium | none |
| **N10** ✅ | *Built 2026-12-23 (b81d32d to b53bd00): a new main story, "One Hearth More" (id `a_place_of_your_own`), twelve steps, five of them new and a guide to living out there; every person's words, the twelve favours, six of eight plaques and both endings rewritten; three new people (Gleaner Maud and Nell in the Ploughlands' waystation, Liftkeeper Hod in the quarry's hall); Oda's eggs go to Maud; the lamps on three roads burn after the ending; the homestead shown as "Your steading"; one new kind of condition, `found` (the plan had said none); still save version 7; every name and choice a working choice; the user played its start by hand, as far as the farmhouse's tools ("looks good and feels good"), the rest seen in tests and capture shots only.* Settlements and the story, proposed in full first: the main quest, the favours, the people's words, the dungeons' new reasons, the ending | **large** | none expected |
| **N11** ✅ | *Built 2026-12-24 (e0ad4cf to 20b423a): seven new tunes made in code (the title, Hearthvale, the steading by day and by night, the countryside, the Ploughlands, the night), with the pack's still playing in the marsh, the quarry, the dungeons, the boss fights and the ending; How to play in ten pages and nineteen tips in the new game's words; ten days played by script eight times, at four times life's speed (`docs/progress/wasteland-balance-report.md`), and three numbers changed on it: thirst 4 an hour (was 2.5), Tilda buys Scrap for 1 chit, a fall in a fight costs a tenth of his chits, 30 at the most (was nothing); three faults put right (a title that froze beside a save it couldn't read, a baked tune that played only its first fifth, two cells on the quarry's floor 6 with no way out); still save version 7; every number, tune and word a working choice, not settled by the user; the tunes heard by nobody, the rest seen in tests, capture shots and the script's days, not played by hand. What is open in the whole pivot is listed at the end of `docs/progress/N11-plan.md`.* Sound, help and balance: new tunes, How to play and the tips reworded, ten days played by script, the numbers settled with the user | medium | none |

After N3 the game looks like the new game with no rule changed; after N5 it plays like it. Not in the
pivot unless the user asks: the plan's section 10. **All eleven phases are built (2026-12-24).** From N1 on
they were built on the user's "finish all milestones" and "finish the game", without a review of each, so
their choices are working choices and the user's to change. Nothing further is planned.

---

## Later (not in phase 2)
A new region and a bigger world (moved out of phase 2 on 2026-11-08: detail first), more dungeons and items, key
rebinding, several save slots.
