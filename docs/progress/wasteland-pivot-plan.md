# The wasteland pivot: audit and plan

Asked for by the user on 2026-12-16, in their words: "change of plans the game is not a cozy game its a
survival post apolytipc game similiar to fallout but with terraria and minecraft sandbox elements".

This document is the plan only. **Nothing in the game has changed:** no code, data, art, map or save. Every
phase below waits for the user's approval of this plan, and each phase begins with a short plan of its own
and ends with tests green, a commit, pictures and a stop. Modelled on `docs/progress/pivot-plan.md` (the
pivot of 2026-11-12).

**Approved (2026-12-16).** Shown this plan's summary (the three settings, the phases, the recommendations
and the risks), the user: "Approve as recommended". All twenty decisions of section 11 stand as
recommended: the setting is **B, "the engines stopped"**. **N0 is done** the same day (the local branch
`cosy-version` at commit 2f2f0c1; `CLAUDE.md`, the GDD, the roadmap and `docs/DECISIONS.md` rewritten).
Each later phase begins on the user's word.

**The game stays its own.** It takes the *mechanics* of its genres (scarce supplies, scavenging, a world
that can be dug and built on) and nothing else from any other game: no names, creatures, factions, money,
gadgets, interface, look, humour or setting details of the three games named above, or of any other.
Section 5 says how each phase checks this.

## 1. What the user has decided (2026-12-16)
Each was the recommended option, put to the user by the coordinating session before this plan was written.

| # | Decided | What it means for the plan |
|---|---|---|
| C1 | **The view stays top-down**, as the game is now. Not side-on | The grid, the camera, the hero's frames, every map and all movement code stay |
| C2 | **Rework what is built into the wasteland.** The systems stay (energy, food, time, crafting, building, mining, farming, combat, saving); the world, the story, the people and the art turn post-apocalyptic, step by step. **The cosy game is kept safe on a branch of its own** | No fresh start. Most of the work is content and pictures; three systems are widened (section 4) |
| C3 | **Sandbox: a hand-made world with wide zones.** Maps stay hand-made, but he can dig, gather and build across wide stretches of them, not only on his own land. Not a generated world | The homestead's rules are widened to zones on other maps (section 4.2) |
| C4 | **The hero stays the grey tabby cat**, a cat survivor. His pictures stay; his clothes could change later | No work on `player_sheet.png` in this plan |

## 2. Where things stand
- **The roadmap is finished** and every plan after it but two: the sword plan's steps 3 and 4 (an eased
  sweep, the body's in-betweens) are not built, and the lava cavern's step 1, the polish plan's step C,
  the music pack and the energy bar of 300 are built with no approval recorded. **I would park all of
  these**: none is needed for the pivot, and none is touched by it.
- **Played by hand:** much of the cosy game (the whole story once, the farm, the cat, the glow, the UI's
  first two steps). Not played by hand: the Ember Hollow, the chests and the furnace in use, animals,
  most of the homestead's buildings. The pivot builds on some things only tests have played.
- **Size today:** 28 areas, 99 items, 7 kinds of monster, 8 villagers, 13 quests, 14 dishes, 43 crafting
  recipes, 5 crops, 5 buildings, 3 animals, 230 test files (about 1,700 tests), save version 6.
- **Art:** all PixelLab's, on one master palette of 187 colours. The whole game's art took 330
  generations. **PixelLab's balance on 2026-12-16: 1,359 of 2,000 left** (641 used), refilled to 2,000 on
  2026-12-28. None was spent on this plan. PixelLab's music and sound tools refuse on this tier.
- **One local commit is not pushed** (2f2f0c1, a record of the user's play of the farm). It belongs to
  the cosy game and should be in the branch that keeps it (decision 13).

## 3. The audit: what stays, what is re-themed, what changes, what goes
**Keep** = as it is. **Re-theme** = the code and the rules stay; names, words and pictures change.
**Change** = the code or the rules change. **Drop** = taken out.

**One rule keeps this affordable: ids stay, names and pictures change.** An item is still `turnip` in the
data, the save and the tests, whatever it is called and drawn as on the screen. The same for areas,
villagers, quests and monsters. Renaming ids would break most of the 1,700 tests and every save for
nothing the player can see. And **a tile is repainted in its own place in the atlas**, as PixelLab's
phases D and E did: every map changes its look with no map baked again and no collision moved.

### 3.1 Systems

| System | Verdict | Why, and what changes |
|---|---|---|
| Time, the day, sleep | **Keep** | A day as a budget is the heart of a survival game. The bed is in his shelter |
| Energy (a bar of 300) | **Keep** | It is already the survival meter: work, fighting and running spend it, food and sleep give it. No number changes without your word |
| Food and cooking | **Re-theme**, later **change** a little | Dishes are data: new names and pictures. To make food *needed* and not only useful, one rule is proposed (decision 7): a night's sleep on an empty stomach gives back less |
| Foraging (`ForageSpot`) | **Re-theme** and reuse | The same thing becomes "search a ruin" (section 4.1): a spot that gives something and comes back, or doesn't |
| Farming and crops | **Keep, re-theme** (decision 9) | Growing food in poor ground is a survival staple. Crops are data and pictures. Water becomes the scarce part |
| Shops and coins | **Change a little** (decision 8) | The counter (`Shop`, `ShopMenu`) stays. Proposed: fewer wares, a limit on how many of each a day (new, small), and the coin renamed as the setting's own trade token. No barter system |
| Skills | **Keep** | Four skills that only ease energy. A fifth (searching ruins) would be data and one hook, only if asked |
| Friendship and gifts | **Keep, re-theme** (decision 10) | The eight are data; their words are rewritten with the story. The rules are untouched |
| Quests and dialogue | **Keep** the system, **change** the content | `QuestRunner`, conditions, effects and openings all stay. The thirteen quests are rewritten or replaced in the story phase, in the same data format |
| The story's gates (`StoryGates`) | **Keep** the mechanism, **change** what they mean | Four flags gate the story today. A new story uses the same kind of gate |
| Mining, rocks, the daily roll, the lift | **Keep**, light re-theme | A disused mine is post-apocalyptic already. `MineRolls` is also the model for what a ruin or a dug cell gives (section 4) |
| Crafting, the workbench's three tabs | **Keep**, more recipes | The core of the genre, and already data. New recipes are files |
| The furnace and the chests | **Keep**; a chest he can set down anywhere in a zone is new (section 4.2) | |
| Build mode, placeables | **Change: widened** to zones on other maps (section 4.2) | The largest change of the pivot |
| Buildings (kits, rooms) | **Keep, re-theme**; they stay on his own land at first | A roofed building anywhere is a later question, not in this plan |
| Animals | **Keep** (decision 9) | Hens, sheep and cows are what a survivor would keep. Re-drawn only if wanted |
| Combat: four attacks, shield, bow, bombs | **Keep** | Nothing in it is cosy. New weapons are data and pictures (section 4.3) |
| Monsters: seven kinds, five ways of behaving | **Re-theme** | Each keeps its numbers and its behaviour (hop, shoot, fly, charge, drift) under a new picture and name. New *behaviours* are not in the pivot |
| Hours and night | **Keep**; nights can be made harsher with rules that exist | `night.json` and `"appears": "night"` are already there; any number is your word |
| Light and dark (`LightRules`, the Lantern, lamps) | **Keep** | The crypt stays the one dark place unless the setting says otherwise (setting C, section 5) |
| The look over the screen (vignette, grade, glow) | **Keep**; its numbers may change for the new look (decision 4) | The cheapest single change to the mood |
| Saving, backups, slots | **Keep**; **a new version** and **a place of its own** for the new game's saves (section 4.4, decision 12) | The cosy save must never be overwritten |
| HUD, menus, item bar, quest tracker | **Keep**; one new bar if thirst is taken; the frame's look may change | |
| How to play (7 topics), tips (10) | **Re-theme**: reworded at the end | Data files |
| Tools (`capture`, `playtest`, `play_days`, `perf`) | **Keep**, taught the new things as they come | |

### 3.2 Areas

| Area | Verdict | What it could become (the names wait for the setting) |
|---|---|---|
| The village (48 by 36) | **Re-theme**, layout kept | The last holdout in the valley: the same houses, patched and boarded; the market a trading post; the training yard a watch post |
| Its houses' insides (the elder's, the weaver's, the shop) | **Re-theme** | The same rooms, poorer |
| The old cottage (locked) | **Keep** | An empty, locked house suits the new world as it is |
| The South Field, the North Fields, the Old Wood | **Re-theme**, and **the first wide zones** | Open ground already, with no trees since 2026-12-06: the wastes round the holdout. Where he first digs, gathers and builds off his own land |
| The ruin's cellar and the cistern | **Keep**, light re-theme | Already ruins |
| The Old Keep | **Re-theme**, puzzles kept | A ruin of the old world with its switches, plates and locked doors. Its boss keeps its fight |
| The Chapel Crypt | **Re-theme**, puzzles kept | The deep place; stays the one dark area |
| Willowmere | **Re-theme** | A fouled marsh. Its night lights, its lanterns and its hermit fit as they are |
| The Old Quarry, floors 1 to 9, the Ember Hollow | **Keep** almost as it is | The mine is the least cosy part of the game |
| The homestead (40 by 30) and its farmhouse | **Re-theme** | His claim: a broken farmstead he makes into a camp. Its overgrowth becomes rubble and scrub by picture |
| The coop, the barn, the shed | **Keep** | |

No area is dropped. **No new area is in the first seven phases;** one large new map is a phase of its
own, on your word only (N8).

### 3.3 People, quests and things

| Content | Verdict | Notes |
|---|---|---|
| The eight villagers | **Re-theme** | Their roles already fit survivors: a leader, a mender of cloth, a trader, a grower, a child, a watchman, a herder, a hermit. Recommended: keep their names and roles, redraw their clothes, rewrite their words in the story phase |
| The main quest ("A Place of Your Own") | **Change** (decision 11) | Its shape stays (settle, earn trust, the first ruin, the second, the end); its story is new. Outline only in this plan |
| The twelve favours | **Re-theme** | Each is "bring me so many of a thing": the things and the words change |
| Items (99) | Mostly **re-theme**: 2 swords, the bow, the shield, bombs, 2 lanterns keep; 26 foods and 5 seeds renamed and redrawn over time; 15 tools keep; 16 materials keep and gain a few (scrap, and what the setting needs); 15 placeables gain walls and a door; 5 kits keep | Ids never change |
| Recipes (14) and crops (5) | **Re-theme** | Data and pictures |
| The Wool Blanket, the rug, flower beds, the cherry sapling | **Keep** for now | The cosiest things in the game. Dropping them saves nothing; they can be renamed or left out of the lists later |
| Music | **Change** (N11) | The tunes are a fantasy pack's and cosy baked ones, and nobody has heard the pack in the game yet. Proposed: new tunes baked in code for the main places. The credit line changes if the pack goes |
| Sounds | **Keep** | Made in code; a few new ones |
| The title | **Re-theme** (N3) | A new picture (the last cost 25 generations) and a new line under the name |
| The ending | **Keep** the screen, **change** its words | It already lets him go on playing afterwards, which suits a sandbox |
| The game's name, Tabbyhollow | **Keep** (decision 5) | Chosen on 2026-12-04; the cat is still the hero. The save folder's name must never change |
| The village's name, Hearthvale | **Keep** (decision 6) | "The last hearth in the valley" reads well in the new world, and every sign and quest that names it stays true |

### 3.4 The art
All of it is PixelLab's, fitted by script onto one palette. A wasteland look needs:

| What | How | Generations (my estimate) |
|---|---|---|
| The look tried in stills first (N1) | Two or three looks of one village screen and one field screen, mocked up from pictures; you choose by eye, as with the cat and the vibrant look | up to 40 |
| The ground, edges, water and bank | New tilesets in the old tiles' places; the ground details (tufts, flowers) painted again as stones, cracks and dry scrub | about 70 |
| Buildings, insides, wall relief, props, the title | The same house, wall and furniture tiles repainted as patched ruins; the title's picture | about 90 |
| Searchable things, a flask, the thirst bar's ends, a few icons | New frames at the end of their sheets | about 20 |
| The eight people and the seven monsters | People re-dressed from their own figures; each monster a new creature on the old frames and feet | about 100 |
| A shovel, scrap heaps, dug ground | | about 20 |
| Walls, a door, a world chest | Frames at the end of `placed.png` | about 30 |
| One wide map's own pieces, if N8 is taken | | about 40 |
| New weapons (each melee one wants 32 angles, as the swords have) | | about 40 |
| Story props, a boss's new look | | about 30 |
| The UI's frame, if you want it changed | | about 20 |
| **In all** | | **about 500; about 750 with retries; I would cap it at 1,000** |

- That fits the plan in use twice over: 1,359 are left until 2026-12-28, then 2,000 again.
- **The hero costs nothing:** his 123 frames stay.
- **The palette's rule stands:** the colours there never change by hand; new ones are added after a
  comment line. The one exception is the same as the vibrant plan's: *if you choose a dustier look*
  (decision 4), every colour is remapped one-to-one by script and every PNG with it, which costs no
  generations and can be undone the same way.
- **Kept drawn in code:** everything CLAUDE.md lists (shadows, the boxes, the hearts and bars, the glow).

## 4. What is new, and how it sits on what exists

### 4.1 Survival
The game has two meters (hearts for fights, energy for everything else), food that gives energy, and a
day that runs out. The genre offers many more. **I recommend a small set**, each sitting on something
that is already built:

| Idea | Take it? | How it sits on what exists |
|---|---|---|
| **Scarce supplies** | **Yes** | No new system: fewer wares at the shop with a daily limit, fewer drops, less forage. All numbers, so each is your word |
| **Scavenging ruins** | **Yes** | A `ForageSpot` that is a crate, a cupboard or a wreck: searched with a right click, it gives a roll from its own table. What it gives is rolled the way `MineRolls` rolls a rock (from the save's own number, the day and the place, so a test can know it). Some come back after some days, some never. Data only after the first one |
| **Thirst** | **Yes** | The watering can already carries the item `water` and fills at wells and ponds. A flask does the same for him; a short bar under the energy bar runs down with the day and with work. Thirsty, he tires faster (energy costs more); it never costs hearts. Foul water must be boiled at the hearth (a recipe). The well on his land becomes worth building |
| **Food that is needed** | **Yes**, as one rule | Sleep gives back all his energy today. Proposed: if he has eaten nothing that day, sleep gives back only part. Nothing else about food changes |
| **Harsher nights** | **Yes**, with what exists | `night.json` already strengthens monsters met at night, and a monster can already "appear at night". More of the second in the wastes, so being out after dark is a choice |
| A sickness of the setting's own (bad air, bad ground) | **Later, one, if the setting wants it** | A zone marked on a map that fills a meter while he stands in it, eased by something made. Each setting in section 5 has its own. Not in the first phases |
| Wear on tools and weapons | **No** | A new number on every tool, a new line in every list, and a chore. The game already asks for better tools through tiers |
| Heat and cold, weather, seasons | **No** | The world is still by your rule, and weather was never asked for |
| A limit on what he carries | **No** | You doubled every stack on 2026-12-03 |
| Losing everything on a fall | **No for now** (decision 7b) | Today a fall in a fight puts him at the area's entrance, whole. It can be made to cost something in the balance phase |

### 4.2 The sandbox on hand-made maps
**What exists.** On one map, the homestead, the world already changes for good:
- `Homestead` (pure) keeps, by cell: what he cleared, one thing lying and one standing, buildings, hay,
  animals. It is saved as the section `homestead` (version 6).
- `Placement` (pure) says whether a thing fits a cell and why not; `BuildMode` is the ghost, the mouse
  and the build bar; `PlacedThings` draws what is set down over the baked map and tells the terrain
  which cells are filled. **The baked map itself is never changed at run time.**
- `Rock` and `Breakable` stand in cells, are cleared by the right tool, leave an `ItemDrop`, and either
  come back (daily) or never do. `MineRolls` decides what a rock holds from the save's number and the day.
- All of this is tied to one map by one question, `HomesteadRules.is_land(area)`, asked in 22 places.

**What "wide zones" takes.**

1. **Which cells can change: a zone.** Each outdoor map names its zone: the cells where he may dig, set
   things down and take things up. A zone is a mask laid in the map's sketch (the baker already has
   `"marks"` for this), kept out of: roads and paths, every way in and out and the cells before it,
   doorsteps, the cells round people, chests, signs and quest things, water and walls.
   - **The promise a test holds for every map:** with every cell of the zone walled up, each way in still
     reaches every other, and everything the story needs is still reached. So nothing he builds can ever
     lock him in or out, and no rule about "are you sure" is needed.
   - First zones (N6, N7): the South Field, the North Fields and the Old Wood, beside his own land. Not
     the village, the marsh, the quarry or any dungeon.
2. **Gathering.** Scrap heaps, rubble, dead scrub and old timber are `Breakable` and `Rock` kinds, as
   data, with `"returns"` set to never, daily or (new) after so many days. This needs almost no new code.
3. **Digging.** *What "dig" means is decision 16.* Recommended: **flat digging.** A shovel (a tool like
   the hoe, with tiers) takes the top off a zone's ground cell. It leaves **dug earth**: still flat,
   still walked on, drawn over the map as tilled soil is (`FarmPlot`), and kept for good. What comes up
   (earth, clay, stone, scrap, now and then something buried) is rolled once for that cell from the
   zone's own table, the `MineRolls` way.
   - **Not recommended:** changing the ground's height (pits and mounds), or layers under the ground. The
     heights feed movement, ledges, shadows, cliff faces and every map's reachability tests; changing
     them at run time is the riskiest thing this project could do, and a top-down view shows a hole
     poorly.
4. **Building off his own land.** Build mode opens in a zone as it does on the homestead (B; the mouse
   points at a cell, as approved for build mode on 2026-11-17). `Placement`'s refusals already cover
   roads, doorsteps, ways out and "someone is standing there". New placeables: wall pieces that join as
   fences do, a door (a gate that looks like one), a chest that keeps things where it stands, a fire or
   lamp. **No roofs:** a roofed room is still a building's kit, on his own land.
5. **How the changes are kept.** `Homestead`'s three cell layers (cleared, lying, standing) and a fourth
   (dug) move into one record per map, `land`:
   `"land": { "<area>": { "cleared": [...], "dug": [...], "lying": {...}, "standing": {...} } }`.
   The homestead keeps what only it has (buildings, hay, animals, furnaces, chests). The 22 places that
   ask "is this his land?" ask instead "is this cell in a zone?" or "is this his own land?", whichever
   they meant.
6. **The save format.** A new version, 7, with a migration from 6 that moves the homestead's cleared and
   set-down cells under `land.homestead` and loses nothing; a test loads a real version 6 save (two
   fixtures exist). Section 4.4 says when.
7. **The baked maps.** Unchanged by play. The zones' masks and the scrap's markers are baked in once per
   map (the baker overwrites hand painting of those layers, as always). Re-themed tiles need no baking.
8. **Performance.** Today every standing thing is a node of its own, and each lit lamp is two of the
   area's fourteen lights. A hero who walls a whole field could set down hundreds.
   - Proposed: walls and floors drawn by row in a few nodes (as `ShadowBatch` and `PlacedThings`' lying
     layer do), nodes kept only for what he can face and use; a lit thing beyond the light budget shows
     its picture's glow and no engine light.
   - Measured with `tools/perf.gd` on a field with 500 things set down, before and after, against the
     polish plan's numbers. If a number can't be held, the plan for N7 proposes a limit on things per
     map, said in words in build mode.
   - A save with a few thousand cells is some tens of kilobytes of JSON; the save is written and read
     back on every save, so that is measured too.
9. **Monsters and what he builds.** A wall fills its cell, and monsters already walk by the grid, so a
   wall keeps them out with no new code. **Monsters that break walls are not in the pivot.**

**How wide is wide?** Out of doors the screen shows about 40 by 22 cells, and the three countryside maps
are about 40 by 30: a little more than a screen each. Zones on them prove the system, but they are not
"wide stretches". So the plan has one phase, N8, for **one large new map** (about four screens), taken
only on your word after N7's numbers are in (decision 17).

### 4.3 The wasteland RPG side (outline only; nothing is written yet)
- **Settlements, not a faction system.** Two or three places where people hold out, each with a few
  people and its own needs: Hearthvale is the first, and the others are a few people on maps that exist
  (the marsh's hut, the quarry's hall). What a settlement thinks of him is the sum of its people's
  friendship, which is already counted; the story's gates read it with the `friendship` condition that
  exists. No reputation screen, no sides at war, no choosing a side.
- **Scavenged weapons.** A weapon is an item with stats and pictures, and the four attacks, the reach
  from the drawn blade and the bow's draw are all read from data. Proposed for N9: two new melee
  weapons and one ranged, found in ruins and made at the workbench from scrap, each a step up in the
  same way the Iron Sword is. Firearms are decision 3.
- **A main story for the new setting,** in the same shape and the same data format as today's: a main
  quest that begins by itself and is the new player's guide; a first ruin gated by the holdout's trust;
  a second, deeper one after it; an ending screen, and play goes on. The two dungeons keep their rooms
  and puzzles and get new reasons. **The story itself is proposed in full before N10 and written only
  then,** as P4's was.

### 4.4 Saves
- **The player's own save** (slot 1, version 6) is a finished cosy game. A wasteland with other people's
  words, other quests and other meanings for the same flags can't honestly carry it on.
- **Proposed (decision 12):** the new game starts new. Its saves live in a place of their own inside the
  same save folder (the folder's name never changes), so **the cosy save is never read for writing and
  never written over**, and still plays from the branch that keeps the cosy game. The title of the new
  game doesn't offer it.
- **Version 7 comes once,** with the first phase that changes what a save holds (N4): it carries a mark
  that it is a wasteland save, thirst, what has been searched, and the `land` section in its final
  shape with the homestead's cells already under it. N6 and N7 then add only fields read with defaults.
  The migrations from versions 1 to 6 stay, with their tests, so saves made early in the pivot and the
  tests' fixtures still load.
- **Until N4** nothing a save holds changes (N1 to N3 are pictures and words), so no save is at risk.

## 5. The setting: Tabbyhollow's own end of the world
Three short options. Each is built from things the game already has, which is what keeps it ours. The
labels are plain descriptions, not names: the names come with the story.

| | A. The mountain's fire | B. The engines stopped | C. The light went out |
|---|---|---|---|
| **What happened** | A lifetime ago the mountain over the quarry broke open (the Ember Hollow is its last glow). Ash buried the valley, the harvests failed, and most people left or died | The valley's people once built great engines that dug, ploughed and kept watch (the Iron Warden is one, the quarry's lift another). One year they stopped. Some still walk, and nobody remembers how to mend them | The thing the old knight bound under the chapel was never bound again. A dimness spread out year by year; where no lamp burns nothing grows, and the pale lights of the marsh roam everywhere at night |
| **The look** | Grey ash over dead fields, burnt timber, ember orange at the edges | Rusted iron hulks half sunk in dry ground, dead lamp lines, shacks patched from plate and timber | Cold blues and long shadows, small rings of amber lamplight |
| **What is scavenged** | What the ash buried: cellars, stores, tools | Scrap, wire, glass, parts: the engines themselves | Oil, wicks, glass, anything that burns |
| **The danger** | Things that came up from below; bad air in the low places | Engines that still walk; people who strip what is left | The dark itself; lights that drain you |
| **Its own sickness, if wanted** | Ash in the lungs | Fouled water and ground near the hulks | The chill of the dark |
| **Weapons** | Swords, bows and bombs as now | Scrap blades, crossbows, things thrown | As now, and light as a weapon |
| **What it reuses** | The mine, the lava, coal and embers. **Cheapest:** almost nothing in the game contradicts it | The Warden, the lift, the furnace, the dungeons' switches and plates (which become machinery). **Most art:** hulks and scrap | `LightRules`, the Lantern, lamp posts, the marsh lanterns, the Bogwisp, the glow. **Most rules:** dark out of doors |
| **Closest to what you asked for** | Survival in a dead land | **Ruins of a cleverer age to pick over, which is what "post-apocalyptic" most often means** | A darker fairy tale more than a wasteland |

**I recommend B, "the engines stopped".** It gives scavenging and scrap a reason, it makes the two
dungeons and their bosses belong (old works and their keepers), and it is the furthest of the three from
the setting of the first game you named: no war, no bombs from the sky, nothing of our own world's past,
no shelters under the ground, no wrist machines. It costs the most new pictures (still inside the
estimate). **A is the cheapest** if you would rather spend less.

**Tone (decision 2).** Three options: **grim** (little comfort, loss everywhere); **weary but hopeful**
(the world ended a long time ago, and this is about making a small place good again); **wry** (dry jokes
in the ruins). I recommend **weary but hopeful**: it suits a cat who builds, it keeps the people worth
befriending, and it stays clear of the dark comedy that is the first named game's own voice.

**How each phase keeps the game its own.** Each phase's plan lists every new name, creature, thing and
screen, and checks it against one question: *would someone who knows the three games think this was
taken from one of them?* If yes, it changes before it is built. In particular none of these, in any
form: an atomic war or its fallout as the cause; numbered shelters; a wrist computer or its screens;
bottle tops or the like as money; walking suits of armour; the first game's creatures or groups; a world
made of cubes; a crafting grid; the sandbox games' monsters, ores, bosses or places; a slowed-time
aiming screen. Our ores (copper, iron, gold, ember) and our monsters' shapes are already our own.

## 6. What conflicts with today's rules
On approval the coordinating session would change these documents first, before any code.

- **`CLAUDE.md`'s first lines and the GDD's pitch and pillars** call the game a cosy story RPG with
  farming. Both are rewritten; the pillars "the village is home" and "a day is a budget" survive in new
  words.
- **"Nothing further is planned: ask before building more"** (many times in `CLAUDE.md`): the roadmap
  gains the phases below, and "do not build outside the current step" points at them.
- **"Do not add areas"**: stands for N1 to N7; N8 is the one exception, on the user's word.
- **"You can only build on your own land"** and **"B opens it, on the homestead only"**: widened to
  zones in N7. The rule that nothing is set down with the mouse *in play* stands.
- **"Do not add monsters, villagers or forage to the homestead"**: stands, unless the story wants it.
- **"Do not change a price, a count or a number without the user's word"**: stands. Scarcity is all
  numbers, so N4 and N11 put each to the user.
- **The still world** (only water and lava move): proposed to stand (decision 14).
- **The mouse rules** (left uses, right interacts, the mouse points only in menus and build mode):
  proposed to stand (decision 15).
- **GDD §12, "Tone & look"** (warm and cosy, a storybook countryside) and **§13, "Out of scope"** (an
  open world): rewritten.
- **The vibrant look** (the user's "B vibrant", 2026-11-29): may or may not stand (decision 4).
- **The credit "Music by Marllon Silva (xDeviruchi)"** stays while the pack plays and goes with it.
- **The save folder's pinned name** stands, always.

## 7. Phases
In the order I recommend. Each ends with all tests passing, new logic tested, a commit, pictures and a
stop for review. **N1 to N5 are the cheap ones that make the game feel like the new direction when
played;** the large and risky ones come after, when the look and the feel are settled.

| Phase | What | Size | Art | Save |
|---|---|---|---|---|
| **N0** | **Housekeeping, on approval.** The cosy game kept on its branch (decision 13); `CLAUDE.md`, the GDD and the roadmap rewritten for the new direction. No change to the game | small | 0 | none |
| **N1** | **The look, in stills.** Two or three looks of one village screen and one field screen, mocked up (ground, a ruined house, the colours, the light), for the setting chosen. You choose by eye. **Nothing in the game changes** | small | up to 40 | none |
| **N2** | **The ground and the sky.** The chosen look put into the game: the ground, edges, water and ground details repainted in their own atlas places; the palette remapped if a dustier one is chosen; the hour's light and the screen's grade set for the new mood. No collision, map or rule changes | medium | about 70 | none |
| **N3** | **Ruins.** Houses, insides, walls and props repainted in place; the homestead's overgrowth as rubble and scrub; the title's picture and line; the areas' names and the signs' words (only those: the story's words wait for N10) | medium | about 90 | none |
| **N4** | **Thirst and scarcity.** The flask and the thirst bar; searchable things in the ruins that exist (the cellar, the cistern, the hut, the empty cottage's yard, the fields); the shop's daily limits; the empty-stomach rule if taken. Every number put to you. **Save version 7** and the new game's own save place | medium | about 20 | **v7** |
| **N5** | **People and monsters.** The eight re-dressed; the seven monsters redrawn on their own frames, with new names; more that appear at night in the wastes | medium | about 100 | none |
| **N6** | **Zones, part one: gather and dig.** The `land` record in use on every zone map; zones baked into the three countryside maps with the "walled up" test; scrap heaps and rubble as data; the shovel and dug earth; what each gives, rolled | **large** | about 20 | fields with defaults |
| **N7** | **Zones, part two: build.** Build mode in a zone; walls, a door, a chest that stays where it is set, a fire; drawing by rows; `tools/perf.gd` on a field of 500 things, before and after | **large, the riskiest** | about 30 | fields with defaults |
| **N8** | **One wide map,** on your word only, after N7's numbers: a new stretch of the wastes about four screens big, almost all zone, with ruins to search. Its plan lists its cells first | large | about 40 | none |
| **N9** | **Scavenged weapons.** Two melee and one ranged, as data and pictures, found and made; the scrap recipes at the workbench | medium | about 40 | none |
| **N10** | **Settlements and the story.** Proposed in full first, as P4 was, in steps of its own: the main quest, the twelve favours, the people's words, the two dungeons' new reasons and inscriptions, the ending's words | **large** | about 30 | none expected |
| **N11** | **Sound, help and balance.** New tunes baked in code for the main places; How to play and the tips reworded; ten days played by `tools/play_days.gd` with a report; the numbers settled with you | medium | about 10 | none |

- **What is large:** N6 and N7 (the 22 places that ask "is this his land", a 2,800-line area script, the
  save, the drawing) and N10 (every word in the game).
- **What is risky:** N7 above all (performance, and things nobody has thought of that a player does
  with walls); N4's new save place (it must never touch slot 1); N2 if the palette is remapped (every
  PNG changes at once, as in the vibrant plan, which went well).
- **What is cheap and shows at once:** N1 to N3. After N3 the game looks like the new game on every
  screen, with not one rule changed.
- **After N5 it plays like it** too: thirst, searching, lean shops, new creatures, harder nights.
- If you want the sandbox sooner, N6 and N7 can come before N4 and N5; I would still do N1 to N3 first.

## 8. Every system the pivot touches

| System | Today | What changes | Phase |
|---|---|---|---|
| `GameState` | Hearts, energy, the day, flags, quests, the pack, the farm, the mine, the homestead | Thirst; what has been searched; `land` by map; the questions about "his land" split in two | N4, N6, N7 |
| `SaveSystem`, `SaveFiles` | Version 6, slots in one folder | Version 7 and a 6-to-7 migration with a fixture test; the new game's own save place; the title offers only its own saves | N4 |
| `Homestead`, `HomesteadRules` | One map's cells, buildings, animals | Its cell layers move to `Land` (pure, one per map); it keeps buildings, hay and animals | N6 |
| `Placement`, `BuildMode`, `BuildBar`, `PlacedThings` | The homestead only | Zones; walls, a door, a chest; drawing by rows | N7 |
| `Rock`, `Breakable`, `MineRolls` | The quarry, the homestead, the countryside's wood | New kinds as data; "comes back after so many days"; rolls for dug cells and searched things | N4, N6 |
| `ToolUse`, tools | Hoe, can, pickaxe, axe | The shovel; the flask (filled as the can is) | N4, N6 |
| `ForageSpot` | Berries and mushrooms, back each morning | Searchable things with a table and a return of their own | N4 |
| `EnergyRules`, sleep | Costs, tiredness, collapse | Thirst raises costs; the empty-stomach rule, if taken | N4 |
| `Shop` | Two shops, endless stock | A daily limit a ware; the coin's new name | N4 |
| `DataRegistry` and schemas | Fifteen kinds of content | Zones' tables, searchables, new rule files (`thirst.json`, `scavenge.json`) | N4, N6 |
| HUD | Hearts, energy, clock, bar, tracker | A thirst bar; build mode's words in a zone | N4, N7 |
| `AreaController` | Runs an area; the homestead's parts only there | The land's parts on any map with a zone | N6, N7 |
| `build_maps.gd`, the atlas | 28 areas, tiles in fixed places | Tiles repainted in place; zone masks and scrap markers baked into three maps; one new map if N8 | N2, N3, N6, N8 |
| Enemies | Seven kinds as data | New pictures and names; night appearances as data | N5 |
| Items, recipes, crops, crafting | Data | New names and icons; scrap, a flask, a shovel, walls, weapons | N3 to N9 |
| Quests, dialogue, villagers, help, tips | Data | Rewritten | N10, N11 |
| `ScreenLook`, `Ambience`, `DayClock`'s light | The grade and the hour's light | New numbers for the mood | N2 |
| `Audio`, `MusicTracks`, the audio tool | The pack's tunes over baked ones | New baked tunes; a few sounds | N4, N11 |
| Tools | `capture` (284 shots), `playtest`, `play_days`, `perf` | New shots and scenarios each phase; `play_days` taught thirst and searching | all |
| Tests | About 1,700 | Kept green by keeping ids; tests that hold a *word* or a *picture* are changed with it; new suites for thirst, searching, `Land`, zones, the migration | all |

## 9. Risks
- **This is the largest change the project has made:** eleven phases, three of them large. The old pivot
  was four. It will take many sessions, and the game will be half one thing and half the other for a
  while (a wasteland to look at with cosy words until N10).
- **Scope creep is the main risk, as always.** The genre is endless. Section 10 is the fence.
- **A cosy game in a costume.** New pictures over the same numbers may not feel like survival. N4 is
  where that is found out, and it needs your hands on the game, not only a script's.
- **Building anywhere** invites things no test thinks of: walling a monster in, a villager out, a chest
  on a quest's cell. The zone mask and its "walled up" test are the defence; N7 is still the phase most
  likely to need a second pass.
- **Performance.** The polish plan's numbers were won on maps with a few hundred nodes. N7 measures
  before it builds.
- **The player's save.** The new game shares the save folder with the old. Its own place for saves and
  a test that slot 1's three files are never opened for writing come in N4, before any save changes.
- **The tests encode the cosy game** (thirteen quests, sixteen wares, prices, lines of dialogue). Keeping
  ids keeps most; N10 will still change hundreds of expected words.
- **Staying our own** while aiming at "like" three famous games. Section 5's check is in every phase's
  plan, and the setting is the user's choice among options that are ours.
- **The music** has never been heard in the game by anyone, and the pack is a fantasy one. N11 may find
  that baked tunes are not enough; a pack the user chooses is the fallback.
- **Things built and never played by hand** sit under the pivot (animals, the buildings, the Ember
  Hollow). A fault found there later will look like the pivot's.
- **The art's one look.** New pictures are made a month after the old, for a different mood. N1's stills
  are there to catch a mismatch before 500 generations are spent.

## 10. Not in the pivot unless you ask
A generated world; a side-on view; digging down through layers, or changing the ground's height;
multiplayer; firearms (unless decision 3 says so); vehicles; companions; monsters that break what he
builds, or raids on his camp; roofed buildings off his own land; weather, seasons, heat and cold; wear on
gear; a carrying limit; new kinds of monster behaviour; new dungeons; a reputation screen or sides to
choose; perks or a skill tree; voices; new clothes for the hero; more than one new map; swimming and
climbing (still never). And nothing of any other game's own, at any time.

## 11. Decisions I need from you
Each has my recommendation first. The four at the head of this plan are settled and not asked again.

| # | Decision | Options | I recommend |
|---|---|---|---|
| 1 | **The setting** (section 5) | A the mountain's fire; B the engines stopped; C the light went out; or one of your own | **B, the engines stopped** |
| 2 | **The tone** | Grim; weary but hopeful; wry | **Weary but hopeful** |
| 3 | **Firearms** | None: blades, bows, crossbows, things thrown and bombs; or the setting's own powder weapons, later | **None in the pivot** |
| 4 | **The colours** | Keep the vibrant palette and change only what is drawn; or remap the whole palette dustier, as the vibrant plan remapped it brighter; or decide from N1's stills | **Decide from N1's stills**, with both shown |
| 5 | **The game's name** | Keep Tabbyhollow; or a new name | **Keep Tabbyhollow** |
| 6 | **The village's name** | Keep Hearthvale, now the last holdout; or rename it | **Keep Hearthvale** |
| 7 | **Which survival meters** (section 4.1) | Thirst; food that is needed (the empty-stomach rule); scarce supplies; searching ruins; harsher nights; a sickness of the setting; wear; heat and cold | **The first five.** The sickness later and only if the setting wants it. No wear, no heat and cold |
| 7b | **What a fall in a fight costs** | As now (back at the area's entrance, whole); or as a collapse (wakes at home, half energy, a tenth of his money); or his pack dropped where he fell | **As now, until N11's report** |
| 8 | **Coins and shops** | Keep one kind of money, renamed as the setting's own trade token, with fewer wares and daily limits; or barter (a new system); or no shops | **Keep one money, renamed, with lean shops** |
| 9 | **Farming and animals** | Keep both; keep farming and drop animals; drop both | **Keep both.** Re-themed in time; water is the scarce part |
| 10 | **Friendship** | Keep it as it is, with new words; turn it into each settlement's trust; drop it | **Keep it as it is.** A settlement's trust is read from its people's friendship, with no new system |
| 11 | **The main quest and the ending** | A new story for the setting in the same shape, proposed in full before N10, with the ending screen kept and play going on after; or no story, only the sandbox; or the old story with new words | **A new story in the same shape** |
| 12 | **Old saves** (yours is version 6) | The new game starts new, keeps its saves apart, and never touches the cosy save, which still plays from the cosy branch; or the cosy save carries over with its pack and skills and the story begun again; or carried over whole | **Starts new; the cosy save untouched** |
| 13 | **How the cosy game is kept** | A branch from `main`, as `water-version` was kept, once the one unpushed commit (2f2f0c1) is in `main`; or also a tag on the last cosy commit | **A branch named `cosy-version`**, from `main` with that commit in it. Not created or pushed until you say |
| 14 | **The still world** | Stands (only water and lava move); or dust or ash may drift | **Stands** |
| 15 | **The mouse** | Stands: left uses, right interacts, pointing only in menus and build mode, now in zones too; or the mouse aims in play | **Stands** |
| 16 | **What digging is** (section 4.2) | Flat: a shovel takes the top off a cell, leaves dug earth for good and gives a roll; or pits and mounds (heights change); or layers under the ground | **Flat digging** |
| 17 | **How wide** | Zones on the three countryside maps first, then one large new map (N8) after N7's numbers; or only today's maps; or bigger maps from the start | **Today's maps first, then N8 on your word** |
| 18 | **What comes back** | Dug earth and what he clears never; scrap heaps and timber after some days; searched ruins some never, some after days; or everything comes back; or nothing does | **The first**, each kind's days put to you in its phase |
| 19 | **The order** | N1 to N11 as written (the look, then survival, then the sandbox, then the story); or the sandbox (N6, N7) before thirst and creatures (N4, N5) | **As written** |
| 20 | **The loose ends** (the sword's steps 3 and 4; approvals not recorded for the lava cavern's step 1, the polish plan's C, the music, the energy bar) | Park them; or finish them first | **Park them** |

## 12. What would change in the coordinator's documents, once approved
For the session that owns them; this plan changes none.
- **`CLAUDE.md`:** the first paragraph and "Current goal" (the wasteland pivot, phases N0 to N11, this
  plan as the fifth thing to read); the four decisions C1 to C4 and each answer above with its date;
  "it is Tabbyhollow's own game" kept and sharpened with section 5's check; the rules in section 6 as
  they are changed, each only when its phase is built.
- **`docs/ROADMAP.md`:** a new part, "The wasteland pivot (N0 to N11)", with each phase's "done when"
  taken from that phase's own plan.
- **`docs/GDD.md`:** the pitch, the pillars, §4 (the world), §11 (the story, emptied until N10), §12
  (tone and look) and §13 (out of scope, from section 10 here); new sections for thirst, searching and
  zones as each is built, marked *(N4)* to *(N9)* until then.
- **`docs/DECISIONS.md`:** the answers to section 11.
