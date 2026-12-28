# N3: ruins (plan)

Phase N3 of the wasteland pivot (`docs/progress/wasteland-pivot-plan.md`, section 7): after N2's
ground and sky, everything that stands on the ground. **Pictures and a few shown words only: no
collision, reachability, timing, hit, rule, number or save changes.** No map is baked again; no
tile, frame or sheet changes its place; ids stay.

Like N1 and N2 it is built on the user's word "finish all milestones" (2026-12-16) and "finish the
game" (2026-12-22): **every choice here is a working choice, not the user's approval, and theirs to
change.**

## 1. What changes

### 1.1 Buildings and walls (the atlas, in place)
The village is the last holdout: its houses are lived in, so they are **patched and mended, not
fallen**. Each tile is repainted in its own atlas place in `world/tiles/greybox_tiles.png`.

| Place | Today | Becomes | From |
|---|---|---|---|
| The clay, slate and thatch roofs (rows 3, 7, 16 to 18: nine pieces each) | whole, clean | weathered (duller, a few missing tiles or grey straw in the surface); a patch in two of each roof's nine pieces (a riveted plate, a nailed board) | N1's W2 0 to 3, the patches cut out; the surface weathered by script |
| The shingle and green-board roofs of the farm's buildings (rows 30 to 32) | whole | old grey shingles; old boards with a plate | a new tile call, else by script |
| `wall_upper`, `wall_upper_b`, `wall_upper_window` (row 18) | cream plaster, brown beams | dirty cracked plaster, the same brown beams; the window with a board across its foot, its glass where `WindowGlow.GLASS` says | a new tile call (N1's W2 6 to 8 came with teal beams), else the old tiles weathered by script |
| `wall` (3, 3), `wall_window` (4, 7), `door` (0, 4) | pale stone, a window, a plank door | cracked stone with dust at its foot, the window half boarded (glass kept where the glow is), a door banded with iron | N1's W2 13, 10 and 11, 12 |
| The chapel's wall, window and doors (row 19) | grey cut stone | cracked, a stone missing, the window dark, the doors banded with rust | a new tile call, else by script |
| The barn's wall, loft and door (row 28), the silo (row 29), the site and its timber | red planks | old planks with a plate patch, the loft's glass kept where the glow is | a new tile call and a 32 px call |
| Chimneys (rows 20, 35), the cross, the shop's sign | brick, stone, a red apple | soot-stained; the sign a plain board with a painted jar (no apple) | script and the props call |
| `relief.png`: ridges, the timber room's faces, tops and back wall | | each roof's ridge from its new surface; the plaster stained as the inner wall is | script, from the new tiles |

`WindowGlow`, `WallRelief`, `BuildingArt` and `Scenery` read the same places and sizes as before.
The dungeons' stone, the ruin's mossy stone, the quarry and the Ember Hollow are already ruins and
are left (the ruin's moss is dried by recolour).

### 1.2 Insides and props (each in the cell of what it replaces)
- **Rooms:** the floor (worn planks), the rug (threadbare), the doormat (sacking), the inner wall
  (stained plaster), and the furniture of rows 5, 15, 33 and 34: table, bed (a cot with a patched
  blanket), shelf, barrel, hearth, chair, cupboard, loom, plant (a sprout in a tin: still green),
  candle, counter, stool, bookcase, tool rack, sacks; the coop's and the barn's pieces weathered
  by recolour only (they are a farm's, and fit).
- **Out of doors:** crate (patched with plate), keg (a dented iron cask), hay (kept, greyer), logs
  (old timber), stump (dry and grey), the lamp post (an old iron post with a hung lantern: **still
  lit at night**, see 1.6), the bucket, the washing line (rags and sacking), its post, the well
  (the same stone ring, its roof patched with plate), the market stall (a patched tarpaulin for
  the red and white awning; jars, tins and parts on the counter in place of fruit), the fences
  (weathered, by recolour), the rock (dustier, its moss dried), the marsh's lantern post and mossy
  rock (dried), the fallen hut.
- **The red mushrooms of the Decor layer** (86 cells on four maps, walked over): **small bits of
  rusted iron in the ground** (a bent plate, a bolt): the engines' scrap, by picture only. The
  forage mushrooms (things to pick) are not touched.
- **The standing stones** (`prop_stone`, five cells on four maps, each solid today): **a dead
  watch engine**, standing taller than its cell as a tree did (`Scenery` takes the tile off the
  Decor layer and stands a picture on the same cell; the cell blocks exactly as before). Its shape
  is the setting's first engine and is its own (section 3).
- `placed.png` (what he sets down) and `crafted.png` (the furnishings he makes): weathered by
  recolour where a colour shouts (the rug's red stripes); shapes kept. They are things he makes
  new, so they stay the tidiest things in the world.

### 1.3 The homestead's overgrowth
By picture only, in the same frames; data, blows and drops untouched.
- `breakables.png`: `pot` a cracked clay pot, `branch` a dry grey branch, `stump` and `log` old
  grey timber (they still give wood to the axe), `weeds` dead scrub, `bush` a thorn bush (N2
  withered both by recolour; N3 draws them).
- `rocks.png` frames 8 to 10 (the land's `rock`, `boulder`, `great_boulder`): pale rubble, a heap
  of broken masonry, a great block of old wall, with no green on them. They still give stone to
  the pickaxe. The quarry's rocks and ores (frames 0 to 7, 11) are left.
- **Scrap heaps are not drawn here:** a heap that gave stone or wood would lie. They come in N6
  as things of their own that give scrap.

### 1.4 The title
- **A new `ui/title/backdrop.png`** (640x360): dusk over the dry valley; the holdout's few patched
  houses with lit windows; an old road; one great dead engine half sunk in the earth and a line of
  dead lamp poles; the old keep on its hill to the right; **one small tree in blossom** by the
  houses (the hopeful thing; the title's petals leave from it).
- `TitlePicture`'s `SKY_TOP`, `HORIZON`, `WINDOW`, `STARS` and `CHERRY_FEET` moved to the new
  picture; the keep's window dark in the picture (the screen lights it), the stars painted dim.
- **The line under the name:** "The engines stopped. One hearth still burns." (it was "An old
  farm, a field gone wild, and lights over the old keep."). The music's credit line stays.

### 1.5 Names and signs
Kept small. Place names are old names and a dead land keeps them, and the villagers' talk and the
quests (N10) still say them, so **a name changes only where the screen now shows something else
than the name says.**

| Id | Shown today | Becomes | Why |
|---|---|---|---|
| `homestead` | Your farm | **Your claim** | the pivot plan's word for his land; it is rubble and scrub he makes into a camp |
| all other areas | | as they are | Hearthvale keeps its name by decision 6; the North Fields, the South Field and the Old Wood are old fields and a wood that was; the Old Keep, the Chapel Crypt, the Ruin Cellar, the Cistern, the Old Quarry and its floors, Willowmere, the houses, the farmhouse, the barn, the coop and the shed fit as they are |

Signs: the two road signs gain a line each for the setting; the dungeons' and the chapel's
inscriptions are the story's and wait for N10.
- `sign_welcome`: "HEARTHVALE\nThe last hearth in the valley.\nNorth: the chapel and the road to
  the keep.   South: the South Field."
- `sign_north_fields`: "THE NORTH FIELDS\nNothing has been sown here since the engines stopped.\n
  North: the Old Wood and the keep.   South: Hearthvale."

Not touched: conversations, quests, items, recipes, help, tips, the shop's and the cottage's
door words, the ending.

### 1.6 Not in N3
- **Anything that would block a cell that is free today.** So the great hulks of N1's stills (a
  digging drum, a sunk plough, a lamp line across the lane) are **not stood on the maps**: every
  one is wider than the single solid cells the maps have to give. They are in the title picture,
  and belong to N6 and N8, where zones are baked into the maps anyway.
- **Dead lamp posts.** Lamps are lit from dusk to dawn by one rule for all, and which lamp is dead
  is a matter of each map; N5's harder nights are the place to decide it. The post is redrawn and
  still burns: the holdout keeps its few lamps lit.
- Roof patches laid one by one as Decor (it would mean painting the maps' Decor layers).
- People and monsters (N5), the HUD's frame, the hero, the forage, the items' icons.

## 2. PixelLab
The balance before: **1,309 of 2,000** (refills 2026-12-28). **About 65 generations planned; never
more than 140.** Each call logged in `art/pixellab/prompts.md` under "Wasteland N3", raw output in
`art/pixellab/wasteland-n3/`. Made the usual way: the game's own pictures as style, the
wasteland's style sentence, no palette in the call, then lifted, dusted and snapped onto the
palette (`onto_dust.py`); colours it has not got go in a block `# ruins:` before `# hud:`, named
in `tests/art/wasteland_palette_test.gd`'s `BLOCKS`.

| # | Tool | What | Cost |
|---|---|---|---|
| R1 | `create_tiles_pro`, style mode, 16 px | 16 surfaces: the upper wall and its window with brown beams, the chapel's wall, window and door, the barn's wall, loft and door, the two farm roofs, the floor, the rug, the doormat, the inner wall, the site's timber, a counter | 10 |
| R2 | `create_1_direction_object`, 16 px | 64 small things: the furniture, the outdoor props, the overgrowth, the rubble, the scrap bits | 10 |
| R3 | `create_1_direction_object`, 32 px | the well and the silo, several ways each | 10 |
| R4 | `create_1_direction_object`, 48 px | the market stall, the dead watch engine, several ways each | 10 |
| R5 | `create_image_pro`, 640x360 | the title | 25 |
| spare | one more of any | only if a call fails the eye | up to 25 |

N1's raw pieces are used first where they are good enough: W2 0 to 3, 10 to 13; W4's props.

## 3. Every new name, thing and screen, checked
*Would someone who knows the games the user named think this was taken from one of them?*

| Thing | What it is here | The check |
|---|---|---|
| Patched roofs, boarded windows, banded doors | Old village houses mended with plate and board | Plain ruin. No corrugated shacks of our own world, no road signs or car doors as walls, no neon |
| The market stall | A patched tarpaulin awning; jars, tins and parts on the counter | A trader's stall. No vending machines, no branded goods, no bottle tops |
| The shop's sign | A hanging board with a painted jar | Plain |
| The iron cask, the patched crate, the rags on the line | Scavenged household things | Plain. No barrels marked with warning signs, nothing that glows |
| Bits of rusted iron in the ground | A bent plate and a bolt, walked over | Scrap of the valley's own engines. Not ammunition, cans, bottles or coins; nothing to pick up |
| **The dead watch engine** | **A hooded lamp housing, dark, on three long splayed struts of iron, a little taller than the hero; one strut buckled; no arms, no head, no face** | A lamp on a tripod, the valley's own. Not a ball with an eye and aerials, not a walking suit of armour, not a person's shape, not a turret with a gun. N5's Iron Warden follows this shape |
| Rubble, masonry, dead scrub, thorn | The land's overgrowth | Plain |
| The title picture | A dry valley at dusk, a few lit windows, one dead engine half sunk (a great toothed drum), dead lamp poles, the keep, one tree in blossom | No mushroom cloud, no ruined city of our own world, no shelter door, no gas masks, no green glow, no cubes |
| "The engines stopped. One hearth still burns." | The title's line | The setting's own cause, said plainly; names no war and no bomb |
| "Your claim" | His land's name | A common word for land taken up; no game's own term |
| "The last hearth in the valley." "Nothing has been sown here since the engines stopped." | Two lines on road signs | Plain |

Not drawn at all: craters, warning signs, drums of waste, guns, cars, shelters, gas masks, skulls
on poles, glowing anything.

## 4. Tests that will move, and new ones
- `tests/ui/polish_test.gd` (the title picture: its sky, stars, window and the tree's blossom)
  and `tests/world/story_days_test.gd` (the title's line).
- Whatever holds "Your farm" as the homestead's shown name, and the two signs' words.
- `tests/art/wasteland_palette_test.gd`: the new block and the palette's count.
- `tests/art/art_sheets_test.gd` and `art/sheets.json`, if a sheet is added for the watch engine.
- **New:** `tests/art/ruins_art_test.gd`: the roofs still made of nine pieces that join; the
  window tiles' glass where `WindowGlow` lights it; the overgrowth's frames with no green; the
  watch engine standing on each standing stone's cell with the cell still solid and nothing else
  blocked; no red mushroom on the Decor tile.
- The whole suite, and `tools/screen_check.gd`.

## 5. Pictures
Before and after with `tools/capture.gd`, the same shots both times, side by side in
`docs/progress/wasteland/N3/`: the village (1, 2, 4, 5, 6, 10, 27, 52, 54, 65; dawn 89, dusk 90,
night 92, lit windows 109), the North Fields (40, 41, 55; night 94), the South Field (12, 14, 19),
the Old Wood (44, 45, 46), the homestead (110, 160, 164, 181, 189, 193; night 165), Willowmere
(141, 142), the rooms (7, 9, 15, 97, 185 to 188), the cellar, the cistern, the keep, the crypt
(20, 22, 30, 71), the quarry (144, 145), the title (245) and the hero (246).

## 6. Order of work
1. Before pictures. 2. The PixelLab calls. 3. One build script, run from the pictures as they are
at commit caf1192, so it can be run again. 4. The palette's block, the sheets' own palettes.
5. Code: `Scenery` for the watch engine, `TitlePicture`, the title's line, the name, the signs.
6. Tests. 7. After pictures and sheets. 8. "As built", the log, the decisions, the hand-over note
and scripts, commits by explicit paths. Nothing is pushed.

## As built (2026-12-22)

**The village, the rooms, the props, the land's overgrowth and the title are ruins on the screen.**
Every choice below is a working choice taken on the user's word "finish all milestones" and "finish
the game", **not the user's approval, and theirs to change.** No collision, reachability, timing,
hit, rule, number or save changed; no tile, frame or sheet moved; no map was baked again; ids stay.
Seen in capture shots, not played by hand.

### What was made
- **The atlas** (`world/tiles/greybox_tiles.png`): 117 of its cells repainted in place.
  - **Roofs** (clay, slate, thatch, and the farm's shingle and green boards: nine pieces each):
    N2's pictures with a few slipped or missing pieces darkened, and two patches a roof, a rusted
    plate at the right end of the top row and a grey board at the left of the eave (the green roof
    a rusty strip), and a small board on the plain top piece of the thatch and the shingles.
  - **Walls:** the houses' stone cracked (`wall`), its window half boarded with the old frame and
    glass put back exactly where they were (`wall_window`), the door banded (`door`); the upper
    floor's plaster dirty and cracked between the same brown beams (`wall_upper`, `_b`,
    `_window`, the glass where it was); the chapel's wall, window and doors cracked and rust-banded;
    the barn's planks old and grey-brown, its loft's panes where they were; the site's timber.
  - **Rooms:** worn pale planks (`floor`), a threadbare rug, a mat of sacking, a stained inner
    wall, and the furniture each in the cell of what it replaced: a rough table, a cot with a
    patched blanket, a half-empty case for the shelf and for the bookcase, a banded cask, a hearth
    of rough stones (its fire where the glow is), a mended chair, a cupboard, a loom, a sprout in a
    tin (still green), a candle stub, a plank counter, a stool, the shed's tool rack and sacks.
    What the coop and the barn hold kept its pictures, lifted off the old floor and laid on the new.
  - **Out of doors:** the rock (pale, no moss) on the ground and as a prop, the crate, an iron
    cask for the keg, a grey bale, old timber for the logs, a dry stump, the bucket, rags on the
    washing line and its post, the lamp post (an old post with a hung lantern, still lit at
    night), the well (patched roof) and the silo in their four tiles each, the market stall under a
    patched tarpaulin in its six, the shop's sign a painted jar.
  - **The Decor layer's red mushrooms** are small bits of rusted iron, by picture (walked over as
    before).
- **`world/tiles/relief.png`:** the timber room's faces and its back wall stained and cracked (11
  of its pieces); ridges, stone and the rest as they were.
- **The dead watch engine** (`world/tiles/watch_engine.png`, new, 48x48, its foot at (24, 45)): a
  dark hooded lamp drum on a braced tripod of iron. `Scenery.build()` takes each `prop_stone` tile
  off the Decor layer and stands the picture on that cell (`Scenery.engines`, the constants in
  `SceneryAtlas`): five of them, at Hearthvale (12, 4), the North Fields (24, 9), the Old Wood
  (26, 11) and the South Field (16, 8) and (12, 13). **The cell is solid as it always was** (the
  Height layer says so, which nothing touched), nothing else blocks, it never fades and never
  moves. `Scenery.by_cell` stays empty, so "no map has a tree" still holds.
- **`gameplay/art/breakables.png`:** the pot cracked, the branch dry and grey, the stump and the
  log old grey timber, the weeds a dead bush, the bush thorn. **`gameplay/art/rocks.png` frames 8
  to 10:** pale rubble, broken masonry, a great block of old wall, no green. Flash rows made again.
  Data, blows and drops untouched.
- **The title:** a new `ui/title/backdrop.png` (dusk over the dry valley, patched houses with lit
  windows, the old road, a great dead digging engine half sunk on the left, dead lamp poles, the
  keep on its hill, one small tree in blossom); `TitlePicture.SKY_TOP` is `835b64` and
  `CHERRY_FEET` the one tree's foot, (251, 344); `WINDOW`, `STARS` and `HORIZON` did not need to
  move (the keep's window and the painted stars are where the old ones were). The line under the
  name: **"The engines stopped. One hearth still burns."** The music's credit stays.
- **Two road signs:** `sign_welcome` "HEARTHVALE. The last hearth in the valley." and
  `sign_north_fields` "THE NORTH FIELDS. Unsown since the engines stopped.", each with its
  directions as before.
- **The palette:** one colour added, `241e19` (the darkest outline), under a new `# ruins:` line
  before `# hud:`: **261**. Everything else snapped onto colours already there. The sheets' own
  `.gpl` files written again.

### What differs from the plan above
- **No area's shown name changed.** The plan's "Your claim" for the homestead was not done: the
  tips, the help, the main quest, "Your farmhouse" and the villagers all say "farm", and those
  words are N10's and N11's. One renamed corner box among them would read as a mistake.
- **The watch engine is about 42 rows tall, nearly twice the hero**, not "a little taller": at the
  hero's height it read as a lamp stand, not an engine.
- **The shelf** is the same half-empty case as the bookcase's kind (another candidate); the wall
  shelf first chosen read as a heap of sticks in the rooms.
- **Not repainted:** the chimneys, the chapel's cross, the fences, the marsh's lantern post, its
  mossy rock and the fallen hut, the ruin's mossy stone, `placed.png` and `crafted.png`. Each was
  looked at in the shots after N2's dust and already sat in the picture; the plan's "by recolour
  where a colour shouts" found nothing shouting.
- **The new test file's list is shorter than section 4's:** the roofs' "nine pieces that join" is
  held by eye in the shots, not by a test.
- **The title's colours are its own** (lifted and dusted, not snapped), as the old title's were.

### What fits badly
- **Every roof of a kind is patched in the same two places,** since a roof is nine tiles laid by
  the maps: three thatched houses in a row show three plates in one spot. Patches laid one by one
  would mean painting the maps' Decor layers (left to N6 or N8, when maps are baked anyway).
- **The houses' stone wall repeats its cracks** every cell, and the upper windows' panes are still
  the old cream glass in a dirty wall (the glow needs the glass where it is).
- **Furniture is small and brown on a pale floor;** the cupboard and the cot are the hardest to
  read at a glance, and the candle is a stub. The rooms are dimmer in mood but lit exactly as before.
- **The rug** reads as striped boards more than cloth.
- **The well's roof and the stall's awning** are near the ground's own tan and stand out less than
  the red and white they replaced.
- **The lamps all still burn,** in a village that is said to be scraping by.
- **The standing stones are gone from the maps as stones.** No conversation, quest, help or tip
  names them (searched), but the atlas tile and the name `prop_stone` remain.
- **The title's petals leave from one small tree,** so few are in the air; and the blossom is the
  one bright pink on the screen (meant as the hopeful thing; it may read as out of place).
- **People, monsters, items' icons and the HUD are still the cosy game's** (N4, N5); villagers in
  clean clothes stand before patched houses.
- **Words still say the old things:** "keg", "hay", "logs", "mushroom", "flowers" in code and maps;
  Tilda's "the best in Hearthvale", the hearth called a hearth. Only pictures changed.

### Tests
- **Changed with what they hold:** `tests/ui/polish_test.gd` (the title's top is a dusky rose and
  its foot dry earth, where it held night blue and grass), `tests/world/story_days_test.gd` (the
  title's line), `tests/art/wasteland_palette_test.gd` (the `ruins` block; 261),
  `tests/art/art_sheets_test.gd` (34 pictures listed in `art/sheets.json`).
- **New, `tests/art/ruins_art_test.gd` (6):** the three window tiles' glass where `WindowGlow`
  lights it; furniture on the room's floor; the land's rubble with no moss; the watch engine a
  tall picture on the palette; a standing stone becomes a watch engine and no tree; the two signs.
- The whole suite and `tools/screen_check.gd`: see the log's entry.

### Pictures
`docs/progress/wasteland/N3/`: 49 side-by-side sheets (`sheet-<shot>.png`, before on the left) and
the after shots in `after/`, the shots of section 5.

### Generations
**90 spent, 25 more than the 65 planned** (R1 to R4 ten each, and R5 twice at twenty-five). The
first title job reported after ten minutes that a GPU worker had dropped it and that nothing was
charged, and the balance showed nothing taken, so it was sent again; PixelLab then finished the
first job as well and charged both. Its picture is kept as `R5/title_not_used.png`. **A job that
says it failed should be waited on, or looked for in the gallery, before it is sent again.** The
balance: 1,309 before, **1,219 after**; 140 of the pivot's 500 spent. Every call is in `art/pixellab/prompts.md` ("Wasteland N3"), raw output in
`art/pixellab/wasteland-n3/`.

### What N4 and N5 need
- **Scripts and a note** are with the sessions' notes: `wasteland-n3-handover.md` and
  `wasteland-n3-scripts/` (`n3_build.py` builds every N3 picture from the pictures as they were at
  commit caf1192; `n3_title.py` the title). **Do not run `n3_build.py` after adding colours to the
  palette by hand** without reading it: it writes the `# ruins:` block itself.
- **A new block of colours** goes before `# hud:` (after `# ruins:`) and into
  `wasteland_palette_test.gd`'s `BLOCKS`. A new piece is lifted, dusted and snapped; N3 snapped
  only to colours that are not green, so brown wood never landed on olive.
- **Spare candidates, already paid for:** R2 has a brazier, a stove pipe, a scales sign, an unlit
  lantern post, a water butt, more crates and jars (N4's searching and lean shops); R3 has scrap
  heaps, a boiler, a great gear, carts and a water tower (N6, N8); R4 has other stalls, three more
  engine shapes, two lamp-line poles and a digging wheel. N1's W3 is untouched.
- **N4:** nothing here is searchable; the crates, casks and cupboards are pictures on solid cells,
  as before. A thing to search is a node of its own in `Interactables`.
- **N5:** a dead lamp is not a picture question: `Ambience` lights every `lamp` tile by one rule.
  The watch engine is the setting's first engine; a walking one should share its drum and struts.
  The villagers' figures stand at the same feet and cells; the rooms' floor is paler now, so dark
  clothes read better than pale.
- **The glass:** `WindowGlow.BUILDING_GLASS`'s three rectangles hold; a window tile repainted again
  keeps its panes there (a test holds it).

### For the coordinator
- **`CLAUDE.md`:** N3 is built (commit 04c9327, the game; the documents and pictures in the commit after it). The master palette is 261 colours
  (`# ruins:` 1 before `# hud:`). `art/sheets.json` lists 34 PNGs (the 33, then
  `world/tiles/watch_engine.png`). The standing stones are dead watch engines: `Scenery` stands
  `watch_engine.png` on each `prop_stone` cell (`Scenery.engines`), the cell solid as before. The
  title's line is "The engines stopped. One hearth still burns.", its picture new, `CHERRY_FEET`
  one foot. "The houses are PixelLab's thatch, clay and slate roofs ... over a half-timbered upper
  floor and pale stone below" now reads patched and cracked; "the title keeps its trees" reads
  "one tree in blossom". The two road signs' words. Houses, props and the title are no longer "the
  cosy pictures in dusty colours"; people, monsters and icons still are. Generations: 1,219 of
  2,000 left; 140 of the pivot's 500 spent.
- **`docs/ROADMAP.md`:** N3 done with its commits; what it left for later phases (dead lamps to
  N5; hulks, scrap heaps and one-by-one roof patches to N6 or N8; the homestead's name to N10).
- **`docs/GDD.md`:** where it marks *(N3)*: the holdout's houses are patched, not fallen; rooms are
  poor and scavenged; the standing stones are dead watch engines; rusted bits of the engines lie in
  the ground; the title and its line. The homestead is still "Your farm".
