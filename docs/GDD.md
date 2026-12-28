# Tabbyhollow — Game Design Document

**Part 1 is the main game**, the one in `prototype/`, since the user's word of 2026-12-28 ("Yes, make it
main"). **Part 2 is the big game**, kept as it stands; its text is unchanged.

# Part 1: the main game

## What it is
A world of cats, in the very distant future; there are no humans. A nuclear war, the Bright War, burned the
world above. A grey tabby cat in a blue cape got into the bunker Tabbyhollow with a few others, and the round
door held. Outside are savage cats who lived through the war, monsters and strange beings. He goes out for what
the bunker needs, grows food under it, makes friends of his crew, and brings back the light of the garden.
**The goal is to restore society, beginning inside the bunker:** to turn a shelter for four cats into a home for
nine. A small game, finished and polished. Weary but
hopeful.

The story is the user's (2026-12-28; their words are in `docs/progress/cat-world-plan.md`); its names and
details are working choices. **It is built in four steps, and this part describes what is in the game now, after
step 3** (`docs/progress/society-plan.md`). Still to come, on the user's word: new places for missions, one at a time.

**It looks like the user's three pictures** (`art/pixellab/old-city/concepts/`): one for each zone. Every
picture is drawn by hand, by script; no PixelLab.

## The three zones
- **The bunker**, his home: the workshop (stove, the food pot, workbench, furnace), the bunk room (his bunk, the rain
  barrel, a chest, the box the crew fill), the room of the great round door, with Tilda's shelves and the plan table, and,
  once the rubble is cleared, the closed room with beds, a sick bed and the school. The crew
  live here. A battery crate pushed onto a plate opens the stairs
  to the garden.
- **The garden**, down the green stairs: a cherry tree under a machine sun that has gone out, 14 beds, a nest
  for two hens.
- **The street**, outside the great door: old brick houses with signs of light, a fallen hover tram, supply pods,
  lamps, empty shops, and dead towers behind the roofs. At the west end his door; at the east end a fallen
  house to mine and the great heap. Over the road a bare lot, the one place he can dig and build.

## The loop
Choose a work at the plan table, go out with one of the crew for what it needs, bring it home and build it. The bunker
changes, somebody new may move in, and he can do something he could not do before. The works come in
parts, and a part opens when the one before it stands:
- **A roof that holds:** the table itself, water in the pipes (the garden waters itself), and the kitchen (Hazel moves in
  and cooks a hot dish each morning).
- **Light and fire:** the star forge (bars at once; Soot, who was a stray, comes to its light and carries things in), the
  closed room (one more heart, beds, and Fern, who mends whoever is hurt), and the garden's sun, which is open from the
  start (crops are ripe a day sooner).
- **A home:** the light over the great door (at night nothing wild comes nearer than the fallen tram; Dot and Button, two
  young ones, see it and come), the school (all four skills grow twice as fast), and the feast, which is the ending: nine
  cats at one table under the cherry tree. Then play goes on.

**The food pot** (the user: "With the food pot") gives the days their need: each cat eats one portion a night, himself
among them. If there isn't enough, nobody works until he has filled it; nobody starves. Tins, crops and dishes fill it,
cooked food more than raw; raw berries and mushrooms don't.

## A day
Six in the morning to two at night, in 14 minutes; the clock waits while a list or a conversation is open.
Lamps from half past six in the evening; from eight it is night, and more walks the street. Sleep ends the day and
saves. Awake at two, or with no energy or no hearts left, he wakes at home the next morning with half his
energy and a tenth of his chits gone (30 at the most).

- **Energy** (300): work, blows and running spend it; food and sleep give it back.
- **Water** (100): 4 an hour and 10 a night; work costs a thirsty cat more. The flask fills at the barrel.
- **Hearts** (4 to begin with, two more to earn and one with the closed room): lost only to enemies and shock charges; food
  gives them back, and so does Fern.

## What he does
- **Fights:** an arc blade with a slash, a heavy blow, a spin and a lunge; a force shield; a pulse caster that
  shoots light; shock charges. The **stray**, a savage cat, crouches before it leaps, and when beaten drops what
  it carries and runs: it is a cat, so it is not killed. The **shimmer** dives by night. The **shardback**, a
  beast with glass on its back, is open only when it has run into something. **The Tall One**, the boss, has to
  sit down: strike then. What he has hurt on it stays hurt.
- **Grows:** clear, till, sow, water, pick: turnips, carrots, pumpkins. Two dry mornings wither a crop.
- **Finds:** heaps, supply pods and bins to search, beams to cut, ore to mine, the lot to dig, things to gather.
- **Makes:** 7 dishes, 7 things at the workbench, 2 kinds of bar, and 7 things to set down on the lot.
- **Has a crew:** Old Bram, who kept the trams flying; Tilda, who keeps the stores; Pip, who is young and
  found the hens; Hazel, who comes when there is a kitchen, and cooks; Soot, who was a stray; Fern, who mends the hurt; and
  Dot and Button, who are small. The last five don't come along outside. A talk and a present a day make friends, and friends teach him dishes. They work by day, sit
  together in the evening and sleep at night. The first three each do one of two kinds of work, as he asks, and what they made
  lies in a box by his bunk in the morning.
- **Doesn't go alone:** one of the crew comes along when asked, and does no work that day. Tilda hits hard, Old
  Bram shoots from afar, Pip is quick and picks things up. Strays go for whoever is nearer. One who has had enough
  sits down a while and gets up again.
- **Learns:** Four skills make work cheaper: fighting, gardening, scavenging, cooking.

## The story
"The Sun Below": take up the blade, open the garden, grow something, speak to Old Bram, go out, drive off three wild things for Old
Bram, stop the Tall One, which swallowed the core of the garden's sun, and carry the core down. The machine sun
comes up under the stone and the cherry tree fills with blossom. The plan goes on after it, to the feast. Eight errands
beside it: a roof that holds, light and fire, a home for nine, not going alone, Tilda's turnips, Pip's hens, Old Bram's stew, and the strongbox under the
great heap.

**The numbers are in `prototype/data/`.** None of them is settled by the user yet.

# Part 2: the big game


*Called Hearthvale until 2026-12-04; the village in it keeps that name.*

**The pivot (2026-11-12).** The game began as a short top-down action-adventure. It is becoming a story-driven
RPG with survival and farming, in a modern pixel-art look of its own. Parts marked *(P1)* to *(P4)* are planned
for that phase of the pivot (`docs/ROADMAP.md`) and are not in the game yet; everything unmarked is built.
Numbers for energy, time, food and crops are starting values, kept in data so they can be tuned.

**The wasteland pivot (2026-12-16).** The user changed the game's direction: a **post-apocalyptic survival
RPG with sandbox digging and building**, top-down, reworked from the cosy game, which is kept on the branch
`cosy-version`. The plan and the user's decisions are `docs/progress/wasteland-pivot-plan.md`. §1, §2, §12,
§13 and §16 below are written for the new direction, and §11 for its story. **All eleven phases are built
(2026-12-24)**; a part marked *(N1)* to *(N11)* names the phase that built it. The other sections were
written for the cosy game: their rules still hold where §11 and §16 say nothing else, and some still use
its names for monsters and things.

## 1. Pitch
A **post-apocalyptic survival RPG with sandbox digging and building**, seen from above. Long ago the
valley's people built great engines that dug, ploughed and kept watch. One year the engines stopped. Some
still walk, and nobody remembers how to mend them. **Hearthvale** is the last village that held. You are a
grey tabby cat with a pack on his back and a ruined farm to his name: you find water, search the ruins for
what is left, keep a plot, dig and build in the wastes, make friends of the few who stayed, and go where the
old works still stir. *(The setting on the screen: N1 to N5; the sandbox: N6 to N8; the story: N10; all
built by 2026-12-23. The help, the tips, the tunes and the numbers: N11, built 2026-12-24.)*

It is Tabbyhollow's own game. It takes the mechanics of its genre, not any one game's art, interface or
characters.

## 2. Design pillars
1. **A day is a budget.** Energy, water and daylight are what you spend: on the plot, on the road, in a fight.
   Food, drink and sleep give them back, and supplies are scarce, so what you find matters. *(Thirst and
   scarcity: N4.)*
2. **The holdout is home.** Hearthvale held when the rest did not, and his own land is a small place to make
   good again: a bed, a hearth, a plot, neighbours with hours and likes of their own. Weary but hopeful, never
   grim for its own sake.
3. **Curiosity pays.** Side paths, secrets and hidden heart pieces reward looking off the road.
4. **Every dungeon is a puzzle box built around its item.** You find the item inside, learn it on its puzzles,
   then need it to beat the boss.
5. **Readable fights.** Few enemy types, each with a clear tell; damage is measured in hearts, not numbers.
6. **Visible growth.** New tools, weapons, recipes and heart containers change how you play, not just your
   stats.
7. **The land can be changed.** Beyond his own land, wide stretches of the wastes can be searched, dug and
   built on, on maps made by hand. *(N6 to N8.)*
8. **Its own end of the world.** Nothing of another game's: no war from the sky, no shelters, no gadgets,
   creatures, money or screens of theirs.

## 3. Core loop
Morning at home (water the plot, eat) → the day's errand (the village, the countryside, a dungeon) → back before
dark (cook, sleep). Dungeons keep their own loop: keys, puzzles, the dungeon item, the boss, a heart container.

## 4. World
- **View:** from above, on a 16×16 grid, drawn at **640×360** *(P1)*. Outdoors the camera follows the hero;
  indoors and in dungeons it shows the room at twice the size *(P1)*. Tall things (roofs, and the trees he grows
  from saplings) stand up from the ground, and the hero walks behind them *(P1)*.
- The world is split into **areas**: the village, house interiors, the countryside, and dungeons (room by room).
- **Terrain:** ground heights make cliffs and plateaus. **Stairs** connect levels; **ledges** can be hopped
  down (one way, never hurts); rocks, walls, fences and water block the way. No swimming or climbing.
- **Hearthvale:** houses you can enter, a well, a chapel on the rise, a shop, a fenced field and a pond.
  *(Cherry blossom trees stood by the chapel, round the pond and along the main path from P1; they went
  with every map tree on 2026-12-06, and their fallen blossom still lies there to gather.)*
- **No trees on the maps** *(the user's word, 2026-12-06: "remove all trees")*: no tree stands on any
  map, the Old Wood included; where one stood is open ground like what lies round it. The only trees in
  the game are those he grows from saplings on his own land (§15). The North Fields' meadow with its
  chest of bombs, which a thicket hid, lies open beside the road; the Old Wood is open ground before the
  keep, its road still winding down from the gate.
- **The hero's home** *(moved by the Homestead, 2026-11-17; §15)*: the farmhouse on his own land, an old
  farmstead out the lane's west end, with a bed and a hearth, and his field below it across the road. Until
  then it was the thatched cottage west of the weaver's, which now stands empty and locked, and the plot
  lay in Hearthvale between the shop and the well.
- **The countryside:** the South Field, the North Fields and the Old Wood.
- **Willowmere** *(2026-11-17)*: a misty marsh east of the village, reached by planks across the east
  meadow. Open from the first day and never needed for the story. Shallow pools and deep reeds block, and
  boardwalks are the paths between its banks and islets. Cattail root, marsh berries and bog mushrooms grow
  there (two of them make Marsh Stew), a ruined fisher's hut stands in the middle, and a heart piece lies
  in a nook in the north-east, reached only by one cell of ground round the pools (willows hid it until
  2026-12-06). After dark the mist thickens and **Bogwisps** rise over the pools (§8). **Old
  Henrik** stands by the hut by day (§10): his favour lights the six lanterns where the boards meet land.
- **The Old Quarry** *(2026-11-17)*: a disused mine in the north-east corner of the North Fields, past
  the stream. Open from the first day and never needed for the story (§14).
- **The dungeons:** the Old Keep, north of the village, and the Chapel Crypt under the chapel. The crypt is
  barred until the keep is quiet. It's dark, and its floor has fallen in. A ruin in the South Field leads down
  to a small cellar and cistern.

## 5. The hero
- Moves in 8 directions and faces 4, on the keys. The mouse is as in farming games: **the left button uses
  what is in hand** (the sword, or the tool or item on the item button) and **the right button / A
  interacts** with people and things. In a conversation the left button answers and reads on. In play they
  are buttons: where a click lands doesn't matter, and he acts on what he faces. **In a menu the mouse
  points:** the line under it is highlighted, a click chooses it, and the wheel moves up and down a list.
  Hold **Shift / B** to sprint. **Esc / Start** pauses: save, quests, settings, quit to the title.
- **Life: hearts**, for combat only. Start with **3**. Most hits cost **half a heart**. A **heart container**
  (from a boss) adds a heart and refills you; four **heart pieces** make a container. Hearts drop from enemies,
  grass and pots. At zero hearts you return to the area's entrance with full hearts, a
  tenth of your chits gone, 30 at the most *(N11)*.
- **Energy**: a bar of 300 (100 until 2026-12-01, then 150, then doubled on 2026-12-03, each at the user's word; every cost and threshold kept), apart from hearts. It never costs hearts. Sleep refills it; so will food *(2d)*.

| Action | Energy |
|---|---|
| Sprinting | 0.25 a second |
| A sword swing (a slash) or a bow shot | 0.5 |
| The sword's heavy blow, spin, lunge | 1, 2, 1.5 |
| A blow stopped on the shield | 2 |
| Hoeing a cell | 2 |
| Watering a cell | 1 |
| Walking, talking, harvesting | nothing |

  - **Low** (under 25): movement at 85%, the sword 30% slower. Under 10, no sprinting.
  - **At zero** the hero collapses, wakes at home the next morning with half energy and loses a tenth of his
    coins (30 at most). Dungeon progress is kept.
  - Staying up until the day runs out (02:00) costs the same as collapsing.
- **Weapons and items:**

| Item | Where | Use |
|---|---|---|
| **Wooden Sword** | Hearthvale's training yard | Swing in an arc in front of you |
| **Wooden Shield** *(step C of the attacks plan)* | Hearthvale's training yard, by the sword | Carried; hold **F** (a pad's left trigger) to raise it: he stands, the keys turn him, and a blow from the front costs no hearts and no drained energy, only 2 energy and a little push. From the side or behind a blow lands |
| **Bow & arrows** | The Old Keep (its item) | Hit enemies and switches at range; arrows are ammo. *(Attacks plan, step D:)* drawn for 0.15 s, the arrow leaving at the loose; the shot lasts 0.45 s, and a hit during the draw spoils it and costs nothing |
| **Bombs** | Hearthvale shop | Blow open cracked walls; hurt enemies |
| **Lantern** | The crypt (its item) | Carried: lights the dark around you, and lets you light torches with a right click |
| **Iron Sword** | The crypt's Knight's Tomb | Stronger sword: half as hard again as the wooden one |
| **Hoe**, **watering can** | Home, by the door | Used from the item button, like the bow, on the cell you face |
| **Seeds** *(3b)* | Home (a first pouch), Tilda's shop *(3c)* | Planted from the item button |

- **The sword's four attacks** *(attacks-shield-bow plan, step A, 2026-11-29; the user's "Heavy, spin,
  lunge")*, all on the sword's button (Space, or the left click with the sword in hand); the numbers are
  in `data/rules/attacks.json`:

| Attack | How | Arc | Reach | Damage | Knockback | Time |
|---|---|---|---|---|---|---|
| **Slash** | a press | 120° | 28 px | the sword's | the sword's | the sword's (0.3 s) |
| **Heavy blow** | press again as the slash follows through (from 0.6 of it), or within 0.15 s after | 60° | 30 px | the sword's + 1 | x1.5 | 0.42 s |
| **Spin** | keep the button held through a slash: 0.6 s more and the blade glints; let go | all round | 26 px | the sword's | 48 | 0.5 s |
| **Lunge** | press while sprinting: he is carried 14 px | 40° | 36 px | the sword's + 1 | 56 | 0.38 s |

  While he charges a spin he stands and the keys only turn him; let go before the glint and nothing
  comes of it. Tired, each lasts 1.3 times as long; Combat eases each one's energy. Each is a sword's
  blow to switches, grass, pots, wood (knocked only) and bosses, and none passes a wall.
- The sword is always on the attack button (Space); one item is equipped on the item button (Q). The Lantern
  needs no button: it works while it's carried. Food is eaten from the food menu (Tab) *(P2)*.
- **Dropping** (2026-12-03): the Tab menu's "Pack" lists everything he carries, and choosing a line asks
  "Drop Turnip x23?" (Yes / No). Yes lays the whole stack where he stands, as a pile he takes back by
  standing on it and pressing interact; it lies there through leaving the area and through a save. Quest
  things, keys, coins and building kits can't be dropped ("You can't drop that."). The watering can's water
  is poured out with the last can. What was in hand leaves its slot on the bar empty until it comes back.
- **How much he carries** (doubled on 2026-12-03): each thing stacks to its own limit, twice what it was:
  bread and dishes 20, berries and mushrooms 40, crops, seeds, ores and coal 60, bars 40, wood, stone, fibre
  and hay 100, paths, fences and floors 198, arrows 60, bombs 20. Coins stay 999, small keys 9, and the can
  holds 10 water. There is no limit of slots.
- **The item bar:** along the bottom of the screen, a slot for each thing that can be in hand: his best
  sword, then the bow, bombs, hoe, watering can and seeds in the order he found them. **The mouse wheel
  steps through the slots, and the keys 1 to 9 choose one** (a gamepad's shoulders step). The lit slot is in
  hand. A slot shows how many it has left: arrows, bombs, seeds, pours of water. With more than nine things
  the bar shows nine and moves with the choice.
- **In hand** (the left mouse button): with the sword's slot lit, the sword. The bow or bombs: those, until
  the arrows run out (then the sword, though the bow stays in hand) or the last bomb is gone (its slot goes,
  and the sword is in hand). A farm tool or seeds: the tool where there is work for it (facing the plot, or
  water for the can), and the sword everywhere else.
- **A full pack loses nothing:** what lies in the world, what grows to be gathered, what a chest holds and a
  ripe crop stay where they are until he can carry all of it, and he is told why. What he is given (a quest's
  reward, a present) goes in as far as it fits; the rest is laid at his feet and lies there until he picks it
  up.
- **Growth** *(P4b)*: three skills that rise with use, five levels each, at 0, 10, 25, 50 and 90 points.

| Skill | Raised by | Each level above the first |
|---|---|---|
| Combat | 1 for a monster beaten, 10 for a boss | A swing (any of the sword's attacks) and a shot cost a tenth less energy |
| Farming | 1 for a cell tilled, 2 for a crop picked | The hoe and the can cost a tenth less energy |
| Cooking | 2 for a dish cooked | A dish gives a tenth more energy |

  At level 5 a swing costs 0.3, a cell hoed 1.2 and watered 0.6, and a stew gives 84. A level rising is said
  once, and the pause menu shows the three. A dish is anything a recipe makes, so bread bought from Tilda is
  richer for a good cook too. Skills change energy and nothing else: never hearts, damage, speed or timing.

## 6. Time, food and sleep *(P2)*
*(Built so far: the clock, the day and the light in step 2a; the home, the bed and sleeping in 2b; energy in
2c; food, foraging and cooking in 2d; hours and the night in 2e; the meals made from crops in step 3c.)*
- **A day** runs from 06:00 to 02:00 in 14 real minutes. At 02:00 the hero passes out, as at zero energy, and
  wakes by his bed the next morning with half his energy and a tenth of his coins gone. The clock stops in
  conversations, in menus and in dungeons.
- **Light follows the hour:** peach at dawn, clear by day, orange then violet at dusk, blue at night. Lamps
  and house windows light at dusk and go out at dawn.
- **Hours:** Tilda's shop is open 08:00 to 18:00: outside those hours its door is shut and says when it
  opens (once inside, he can always leave). Villagers who stand outdoors go home at 20:00 and are back at
  06:00; those indoors stay where they are.
- **Night monsters** (outdoors, 20:00 to 06:00): half as much health again, 15% faster, and they see 30%
  further. They drop coins twice as often. They hit no harder. A monster is a night monster if he comes upon
  it at night: it is decided as he enters the area. Dungeons have no night, and bosses are never changed.
  Night monsters show pale in the dark.
- **The night has its own tune** out of doors.
- **Sleeping** in the bed at home ends the day, refills energy and hearts, and saves. He can sleep at any hour.
  Saving from the pause menu stays.
- **Food** restores energy; some meals heal a little. Raw crops can be eaten for about a third of their cooked
  worth. Cooking is done at the hearth at home, from recipes.

| Food | From | Energy | Hearts |
|---|---|---|---|
| Wild berries | foraged | 8 | |
| Mushroom | foraged in the Old Wood | 6 | |
| Bread | Tilda's shop, or 2 wheat | 30 | |
| Cherry blossom tea | 3 blossoms | 15 | |
| Roast turnip | 1 turnip | 22 | |
| Mushroom soup | 2 mushrooms, 1 potato | 35 | half |
| Vegetable stew | potato, carrot, turnip | 60 | one |
| Pumpkin pie | 1 pumpkin, 1 wheat | 80 | two |
| Berry jam *(taught by Wenna)* | 3 wild berries | 30 | |
| Carrot cake *(taught by Tilda)* | 2 carrots, 1 wheat | 50 | half |
| Shepherd's pie *(taught by Shepherd Edda)* | potato, turnip, mushroom | 70 | one |
| Cattail root | foraged in Willowmere | 6 | |
| Marsh berries | foraged in Willowmere | 9 | |
| Bog mushrooms | foraged in Willowmere | 7 | |
| Marsh stew | 2 bog mushrooms, 1 cattail root | 45 | half |
| Ember tea *(taught by Old Henrik)* | 1 wisp ember, 2 marsh berries | 90 | |

The last three are not known from the start: a villager teaches each as a friend (§10).

## 7. Farming *(P3)*
*(Built: the plot, the hoe and the watering can in step 3a; seeds and crops in 3b; buying, selling and the
meals in 3c.)*
- **The plot** is the field on the homestead (§15): 72 cells of soil (12 by 6) below the farmhouse, across
  the road. It is ground: the hero walks over it. Its corner by the house, 18 cells (6 by 3), is clear from
  the first day; the rest starts overgrown. *(Until the Homestead the plot was those 18 cells, in Hearthvale
  between Tilda's shop and the well: a save from then has its soil and crops in the clear corner.)*
- Hoe a cell, plant a seed, water it. A crop grows one stage each morning if it was watered the day before. Two
  dry mornings in a row and it withers. The watering can holds ten pours and refills at water: the pond in the
  corner of the farm, or the village's well and pond.
- A tool works on the cell the hero faces, and takes a moment. A tool with nothing to do says so and costs
  nothing. Watered soil is dry again each morning; tilled soil stays tilled.
- **Seeds** go on the item button like the tools: one is planted in the tilled, empty cell he faces. Planting
  costs no energy. The first pouch (five turnip seeds) lies at home with the tools; the rest are bought.
- **Watering starts the dry count again.** A ripe crop waits to be picked: it needs no more water and never
  withers.
- **Picking:** facing a ripe crop, a right click puts it in the pack and leaves tilled soil. Facing a withered
  one, a right click clears it away. Neither costs energy.
- **Crops never block.** The hero walks through his plot whatever grows there and tramples nothing.
- **Raw**, a crop gives about a third of what it is worth cooked: turnip 7 energy, carrot 7, wheat 5, potato 8,
  pumpkin 22.
- No seasons and no weather.
- Harvested crops can be eaten, cooked, sold, or given to villagers *(P4)*.
- Better hoes and cans, and sprinklers that water by themselves, are made at the workbench (§14).

| Crop | Days | Seed price | Sells for |
|---|---|---|---|
| Turnip | 3 | 5 | 12 |
| Carrot | 4 | 8 | 18 |
| Wheat | 5 | 6 | 10 |
| Potato | 5 | 10 | 24 |
| Pumpkin | 8 | 20 | 60 |

## 8. Enemies
| Enemy | Where | Behaviour |
|---|---|---|
| **Slime** | Countryside, dungeons | Hops toward you; weak |
| **Goblin archer** | Countryside, dungeons | Keeps its distance and shoots arrows |
| **Bat** | The ruin, dungeons | Erratic flight |
| **Cragboar** | The Old Quarry (one on each of floors 4 to 6) | A boar of quarry stone. Lines up with you on a row or column, winds up, and rushes in a straight line. Blows clink off it but while it skids or is dazed |
| **Iron Warden** (keep boss) | The keep | Stomps after you; blows clink off its iron. It opens its eye (the tell): an arrow there stuns it, then the sword hurts it. Rages at half health. *(Harder dungeons, 2026-11-23:)* 18 health, its eye open 1.6 s, stunned 2.4 s, and its touch costs a whole heart |
| **Crypt Shade** (crypt boss) | The crypt | Drifts after you; blows pass through it. Light all four braziers in its hall and the light binds it for a few seconds: now the sword hurts it. Then it snuffs them. Rages at half health: faster, with bolts. *(Harder dungeons, 2026-11-23:)* 22 health, bound 2.4 s, a bolt every 2 s, its touch a whole heart; a brazier burns only 10 s, so all four are lit in one run, and one that goes out ends the binding |

Enemies sometimes drop hearts or coins.
- **Monsters in the dungeons are tougher** *(harder dungeons, 2026-11-23;
  `docs/progress/dungeon-difficulty-plan.md`)*, each dungeon by its own numbers
  (`data/rules/dungeon.json`). In the ruin's cellar, the cistern and the keep: half as much health again
  (a slime takes two blows of the wooden sword, an archer three), 10% faster, seeing 20% further,
  archers shooting a fifth more often, hearts dropped half as often; a touch is still half a heart. In
  the crypt: twice the health, and a touch or an arrow costs a whole heart. On the quarry's floors 4 to
  9 as in the keep (from floor 7, a whole heart). Bosses and Bogwisps keep their own numbers, and
  monsters out of doors are as they were.
- **Bogwisp** *(Willowmere, 2026-11-17)*: a pale blue-green light over the marsh's pools, there only from
  20:00 until the night ends.
  - It drifts slowly at the hero, flares brighter for half a second, then darts in a straight line the
    way it was aimed when the flare began. A step aside is enough.
  - Its touch takes half a heart **and 15 energy**: the marsh at night wears him down as well as hurting
    him, and at no energy he collapses.
  - **It has no body in the dark:** a blow passes through. Inside the light of the Lantern he carries it
    turns solid, and two blows of a sword beat it. It always leaves a Wisp Ember.
  - The night's rules don't make it tougher, and it floats over water and reeds.
  - **Once Old Henrik's lanterns burn** (his favour, §10), a wisp that drifts into a lantern's light is
    solid too, Lantern or no Lantern.
- **Cragboar** *(the Old Quarry; `docs/progress/quarry-charger-plan.md`, step 1 built 2026-12-01, its
  art step 2 the same day, one on each of floors 4 to 6 in the slime's place step 3, 2026-12-02)*: a low,
  heavy boar of grey quarry stone.
  - It walks slowly to share the hero's row or column, then stops, paws the ground with its head down
    (a "!" over it, a shake, a scrape) for 0.7 s, and rushes straight along the line at 150 px a second,
    faster than he runs, up to six cells. The aim is fixed as it begins: one step aside is enough.
  - Anything that stops it short dazes it for 1.6 s: a wall, a rock (which stays whole), a ledge up or
    down, a pit's edge, the map's edge, **or the Wooden Shield held up before it**. Reaching him (one
    heart) ends in a 0.6 s skid, and running its full length in a 0.8 s skid.
  - **Blows clink off its stone hide** (sword, arrows, bombs) but while it skids or is dazed, and then its
    touch does no harm. Health 6 (9 on the deep floors: two dazes with the wooden sword, one with the iron).
  - It drops iron ore, three stone, a heart, or nothing.

## 9. Dungeons & puzzles
- Rooms on a grid; the camera shows one room at a time; doors between rooms.
- **Small keys** open locked doors in their dungeon. The **big key** opens the boss door.
- **Puzzle pieces:** push blocks, pressure plates, switches (hit with the sword or an arrow), cracked walls
  (bombs), and shutter doors that open when every enemy in the room is beaten.
- **Pits:** stepping into one costs half a heart and puts you back at its edge. A push block pushed in fills
  it. Enemies on foot keep out; bats and arrows cross.
- **The dark and torches:** in a dark dungeon you see only what light reaches. With the Lantern, a right click lights a
  torch; lit torches open doors. Some burn only for a few seconds, so several must be lit in one go.
- *(Harder dungeons, 2026-11-23; built, in no room yet until the next steps:)* **crystals that turn
  back** to red a few seconds after a hit, blinking white in their last second, so several must be
  blue at once; **plates pressed in an order** (told by an inscription in the room), where a wrong
  step starts the set over; and **shutters that open while a crystal is red**, so one toggling
  crystal opens one way and shuts another.
- **The Old Keep, made harder (2026-11-23):**
  - **The plate room** has three plates to hold at once, two blocks and two pillars. The plates lie in
    the west, the blocks start in the east, and a block pushed against a wall is lost to it until he
    leaves the room. It takes 20 pushes.
  - **The quiver** in the armoury holds 25 arrows (it held 15).
  - **The armoury's** crystal on the ledge (an arrow) and a second one in the far corner (the sword)
    turn back after 4 s, and must be blue together.
  - **The twin crystals are three:** one on the floor and one on a ledge in each northern corner, all
    blue at once, each for 5 s.
  - **The big key room's** bars want its guards beaten *and* the watch's rounds walked: four plates
    in its corners, stepped onto in the order its plaque reads (north-east, south-west, north-west,
    south-east).
  - **More monsters:** a bat at the entrance, an archer among the guards, a slime in the store, a
    slime and an archer in the great hall, two slimes in the plate room, a bat in the armoury, a
    third archer and a bat in the gallery, a third bat by the crystals, and a second archer in the
    big key room: 30 monsters where there were 18.
- **The Chapel Crypt, made harder (2026-11-23):**
  - **The Narthex's and the great hall's** two torches stand in opposite corners and burn 6 s: both
    lit in one run (their bars stay open once lifted).
  - **The Lantern's Tomb** is cut by a wall with two barred gaps: one open while its crystal is red,
    the other while it is blue. The Lantern lies behind the blue one, the torch that opens the way
    north behind the red one.
  - **The Dark Path's** two torches stand at the two ends of its winding way and burn 8 s.
  - **The Knight's Tomb** has four torches, burning 5.5 s.
  - **The Ossuary's** key wants its guards beaten and three plates visited in the order its
    inscription gives (the south torch, the north torch, the foot of the pillar).
  - **The Broken Floor** has a pit before the Reliquary's door too, and a second block beyond the
    first trench, against the north wall, to fill it. (A game saved past that door finds it filled.)
  - **The Reliquary's** two crystals across its pit turn back after 4 s: both blue at once.
  - **More monsters:** a bat in the Narthex, the Tomb, the Dark Path and the Reliquary, a slime in the
    Trench and the Broken Floor, an archer in the great hall and the Ossuary.
- **The ruin's cellar and the cistern, made harder (2026-11-23):** the cellar has a bat in its hall;
  the cistern, which had no monsters, has two slimes and a bat. The cistern's plate room has two
  plates that don't latch, one for the hero and one for a block, and its treasure wants both its
  plate (the block on it) and its crystal (an arrow), where either did.
- **The quarry, made harder (2026-11-23):** one more monster on each floor below the first: an
  archer on floors 2 and 3, a slime on 4 to 6, a Bogwisp on 7 to 9.
- Each mechanic is introduced on its own, then combined.

## 10. Village & economy
- **Coins** drop from enemies, grass and pots, and come from selling crops and what the quarry gives.
- **Tilda's shop** has a list to buy from and a list to sell on, opened from her conversation. She sells ten
  arrows (5 coins), three bombs (8), a loaf of bread (6), the Pickaxe (25), for the homestead (§15) fibre five at a time (6), a hedge (5), a red, yellow or blue flower bed (3) and an oak or cherry sapling (10, 30), and a seed of each crop at its price (§7). She buys
  what the crops give, one at a time, at each crop's price, and what the quarry gives (§14): copper ore (2
  coins), iron ore (3), gold ore (7), a crystal (10), and a copper, iron or gold bar (8, 12, 25). Nothing
  else: not stone, wood or coal. The list stays open for as many
  deals as he likes and says why one can't be made: not enough coins, no room to carry it, a full purse. She
  is open from 08:00 to 18:00 (§6).
- Villagers give hints and small quests (data-driven).
- **Friendship** *(P4c)* is twenty points a villager, a mark for every four: five marks.
  - The first talk of a day is worth 1 point.
  - A gift is worth 3 if they like it and 1 if not. One gift a villager a day. At five marks a gift is still
    taken and adds nothing, and the villager has words of their own for it.
  - Food and what is cooked with can be given, and nothing else. With something to give, a villager's
    conversation offers "I brought you something.", which opens a list of what he carries.
  - A mark gained is said once; the pause menu's Friends page shows every villager's marks.
  - **At two marks** a villager asks a favour or teaches a recipe *(P4d)*:

| Villager | At two marks | Gives |
|---|---|---|
| Pip | A Pie for Pip: 1 pumpkin pie | 15 coins, and a secret about the Old Wood's shrine |
| Guard Rolf | Rations for the Watch: 3 bread | 10 arrows and 20 coins |
| Farmer Oda | Seed Stock: 5 wheat | 3 pumpkin seeds |
| Elder Bram | The Elder's Supper: 1 vegetable stew | 30 coins, and more of Aldric the wright's tale |
| Wenna | teaches berry jam | |
| Tilda | teaches carrot cake | |
| Shepherd Edda | teaches shepherd's pie | |
| Old Henrik | Lights on the Marsh: 3 wisp embers | the marsh lanterns lit, and ember tea |
| Nell *(N10)* | tells where a sprung bow lies (the Spring Bow, on the Lookout) | |
| Liftkeeper Hod *(N10)* | tells how a Ram Engine is beaten | |
| Gleaner Maud *(N10)* | with two marks with Nell as well: tells where a blade was left (the Plough Blade) | |

  - **At three marks** the two who taught a recipe at two ask a favour that wants something from the
    quarry *(2026-11-17)*:

| Villager | At three marks | Gives |
|---|---|---|
| Wenna | Black for the Loom: 5 coal, for dye | 30 coins and 2 cherry blossom tea |
| Shepherd Edda | New Shears: 2 iron bars | 50 coins and a shepherd's pie |

  - **At four marks** each gives a present, once: Elder Bram 40 coins, Wenna 25 coins, Tilda 3 potato seeds,
    Farmer Oda 3 carrot seeds, Pip 10 coins, Guard Rolf 30 coins, Shepherd Edda 4 wheat seeds, Old Henrik
    3 bog mushrooms, Gleaner Maud 3 Engine Wire, Nell 2 Lamp Glass, Liftkeeper Hod 3 coal. No hearts.
  - A favour can be put off and is asked again at the next talk.

| Villager | Likes |
|---|---|
| Elder Bram | Vegetable stew, cherry blossom tea |
| Wenna | Cherry blossoms, cherry blossom tea |
| Tilda | Pumpkin pie, wheat |
| Farmer Oda | Bread, pumpkin |
| Pip | Wild berries, pumpkin pie |
| Old Henrik | Marsh stew, bread |
| Guard Rolf | Bread, mushroom soup |
| Shepherd Edda | Mushroom soup, carrots |
| Gleaner Maud *(N10)* | Bread, fried egg |
| Nell *(N10)* | Berry jam, wild berries |
| Liftkeeper Hod *(N10)* | Mushroom soup, roast turnip |

## 11. Story
*Built 2026-12-23 (N10; `docs/progress/N10-plan.md`, "As built"). Every name, word and choice is a working
choice, not the user's approval, and theirs to change. The user played its start by hand, as far as the
farmhouse's tools ("looks good and feels good"); the rest was seen in tests and capture shots only. The cosy
game's story (Sir Aldric the knight, "A Place of Your Own") is on the branch `cosy-version`.*

**What happened.** The valley was worked by engines its **wrights** built: ploughs as long as a barn, digging
wheels, watch engines by every road and a lamp line along each. One autumn they all stopped in a day. The
harvests failed, most people walked out, and Hearthvale is the one hearth that never went out. What only the
last wright knew is that something came out of the engines that day, a hanging black soot that puts out any lamp
it touches: **the Pall**. **Aldric the wright** drew it down under Hearthvale's chapel, bound it there with four
flames, set the one watch engine that still answered him, **the Iron Vigil**, in the old keep, and died. Now the
flames burn low and the Vigil has woken: Hearthvale sees a lamp burning where no lamp should.

**The main quest, "One Hearth More"** (its id is still `a_place_of_your_own`), is in the quest log from the first
morning and is the new player's guide:
1. Follow the lane west to the empty steading Elder Bram has given him, and take the flask, the hoe, the
   watering can and the seeds.
2. Till a patch of the field's clear corner and plant a seed.
3. Fill the flask with sweet water at Hearthvale's well.
4. Search what the old days left lying, and find some Scrap.
5. Make a Shovel and dig up some Clay.
6. Make a Watch Fire for a night out in the fields.
7. Take the road east and find the gleaners' camp in the Ploughlands.
8. Hear Elder Bram out: he speaks of the lamp in the keep and asks for the promise.
9. Quiet the Old Keep. Its gate in the Old Wood is chained until Bram gives his word.
10. Rest. The chapel's bars lift at dawn on the day after the Vigil falls.
11. Go down into the crypt and end the Pall.
12. Done; play goes on.

Steps 3 to 7 teach and never stand in the way: Bram speaks of the keep as soon as a first seed is planted,
whatever the journal says, and if the Vigil falls early the journal moves straight to step 10. A step is done
once he has ever held the thing it asks for.

**The two old works** keep their rooms, puzzles, monsters and numbers. The Old Keep is the wrights' house of
watch engines; the Chapel Crypt is where Aldric bound the Pall, and he lies there beside the lamplighters. It is
told in a few lines: Bram before and after the keep, the plaques, and the closing words of each dungeon.

**The ending.** The engines do not start again. What he wins back is small and can be seen: the lamps on the
South Field, the North Fields and the Old Wood burn from dusk to dawn (for show: the night's monsters still
come), and a second hearth is lit in the valley, his own. The ending's screen says how long the game took, the
hearts won and the quests finished, and then the days it took, the crops grown, and how many of the eleven
people are friends (three marks or more). Play goes on after it.

**Settlements, not sides.** Hearthvale is the holdout. A second small settlement, **the gleaners**, takes the
dead ploughs apart in the Ploughlands and walks the scrap in to trade for food: **Gleaner Maud**, who leads them,
and **Nell**, who studies the engines and would like to make one lamp light. Both stand in the roofless waystation
by day and are away from 20:00 to 06:00. **Liftkeeper Hod** stands by the lift in the Old Quarry's hall at every
hour. Each is befriended as the others are (§10). A settlement's trust is its people's friendship: with two marks
with both Maud and Nell, Maud calls him one of the camp's own and tells him where a blade was left. There is no
reputation screen, no number shown and no side to choose. Nothing is sold or asked for at the waystation.

**The twelve favours** are the same twelve, retold for the holdout, with the same needs and rewards but one:
Oda's basket of eggs ("Eggs for the Waystation") goes to Gleaner Maud, not to Tilda. "Market Day" is "Trade
Day", the day the gleaners walk in to trade.

## 12. Tone & look
**Weary but hopeful.** The world ended a long time ago, and this is about making a small place good again. Not
grim for its own sake, and not jokes in the ruins.

**The ground and the sky (N2, built 2026-12-16; a working choice, not yet picked by the user's eye):** the
valley floor is dry tan earth, the roads packed grey-brown earth, the water low and grey-green; the tended
field and what he plants are the only rich green. The day is hazy and warm, dusk eased, the night a little
less blue.

**Ruins (N3, built 2026-12-22; a working choice, seen in capture shots, not played by hand):** the holdout
is patched, not fallen: people live in it. Its roofs are worn, with a rusted plate and a nailed board, its
stone cracked, its windows half boarded and still lit at night, its doors banded. The rooms are poor and
scavenged: worn boards, sacking, rough furniture. Out of doors a patched well, an iron cask, rags on the line
and the market stall under a tarpaulin. **The standing stones are dead watch engines** (a dark lamp drum on a
braced iron tripod, the setting's first engine), and small bits of rusted iron lie in the ground. The
homestead's overgrowth is dead scrub, thorn, old timber and pale rubble. The title shows dusk over the dry
valley, a great dead engine half sunk, the keep, and one small tree in blossom, with the line "The engines
stopped. One hearth still burns." The homestead is shown as "Your steading" since N10.

**The look *(N6 and later)*:** the valley after the engines stopped, in the same modern pixel art. The
people and the monsters are the wasteland's since N5, and dead lamp posts stand by the countryside's roads;
great hulks and more scrap heaps on the maps come with N6 and N8; most item icons are still the cosy game's;
the dungeons became old works in N10, by their words only. What
follows is the older description, true only where those phases have not yet repainted:
a storybook countryside. Half-timbered houses
under thatch, red clay tiles or blue slate, with smoking chimneys, and a stone chapel; darker, colder dungeons.
- Many shades per material and soft saturation; shadows lean violet and lights lean warm.
- Outlines only where a shape needs one, in a dark shade of the thing itself *(P1; today everything is outlined)*.
- Real light: lamps, hearths, torches and windows light what is near them, and the hour colours the air *(P1, P2)*.
- The scenery is still, but for the water: it ripples, foams at the bank and mirrors what stands by it. Mist lies
  in the Old Wood (petals lay under the cherry trees until the trees went, 2026-12-06). *(Until 2026-11-13 the grass, the trees and the
  washing moved in the wind, petals and specks drifted and the mist with them; the user asked for a still
  world.)*
- The hero is an original young adventurer: a blue tunic with gold trim, a red scarf, a leather vest, his sword
  on his back, and his hood worn down so his hair shows *(P1; today the hood is up)*.

## 13. Out of scope (unless asked)
A generated world, a side-on view, 3D, digging down through layers or changing the ground's height,
multiplayer, firearms, vehicles, companions, monsters that break what he builds or raid his camp, roofed
buildings off his own land, weather, seasons, heat and cold, wear on gear, a carrying limit, new kinds of
monster behaviour, new dungeons, a reputation screen or sides to choose, perks or a skill tree, voices, new
clothes for the hero, more than one new map (N8's, on the user's word), fishing, placing furniture by hand
indoors, swimming and climbing (still never). And nothing of any other game's own, at any time.

## 14. Mining and crafting *(2026-11-17)*
**Mining**
- **The Pickaxe** is sold at Tilda's for 25 coins. It goes on the item bar like the hoe, and strikes the
  rock the hero faces. A blow costs 2 energy.
- **The Old Quarry** has an entrance hall and ten floors, each one screen:
  - floors 1 to 3: stone and copper ore, with slimes;
  - floors 4 to 6: iron ore and coal, with bats and goblin archers;
  - floors 7 to 9: gold ore and crystals, with Bogwisps. They are lit as the floors above them, in the
    dungeon's dimness (the user's word of 2026-12-06: "take out the darkness in the mines"; until then
    they were dark, and without a light he saw a cell or so). The Lantern still gives a Bogwisp a body;
    without it he sees the wisps but can only dodge them.
- **Rocks:** a plain rock, copper and coal take two blows; iron, gold and crystal three. Ore shows in the
  rock. A broken rock leaves one of what it held lying in its cell. Only the pickaxe breaks a rock.
- **The ladder down** is in sight from the moment he arrives on a floor (since 2026-12-03, the user's
  word: "its visible at all times"): it stands in the place of one of the floor's plain rocks, where no
  rock stands that day, and he can walk to it without breaking a rock. Every ladder up climbs out to the
  entrance hall. Coming to floor 4, floor 7 or floor 10 opens the lift in the hall to that floor, for good.
- **Each morning** every rock is back in its own place, and which of them hold ore and which place is the
  ladder's is rolled anew.
- **The clock runs** in the quarry, unlike in the keep and the crypt: a day spent mining is a day gone.
- **A fall** in the quarry ends in the entrance hall, whole, with what he carries but a tenth of his
  chits, 30 at the most *(N11)*.
- **A heart piece** is walled in by rocks on the last floor.
- **Mining** is a fourth skill: a point for a rock of ore or coal, none for a plain rock. Each level takes a tenth
  off the energy of a blow, and adds a twentieth to the chance that a rock of ore leaves one more.
- **What he can't carry stays lying:** stone stacks to 100, ores and coal to 60, crystals to 20 (doubled on
  2026-12-03).

  - floor 10, the Ember Hollow (the lava cavern plan, 2026-12-01): basalt round pools of glowing lava,
    which is a wall he can't cross, as water is; dim and warm, not dark; with bats and goblin archers.
    Its rocks are three of Ember Ore, two of gold and one of coal (step 2, 2026-12-02). **Ember Ore
    wants the Iron Pickaxe** (two blows; a lesser one is told it wants a better pickaxe); the furnace
    makes an Ember Bar of three and a coal overnight; Tilda pays 12 for the ore and 40 for a bar. The
    Ember Pickaxe (the Iron and 3 bars: one blow at Ember Ore), Hoe and Watering Can (the Iron and 2
    bars: four cells a stroke) are known once a bar is found, at the end of the workbench's "Make".
**Crafting** *(built 2026-11-17)*
- **The workbench** stands in the hero's home (the farmhouse, since the Homestead) from the first day. Its list (three tabs since the Homestead: "Make"; "Place" for what is set down on the farm; "Build" for the buildings' plans, §15) shows what he knows how to make,
  what the thing under the cursor needs beside what he has ("Stone 12 of 20"), and greys out what he
  can't make now. A recipe is known once the thing it waits on has been found (held even once), or once
  a skill has risen; the Woven Rug is known from the start.
- **The furnace** (20 stone, 5 copper ore) smelts overnight: three ore and a coal for a bar, one load a
  night of one metal, five bars at the most. Lit today, the bars are there from the next morning. Coal
  comes from floor 4 down, so nothing is smelted before the lift's first stop.
- **Furnishings** each have their own place in the farmhouse (the same room the cottage was) and are made once: the furnace, the storage
  chest (10 wood, 1 copper bar), the Standing Lamp (1 copper bar, 2 wood, 1 coal), which is a real
  light, and the Woven Rug (8 wheat, 3 cherry blossoms), beside the bed.
- **The chest** holds 24 stacks, and may hold several stacks of one thing. Its two lists are the pack
  and the chest; choosing a line moves that stack across, as much of it as there is room for. It keeps
  what stacks; coins, keys and quest things stay with the hero.
- **Wood** comes from fallen branches (one blow of the axe, 1 wood) and old stumps (three blows, 2
  wood): ten branches and five stumps across the North Fields, the Old Wood and the South Field, back
  each morning. **The axe** (since 2026-11-27) lies in the farmhouse and is not sold; it cuts the wood
  he faces, a blow for half a point of energy, and nothing else (not grass, weeds, bushes, pots or
  trees). The sword only knocks on wood ("It wants an axe."); a bomb still breaks it.
- **Bombs** can be made: 1 coal and 3 stone for three.
- **Better tools** are made from the tool before them, and cost the same energy to use:

| Tool | Plain | Copper (2 or 3 copper bars) | Iron (2 or 3 iron bars) |
|---|---|---|---|
| Hoe | tills 1 cell | 2 cells in a line | 3 cells in a line |
| Watering Can | waters 1 cell a pour | 2 cells a pour | 3 cells a pour |
| Pickaxe | 2 or 3 blows a rock | one blow fewer | two fewer (every rock in one) |
| Axe | 1 blow a branch, 3 a stump or a log | a stump or a log in 2 | in 1 |

- The cell he faces decides whether a stroke is made; the cells beyond it get it if they can. The
  pickaxes wait on Mining 2 and 3; the hoes, cans and axes on a first bar of their metal.
- **The sprinkler** (1 copper bar, 1 iron bar; Farming 2) is set on a tilled, empty cell of the plot from
  the item bar, and taken up again with a right click. Each morning it waters the four cells beside it,
  not the corners. Nothing can be planted in its own cell.
- **The Miner's Lantern** (the Lantern, 1 gold bar, 1 crystal) lights 80 pixels round the hero, where the
  Lantern lights 56.
- **Materials** (stone, wood, ore, coal, bars, crystals) can't be eaten or given as gifts.

**Balance** *(2026-11-17; the numbers were settled with the user the same day)*
- **Tilda buys** ore, bars and crystals at the prices in §10. Three ore and a coal make a bar, and a bar
  sells for more than its three ore. Stone, wood and coal are not bought.
- **Two favours** want what the quarry gives: Wenna's five coal and Shepherd Edda's two iron bars (§10).
- **Eight days were played** by a script that presses real keys, from a new game, with days on the plot
  and days in the quarry. What each day cost and paid, set beside the plan's first guesses, and the
  numbers proposed for changing are in `docs/progress/mining-balance-report.md`.
- **Tuned on the user's word:** Tilda pays a third less than first set (the prices in §10 are the new
  ones); Mining rises by a point for a rock of ore and none for a plain rock (it had been two and one,
  and reached its top level on the second day); floors 4 to 6 have two coal rocks each, not four.

## 15. The Homestead *(2026-11-17; `docs/progress/homestead-plan.md`)*
*(Built: phase 1, the farm and the home's move, phase 2, placing things, phase 3, buildings, and phase 4,
animals. Phase 5, the balance, is planned and not built.)*
- **The farm** is an old farmstead on the road west of Hearthvale, left to the hero: the lane through the
  village runs on through the west woods and comes in at the farm's east edge. It is a map of its own, 40
  by 30 cells, with woods all round.
- **The walk is short:** twelve cells from the edge to the farmhouse door (under three seconds), and about
  eight seconds from the village square, where a new game still begins.
- **The farmhouse** is the hero's home: the same room the cottage was, with the bed, the hearth, the
  workbench and every furnishing in the same places. He sleeps there, and wakes there after staying up
  until 02:00 or collapsing. Its door opens onto the farm. The tools and the first seeds lie inside it.
- **The old cottage** in Hearthvale stands empty: "The cottage stands empty, and its door is locked."
- **The field** lies below the farmhouse across the road (§7), and **a pond** in the south-west corner
  fills the watering can. There is no well on the farm until one is built (phase 3).
- **Nobody lives there, nothing hunts there, and nothing grows to be gathered.**
- **The land starts overgrown.** The field's corner by the house (18 cells) is clear; the other 54 cells
  of it, and about ninety places round the land, carry something: 145 in all.
  - **The sword clears** weeds (one blow, 1 fibre) and a bush (two, 2 fibre); **the axe** a fallen log
    (three, 3 wood) and an old stump (three, 2 wood; since 2026-11-27, the sword's until then). A bomb
    does what either does.
  - **The pickaxe clears** a rock (two blows, 1 stone). A boulder wants the Copper Pickaxe (three blows,
    or two of the Iron; 4 stone) and a great boulder the Iron (three; 8 stone). A lesser pickaxe is told
    "It wants a better pickaxe." and spends nothing. Nothing on the field needs a better tool.
  - **What it leaves lies in its cell** until he walks onto it, and stays lying if his pack is full.
  - **Cleared is cleared:** no morning brings it back. (A branch in the countryside is back the next
    day, and a rock in the quarry too.)
  - **A cell with something on it can't be tilled:** "Clear this first."
  - **In all** the land gives 102 fibre, 58 wood and 80 stone. Fibre is a new material; the buildings of
    phase 3 are thatched with it.
- **It has music of its own:** an easy tune by day, and after dark a quieter one of its own in place of
  the night tune the rest of the countryside has. The farmhouse plays the day's.
- **The story's words** say so: the title ("An old farm, a field gone wild, and lights over the old
  keep."), the main quest's first three stages and its last, Elder Bram's welcome and his tale of Sir
  Aldric, whose farm it was. Nothing else in the story changed.
- **An older save loads with nothing lost:** a hero saved in the cottage is in the farmhouse on the cell he
  stood on, and his soil, crops and sprinklers are in the field's clear corner.
- **Build mode** *(phase 2)*: B opens it, on the homestead only ("You can only build on your own land."
  anywhere else). The hero stands still and the clock with him.
  - **The mouse points at a cell,** and the movement keys move the ghost a cell at a time. The ghost
    shows the thing chosen: green where it fits, red where it doesn't, with the reason in a line of
    words. Only what is on screen can be built on.
  - **A left click sets the thing down** and takes one from the pack; **a right click takes up** what
    is under the ghost and gives it back, if there is room for it. Neither costs energy or time.
  - **The build bar** takes the item bar's place: everything he carries that can be set down, each
    with how many. The wheel and the keys 1 to 9 choose. B, Tab or Esc leave.
  - **The hand** is the bar's first slot: with it a left click lifts a thing and the next sets it
    down elsewhere, as it is (a sapling keeps the mornings it has grown). A right click lets it go.
  - **Two things to a cell at most:** one lying (a path, a floor, a flower bed) and one standing (a
    fence, a gate, a hedge, a lamp post, a bench, a sapling).
  - **Never on** trees, water or the house; the road, the path to the door or the way out; a
    doorstep; the field; anything that still wants clearing; and, for a standing thing, the cell he
    stands in.
  - **A fence blocks.** A gate lets the hero through and keeps animals in (phase 4). A path is walked on.
    He walks before a fence and behind it.
- **Buildings** *(phase 3)*: five, one of each, bought as plans at the workbench's "Build" tab with
  materials and coins, and set down in build mode.
  | Building | Cells | Costs | Known once | What it does |
  |---|---|---|---|---|
  | Well | 2 by 2 | 40 stone, 10 wood, a copper bar, 80 coins | a copper bar is found | the can fills at it |
  | Silo | 2 by 2 | 30 stone, 10 wood, 2 copper bars, 100 coins | Farming 2 | holds 60 hay |
  | Coop | 4 by 3 | 30 wood, 20 stone, 15 fibre, 150 coins | wood is found | a room (room for 4 animals) |
  | Barn | 6 by 4 | 30 wood, 40 stone, 25 fibre, 4 iron bars, 600 coins | Farming 3 | a room (4 animals) |
  | Shed | 4 by 3 | 30 wood, 20 stone, 15 fibre, 2 copper bars, 200 coins | a copper bar is found | a room for two chests and a furnace |
  - **A plan bought is a kit** in the pack (never in a chest). In build mode its ghost covers the
    building and the doorstep before its door, green or red with the reason; set down, it is a building
    site that day, and **the building stands the next morning,** with a word and a sound.
  - **A plan refused says what is short** ("You are short of 40 Stone, 10 Wood and 80 Coins.").
  - **The Coop, the Barn and the Shed have rooms** of their own, entered by their doors; coming out, he
    is before the door, wherever the building stands. The Coop's and the Barn's are where the animals
    live.
  - **The Shed** takes two more chests and a second furnace, made at the workbench once it stands (at
    the farmhouse's own costs), each in its own place; each furnace takes one load a night.
  - **The Big Coop** (20 wood, 10 fibre, 2 iron bars, 350 coins) **and the Big Barn** (30 wood, 30
    stone, 2 gold bars, 800 coins) are bought like plans once their building stands, and finished the
    next morning, in the same place: room for 8 animals.
  - **The meadow's fourteen tufts of tall grass** leave a hay each when cut and are back the next
    morning; a right click puts the hay he carries in the Silo, as much as it holds.
  - **Moving is free and at once:** the hand lifts a building and sets it down elsewhere, with what is
    in it. **Pulling one down** asks first, and only an empty building goes: half of each material that
    went into it comes back (no coins), and what the pack can't take lies at his feet. A site taken up
    gives its kit back.
  - **A building looks of a piece with the farmhouse:** the village's own house tiles, a house's shadow
    and a ridge he walks behind.
  - **What is set down:** fifteen things, each taking one cell.
- **Animals** *(phase 4)*: chickens, sheep and cows, bought from Farmer Oda.
  | Animal | Lives in | At Oda's | Gives | Fed and petted | Tilda pays | Grass it eats |
  |---|---|---|---|---|---|---|
  | Chicken | the Coop | 60 coins | an egg | every morning | 8 | 4 cells |
  | Sheep | the Barn | 180 coins | wool | every third morning | 40 | 6 cells |
  | Cow | the Barn | 240 coins | milk | every second morning | 30 | 8 cells |
  - **Farmer Oda's stall** stands beside her by her field. "Have you any animals to sell?" opens her
    list. An animal is refused without its building standing on the farm, or with the building full (4,
    or 8 in the big one; sheep and cows share the barn); bought, it is in its building.
  - **Each morning each animal is fed,** in turn: by the grass of its building's pasture while there is
    enough, else by a hay from the silo; else it goes hungry that day, and shows it.
  - **A pasture** is the grass the animals can reach from their building's door without crossing a
    fence, a gate, a hedge or anything that stands. Ground that runs on to the road is no pasture. A
    path, a floor or a flower bed, and the field, are walked over and not grazed.
  - **Fed and petted the day before, it comes a whole morning nearer** its egg, fleece or pail; fed and
    not petted, half a morning; hungry, none. A product waiting stops the next. Nothing dies or runs
    off.
  - **By day (06:00 to 20:00)** the animals of a building with a pasture are out in it; the rest stay in
    their room. **By night** all are in. They wander, block nobody and never use a door.
  - **One right click pets an animal,** with its cluck, bleat or low, **and takes what it has ready**
    (it shows over its head). With a full pack the product waits. Each product taken is a point of
    Farming.
  - **What the products are for:** eaten raw (an egg 6 energy, milk 18), given as gifts, sold to Tilda,
    cooked at the hearth (all known from the start: a Fried Egg, one egg, 20 energy; an Omelette, two
    eggs and a mushroom, 50 energy and half a heart; a Custard, an egg and milk, 65 energy and a heart),
    and woven at the workbench: Cloth (2 wool, which Tilda buys for 100) and a Wool Blanket (2 cloth),
    which lies on the bed, for show.

    | Thing | Lies or stands | From | Cost |
    |---|---|---|---|
    | Dirt Path | lies | the workbench | 1 stone makes 4 |
    | Stone Path | lies | the workbench | 2 stone make 4 |
    | Wood Path | lies | the workbench | 1 wood makes 4 |
    | Wooden Flooring | lies | the workbench | 2 wood make 4 |
    | Stone Flooring | lies | the workbench | 3 stone make 4 |
    | Fence | stands, blocks | the workbench | 1 wood makes 2 |
    | Gate | stands; the hero walks through | the workbench | 3 wood |
    | Lamp Post | stands, blocks; lit from dusk to dawn | the workbench | 1 iron bar, 1 coal, 2 wood |
    | Bench | stands, blocks | the workbench | 4 wood |
    | Hedge | stands, blocks | Tilda | 5 coins |
    | Flower Bed: red, yellow, blue | lies | Tilda | 3 coins each |
    | Oak Sapling | stands, blocks; a tree after 4 mornings | Tilda | 10 coins |
    | Cherry Sapling | stands, blocks; a cherry tree after 6 mornings | Tilda | 30 coins |

  - **A lamp post** burns with the village's lamps, from 18:30 to 06:30, steadily.
  - **A sapling** needs no water. It shows three pictures as it grows, changing with the morning, and
    is then a tree the hero walks behind. **A tree taken up gives back its sapling.**
  - **The workbench has two tabs:** "Make", its list as it was, and "Place", the nine made there.
    **Tilda sells** the hedge, the flower beds and the saplings, and fibre five at a time for 6 coins.
  - **It is all kept in the save,** and there after a night.

## 16. The wasteland *(2026-12-16; `docs/progress/wasteland-pivot-plan.md`)*
What the pivot added, each part with the phase that built it. Every number is a working choice, the user's
to change.

**The setting: the engines stopped.** The valley's people once built great engines that dug, ploughed and
kept watch: the Iron Warden is one, the quarry's lift another. One year they stopped. Some still walk, and
nobody remembers how to mend them. What is left to find is scrap, wire, glass and parts; the dangers are the
engines that still walk and the people who strip what is left. Weapons are blades, bows, crossbows, things
thrown and bombs: no firearms. Names for the engines, the money and the places come with the phases that
show them, each checked against the rule that nothing is another game's.

*The four parts below are built (N4, 2026-12-22); every number in them is a working choice, not yet
settled by the user, and none has been played by hand.*

**Thirst (N4, built).** A flask (it lies in the farmhouse, and holds four drinks) and a short blue bar under
the energy bar that runs down with the day (4 an hour since N11, 2.5 before), with work and a little in a
night. Under 30 of 100 he is thirsty
and everything that costs energy costs a quarter more; empty, half more. Thirst never costs hearts, never
ends a day and never kills. A well gives Sweet Water, drunk at the well or from the flask (R); a pond, a
stream or the marsh gives Ditch Water, which is never drunk until the hearth boils it, one for one. Milk,
the teas, the soup and the stews quench a little.

**Food that is needed (N4, built).** One rule: after a day with nothing eaten, sleep gives back three
quarters of his energy. A drink is not food.

**Scarce supplies (N4, built).** Tilda has only so much of each ware a day ("2 left", "sold out"), full again
each morning; no price changed. The one kind of money is the **chit**, a stamped brass token the engine
yards paid a day's work with. No barter. Since N11 she buys Scrap, 1 chit each.

**Searching ruins (N4, built).** Eighteen things on seven maps (old trunks, scrap heaps, engine husks and
Willowmere's fallen hut) searched with a right click, each giving a roll from its own table, known from the
save's number, the day and the place. A heap is worth another look after three mornings; the rest are
searched once. They give Scrap, Engine Wire and Lamp Glass (which nothing uses until N6, N7 and N9) beside
food, arrows and chits.

**Harsher nights (N5, built 2026-12-22; every name and number a working choice, the user's to change).**
More appears only at night in the wastes, so being out after dark is a choice: from 20:00 until morning two
Lampmoths and one Breaker of the night are out on each of the South Field, the North Fields and the Old Wood
(never in the village or on the homestead), no stronger than the night already makes the day's kinds, back
each night, and no part of the bounty. Two lamp posts by the road on each of those maps are dead at every
hour; only Hearthvale's burn (`data/rules/lamps.json`). The eight people are the same eight in patched,
darker, layered clothes. The seven monsters are redrawn on their own frames and shown under new names, with
no id, number or behaviour changed: the slime is the **Tamper** (a dented iron pot on one sprung foot), the
bat the **Lampmoth** (a soot-grey moth), the goblin archer the **Breaker** (a hooded figure with a wrapped
face and a short bow), the Bogwisp the **Straylight** (a thin blue-white flame; its ember is the Stray
Ember), the Cragboar the **Ram Engine** (a low riveted engine with a ram plate and a lamp), the Iron Warden
the **Iron Vigil** (the dead watch engines' lamp drum, on struts), and the Crypt Shade the **Crypt Pall** (a
hanging clot of soot with two pale lights). Where this document still says the old names below, the screen
shows the new ones. The tale's words are the new game's since N10 (§11).

**Zones (gathering and digging: N6; building there: N7; both built 2026-12-22).** Wide stretches of the three
countryside maps where he can gather, dig and build (walls, a door, a chest, a fire) in build mode,
as on his own land. Nothing built may lock him in or out. Dug earth and what he clears never come back; old
timber does after some days. **As built in N6, every number and place a working choice, the user's to
change:** the South Field, the North Fields and the Old Wood each have a zone (295, 243 and 430 cells of open
waste ground, never shown on the screen), kept off the roads, the ways in and out, water, walls, people,
chests, signs, the things to search, the dead lamp posts, the vegetable patch and the quarry's rails; a test
holds for each map that the whole zone walled up cuts off no cell outside it. On each map stand six dead
scrub and three thorn (the sword clears them, for good), four pale rubble (two blows of any pickaxe, 2 stone,
for good), three old timber (three blows of the axe, 3 wood, back after four mornings) and three scrap heaps
to search (one from N4, two more). **The Shovel** is made at the workbench from 4 Scrap and 2 Wood once Scrap
has been found, and is held on the item bar: a left click takes the top off the zone cell he faces for 3
energy and leaves **dug earth**, flat, dark, walked on, kept for good and never dug twice. What comes up is
rolled once for that cell from the save's own number and lies there to be walked onto: nothing a little under
half the time, else Clay (for N7's walls), stone, scrap, fibre, a few chits, and now and
then wire, glass, copper ore or coal; never seeds. Where he may not dig he is told why in a few words ("That
is the road.", "This ground is kept clear.", "This ground is dug already.", "Clear this first.") and nothing
is spent. No pits, mounds, heights or layers. His own land, the village, the marsh, the quarry and the
dungeons have no zone, and the shovel does nothing there.

**Building in the zones (N7, built 2026-12-22; `docs/progress/N7-plan.md`, "As built"; every number and
name a working choice, the user's to change).** B opens build mode on the South Field, the North Fields and
the Old Wood as on his own land; a thing is set down only on a cell of the zone (elsewhere on those maps the
ghost is red: "This ground is kept clear."), and anywhere else B says "You can only build on your own land or
out in the wilds." Everything the farm's build bar had (paths, floors, flower beds, fences, gates, hedges,
benches, lamp posts, saplings) can be set down there; **buildings, their kits, the animals and their pastures
stay on his own land** ("A building wants your own land."). Five new things are made at the workbench's
"Place" tab and can be set down on his own land too:

| Thing | Made from | Makes | Known | What it does |
|---|---|---|---|---|
| Watch Fire | 4 Stone, 3 Wood, 2 Fibre | 1 | from the first day | burns at every hour with a steady, breathing light and nothing rising; a right click boils Ditch Water into Sweet Water; it cooks no dish |
| Clay Wall | 2 Clay, 1 Stone | 2 | once Clay is found | fills its cell at once; joins walls and doors, never fences |
| Plank Door | 3 Wood, 1 Scrap | 1 | once Clay is found | stands in a run of wall and never blocks anyone |
| Plate Wall | 2 Scrap, 1 Wood | 2 | once Scrap is found | as the Clay Wall, in another look |
| Field Chest | 6 Wood, 2 Scrap | 1 | once Scrap is found | keeps 12 stacks where it stands, through leaving the map and a save; taken up or moved only when empty |

No roofs, nothing stacked, no bed: he can't sleep in a camp, and 02:00 still takes him home. Dug earth is
built on, and the shovel does not dig under what is set down. Nothing is set down where scrub, rubble or
timber stands, where a thing lies or someone stands, or on the map's own things; what comes back never comes
back onto what he built. **Nothing locks him in:** walled into one cell he opens build mode where he stands
and takes a wall up (or moves it with the hand when his pack is full), no way onto a map is a zone cell, and
a save that stood him inside something built steps him out as it loads. Monsters that walk are stopped by
walls and may be walled in or out; what flies, an arrow and a sword's blow pass over a wall as over a fence;
a door lets walking monsters through; no monster breaks or raids. **A zone map holds 500 things** ("This
ground holds all it can. Take something up first."); his own land has no limit. With 500 things set down the
Old Wood draws and loads about as the empty map does by day (128 draw calls against 101); by night it loads
in 140 ms, a little over the polish plan's line. The save is still version 7. Not played by hand.

**One wide map (N8, built 2026-12-22 on the user's "finish all milestones"; `docs/progress/N8-plan.md`, "As
built"; every name, number and place a working choice, the user's to change).** **The Ploughlands**, a stretch
of the wastes four screens big (80 by 45 cells), where the great ploughing engines stopped. A new road leaves
Hearthvale's south road by the pond and runs east to the village's edge, with a sign where it turns off; the
Ploughlands lie at its end, and it is the only way in. The old road comes in by the west gate, bends round the
middle of the map and ends before **the Great Plough**, a dead engine eight cells long. Tracks lead to a far
steading with two fallen huts, a roofless waystation, a rise with a dead watch engine on it, a breaking yard
of dead ironwork, a dry water tower and a pond; a long ditch lies along the north, and five dead watch engines
stand in a line down the east edge. Its eight lamp posts are dead. **Half the map is zone** (1,847 cells,
nearly twice the three old maps together; the plan's "almost all zone" is not met, since the road, the yards,
the water and the rise take the rest), and digging, clearing and building work there as on the old maps; **it
holds 1,000 things** where an old map holds 500. **Twenty-two things to search:** five trunks, four husks,
six scrap heaps, two fallen huts and **five great hulks**, a new kind searched once and never again, each
giving four finds of scrap, wire, glass, coal and ore. The ditch and the pond fill the can and the flask with
Ditch Water; there is no well. By day six Tampers, three Lampmoths and two Breakers stand at places of their
own, none by the way in; by night four night moths and two night breakers more. Nobody lives there, nothing
grows to gather. Since N10 the main quest sends him there, to the gleaners in the waystation (§11). It loads in about a fifth of a second and a thing set
down costs about 6.5 ms, both twice an old map's. The save is still version 7. Not played by hand.

**Scavenged weapons (N9, built 2026-12-23; `docs/progress/N9-plan.md`, "As built"; every name and
number a working choice, not the user's approval, and theirs to change).** Two melee and one ranged,
found and made from scrap at the workbench. No firearm, and nothing powered.

| | What it is | Beside the old |
|---|---|---|
| **Plough Blade** | a short, broad blade ground from a dead plough's share | hits 4 (the Iron Sword 3) and pushes hardest; 18 px long (a sword 20); a slash takes 0.38 s (0.30); every attack costs twice the energy |
| **Harrow Pike** | a harrow's tine bound to a pole with Engine Wire | hits 3; 28 px long, so it strikes two cells off to the left and right (up two and down one, as a sword); a slash takes 0.36 s; half as much energy again |
| **Spring Bow** | an engine's leaf spring strung with wire | hits 3 (the Bow 2), its arrow flies at 220 (180); the arrow leaves 0.25 s in (0.15) and the shot takes 0.60 s (0.45); shoots only **Shard Arrows**, headed with Lamp Glass, and the Bow only Arrows |

- **Made** on the workbench's "Make" tab, four lines after the Shovel: the Plough Blade (6 Scrap, 2 Iron
  Bars, 1 Wood; known once Scrap is found), the Harrow Pike (4 Scrap, 3 Engine Wire, 4 Wood, 1 Iron
  Bar; once Engine Wire is found), the Spring Bow (5 Scrap, 4 Engine Wire, 2 Wood; once Engine Wire is
  found) and Shard Arrows, six at a time (1 Lamp Glass, 1 Wood; once Lamp Glass is found).
- **Found:** one of each lies in the Ploughlands, taken once: the Plough Blade by the Great Plough, the
  Harrow Pike in the breaking yard, the Spring Bow and twelve Shard Arrows on the Lookout. He carries
  one of a weapon. Nothing is sold or bought. Since N10 Nell and Maud tell a friend where two of them lie.
- **In hand:** each blade has a slot of its own on the item bar; the sword's slot stays his best sword.
  With a blade in hand the left click, Space and the item's key swing it, with all four attacks and
  the charge; with anything else in hand Space swings the sword. A weapon's length is its reach in
  every attack, and its effort multiplies each attack's energy. Out of shard arrows, the left click
  swings his blade, as it does for the Bow.
- No old weapon's, attack's, monster's or energy cost's number changed, and the save is still version 7.

**Settlements and the story (N10, built 2026-12-23).** See §11.

**Sound, help and balance (N11, built 2026-12-24; `docs/progress/N11-plan.md`, "As built"; every tune, word
and number a working choice, not the user's approval, and theirs to change).** Seven tunes made in code play
on the title, in Hearthvale, on the steading by day and by night, in the countryside, in the Ploughlands and
out of doors after dark; the music pack still plays in the marsh, the quarry, the dungeons, both boss fights
and the ending. How to play has ten pages, in a new player's order, and there are nineteen tips, one of them
for a player who walks away from the steading with nothing taken. Ten days were played by a script
(`docs/progress/wasteland-balance-report.md`), and three numbers changed on what it showed: thirst, Scrap at
Tilda's, and what a fall in a fight costs. Thirst is still gentle, and wire, Lamp Glass and clay pile up for
a player who makes no weapons and builds little. Nobody has heard the tunes or played these numbers by hand.

**Saves.** The new game starts new and keeps its saves in a place of its own from N4 (save version 7); the
cosy game's save is never written by it, and still plays from the branch `cosy-version`.
