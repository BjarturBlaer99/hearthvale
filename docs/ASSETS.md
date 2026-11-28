# Hearthvale's assets

Every art asset the game ships, where it came from and on what terms, so a release can be checked.
Since 2026-11-19 the art is PNG (`docs/progress/png-art-plan.md`): each PNG is its own source, edited
in Aseprite or replaced. **When you change or replace a picture, change its row here:** who made it
(you, or the tool), when, and, for AI-made art, the tool, your plan or tier, the date, and the tool's
licence terms on that date (a link, and a line quoting what matters: commercial use, attribution).

Until then every row reads: *made in code by Hearthvale's own tool, Hearthvale's own work*. The tools
painted each picture from ASCII art written for this game (no outside art) and are kept, retired, in
`tools/retired/` and in git history (the last commit that ran them: the switch to PNG, 2026-11-19).

## Art

| File | What it is | Made by | Date | Terms |
|---|---|---|---|---|
| `gameplay/player/player_sheet.png` | the hero, 25 frames x 3 facings, 32x32 | **PixelLab since 2026-11-28** (PixelLab art plan, phase A; P2): the 16 px wanderer `ecd21e1f-...` (`create_character` v3) and its animations (`animate_character` templates, v3 and skeleton-v3), every call in `art/pixellab/prompts.md` (A1 to A15); fitted by a one-off script (aligned to the idle by shape, soles on row 23, column 16; colours onto the master palette). **Hand edits (P14):** blink (the eyes shut to the face's darker tone) and breathe (the head a row lower) by script; the pale blade PixelLab drew in the swing frames taken out (the game draws its own); the green bedroll and a red patch that drifted into some poses turned back to the pack's browns. Until then Ninja Adventure's (farm-look plan, phase E) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/held_tools.png` | the tools in his hands | **Ninja Adventure since 2026-11-26** (farm-look plan, phase E): the pickaxe its pickaxe layer (`Actor/CharacterAnimated/Weapon/Pickaxe.png`), raised and struck; the hoe the same with one arm of its head cut away; the can its watering can (`Items/Tool/WateringCan.png`) held at his side or before him; copper and iron in its bars' colours (phase C's recolouring), by a one-off script. **The sprinkler is still `make_sprites.gd`'s** (Hearthvale's own, 2026-11-19), lowered to the short hero's hands; **the axe since 2026-11-26** (icons-axe-bar plan, step A1): eighteen frames at the end, its axe layer (`Actor/CharacterAnimated/Weapon/Axe.png`) cut in the pickaxe's own windows (two of them moved a pixel along the flat handle, so the blade's tip stays in the frame), plain, copper and iron, by a one-off script | 2026-11-26 | CC0 (the sprinkler Hearthvale's own): see "Ninja Adventure" below |
| `gameplay/art/villager.png` | villagers: eight figures, each resting, breathing and blinking | **PixelLab since 2026-11-28** (PixelLab art plan, phase A; P11): one `create_1_direction_object` call of 64 candidates, eight of each villager, the wanderer as style (`art/pixellab/prompts.md`, A9), the best of each picked: candidates 1 (Bram), 9 (Tilda), 16 (Wenna), 24 (Pip), 33 (Rolf), 42 (Oda), 49 (Edda), 57 (Henrik), each at the foot of its 16x32 frame. **Hand edits (P14):** breathing (a breath in: the head a row higher) and blinking (the eyes shut) by script; Tilda was drawn without eyes and has two put in. Until then Ninja Adventure's (farm-look plan, phase D) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/slime.png` | slime | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): one of 64 creatures drawn by `create_1_direction_object` at 16 px with the wanderer and four villagers as style (`art/pixellab/prompts.md`, B1 to B18), candidate 0 (B1). **Hand edits (P14), by script:** the wide frame three body rows shorter and two columns wider, the hop frame two rows taller and two columns narrower (PixelLab's own hop hardly moved). Until then Ninja Adventure's (farm-look plan, phase D), and before that the user's PixelLab slime (2026-11-23) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/wisp.png` | Bogwisp | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 16, a pale blue flame with eyes; b: a frame of its `animate_object` flicker (B6); **the flare: the same with every colour lifted toward white, by script (P14)**. `Enemy.WISP_COLOR` is its pale core, `d1f6f8`. Until then Ninja Adventure's (farm-look plan, phase D) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/bat.png` | bat | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 12, a violet bat, wings spread (down); rest and up are frames of its `animate_object` flap (B5) (`art/pixellab/prompts.md`, B1 to B18). Until then Ninja Adventure's (farm-look plan, phase D), and before that the user's PixelLab bat (2026-11-23) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/goblin.png` | goblin archer | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B2's candidate 53 (a goblin with a bow, drawn at 24 px) made a character with `create_character` v3 from it (B17): front, back and side its south, north and west; drawing the bow two frames of its `animate_character` v3 draw (B18: south frame 0, west frame 3) (`art/pixellab/prompts.md`, B1 to B18). Until then Ninja Adventure's (farm-look plan, phase D) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/warden.png` | the Iron Warden | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B3's candidate 2 (64 drawn at 40 px), stand and step two frames of its `animate_object` stomp (B13), stunned a frame of its slump (B14) (`art/pixellab/prompts.md`, B1 to B18); **the gaze: the stand with its two visor slits lit gold, by script (P14)**. Until then `make_sprites.gd` (2026-11-12, Hearthvale's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/shade.png` | the Crypt Shade | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B3's candidate 48, a violet hooded wraith; drift_b a frame of its `animate_object` float (B15), bound a frame of its binding with its eyes shut (B16) (`art/pixellab/prompts.md`, B1 to B18). Until then `make_sprites.gd` (2026-11-12, Hearthvale's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/items.png` | item icons | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): 71 of the 80 icons drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script), the picks in the table of phase C in `prompts.md`; the hen, sheep and cow icons for Oda's list are drawn too (C2). **By script (P14):** the bomb's dim frame the bomb darker; the copper and iron pickaxe, hoe, watering can and axe the plain ones with their grey iron in copper's and a blue steel's colours, the wood and outline as they were (one shape for each tool's three tiers). The axe's three icons are still the last three. Until then Ninja Adventure's (farm-look plan, phase C; the axes and animal icons the icons-axe-bar plan's), with four of `make_sprites.gd`'s | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/soil.png` | the plot's soil | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): bare, bare with pebbles, tilled and watered, each drawn as a square of soil (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 20 to 23). **By script (P14):** PixelLab drew each with a clear rim a pixel wide: its opaque middle repeated to fill the cell, so the plot joins cell to cell. Until then Ninja Adventure's (farm-look plan, phase C) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crops.png` | crops | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a seed mound, a sprout, a withered seedling and each crop growing and ripe, as drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 7 to 19). Until then Ninja Adventure's plants standing in (farm-look plan, phase C) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/forage.png` | forage spots | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the berry bush, the mushrooms, the fallen blossoms, the cattails, the marsh shrub and the bog mushrooms (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 24 to 29), and a patch of moss with cut stalks for both mushrooms picked (C2's 30). **By script (P14):** the berry bush and the marsh shrub lightened (their near-black leaves a leaf green, every green a step lighter) and their berries brightened; picked, the berries turned to the leaves beside them, the cattails' brown heads taken off, and the blossoms left as two small petals. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crystal.png` | crystal switches | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a red, a blue and a white crystal on a stone pedestal (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 21 to 23), each stood on the frame's last row. Until then `make_sprites.gd` (2026-11-12, Hearthvale's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/dummy.png` | the training dummy | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B2's candidate 41, a straw dummy on a post drawn at 24 px (`art/pixellab/prompts.md`, B1 to B18). Until then `make_sprites.gd` (2026-11-12, Hearthvale's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/brambles.png` | brambles | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): B1's candidate 47 (`art/pixellab/prompts.md`, B1 to B18). **Hand edit (P14), by script:** lightened (each black pixel inside the clump a dark leaf green, every green a step lighter): PixelLab drew it half in black Until then `make_sprites.gd` (2026-11-12, Hearthvale's own) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/rocks.png` | rocks, ladder, lift, boulders | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the cave rock, the copper, coal, iron, gold and crystal rocks, the ladder in its hole, the lift's iron gate, the field rock, the boulder and the great mossy boulder, as drawn (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 32 to 42). Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/crafted.png` | furnishings | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the workbench, the stone furnace, the chest, the candle lamp, the striped rug, the sprinkler and the wool blanket (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 51, 52, 61, 56; C3's 58, 27, 57). **By script (P14):** the furnace lit is the cold one with its dark mouth filled with the fire PixelLab drew in its lit furnace (C2's 53), so the two are one shape; the rug, drawn one cell wide, is made two wide by repeating its middle columns and cut in its two halves. Until then Ninja Adventure's, the sprinkler `make_sprites.gd`'s (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/breakables.png` | grass, pots, wood, weeds, bushes, logs | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the tall grass, the cut grass, the pot, the branch, the stump, the weeds, the bush and the log (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C2's 43 to 50). **By script (P14):** the grass, cut grass, weeds and bush lightened (PixelLab drew them nearly black: each near-black pixel inside the clump a leaf green, every green a step lighter), as phase B did for the brambles. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/critters.png` | hens, butterflies | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): the hen B1's candidate 27, pecking and walking frames of its `animate_object` peck and walk (B7, B8), mirrored to face left; the butterflies B1's candidates 34 and 39 (`art/pixellab/prompts.md`, B1 to B18). **Hand edits (P14), by script:** the hen's blink (its eye the feathers' colour); each butterfly closed (its wings folded to the body's four middle columns). Until then the hens Ninja Adventure's (farm-look plan, phase D) and the butterflies `make_sprites.gd`'s | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/animals.png` | sheep, cows | **PixelLab since 2026-11-28** (PixelLab art plan, phase B): the sheep and the cow B2's candidates 7 and 16 (drawn at 24 px), walking and grazing frames of their `animate_object` walk and graze (B9 to B12), mirrored to face left (`art/pixellab/prompts.md`, B1 to B18). **Hand edits (P14), by script:** the blinks (the eyes the face's colour). Until then the cow Ninja Adventure's (farm-look plan, phase D) and the sheep `make_sprites.gd`'s | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/torch.png` | torches | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): a stone brazier and two flames (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 24, 62, 63). **By script (P14):** the brazier stood on the frame's last row; lit, each flame stood in its bowl behind its rim. Until then Ninja Adventure's (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `gameplay/art/placed.png` | things set down on the homestead | **PixelLab since 2026-11-28** (PixelLab art plan, phase C): the dirt, stone and wood paths, the wooden and stone floors, a fence section, the gate, the hedge, the bench, the lit lamp post, the three flower beds, each sapling's three ages (each age its own description) and the hand (`art/pixellab/prompts.md`, C1 to C3: three `create_1_direction_object` calls of 64 at 16 px, the wanderer, three villagers and three of phase B's creatures as style, no palette; brought onto the master palette by a one-off script) (C3's 0 to 20 and 60). **By script (P14):** the paths and floors made whole (their opaque middle repeated, the wood path's bluish edge column replaced); the fence's pieces cut from one drawn section (its left post set in the middle, its rails from the post to the east edge, a row of the post's wood above and below it for the north and south joins) and the gate in a north-south run from the same wood, as the pack's fence was cut; the unlit lamp post is the lit one with its yellow panes turned to dark glass, so the two are one shape. Until then Ninja Adventure's, the hand `make_sprites.gd`'s (farm-look plan, phase B) | 2026-11-28 | PixelLab: see "PixelLab" below |
| `world/tiles/greybox_tiles.png` | the tile atlas | code: `make_tile_texture.gd`; the two site tiles (row 28) edited by hand, the string and peg taken out (a script, the tool polish); the three flowers and the tuft (row 6) and the closed canopy (row 22): PixelLab (`art/incoming/nature.png`), fitted to size by a script (new-art plan, step 1); the roofs, walls, windows, door and chimney (rows 3, 4, 7, 16 to 18, 20, 30 and 31): redrawn by a script in the colours of PixelLab's `art/incoming/houses.png`, the roof surfaces new patterns, the rest the old shapes recoloured (step 2); the grass (heights 0 to 2), the path, the water, the dungeon stone (floor, walls, pillar, pits, ledges) and the marsh's ground warmed by role, every pixel of an old colour to its new one, in place, by a one-off script (warm-ground plan, step 1; the silo's grey kept); the grass and the solid grass (rows 0 and 8, all heights), the path (row 2), the dungeon floor (4, 4), the ledge (row 10), the marsh's ground and its solid twin (row 23, columns 0 and 1) and the quarry's earth and its solid twin (row 25, columns 0 and 1) given more grain in place: plain pixels turned to each tile's own shades and lights, no new colour, every height the same pattern, seamless (a one-off script, warm-ground plan, step 2). **Since the farm-look plan's phase A (2026-11-25) the ground tiles are Ninja Adventure's,** each in its old place, cut and recoloured by a one-off script: the grass and the solid grass (rows 0 and 8: its flat green, its yellow-green, a blend between; heights 3 to 7 its olive, mud and sands), the path (row 2: its dirt), the stairs (row 1: its steps), the water (row 11 and the tile at (5, 3): its water's colour), the dungeon floor (4, 4) and the ledge (row 10: its dark cobbles, the ledge a step lighter), the quarry's earth and its solid twin (row 25, columns 0 and 1: its darker dirt), the marsh's ground and its solid twin (row 23, columns 0 and 1: its flat grass in its darker green) and the closed canopy (2, 22: the middle of its pine). **Since phase B (2026-11-26) the houses, roofs and walls, the farm's buildings, the floors and ways in, the furniture, the decorations and props, the marsh's and the quarry's pieces are Ninja Adventure's too** (rows 3 to 7, 9, 13 to 21, 23 and 24 but the marsh's ground, 25 and 26 but the quarry's earth, 28 to 33), each in its old place, cut, moved, mirrored and recoloured by a one-off script (the plan's section 12 says from what). The marker rows 12 and 27 are as they were | 2026-11-26 | Hearthvale's own; PixelLab's colours and pictures as above (PixelLab, free plan, made 2026-11-20: see "PixelLab" below); the ground tiles and phase B's tiles CC0: see "Ninja Adventure" below |
| `world/tiles/scenery.png` | tall trees: seven pictures of 48x48 | **Ninja Adventure** (`TilesetNature.png`), cut and placed by a one-off script (farm-look plan, phase A): its round tree, its large green tree, its pine, its large and its small blossom tree, its tree on roots and the same mirrored; none shrunk, none recoloured | 2026-11-25 | CC0: see "Ninja Adventure" below |
| `world/tiles/relief.png` | wall faces and tops, pillar, ridges | **Ninja Adventure since 2026-11-26** (farm-look plan, phase B): the faces and tops from its interior walls (plum stone, timber, moss green), the pillar from its stone column, the ridges the first rows of its roofs, by a one-off script; until then `make_relief.gd` and PixelLab's colours | 2026-11-26 | CC0: see "Ninja Adventure" below |
| `world/tiles/ground_details.png` | small still details on the ground: 26 frames of 16x16, in the order of `art/sheets.json` (ten for grass, six for the path, four for the dungeon floor and the ledge, three for the quarry's earth, three for the marsh) | **Ninja Adventure**, cut and recoloured by a one-off script (farm-look plan, phase A): its four floor marks, its cross mark and its mound (`TilesetFloor.png`), its petals, pebbles and gravel (`TilesetFloorDetail.png`), each in the pack's colours for the ground it lies on; no frame of the earlier sheet is kept | 2026-11-25 | CC0: see "Ninja Adventure" below |
| `world/tiles/ground_edges.png` | the ground's edges: grass lapping over a path (eight heights, fifteen pieces for the sides and four for corners), the water's bank (the same nineteen), a cliff's face in earth and in cut stone | **Ninja Adventure**, cut and recoloured by a one-off script (farm-look plan, phase A): the edge tiles of its dirt with the dirt cut out (`TilesetFloor.png`), in the grass's colour at each height; the earth and the foam of its water's bank (`TilesetWater.png`), laid from the cell's edge inwards as thick as in its straight edge tile; the foot of its rock face (`TilesetRelief.png`), and the same in its cobbles' tones | 2026-11-25 | CC0: see "Ninja Adventure" below |
| `ui/title/backdrop.png` | the title screen's picture | code: `make_title.gd` | 2026-11-12 | Hearthvale's own |
| `ui/art/ui_parts.png` | the boxes' wooden frame (nine pieces) and the clock's dial | **the frame is Ninja Adventure's since 2026-11-26** (farm-look plan, phase C): its wood panel (`Ui/Theme/Theme Wood/nine_path_panel_2.png`) cut into four corners of 5 and four edges 5 deep by a one-off script; **the dial is still the one drawn by a script from PixelLab's `art/incoming/ui.png`** (new-art plan, step 4: the pack has no dial) | 2026-11-26 | the frame CC0 (see "Ninja Adventure" below); the dial PixelLab, free plan, made 2026-11-20: see "PixelLab" below |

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
- **Where it is:** untouched in `art/packs/ninja-adventure/` (Godot ignores `art/`), with its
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
  nothing was generated from it, and nothing was drawn anew in its style. Since phase C (2026-11-26) also `crops.png`, `soil.png`, `items.png` (but four icons) and the frame of `ui/art/ui_parts.png`; since phase D (2026-11-26) the villagers (`villager.png`), the slime, the bat, the Bogwisp, the goblin archer, the hens and the cow (`slime.png`, `bat.png`, `wisp.png`, `goblin.png`, `critters.png` but the butterflies, `animals.png` but the sheep). (The villagers are PixelLab's since phase A of the PixelLab art plan, and the creatures since its phase B, both 2026-11-28.) Since phase E (2026-11-26) the hero (`gameplay/player/player_sheet.png`: its one fully animated character, recoloured in its own colours) and the tools in his hands (`held_tools.png`, but the sprinkler), and the master palette `art/palettes/hearthvale.gpl` is the pack's own `Palette.png`. The Iron Warden and the Crypt Shade are not: the pack's bosses are larger than their frames.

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

## Made in code, and still made in code

| Asset | Made by | Terms |
|---|---|---|
| `ui/font/hearth_font.tres`, `ui/font/hearth_heading.tres`, `ui/theme.tres` | `tools/art/make_font.gd` | Hearthvale's own |
| `audio/sfx/*.wav`, `audio/music/*.wav` | `tools/audio/make_audio.gd` | Hearthvale's own |
| shadows, bursts, lights, water, mist, the hearts, the energy bar, the item bar's slots, the dial's hand and the rest drawn at runtime (since step 4 of the new art, in the colours of PixelLab's UI sheet; since the farm-look plan's phase A the water's glints, foam and swell are in Ninja Adventure's water colours, and the grass's fringe, the bank and the cliff faces are no longer drawn in code: they are `world/tiles/ground_edges.png`) | the game's code | Hearthvale's own |

## Outside code

| What | Licence |
|---|---|
| gdUnit4 (`addons/gdUnit4/`, tests only, not shipped) | MIT |
| Godot Engine | MIT |
