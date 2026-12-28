# The big game's rules (this was CLAUDE.md until 2026-12-28)

**The big game is no longer the main one.** On 2026-12-28 the user made the small version in `prototype/`
the main game ("Yes, make it main"); its rules are in `CLAUDE.md`. The big game, the Godot project at the
top of the repository, is kept as it stands: nothing in it was deleted, and nothing more is planned for it.
**Work on it only when the user asks for it by name, and then everything below holds.** Below, word for
word, is `CLAUDE.md` as it was that day; "the game" in it means the big game.

---

# CLAUDE.md — Tabbyhollow

You are building **Tabbyhollow** (called Hearthvale until 2026-12-04; the village in it keeps that
name), a **top-down 2D post-apocalyptic survival RPG with sandbox digging and building**, in
**Godot 4.x (latest stable) using typed GDScript**. **It pivoted on 2026-12-16** (the wasteland pivot,
the user's word): until then it was a cosy story RPG with farming, which is what the game still is on
the screen until each phase of the pivot changes it. Before that it began as a top-down
action-adventure and pivoted on 2026-11-12 to the cosy game. Read these before writing any code:

1. `docs/GDD.md` — what the game is (design source of truth; parts marked *(N1)*–*(N11)* are not built yet)
2. `docs/TECH_DESIGN.md` — how it is built (architecture source of truth)
3. `docs/ROADMAP.md` — what to build next (the wasteland pivot N0–N11; before it the slice H0–H9,
   phase 2 H10–H15 and the first pivot P1–P4, all finished)
4. `docs/progress/wasteland-pivot-plan.md` — the wasteland pivot's audit, the user's four choices and
   twenty decisions, the phases and the risks
5. `docs/progress/pivot-plan.md` — the first pivot's audit and its nine decisions (history)
6. `docs/data/` — example data files showing the schemas content must follow

## Current goal
**The wasteland pivot (the user's request, 2026-12-16: "change of plans the game is not a cozy game its
a survival post apolytipc game similiar to fallout but with terraria and minecraft sandbox elements";
`docs/progress/wasteland-pivot-plan.md`, approved the same day: "Approve as recommended").** Eleven
phases after a housekeeping step, each with a short plan of its own first, and each ending with tests
green, a commit, pictures and a stop for the user's review; **a phase begins only on the user's word.**
- **N0, housekeeping: done (2026-12-16).** The cosy game is kept on the branch `cosy-version` (commit
  2f2f0c1); this file, the GDD, the roadmap and `docs/DECISIONS.md` are rewritten. No change to the game.
- **N1** the look tried in stills (nothing in the game changes; the user picks by eye). **N2** the
  ground, the water, the colours and the light. **N3** ruins: houses, insides, props, the title, the
  areas' names and the signs. **N4** thirst, searching ruins and lean shops (save version 7, in a save
  place of the new game's own). **N5** the eight people re-dressed, the seven monsters redrawn, harder
  nights. **N6** zones, part one: gather and dig on the three countryside maps. **N7** zones, part two:
  build there (the riskiest phase). **N8** one large new map, only on the user's word after N7. **N9**
  scavenged weapons. **N10** settlements and the new story, proposed in full first. **N11** new tunes,
  the help and tips reworded, ten days played by script, the numbers settled.
- **"Finish all milestones" (the user's word, 2026-12-16), and they declined to be asked more:** the
  phases are built one after another without waiting for a review, N8 included. At every choice a
  phase takes the plan's or its own recommendation and records it as **a working choice, not the
  user's approval, and theirs to change**; the pictures are shown to the user as they come. Push
  only when asked.
- **N1 is built (2026-12-16, commit 0762efb):** three looks in stills on the real village and field
  (`docs/progress/wasteland/N1/`, `docs/progress/N1-plan.md`); nothing in the game changed. **Look B,
  "dust", is the working choice** (every picture remapped as one to a dustier palette, a pale warm
  haze at noon, an eased dusk), not picked by the user's eye. 40 generations spent; 1,319 of 2,000
  left.
- **N2 is built (2026-12-16, commits df4cc2b and baa20ee; `docs/progress/N2-plan.md`):** the dust
  look is in the game on every screen: dry tan earth at every height, the roads packed grey-brown
  earth, the water low and grey-green, the flowers dead scrub, the grass's ten ground details cracks,
  dry tufts, straw, dust, pebbles, a bolt and one green sprout. Crops, the vegetable patch, grown
  saplings, hedges and flower beds stay green; the HUD is untouched. No collision, map, rule, timing
  or save changed. Seen in capture shots (`docs/progress/wasteland/N2/`), not played by hand. **Still
  a working choice, and two of the user's earlier words are set aside by it, each theirs to turn
  back:** "Daylight only" (by day the light is a pale warm haze: the `"07:30"` and `"17:00"` lines
  of `data/rules/time.json`'s `"light"`, back to white to turn it off) and "the colours already there
  never change" (the whole palette and every picture remapped as one; the way back is in the plan's
  "As built"). Houses, props, people, monsters and the title are still the cosy pictures in dusty
  colours until N3 and N5. 50 generations of the pivot's 500 spent; 1,309 of 2,000 left.
- **"finish the game" (the user's word, 2026-12-22):** the same word again; the phases go on one after
  another, each in a session of its own, with working choices and no questions.
- **N3 is built (2026-12-22, commits 04c9327 and 48e384d; `docs/progress/N3-plan.md`):** ruins on
  every screen, by picture only. 117 atlas cells repainted in place: worn roofs with a rusted plate
  and a nailed board, cracked stone, half-boarded windows (the glass where `WindowGlow` lights it; a
  test holds it), banded doors, dirty plaster; the rooms' floor, rug, mat and furniture, each in the
  cell of what it replaced; the crate, the cask, the bale, the well, the silo, the lamp post (still
  lit), the market stall under a tarpaulin. **The five standing stones are dead watch engines:**
  `Scenery` takes each `prop_stone` tile off the Decor layer and stands
  `world/tiles/watch_engine.png` (48x48, its foot at (24, 45)) on that cell (`Scenery.engines`); the
  cell is solid as it always was, and `Scenery.by_cell` stays empty. The Decor layer's red mushrooms
  are bits of rusted iron. The homestead's overgrowth (`breakables.png`, `rocks.png` frames 8 to 10)
  is dead scrub, thorn, old timber and pale rubble. **The title** is a new picture (a great dead
  engine half sunk, the keep, one small tree in blossom: `TitlePicture.CHERRY_FEET` is one foot) and
  its line is "The engines stopped. One hearth still burns."; the music's credit stays. Two road
  signs reworded (`sign_welcome`, `sign_north_fields`). **The palette is 261 colours** (`# ruins:`,
  one colour, before `# hud:`), and **`art/sheets.json` lists 34 PNGs** (the 33, then
  `watch_engine.png`). No collision, reachability, timing, rule, number, map or save changed; 1,729
  tests pass. Seen in capture shots (`docs/progress/wasteland/N3/`), not played by hand. Not done:
  the homestead is still "Your farm" (N10); dead lamps (N5); great hulks, scrap heaps and roof
  patches one by one (N6, N8). People, monsters and item icons are still the cosy game's. 140 of
  the pivot's 500 generations spent; 1,219 of 2,000 left (refilled 2026-12-28). **A PixelLab job
  that says it failed is looked for in the gallery before it is sent again** (one was charged
  twice). **N4 to N11 are not built.**
- **The user's four choices (2026-12-16):** C1 the view stays top-down; C2 what is built is reworked
  into the wasteland (the systems stay; the world, the story, the people and the art change step by
  step); C3 a hand-made world with wide zones to dig, gather and build in, not a generated world; C4
  the hero stays the grey tabby cat.
- **The twenty decisions, all as recommended** (the plan's section 11; `docs/DECISIONS.md`): the
  setting is **"the engines stopped"** (the valley's people built great engines that dug, ploughed and
  kept watch; one year they stopped; some still walk; what is scavenged is scrap, wire, glass and
  parts); the tone is **weary but hopeful**; no firearms; the colours are chosen from N1's stills;
  **Tabbyhollow and Hearthvale keep their names** (the village is the last holdout); survival is
  thirst, food that is needed, scarce supplies, searching ruins and harsher nights (no wear on gear, no
  heat and cold); a fall in a fight costs what it does now until N11; one kind of money, renamed, with
  lean shops; farming, animals and friendship stay; a new story in the same shape, with play going on
  after the ending; **the new game starts new, on saves of its own, and never writes the cosy save**;
  the still world and the mouse rules stand; digging is flat (a shovel takes the top off a cell: no
  pits, mounds or layers); zones on today's three countryside maps first; dug earth and what he clears
  never come back, scrap heaps and timber after some days; the order is N1 to N11 as written; the
  loose ends (the sword plan's steps 3 and 4, the approvals not recorded) are parked.
- **Not in the pivot unless the user asks** (the plan's section 10): a generated world, a side-on view,
  digging down through layers or changing the ground's height, multiplayer, firearms, vehicles,
  companions, monsters that break what he builds or raid his camp, roofed buildings off his own land,
  weather, seasons, heat and cold, wear on gear, a carrying limit, new kinds of monster behaviour, new
  dungeons, sides to choose, perks or a skill tree, voices, new clothes for the hero, more than one new
  map, swimming and climbing.
- **The rules below describe the game as it stands** (the cosy game, cell for cell) and each holds
  until its phase is built and this file says so: "you can only build on your own land" until N7, "do
  not add areas" until N8, every price and number until the user settles it in N4 or N11. Every "nothing
  further is planned" below is the cosy game's history: what is planned now is this list, and nothing
  outside the current phase is built.
- **Do not build anything outside the current phase, and ask the user before adding anything the plan
  doesn't list.** Scope creep is the main risk on this project, and this pivot is its largest piece of
  work: eleven phases, three of them large (N6, N7, N10).

**The first pivot (2026-11-12, the cosy game; finished, and now history)** in `docs/ROADMAP.md` (P1–P4), in order: **P1** the visual overhaul (six steps, 1a–1f), **P2**
energy, food and time, **P3** farming, **P4** RPG and story. Do not build anything outside the current step, and
ask the user before adding anything the roadmap doesn't list. Scope creep is the main risk on this project.
**P1, P2 and P3 are built** (P3 finished on 2026-11-13). **P4's four steps are built** (2026-11-14; the user approved its
proposal as written, `docs/progress/P4-plan.md`: ten decisions, four steps, each with its own list): 4a the
story over days, 4b skills, 4c friendship and gifts, 4d side quests, recipes and the ending. **P4's "done when" was met
on 2026-11-16: the user played a whole game from the title to the ending. The roadmap is finished.** Nothing
further is planned: ask before building anything more.
**Since P4 (the user's requests, 2026-11-15):** a bug hunt (five fixes), the mouse pointing in menus and the
item bar (`docs/progress/mouse-and-bar-plan.md`). **P4's "done when" was met on 2026-11-16** (the user played
the game to its ending), and a **fix round** followed the same day (`docs/progress/fix-round-plan.md`): safe
saving with a backup, saving on quit, a title that says when a save can't be read, rewards laid at his feet
when the pack is full, and a villager's own thanks for a gift to a full friendship. None of it is a roadmap
step.
**Willowmere (the user's request, 2026-11-17; `docs/progress/willowmere-plan.md`, approved as written):** one
new area, a marsh east of the village, and one new enemy, the Bogwisp, in three steps. **All three steps are
built (2026-11-17):** W1 the marsh by day, W2 the Bogwisp and the night, W3 Old Henrik, his favour and the
lanterns. The user played it by day and by night on 2026-11-17 ("feels right" both times); handing over the
embers and the lit lanterns have been played only by a script. Nothing further is planned: ask before building more. Build nothing beyond the plan's list.
**Mining and crafting (the user's request, 2026-11-17; `docs/progress/mining-crafting-plan.md`, approved as
written):** three phases, with a stop after each for the user to review. **Phase 1, mining, is built
(2026-11-17):** the Old Quarry (an entrance hall and nine floors), the Pickaxe, rocks and ore rolled anew
each day, the lift, the Mining skill. The user tried the hall and floor 1 the same day ("feels right"); no
person has been below floor 1. **Phase 2, crafting, is built (2026-11-17):** the workbench and its
thirteen recipes, the furnace, the storage chest, the lamp and the rug, wood, copper and iron tools, the
sprinkler, the Miner's Lantern. The user tried the workbench the same day ("feels right": six things
made, the furnace lit); the chest in use, a night of the furnace, and the better tools and the
sprinkler on the plot have been played only by the tests (`tools/playtest.gd -- craft`).
**Phase 3, balance, is built (2026-11-17):** Tilda buys ore, bars and crystals; Wenna and Shepherd
Edda each ask a favour at three marks; and a script played eight days by pressing real keys
(`tools/play_days.gd`), with a report of what each day cost and paid
(`docs/progress/mining-balance-report.md`). **The numbers were settled the same day** (the user:
"All three"): a third off what Tilda pays for ore, bars and crystals; a rock of ore is 1 point of
Mining and a plain rock none; two coal rocks a floor on floors 4 to 6. The eight days have not been
played again with them. The plan is finished.
**The Homestead (the user's request, 2026-11-17; `docs/progress/homestead-request.md`; the plan,
`docs/progress/homestead-plan.md`, approved as written on 2026-11-17):** a farm of the hero's own west
of the village, in five phases with a stop after each for the user to review: 1 the homestead and the
home's move, 2 placing things, 3 buildings, 4 animals, 5 balance. **Phase 1 is built (2026-11-19) and
the user approved it the same day** (shown the summary and the pictures: "Approve Phase 1"): the lane's
west end, the farm's map, the farmhouse as the hero's home, the old cottage locked, the field 12 by 6,
a pond, save version 6, the story's words, the overgrowth (145 things cleared for good, fibre) and the
farm's two tunes. Nobody has played it by hand: only the tests, and two days by `tools/play_days.gd`
at four times speed. **Phase 2 is built (2026-11-19) and the user approved it the same day** ("Approve
Phase 2", shown the summary and the pictures): build mode (B, on the homestead only), fifteen
placeables on a build bar of their own, the hand, the workbench's "Make" and "Place" tabs, and Tilda's
seven wares for the land. Nobody has played it by hand. **Phase 3 is built (2026-11-19) and the user
approved it the same day** ("Approve, fix looks first", shown the summary and the pictures): the
workbench's "Build" tab, kits and sites, the Well, the Silo and hay from the meadow, the Coop, the Barn
and the Shed with their rooms, the shed's chests and furnace, the two upgrades, and moving and pulling
down. The user asked for three looks to change before phase 4 (the Coop's roof, the Big Barn's roof,
the shed's bookshelves), and kept a silo with hay as one that can't be pulled down. Nobody has played
it by hand. **Phase 4 is built (2026-11-19) and the user approved it the same day** ("Approve, fix
looks first", shown the summary and the pictures): animals as data, the herd's mornings, fenced
pastures, Farmer Oda's stall, hens, sheep and cows in the world, and eggs, milk, wool, cloth, the
blanket and three dishes. The user kept a pasture as built (anything standing closes it, the meadow's
tall grass is grass) and asked for smaller badges over the animals, which were made the same day.
Nobody has played it by hand. **Phase 5 is built (2026-11-19) and waits for the user's review:** Tilda's
and Oda's favours, ten days played by `tools/play_days.gd` (`docs/progress/homestead-balance-report.md`),
and the numbers the user settled on the report ("Lower to 150", "Keep the copper bar", "Stack to 50"):
the Coop costs 150 coins, wood stacks to 50, the Well is as it was. The ten days were not played again
with them. Nobody has played phase 5 by hand. **The user played the farm by hand on 2026-12-14**
(the `homestead` playtest: arriving by the lane with the three pickaxes, no coins or materials for
the buildings and no animals): "it feels right". The plan's
thirty numbered decisions are the approved ones: they are at the head of the plan ("What the user has
decided", which stands in for the `docs/HOMESTEAD-NOTES.md` the request names) and in
`docs/DECISIONS.md`. Each phase is built by a subagent with a fresh context; **CLAUDE.md is the
coordinator's to edit, not a phase's** (a phase says in its report what should change here). The rules
below describe the game as it stands, with all five phases built. Build nothing beyond the
plan's list, and nothing of a later phase early. Nothing beyond it is planned: ask before building more.
**The farm look (the user's request, 2026-11-25; `docs/progress/farm-look-plan.md`):** the game's art
switched to one CC0 pixel-art pack, **Ninja Adventure** by Pixel-Boy and AAA (F1), in five phases
with a stop after each: A terrain and trees, B buildings, interiors and props, C crops, items and
the UI, D villagers, animals and monsters, E the hero. **All five are built and approved
(2026-11-25 and 2026-11-26)**, each shown to the user in a summary and before-and-after pictures.
The user's decisions, at the head of the plan: F6 the ground details painted again from the pack,
F7 the pack's own edges where the code drew them, F8 "Dark wood, light text" (the boxes keep their
dark inside and light writing in the pack's frame), F9 what is drawn in code stays drawn, F3
"Short, the pack's" (villagers and hero), F5 "Eight faces" (a pack figure for each villager), F4
"Replace both" (the pack's slime and bat), F11 "Blue, brown hood" (the hero is the pack's animated
character, recoloured). What each phase built, its gaps and what fits badly are the plan's
sections 11 to 15. Seen in capture shots, not played by hand. **Replaced by PixelLab's art
(below): the pack is out of the working tree, in git history.**
**Icons, an axe and the item bar (the user's request, 2026-11-26; `docs/progress/icons-axe-bar-plan.md`,
approved as recommended):** six steps, each stopped for review: I1 icons in the lists, I2 the Tab
menu's "Pack", A1 the axe's pictures, A2 the axe in play (the sword stops cutting wood: D5 changed),
B1 each item keeps its bar slot, B2 the screen to arrange the bar. **I1 and I2 are built and
approved (2026-11-26, "Approve, go on" each); A1 is built and approved (2026-11-27, "okay
continue"); A2 and B1 are built and approved (2026-11-27, "Approve, go on" each); B2 is built
and approved (2026-11-27, "Approve and push"): the plan is finished. The user played it by hand
the same day: "it feels right".** Nothing further is planned: ask before building more. The axe's pictures are PixelLab's since the
PixelLab art plan (phases C and F): three icons at the end of `items.png` (after the hen, sheep and
cow, so a test wanting the last icons gets the axes) and 18 frames at the end of `held_tools.png`
(`HeldTools.ADDED`: plain, copper, iron). Build nothing beyond the plan's list.
**All the art from PixelLab (the user's request, 2026-11-28: "Lets ditch the pack and use pixellab to
generate all the art"; `docs/progress/pixellab-art-plan.md`, approved as recommended, P1 to P14):**
seven phases, each stopped for review: A the hero and the villagers, B monsters, animals and
critters, C items, crops and the small things of the world, D the ground, the water, the edges and
the trees (opened with one pro tileset shown first: the user's "Yes, quiet grass"), E buildings,
interiors and the walls' relief, F the tools in his hands, G the title, the UI and the pack taken
out. **All seven are built and approved (2026-11-28)**, A to C in sessions of their own, D to G in
one; the work is merged into `main` (pull request 1). Generations: 330 of the month's 2,000 (Pixel
Apprentice, until 2026-12-28). What each phase built, its gaps and what fits badly are the plan's
"Phase A as built" to "Phase G as built". Seen in capture shots and films and in two days played
by `tools/play_days.gd`. **The user played it by hand on 2026-11-28 and asked for a bigger hero
without his pack** (merged as pull request 3); **played again on 2026-11-29: "he feels right".**
Nothing further is planned: ask before building more.
**The hero becomes a tabby cat (the user's request, 2026-11-29: "we are making a change this will be the
main characther", with their own picture, `art/incoming/hero-cat-reference.png`;
`docs/progress/cat-hero-plan.md`):** the user chose (K1 to K5) both ways tried and picked by eye, 22 px
with the ears, no sword or bedroll on his back, the villagers staying people, and the cat PixelLab drew
from their picture (C4, shown as stills in the village first). **C2 is built and approved (2026-11-29, "Approve",
shown the summary and the pictures):** his 75 frames, fitted onto the brightened palette. Merged into
`main` (pull request 5); **the user played him by hand on 2026-11-29: "he feels right".** Build nothing beyond the plan's list.
**A vibrant look, and the woods round the maps taken away (the user's request, 2026-11-29;
`docs/progress/vibrant-plan.md`):** two steps, each stopped for review. **V1 is built and approved:**
the master palette brightened as one (the user's "B vibrant": OKLab chroma x1.5, lightness gamma
1.3, olive 8 degrees greener) and every PNG but `ui_parts.png` remapped through it, the colours in
code that match the art with it, and noon plain white light ("Daylight only"). **V2 is built and
approved (2026-11-29, "Approve V2"):** the woods round the edges of Hearthvale, the North Fields, the South
Field, Willowmere and the homestead are gone ("Nothing" at the edge: the map's edge and the camera
keep him in); the Old Wood kept its trees ("Keep it") until no map had trees (2026-12-06, below). Seen in capture shots and two days played by
`tools/play_days.gd`, not by hand. Nothing further is planned: ask before building more.
**Three attacks, a shield and the bow drawn (the user's request, 2026-11-29: "add more attack
animations and add 3 different attacks also also a block with a shield and a real animation for using
the bow"; `docs/progress/attacks-shield-bow-plan.md`, all six questions as recommended):** four steps,
each stopped for review: A the attacks in play, B their poses, C the shield (found in the training
yard, held on F, a block from the front), D the bow drawn and loosed (the arrow at the loose). **A is
built and approved (2026-11-29, "Approve, start B"), seen in films, not played by hand. B is built
and approved (2026-11-29, "Approve, start C"). C is built and approved (2026-11-29, "Approve, start
D"): the Wooden Shield by the sword in the training yard, held on F. D is built (2026-11-29): the bow
drawn and loosed. The user approved the plan on 2026-11-30 ("Approve the plan"); it is finished,
seen in films and not played by hand.** Nothing further is planned: ask before building more.
**A charging monster for the Old Quarry (the user's request, 2026-12-01: "add a new mob";
`docs/progress/quarry-charger-plan.md`, Q1 to Q11 as recommended):** the Cragboar, a boar of quarry
stone that lines up with the hero, winds up and rushes in a straight line, in three steps, each
stopped for review: 1 how it behaves (with a stand-in picture), 2 its art from PixelLab, 3 one on each
of floors 4 to 6 in the slime's place. **All three are built and approved (2026-12-01 and
2026-12-02); the user played floors 4 to 6 by hand: "feels right, approve step 3".** Merged into
`main` (pull request 8). The plan is finished. Build nothing beyond its list (its "Not in this":
no second monster, no quarry boss, no change to the other monsters).
**Polish of the graphics and performance (the user's request, 2026-11-30: "now polish the graphics
and performance of the game"; `docs/progress/polish-plan.md`, D1 to D11 as recommended):** measured
with `tools/perf.gd`, five steps, each stopped for review: A loads and hitches and B draw calls (no
pixel changed), C smooth motion on fast screens, D the look with the art we have, E new art from
PixelLab (fences, the coop and barn rooms, back walls, chimneys, the canopy). **A, B, D and E are
built and approved (2026-12-01); C is built (2026-12-01) and its approval is not recorded.** None
was played by hand; C wants the user's eyes on a 120 Hz screen. Merged into `main` (pull request 8).
**The energy bar is 300 (the user's word, 2026-12-03: "double the energy"; it was 150 from
2026-12-01, "Maximum 150", approved):** built; its approval is not recorded. Its rules are in
"Energy (P2c)" below. Not played by hand.
**Dropping things, and twice as much in a stack (the user's request, 2026-12-03: "make the player be
able to drop items and also double the amount of items the player can hold";
`docs/progress/drop-and-double-plan.md`, the recommended answers taken):** built and approved
(2026-12-03, "Approve"). Every `max_stack` doubled but the coin's (999), the small key's (9) and the
can's water (10); the Pack list drops a whole stack at his feet. Not played by hand.
**The mine's ladder in sight (the user's request, 2026-12-03: "make the stairs appear with no effort";
`docs/progress/ladder-in-sight-plan.md`):** built and approved (2026-12-03, "Approve"); see the
Old Quarry's rules below. Not played by hand.
**A clearer screen, help for a new player, and a quest on the screen (the user's request, 2026-12-04;
`docs/progress/ui-help-quests-plan.md`, approved as recommended):** four steps, each stopped for
review, **all built and approved (2026-12-04 to 2026-12-12; the plan is finished)**: 1 easier to read
(words on dark bands, a two-line controls hint, the name in hand beside the item bar, what the
workbench is short of in red); 2 quest tracking (a box under the corner box with one quest, chosen
by a second click in the quest log, "Quest tracker: On/Off" in Settings, the save's `"tracked"`); 3
How to play (the pause menu's eighth line, after Quests: seven topics, one file each in `data/help/`,
keys filled from the input map by `HelpText`); 4 tips the first time (`TipBox`, ten tips in
`data/tips/tips.json`, `Tips.next()`, `GameState.tips_seen`, a save without it has seen them all,
"Tips: On/Off"). Still save version 6. The user played steps 1 and 2 by hand ("it feels right");
steps 3 and 4 were seen in capture shots, not played by hand.
**No trees on the maps (the user's word, 2026-12-06: "remove all trees"; `docs/progress/no-trees-plan.md`;
their answers: every tree, the Old Wood's too, keep the saplings, let the hidden meadow open, water
and reeds under the willows):** built (2026-12-06, commit 605d9f7) and approved the same day ("Approve").
804 tree cells gone from six maps; pictures in `docs/progress/no-trees/`. The village's fallen
blossom stays (blossom tea needs it), and the title keeps its trees. Not played by hand.
**The quarry's floors 7 to 9 no longer dark (the user's word, 2026-12-06: "take out the darkness
in the mines with the blue things"):** built (2026-12-06, commit 9e25156) and approved the same day
after the user played it ("Approve"): the three scenes no longer set `dark`, so they are lit as floors 1 to 6; the Bogwisps stay,
and a Bogwisp still has a body only in the Lantern's light. **The crypt is the only dark area.**
Floor 7 is still called "The Dark Drift". Pictures in `docs/progress/quarry-no-dark/`.
**Glow and grading over the screen (the user's request, 2026-12-13: "add shaders", then "Glow and
grading" and "Keep it still"; `docs/progress/shaders-plan.md`, Q1 to Q9 as recommended):** one shader
over the world in every area, in three steps, each stopped for review: 1 the frame and a soft
vignette, 2 the grade by the hour, 3 the glow round the lights. **All three are built and approved
(2026-12-13: "Approve, start step 2", "Approve, start step 3", "Keep it, approve") and merged into
`main` (pull request 16).** The glow costs about 1.6 ms in the crypt, over the plan's 1 ms; the user
kept it there. **The user played it by hand on 2026-12-13: "it feels right".** Not in it: richer
water and lava, outlines and hit effects, a retro screen. Nothing further is planned: ask before
building more.
**The game is called Tabbyhollow (the user's choice, 2026-12-04; `docs/progress/tabbyhollow-rename-plan.md`):**
built and approved (2026-12-04, "Approve"). The title, the window and the docs say Tabbyhollow;
**the village keeps the name Hearthvale** (the user's word), with every villager's, sign's and quest's
words. **`user://` is pinned to `%APPDATA%/Godot/app_userdata/Hearthvale`** by `project.godot`'s
`use_custom_user_dir` and `custom_user_dir_name`: never change them, or the player's saves would seem
to vanish (`tests/ui/game_name_test.gd`). File names (`hearthvale.gpl`, `hearth_*.tres`) stay.
**The hero's backpack, and clothes that hold still (the user's request, 2026-12-04;
`docs/progress/hero-backpack-plan.md`, Way C, all four answers as recommended):** built and approved
(2026-12-04, "approve the backpack and the scarf"). Only `player_sheet.png` changed (119 of 123 frames); his feet, frame,
`HOLD_OFFSET`, timings and hits are as they were. **The scarf taken off the same day** (the user:
"take the scarf off"): its reds turned to his neck's fur by script, no pixel moved (the plan's "The
scarf taken off"), approved with the backpack. Seen in capture shots and films, not played by hand.
**The music from xDeviruchi's pack (the user's request, 2026-12-01; `docs/progress/music-pack-plan.md`,
M1 to M8 as recommended):** built (2026-12-01), the pack's OGGs out of git (see "Sound effects and
fonts" below). **Not heard by anyone yet:** the tracks were chosen by name, and the loops' seams and
the levels want the user's ears. Its approval is not recorded.
**The sword: its look, its reach, a smoother swing (the user's request, 2026-12-01;
`docs/progress/sword-plan.md`, D1 to D11 as recommended):** four steps, each stopped for review: 1 its
picture (PixelLab's Wooden and Iron Swords at 32 angles), 2 the reach is the drawn blade, 3 an eased
sweep and a smear, 4 the body's in-betweens only on the user's word after step 3. **Step 1 is built
and approved (2026-12-01, "Approve, start step 2"); step 2 is built (2026-12-01) and its approval is
not recorded.** Steps 3 and 4 are not built. Seen in films, not played by hand.
**A lava cavern below the quarry (the user's request, 2026-12-01; `docs/progress/lava-cavern-plan.md`,
L1 to L15 as recommended):** three steps, each stopped for review: 1 the cavern, 2 Ember Ore, the
Ember Bar and the Ember tools (Tilda buying both), 3 a deep day played by `tools/play_days.gd`.
**Step 1, the Ember Hollow (floor 10), is built (2026-12-01) and its approval is not recorded.**
**Step 2, Ember Ore and what it makes, is built and approved (2026-12-02, "Approve step 2").**
**Step 3, one deep day played by `tools/play_days.gd` (its `ember` mode), is built and approved
(2026-12-02, "Approve, keep all"):** `docs/progress/ember-hollow-report.md`, its three findings
kept as they are (floor 10's full-heart touches, the knock back up the ladder, the lift's cheap
visit). The plan is finished. Seen in capture shots, tests and the script's runs, not played by
hand.
Build nothing beyond these plans' lists, and nothing of a later step early. Ask before building
more.

It is Tabbyhollow's own game: take the genre's mechanics, never another game's art, interface or characters.
**In the wasteland pivot each phase's plan lists every new name, creature, thing and screen and asks of
each: would someone who knows the games the user named think this was taken from one of them? If yes,
it changes before it is built.** In particular none of these, in any form: an atomic war or its fallout
as the cause; numbered shelters; a wrist computer or its screens; bottle tops or the like as money;
walking suits of armour; those games' creatures, groups, ores, bosses or places; a world made of cubes;
a crafting grid; a slowed-time aiming screen.

History: the project began as "Low Tide", a water-level game (milestones M0–M4 in `docs/progress/LOG.md`). It
pivoted to Hearthvale on 2026-11-07; the last water version is on the `water-version` branch. Water-era entries
in `docs/DECISIONS.md` are superseded.

## How to work
- Work one step at a time, in order. Each has acceptance criteria — meet them, then stop and summarize.
- **During the pivot (the user's rule, 2026-11-12):** at the end of each step all tests pass, new logic has
  tests, the work is **committed**, and you **stop** with a short summary and screenshots of what changed, so
  the user can review before the next step. Push only when asked.
- Before a step, write a short plan in `docs/progress/P<n>-plan.md` (`H<n>-plan.md` for the old milestones). After it, append results and known issues to `docs/progress/LOG.md`.
- A change to the save format needs a new version number and a migration from old saves, with a test.
- If a design question isn't answered in the docs, pick the simplest option that keeps systems data-driven, note it in `docs/DECISIONS.md`, and continue.
- **Art is PNG (the user's switch, 2026-11-19; `docs/progress/png-art-plan.md`):** every picture the
  game shows is a PNG where the game loads it (`gameplay/art/`, `gameplay/player/`, `world/tiles/`,
  `ui/title/`), edited by hand (Aseprite, files in `art/aseprite/`) or replaced with art the user
  brings, AI-made art included; each is listed in `docs/ASSETS.md` with where it came from. **New art
  fits as the old does:** the size, frames, order, rows and pivot in `art/sheets.json` (tests in
  `tests/art/` check them), a white flash row under every sheet of `gameplay/art/`, colours from
  `art/palettes/hearthvale.gpl` (PixelLab's master palette, 175 colours, brightened as one by the
  vibrant plan: see below), and
  tiles in their atlas places (an older tile never changes place; new tiles go at the end).
  How-to: `art/README.md`. Art never changes timing, hits or collisions. Tabbyhollow's own look: never
  another game's art. The six tools that painted the art until then are retired in `tools/retired/`
  (Godot ignores it): never run them, they would paint over the PNGs.
- **All the art is PixelLab's (the PixelLab art plan, 2026-11-28):** every picture the game shows was
  made with PixelLab (pixellab.ai, the user's own account) and fitted by one-off scripts that cut,
  move, mirror, recolour and stand each picture on its pivot, kept with the sessions' notes, not in
  the project (the PNGs are the source). **Every call** (tool, exact words, settings, cost, result id,
  and which candidate became which frame) is in `art/pixellab/prompts.md`; the raw output is under
  `art/pixellab/phase-a/` to `phase-g/` and the style pictures in `art/pixellab/style/` (the 16 px
  wanderer, the approved villagers, the items sheet). Godot ignores `art/`. **A new picture is made
  the same way:** PixelLab with those style pictures and the style sentence (in `prompts.md`), no
  palette in the call (with one the art came out noisier), then brought onto the master palette by
  script, its call logged in `prompts.md` and its source in `docs/ASSETS.md`. **Since the vibrant
  plan (2026-11-29) the palette is brighter and richer:** every colour of it was remapped one-to-one
  and every PNG with it (`ui_parts.png`, the HUD's frame and dial, and the hearts, the energy bar,
  the item bar and `PanelFrame` in code kept their colours until the polish plan's step D6,
  2026-12-01, brightened them by the same change); a new picture is brought onto
  the palette as it stands now. Near misses are put
  right by script or by hand (P14) and `docs/ASSETS.md` says so. **The master palette**
  (`hearthvale.gpl`) is 187 colours: phase A's 48, then B's 24, C's 32, D's 32, E's 32, the cat
  hero's 7 and the Ember Hollow's lava 12 (after a `# lava:` line), each after a comment line; **the colours already there never change** (but for the vibrant plan,
  which brightened them all at the user's word, and the wasteland pivot's N2, which remapped them
  all dustier as a working choice), a phase adds after them. **Since N2 (2026-12-16) the palette is
  260 colours:** the 187 remapped one-to-one, then 62 under `# wasteland:` and 11 kept as they were
  under `# hud:`; a later phase adds a block of its own before `# hud:` and names it in
  `tests/art/wasteland_palette_test.gd`'s `BLOCKS`. **A new picture is lifted, dusted and snapped
  onto it** (`onto_dust.py`, with the N2 session's notes); what grows and the hero go through the
  gentle remap. The day's light is a pale warm haze, not plain white, and the grade's day shift is
  half what it was. The ground's colours in code (`GROUND_COLORS`, `PATH_COLOR`, the water's) are the
  dry ones, and where this file says "grass" below, the picture is dry earth. The
  tests hold the sheets of `gameplay/art/`, the whole atlas (but the marker rows and the grass at
  heights 1 to 7, the meadow's tile in another tone), `relief.png`, the trees and the ground details
  to it. **Each villager is a figure of their own** on `villager.png` (24 frames: eight figures,
  each resting, breathing, blinking), named by `figure` in their scene (`Villager.FIGURES`). The
  Ninja Adventure pack the farm look used is out of the working tree (P7), in git history;
  `art/incoming/` (the user's own PixelLab sheets of 2026-11-20 and 2026-11-23) is kept as it came.
  `art/sheets.json` lists 33 PNGs (the 30, then `villager_walk.png`, `sword.png` and
  `cragboar.png`). PixelLab's terms as read on 2026-11-28 are in `docs/ASSETS.md`.
- **Drawn in code, and kept in code:** shadows, cast shadows and soft edges (`HeightShading`), bursts
  and sparks, the sword's trail, ring and charge glint (its blade is a picture since the sword
  plan: `gameplay/art/sword.png`), lights and darkness (`AreaLighting`, `Ambience`), the water's movement
  and reflections, mist, the boxes' frames (`PanelFrame`, from the frame's pieces in `ui_parts`), the
  hearts, the energy bar and the item bar's slots, the title's stars, window and petals, a building
  site's string and pegs (`BuildingArt.twine()`), lit windows, the look over the screen
  (`ScreenEffects`: the vignette, the grade and the glow), and the things outlined in
  `PixelGrade.INK` (chests, doors, signposts, pickups, plates, push blocks). The grass's fringe over a
  path, the water's bank and the cliff faces are pictures since the farm look (`ground_edges.png`):
  `HeightShading` still finds the edges and draws the shadows, the lip and the thin dark edges.
  **Colours in code that match the art and change with it:** the ground's colour at each height
  (`GreyboxTiles.GROUND_COLORS`, the grass tiles' own; a test holds it), the water's glint, foam and
  swell (`WaterSurface`; `WaterSurface.BANK` is how deep the bank's picture lies), the hearts
  (`HeartsBar`), the energy bar (`EnergyBar`), the item bar's slots (`ItemBar`), the boxes' rule
  (`PanelFrame.GOLD`), the plot's rim (`FarmPlot.RIM`), a Bogwisp's light (`Enemy.WISP_COLOR`) and the
  title's sky (`TitlePicture.SKY_TOP`).
- **Sound effects and fonts are made in code; the music is xDeviruchi's "16-Bit Fantasy &
  Adventure"** (the music pack plan, 2026-12-01; `docs/progress/music-pack-plan.md`).
  `tools/audio/make_audio.gd` bakes `audio/` (edit the tool, never the WAVs);
  `tools/art/make_font.gd` bakes the two pixel faces and the theme. No other external audio or fonts.
  - `data/rules/music.json` (read by `MusicTracks`) says which of the pack's tracks plays for each
    tune, with its loop and gain. `Audio.play_music()` plays the pack's OGG from
    `audio/music/xdeviruchi/` where the file is there, else the baked tune (`audio/music/*.wav`), which
    `make_audio.gd` still bakes and never writes into the pack's folder.
  - **The pack's OGGs are never committed** (`.gitignore`): its licence forbids uploading them, and
    the repository is public. A fresh clone plays the baked tunes.
  - Three tunes of the pack's own: `title`, `ending` and `final_boss` (the Crypt Shade's), falling
    back to `village`, `village` and `boss`.
  - **A test that wants a tune loads it through `Audio` (or `MusicTracks`),** not as
    `audio/music/<id>.wav`; tests pass with the pack and without it (`Audio.pack_folder`).
  - The credit "Music by Marllon Silva (xDeviruchi)" stays on the title and the ending.
- **What the art passes left, still true:** the hero is **the user's grey tabby cat since 2026-11-29** (PixelLab's
  character from their picture: green eyes, leather jerkin, blue cape with a gold edge;
  `cat-hero-plan.md`); **since 2026-12-04 he wears a small brown backpack** (seen from behind and the
  side, two light straps from the front), **no scarf** (taken off at the user's word the same day:
  his neck is his grey fur), and **his cape holds still** in the walk, the
  standing frames, the shield and the bow, following his body only in the quick strokes
  (`hero-backpack-plan.md`, Way C); the run is drawn again from PixelLab's backpack version of him, **22 px tall with his ears** from the front (the size the wanderer had since the
  user's word of 2026-11-28; from behind and the side a row or two of his cape is taken out so his ears
  fit the frame), in his 32x32 frames (`PlayerAnimator.FRAME_SIZE`), his feet at `PlayerAnimator.FEET`
  (16, 24): soles on row 23, and a lunge or a fall reaches up to three rows lower. 38 frames a row in
  three rows (walk and run of six, a three-frame swing, four work poses, then the sword's other
  attacks since the attacks plan's step B: the heavy blow's three, the charge, the spin's four, the
  same in every row, and the lunge's three; then the shield held up and jolted, step C; then the
  bow drawn, at full draw and loosed, step D), his feet and collisions
  where they always were. **The sword's reach is the drawn blade** (the sword plan's step 2,
  2026-12-01): a slice centred on the paw that holds it, as long as the sword
  (`CombatRules.SWORD_LENGTH`, 20, `SwordArt.LENGTH`), across the attack's arc. Where the paw is, for
  each attack, facing and picture, is `attacks.json`'s `grip`, read by `SwordReach` (`core/combat/`,
  pure), which both the `Sword` HitBox (`HitBox.centre`) and `SwordSprite` read. A slash reaches a
  cell in every facing and two only up. A target counts when its circle touches the slice, over an
  edge too (`CombatRules.in_arc`). A blow still never passes a wall, a closed door or higher ground,
  checked from his feet (`TerrainQuery.stops_blow`). `Sword.HAND` is gone. **A test that strikes
  something two cells off** faces up, or uses the heavy blow, the spin or the lunge. The sword's
  picture is `gameplay/art/sword.png` (the Wooden and Iron Swords, 64 frames of 48x48, 32 angles
  each, the grip at (24, 24)), shown by `SwordSprite` (`SwordArt` picks the frame). What he holds up is drawn at
  `PlayerController.HOLD_OFFSET` (-8, -38), on his raised paws (the cat's, a row higher than the wanderer's -37), and his reflection is laid from his soles. The animator
  only picks pictures, and swing timing and hits belong to the motor. The tools in his hands are
  40x56 with his feet at (20, 40) (`HeldTools`), phase C's icons and PixelLab's upright tools laid at
  his hands. Villagers are PixelLab's people at the hero's height too (about 22 rows, Pip a few rows
  shorter), each at the foot of a 16x32 frame (feet and cell as before), and breathe and blink (`Idling`).
  **No map has a tree since 2026-12-06** (the user's "remove all trees"; `docs/progress/no-trees-plan.md`,
  `tests/world/no_trees_test.gd`): the only trees are saplings planted on the homestead, grown. A tree
  stands up from its cell (`Scenery`, the hero walks behind it, a crown fades when anything that
  matters is behind it) and blocks only that cell; its picture is 48x48 in a cell of 56x56, the
  trunk's foot at (24, 45) (`SceneryAtlas`). The tree tiles stay in the atlas; `build_maps.gd` lays
  none. **No woods ring the outdoor maps** (the vibrant plan's V2, 2026-11-29): the ground
  runs to the map's edge, which keeps the hero in (`TerrainQuery`: "out of bounds") as the camera
  stops there; the ways out are the roads' ends. The Old Wood is open ground before the keep (its
  road, the keep's gate and the walled shrine as they were); the North Fields' meadow chest stands in
  plain sight; Willowmere's edge is open water, and its heart piece's nook is reached by the one cell
  of ground round the pools at (37, 5..8), where the willows' water and reeds lie again. **A test that wants a
  solid cell at an edge, or counts the village's reachable cells, carries this** (266 more). The grass and the marsh's ground are a quiet grain on a plain colour (the plain
  colour most of the tile): the ground details carry the tufts and flowers. The houses are
  PixelLab's thatch, clay and slate roofs (each roof's gables, ridge and eave drawn by script on one
  surface tile) over a half-timbered upper floor and pale stone below, built from the same tiles;
  the window glass is painted where `WindowGlow` says, which did not move. Walls have faces and tops
  (`WallRelief`; a face is lit along its top and dark at its foot), pillars stand taller, roofs have
  a ridge;
  no map is re-baked for looks. Lamps, hearths, torches and crystals glow (`AreaLighting`); houses and
  dungeons are dim away from their lights (for show only; the crypt's dark is the only light that
  matters to play). Labels are whole multiples of 8, boxes wear `PanelFrame`, headings use the
  `Heading` face (`ui/font/hearth_heading.tres`). The marsh's tiles are two rows at the end of the
  atlas, and a map names the ground its props stand on (`"prop_ground"`). The plans of each pass are
  in `docs/progress/` (`art-pass-2-plan.md` to `art-pass-4-plan.md`, `hero-pass-plan.md`, `P1c` to
  `P1f`, `farm-look-plan.md` for the pack, and `pixellab-art-plan.md` for PixelLab's art).
- **A still world (user's request, 2026-11-13):** the scenery doesn't move, except the water (its tile,
  its surface, its reflections). Grass, flowers, washing and trees stand still, fallen petals lie where
  they are, the mist doesn't drift, chimney smoke is one picture, and there are no specks in the air
  (`SwayLayer` and `Motes` are gone). Creatures, people, pickups and the flicker of fires were left as
  they were. **Since the tool polish (2026-11-19, the user's word):** a stroke or a touch may throw a
  short burst (clods, drops, seeds, chips, splinters, chaff), half a second at the most, that falls to
  the ground; a petted animal's heart is the one thing that rises. **Since the lava cavern plan
  (2026-12-01, the user's L6):** the Ember Hollow's lava moves as the water does, its tile four frames
  at 0.6 s; its glow is steady, and nothing rises from it (no bubbles, sparks, smoke or embers).

## Commands
```bash
# Run the game (the title screen; Esc pauses)
godot --path .
# Run all tests headless (gdUnit4; exit code 0 = green; --continue reports every failure)
godot --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd --add res://tests --ignoreHeadlessMode --continue
# Import / validate project without opening the editor
godot --headless --path . --import
# Boot the game headless for a few frames (catches script and autoload errors)
godot --headless --path . --quit-after 30
# Screenshots for review (needs a window, not --headless)
godot --path . -s res://tools/capture.gd -- <output_dir>
# ...or films of the strokes of work, each a grid of pictures 0.04 s apart (or only those named)
godot --path . -s res://tools/capture.gd -- <output_dir> film
# ...or only some shots, by number
godot --path . -s res://tools/capture.gd -- <output_dir> 1 30 71
# Start partway through to try one part by hand (scenarios in the script: late, gifts, bram, gate, rest, kitchen, farm, homestead, build, buildings, built, animals, market,
# home, village, marsh, quarry, deep, charger, ember, craft, warden, crypt, shade, ending; `charger` is floor 5 at the west end of its
# Cragboar's row, with the sword, the shield, the bow, a pickaxe and the lift open to floor 4; `ember` is the Ember Hollow by its
# ladder, with the Iron Pickaxe, the Lantern, food and the lift open to 4, 7 and 10; `build` is the farm with a stock of every placeable,
# `buildings` the coins, materials and skill for every plan, `built` every building standing, `animals` the farm with a coop
# and a barn west of the farmhouse, their pastures fenced, the silo with hay, four hens, two sheep and two cows). An hour after the name starts at that time of day, energy=<n> with that
# much energy, and skills=<level> with every skill at that level. `farm` starts on the homestead's road above the field; `homestead` arrives
# by the lane with all three pickaxes (`-- homestead 20:30` for its night tune).
# Saving in a scenario goes to its own slot (900), emptied at each start, never the player's game.
godot --path . -s res://tools/playtest.gd -- warden
godot --path . -s res://tools/playtest.gd -- village 19:30 energy=12
# The whole game for a playtest: from the title, on its own save slot (901, kept between runs; "fresh" empties
# it), with a log of what happens in user://playtests
godot --path . -s res://tools/playtest.gd -- full
# Ten days played by a script that presses real keys and mouse buttons, from the title's "New game"
# (about 40 minutes; needs a window). Its save is slot 956, emptied before and after. It writes days.json,
# play_log.txt and pictures to the folder. Farm days clear the field, make and set down the Well and the
# Coop with a pen, buy hens and tend them. speed=4 is a quick trial of the script (days=2 speed=4 is the
# quickest); "deep" tries floors 7 to 9 alone (walking to each ladder), "farm" the farm alone (five days, its makings handed over).
godot --path . -s res://tools/play_days.gd -- <output_dir>
godot --path . -s res://tools/play_days.gd -- <output_dir> speed=4
# One deep day, floors 7 to 10 by floor 9's ladder and back (the lava cavern's step 3; five hearts,
# or hearts=3)
godot --path . -s res://tools/play_days.gd -- <output_dir> ember [hearts=3] [speed=4]
# How the game runs in its heaviest places (the polish plan): loads, frame times, draw calls, nodes and
# lights, each part hidden in turn (needs a window; saves nothing; about 6 minutes for the twelve places)
godot --path . -s res://tools/perf.gd -- <output_dir> [spot ...] [quick] [deps]
# How smoothly the world scrolls as he walks (the polish plan's step C; needs a window; saves nothing)
godot --path . -s res://tools/motion_film.gd -- <output_dir> rate=120
godot --path . --fixed-fps 75 -s res://tools/motion_film.gd -- <output_dir> rate=75 fixed
# ...or the same walk at 22:00, checking the glow sits on its lamp in every picture (the shaders plan)
godot --path . -s res://tools/motion_film.gd -- <output_dir> rate=120 glow
# The look over the screen read back pixel by pixel at 3x and 2x (needs a window; saves nothing; exit 0 = every check holds)
godot --path . -s res://tools/screen_check.gd
# After adding or editing an art PNG (an Aseprite export), let Godot import it, then check the art
godot --headless --path . --import
godot --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd --add res://tests/art --ignoreHeadlessMode --continue
# Re-bake both pixel fonts (the small face and the heading face) and the UI theme after editing
# tools/art/make_font.gd (optional previews of the glyphs: <preview>.png and <preview>_heading.png)
godot --headless --path . -s res://tools/art/make_font.gd -- <preview.png>
# Re-bake sound effects and music after editing tools/audio/make_audio.gd (or just some: -- sword boss), then re-import
godot --headless --path . -s res://tools/audio/make_audio.gd
godot --headless --path . --import
# Rewrite the input map after editing tools/setup_input_map.gd
godot --headless --path . -s res://tools/setup_input_map.gd
# Maps: rebuild the TileSet from the tile atlas PNG, then re-bake the areas' Height layers
# (OVERWRITES editor painting of those layers). build_maps.gd bakes every area, or only those named: -- village
godot --headless --path . -s res://tools/greybox/build_tileset.gd
godot --headless --path . -s res://tools/greybox/build_maps.gd
```
If `godot` is not on PATH, ask the user for the binary path and record it here.

**This machine:** Godot 4.7.2 (winget, user scope). `godot` is a shim, `godot.cmd`, in the winget package folder,
which is on the user PATH (new shells only):
`C:\Users\bjarturbg\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\`
It runs `Godot_v4.7.2-stable_win64_console.exe` (use the `_console` binary for captured output). `winget upgrade`
removes the shim, so recreate it after upgrading.

**Testing gotchas:**
- `--ignoreHeadlessMode` is required headless. InputEvents aren't delivered headless, so tests that need input must run windowed.
- **The hero's frame is 32 wide** (farm look, phase E): a test that reads his column from
  `shown_region()` divides by `PlayerAnimator.FRAME_SIZE.x`, never by 16, and lays him from
  `PlayerAnimator.FEET`, not the frame's last row.
- **The ground's edges are sides and corners** (farm look, phase A): `HeightShading.ground_edges()`
  gives the sides, `ground_corners()` and `find_corners()` the corner pieces; a test that counts what
  is drawn at a path's or the water's edge counts them apart.
- gdUnit4's CLI is **fail-fast by default**: it stops at the first failing test, and "Executed test cases (n/n)"
  only counts what ran. Always pass `--continue` (`-c`) to see every failure.
- `StringName` sorts by internal pointer, not text. Compare as `String` when order matters.
- Headless, drive input with `Input.action_press()` / `action_release()` (sets action state directly);
  gdUnit4's `simulate_action_*` sends InputEvents, which headless mode drops.
- Area scene tests: load areas one at a time with `tests/support/area_steps.gd` (a loaded area writes
  `GameState.player` every frame) and let it replace `AreaController.travel`, so taking an exit stays in the test.
- **The mouse: left click is `use_hand`, right click is `interact`.** A test hands a click (an
  `InputEventMouseButton`, pressed) straight to a node's `_unhandled_input()`, or calls
  `AreaController.use_hand()` / `interact()`. Every screen calls `MenuInput.let_clicks_through(self)` as it
  starts, or a Control would swallow the click; write a prompt with `MenuInput.prompt()`, never with a key's
  name.
- **The pointer and the bar in tests:** point with an `InputEventMouseMotion` whose `position` is on a line of
  the menu's list (`label.get_global_transform_with_canvas() * Vector2(4, line_height * (line + 0.5))`), and
  click with an `InputEventMouseButton` at such a point; a list inside a container needs a frame first
  (`await await_idle_frame()`). Put a thing in hand with `AreaController.choose_slot()` / `step_hand()` or
  `GameState.equip()`, never through the Tab menu, where nothing goes in hand. `hand_entries()` has `{}`
  for an empty slot (read an entry with `.get("id", "")`); a test that takes away every sword sees its
  slot stay empty, and one that sets `GameState.bar` itself marks a free slot with `""`. After the last bomb or seed
  `GameState.equipped` is empty.
- **A full bar of energy is 300** (since 2026-12-03; 150 from 2026-12-01, 100 before): a test that wants a full bar, or counts
  what work cost from one, reads `GameState.max_energy()` (`GameState.max_energy() - 2.0` after a stroke
  of the hoe), never a number; only `energy_rules_test.gd` and `energy_maximum_test.gd` name 300 and 150.
- **News at the top of the screen joins, it doesn't replace** (`AreaHud.show_notice()`, `NoticeLines`): a
  quest's, a skill's, a friendship's and a recipe's news each take a line while earlier news is still up.
  In a test no time passes, so earlier news is still up: check `hud.notice_lines()` (the latest is the last
  line), not that `notice_text()` equals one line. A new game's first area says "New quest: A Place of Your
  Own" unless the test calls `Quests.refresh()` before loading it.

**Shader gotcha:** in a canvas shader `COLOR` already holds the texture's colour when `fragment()` starts. To
sample the texture again, pass the tint from `vertex()` in a varying; multiplying by `COLOR` squares the picture.

**Tool-script gotchas (`-s res://tools/...`):**
- A `-s` script compiles before the autoloads exist. Never name a class that uses an autoload (e.g.
  `AreaController`) or the autoload itself in a tool script; look things up at runtime
  (`root.get_node("GameState")`, untyped `Node`).
- When a tool re-saves a scene, instantiate it with `PackedScene.GEN_EDIT_STATE_MAIN`, or `pack()` pins every
  inherited property of instanced children (Player, HUD) as an override.
- Windows PowerShell 5.1's `Set-Content -Encoding utf8` writes a byte-order mark. Edit text files with the Edit
  tool or `sed`, not PowerShell.
- On this machine a file just written can be locked for a moment (`OSError: [Errno 22] Invalid argument` on the
  next write). Scripts that write the same file twice in a row should retry briefly.

## Code conventions
- **Typed GDScript everywhere**: `var hp: int = 10`, typed function signatures, `class_name` on reusable scripts.
- snake_case files and functions, PascalCase classes/nodes, UPPER_SNAKE constants.
- Use `TileMapLayer` (not the deprecated `TileMap` node). Use 2D nodes only (`CharacterBody2D`, `Area2D`, `Camera2D`).
- One responsibility per script. Systems talk through **signals on `EventBus`**, not direct references across scenes.
- **Gameplay content is data, not code**: items, quests, dialogue and enemies live in `data/` as JSON validated against schemas in `docs/data/`. Adding a quest must never require a new script unless it needs a new *type* of step.
- All game state that must persist goes through `GameState` and is serializable to a Dictionary. No state hidden in scene nodes.
- Pure logic (terrain rules, player motor, combat rules, quest evaluation, inventory, puzzles) lives in plain `RefCounted` classes with **unit tests**. Scenes stay thin.

## Do not
- Do not hand-edit `.import` files or anything under `.godot/`.
- Do not add swimming or climbing: the hero moves on foot (stairs, ledge hops, solid tiles), with a
  hold-to-sprint. Since P2c sprint costs **energy**, which the user asked for on 2026-11-12 in place of the
  old "no stamina" rule. Hearts are life in combat only: energy never costs hearts.
- Do not let art or animation change gameplay timing, hit detection or collisions, unless a step says so.
  **What the player sets down is not art:** a fence, a hedge, a bench, a lamp post or a sapling fills its
  cell because `GameState.homestead()` says it stands there (`PlacedThings` tells the terrain), and nothing
  else in the game changes for it. A gate, and everything that lies, never blocks.
- Do not add motion to the scenery (wind, drifting petals or mist, smoke, specks): only the water moves, at
  the user's request of 2026-11-13, and the Ember Hollow's lava (its tile only), at their word of
  2026-12-01. **On the homestead the same holds:** a sapling changes its picture at
  dawn and never sways, a lamp post's light is steady, and no petals lie or drift round a planted cherry.
  The animals are creatures, like the village's chickens, and move.
- Do not make the mouse a pointer **in play**, and keep its two buttons as the user set them on 2026-11-13,
  as in farming games: **left click uses what is in hand** (`AreaController.use_hand()`: the lit slot of the
  item bar) and answers in a conversation; **right click interacts** with people and things. Moving stays on
  the keys; Space and Q still do the sword and the item. A bow with no arrows gives the left click back to
  the sword (`GameState.is_out_of_ammo()`), so running out is no dead end.
- **In build mode the mouse points at a cell** (approved with the Homestead's plan, D12). Build mode is a
  screen, as a menu is: B opens it (the action `build`; a pad's left stick), on the homestead only and only
  when he is free to act; anywhere else he is told "You can only build on your own land." The hero stands
  still and the clock with him (`is_in_menu()`, `is_building()`). The thing chosen shows as a ghost on the
  cell under the mouse (the movement keys move it a cell at a time, no further than the screen shows),
  green where it fits and red where it doesn't, with the reason in words. A left click sets it down (and
  the sword's key); a right click takes up what is there (and the item's key); the wheel and the keys 1 to
  9 choose on the build bar; Tab, Esc or B leave. **Nothing is ever set down with the mouse in play,** and
  where a click lands in play still doesn't matter.
- **In menus the mouse points** (the user's request, 2026-11-15): the line under it is highlighted and a
  click chooses that line; a click on no line chooses the highlighted one, as before. Every new menu or list
  does the same (`MenuInput.line_under()`, `MenuPointer`, and `MenuCursor.select()` / `take_click()`), takes
  the wheel as up and down (`MenuInput.is_up()` / `is_down()`), and leaves on Tab or Esc (`is_back()`).
  **The shops, the Tab menu and the chest show each line's icon** (`ItemIconColumn`), lines 16 px apart:
  a point on an icon finds its line (`MenuInput.line_under(..., lead)`), and a new list with icons does
  the same. A test reads them with `shown_icons()`; one that counts the shop box's parts counts 8.
- **What is in hand is chosen on the item bar** (the user's request, 2026-11-15), not in a menu: the wheel
  steps through it, the keys 1 to 9 choose a slot (`HandBar`, pure; `GameState.take_in_hand()`,
  `step_hand()`; `ItemBar` draws it). The Tab menu has two lists (A / D or a click on a name switch
  them): Food, where a click eats, and Pack (`PackList`), everything he carries: nothing on it is
  eaten or put in hand, but **choosing a line asks "Drop Turnip x23?"** (the cursor on No) and yes
  lays the whole stack at his feet through the `LeftItems` flags (`GameState.drop_item()`,
  `AreaController.drop_from_pack()`), kept through leaving and a save, taken back with a right
  click like any pickup. Quest things, keys, coins and kits are never dropped ("You can't drop
  that."); the can's water is poured out with the last can. A test drops through
  `drop_from_pack()`, or `menu.confirm()`, `move_cursor(-1)`, `confirm()`; the Tab menu takes Enter
  as its yes. It opens on Food, or on Pack when he has no food,
  so a test that opens it with no food sees Pack, not a refusal. **Each thing keeps its slot** (step
  B1; `GameState.bar`, `HandBar.settled()`): used up, its slot stays empty and it comes back there; a
  better tool takes its tool's slot; the wheel skips empty slots and a key on one does nothing; empty
  slots at the end aren't drawn. The save's `"bar"` (still version 6) is read as the old order when
  missing. **The pause menu's "Item bar"** (step B2) opens `BarMenu` (`hud.pause_menu.bar_menu`, the
  option `PauseMenu.BAR`), a page of the pause menu; the game stays paused. A click lifts, a click on
  another slot swaps or moves into an empty one, and Esc, Tab or a right click puts back; the wheel
  steps a slot, up and down a row. Each move is made at once through `GameState.move_on_bar(from, to)`.
  A test opens it with `choose(PauseMenu.BAR)`, clicks at `bar_menu.slot_point(i)` handed to
  `_unhandled_input()`, and reads `shown_ids()`, `lifted_id()`, `shown_name()` and `cursor`
  (`BarCursor`). `GameState.equipped` is always something
  he carries: the last bomb or seed empties the item button. Do not put food, or anything that isn't held in
  the hand, in the bar without asking. **What is set down in build mode is chosen on the build bar, never
  the item bar:** an item of type `placeable` is not in `Inventory.EQUIPPABLE_TYPES`. The build bar's first
  slot is the hand, which lifts a thing and sets it down elsewhere. The sprinkler is as it was: on the item
  bar, set on the plot.
- Do not let a full pack lose things: what can't be carried whole stays where it is and the hero is told
  (`GameState.has_room_for()`; a pickup, a forage spot and a chest each have `has_room()`). **A test that
  fills a stack and then takes more of it sees a refusal,** not a silent loss. What is *given* (the
  `give_item` effect: a reward, a present) goes through `GameState.give_item()`, never `add_item()`: what
  doesn't fit is laid at his feet as a `LeftItem` and kept in the flags (`LeftItems`).
- Do not write a save any way but `SaveSystem.save_game()` / `save_to_slot()`: it writes beside the old save,
  reads it back, and keeps the old one as a backup (`SaveFiles`). **Empty a slot with
  `SaveSystem.erase_slot()`,** which removes its three files; removing only `slot_path()` leaves a backup
  that the title would offer.
- Do not let the game leave without saving: "Quit to title" and a closing window go through
  `save_and_leave()` (an area, the ending screen). **A test that quits to the title has saved to
  `SaveSystem.current_slot`,** so it points that at a slot of its own, and sets `SaveSystem.leave_delay` to
  0 or the area leaves half a second later. A closing window saves only `get_tree().current_scene`: call
  `SaveSystem.close_requested()` with the area made the current scene to test it.
- Do not add areas beyond the homestead (`homestead`), the insides of its buildings (`coop`, `barn`,
  `shed`) and the Ember Hollow (`quarry_10`, the lava cavern plan) unless the user asks.
- Do not add a dependency/addon without noting why in `docs/DECISIONS.md`. Allowed now: gdUnit4.
- Do not write story, dialogue or quest content beyond what the current milestone needs.

## The pivot's rules in code (P2 on)
- **Time (P2a):** a day is 06:00 to 02:00 in 14 real minutes; the numbers are in `data/rules/time.json`, read by
  `DayClock` (`core/time/`, pure). `GameState` keeps `day` and `minute`. The clock runs in areas but not in
  dungeons, conversations or menus. Outdoors the ambient light is the hour's; lamps are lit from dusk to dawn.
  A test that needs daylight sets the hour itself (a new game starts at dawn). `P2` is built in five steps:
  see `docs/progress/P2-plan.md`.
- **Home and sleep (P2b; moved by the Homestead):** the hero's home is the area `home` ("Your farmhouse"),
  the inside of **the farmhouse on the homestead**. Until the Homestead it was the thatched cottage west of
  the weaver's; the room and every place in it are the same. Its `Doormat` leads to `homestead` /
  `farmhouse_door` (cell (28, 12), facing south); on the farm the door is `FarmhouseDoor` at (28, 11). The
  cottage in Hearthvale is empty: its door (`HomeDoor`, at (8, 14)) keeps the hours of a place that is
  never open (`old_cottage` in `data/rules/hours.json`), so its cell is solid and the area says "The
  cottage stands empty, and its door is locked." Its entry `home_door` is still in the village's scene and
  nothing leads to it. Sleeping is the `sleep` effect of the bed's conversation (`data/dialogue/bed.json`):
  `GameState.sleep()` starts the next day rested, and the area saves. At 02:00, and after a collapse, the
  hero wakes by his bed in the farmhouse. **Anything that ends a day saves the game and changes scene:** a
  test that does it points `SaveSystem.current_slot` at a slot of its own and replaces the area's `travel`.
  **A test that walks out of his door arrives on the homestead, not in the village:** it puts him on the
  door's cell first (`PlayerMotor.cell_of(home.entry_marker(&"door").position)`, which is (5, 7)) and walks
  down. **A test that lists the village's doors with hours finds two,** the shop's and the cottage's.
- **Energy (P2c):** the numbers are in `data/rules/energy.json`, read by `EnergyRules` (`core/energy/`, pure).
  `GameState.energy` is spent by sprinting (while he runs), a swing and a shot; under 25 he is slower, under 10
  he can't sprint, and at zero he collapses and wakes at home with half a bar and a tenth of his coins gone.
  Staying up until 02:00 costs the same. A hero left at zero energy in an area collapses on its next frame.
  **A full bar is 300** (the user's word of 2026-12-03, "double the energy"; it was 150 from 2026-12-01
  and 100 before): every cost and both lines (25, 10) are absolute numbers and stayed as they were, and
  a collapse wakes him with 150. The save keeps energy as a number (still version 6): an old save's 150
  loads as 150. **The HUD's bar turns red
  at the rules' 25** (`EnergyBar.set_energy(current, maximum, low)`, the area passing `low_below`), not at
  a quarter of the bar; amber under half is a share. Do not change the maximum or a cost without the
  user's word.
- **Food and cooking (P2d):** food is an item of type `food` (its `stats` give `energy` and `hearts`); eating is
  `GameState.eat()`, from the item menu. A recipe is a file in `data/recipes/`; the hearth at home lists them
  all (`Cooking.dialogue()` builds its conversation), so **a new dish is data only**. Things to gather are
  `ForageSpot` nodes in an area's `Interactables`, back each morning; keep them clear of tree crowns.
- **Hours and night (P2e):** who is where when is in `data/rules/hours.json`, read by `Hours` (`core/time/`,
  pure). A door keeps hours by naming its place (`AreaExit.hours`; the shop's is `&"shop"`): shut, its cell is
  solid and the area says the place's words. Villagers who stand outdoors are away from 20:00 to 06:00
  (`Villager.present`), so **a test that talks to one sets the hour itself.** Animals keep the villagers'
  hours (`Hours.villagers_out`): in their building from 20:00 to 06:00, and nobody walks them there. Monsters met outdoors at night
  are set up from `NightRules.strengthen()` (`data/rules/night.json`), decided once as the area loads; never
  in dungeons, never bosses. Windows are lit with the lamps (`WindowGlow`), and outdoors at night the tune is
  `night`, or the area's own `night_music` where it names one (only the homestead does: `homestead_night`;
  its day tune is `homestead`, which the farmhouse plays at every hour). All for show except the door, the
  villagers and the monsters' numbers.
- **Farming (P3a; `docs/progress/P3-plan.md` has P3's three steps):** the plot is `GameState.farm()`, a pure
  `Farm` (`core/farming/`) in the plot's own cells; the rules are `data/rules/farm.json`. Change it only
  through `GameState.till_soil()` and `water_soil()`, which tell whoever draws it (`EventBus.farm_changed`).
  It lies **on the homestead** as a `FarmPlot` node (cells 22..33, 17..22; the rules' plot is 12 by 6):
  ground to walk on, drawn over the map. **Hearthvale has no plot** (`village.plot` is null). The plot's
  own cells (0..5, 0..2), its north-west corner, are clear in every game and are where an older save's soil
  and crops are; the rest starts overgrown, and **a cell with something on it can't be tilled, watered or
  sown until it is cleared** ("Clear this first.", `ToolUse.CLEAR_FIRST`; `ToolUse.decide()` takes
  `blocked`). **A test that tills, plants or waters loads `homestead`, with the plot at `Vector2i(22, 17)`,
  works cells of the clear corner,** and fills the can at the pond (4..9, 21..24; from (3, 22) facing
  right). The first row is worked from the grass above it (`PLOT + Vector2i(x, -1)`, facing down). **A hero
  who walks across the clear corner stops at its edge:** weeds stand at (28, 17..19) and in row 20. The hoe
  and the can are items of type `tool`; `ToolUse.decide()` (pure) says what a use
  does and the area does it. The can's water is the item `water` (its `ammo`). **Save version 3.**
- **Crops (P3b):** a crop is a file in `data/crops/` (days, seed, what it gives, prices), read by `Crops`
  (pure); its seed is an item of type `seed` and its harvest an ordinary `food` item, so **a new crop is data
  and pictures, no logic.** `Farm` does the growing (a stage each watered morning, withered after two dry
  ones in a row, a ripe crop waits); go through `GameState.plant_crop()`, `harvest()` and `clear_crop()`.
  Seeds are planted from the item button, ripe crops picked with interact (the right click). Crop pictures
  are 16x16 and flat (`FarmPlot.CROP_FRAMES`): crops never block. The item menu scrolls past five lines.
- **The shop and meals (P3c):** a shop is a file in `data/shops/` (`Shop`, `core/shop/`, pure, says what is on
  its lists and why a deal can't be made); `GameState.buy()` and `sell()` make the deals; `ShopMenu` on the HUD
  is the counter. A conversation opens it with the effect `shop`, when its words are done. Seeds and crop
  prices come from `data/crops`, so **a new crop needs no change to the shop.** The meals are recipes and food
  items only. Long lists scroll through `MenuCursor.window_top()`: use it, don't grow a box.
  **There are two shops:** `tilda`, and `oda` (Farmer Oda's stall, opened from her conversation's "Have
  you any animals to sell?"). A ware may be an `animal` in place of an item (`{ "animal": "chicken",
  "price": 60 }`, `Shop.is_animal()`): it is refused without a building for it or with the building
  full, and bought, it is in its building.
- **The story over days (P4a; `docs/progress/P4-plan.md` has P4's four steps):** the main quest
  (`data/quests/a_place_of_your_own.json`) begins by itself (a quest's `auto_start`) and its journal is the
  new player's guide. Four flags gate the story (`StoryGates`, `core/story/`): `planted_first_crop` (set by
  `GameState.plant_crop()`), `keep_gate_open` (Elder Bram's promise), `keep_warden_beaten`, and `crypt_open`
  (set by the quest at the dawn after the Warden falls: the condition `days_since`, from
  `GameState.flag_days`). The keep's gate is `KeepChain` in the Old Wood, a `chained` `DungeonDoor`; the
  chapel's `CryptBars` open on `crypt_open`. A conversation's `openings` give it other places to begin (Bram
  welcomes a newcomer). **A test that walks into the keep, or wants Bram to speak of it, sets the flag
  itself** (`StoryGates.KEEP_GATE`, `StoryGates.FIRST_CROP`); one that listens for every sound or flag calls
  `Quests.refresh()` first, since the main quest begins with a chime. **Save version 4** (one change for all
  of P4: `flag_days`, `tally`, and `skills` and `friends`, which nothing changes until 4b and 4c); an older
  save loads past the gates.
- **Skills (P4b):** the numbers are in `data/rules/skills.json`, read by `Skills` (`core/skills/`, pure).
  `GameState.skill_points` holds the points; **go through `GameState.practise(skill, deed)`** (it says when a
  level rises: `EventBus.skill_rose`). **What work costs is `GameState.energy_cost(action)`, never
  `energy_rules().cost()`** (but for sprinting), and what food gives is `GameState.food_energy(item_id)`: a
  dish (anything a recipe makes) gives a better cook more. A skill changes energy only: never hearts, damage,
  speed or timing. Cooking is counted by the effect `practise`, which the hearth's conversation gives each
  dish. **A test that tills ten cells, or beats ten monsters, has raised a level:** work is cheaper after it.
  **Farming also rises by tending animals** (the deed `tend`: an egg, a fleece or a pail taken, through
  `GameState.pet_animal()`): a test that takes ten has raised a level.
- **Friendship (P4c):** the numbers are in `data/rules/friendship.json`, read by `Friendship`
  (`core/friendship/`, pure); a villager is a file in `data/villagers/` naming their conversation, what they
  like and their words of thanks (three lines: `liked`, `other`, and `full` for a gift to a friendship
  that is full already), so **a new villager to befriend is data only** (and a `Villager` node with
  that conversation). `GameState.friends` holds the points and the days of the last talk and gift: go through
  `greet()`, `give_gift()` and `add_friendship()`. The answer "I brought you something." is added by
  `AreaController.talk_to()` to a copy of the conversation: **never write it into a dialogue file.** It shows
  only when a gift can be given today and he carries food or an ingredient, so **a test that lists a
  villager's answers with food in the pack sees it.** The pause menu has eight lines now: Resume, Save, Quests, How to play, Friends, Item bar, Settings, Quit to title.
- **What friendship opens (P4d):** it is in each villager's conversation, as `openings` on the condition
  `friendship` (a villager, so many marks): a present at four marks (the flag `present/<villager>`), and at
  two a favour (a quest) or a recipe. **A new favour, recipe or present is data only.** A recipe marked
  `"taught": true` is not known until the effect `teach_recipe` sets its flag (`recipe/<id>`); the hearth
  lists `GameState.known_recipes()`. Build a `ConditionEvaluator` with `ConditionEvaluator.for_state(state)`,
  or friendship conditions are never met. The quest log shows five quests at a time (`shown_lines()`; all of
  them are `all_lines()`). **A test that talks to a villager at two or four marks gets their favour, lesson
  or present first:** end it, or set the quest, the recipe's flag or the present's flag beforehand.
- **Willowmere (2026-11-17; `docs/progress/willowmere-plan.md`, TECH_DESIGN §26):** the area `willowmere`,
  east of the village by the planks on its east meadow. Water and reeds are solid; boardwalks are the
  paths. Its forage, foods, recipes, villager, favour and enemy are all data.
  - **An enemy's data may say three new things:** `"energy_drain"` (its touch takes energy as well as
    hearts: `Hit.energy`), `"appears": "night"` (it lies low by day, rises at 20:00 if the hero is there,
    fades when the night ends, and the night's rules don't strengthen it), and `"behaviour": "wisp"`.
  - **A Bogwisp has no body unless light reaches it** (`WispBrain.lit`, set each frame from
    `AreaController.holds_at()`): the Lantern the hero carries, at its own radius, and the marsh lanterns
    once they burn. **A test that hits a wisp gives the hero a lantern or sets the lanterns' flag, and
    calls `wisp.step()` once so the brain has been told**; its touch hurts either way.
  - **By day a test finds no wisps** (they are `lying_low`, with no brain): set the hour to night before
    loading the marsh, or set it and call `area._process()`.
  - **The marsh lanterns** light when the area's `lanterns_flag` is set (`marsh_lanterns_lit`, the reward
    of Henrik's favour) and burn from dusk to dawn.
  - **Old Henrik** is away after 20:00 like every villager out of doors, and wisps are there only after
    20:00: the embers are won by night and handed over by day.
  - **Do not make the mist drift or add specks to the marsh's air:** its mist thickens at night and stays
    where it lies; its fireflies are creatures, and wait for dusk (`Ambience.DUSK_FIREFLIES`).

- **The Old Quarry (2026-11-17; `docs/progress/mining-crafting-plan.md`, TECH_DESIGN §27):** the areas
  `quarry` (the entrance hall) and `quarry_1` to `quarry_10` (the tenth is the Ember Hollow, below),
  entered from the north-east corner of the North Fields. The numbers are in `data/rules/mine.json`, read by `MineRules` (`core/mining/`, pure).
  - **Underground** (`AreaController.underground`): shown and lit like a dungeon, but **the clock runs**,
    and a Bogwisp is out at every hour. The keep and the crypt are as they were.
  - **Rocks** are `Rock` nodes made from the map's `rock` markers. Which hold ore and where the
    ladder down stands is `GameState.mine_roll()`: a shuffle from the save's own number, the day and
    the floor (`MineRolls`). **A test that wants a known roll sets `GameState.mine().number`** (a new
    game's is random). A broken rock stays broken until morning: go through `GameState.break_rock()`.
  - **The ladder down is in sight from the start** (the user's request, 2026-12-03;
    `docs/progress/ladder-in-sight-plan.md`): no rock stands on today's ladder cell, and the
    `LadderHole` is there as the floor loads, in the place of the first plain rock (in the day's
    shuffle) that he can walk to with no rock broken and that walls nothing in
    (`MineRolls.open_cells()`). A floor with a ladder has one rock fewer than its markers; `ladder()`
    is never null on floors 1 to 9; no "A ladder leads down." and no chime. **A test that wants a rock
    to break picks one with `_rock_of()`: the ladder's cell has none.**
    **On the homestead a rock is broken for good:** it goes through `GameState.clear_debris(area, cell)`,
    which keeps its cell in `GameState.homestead()`, and no morning brings it back. Its kind is not
    rolled: it is `rock`, `boulder` or `great_boulder` of `data/rules/homestead.json` (read by
    `HomesteadRules`), by the marker it was baked from, so `GameState.mine().number` changes nothing
    there. A boulder wants the Copper Pickaxe (three blows, or two of the Iron) and a great boulder the
    Iron (three); a lesser pickaxe is told "It wants a better pickaxe." (`ToolUse.PICK_WEAK`) and spends
    nothing. A plain rock takes two blows of the plain pickaxe. Each leaves stone (1, 4, 8) lying as an
    `ItemDrop`, and is no practice at mining.
  - **Only the pickaxe breaks a rock,** from the item button or a left click facing it. **A test that
    breaks one equips the pickaxe, faces the rock, calls `use_item()`, and lets the blow finish** (forty
    frames of `player.motor.step(Vector2.ZERO, FRAME)`) before the next: two blows for stone, copper and
    coal, three for iron, gold and crystal.
  - **What a rock held lies in its cell** as an `ItemDrop`: he walks onto it. **A test that picks it up
    puts the hero there with `motor.place()` and then `sync_from_motor()`**, since what touches a pickup
    is his body, not the motor. A drop he has no room for stays lying, and he is told once.
  - **A test arrives on a floor with `GameState.go_to(area, MineRules.ARRIVAL)`** before loading it, and
    replaces the area's `travel`: the ladder, the lift and a fall all change scene.
  - **A fall on a floor ends in the hall** (`fall_area`), whole. Every ladder up leads to the hall. The
    lift is a conversation whose answers use the `travel` effect; its stops are the flags
    `quarry/lift/4`, `quarry/lift/7` and `quarry/lift/10` (`mine.json`'s `"lift": [4, 7, 10]`), set on
    arriving.
  - **The Ember Hollow** (`quarry_10`, "The Ember Hollow, Floor 10"; `docs/progress/lava-cavern-plan.md`,
    step 1, 2026-12-01): reached by **floor 9's ladder down, in sight from the start**, and by the lift. Underground and dim, not dark (`Ambience.OWN_AMBIENT`), lit by the
    lava's steady glow (`LavaGlow`, pure: one light for each 3 by 3 block with lava, under
    `AreaLighting.MAX_LIGHTS`). **Lava is solid at height 0, as water is** (bats and arrows treat it
    as water), never fills the can, has no glints or reflections, and has a rim of its own
    (`HeightShading.RIM`, row 10 of `ground_edges.png`). Its tiles are atlas rows 38 and 39. Two bats,
    two goblin archers, twelve rocks (3 Ember Ore, 2 gold, 1 coal in `mine.json`'s line); the ladder
    up and a fall lead to the hall. **A test or tool that carried nine floors or two lift stops
    carries ten and three.** No new save version.
  - **Ember Ore and what it makes** (the plan's step 2, 2026-12-02): **a rock in `mine.json` may say
    `wants`** (a pickaxe), read by `MineRules.wants()` and `is_too_hard()` and asked by
    `AreaController._is_too_hard()` (the homestead's rules on the land, the mine's elsewhere): Ember
    Ore wants the Iron Pickaxe (2 blows; the Ember Pickaxe 1), and a lesser one is told
    `ToolUse.PICK_WEAK` and spends nothing. Its rock is frame 11 of `rocks.png` (12 frames). The
    furnace makes the Ember Bar (3 Ember Ore, 1 coal; its fourth line, known from the start). The
    Ember Pickaxe (`fewer_blows` 3), Hoe and Watering Can (`reach` 4) are made from the Iron tool and
    3, 2 and 2 Ember Bars, known once an Ember Bar is found, the last three lines of "Make".
  - **Mining** is the fourth skill. A rock of ore may leave one more: the roll is the area's
    `roll_extra_ore`, which **a test replaces** to choose it. The pause menu shows two skills to a line.
  - **A map can be a sketch** (`"sketch"` in `build_maps.gd`): the floors are. Their nodes (the ladder
    up, monsters, the heart piece) are in the scenes. Re-bake one floor with `build_maps.gd -- quarry_3`.
  - **Do not** let the sword or a bomb break a rock, put what a rock gives straight into the pack, make a
    ladder up lead one floor up, or stop the clock in the mine: each was decided with the plan.
  - **Save version 5** (the mine's number and today's broken rocks). The fixture
    `tests/fixtures/saves/v4_before_the_mine.json` was written by the game as it stood before the mine.

- **Crafting (2026-11-17; `docs/progress/mining-crafting-plan.md`, TECH_DESIGN §28):** made at home, in
  the farmhouse (and, once the shed stands, its furnishings in the shed).
  - **A crafting recipe is a file in `data/crafting/`** (cooking keeps `data/recipes/`): its `station`
    (`workbench` or `furnace`), its `tab` at the workbench (`make`, `place` or `build`; `make` if it names
    none), `order`, `needs` (coins are a need like any other: the item `coin`), `makes` (an item, which
    may be a placeable or a building's kit, `{"upgrade": building}`, or a `furnishing`) and an optional
    `unlock` (an item `found`, a `skill` and `level`, or a building `built`). `Crafting` (`core/crafting/`, pure) says what
    is known and why a thing can't be made; **go through `GameState.craft(recipe_id)`**, which returns
    "" or the reason. **A new recipe is data only.**
  - **What he has ever held is `GameState.found`:** `add_item()` marks it whenever a count goes up, so
    **a test that wants a recipe unknown must never have added the item it waits on,** even to take it
    away again. A skill recipe wants the level: `GameState.skill_points[Skills.MINING] = 10` is level 2.
  - **A furnishing is a flag and a `Furnishing` node with a fixed place** in a room's scene. In the
    farmhouse (`home.tscn`, flags `home/<id>`): the workbench (always there) at cell (9, 3), the
    furnace (6, 2), the chest (2, 2), the lamp (4, 2), the rug (2..3, 4), the wool blanket over the bed (1, 3; flag `home/blanket`, not solid). **A test that wants one sets
    `Crafting.furnished_flag(&"furnace")` or crafts it,** and stands at it with
    `Steps.stand_before(home, "Furnace")`. Do not move one, or anything that stood in that room: it is
    the old cottage's room, cell for cell. **A furnishing is never set down by hand:** what is set down
    by hand is a placeable, out of doors on the homestead. In the shed (`shed.tscn`, flags
    `shed/<piece>`): two chests (`chest_a`, `chest_b`) and a furnace, each at its own cell, made on the
    "Build" tab once the shed stands (`{"built": "shed"}`).
  - **The workbench's list** is `hud.craft_menu` (`AreaController.open_craft()`): `entries()`,
    `shown_lines()`, `greyed_lines()`, `need_lines()`, `confirm()`. Greyed lines are on a second label
    in the same place (`bright_lines()` is what the bright one shows). **It has three tabs:** "Make"
    (thirteen, cloth and the wool blanket once wool and cloth are found, the Copper and Iron Axes once a copper or iron bar is found, and the three Ember tools at its end once an Ember Bar is found: eighteen with everything found), "Place" (nine, known from the first day) and "Build" (ten: five plans, two
    upgrades, the shed's two chests and furnace). `hud.craft_menu.tab` is the one
    showing (`Crafting.TAB_MAKE` each time it opens); `switch_tab()` and `show_tab(Crafting.TAB_PLACE)`
    turn it, and `entries()`, `shown_lines()` and `confirm()` are the showing tab's.
    **`GameState.known_crafts(Crafting.WORKBENCH)` gives every tab's recipes:** a test that counts the
    workbench's list asks for one tab (`Crafting.of_tab(..., Crafting.TAB_MAKE)`).
  - **The furnace** (`GameState.furnace()`, a pure `Furnace`) is lit today and ready from the next
    morning: **a test lights it, calls `GameState.start_next_day()`, and takes the bars out through its
    conversation** (`home.interact()`, then `hud.dialogue.confirm()`). One load, five bars at the most
    (`data/rules/crafting.json`). The bars are given: what doesn't fit is a `LeftItem` at his feet.
    **There are two once the shed has its own:** `GameState.furnace()` is the farmhouse's and
    `GameState.furnace(&"shed")` the shed's, each with one load.
  - **The chest** (`GameState.store()`, a pure `Store`) holds 24 stacks and several of one thing.
    **There are three once the shed has its two:** `GameState.store()`, `store(&"shed_a")` and
    `store(&"shed_b")`; `store_put()`, `store_take()` and `StoreMenu.open()` take the key. Move
    stacks with `GameState.store_put(item_id)` and `store_take(index)`; its lists are
    `hud.store_menu` (`AreaController.open_store()`). It never holds coins, keys, quest things, or what
    a tool holds.
  - **Wood is cut by the axe** (since step A2, 2026-11-27; the Homestead's D5 changed): branches,
    stumps and logs, from the item button or a left click, 0.5 energy a stroke (`chop` in
    `EnergyRules.COSTS`, eased by no skill). A blow counts `ToolUse.hits_of_blow(item)` (1 +
    `fewer_blows`: the Copper Axe fells a stump or log in 2, the Iron in 1). **A test that cuts wood
    equips the axe, faces it, calls `use_item()` and lets the stroke finish** (forty frames), as for a
    rock. A sword blow on wood only knocks (`Breakable.knock()`, "It wants an axe." once a visit); a
    bomb still breaks it; grass, weeds, bushes and pots stay the sword's. The axe lies in the farmhouse
    at (4, 7) (the pickup `Axe`, flag `took_axe`; don't move it); Tilda doesn't sell it. The `farm`,
    `homestead` and `build` scenarios carry one.
  - **Wood:** branches and stumps are breakables with `"returns": "daily"`; a stump has `"hits": 3`.
    Cut, a flag `cut/<area>/<x>,<y>` keeps the day: **a test that wants it back sets the next day
    (`GameState.start_next_day()`) and loads the area again.** Grass and pots are back on every visit,
    as before. **The meadow's tall grass on the homestead** (`meadow_grass`, fourteen tufts) is
    `"returns": "daily"` and leaves a hay lying. **On the homestead what the sword and the axe clear is gone for good** (the breakables `weeds`,
    `bush`, `log` and `farm_stump`, whose data says `"returns": "never"`; their cells are kept in
    `GameState.homestead()`, not in flags). **A test that wants one back starts a new game.** A swing
    cuts everything in its arc, so **a test that counts blows uses one that stands alone:** weeds
    (36, 5), a bush (7, 17), a log (7, 4), a stump (24, 2), a rock (3, 4). Boulders: (14, 7), (5, 9),
    (7, 14). Great boulders: (11, 21), (13, 21).
  - **Tool tiers** are items of their own whose stats say `reach` (hoe, can) or `fewer_blows`
    (pickaxe). The cell he faces decides whether the stroke is made; energy and the pour are paid
    once. **A test that uses a tool twice lets the first use finish** (forty frames of
    `player.motor.step(Vector2.ZERO, FRAME)`).
  - **The sprinkler** is an item of type `sprinkler`, on the item bar (the user approved it with the
    plan). Go through `GameState.place_sprinkler()` and `take_sprinkler()` (the plot's own cell). It
    waters the tilled cells among the four beside it in `Farm.new_day()`, after the soil has dried:
    **set down today, a test sees wet soil only after `start_next_day()`.**
  - **Do not** bump the save's version for crafting's fields (`home`, `found`, a cell's `sprinkler`:
    each is read with a default), let a furnace hold two loads, let a chest take coins, keys,
    quest things or a kit, or put a furnishing anywhere but its own place: each was decided with the
    plan (the shed's furnace and chests with the Homestead's).

- **The balance pass (2026-11-17; `docs/progress/mining-crafting-plan.md` phase 3, TECH_DESIGN §21, §25, §29):**
  - **A shop's data may list what it buys besides crops** (`buys`: an item and what is paid for one).
    `Shop.offers()` lists the harvest first, then `buys` in its own order; `Shop.bought_things()` is the
    list as read. Tilda pays 2, 3, 7 and 12 for copper, iron, gold and Ember Ore, 10 for a crystal, and 8, 12,
    25 and 40 for the bars (a bar is worth more than its three ore: a test holds that), and 8, 30, 40 and 100 for
    the egg, the milk, the wool and cloth; stone, wood and coal are not bought. **A new thing to buy is a line of data.**
  - **Tilda's answer reads "I have things to sell."** (not "crops"), and a test that sells ore opens
    her list with `open_shop(&"tilda", Shop.SELL)`: the lines are "Copper Ore x2: 3 coins each".
  - **There are thirteen quests.** A test that lists them, counts the quest log's lines, or reads the
    ending's "of 13" carries that number.
  - **Tilda and Farmer Oda ask a favour at three marks too** ("Market Day": 6 eggs, for 50 coins and 2
    Carrot Cakes; "A Roof for the Flock": a coop standing, the flag `built/coop`, for 60 coins and 5
    hay). **A test that talks to Tilda at three marks gets her lesson first if `recipe/carrot_cake`
    isn't set; one that talks to Oda gets his seed wheat first if `seed_stock` hasn't begun.**
    **`GameState.built_flag(id)` (`built/<id>`) is true while a building stands:** set by
    `start_next_day()`, erased by `demolish()`, put right by `from_dict()`.
  - **Wenna and Shepherd Edda ask a favour at three marks** ("Black for the Loom": 5 coal; "New
    Shears": 2 iron bars), after the recipe each teaches at two. **A test that talks to either at three
    marks gets her lesson first if the recipe isn't known, then her favour at the next talk:** set
    `recipe/berry_jam` or `recipe/shepherds_pie` (or call `GameState.learn_recipe()`), or the quest's
    stage, beforehand. Their rewards are `give_item`: a full pack finds them at his feet.
  - **`tools/play_days.gd` presses real keys** (`Input.parse_input_event`, then
    `Input.flush_buffered_events()`: an event is otherwise handed on only at the next picture). The area
    sets `Engine.time_scale` back to 1 after every hit's freeze, so a tool that runs the game faster
    says its speed again each step, and takes more steps a second (`Engine.physics_ticks_per_second`)
    rather than longer ones.
  - **Mining's points:** a rock of ore (coal too) is 1, a plain rock none: `rock` is not in the
    skill's `gains`. **A test that wants Mining to rise breaks rocks of ore,** or sets
    `GameState.skill_points[Skills.MINING]`. Twenty-five rocks of ore are level 3.
  - **Floors 4, 5 and 6 have 3 iron and 2 coal rocks each** (they had 4 coal until the tuning).
  - **Do not** change a price, a count or a skill's numbers for balance without the user's word.
    **The Homestead's tuning (2026-11-19, on the user's word):** the Coop costs 150 coins (was 250) and
    wood stacks to 50 (was 30); the Well keeps its copper bar. **Since 2026-12-03 every stack is
    doubled** (wood 100; the coin, the small key and the can's water as they were): a test that fills
    a stack of wood fills 100.

- **The Homestead, phase 1 (2026-11-19; `docs/progress/homestead-plan.md`, TECH_DESIGN §30):** the area
  `homestead` ("Your farm", 40 by 30), west of the village by the lane's west end (`WestRoad` in the
  village at (0, 16..17), `EastRoad` on the farm at (39, 14..15); he arrives at (38, 14) on the farm and
  (1, 16) in the village). The farmhouse is (26..31, 8..11) with its door at (28, 11); the field is
  (22..33, 17..22); the pond is (4..9, 21..24). No villagers, monsters, critters or forage.
  - **`GameState.homestead()`** is a pure `Homestead` (`core/homestead/`): the cells cleared for good. Go
    through `GameState.clear_debris(area, cell)` and ask with `is_debris_cleared(area, cell)`: both
    answer "no" for any area but the land (`GameState.homestead_rules().is_land()`).
    `EventBus.homestead_changed` tells whoever draws it.
  - **Debris** is weeds, bushes, logs and stumps (breakables that never return) and rocks, boulders and
    great boulders (`Rock` nodes). 145 stand in a new game, 54 of them on the field.
    `AreaController.debris()` is what still stands and `debris_at(cell)` what stands in a cell; each
    fills its cell until cleared. **A test that clears one equips the sword (weeds, bushes), the axe
    (logs, stumps) or the right pickaxe, faces it, and lets each blow finish** (forty frames; for the sword call `player.sync_from_motor()` and
    `resolve_combat()` each frame, as `tests/world/debris_test.gd` does).
  - **Where each stands is a spawn marker baked from the map's sketch** (`"marks"` in `build_maps.gd`; a
    sketch may have a `"legend"` of its own). The land's markers are a row of their own at the end of
    the atlas (`GreyboxTiles.LAND_MARKER_KINDS`).
  - **Fibre** is the item `fibre`, a material that stacks to 100 (50 until 2026-12-03); nothing uses it until phase 3. A test
    that lists every item or every breakable carries it and the four new breakables.
  - **Save version 6** (the section `homestead`: `{"cleared": ["x,y", ...]}`). The fixture
    `tests/fixtures/saves/v5_in_the_old_cottage.json` was written by the game as it stood before the
    Homestead. A test that reads a save's version carries 6.
  - **Two more tunes:** `Audio.MUSIC` and the audio tool's `SONGS` both list `homestead` and
    `homestead_night`.
  - **The main quest's words are measured against the quest log's box**
    (`tests/world/story_days_test.gd`), not counted to 150 letters: a stage must end above the line of
    help and be no longer than 200.
  - **Since the farm look's phase E the hero is one cell tall** and no longer hides the cell north
    of him in a capture shot. `tools/capture.gd`'s shots end at 284 (272 to 284 are the shaders plan's; 249 to 271 the UI plan's; 168 to 176 are phase 2's, 177 to 191 phase 3's, 192 to 203 phase 4's, 204 to 207 phase 5's, 208 the tool polish's, 209 the ground details', 210 to 213 the Tab menu's two lists, 214 to 218 the axe, 219 to 221 the bar's slots, 222 to 224 arranging the bar, 225 the item bar faint over the hero, 226 to 229 the Cragboar, 230 to 233 the Ember Hollow, 234 to 240 Ember Ore and its tools, 241 and 242 dropping from the pack, 243 and 244 the ladder in sight, 245 the title named Tabbyhollow, 246 to 248 the hero with his backpack, front, back and side; and the films `hero_walk_*`, `hero_run_*`, `hero_stand_*`); its title shot reads (only reads) the player's slot 1 for its
    "Continue" line.
  - **A subagent's scratch folder may hold an earlier subagent's files:** work in a subfolder of your
    own, and never run a script there you did not just write.
  - **Do not** let anything cleared come back, put debris on the field's clear corner, the road, the
    path or the row before the farmhouse, change a count, a blow or a drop of the overgrowth without the
    user's word, or add monsters, villagers or forage to the homestead: each was decided with the plan.

- **The Homestead, phase 2 (2026-11-19; `docs/progress/homestead-plan.md`, TECH_DESIGN §30): placing things.**
  - **A placeable is an item of type `placeable`** (fifteen). Its stats: `layer` (`lying`/`standing`),
    `fills` (paths and floors), `blocks` (a gate says false), `joins` (fence, gate), `light` (lamp post),
    `grows` (`mornings`, `tree`). `Placement` (`core/homestead/`, pure) reads them (`layer_of`, `blocks`,
    `joins`, `fills`, `light_of`, `mornings_of`, `is_grown`, `stage_of`, `frame_of`) and says whether one
    fits: `Placement.why_not(item, Placement.site(...))`, the plan's table in its order. **A new placeable
    is data and a frame of `placed.png`** (`PlacedArt.FRAMES`; its `icon` is its picture on the ground too).
  - **`GameState.homestead()` keeps two layers,** a cell to one of each: `lying_at(cell)`,
    `standing_at(cell)`, `age_at(cell)`, `placed(layer)`, `placed_count()`. **Go through
    `GameState.set_down(area, cell, item_id)`, `take_up(area, cell, layer)` and
    `move_placed(area, from, to, layer)`.** They refuse off his land and emit `EventBus.homestead_changed`,
    but **they don't ask whether the ground fits** (build mode asks `Placement` first): a test or tool that
    calls `set_down()` itself picks a cell that is open ground, and play never calls it but through build
    mode.
  - **In the area** (both null off the land): `farm.placed` (`PlacedThings`: `standing_node(cell)`,
    `standing_nodes()`, `has_tree(cell)`) and `farm.build` (`BuildMode`, `world/areas/build_mode.gd`). A
    standing thing is a `PlacedThing` in `Interactables` (`item_id`, `age`, `blocks()`, `joined()`,
    `is_lit()`, `glow_now()`, `is_grown()`); what blocks is `farm.terrain.is_occupied(cell)` at once. A
    grown sapling is `farm.scenery.by_cell[cell]`, stood by `Scenery.stand()` like the map's trees.
  - **A test builds like this:** `farm.open_build()`; choose with `farm.build.step(1)` until
    `farm.build.chosen` is the id (`BuildBar.HAND` for the hand; `choose_slot(0)` is the hand only while he
    carries eight kinds or fewer); `farm.build.point_at(cell)`, which is clamped to `view_cells()`;
    `farm.build.set_down()`; `farm.build.take_up()`. Ask `why_not()`, `fits()`, `words()`; on the HUD
    `hud.build_bar.shown_ids()`, `shown_counts()`, `lit_slot()`, `hud.build_words()`,
    `hud.build_refused()`. **After loading the farm or moving the hero, `await await_idle_frame()` before
    trusting the view.** A mouse event's `position` is
    `farm.build.get_global_transform_with_canvas() * GridBody.cell_center(cell)`, handed to
    `farm.build._unhandled_input()`.
  - **Open ground for tests:** east of the farmhouse, columns 32 to 37, rows 10 to 13, and (29..37,
    12..13). (35, 9) is a rock, (36, 9) and (36, 7) weeds, (36, 5) weeds that stand alone, (34, 8) an old
    tree; (31, 11) is the house's wall. With the hero at (30, 13) the view is rows 2 to 24.
  - **The mode opens on the first thing he carries** (else the hand), and remembers the choice; **the last
    of a thing set down leaves the hand chosen.** With the hand, `set_down()` lifts (`farm.build.lifted`)
    and the next `set_down()` moves it as it is (a sapling keeps its mornings, a tree stays a tree: the
    user approved this reading of D16 with the phase); `take_up()`, another choice or `close()` lets go. A
    right click on a grown tree gives back its sapling.
  - **The farmhouse's doorstep says "That is the road."** (it is the path's end); no cell of the land says
    "That is a doorstep." until a building stands.
  - **The meadow's fourteen tufts of tall grass** can't be built on while they stand; a tuft doesn't
    grow where something lies or stands or a building covers it (phase 3).
  - **A lamp post is lit from 18:30 to 06:30** (`DayClock.lamps_lit`): a new morning at 06:00 still finds
    it lit; set 07:00 for dark. Each lit lamp post is two of the area's engine lights.
  - **Saplings grow by `GameState.start_next_day()`** (and `sleep()`): oak 4 mornings, cherry 6.
  - **The save is still version 6:** `homestead` has `lying` and `standing` only when something is set
    down, so **a save with nothing set down still reads `{"cleared": [...]}`.**
  - **Tilda sells sixteen wares** (her four, seven for the land, five seeds): turnip seeds are her twelfth
    line (`move_cursor(11)`), and one of everything costs 153 coins. A test that lists every item carries
    the fifteen; `Audio.SFX` and the audio tool list `set_down` and `take_up`.
  - **`SpriteSheet.draw()` with `flip_h` mirrors a frame in its own place** (fixed by the tool polish,
    2026-11-19: until then it drew a frame's width to the right, and every creature facing right stood
    off its node). This engine mirrors a negative-width rectangle over its corner's own columns
    (`SpriteSheet.target_of()`); `PlacedArt` and `Animal` mirror in place themselves, as before.
  - **Do not** put a placeable on the item bar, call `GameState.set_down()` from play, make a lamp post
    flicker or a sapling sway, bump the save's version for what is set down, or change a cost or price of
    the fifteen without the user's word.

- **The Homestead, phase 3 (2026-11-19; `docs/progress/homestead-plan.md`, TECH_DESIGN §30): buildings.**
  - **A building is a file in `data/buildings/`** (`docs/data/building.schema.json`): `size`, `door` (a
    cell of its bottom row), `room`, what it does (`fills_can`, `holds`, `keeps`), `animals` (phase 4's
    to read), its upgrade (`big`) and its `look` (blocks of the atlas's tiles). `Buildings`
    (`core/homestead/`, pure) reads it: cells, door, doorstep (the cell below the door, which must be
    free and stays free), `anchor_of` (the cell the ghost holds it by: its door), `why_not_at`, `refund`.
    **A new building is data and pictures.** The five: Well, Silo, Coop, Barn, Shed; the Big Coop and
    the Big Barn are upgrades.
  - **A plan is a "Build" recipe whose `makes` is a kit** (an item of type `kit`: never stacks, never in
    a chest, never on the item bar; the build bar shows it). One of each: a plan is refused while its kit
    is in the pack, its site is set down or its building stands ("You have one already."), and one short
    of something names what ("You are short of 40 Stone, 10 Wood and 80 Coins.").
  - **Go through `GameState.set_down_kit(area, origin, kit_id)`** (a site today; play calls it only
    through build mode), `move_building()`, `take_up_site()`, `why_not_demolish()` and `demolish()`;
    ask `building_covering(area, cell)`, `doorstep_of()`, `is_built(id)`. **A site stands as its building
    at the next `GameState.start_next_day()`** (any morning; an upgrade too), which says so in
    `GameState.morning_news` and the area says it with the sound `built`. **A test that wants a building
    standing sets its kit down and calls `start_next_day()`.**
  - **In the area** `PlacedBuildings` draws each building flat, as the farmhouse is, with a roof's ridge
    the hero walks behind, fills its cells (all but its door; a site all of them) and makes a
    `BuildingSpot` for what he faces. A standing Well fills the can; the Silo takes the hay he carries
    with a right click (`GameState.put_hay()`, 60 at most; what doesn't fit stays in the pack), and
    each morning an animal its pasture can't feed eats one.
  - **Rooms:** the Coop, the Barn and the Shed have rooms (`coop`, `barn`, `shed`, 11 by 9). The door's
    cell is an `AreaExit` into the room; its doormat leads to the homestead's entry `<id>_door`, on the
    doorstep wherever the building stands, moved with it. A site has neither. **A test that walks into
    a room** stands the building first, then loads the homestead (as `tests/world/rooms_test.gd` does).
  - **Moving** (build mode's hand): lifted from any of its cells, set down where it fits, at once and for
    nothing, with what it holds (hay, the shed's chests and furnace, its upgrade); its own cells are no
    hindrance to it. **Pulling down:** a right click asks, a second pulls it down, only if empty (no hay,
    nothing in the shed's chests or furnace, no animals); half of each material of the plan
    and its upgrade comes back, rounded down, through `give_item()`, and no coins. A site taken up gives
    its kit back whole.
  - **The save is still version 6:** `homestead` gains `buildings`, `hay`, `furnaces` and `chests`, each
    written only when there is something in it. The fixture `tests/fixtures/saves/v6_a_yard_on_the_farm.json`
    was written by the game at the end of phase 2.
  - **Pictures:** atlas rows 28 and 29 (`GreyboxTiles.BUILDING_KINDS`, `SILO_KINDS`) of
    `world/tiles/greybox_tiles.png`; `tools/playtest.gd -- buildings` and `-- built`; capture shots 177 to 191.
  - **Do not** let a building stand the day its kit is set down, sell two of one building, build on a
    doorstep, give coins back for a building pulled down, pull down one that holds anything, or change a
    building's cost, size or unlock without the user's word: each was decided with the plan.

- **The Homestead, phase 4 (2026-11-19; `docs/progress/homestead-plan.md`, TECH_DESIGN §30): animals.**
  - **A kind of animal is a file in `data/animals/`** (`docs/data/animal.schema.json`): `lives_in`
    (`coop`; sheep and cows share the `barn`), `gives` (`egg`, `wool`, `milk`), `every` (1, 3, 2 mornings
    fed and petted), `grazes` (4, 6, 8 cells), `sound` (`cluck`, `bleat`, `low`) and `icon` (its
    picture in Oda's list, `Herd.icon_of()`). `Herd` (`core/homestead/`, pure) reads it. **A new animal is data and pictures.**
  - **The herd** is `GameState.homestead().animals()`, in the order bought; `animal(index)` is
    `{ "kind", "petted", "progress", "ready", "hungry" }`, and an animal's place in the herd is its name
    (none is ever taken away). It lives in its kind's building wherever that stands (4, or 8 upgraded).
    Go through `GameState.buy()` of Oda's ware or `buy_animal(kind, price)`, `pet_animal(index)`,
    `animals_in(id)`. **A test that buys one stands its building first** (a site is no home).
  - **A morning** (`start_next_day()`): each animal in turn eats its grass from its building's pasture
    while there is enough, else one hay from `homestead().hay`, else is hungry today; fed, it is two
    halves of a morning nearer its product if petted the day before, one if not; a product waiting
    stops the next. **A test that wants a product sets the hay or fences a pasture, pets, and calls
    `start_next_day()`.**
  - **A pasture** is `GameState.pasture_of(id)` (`Pasture.reach` from the doorstep): anything standing
    stops it (a gate, a bench or a sapling as a fence does: the user kept this at the review), as do
    buildings, sites, debris and the map's solid cells; ground that reaches the road or a way out is no
    pasture; **the edge of the map closes a pasture as a fence does** (since the vibrant plan's V2: the
    woods that closed the land are gone, and the land runs to the edge); what lies on the grass and the field are crossed and not grazed; the meadow's tall grass is
    grass. `has_pasture(id)`; `pastures()` shares one pasture between doors that open on it. The land as
    it was is `GameState.land_map()`, read from the scene once a run.
  - **In the world:** `AreaController.animals` (`PlacedAnimals`, on the homestead and in the coop's and
    barn's rooms; null elsewhere) shows each `Animal` out in its pasture from 06:00 to 20:00 if its
    building has one, else in its room, on a random cell of its ground each time an area loads. An
    animal fills no cell and walks only among its own cells; build mode holds them still and refuses a
    cell one stands in ("Someone is standing there."). **A right click on the animal he faces
    (`animal_in_front()`) pets it and takes what it has ready**; a full pack leaves it waiting. What is
    ready shows over its head as a small bubble with the thing at half size, pointing down at it (the
    user asked for smaller badges); a hungry one shows three dots. **A test that pets one puts it with
    `animal.motion.position` in the cell he faces**, as `tests/world/animals_test.gd` does.
  - **The products:** the egg and the milk are food (6, 18), wool and cloth materials; the hearth's
    Fried Egg, Omelette and Custard are known from the start (ten dishes from the start, fourteen with
    the four taught); Tilda buys the four; cloth (2 wool) and the Wool Blanket (2 cloth, the furnishing
    `blanket`) are made at the workbench's "Make" tab.
  - **The save is still version 6:** `homestead` gains `"animals"`, written only when there is one. The
    fixture `tests/fixtures/saves/v6_buildings_before_animals.json` was written by the game at the end
    of phase 3.
  - **Pictures and tools:** `animals.png` (the sheep and the cow; the hen is `critters.png`'s chicken; all PixelLab's since its art plan's phase B),
    seven icons, the blanket in `crafted.png`; Oda's stall is the market stall's tiles, re-baked in the
    village at (16..18, 30..31); `tools/playtest.gd -- animals`; capture shots 192 to 203.
  - **Do not** let an animal die, run off, block anyone or use a door, sell one back, give a product the
    pack has no room for, or change a price, a pace or a pasture's grass without the user's word: each
    was decided with the plan.

- **The sword's four attacks (2026-11-29; `docs/progress/attacks-shield-bow-plan.md`, step A; the plan's
  four steps are built and approved, 2026-11-30):** the slash,
  a heavy blow (pressed again as a slash follows through, or within 0.15 s after), a spin (the button
  held through a slash, 0.6 s more, let go) and a lunge (pressed while sprinting). The numbers are in
  `data/rules/attacks.json`, read by `AttackRules` (pure); `AttackInput` (pure) follows the button.
  - **`PlayerController.swing()` is a press of the button,** not "a slash": pressed again in the
    window it makes a heavy blow. **A test that swings twice and wants two slashes waits 0.5 s
    between,** or drives the hero only through `motor.step()`, where no combo runs (the combo and the
    charge are stepped in the controller's `_physics_process()`).
  - **He walks while he swings** (the user's word, 2026-12-03: "the hero cant attack while moving"):
    through a slash, a heavy blow or a spin the keys walk him at walking pace, never sprinting,
    facing the swing (`PlayerAttackState.walks_with_keys()`); a tool's stroke, a shot and a charge
    stand him still, and the lunge keeps its own dash. **The user played both (walking while he swings and with the
    shield up) on 2026-12-04: "it felt good".** **A test that wants him still
    through a sword's attack holds no keys** (`motor.step(Vector2.ZERO, FRAME)`).
  - **A press made in code never charges;** a test that charges holds `attack` or `use_hand` with
    `Input.action_press()` and steps `player._physics_process(FRAME)` (as `tests/world/attacks_test.gd`).
  - `motor.attack()` takes the attack's name and its lunge (`attack_kind()` is "" for a tool or a
    shot); `PlayerMotor.CHARGE` is a state of its own. `energy.json` names `heavy`, `spin`, `lunge`, and
    Combat eases them: **a test that lists the energy costs carries ten.**
  - **Do not** change an attack's numbers without the user's word, or let anything but a slash lead on.
- **The shield (2026-11-29; the attacks plan's step C):** the Wooden Shield (`wooden_shield`, type
  `shield`, carried, never on the item bar) lies in the village's training yard at (5, 29), the flag
  `took_wooden_shield`. **F (the action `block`; a pad's left trigger) holds it up** while he carries
  it: `PlayerMotor.BLOCK`, turning four ways and walking at walking pace (never sprinting; the user's word, 2026-12-03: "also be able to use the shield while walking"); no swing, shot or item. A blow from inside
  the 120 degrees he faces (`BlockRules`, `data/rules/shield.json`) costs no hearts and no drained
  energy, a quarter of its push, `energy.json`'s `block` (2, eased by Combat), and guards 0.3 s
  (`motor.guard_left`). **A test that blocks** adds `wooden_shield`, holds `block` with
  `Input.action_press()` and steps `player._physics_process(FRAME)` (as `tests/world/shield_test.gd`);
  a hit's source is compared with the hero's node, so a test's touch is placed against his hurt box.
  **A test that lists every item carries the shield; the axe icons are the three after the cow,
  then the shield's, then the five Ember icons (ore, bar, pickaxe, hoe, can) are the last.**
  `held_tools.png` ends with the Ember tools' 18 frames after the axes (`HeldTools.LATER_METALS`). `energy.json` names eleven costs.
- **The bow is drawn and loosed (2026-11-29; the attacks plan's step D):** `use_item()` with the bow
  starts the shot, and **the arrow leaves 0.15 s on** (the bow's `draw`; `BowShot`), when the arrow
  and the shot's energy are spent. **A test that shoots and wants the arrow (`last_projectile`, the
  count of arrows, the energy, the sound `arrow`) steps to the loose with `Steps.to_the_loose(area)`**
  first. A hit during the draw spoils the shot and spends nothing.
- **The Cragboar (2026-12-01 to 2026-12-02; `docs/progress/quarry-charger-plan.md`, TECH_DESIGN §5):**
  an enemy of `behaviour: "charger"` (`data/enemies/cragboar.json`; its numbers are the data's
  `"charge"`, read by `ChargerBrain`, pure). It lines up on his row or column, winds up 0.7 s (a "!",
  a shake) and rushes at most 6 cells at 150 px a second. A rush stopped by a wall, a rock or other
  ground dazes it 1.6 s; one that reaches him or runs its length skids.
  - **A blow lands only while it skids or is dazed** (`brain.is_open()`); any other clinks off, with
    no damage. **A test that hits it calls `boar.brain.change_state(ChargerBrain.DAZED)` first** (as
    `tests/world/charger_test.gd`). Its touch takes a heart, but none while it is dazed or skidding.
    A rush taken on the raised shield dazes it (`EventBus.blow_blocked`).
  - **One stands on each of floors 4, 5 and 6:** the node `Cragboar` in `Interactables`, where the
    slime `SlimeDeep` was, at (16, 4), (16, 6) and (17, 8). Those floors have no slime now. **A test
    that wants a floor without it removes `Cragboar`; one that counts a floor's monsters counts it.**
    The floors strengthen its health (9) and its walk, never its rush.
  - It drops iron ore, three stone, a heart or nothing (weights 2, 2, 1, 1).
  - **Its frames are 32x24** (its side is 30 px long), its feet at (16, 23):
    `gameplay/art/cragboar.png`, 13 frames (`Enemy.CRAGBOAR_FRAMES`), picked by
    `Enemy.cragboar_frame()`. The "!", the shake, the sparks while dazed and the clink's star are
    drawn in code over it.
  - Capture: shots 226 to 229, and the films `charger_windup`, `charger_wall`, `charger_dodge`,
    `charger_shield` and `charger_floor4` to `charger_floor6`.
  - **Do not** change its numbers, its drops or where it stands without the user's word, let a blow
    land through its hide, or let the floors' rules strengthen its rush: each was decided with the
    plan.
- **The polish (2026-11-30 to 2026-12-01; `docs/progress/polish-plan.md`, "A and B as built" to "C as
  built"):**
  - **Physics interpolation is on** (`project.godot`, the jitter fix 0): what moves in the physics
    step (the hero, monsters, arrows, bombs) is drawn between its last two places; timing, hits and
    collisions are as they were. **New code keeps the rule:** a node moved in `_process()` sets its
    `physics_interpolation_mode` to off (critters, animals, villagers, push blocks and the mist are),
    and a node put somewhere in one go moves by a `JumpWatch` (`gameplay/effects/jump_watch.gd`) or
    calls `reset_physics_interpolation()`. `GridBody.place()` counts `places`; the hero, monsters,
    the lights and the reflection reset when placed. Tests: `tests/world/smooth_motion_test.gd`.
  - **The HUD follows changes** (`AreaController._follow_hud()`), not worked out again each frame:
    **a test that changes the minute, the pack, the hand or what he faces runs the area a frame
    (`area._process(FRAME)`) before reading the HUD,** as `tests/ui/hud_follow_test.gd` does.
    `_update_hud()` still works everything out at once.
  - **The title reads the first area on a thread** (`TitleScreen.read_ahead()`, `scene_at()`); the
    default `travel` goes in with `change_scene_to_packed(scene_at(path))`.
  - **Breakables and rocks run `_process()` only while a blow shakes them;** their shadows below the
    first row are drawn by one node, `ShadowBatch` (the area's last child). The ground's shading is
    drawn in a batched order (`HeightShading.batched()`), and the ground's details are worked out
    again only where a cell changed (`GroundDetail.update_changed()`).
  - **The look (step D):** the banks of ponds and streams as PixelLab's bank, cut by script
    (`WaterSurface.BANK_SIDE`, `BANK_SOUTH`); a lamp's light at night kept to the lamp, the ground
    round it a dimmer amber (`Ambience.NIGHT_POOL_COLOR`); a building's shadow by its picture's shape
    (`BuildingArt.shadow_of()`); a rise lit inside its north and west edges
    (`HeightShading.rise_edges()`); the corner box without its "Carrying:" and "Item:" lines; the item
    bar half seen while the hero stands under it (`ItemBar.fade_for()`).
  - **The new art (step E):** the placed fence's north-south pieces (four frames at the end of
    `placed.png`) and the maps' fences the same fence (atlas rows 36 and 37); the coop and the barn
    furnished for their animals, each piece in the cell of what it replaced; a back wall of plaster in
    every timber room (`relief.png`, `WallRelief`); chimneys by roof; the canopy in four tiles laid by
    (x + 2y) mod 4.
- **The look over the screen (2026-12-13; `docs/progress/shaders-plan.md`, TECH_DESIGN §14):**
  `ScreenEffects` (`world/areas/screen_effects.gd`, `area.screen_effects`), one 640x360 rectangle
  on canvas layer 1 whose shader reads what the world drew. Its numbers are `data/rules/screen.json`,
  read by `ScreenLook` (`core/art/`, pure, `GameState.screen_look()`), which does the shader's own
  sums for the tests. For show only: nothing in play reads it.
  - **The HUD and build mode's ghost are on canvas layer 2** (they were on 1), above the look.
  - **Settings' "Screen effects: On/Off"** (`SettingsData.SCREEN_EFFECTS`, under `display`; a
    settings file without it reads On) turns it all off at once. The settings list has eight lines.
  - **The vignette:** the corners darken softly, worked once per game pixel; none in a `dark` area.
  - **The grade:** outdoors only (`has_daylight()`), each colour moved by the hour's shift, most in
    the middle tones and never at white or black, so noon's white stays white ("Daylight only");
    none indoors, underground or in the crypt. **A test reads it with `screen_effects.grade()`**
    after `area._process()`.
  - **The glow:** round each GLOW light the area shows, the flame's bright pixels spill one and two
    art pixels onto what is not bright already, in the light's colour, every light alike and never
    with the flicker; worked once per art pixel (two game pixels at the camera's zoom of 2). **A
    light marked `"bloom": false` never glows:** a Bogwisp's (`Enemy.glow_now()`) and the hero's
    Lantern. The emitters are placed again at `RenderingServer.frame_pre_draw`; **a test that wants
    them placed by the camera awaits a frame first** (`screen_effects.shown_emitters`).
  - **In the crypt** there is no vignette or grade; the layer shows only while a torch glows, and
    every glow lies inside a rule's light (a test).
  - **Do not** let the look read or change what play reads (`LightRules`, `holds_at()`), make it
    move (no flicker, drift or pulse), let a Bogwisp's light glow, lay it over the HUD, the title
    or the ending, or change its numbers without the user's word.
