# Tabbyhollow's assets

*Called Hearthvale until 2026-12-04; the village in it keeps that name.*

Every art asset the game ships, where it came from and on what terms, so a release can be checked.
Since 2026-11-19 the art is PNG (`docs/progress/png-art-plan.md`): each PNG is its own source, edited
in Aseprite or replaced. **When you change or replace a picture, change its row here:** who made it
(you, or the tool), when, and, for AI-made art, the tool, your plan or tier, the date, and the tool's
licence terms on that date (a link, and a line quoting what matters: commercial use, attribution).

Until then every row reads: *made in code by Tabbyhollow's own tool, Tabbyhollow's own work*. The tools
painted each picture from ASCII art written for this game (no outside art) and are kept, retired, in
`tools/retired/` and in git history (the last commit that ran them: the switch to PNG, 2026-11-19).

## Art

| File | What it is | Made by | Date | Terms |
|---|---|---|---|---|
| `gameplay/player/player_sheet.png` | the hero, 41 frames x 3 facings, 32x32 | **PixelLab since 2026-11-28** (PixelLab art plan, phase A; P2): the 16 px wanderer `ecd21e1f-...` (`create_character` v3) and its animations (`animate_character` templates, v3 and skeleton-v3), every call in `art/pixellab/prompts.md` (A1 to A15); fitted by a one-off script (aligned to the idle by shape, soles on row 23, column 16; colours onto the master palette). **Hand edits (P14):** blink (the eyes shut to the face's darker tone) and breathe (the head a row lower) by script; the pale blade PixelLab drew in the swing frames taken out (the game draws its own); the green bedroll and a red patch that drifted into some poses turned back to the pack's browns. Until then Ninja Adventure's (farm-look plan, phase E) **Since 2026-11-28, at the user's word after playing ("the main charachter is to small and take the backback of him"; "About 20 px", "Villagers too"):** the hero is a new PixelLab character, `87a821aa-328f-48f0-a5be-c879d020757f` (`create_character` v3 at 24 px: 22 px tall, the same brown hood and blue tunic, no pack; `art/pixellab/prompts.md`, H1), animated as phase A's was (H6 to H17), fitted by the same script; the blade and water drops taken off by script **Since 2026-11-29, at the user's word ("we are making a change this will be the main characther", with their own picture, `art/incoming/hero-cat-reference.png`):** the hero is a grey tabby cat, the PixelLab character `751b6090-84c7-41a0-bc71-64b8cfddc23f` (`create_character` pro with the user's picture as concept art and H1 as style, chosen by the user from four shown as stills; `art/pixellab/prompts.md`, C1 to C4), animated with phase A's words (C5 to C17) and fitted by the same script made for the cat (`cat-hero/fit_cat.py` with the session's notes). **By script (P14):** his green eyes shut for the blink; the blade and the water drops taken off; every frame held to the colours of his own rotations (a template's royal blue), then brightened as the vibrant plan's V1 brightened every picture; from behind, the tail's tip below his feet cut; from behind and from the side one or two rows of the cape taken out, so his ears fit the frame. **Since 2026-11-29 (attacks-shield-bow plan, step B), 36 frames x 3 facings:** eleven columns at the end of each row for the sword's heavy blow, charge, spin and lunge, from four more clips on the same character (`art/pixellab/prompts.md`, S1 to S4), fitted by the same steps (`attacks/fit/fit_attacks.py` with the session's notes); **by script:** the spin's frames mirrored so he turns the blade's way, the same four in every row, and the pinks on the back of his head in its two back views turned to his fur; no blade taken off. **Step C:** two more columns, the shield held up and jolted (S5), the shield drawn by PixelLab in his paws; from behind the jolt is the held frame a row lower, and the shield's edge turned from pink to his leather's brown. **Step D:** three more, the bow drawn, at full draw and loosed (S7), the bow drawn by PixelLab in his paws; from behind the specks where it faded cleared. **Since 2026-12-04, at the user's word ("make him have a backpack and no moving animation of his clothes"; `docs/progress/hero-backpack-plan.md`, Way C):** a backpack and still clothes. **By script:** in the walk, the standing frames, the shield and the bow his cape and scarf are held to the idle's, moved only with his head; a small brown pack cut from the PixelLab state "Backpack" of the same cat (`9beb82f1-01ce-4d5e-9a46-c5f294160920`, `create_character_state`; `art/pixellab/prompts.md`, K2) laid on his back from behind and the side (the spin's four frames by the way each faces); the straps from the front drawn down his jerkin in two lighter browns of the master palette; stray black outline taken away. **The run** (18 frames) drawn again on that state (K4, K5), fitted, its colours held to his own and its cloth held still. **The scarf taken off the same day** (the user: "take the scarf off"): its reds turned to his neck's fur by script | 2026-12-04 | PixelLab: see "PixelLab" below |
| `gameplay/art/held_tools.png` | the tools in his hands | **PixelLab since 2026-11-28** (PixelLab art plan, phase F): the hoe, pickaxe and axe held straight up, the can tipped and seen from the front and from behind, drawn by one `create_1_direction_object` call at 16 px with phase C's icons as style (`art/pixellab/prompts.md`, F1); the side poses and the sprinkler phase C's icons themselves. **By script (P14):** each laid at the new hero's hands for its pose (turned upside down or round for the blow, mirrored for the side row), the copper and iron frames the plain ones with their grey iron in the metals' colours as the icons have it, the flash row from the shape. Until then Ninja Adventure's (farm-look plan, phase E; the axe the icons-axe-bar plan's), the sprinkler `make_sprites.gd`'s **Since 2026-11-28, at the user's word after playing ("the main charachter is to small and take the backback of him"; "About 20 px", "Villagers too"):** re-laid about four rows higher, at the bigger hero's hands **Since the lava cavern plan's step 2 (2026-12-02):** 18 frames at the end, the Ember Hoe, Pickaxe and Watering Can: the plain frames with their grey iron in the ember metal's colours by script, as the icons (`art/pixellab/prompts.md`, "What step 2 used"). | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/sword.png` | the sword in his paw, 64 frames of 48x48 (the Wooden Sword at 32 angles, then the Iron Sword), the grip at (24, 24) | **PixelLab since 2026-12-01** (the sword plan, step 1): the probe's candidates 3 and 10 of one `create_1_direction_object` call (`art/pixellab/prompts.md`, SW1), chosen by the user (D2). **By script (P14):** brought onto the master palette (its first 175 colours), turned to 32 angles at the art's own pixels (Scale2x three times, turned, a vote of the samples in each pixel; the square angles turned exactly), and each angle cleaned by script: pinholes filled, lone specks taken off, the shape's edge made the outline where the turn had left a blade's colour (1 to 4 pixels an angle). No hand edits. The flash row from the shape. `art/pixellab/sword-probe/fit/sword_sheet.py` | 2026-12-01 | PixelLab: see "PixelLab" below |
| `gameplay/art/scrap_blades.png` | the scavenged blades in his paw, 64 frames of 64x64 (the Plough Blade at 32 angles, then the Harrow Pike) over a white flash row, the grip at (32, 32); the Plough Blade's point 18 px from its grip, the Pike's 28 | **PixelLab since 2026-12-23** (the wasteland pivot's N9): two `create_1_direction_object` calls of 64 candidates (W2 at 24 px, candidate 12, the Plough Blade; W1 at 40 px, candidate 1, the Harrow Pike, its pole narrowed by script), each lifted, dusted and snapped onto the palette, then turned to 32 angles and cleaned by script as the swords were (`docs/progress/N9-plan.md`; a working choice) |
| `gameplay/art/held_bows.png` | the Spring Bow in his paws, laid over his own bow through a shot: nine frames of 32x32 (facing down, up and to the side, each drawn, at full draw and loosed) over a white flash row, his feet at (16, 24) as in his own frames | **made by script, 2026-12-23** (the wasteland pivot's N9): the bow's own pixels in the hero's nine bow frames (`player_sheet.png`, PixelLab's), painted again as grey spring steel with a copper wire binding at each tip, in the palette's colours. No PixelLab call; no hero frame changed (a working choice) |
| `gameplay/art/villager.png` | villagers: eight figures, each resting, breathing and blinking | **PixelLab since 2026-11-28** (PixelLab art plan, phase A; P11): one `create_1_direction_object` call of 64 candidates, eight of each villager, the wanderer as style (`art/pixellab/prompts.md`, A9), the best of each picked: candidates 1 (Bram), 9 (Tilda), 16 (Wenna), 24 (Pip), 33 (Rolf), 42 (Oda), 49 (Edda), 57 (Henrik), each at the foot of its 16x32 frame. **Hand edits (P14):** breathing (a breath in: the head a row higher) and blinking (the eyes shut) by script; Tilda was drawn without eyes and has two put in. Until then Ninja Adventure's (farm-look plan, phase D) **Since 2026-11-28, at the user's word after playing ("the main charachter is to small and take the backback of him"; "About 20 px", "Villagers too"):** the eight are drawn again at the new hero's height (H5: one call of 64 at 24 px, the new hero as style; candidates 0, 8, 16, 24, 32, 40, 48, 56), each cut to the 16-wide frame round its middle, breathing and blinking by script; Pip made three rows shorter by script, a child **Since 2026-12-23 (the wasteland pivot's N10, a working choice) three more figures stand at its end, 33 frames in all:** Gleaner Maud, Nell and Liftkeeper Hod, one `create_1_direction_object` call of 64 candidates at 24 px with the eight villagers as style (`art/pixellab/prompts.md`, "Wasteland N10", P1: candidates 16, 32 and 53), lifted, dusted and snapped onto the palette (no colour added), breathing and blinking by script | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/villager_walk.png` | the five villagers who walk about (Pip, Rolf, Oda, Edda, Henrik): walking down, up and to the side, six frames each, and standing facing up and to the side | **PixelLab, 2026-11-29** (wandering villagers plan, W2 and W3): each a `create_character` v3 made from their own front picture in `villager.png` (so their fronts are those pictures), then `animate_character` v3 walks facing south, north and west (`art/pixellab/prompts.md`, W1 to W8 and V1 to V9); facing right is facing left mirrored. Brought onto the master palette by a one-off script, no colour added. **By script (P14):** Pip's every view made his front's 19 rows (as his front was); Rolf's standing side pose is his side walk's third frame (his rotation hardly showed the spear); every frame stood on its last row, a walk's frames on one shared column | 2026-11-29 | PixelLab: see "PixelLab" below |
| `gameplay/art/slime.png` | slime | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): one of 64 creatures drawn by `create_1_direction_object` at 16 px with the wanderer and four villagers as style (`art/pixellab/prompts.md`, B1 to B18), candidate 0 (B1). **Hand edits (P14), by script:** the wide frame three body rows shorter and two columns wider, the hop frame two rows taller and two columns narrower (PixelLab's own hop hardly moved). Until then Ninja Adventure's (farm-look plan, phase D), and before that the user's PixelLab slime (2026-11-23) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/wisp.png` | Bogwisp | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 16, a pale blue flame with eyes; b: a frame of its `animate_object` flicker (B6); **the flare: the same with every colour lifted toward white, by script (P14)**. `Enemy.WISP_COLOR` is its pale core, `d1f6f8`. Until then Ninja Adventure's (farm-look plan, phase D) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/bat.png` | bat | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 12, a violet bat, wings spread (down); rest and up are frames of its `animate_object` flap (B5) (`art/pixellab/prompts.md`, B1 to B18). Until then Ninja Adventure's (farm-look plan, phase D), and before that the user's PixelLab bat (2026-11-23) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/cragboar.png` | the Cragboar, 13 frames of 32x24 (front, back and side, each standing, stepping, winding up and rushing, and dazed) with the white flash row | **PixelLab since 2026-12-01** (the quarry charger plan, step 2): a character made with `create_character` v3 from a front view of `create_1_direction_object` (Q1's 1, its back Q1's 9) (Q3), its walk, wind-up, rush and daze from `animate_character` (Q4 to Q7) (`art/pixellab/prompts.md`, "The Cragboar"). **By script (P14):** the specks round its frames taken off, each stood on its feet, the vibrant plan's change, onto the master palette (no colour added); **two white pixels of dust taken off the side rush by hand in the script**. `art/pixellab/quarry-charger/fit/fit_cragboar.py` | 2026-12-01 | PixelLab: see "PixelLab" below |
| `gameplay/art/goblin.png` | goblin archer | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B2's candidate 53 (a goblin with a bow, drawn at 24 px) made a character with `create_character` v3 from it (B17): front, back and side its south, north and west; drawing the bow two frames of its `animate_character` v3 draw (B18: south frame 0, west frame 3) (`art/pixellab/prompts.md`, B1 to B18). Until then Ninja Adventure's (farm-look plan, phase D) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/warden.png` | the Iron Warden | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B3's candidate 2 (64 drawn at 40 px), stand and step two frames of its `animate_object` stomp (B13), stunned a frame of its slump (B14) (`art/pixellab/prompts.md`, B1 to B18); **the gaze: the stand with its two visor slits lit gold, by script (P14)**. Until then `make_sprites.gd` (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/shade.png` | the Crypt Shade | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B3's candidate 48, a violet hooded wraith; drift_b a frame of its `animate_object` float (B15), bound a frame of its binding with its eyes shut (B16) (`art/pixellab/prompts.md`, B1 to B18). Until then `make_sprites.gd` (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/items.png` | item icons | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): 71 of the 80 icons drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script), the picks in the table of phase C in `prompts.md`; the hen, sheep and cow icons for Oda's list are drawn too (C2). **By script (P14):** the bomb's dim frame the bomb darker; the copper and iron pickaxe, hoe, watering can and axe the plain ones with their grey iron in copper's and a blue steel's colours, the wood and outline as they were (one shape for each tool's three tiers). The axe's three icons are still the last three. Until then Ninja Adventure's (farm-look plan, phase C; the axes and animal icons the icons-axe-bar plan's), with four of `make_sprites.gd`'s **Since 2026-11-29 (attacks-shield-bow plan, step C):** the Wooden Shield's icon at the end, PixelLab's (`create_1_direction_object`, `art/pixellab/prompts.md` S6), brightened and onto the master palette by script **Since the lava cavern plan's step 2 (2026-12-02):** five icons after the shield: Ember Ore and the Ember Bar PixelLab's (`create_1_direction_object`, `art/pixellab/prompts.md` E1, its 3 and 4) onto the master palette by script; the Ember Pickaxe, Hoe and Watering Can the plain ones with their grey iron in seven of the palette's lava reds and oranges by script, matched to E1's own ember tools. | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/soil.png` | the plot's soil | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): bare, bare with pebbles, tilled and watered, each drawn as a square of soil (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 20 to 23). **By script (P14):** PixelLab drew each with a clear rim a pixel wide: its opaque middle repeated to fill the cell, so the plot joins cell to cell. Until then Ninja Adventure's (farm-look plan, phase C) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crops.png` | crops | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a seed mound, a sprout, a withered seedling and each crop growing and ripe, as drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 7 to 19). Until then Ninja Adventure's plants standing in (farm-look plan, phase C) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/forage.png` | forage spots | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the berry bush, the mushrooms, the fallen blossoms, the cattails, the marsh shrub and the bog mushrooms (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 24 to 29), and a patch of moss with cut stalks for both mushrooms picked (C2's 30). **By script (P14):** the berry bush and the marsh shrub lightened (their near-black leaves a leaf green, every green a step lighter) and their berries brightened; picked, the berries turned to the leaves beside them, the cattails' brown heads taken off, and the blossoms left as two small petals. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crystal.png` | crystal switches | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a red, a blue and a white crystal on a stone pedestal (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 21 to 23), each stood on the frame's last row. Until then `make_sprites.gd` (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/dummy.png` | the training dummy | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B2's candidate 41, a straw dummy on a post drawn at 24 px (`art/pixellab/prompts.md`, B1 to B18). Until then `make_sprites.gd` (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/brambles.png` | brambles | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 47 (`art/pixellab/prompts.md`, B1 to B18). **Hand edit (P14), by script:** lightened (each black pixel inside the clump a dark leaf green, every green a step lighter): PixelLab drew it half in black Until then `make_sprites.gd` (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/rocks.png` | rocks, ladder, lift, boulders | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the cave rock, the copper, coal, iron, gold and crystal rocks, the ladder in its hole, the lift's iron gate, the field rock, the boulder and the great mossy boulder, as drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 32 to 42). Until then Ninja Adventure's (farm-look plan, phase B) **Since the lava cavern plan's step 2 (2026-12-02):** the rock of Ember Ore at the end, PixelLab's (`art/pixellab/prompts.md` E1, its 8), onto the master palette by script. | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crafted.png` | furnishings | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the workbench, the stone furnace, the chest, the candle lamp, the striped rug, the sprinkler and the wool blanket (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 51, 52, 61, 56; C3's 58, 27, 57). **By script (P14):** the furnace lit is the cold one with its dark mouth filled with the fire PixelLab drew in its lit furnace (C2's 53), so the two are one shape; the rug, drawn one cell wide, is made two wide by repeating its middle columns and cut in its two halves. Until then Ninja Adventure's, the sprinkler `make_sprites.gd`'s (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/breakables.png` | grass, pots, wood, weeds, bushes, logs | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the tall grass, the cut grass, the pot, the branch, the stump, the weeds, the bush and the log (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 43 to 50). **By script (P14):** the grass, cut grass, weeds and bush lightened (PixelLab drew them nearly black: each near-black pixel inside the clump a leaf green, every green a step lighter), as phase B did for the brambles. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/critters.png` | hens, butterflies | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): the hen B1's candidate 27, pecking and walking frames of its `animate_object` peck and walk (B7, B8), mirrored to face left; the butterflies B1's candidates 34 and 39 (`art/pixellab/prompts.md`, B1 to B18). **Hand edits (P14), by script:** the hen's blink (its eye the feathers' colour); each butterfly closed (its wings folded to the body's four middle columns). Until then the hens Ninja Adventure's (farm-look plan, phase D) and the butterflies `make_sprites.gd`'s | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/animals.png` | sheep, cows | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): the sheep and the cow B2's candidates 7 and 16 (drawn at 24 px), walking and grazing frames of their `animate_object` walk and graze (B9 to B12), mirrored to face left (`art/pixellab/prompts.md`, B1 to B18). **Hand edits (P14), by script:** the blinks (the eyes the face's colour). Until then the cow Ninja Adventure's (farm-look plan, phase D) and the sheep `make_sprites.gd`'s | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/torch.png` | torches | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a stone brazier and two flames (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 24, 62, 63). **By script (P14):** the brazier stood on the frame's last row; lit, each flame stood in its bowl behind its rim. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/placed.png` | things set down on the homestead | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the dirt, stone and wood paths, the wooden and stone floors, a fence section, the gate, the hedge, the bench, the lit lamp post, the three flower beds, each sapling's three ages (each age its own description) and the hand (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 0 to 20 and 60). **By script (P14):** the paths and floors made whole (their opaque middle repeated, the wood path's bluish edge column replaced); the fence's pieces cut from one drawn section (its left post set in the middle, its rails from the post to the east edge, a row of the post's wood above and below it for the north and south joins) and the gate in a north-south run from the same wood, as the pack's fence was cut; the unlit lamp post is the lit one with its yellow panes turned to dark glass, so the two are one shape. Until then Ninja Adventure's, the hand `make_sprites.gd`'s (farm-look plan, phase B) **Since the polish plan's step E (2026-12-01)** four frames at the end, by script from the fence's own wood (the user's "B two rails"): `fence_vn` and `fence_vs`, two thin rails narrower than the post for a run down the screen; `fence_corner`, the post with its cap lit; `gate_ns`, the gate in a north-south run with those rails. The older frames are where they were. | 2026-11-28 | PixelLab: see "PixelLab" below |
| `world/tiles/greybox_tiles.png` | the tile atlas | code: `make_tile_texture.gd`; the two site tiles (row 28) edited by hand, the string and peg taken out (a script, the tool polish); the three flowers and the tuft (row 6) and the closed canopy (row 22): PixelLab (`art/incoming/nature.png`), fitted to size by a script (new-art plan, step 1); the roofs, walls, windows, door and chimney (rows 3, 4, 7, 16 to 18, 20, 30 and 31): redrawn by a script in the colours of PixelLab's `art/incoming/houses.png`, the roof surfaces new patterns, the rest the old shapes recoloured (step 2); the grass (heights 0 to 2), the path, the water, the dungeon stone (floor, walls, pillar, pits, ledges) and the marsh's ground warmed by role, every pixel of an old colour to its new one, in place, by a one-off script (warm-ground plan, step 1; the silo's grey kept); the grass and the solid grass (rows 0 and 8, all heights), the path (row 2), the dungeon floor (4, 4), the ledge (row 10), the marsh's ground and its solid twin (row 23, columns 0 and 1) and the quarry's earth and its solid twin (row 25, columns 0 and 1) given more grain in place: plain pixels turned to each tile's own shades and lights, no new colour, every height the same pattern, seamless (a one-off script, warm-ground plan, step 2). **Since the farm-look plan's phase A (2026-11-25) the ground tiles are Ninja Adventure's,** each in its old place, cut and recoloured by a one-off script: the grass and the solid grass (rows 0 and 8: its flat green, its yellow-green, a blend between; heights 3 to 7 its olive, mud and sands), the path (row 2: its dirt), the stairs (row 1: its steps), the water (row 11 and the tile at (5, 3): its water's colour), the dungeon floor (4, 4) and the ledge (row 10: its dark cobbles, the ledge a step lighter), the quarry's earth and its solid twin (row 25, columns 0 and 1: its darker dirt), the marsh's ground and its solid twin (row 23, columns 0 and 1: its flat grass in its darker green) and the closed canopy (2, 22: the middle of its pine). **Since phase B (2026-11-26) the houses, roofs and walls, the farm's buildings, the floors and ways in, the furniture, the decorations and props, the marsh's and the quarry's pieces are Ninja Adventure's too** (rows 3 to 7, 9, 13 to 21, 23 and 24 but the marsh's ground, 25 and 26 but the quarry's earth, 28 to 33), each in its old place, cut, moved, mirrored and recoloured by a one-off script (the plan's section 12 says from what). The marker rows 12 and 27 are as they were. **PixelLab since 2026-11-28** (PixelLab art plan, phase D; P6): the ground and its own places: the grass and the solid grass (rows 0 and 8; the meadow D1's whole grass tile, quieted by script, the user's "quiet grass"; heights 1 to 7 the same tile toned by script), the path (row 2, D1's path), the stairs (row 1, D3), the ledge (row 10, D3), the dungeon floor, stairway, pit and pit with its far wall (row 4, columns 4 to 7: D3 and D4), the dungeon wall and pillar (row 5, columns 6 and 7: D4), the water (row 11 and (5, 3): D2's water, its three later frames its ripples moved along by script), the lily pad (7, 6: D5), the closed canopy (2, 22: cut from the oak of D6 by script), the marsh's ground, boardwalks and reeds (row 23, columns 0 to 5: D3 and D4), and the quarry's earth, rock wall, its face, outcrop, mine's mouth and ladder (row 25, columns 0 to 6: D3 and D4), each in its old place, brought onto the master palette (`art/pixellab/prompts.md`, D1 to D6; which tile came from which call is its table "What phase D used"). **Since phase E (2026-11-28) the rest of the atlas is PixelLab's too** (but the marker rows 12 and 27): the five roofs (each roof's nine pieces made by script from one surface tile of `create_tiles_pro`: its gable ends' barge boards, ridge cap and eave shadow), the house, chapel and barn walls, windows (their glass painted where `WindowGlow` says) and doors, the floors, rug, doormat and inner wall, the furniture stood on the new floor, the decorations and props, the well, the market stall and the silo in their quarters, the chimney, cross, sign and smoke, the ruined hut, the marsh's and the quarry's props, the site and its timber (`art/pixellab/prompts.md`, E1 to E5, and its table "What phase E used"); the tree marks of row 22 are phase D's trees shrunk by script. All of it is in the master palette **Since the polish plan's step E (2026-12-01)** five rows at the end and six places of row 33 (`art/pixellab/prompts.md`, "The polish plan's step E"): the coop's nest boxes, roost, feeder and sack of grain (row 33) and the barn's hay rack, stall door, milk churn, grain bin, bale and pail, and straw (row 34), PixelLab's (call PE1, its slots 0, 1, 2, 4, 7, 11, 15, 18, 20, 30, 23, 21 and 12, the user's picks) stood on the floor and brought onto the master palette by the nearest colour in Lab (worst 13); the stone and brick chimneys (row 35) drawn by script in the old chimney's shape, in the palette's greys and brick reds (the user's "B drawn" over the probe's slots 12 and 13); the canopy's four tiles (row 35) cut by script from one picture of `scenery.png`'s oak crowns laid overlapping on a lattice of (64, 0) and (32, 16) pixels (the user's "A oak crowns"); the maps' fences (rows 36 and 37), each of the sixteen ways to join put together by script from `placed.png`'s fence frames, as `PlacedArt` puts them. **Since the lava cavern plan's step 1 (2026-12-01)** two rows at the end, the Ember Hollow's (`art/pixellab/prompts.md`, "The lava cavern, its probe and step 1", LC1, and its table "What step 1 used"): the lava (38, 0) PixelLab's, its three other frames it rolled along by script; the basalt floor and its solid twin made by script from PixelLab's basalt colours (a plain colour and a grain: PixelLab's own floor tiles each show a framed square), lifted; the basalt wall, its face, the crust and the ladder PixelLab's, lifted; the ash and the ember seam cut from PixelLab's tiles by script. All in the master palette | 2026-11-28 | Tabbyhollow's own; PixelLab's colours and pictures as above (PixelLab, free plan, made 2026-11-20: see "PixelLab" below); the ground tiles and phase B's tiles CC0: see "Ninja Adventure" below |
| `world/tiles/scenery.png` | tall trees: seven pictures of 48x48 | **PixelLab since 2026-11-28** (PixelLab art plan, phase D; P6): one `create_1_direction_object` call of 16 trees at 48 px, the wanderer, Bram and phase C's saplings, bush and great boulder as style (D6): the broadleaf its candidate 14, the oak 1, the pine 9, the cherries 3 and 10, the willows 5 and 13, each stood with its trunk's foot on (24, 45) by script and brought onto the master palette. Until then Ninja Adventure's (`TilesetNature.png`, farm-look plan, phase A) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/searchables.png` | the things to search: five frames of 16x16 (the old trunk and the same open and empty, the scrap heap and the same picked over, the engine husk) over a white flash row, each filling its one cell | **PixelLab since 2026-12-22** (the wasteland pivot's N4): I1's candidates 44, 45, 49, 50 and 51 (`art/pixellab/prompts.md`, "Wasteland N4"), fitted by `wasteland-n4-scripts/n4_build.py` |
| `world/tiles/watch_engine.png` | the dead watch engine that stands where a map has a standing stone: one picture of 48x48, its foot at (24, 45) | **PixelLab since 2026-12-22** (the wasteland pivot's N3): one `create_1_direction_object` call of 16 things at 48 px (R4), candidate 9, lifted, dusted and snapped onto the palette by script (`docs/progress/N3-plan.md`; a working choice) |
| `world/tiles/hulks.png` | the great hulks of the Ploughlands, dead ironwork taller and wider than a cell: seven frames of 48x48 (`HulkArt.FRAMES`), each standing on row 46 of its frame; no flash row | **PixelLab since 2026-12-22** (the wasteland pivot's N8): seven spare candidates of N3's two calls (R3 13, 14, 24, 25, 31, 36 at 32 px and R4 13 at 48 px), each at its own size, lifted, dusted and snapped onto the palette by script, the water tower's water painted out (`docs/progress/N8-plan.md`; a working choice). No new call. |
| `world/tiles/great_plough.png` | the Great Plough, the Ploughlands' landmark at the old road's end: one picture of 128x72, standing on row 70 | **PixelLab since 2026-12-22** (the wasteland pivot's N8): one `create_1_direction_object` call of 4 candidates at 128 px (P1), candidate 0, lifted, dusted and snapped onto the palette by script (`docs/progress/N8-plan.md`; a working choice) |
| `world/tiles/relief.png` | wall faces and tops, pillar, ridges | **PixelLab since 2026-11-28** (PixelLab art plan, phase E): the faces and tops of the dungeon's stone, the inner walls and the ruin from `create_tiles_pro` (E2), each face 24 tall by script (its own top rows above it, lit along its top, dark at its foot), the inner walls' top the floor's planks in a dark stain; the pillar one of E4's columns; the ridges each roof's cap made by script from its own surface. Until then Ninja Adventure's (farm-look plan, phase B) **Since the polish plan's step E (2026-12-01)** a row at the end (y 112): a room's back wall, plaster under a timber wall plate, the same with a four-paned window, and a timber post, drawn by script on the inner wall's own face in its own colours and the palette's greys for the glass. | 2026-11-28 | PixelLab: see "PixelLab" below |
| `world/tiles/ground_details.png` | small still details on the ground: 26 frames of 16x16, in the order of `art/sheets.json` (ten for grass, six for the path, four for the dungeon floor and the ledge, three for the quarry's earth, three for the marsh) | **PixelLab since 2026-11-28** (PixelLab art plan, phase D; P6): one `create_1_direction_object` call of 64 at 16 px (D5): clover, daisies, buttercups, blades, sunlit and shaded grass, pebbles, a worn spot, the path's pebbles, ruts, sprig, sand, flat stone and specks, cracks, moss and dust on stone, the quarry's grit, crumbs and cracks, the marsh's moss, damp and sprig. **By script (P14):** each with its dark outline, or the square of ground it was drawn on, taken off, shrunk by whole steps to 44 pixels at most in the cell's middle, and brought onto its own ground's colours (the petals the master palette's white and yellow). Until then Ninja Adventure's (farm-look plan, phase A) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `world/tiles/ground_edges.png` | the ground's edges: grass lapping over a path (eight heights, fifteen pieces for the sides and four for corners), the water's bank (the same nineteen), a cliff's face in earth and in cut stone, and the lava's rim (the same nineteen, row 10, since 2026-12-01) | **PixelLab since 2026-11-28** (PixelLab art plan, phase D; P6): **cut by script (P14) from the corner tiles of two pro tilesets** (`create_topdown_tileset`, D1 grass to path and D2 grass to water with a bank): each piece made by quarters, each quarter from the Wang tile of its own two sides moved out toward them, so the grass laps about five pixels over a path and the bank's earth begins on the water's edge; the fringe keeps only the green, toned for each height as the grass; the bank brought to its earth and its foam, never deeper than five pixels, a south bank given a broken line of foam (**the lava's rim, row 10, since the lava cavern plan's step 1 (2026-12-01): cut by script from the edge tiles of LC2, a pro tileset of lava and basalt, three pixels of dark rock and a glowing red line along each side, the south side the north's mirrored, the corners an arc of the north rim made by script; `art/pixellab/prompts.md`, "What step 1 used"**) (**the bank cut again from D2 in its four colours, with
rounder corners, by the polish plan's step D, 2026-12-01**). The faces are the lowest twelve rows of D4's earth bank and D3's cut stone face. Until then Ninja Adventure's (farm-look plan, phase A) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `ui/title/backdrop.png` | the title screen's picture | **PixelLab since 2026-11-28** (PixelLab art plan, phase G; P12): one `create_image_pro` call at 640x360 (G1), today's picture as its layout and a shot of the new village as its style (`art/pixellab/prompts.md`). **By script (P14):** the keep's lit windows painted its own dark (the screen lights the one `TitlePicture.WINDOW` names), fourteen dim stars where `TitlePicture.STARS` says; `TitlePicture`'s window, stars, horizon and cherry feet and `SKY_TOP` moved to the new picture. Until then `make_title.gd`'s (2026-11-12, Tabbyhollow's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `ui/art/ui_parts.png` | the boxes' wooden frame (nine pieces) and the clock's dial | **PixelLab since 2026-11-28** (PixelLab art plan, phase G): the frame drawn by script in the layers of a PixelLab panel (`create_ui_asset`, G2: an outline, two woods, a gold trim, gold corner caps), each corner a gold cap; the dial one of 64 drawn by `create_1_direction_object` at 32 px (G3, its candidate 1). Until then the frame Ninja Adventure's (farm-look plan, phase C) and the dial drawn from PixelLab's `art/incoming/ui.png`. **Brightened with the world by the polish plan's step D (2026-12-01)** | 2026-11-28 | PixelLab: see "PixelLab" below |

The dates are each PNG's last commit before the switch; the PNGs are the ones the tools baked at
the switch (each byte for byte what was in the repo).

## Ninja Adventure

**"Ninja Adventure - Asset Pack"**, by **Pixel-Boy and AAA**
(https://pixel-boy.itch.io/ninja-adventure-asset-pack). The user chose it on 2026-11-25
(`docs/progress/farm-look-plan.md`).

- **Licence: CC0 1.0 Universal** (https://creativecommons.org/publicdomain/zero/1.0/). The pack's
  own `LICENSE.txt` is the text of CC0 1.0, and its `README.md` and its page say: "They are released
  under the Creative Commons Zero (CC0) license. You can use any and all of the assets found in this
  package in your own games, even commercial ones. Attribution is not required but appreciated."
  Read on the page and in the zip on 2026-11-25.
- **Credit:** none is needed. A link to the page is asked for kindly ("Placing a link to this
  itchio page somewhere would be awesome"): the game's credits should name Pixel-Boy and AAA and the
  page.
- **Downloaded:** 2026-11-25, the page's free download ("Ninja Adventure - Asset Pack.zip", the
  pack's update 8 of 2026-03-29; 94,022,790 bytes; SHA-256
  `95a06f4fdcfd1882f061a45ff313b7c905dbe2de1e8512b281d7937df62a7b15`). Nothing was paid and no
  account or details were given.
- **Taken out of the working tree on 2026-11-28** (PixelLab art plan, phase G; P7): nothing the
  game shows is the pack's any more. It is in git history (the last commit with it is the one
  before phase G's). **Until then:** untouched in `art/packs/ninja-adventure/` (Godot ignores `art/`), with its
  `LICENSE.txt`. **Committed without its `Audio` folder** (the user's word, 2026-11-25: "Yes,
  without audio"): 2,046 files, 9.9 MB, byte for byte as downloaded (`.gitattributes` keeps git
  from converting line endings there). The `Audio` folder (188 files, 100.1 MB of the pack's
  109.9 MB) is left out by `.gitignore`: its music and sound are never used, this game makes its
  own. `art/packs/README.md` says so beside the pack.
- **What came from it:** the ground tiles of `world/tiles/greybox_tiles.png` named in its row,
  `world/tiles/scenery.png`, `world/tiles/ground_details.png` and `world/tiles/ground_edges.png`
  (farm-look plan, phase A); and since phase B (2026-11-26) the buildings, interiors and props of
  `greybox_tiles.png`, `world/tiles/relief.png`, and `placed.png` (but the hand), `crafted.png`
  (but the sprinkler), `rocks.png`, `breakables.png`, `forage.png` and `torch.png` in
  `gameplay/art/`. Each was fitted by a script that cuts, moves, mirrors and recolours;
  nothing was generated from it, and nothing was drawn anew in its style. Since phase C (2026-11-26) also `crops.png`, `soil.png`, `items.png` (but four icons) and the frame of `ui/art/ui_parts.png`; since phase D (2026-11-26) the villagers (`villager.png`), the slime, the bat, the Bogwisp, the goblin archer, the hens and the cow (`slime.png`, `bat.png`, `wisp.png`, `goblin.png`, `critters.png` but the butterflies, `animals.png` but the sheep). (The villagers are PixelLab's since phase A of the PixelLab art plan, and the creatures since its phase B, both 2026-11-28.) The ground tiles named above, `scenery.png`, `ground_details.png` and `ground_edges.png` are PixelLab's since its phase D (2026-11-28). The rest of the atlas and `relief.png` are PixelLab's since its phase E (2026-11-28). Since phase E (2026-11-26) the hero (`gameplay/player/player_sheet.png`: its one fully animated character, recoloured in its own colours) and the tools in his hands (`held_tools.png`, but the sprinkler), and the master palette `art/palettes/hearthvale.gpl` is the pack's own `Palette.png`. The Iron Warden and the Crypt Shade are not: the pack's bosses are larger than their frames.

## PixelLab

The four sheets in `art/incoming/` (`nature.png`, `houses.png`, `hero.png`, `ui.png`) were made by the
user with PixelLab (pixellab.ai) on its **free plan**, on **2026-11-20** (the downloads' own names carry
the time). PixelLab's Terms of Service, as they stood on that date (https://www.pixellab.ai/termsofservice,
"Last Updated: 2026-10-30"), make no difference between plans:
- 1.3: "You own the copyrights to your creations, permitting usage for both commercial and non-commercial
  purposes with no need for permission."
- 3.3: the user keeps ownership and may use, modify and distribute the outputs for any purpose but
  training other models, and is responsible for them not infringing anyone's rights.
- 4.1: use must also follow the Open RAIL-M licence (its use restrictions).
- No attribution is asked for.

Two more, `art/incoming/slime.png` and `bat.png`, were made by the user with PixelLab on **2026-11-23**,
at 10:24 and 10:29 (the user's word). The terms above are as they were read on 2026-11-20; they were
not read again for these two. Since 2026-11-26 the game no longer shows them (farm-look plan, phase D, F4: "Replace both"):
the slime and the bat are the art pack's; the user's files are still in `art/incoming/` and the
PixelLab sheets in git history. Since the same day the hero is the art pack's too (phase E): the game no longer shows the
hero redrawn in the look of PixelLab's `hero.png`.

Every PNG that holds PixelLab's pictures, or is drawn in their colours, says so in its row above.

### The PixelLab art plan (since 2026-11-28)

On **2026-11-28** the user decided to replace all of the game's art with PixelLab's
(`docs/progress/pixellab-art-plan.md`, decisions P1 to P14, "Approve as recommended"). The art is
made with the user's own account on the **Pixel Apprentice** plan ($12 a month, 2,000 generations
until 2026-12-28), through PixelLab's MCP tools, by sessions of Claude Code acting for the user.
**PixelLab's Terms of Service were read again on 2026-11-28** (https://www.pixellab.ai/termsofservice,
"Last Updated: 2026-10-30", unchanged from the reading of 2026-11-20 above): the user owns what is
made and may use it commercially with no need for permission (1.3, 3.3); no credit is asked for;
the Open RAIL-M licence's use rules apply (4.1); the outputs may not be used to train other models
(1.2, 3.3); the user is responsible for them not infringing anyone. The game's credits will say
"Art made with PixelLab" though it is not required (P9). Not legal advice: in some countries art
made by an AI may not be protected by copyright at all.

- **Every call** (tool, exact words, settings, cost, result id) is in `art/pixellab/prompts.md`;
  the style pictures are in `art/pixellab/style/`, the raw output under `art/pixellab/<phase>/`
  (Godot ignores `art/`). The style probes of step 1 are `art/pixellab-trial/probes/`.
- **The master palette** (`art/palettes/hearthvale.gpl`, P4) is 48 colours brought down by a script
  from the probes and phase A's people (2026-11-28), 24 more for phase B's creatures after them, and
  32 more for phase C's items and small things after those (104). The pack's 53 are kept as
  `art/palettes/ninja_adventure.gpl` for the held axes' test until phase F.
- **Phase A (2026-11-28):** `player_sheet.png` and `villager.png`, their rows above. 50 generations.
- **Phase B (2026-11-28):** `slime`, `bat`, `wisp`, `goblin`, `warden`, `shade`, `animals`,
  `critters`, `dummy` and `brambles.png`, their rows above. 51 generations. The master palette gains
  24 colours after phase A's 48 (the creatures' violets, pale blues, greens and creams): 72.
- **Phase C (2026-11-28):** `items`, `crops`, `soil`, `forage`, `rocks`, `breakables`, `crafted`,
  `placed`, `crystal` and `torch.png`, their rows above. 30 generations. The master palette gains
  32 colours after the 72 (the food's reds, pinks and yellows, the pale blues of water and ice, the
  soil's and the wood's browns, the plants' greens): 104. The items sheet joins the style pictures (P3) as
  `art/pixellab/style/items.png` (the 80 icons in a row) and `items_grid.png` (ten to a row), for
  the phases after it, once the user approves it.
- **Phase D (2026-11-28):** the ground of `greybox_tiles.png` (its row says which places),
  `ground_edges.png`, `ground_details.png` and `scenery.png`, their rows above. 70 generations: two
  pro tilesets (`create_topdown_tileset`, 15 each; the first shown to the user before the rest was
  made, the user's "quiet grass"), two `create_tiles_pro` calls in style mode and two object calls
  (10 each). The master palette gains 32 colours after the 104 (the ground's greens, the water's
  blues, the stone's greys, the blossoms' pinks): 136. The grass at the heights above the meadow is
  the meadow's tile in another tone, as the pack's was, so it is not in the master palette.
  `GreyboxTiles.GROUND_COLORS` and the water's glint, foam and swell in `WaterSurface` are the new
  ground's.
- **Phase E (2026-11-28):** the rest of `greybox_tiles.png` and `relief.png`, their rows above. 50
  generations: two `create_tiles_pro` calls and three object calls (16, 32 and 48 px), 10 each.
  The master palette gains 32 colours after the 136 (the roofs' reds, slates and straw, the
  plaster's creams, the barn's reds, the furniture's woods): 168. With it no picture of the world
  is the pack's any more; the pack's art left in the game is the tools in his hands (phase F) and
  the boxes' frame (phase G).
- **Phase F (2026-11-28):** `held_tools.png`, its row above. 10 generations (one object call at
  16 px); the rest is phase C's icons, turned and laid at his hands by script. No colour added: the
  master palette stays 168. `art/palettes/ninja_adventure.gpl` is no longer read by any test.
- **Phase G (2026-11-28):** `ui/title/backdrop.png` and `ui/art/ui_parts.png`, their rows above. 45
  generations (the title 25, the panel 10, the dials 10). The colours in code of the boxes
  (`PanelFrame`), the hearts, the energy bar and the item bar's slots are the master palette's
  (the gold and wood the panel's, the hearts' red the heart icon's). **The Ninja Adventure pack and
  `art/palettes/ninja_adventure.gpl` are taken out of the working tree** (P7), kept in git history;
  its `Audio` folder, never in git, is deleted from the disk at the user's word.
  With this phase every picture the game shows is PixelLab's.
- **Brightened (the vibrant plan, V1, 2026-11-29):** at the user's word ("much brighter... vibrant",
  their choice "B vibrant"), every colour of `hearthvale.gpl` was taken to a brighter, richer twin
  by script (OKLab: chroma x1.5, lightness gamma 1.3, olive greens 8 degrees greener), one-to-one
  and in its order, and every PNG above but `ui/art/ui_parts.png` remapped through it (colours
  outside the palette by the same change; the keep's window in the title kept its old dark). Each
  sheet's own `.gpl` was written again. No generation. The HUD (the boxes' frame, the dial, the
  hearts, the energy bar, the item bar's slots) keeps the colours it had: they are the palette's
  colours from before V1. The script is kept with the session's notes (`vibrant/remap_art.py`).
- **The polish plan's step D (2026-12-01, `docs/progress/polish-plan.md`), no generation:**
  - **The bank** (`ground_edges.png`, row 8) cut again by script from PixelLab's own bank, D2
    (`art/pixellab/phase-d/D2/sheet.png`), in its four colours brought onto the master palette as
    it stands (the dark rim `702d1f`, the earths `a1572c` and `7b5033`, the foam `efeada`): as deep
    as D2 draws it on each side (four pixels of earth on a north bank, three on the west and east,
    one dark row on a south bank, then a broken line of foam), the water's inner corners filled a
    pixel or two, and the corner pieces a round ring about the land's corner. `ground_edges.gpl`
    gains `702d1f`.
  - **The HUD** (`ui/art/ui_parts.png`: the boxes' frame and the dial) brightened by V1's change,
    as the world was: each of its 55 colours (none was in the palette) by the change itself, as
    V1 did the colours outside the palette; `ui_parts.gpl` written again. The hearts, the energy
    bar, the item bar's slots, the frame's gold and the dial's hand in code follow (the hearts' and
    bars' colours are the master palette's again).
  - The scripts (`make_bank.py`, `remap_hud.py`, `vivid.py`: V1's change written again and checked
    against V1's own table, 104 of its 168 colours exact and the rest within 6 a channel) are kept
    with the session's notes (`polish-d/`).

- **The cat hero (2026-11-29, `docs/progress/cat-hero-plan.md`):** `player_sheet.png`, its row above. The
  user's own picture `art/incoming/hero-cat-reference.png` (256x256, a grey tabby cat adventurer, brought by
  the user on 2026-11-29 and kept as it came) was uploaded to PixelLab as concept art for the cat; nothing of
  it is in the game as drawn. 45 generations (C1 to C17). The master palette gains 7 colours after the 168
  (a comment line `# cat hero:`: his cape's blues, his nose's and ears' pinks, his eyes' green): 175.
  `PlayerController.HOLD_OFFSET` is (-8, -38), a row higher (his raised paws); `Sword.HAND` and the tools in
  his hands are as they were.

- **The Cragboar's step 2 (2026-12-01, `docs/progress/quarry-charger-plan.md`):** `cragboar.png`,
  its row above. 23 generations (Q1 to Q7; the plan's probe, P1, 10 more). No colour added to the
  master palette.
- **The lava cavern's step 1 (2026-12-01, `docs/progress/lava-cavern-plan.md`):** the Ember
  Hollow's tiles (`greybox_tiles.png` rows 38 and 39) and the lava's rim (`ground_edges.png` row
  10), their rows above. 25 generations (LC1 and LC2; the plan's probe, LP1 and LP2, 11 more). The
  master palette gains 12 colours after the 175 (a comment line `# lava:`: the lava's oranges and
  reds, the rim's near blacks and the basalt's warm greys): 187. `greybox_tiles.gpl` and
  `ground_edges.gpl` gain the colours their new rows use.
- **The lava cavern's step 2 (2026-12-02, `docs/progress/lava-cavern-plan.md`):** five icons of
  `items.png`, the last rock of `rocks.png` and the last 18 frames of `held_tools.png`, their rows
  above. 10 generations (E1). No colour added to the master palette.
- **The hero's backpack (2026-12-04, `docs/progress/hero-backpack-plan.md`):** `player_sheet.png`,
  its row above. 22 generations (K1 to K5; K1 and K3 not used). No colour added to the master
  palette; `player_sheet.gpl` written again (23 colours, the straps' two browns among them).
- **The dust look (the wasteland pivot's N2, 2026-12-16, `docs/progress/N2-plan.md`): look B of
  N1's stills, a working choice, not the user's approval.** 10 generations (W5,
  `art/pixellab/prompts.md` "Wasteland N2"); the rest N1's pieces (W1, W4) and recolour by a
  script kept with the session's notes (`wasteland-n2-scripts/n2_build.py`). Every row above is
  as it says, and then:
  - **The palette, remapped as one a second time:** every one of the 187 colours of
    `hearthvale.gpl` was taken to a dustier twin, one-to-one and in its order (OKLab: chroma x0.60,
    the darks lifted by 0.035 of what is above them, a warm cast in the middle tones: +0.010 on
    the red-green axis and +0.030 on the blue-yellow at mid lightness, none at black or white;
    a colour that fell outside the screen's range was made less rich, never clipped), and **every
    PNG above but `ui/art/ui_parts.png`** remapped through it (colours outside the palette, the
    title's painting among them, by the same change). Each sheet's own `.gpl` was written again.
    This sets aside "the colours already there never change" as the vibrant plan did, here as a
    working choice.
  - **62 colours added after a `# wasteland:` line** (249): the dry ground and its fringe's lip
    (4), the old road (4), the murky water (2), the drying marsh (5), dead scrub (1), what grows
    kept green (26) and the hero kept clear of the dust (20). **11 more after a `# hud:` line**
    (260): the palette's colours as they were before the remap that the HUD draws in code (the
    hearts, the energy bar, the item bar's slots), kept so the HUD did not change.
  - **`world/tiles/greybox_tiles.png`:** the ground at every height (rows 0 and 8) is N1's W1
    tile 14, dry earth in three colours (plain `dbae76`); the path (row 2) is W5 tile 0, an old
    road of packed grey-brown earth and flat stones (plain `9c8468`); the tree, rock and fence of
    row 3 stand on the new ground; the three flowers and the tuft (row 6) are N1's W4 21, 23, 22
    and 2 (a dead bush, tall dry grass, a thorn bush, a withered tuft); the water (row 3's and
    row 11's four frames) is the old water made low and murky by script, its movement kept; the
    marsh's ground, reeds, cattails and moss (rows 23 and 24) half withered and the lily pads
    withered, by script. **The vegetable patch (row 6) was remapped gently and is still green.**
    Everything else in the atlas (houses, walls, floors, props, the quarry, the lava) only went
    through the palette's remap: N3's to redraw.
  - **`world/tiles/ground_edges.png`:** the fringe (rows 0 to 7) refilled with the new ground's
    pixels, its marks one darker lip; the bank and the lava's rim through the remap (the bank's
    four colours are now `6f3a1f`, `9d6236`, `7f5733`, `f1eadc`); no shape changed.
  - **`world/tiles/ground_details.png`:** frames 0 to 9 are N1's W4 pieces 3, 43, 0, 48, 1, 40,
    7, 4, 5 and 8, **renamed with their pictures** (`hairline`, `forked_crack`, `dry_tuft`,
    `sprout`, `straw`, `dead_tuft`, `dust_specks`, `crack_net`, `pebbles`, `bolt`), each snapped
    to the ground's own colours, the two cracks brought 35% toward the ground; the sprout is
    green. Frames 10 to 15 (the path's) recoloured toward the new road; the rest through the remap.
  - **Kept green (remapped gently: chroma x0.86, a third of the lift and the cast):**
    `gameplay/art/crops.png`, `world/tiles/scenery.png` (the trees saplings grow into), the hedge,
    the three flower beds and the saplings of `placed.png`.
  - **Withered by script:** the tall grass, the cut grass, the weeds and the bush of
    `breakables.png`.
  - **`gameplay/player/player_sheet.png`:** remapped gently, as what grows is, so the grey cat and
    his blue cape stay clear of the dust; no pixel moved.
  - **`ui/title/backdrop.png`:** through the remap with everything else (a dusty dusk; the keep's
    window kept its old dark); a new title picture is N3's.
  - **Not touched:** `ui/art/ui_parts.png` and what the HUD draws in code.
- **Ruins (the wasteland pivot's N3, 2026-12-22, `docs/progress/N3-plan.md`): a working choice,
  not the user's approval.** 90 generations (R1 to R5, the title made twice: 25 for a picture not used; `art/pixellab/prompts.md` "Wasteland N3",
  which says which candidate became which tile or frame); the rest N1's pieces (W2, W4) and work
  by a script kept with the session's notes (`wasteland-n3-scripts/n3_build.py`, `n3_title.py`).
  Raw output in `art/pixellab/wasteland-n3/`. Each PixelLab piece was lifted and dusted as N2's
  were, then snapped to the nearest palette colour that is not a green. Every row above is as it
  says, and then:
  - **`world/tiles/greybox_tiles.png`** (117 cells, each in its place): the roofs worn and
    patched by script (the plate from N1's W2 14, the boards from W2 15, the green roof's strip
    from R1 9); the houses' stone wall W2 13, its window the same with the old frame and glass put
    back, the door W2 12; the upper floor R1 0 and 1 (the old glass put back); the chapel R1 2 to
    4; the barn R1 5 to 7 (the loft's old panes put back) and the site's timber R1 14; the rooms'
    floor, rug, mat and inner wall R1 10 to 13; the furniture, the outdoor props, the shop's sign
    and the Decor layer's rusted bits from R2; the well and the silo from R3; the market stall
    from R4. What the coop and the barn hold is PixelLab's of the polish plan's step E still,
    lifted off the old floor by script and laid on the new.
  - **`world/tiles/relief.png`:** the timber room's plaster stained and cracked by script.
  - **`world/tiles/watch_engine.png`** (new; 48x48, the foot at (24, 45)): the dead watch engine,
    R4 candidate 9. `Scenery` stands it where a map has a standing stone.
  - **`gameplay/art/breakables.png`:** the pot, the branch, the stump, the bush and the log from
    R2, the weeds N1's W4 21. **`gameplay/art/rocks.png`** frames 8 to 10 from R2. The flash rows
    made again from the new shapes.
  - **`ui/title/backdrop.png`:** R5, one `create_image_pro` call at 640x360 with the old title as
    its style picture; lifted and dusted, not snapped (53 colours of its own before, its own
    still); the top two rows made one colour, the keep's window painted dark where the screen
    lights it, the one tree's blossom kept bright.
  - **The master palette:** one colour, `241e19`, after a `# ruins:` line (261). The `.gpl` of
    each changed sheet written again.
  - **Not touched:** the chimneys, the cross, the fences, the marsh's and the ruin's tiles,
    `placed.png`, `crafted.png`, the people, the monsters, the items, the hero, the HUD.
- **Thirst and scarcity (the wasteland pivot's N4, 2026-12-22, `docs/progress/N4-plan.md`): a
  working choice, not the user's approval.** 10 generations (I1: 64 small things at 16 px, the
  game's own icons as its style pictures; `art/pixellab/prompts.md` "Wasteland N4", which says
  which candidate became which frame); the rest work by a script kept with the
  session's notes (`wasteland-n4-scripts/n4_build.py`). Raw output in `art/pixellab/wasteland-n4/`.
  Every row above is as it says, and then:
  - **`gameplay/art/items.png`** (92 frames now): six icons at its end, after the Ember five:
    the Flask (I1 6), Sweet Water (I1 8, remapped gently so it stays blue), Ditch Water (I1 16),
    Scrap (I1 26), Engine Wire (I1 33) and Lamp Glass (I1 40). **Frame 6, the coin, repainted in
    its place** as the chit, a square stamped brass token (I1 58). The flash row made again for
    those seven.
  - **`gameplay/art/searchables.png`** (new; its row is above).
  - **The master palette:** six colours (the waters' blues and the glass's pale tones) after a
    `# scavenge:` line (267). `items.gpl` written again; `searchables.gpl` new.
  - **Sounds, made in code** (`tools/audio/make_audio.gd`): `drink` and `search`.
  - **Drawn in code:** the thirst bar and its drop; a searchable's glint and its duller tint once
    searched.
  - **Not touched:** every other picture.
- **People and monsters (the wasteland pivot's N5, 2026-12-22, `docs/progress/N5-plan.md`): a
  working choice, not the user's approval.** 90 generations: six calls of 64 candidates (M1 the
  small creatures at 16 px, V1 the people at 16 px, **the wrong size and not used**, M2 at 24 px,
  M3 the Vigil and the Pall at 40 px, V2 the people at 24 px, M4 the Ram Engine at 32 px), six
  characters made from a picked candidate each (the five people who walk, and the Breaker) and
  their clips (`art/pixellab/prompts.md` "Wasteland N5", which says which candidate became which
  frame and every edit by script); fitted by scripts kept with the session's notes
  (`wasteland-n5-scripts/n5_build.py`, `n5_people.py`, `n5_lib.py`). Raw output in
  `art/pixellab/wasteland-n5/`. **Each row above names the picture as it was until N5; since N5:**
  - **`gameplay/art/slime.png`** is the Tamper (M1 1 and 11; the wide frame squashed by script).
  - **`gameplay/art/bat.png`** is the Lampmoth (M1 21 and 13; the up frame's wings sheared up by
    script).
  - **`gameplay/art/wisp.png`** is the Straylight (M1 61, 62 and 36, remapped gently so it stays
    blue). `Enemy.WISP_COLOR` is still a colour of its core.
  - **`gameplay/art/goblin.png`** is the Breaker (a `create_character` v3 from M2 1: its south,
    north and west; M2 15 and a frame of its draw clip for the bow drawn; narrowed to the 16 px
    frame by script).
  - **`gameplay/art/cragboar.png`** is the Ram Engine (M4 54, 48, 56, 57, 0, 28, 17, 36 and 60; the
    steps and wind-ups of its front and back are the stand bobbed and sunk a row by script, its
    lamp brightened). Its side is 22 to 26 px long.
  - **`gameplay/art/warden.png`** is the Iron Vigil (M3 0, 25, 20 and 30).
  - **`gameplay/art/shade.png`** is the Crypt Pall (M3 40, 43 and 60).
  - **`gameplay/art/villager.png`**: the same eight people in the holdout's clothes (V2 0, 11, 22,
    27, 34, 46, 48 and 60; breathing and blinking by script, as phase A's were; Pip three rows
    shorter by script).
  - **`gameplay/art/villager_walk.png`**: the five who walk, each a `create_character` v3 from
    their new front and its `animate_character` walk south, north and west (one clip each of Pip's
    and Rolf's drawn twice).
  - **`world/tiles/greybox_tiles.png`**, atlas cell (7, 9), new: the dead lamp post, made by script
    from the lit post's own tile (no PixelLab).
  - **The master palette:** nine colours (the Straylight's five blues, two mauves of a dress on
    `villager.png`, two dark blues of the walkers' clothes) after a `# creatures:` line (276). `slime.gpl`, `bat.gpl`,
    `wisp.gpl`, `goblin.gpl`, `warden.gpl`, `shade.gpl` and `villager.gpl` written again.
  - **Drawn in code, as before:** the Vigil's gaze (`Boss.EYE_AT`, moved to its lamp glass), the
    Ram Engine's "!", shake, sparks and clink, a Straylight's rise and fade.
  - **Not touched:** every other picture; the item icons (the Stray Ember keeps the wisp ember's).
- **Zones, part one (the wasteland pivot's N6, 2026-12-22, `docs/progress/N6-plan.md`): a working
  choice, not the user's approval.** 10 generations (Z1: 64 small things at 16 px, N4's eight style
  pictures; `art/pixellab/prompts.md` "Wasteland N6", which says which candidate became which
  frame and every edit by script); fitted by a script kept with the session's notes
  (`wasteland-n6-scripts/n6_build.py`). Raw output in `art/pixellab/wasteland-n6/`. Every row above
  is as it says, and then:
  - **`gameplay/art/items.png`** (94 frames now): two icons at its end, after N4's six: the Shovel
    (Z1 56) and Clay (Z1 1). The flash row made for the two.
  - **`gameplay/art/soil.png`** (6 frames now): dug earth at its end, `dug` (Z1 10) and `dug_b`
    (Z1 13), each made to fill its cell by script.
  - **`gameplay/art/held_tools.png`** (99 frames now): the shovel's six at its end, after the Ember
    tools (Z1 25 upright, turned over by script where it is raised; Z1 56 for the side), each laid
    where the plain hoe lies in the same pose. The flash row made for the six.
  - **`world/tiles/greybox_tiles.png`**, atlas cell (7, 27), new: the marker of old timber, painted
    by script (no PixelLab); a marker is never seen in play.
  - **The master palette: unchanged** (276): every new pixel snapped onto a colour already there.
    `items.gpl`, `soil.gpl` and `held_tools.gpl` written again.
- **Zones, part two (the wasteland pivot's N7, 2026-12-22, `docs/progress/N7-plan.md`): a working
  choice, not the user's approval.** 10 generations (C1: 64 small things at 16 px, N4's eight style
  pictures; `art/pixellab/prompts.md` "Wasteland N7", which says which candidate became which
  frame and every edit by script); fitted by a script kept with the session's notes
  (`wasteland-n7-scripts/n7_build.py`). Raw output in `art/pixellab/wasteland-n7/`. Every row above
  is as it says, and then:
  - **`gameplay/art/placed.png`** (42 frames now): thirteen at its end, after the 29 (none moved):
    the Clay Wall (C1 0) and the Plate Wall (C1 17), four frames each, built by script from the
    candidate's rows (the block, its join east, its join north, its top where a wall stands
    south); the Plank Door (C1 20), three (the door, its posts carried to a wall, and the door
    seen from above in a run north and south, drawn by script from the door's colours); the Field
    Chest (C1 31); the Watch Fire (C1 39), one picture. The flash row made for the thirteen.
  - **The master palette: 278 colours.** Two joined it under `# camp:`, before `# hud:`: `4d1a02`
    (charred brown) and `ef8924` (the flame's orange). `placed.gpl` written again.
  - **Drawn in code, as before:** the soft shadow under each thing (since N7 by one node for all:
    `PlacedShadows`), the fire's light (`AreaLighting`, breathing as the game's torches do) and
    the glow round its flame (`ScreenEffects`).
  - **No new picture, by choice:** no icon in `items.png` (a placeable's frame is its icon); the
    chest's lists and the fire's conversation are the game's own boxes.
- **The Ploughlands (the wasteland pivot's N8, 2026-12-22, `docs/progress/N8-plan.md`): a working
  choice, not the user's approval.** 10 generations (P1: four candidates of one great plough at
  128 px, a style picture made of eight of N3's raw pieces; `art/pixellab/prompts.md` "Wasteland
  N8", which says which candidate became which picture and every edit by script); fitted by a
  script kept with the session's notes (`wasteland-n8-scripts/n8_build.py`). Raw output in
  `art/pixellab/wasteland-n8/`. Every row above is as it says, and then:
  - **`world/tiles/hulks.png`** (new; seven frames of 48x48): the digging wheel, the great gear,
    the split boiler, the crane, the water tower, the tank and the stack boiler, each one of N3's
    spare candidates (paid for then, never used), at its own size, stood on row 46 of its frame. The
    water tower's blue water painted as an empty dark tank by script.
  - **`world/tiles/great_plough.png`** (new; 128x72): P1's candidate 0.
  - **The master palette: unchanged** (278): every new pixel snapped onto a colour already there,
    never onto a green.
  - **No new tile and no new icon:** the map is built of the tiles the countryside has (the dry
    ground, the packed road, low water, ruin walls, fences, dead lamp posts, crates, casks); its
    fallen huts are the marsh's; its trunks, husks and heaps are N4's; a hulk that is searched is
    the hulk's own picture; the dead watch engines are N3's.
  - **Drawn in code:** nothing new. A hulk casts no drawn shadow (its picture has its own dark
    foot).
  - **`art/sheets.json` lists 37 PNGs** (the 35, then `hulks.png` and `great_plough.png` after
    `watch_engine.png`).
  - **No new picture:** dead scrub, thorn, rubble and old timber are the homestead's weeds, bush,
    pale rubble (`rocks.png` frame 8) and fallen log, as N3 drew them; the six new scrap heaps are
    N4's heap.
  - **Drawn in code:** dug earth's thin rim (`DugEarth.RIM`, the dug tiles' own darkest brown).
  - **Not touched:** every other picture.
- **The scavenged weapons (the wasteland pivot's N9, 2026-12-23, `docs/progress/N9-plan.md`): a
  working choice, not the user's approval.** 35 generations in three calls (W1: 64 upright pikes
  at 40 px; W2: 64 upright plough blades at 24 px; W3: 64 item icons at 16 px;
  `art/pixellab/prompts.md` "Wasteland N9", which says which candidate became which picture and
  every edit by script); fitted by a script kept with the session's notes
  (`wasteland-n9-scripts/n9_build.py`). Raw output in `art/pixellab/wasteland-n9/`. Every row
  above is as it says, and then:
  - **`gameplay/art/scrap_blades.png`** (new; 64 frames of 64x64): the Plough Blade (W2 12) and
    the Harrow Pike (W1 1), each at 32 angles. A frame of the swords' 48x48 holds a blade of 23 px
    at the most, so the longer blades have a sheet and a frame size of their own.
  - **`gameplay/art/held_bows.png`** (new; nine frames of 32x32): the Spring Bow over his own
    bow, made by script from his own frames. No call.
  - **`gameplay/art/items.png`: four icons at its end** (frames 94 to 97; 98 icons now): the
    Plough Blade and the Harrow Pike (each the weapon's own picture made small by script), the
    Spring Bow (W3 0) and the Shard Arrows (W3 21).
  - **The master palette: unchanged** (278): every new pixel snapped onto a colour already there
    (none farther than 0.037 in OKLab).
  - **Drawn in code:** a Shard Arrow in flight (`Arrow.LOOKS`: the plain arrow's shaft with a
    wider pale head and grey fletching).
  - **`art/sheets.json` lists 39 PNGs** (the 37, then `scrap_blades.png` and `held_bows.png`
    after `sword.png`).
  - **Not touched:** `sword.png`, the hero's own frames, and every other picture.

## Music

**Since the wasteland pivot's N11 (2026-12-23) seven tunes are Tabbyhollow's own,** made in code by
`tools/audio/make_audio.gd` and played whether the pack below is there or not: `title`, `village`,
`homestead`, `homestead_night`, `countryside`, `ploughlands` and `night` (`audio/music/<id>.wav`).
Nobody has heard them yet but as numbers. **The pack below still plays** in the marsh, the quarry,
the dungeons, both boss fights and the ending, so its credit stays; its tracks for the seven are kept
in `data/rules/music.json`, and taking `"plays": "baked"` off a line gives that place its pack tune back.

The rest of the music is **"16-Bit Fantasy & Adventure" by Marllon Silva (xDeviruchi)**, 2025
(https://xdeviruchi.itch.io/16-bit-fantasy-adventure-music-pack), downloaded by the user on 2026-12-01
at a price of their choosing ("Name your own price"; the author: free, $10 a suggestion), as
`xDeviruchi - 16 bit Fantasy & Adventure (2025).zip` (565 MB). The music plan:
`docs/progress/music-pack-plan.md`. **The files are not in git** (`.gitignore`: `audio/music/xdeviruchi/`):
they are on the user's computer only, and a copy of the project without them plays the baked tunes.

**Terms** (the pack's "DOCUMENTATION & LICENSE.pdf", section 2, read 2026-12-01): a non-exclusive,
individual, non-transferable licence; use in commercial and non-commercial games allowed, the music
embedded and distributed as part of the finished game, "provided that the music is not sold, distributed,
or accessed separately from the project itself"; minor edits only (looping, fading, trimming, volume); **no
redistribution** ("may not be redistributed, shared, uploaded, or resold"), no soundtrack release, no AI
training or data use, no claiming authorship. **Credit** where credits are present or reasonably possible:
"Music by Marllon Silva (xDeviruchi)", with a link to https://www.youtube.com/xdeviruchi where possible.
The game shows the line on the title screen and the ending screen.

| File (in `audio/music/xdeviruchi/`, from the zip's `Loopable + one shots/ogg/`) | Tunes | Edits |
|---|---|---|
| `02 - Title Theme.ogg` | `title` *(not played since N11)* | played whole and again (the pack's table: not loopable); gain +1.3 dB |
| `03 - Definitely Our Town.ogg` | `village` *(not played since N11)* | looped from 23.106 s; +1.0 dB |
| `04 - Silent Forest.ogg` | `night`, `homestead_night` *(not played since N11)* | looped whole; -1.5 dB, -4.0 dB |
| `10 - Lost Shrine.ogg` | `dungeon` | looped whole; +1.0 dB |
| `12 - Frozen Abyss.ogg` | `mine` | looped whole; -1.9 dB |
| `13 - Decisive Battle 1 - Don't Be Afraid.ogg` | `boss` | looped from 0.167 s; -1.3 dB |
| `14 - Tales of Firelight Town.ogg` | `homestead` *(not played since N11)* | looped from 2.675 s; -1.0 dB |
| `16 - The Calm Before The Storm.ogg` | `marsh` | looped from 2.438 s; -1.3 dB |
| `19 - Where The Winds Roam.ogg` | `countryside`, `ploughlands` *(not played since N11)* | looped from 0.639 s; +2.8 dB |
| `21 - Final Battle - For Love.ogg` | `final_boss` (the Crypt Shade) | looped from 36.416 s; -1.5 dB |
| `22 - The Final of The Fantasy.ogg` | `ending` | looped from 5.337 s; +1.1 dB |

The files are as they came; the loop and the gain are set as the game plays them
(`data/rules/music.json`), never written into the files.

## Made in code, and still made in code

| Asset | Made by | Terms |
|---|---|---|
| `ui/font/hearth_font.tres`, `ui/font/hearth_heading.tres`, `ui/theme.tres` | `tools/art/make_font.gd` | Tabbyhollow's own |
| `audio/sfx/*.wav`, `audio/music/*.wav` (the wasteland's seven tunes, and those played where the pack's files are missing) | `tools/audio/make_audio.gd` | Tabbyhollow's own |
| shadows, bursts, lights, water, mist, the hearts, the energy bar, the item bar's slots, the dial's hand and the rest drawn at runtime (since step 4 of the new art, in the colours of PixelLab's UI sheet; since the farm-look plan's phase A the water's glints, foam and swell were in Ninja Adventure's water colours, and since the PixelLab art plan's phase D in PixelLab's water's, and the grass's fringe, the bank and the cliff faces are no longer drawn in code: they are `world/tiles/ground_edges.png`) | the game's code | Tabbyhollow's own |

## Outside code

| What | Licence |
|---|---|
| gdUnit4 (`addons/gdUnit4/`, tests only, not shipped) | MIT |
| Godot Engine | MIT |

## The old city (step 1, 2026-12-28; `docs/progress/old-city-plan.md`)
Every picture from **PixelLab** (`art/pixellab/old-city/T1`, `O1`, `O2`; the calls and which piece became
what: `art/pixellab/prompts.md`, "The old city"), fitted by script onto the palette, which gained 15
colours (`# old city:`, 293 in all).
- **`world/tiles/greybox_tiles.png`**, now 128 by 704: the houses' roofs, walls, windows, doors and
  chimneys, the chapel, the road, the well, the lamps, the fences, the crate, keg, bale, logs and bucket,
  the rooms' floor, rug and most of their furniture, each in its place. **Rows 40 to 43 are new:** the
  house wall, window, door, chimney, well, clay roof and slate roof as they were before, for the coop,
  the barn, the shed and the well on the farm.
- **`world/tiles/relief.png`**, now 96 by 192: the back parapet's coping for the three flat roofs and the
  papered back wall; below them the plaster back wall and the clay's and the slate's ridges as they were.
