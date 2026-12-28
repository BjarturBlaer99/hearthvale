# PixelLab calls for Hearthvale's art

Every PixelLab call made for `docs/progress/pixellab-art-plan.md`: the tool, the exact words, the
settings, the cost in generations and the result's id, so a later picture can be made to match.
Godot ignores `art/`. Raw output is kept under `art/pixellab/<phase>/`; what the game loads is the
fitted PNG in its own folder. The style probes of step 1 are in `art/pixellab-trial/probes/README.md`
(24 generations), the trial of 2026-11-27 in `art/pixellab-trial/prompts.md`.

## The style, said once (plan section 4)

> tiny cosy medieval farming RPG sprite, top-down three-quarter view, chunky readable shape, dark
> outline, warm earthy colours, light from the top left.

**The anchor (P2, P3):** the trial's 16 px wanderer, `create_character` v3, character
`ecd21e1f-f700-4213-abcb-37216b39fca6`, its eight rotations in `style/wanderer-v3-16/`. Its words:

> Tiny wanderer, brown hood up, dusty blue tunic, small brown backpack with a green bedroll, brown
> boots, round friendly face. Chibi with a very large head and a short body. Few flat colours,
> simple shapes that read at 16 pixels.

**Style pictures** (`style/`): `wanderer-v3-16/south.png` and `east.png` for every call that takes
style pictures in phase A. The probe sheets `sheet_people_creatures.png` and `sheet_items_props.png`
are kept beside them as the look the plan approved. Once phase A is approved, its villagers join
them (`style/villagers.png`).

## Phase A: the hero and the villagers (2026-11-28)

All on the anchor character unless said. "Dirs" are PixelLab's: south is the game's down row, north
its up row, west its side row (the game's side row faces left).

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| A1 | `animate_character` template | `breathing-idle` | south, north, west | 3 | group `14310b58-cd1a-493c-87c8-5dfa1d1b04b9` |
| A2 | `animate_character` template | `running-6-frames` | south, north, west | 3 | group `834bfe81-34b5-4f05-b4c9-2cd12bf590b4` |
| A3 | `animate_character` v3 | "walking forward with big clear steps, legs lifting and stepping wide apart, arms swinging, a looping walk cycle" | south, 6 frames, `keep_first_frame` false, canvas 20x20 | 1 | group `84cfa8b8-f70d-457b-839e-38f64a9fe40b` |
| A4 | `animate_character` v3 | "raising both empty hands straight up above the head, holding them up high as if lifting something to show it" | south, 4 frames, no first frame | 1 | group `27337985-0d18-4bb5-9035-42b456737da3` |
| A5 | `animate_character` v3 | A3's words, added to its group | north, west | 2 | group `84cfa8b8-...` |
| A6 | `animate_character` template | `taking-punch` | south, north, west | 3 | group `686ecd0e-d651-428e-8edb-478865f8bc4c` |
| A7 | `animate_character` template | `falling-back-death` | south | 1 | group `6234d231-4410-48ad-84ad-db9c8a0c2b5f` |
| A8 | `animate_character` v3 | "lifting both empty hands high over the head, arms straight up, palms open upward, holding the pose proudly" | south, 4 frames, no first frame | 1 | group `0ca868bd-a4c0-4e91-b296-7e0bdd5056e4` |
| A9 | `create_1_direction_object` | description: "tiny villager of a cosy medieval farming village, standing facing the viewer," + the style sentence; 64 `item_descriptions`, eight of each villager in order (below), each + "standing facing the viewer, tiny cosy medieval farming RPG sprite, dark outline, warm earthy colours, light from the top left" (Henrik's: "muted green and brown colours") | top-down, style pictures the wanderer's south and east (so 16 px), no palette | 10 | object `df173593-0fd6-48a8-ae99-7a2a8dd28052` |
| A10 | `animate_character` v3 | "a quick sword slash with an empty right hand: wind the arm back behind the shoulder, swing it hard across the body in a wide arc, and follow through low on the other side" | south, north, west, 6 frames, no first frame | 3 | group `c532d598-bdd6-44a5-ae8f-a36c0fcbfb72` |
| A11 | `animate_character` v3 | "chopping with both empty hands together as if gripping a tool handle: raise both hands high overhead, then bring them down hard in front to the ground, bending forward" | south, north, west, 6 frames, no first frame | 3 | group `3033aebe-148d-4931-97d9-95b95d21c321` |
| A12 | `create_1_direction_object` | A9's words exactly | A9's, and `palette`: the provisional 48 colours (below), `palette_name` "Hearthvale provisional" | 10 | object `fac2cec0-2f48-4ad6-8883-1a10b4976779` |
| A13 | `animate_character` v3 | "pouring water: both empty hands held out low in front at waist height, as if holding a watering can, tilting them forward and down to pour, then holding steady" | south, north, west, 4 frames, no first frame | 3 | group `fa697e75-a688-43fd-8cd7-cf2f77c5dd78` |
| A14 | `animate_character` template | `picking-up` | south, north, west | 3 | group `5bbad68b-0547-4b66-b87e-eb570b1063f9` |
| A15 | `animate_character` skeleton-v3 | template `walking`, `motion_adjustments` stride 1.5, arm_swing 1.2, leg_extension 0.5 | north | 3 | group `b8b4b371-ad6c-48f0-b7ee-1b382380ccd1` |

**The villagers' words** (A9 and A12), eight slots each, in this order:

- Bram: "Elder Bram, kindly old village elder, long white beard, bald head, moss-green wool robe with a rope belt, wooden walking staff"
- Tilda: "Tilda the shopkeeper, cheerful woman, auburn hair in a bun, cream blouse with rolled sleeves, rust-red apron"
- Wenna: "Wenna the weaver, young woman with long dark hair in a braid, lavender dress with a woven shawl"
- Pip: "Pip, a small cheerful village child, messy blond hair, freckles, red shirt and short brown trousers"
- Rolf: "Guard Rolf, village guard, iron helmet, chainmail under a blue tabard, holding a spear upright"
- Oda: "Farmer Oda, sturdy farmer in a wide straw hat, green work shirt and brown overalls"
- Edda: "Shepherd Edda, sturdy shepherd woman, straw hat, grey wool shawl over a brown dress, a shepherd's crook in one hand"
- Henrik: "Old Henrik of the marsh, thin old man with grey stubble, wide reed hat, patched olive coat, muddy boots"

**Spent in phase A: 50 generations** (the plan's estimate 100 with retries, cap 150). The balance
before was 1,976; after, 1,926.

**The palette check (plan section 4, A9 against A12).** A12 was made with a provisional palette of 48
colours brought down by a script from the probes (`#000000 #0a0706 #2e2933 #2c1917 #321411 #10311a
#7c0840 #671b18 #473b39 #54271d #462c23 #384c2a #1a4a1b #3e4d8e #616067 #bf000b #933824 #693b24
#674835 #845837 #b54f2b #96634b #977863 #9d540c #4b7d30 #4b6f3d #6f93a2 #6084c6 #e46403 #b77b4e
#d0914b #848380 #afb1b3 #dea773 #e59027 #bf9e7e #ebb354 #81b85a #fda6db #f7bbb5 #f4cba0 #e8d5c0
#f2ba1d #fcdf36 #cdf4f9 #eae0f1 #f9edd4 #fcf8ef`). **A9, without a palette, is kept:** with the
palette the figures came out noisier (Bram's robe dithered like camouflage), more of them turned
away from the viewer, and Wenna lost her lavender for blue. Calls are made without a palette, and
the fitting script brings the picked pictures onto the master palette instead.

## What phase A used (the fitting script: hand edits in **bold**)

The game's rows: down is PixelLab's south, up its north, side its west (facing left, as the sheet's).

| Column | Down | Up | Side |
|---|---|---|---|
| idle | the rotation | the rotation | the rotation |
| blink | idle, **the eyes shut** | idle (seen from behind) | idle, **the eye shut** |
| walk 1 to 6 | A3, its six | A15, its six | A5, its six |
| windup, slash, follow | A10 frames 1, 4, 5, **the blade taken out** | A10 1, 3, 5, **the blade taken out** | A10 1, 3, 4, **the blade taken out** |
| hold | A4 frame 2 (south) in every row | | |
| fallen | A7 frame 6 (south) in every row | | |
| breathe | idle, **the head a row lower** | the same | the same |
| hurt | A6 frame 5, **its green turned brown** | A6 frame 1 | A6 frame 1 |
| run 1 to 6 | A2, its six | A2, its six | A2, its six, **a red patch turned brown** |
| raise, strike | A11 frames 2, 4 | A11 2, 4 | A11 2, 4 |
| pour | A13 frame 2 | A13 frame 3 | A13 frame 2 |
| reach | A14 frame 3 | A14 frame 2 | A14 frame 3 |

Not used: A1 (the template's breath drifts in colour at 16 px: the north one turns the tunic red),
A8 (the arms spread rather than rise), the north and south of A5/A3's walk where A15 is better.

**The villagers** (A9's candidates): Bram 1, Tilda 9, Wenna 16, Pip 24, Rolf 33, Oda 42, Edda 49,
Henrik 57. Each at the foot of its 16x32 frame; breathing **a breath in, the head a row higher** (PixelLab's people are 14 rows tall, and the head lowered would sink below the frame's middle row the tests hold); blinking **the
eyes shut to the face's darker tone**; **Tilda was drawn with no eyes: two are put in** at (6, 5) and
(9, 5) of her 16x16 picture.

## Phase B: monsters, animals and critters (2026-11-28)

**The style pictures.** B1: the wanderer's `south.png` and `east.png` and four of phase A's villagers
as drawn (A9's candidates 1, 9, 33, 42: Bram, Tilda, Rolf, Oda), 16x16, so the call is 16 px. B2 and
B3: the wanderer's south and east and Bram and Rolf, each laid at the foot of a clear 24x24 or 40x40
canvas (`phase-b/style-pads/`), so the call is 24 or 40 px and the person shows the creatures' scale.
No palette (phase A's finding): the fitting script brings the picks onto the master palette.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| B1 | `create_1_direction_object` | description: "tiny creature of a cosy medieval farming RPG," + the style sentence; 64 `item_descriptions` (below) | top-down, the six 16 px style pictures | 10 | object `cc131ffc-cd7e-4ada-a474-2293fc79666e`, all 64 in `phase-b/creatures-16/` |
| B2 | `create_1_direction_object` | description: "farm animal of a cosy medieval farming RPG," + the style sentence; 64 `item_descriptions` (below) | top-down, the four 24 px pads | 10 | object `d15b4d7b-6c81-4af8-87a9-0e3fdec18e6a`, `phase-b/animals-24/` |
| B3 | `create_1_direction_object` | description: "boss monster of a cosy medieval farming RPG dungeon," + the style sentence; 64 `item_descriptions` (below) | top-down, the four 40 px pads | 15 | object `10dd9669-9a36-4fe4-83a9-f3a26caae836`, `phase-b/bosses-40/` |
| B4 | `animate_object` v3 | "slime hopping in place: squashes down flat and wide, then springs up tall and stretched into a little hop, lands and settles" | B1's 0 (object `3d432be3-04e5-42e6-800b-85bb25d8ab85`), 8 frames, no first frame | 1 | group `d495d2f3-c277-4989-a065-b0f53899d3c3` |
| B5 | `animate_object` v3 | "bat hovering in place, flapping its wings fully up above its body and then fully down below it" | B1's 12 (`2be19961-c532-44f3-919e-c6cc6101096c`), 4 frames | 1 | group `95e90b51-1fbc-48b6-8d01-cc9df626bb29` |
| B6 | `animate_object` v3 | "ghostly flame flickering in place, its curling tip swaying gently from side to side, the body staying the same size" | B1's 16 (`6ab24b1c-f30e-49f9-ba05-e139991c6266`), 4 frames | 1 | group `1b1bc2c8-b21b-49b1-8b95-c6d442f71ed3` |
| B7 | `animate_object` v3 | "hen pecking at the ground: lowers its head down to the ground to peck, then raises it again, body and feet staying in place" | B1's 27 (`dc65317d-7b9f-49c8-b09b-24621d152c72`), 4 frames | 1 | group `185b6668-17bd-4722-86e2-eb3da51f45c1` |
| B8 | `animate_object` v3 | "hen walking in place, stepping its legs one after the other, head bobbing slightly" | the same hen, 4 frames | 1 | group `6d2aee2d-1d62-43f8-86e5-fb670b88d1b9` |
| B9 | `animate_object` v3 | "sheep walking in place, its four legs stepping, body steady" | B2's 7 (`062fa147-2367-4134-b620-91558d5ec1e9`), 4 frames | 1 | group `3c4a3acf-f981-4102-ac4e-ef4e3ba1ffcf` |
| B10 | `animate_object` v3 | "sheep grazing: lowers its head down to the grass to eat, legs and body staying in place" | the same sheep, 4 frames | 1 | group `bcb822af-b7f8-4ebf-b4a1-c06e14a0844b` |
| B11 | `animate_object` v3 | "cow walking in place, its four legs stepping, body steady" | B2's 16 (`eb9c2043-5507-4b09-ac9f-3786b45c2d95`), 4 frames | 1 | group `2772d1b5-9f35-4941-8d14-42464f362c2e` |
| B12 | `animate_object` v3 | "cow grazing: lowers its head down to the grass to eat, legs and body staying in place" | the same cow, 4 frames | 1 | group `e64e0fbf-5373-46e9-9aac-b28615087901` |
| B13 | `animate_object` v3 | "heavy armoured knight stomping in place: lifts one iron boot and sets it down, then the other, arms swinging slightly, body staying the same size" | B3's 2 (`5abee37b-5bc5-44c7-9d5a-55f37f963b36`), 4 frames | 1 | group `8b61b9bf-2204-4545-a778-d695a7b4b388` |
| B14 | `animate_object` v3 | "armoured knight stunned and dazed: slumps forward, shoulders sag, helm droops down, arms hang limp, sinking a little lower" | the same Warden, 4 frames | 1 | group `a365f79f-1107-4f66-8312-b8a7c8329cfb` |
| B15 | `animate_object` v3 | "ghost floating in place, its ragged cloak hem and arms rippling gently, bobbing slightly, staying the same size" | B3's 48 (`64f5503b-c307-450f-ac51-122a6be887d2`), 4 frames | 1 | group `c4544d92-29fc-4d15-81fa-6059702d720c` |
| B16 | `animate_object` v3 | "ghost being bound and shrinking: pulls its arms in tight to its body, curls up smaller and narrower, its glowing eyes closing" | the same Shade, 4 frames | 1 | group `85b91db5-2c02-44ae-9e68-4ade528370fc` |
| B17 | `create_character` v3, reference | "small green goblin archer with big pointed ears, red tunic, short wooden bow, chunky readable shape, dark outline" | reference B2's 53 laid in a 32x32 canvas (`phase-b/goblin_ref_32.png`; v3 takes 32 at the least), 4 directions | 1 | character `fc2eee55-0106-4203-a450-686e0776f8ef`, `phase-b/goblin/` |
| B18 | `animate_character` v3 | "raising the short bow and drawing the bowstring back to aim an arrow, holding the drawn bow steady" | south, west, 4 frames, no first frame | 2 | group `c58507f1-5ac3-4b6e-956e-3b4892edb927` |

A first try of B17 with the 24x24 picture was refused, free ("v3 reference output size must be 32-256px").

**B1's words** (the numbers are the candidates): 0-3 "round green slime blob monster with a glossy
highlight, two small dark eyes, sitting still, front view"; 4-7 "small green jelly slime, dome shaped,
shiny, cute dark eyes, front view"; 8-11 "purple cave bat flying, wings spread wide, small round body,
pointed ears, tiny fangs, front view"; 12-15 "dusky violet bat with leathery wings outstretched, round
furry body, glowing eyes, front view"; 16-20 "marsh wisp, a small floating ghostly flame spirit of pale
blue light, teardrop shape with a curling tip, two small dark eyes, glowing"; 21-24 "will-o-the-wisp, a
little hovering pale cyan flame with a soft white core and two dark eyes, glowing"; 25-29 "white farm
hen standing, seen from the side facing left, red comb and wattle, yellow beak and legs, plump body";
30-33 "white chicken in side view facing left, round fluffy body, small red comb, orange beak, two thin
legs"; 34-36 "very small orange butterfly with wings open, seen from above, tiny dark body, small in the
middle of the canvas"; 37-38 "very small yellow and orange butterfly, wings spread, seen from above,
tiny"; 39-41 as 34-36 in blue; 42-43 "very small pale blue butterfly, wings spread, seen from above,
tiny"; 44-47 "thorny bramble bush, tangled dark green stems with sharp thorns and a few small red
berries, round clump"; 48-49 "prickly briar patch, tangled thorny vines in dark green and brown, a few
red berries, round clump"; 50-54 "small green goblin archer, pointed ears, big head, leather hood, red
tunic, holding a short wooden bow, standing facing the viewer"; 55-57 "little goblin bowman with green
skin and long pointy ears, brown leather vest, short bow in hand, standing facing the viewer"; 58-61
"straw training dummy on a wooden post, burlap sack head, straw body tied with rope, crossbar arms,
front view"; 62-63 "sword practice dummy, a stuffed burlap figure on a stake, rope bindings, front
view".

**B2's words:** 0-7 and 60-61 "fluffy white sheep in side view facing left, cream woolly body filling
the width, small dark face and dark legs, standing"; 8-15 "woolly farm sheep seen from the side, head
on the left, round cloud of cream wool, black face and ears, four short black legs"; 16-23 and 62-63
"plump dairy cow in side view facing left, white with brown patches, pink muzzle, small horns, four
legs, standing, body filling the width"; 24-31 "cute farm cow seen from the side, head on the left,
brown and white spotted coat, pink nose, short horns, swishing tail on the right"; 32-35 the first
sheep's words with "head lowered to the grass grazing"; 36-39 the first cow's the same; 40-45 "straw
training dummy on a single wooden post, burlap sack head, straw-stuffed body tied with rope, a crossbar
for arms, front view, tall and thin"; 46-51 "sword practice dummy, a stuffed burlap figure tied to a
wooden stake, rope bindings, round sack head, front view"; 52-59 "small green goblin archer, short and
squat, pointed ears, big head, leather hood, red tunic, short wooden bow, standing facing the viewer,
as small as a child". Asked to face left, most animals face right: the script mirrors them.

**B3's words:** 0-7 and 24-27 "the Iron Warden, a huge hulking suit of dark iron armour standing
guard, broad pauldrons, a great helm with a narrow black visor slit, thick iron arms hanging at its
sides, heavy iron boots, steel grey with blue-grey shading, front view, filling the canvas"; 8-15 and
28-31 "empty animated knight armour, a giant iron golem knight, round iron helm with a dark visor slit,
massive riveted chest plate, big gauntlets, stocky iron legs, grey steel, front view, standing,
filling the canvas"; 16-23 "ancient guardian of a keep, a tall stocky iron sentinel in plate armour
with a bucket helm and one dark eye slit, a faded blue cloth sash, arms at its sides, front view,
filling the canvas"; 32-39 and 56-59 "the Crypt Shade, a large hooded ghost of deep violet shadow
floating above the ground, a ragged cloak that tapers to a wisp at the bottom, two small glowing pale
blue eyes in the dark hood, short ghostly arms, front view, filling the canvas"; 40-47 and 60-63 "a
plump round phantom of dark purple smoke, egg shaped body with a pointed wispy tail below, two glowing
pale cyan eyes, two stubby arms, floating, front view, filling the canvas"; 48-55 "spectre of an old
crypt, a wide violet hooded wraith hovering, tattered robe edges, dark face with two pale glowing eyes,
arms outstretched a little, front view, filling the canvas".

**Spent in phase B: 51 generations** (the plan's estimate 70 with retries, cap 110). The balance
before was 1,926; after, 1,875.

## What phase B used (the fitting script: hand edits in **bold**)

| Sheet | Frames, in order | From |
|---|---|---|
| `slime` | rest, wide, hop | B1's 0; **wide: three body rows out and the middle two columns doubled; hop: two body rows doubled and a column out each side** (B4's hop hardly moved) |
| `bat` | rest, up, down | B5's frame 1 (wings folded about it), B5's 2 (raised), B1's 12 (spread) |
| `wisp` | a, b, flare | B1's 16, B6's frame 0 (its tip swayed), **B1's 16 with every colour lifted toward white** |
| `goblin` | front, front_draw, back, side, side_draw | B17's south, B18's south frame 0 (the bow held across before it), B17's north, B17's west, B18's west frame 3 |
| `warden` | stand, step, gaze, stunned | B13's frames 0 and 2, **frame 0 with its two eye slits lit gold**, B14's frame 2 |
| `shade` | drift_a, drift_b, bound | B3's 48, B15's frame 1, B16's frame 1 (its eyes shut), each on row 38 |
| `animals` | sheep, sheep_walk, sheep_graze, cow, cow_walk, cow_graze, sheep_blink, cow_blink | B2's 7, B9's 1, B10's 2; B2's 16, B11's 1, B12's 2; mirrored to face left; **the blinks: the eyes painted the face's own colour** |
| `critters` | chicken, chicken_peck, chicken_walk, butterfly_open, butterfly_closed, bluefly_open, bluefly_closed, chicken_blink | B1's 27, B7's 1, B8's 1, mirrored to face left; B1's 34 and 39, **closed: the wings folded to the body's four middle columns**; **the blink: the eye painted the feathers' colour** |
| `dummy` | dummy | B2's 41 |
| `brambles` | brambles | B1's 47, **lightened: each black pixel inside the clump a dark leaf green and every green a step lighter** (PixelLab drew it half in black; it read as a hole in the grass) |

**The palette.** The creatures' violets, pale blues and slime greens lie far from phase A's 48: the
fitting script adds 24 colours they draw (brought down by the same k-means, each colour weighed by
how often it is drawn, from those lying more than about 8 units from the 48) after phase A's, which
stay as they were. The master palette is 72.

## Phase C: items, crops and the small things of the world (2026-11-28)

**The style pictures** (all three calls, 16x16 each, so the calls are 16 px): the wanderer's
`south.png` and `east.png`, phase A's villagers as drawn (A9's candidates 1, 9, 42: Bram, Tilda,
Oda), and phase B's slime, hen and brambles as drawn (B1's candidates 0, 27, 47). No palette (phase
A's finding): the fitting script brings the picks onto the master palette. The shared `description`
of all three: "small item icon or prop of a cosy medieval farming RPG, tiny cosy medieval farming
RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours,
light from the top left".

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| C1 | `create_1_direction_object` | 64 `item_descriptions` (below): the icons from the sword to the cloth | top-down, the eight style pictures | 10 | object `7e9d44ca-60cb-4ea7-a370-8856af04ff39`, all 64 in `phase-c/C1/` |
| C2 | `create_1_direction_object` | 64 (below): the last icons, then crops, soil, forage, rocks, breakables, furnishings, and six second tries | the same | 10 | object `d5480481-ef10-4c08-8dbc-9fddedd00092`, `phase-c/C2/` |
| C3 | `create_1_direction_object` | 64 (below): the placeables, the crystal switches, the torch, and second tries of the hard ones | the same | 10 | object `c5c6632c-54e4-4ad9-b839-4f575b19248c`, `phase-c/C3/` |

**The words, slot by slot.** The number is the candidate; the name in code type is the fitting
script's, not sent. A slot marked *(icon)* began with "item icon, "; one marked *(S)* ended with ", tiny cosy medieval farming RPG sprite, dark outline, warm earthy colours, light from the top left"; one
marked *(T)* (a ground tile) ended with ", flat ground texture seen from straight above, no outline, warm earthy colours".

**C1:** 0 `sword` "short practice sword with a pale wooden blade, small crossguard and brown leather grip, pointing up" *(icon)*; 1 `bow` "wooden short bow with a taut string, held upright" *(icon)*; 2 `arrows` "one wooden arrow with a steel tip and white feather fletching, diagonal" *(icon)*; 3 `bomb` "round black iron bomb with a short lit fuse sparking on top" *(icon)*; 4 `key` "small brass key with a round bow" *(icon)*; 5 `coin` "single shiny gold coin, round, seen from the front" *(icon)*; 6 `heart` "plump red heart, glossy highlight" *(icon)*; 7 `heart_container` "big red heart in a gold frame, a heart container" *(icon)*; 8 `heart_piece` "one quarter piece of a red heart, a wedge shaped heart piece with a gold rim" *(icon)*; 9 `gem` "green emerald gem, faceted, glinting" *(icon)*; 10 `shuttle` "wooden weaver's shuttle, boat shaped and pointed at both ends, red yarn wound in its middle, lying horizontally" *(icon)*; 11 `lantern` "small hand lantern of brass with glass panes and a glowing candle inside, a ring handle on top" *(icon)*; 12 `iron_sword` "steel sword with a bright blade, iron crossguard and dark grip, pointing up" *(icon)*; 13 `berries` "a handful of wild red berries with two green leaves" *(icon)*; 14 `mushroom` "two brown forest mushrooms with pale stems" *(icon)*; 15 `bread` "round loaf of golden brown bread with a scored crust" *(icon)*; 16 `blossom` "pink cherry blossom flower with five petals and a yellow middle" *(icon)*; 17 `tea` "white teacup of pink cherry blossom tea on a saucer, steam rising" *(icon)*; 18 `hoe` "farming hoe, wooden handle diagonal, flat iron blade at the top" *(icon)*; 19 `watering_can` "grey tin watering can with a long spout, seen from the side, spout to the right" *(icon)*; 20 `water` "single blue water droplet, shiny" *(icon)*; 21 `turnip` "white and purple turnip with green leafy top" *(icon)*; 22 `carrot` "orange carrot with a green leafy top, diagonal" *(icon)*; 23 `wheat` "a bundle of golden wheat stalks tied with string" *(icon)*; 24 `potato` "brown potato with small eyes" *(icon)*; 25 `pumpkin` "round orange pumpkin with a green stem" *(icon)*; 26 `turnip_seeds` "small brown cloth seed pouch tied with string, a little white and purple turnip beside it" *(icon)*; 27 `carrot_seeds` "small brown cloth seed pouch tied with string, a little orange carrot beside it" *(icon)*; 28 `wheat_seeds` "small brown cloth seed pouch tied with string, a little golden wheat ear beside it" *(icon)*; 29 `potato_seeds` "small brown cloth seed pouch tied with string, a little brown potato beside it" *(icon)*; 30 `pumpkin_seeds` "small brown cloth seed pouch tied with string, a little orange pumpkin beside it" *(icon)*; 31 `roast_turnip` "roasted turnip halves, golden brown and steaming, on a small wooden plate" *(icon)*; 32 `soup` "bowl of creamy mushroom soup, a mushroom slice floating, steam rising" *(icon)*; 33 `stew` "wooden bowl of hearty vegetable stew with carrot and potato chunks" *(icon)*; 34 `pie` "slice of pumpkin pie, orange filling and golden crust" *(icon)*; 35 `jam` "small glass jar of red berry jam with a cloth lid tied with string" *(icon)*; 36 `cake` "slice of carrot cake with white frosting and a tiny carrot on top" *(icon)*; 37 `shepherds_pie` "shepherd's pie in a small baking dish, golden mashed potato crust" *(icon)*; 38 `cattail_root` "pale cattail root, a knobbly white root with thin rootlets" *(icon)*; 39 `marsh_berries` "a handful of dark blue marsh berries with a leaf" *(icon)*; 40 `bog_mushroom` "two pale blue-grey bog mushrooms with thin stems" *(icon)*; 41 `marsh_stew` "bowl of green marsh stew with reeds and berries, steam rising" *(icon)*; 42 `wisp_ember` "small glowing ember of pale blue ghost fire, a floating spark of cold light" *(icon)*; 43 `ember_tea` "teacup of tea glowing faintly pale blue, steam rising" *(icon)*; 44 `pickaxe` "mining pickaxe, wooden handle diagonal, grey iron head across the top" *(icon)*; 45 `stone` "chunk of grey stone" *(icon)*; 46 `copper_ore` "lump of rock with orange copper ore" *(icon)*; 47 `coal` "lump of black coal" *(icon)*; 48 `iron_ore` "lump of rock with rusty reddish brown iron ore" *(icon)*; 49 `gold_ore` "lump of rock with shiny gold nuggets" *(icon)*; 50 `crystal` "cluster of pale blue quartz crystals" *(icon)*; 51 `wood` "two chopped wooden logs stacked" *(icon)*; 52 `copper_bar` "ingot of shiny orange copper, a trapezoid bar" *(icon)*; 53 `iron_bar` "ingot of grey iron, a trapezoid bar" *(icon)*; 54 `gold_bar` "ingot of shiny gold, a trapezoid bar" *(icon)*; 55 `sprinkler` "small brass garden sprinkler: a short pipe on a round iron base with a nozzle head on top spraying blue water drops" *(icon)*; 56 `miners_lantern` "miner's lantern, a sturdy iron lantern with a bright yellow flame and a hook on top" *(icon)*; 57 `fibre` "a bundle of green plant fibre strands tied in the middle" *(icon)*; 58 `hay` "a small bale of golden hay tied with twine" *(icon)*; 59 `kit` "rolled building plan, a parchment scroll tied with a red ribbon, a small hammer across it" *(icon)*; 60 `egg` "one white hen's egg, cream coloured" *(icon)*; 61 `wool` "a fluffy ball of cream white sheep's wool" *(icon)*; 62 `milk` "small glass bottle of white milk with a cork" *(icon)*; 63 `cloth` "a folded bolt of cream woven cloth" *(icon)*.

**C2:** 0 `fried_egg` "fried egg on a small pan, white with a round yellow yolk" *(icon)*; 1 `omelette` "golden folded omelette on a small plate" *(icon)*; 2 `custard` "small bowl of yellow custard with a sprinkle of spice" *(icon)*; 3 `hen` "head and body of a buff farm hen with a red comb, facing left, small portrait" *(icon)*; 4 `sheep` "cream woolly sheep with a dark face, standing, facing left, small and round" *(icon)*; 5 `cow` "brown and white dairy cow, standing, facing left, small and round" *(icon)*; 6 `axe` "wood axe, wooden handle diagonal, grey iron blade on one side at the top" *(icon)*; 7 `c_seeded` "a few planted seeds in a tiny brown dirt mound, very small in the middle of the canvas" *(S)*; 8 `c_sprout` "tiny green seedling sprout with two round leaves" *(S)*; 9 `c_withered` "small wilted brown dead seedling, drooping" *(S)*; 10 `c_turnip_growing` "young turnip plant, a low clump of leafy green tops" *(S)*; 11 `c_turnip_ripe` "ripe turnip in the ground, its big round white and purple top showing under leafy greens" *(S)*; 12 `c_carrot_growing` "young carrot plant, a small clump of feathery green leaves" *(S)*; 13 `c_carrot_ripe` "ripe carrot plant, tall feathery green leaves with the orange top of a carrot showing at the ground" *(S)*; 14 `c_wheat_growing` "young green wheat stalks, a small upright clump" *(S)*; 15 `c_wheat_ripe` "ripe golden wheat stalks with heavy ears, a full upright clump" *(S)*; 16 `c_potato_growing` "young potato plant, a low round bush of green leaves" *(S)*; 17 `c_potato_ripe` "potato plant with small white flowers, a brown potato peeking out at its foot" *(S)*; 18 `c_pumpkin_growing` "young pumpkin vine with big green leaves and a small green pumpkin" *(S)*; 19 `c_pumpkin_ripe` "big ripe orange pumpkin on its vine with green leaves" *(S)*; 20 `s_bare` "square tile of dry light brown bare farm soil filling the whole square edge to edge" *(T)*; 21 `s_bare_b` "square tile of dry light brown bare farm soil with a few small pebbles, filling the whole square edge to edge" *(T)*; 22 `s_tilled` "square tile of freshly tilled brown soil in neat horizontal furrows, filling the whole square edge to edge" *(T)*; 23 `s_watered` "square tile of wet dark tilled soil, very dark brown damp furrows, filling the whole square edge to edge" *(T)*; 24 `f_berries` "wild berry bush, a small round green bush with clusters of red berries" *(S)*; 25 `f_mushrooms` "a cluster of three brown forest mushrooms growing from moss" *(S)*; 26 `f_blossoms` "a small pile of fallen pink cherry blossom petals on the ground" *(S)*; 27 `f_cattails` "a clump of cattail reeds with brown velvet heads" *(S)*; 28 `f_marsh_berries` "a low marsh shrub with clusters of dark blue berries" *(S)*; 29 `f_bog_mushrooms` "a cluster of pale blue-grey bog mushrooms growing from wet moss" *(S)*; 30 `f_mushrooms_picked` "a small patch of green moss with a few tiny cut mushroom stalks" *(S)*; 31 `f_blossoms_picked` "three scattered pink petals on the ground, very small" *(S)*; 32 `r_stone` "grey cave rock, a chunky rounded boulder of grey stone" *(S)*; 33 `r_copper_ore` "grey cave rock with veins and nuggets of orange copper ore" *(S)*; 34 `r_coal` "grey cave rock with lumps of black coal in it" *(S)*; 35 `r_iron_ore` "grey cave rock with rusty reddish brown iron ore chunks in it" *(S)*; 36 `r_gold_ore` "grey cave rock with shiny gold nuggets in it" *(S)*; 37 `r_crystal` "grey cave rock with pale blue crystals growing out of it" *(S)*; 38 `r_ladder` "a square hole in a stone floor with the top of a wooden ladder leading down into darkness, seen from above" *(S)*; 39 `r_lift` "a mine lift, an iron cage gate with vertical bars in a heavy wooden frame, front view" *(S)*; 40 `r_rock` "small grey field rock lying in the grass" *(S)*; 41 `r_boulder` "large round grey boulder with cracks" *(S)*; 42 `r_great_boulder` "huge mossy grey boulder, cracked, green moss on its top" *(S)*; 43 `b_grass` "a tall tuft of green grass" *(S)*; 44 `b_grass_cut` "short cut grass stubble, a low tuft" *(S)*; 45 `b_pot` "a round clay pot with a wide mouth" *(S)*; 46 `b_branch` "a fallen dry twig branch lying on the ground" *(S)*; 47 `b_stump` "an old tree stump with roots, rings on top" *(S)*; 48 `b_weeds` "a clump of leafy green weeds" *(S)*; 49 `b_bush` "a small round leafy green bush" *(S)*; 50 `b_log` "a fallen wooden log lying horizontally, bark and a ringed end" *(S)*; 51 `k_workbench` "a sturdy wooden workbench with a saw and a hammer on top, front view" *(S)*; 52 `k_furnace` "a small stone smelting furnace with a dark arched opening, cold, front view" *(S)*; 53 `k_furnace_lit` "a small stone smelting furnace with orange fire glowing in its arched opening, front view" *(S)*; 54 `k_chest` "a wooden storage chest with iron bands and a lock, front view" *(S)*; 55 `k_lamp` "a small brass oil lamp with a lit flame on a round dish" *(S)*; 56 `k_rug` "long rectangular woven rug with red and cream stripes, seen from above, lying horizontally, filling the width" *(S)*; 57 `k_blanket` "a folded cream wool blanket with a brown stitched border, seen from above" *(S)*; 58 `r_stone` "rounded grey rock with a flat top, chunky, cracks" *(S)*; 59 `b_log` "a short cut log lying on its side, brown bark, pale rings on its end" *(S)*; 60 `k_workbench` "a small carpenter's table with tools on it, front view" *(S)*; 61 `k_chest` "a small wooden treasure chest with brass corners, front view" *(S)*; 62 `b_pot` "a brown clay jar, round, front view" *(S)*; 63 `b_stump` "a short tree stump, cut flat, brown bark, pale top" *(S)*.

**C3:** 0 `p_dirt_path` "square tile of packed brown dirt path filling the whole square edge to edge" *(T)*; 1 `p_stone_path` "square tile of grey cobblestones filling the whole square edge to edge" *(T)*; 2 `p_wood_path` "square tile of wooden plank boardwalk, planks running across, filling the whole square edge to edge" *(T)*; 3 `p_fence` "a section of wooden farm fence, two posts joined by two horizontal rails, front view, filling the width" *(S)*; 4 `p_gate` "a wooden farm gate between two posts, front view, filling the width" *(S)*; 5 `p_wooden_flooring` "square tile of light wooden floorboards filling the whole square edge to edge" *(T)*; 6 `p_stone_flooring` "square tile of pale stone floor slabs filling the whole square edge to edge" *(T)*; 7 `p_hedge` "a square trimmed green hedge block" *(S)*; 8 `p_bench` "a wooden garden bench, front view" *(S)*; 9 `p_lamp_post` "a black iron garden lamp post with an unlit lantern on top, tall and thin" *(S)*; 10 `p_lamp_post_lit` "a black iron garden lamp post with a glowing yellow lantern on top, tall and thin" *(S)*; 11 `p_flower_bed_red` "a small square flower bed of red tulips in dark soil" *(S)*; 12 `p_flower_bed_yellow` "a small square flower bed of yellow flowers in dark soil" *(S)*; 13 `p_flower_bed_blue` "a small square flower bed of blue flowers in dark soil" *(S)*; 14 `p_oak_sapling` "a tiny oak seedling, a thin twig with two small leaves in a small dirt mound" *(S)*; 15 `p_oak_sapling_1` "a small young oak sapling, a thin stem with a few green leaves" *(S)*; 16 `p_oak_sapling_2` "a young oak sapling with a small round leafy green crown on a thin trunk" *(S)*; 17 `p_cherry_sapling` "a tiny cherry seedling, a thin reddish twig with two small leaves in a small dirt mound" *(S)*; 18 `p_cherry_sapling_1` "a small young cherry sapling, a thin reddish stem with a few leaves and one pink bud" *(S)*; 19 `p_cherry_sapling_2` "a young cherry sapling with a small round crown of pink blossoms on a thin trunk" *(S)*; 20 `p_hand` "an open hand, palm facing the viewer, fingers spread, tan skin, a simple pointer icon" *(S)*; 21 `x_red` "a glowing red crystal gem standing on a small grey stone pedestal" *(S)*; 22 `x_blue` "a glowing blue crystal gem standing on a small grey stone pedestal" *(S)*; 23 `x_white` "a glowing white crystal gem standing on a small grey stone pedestal" *(S)*; 24 `t_brazier` "a stone brazier, a wide grey stone bowl on a short pedestal, cold and empty, front view" *(S)*; 25 `t_flame_a` "a bright campfire flame, orange and yellow tongues of fire, front view" *(S)*; 26 `t_flame_b` "a flickering fire flame leaning a little to the left, orange and yellow, front view" *(S)*; 27 `sprinkler` "lawn sprinkler made of brass: a round base, a short upright pipe, a spinning nozzle on top throwing arcs of blue water drops" *(icon)*; 28 `sprinkler` "small metal garden sprinkler head on a stake, spraying fine blue water to both sides" *(icon)*; 29 `kit` "a blueprint plan, a rolled blue paper scroll tied with string, a building drawn on it" *(icon)*; 30 `kit` "a wooden crate of building parts: planks, nails and a rolled plan sticking out" *(icon)*; 31 `p_hand` "a pointing hand cursor, white glove with dark outline, index finger raised" *(S)*; 32 `p_hand` "an open palm hand, tan skin, fingers up, front view, simple" *(S)*; 33 `s_bare` "square tile of plain light brown earth, flat dirt filling the whole square edge to edge" *(T)*; 34 `s_tilled` "square tile of dug brown garden soil with furrows, filling the whole square edge to edge" *(T)*; 35 `s_watered` "square tile of watered dark brown garden soil, wet and almost black, furrows, filling the whole square edge to edge" *(T)*; 36 `r_ladder` "top of a wooden ladder sticking out of a dark square pit in a stone floor" *(S)*; 37 `r_lift` "a wooden mine elevator cage with an iron grille door, front view" *(S)*; 38 `p_fence` "a wooden fence: one post in the middle and two rails crossing the whole width, front view" *(S)*; 39 `p_gate` "a small wooden garden gate of vertical slats, front view, filling the width" *(S)*; 40 `k_rug` "long woven rug with a red border and cream middle, seen from above, horizontal" *(S)*; 41 `c_seeded` "small brown mound of freshly sown soil with three seeds" *(S)*; 42 `heart_piece` "a red heart cut in four, one piece of it, with a gold edge" *(icon)*; 43 `shuttle` "weaver's wooden shuttle with a spool of red thread, horizontal" *(icon)*; 44 `wisp_ember` "a little pale blue flame ember, glowing, round" *(icon)*; 45 `fibre` "a twisted coil of green plant fibre rope" *(icon)*; 46 `hen` "plump buff farm hen standing, side view facing left, red comb, small" *(icon)*; 47 `sheep` "fluffy cream sheep head with a dark face and ears, front view" *(icon)*; 48 `cow` "brown and white cow head with small horns and a pink muzzle, front view" *(icon)*; 49 `pickaxe` "pickaxe with a wooden handle and a grey iron double pointed head" *(icon)*; 50 `hoe` "garden hoe with a long wooden handle and a small square iron blade" *(icon)*; 51 `watering_can` "grey metal watering can with a long spout to the right and a handle on top" *(icon)*; 52 `axe` "wood axe with a brown handle and a grey iron blade, diagonal" *(icon)*; 53 `lantern` "brass lantern with a glowing flame and a ring handle" *(icon)*; 54 `miners_lantern` "iron miner's lamp with a hook and a bright yellow flame behind glass" *(icon)*; 55 `water` "blue water drop with a white shine" *(icon)*; 56 `tea` "pink tea in a cup, steam" *(icon)*; 57 `k_blanket` "a cream wool blanket spread flat, a brown border, seen from above" *(S)*; 58 `k_lamp` "a candle in a brass holder with a lit flame" *(S)*; 59 `p_lamp_post` "an iron lamp post with a dark lantern on top, thin, tall" *(S)*; 60 `p_lamp_post_lit` "an iron lamp post with a bright yellow lit lantern on top, thin, tall" *(S)*; 61 `t_brazier` "a stone fire bowl on a stone pillar, empty, front view" *(S)*; 62 `t_flame_a` "fire flame, tall orange and yellow" *(S)*; 63 `t_flame_b` "fire flame, short wide orange and yellow" *(S)*.

**Spent in phase C: 30 generations** (the plan's estimate 90 with retries, cap 140). No call was
made again: the three calls' 192 candidates held a fitting picture of everything, the second tries
in C2 and C3 included. The balance before was 1,875; after, 1,845.

## What phase C used (the fitting script: hand edits in **bold**)

| Sheet | From |
|---|---|
| `items` | C1's 0 to 63 in their own order but the heart piece (C3's 42), the pickaxe (C3's 49) and the sprinkler (C3's 27); then C2's 0 to 6 (fried egg, omelette, custard, hen, sheep, cow, axe); **the bomb's dim frame the bomb darker; the copper and iron pickaxe, hoe, watering can and axe the plain ones with their grey iron in copper's and a blue steel's colours** |
| `crops` | C2's 7 to 19, in order |
| `soil` | C2's 20 to 23, **each one's opaque middle repeated to fill the cell** (PixelLab drew a clear rim) |
| `forage` | C2's 24 to 29; picked: **the berries turned to the leaves beside them; the cattails' heads taken off; two petals of the blossoms left**; C2's 30 (moss with cut stalks) for both mushrooms; **the berry bush and the marsh shrub lightened and their berries brightened** |
| `rocks` | C2's 32 to 42, in order |
| `breakables` | C2's 43 to 50; **the grass, cut grass, weeds and bush lightened** (near-black inside a leaf green, every green a step lighter) |
| `crafted` | workbench C2's 51, furnace C2's 52, **lit: its dark mouth filled with C2's 53's fire**, chest C2's 61, lamp C3's 58, **rug C2's 56 made two cells wide by repeating its middle columns, cut in two**, sprinkler C3's 27, blanket C3's 57 |
| `placed` | paths C3's 0 to 2 and floors 5, 6, **made whole** (the wood path's bluish edge column replaced); **the fence's post, rails, north and south pieces cut from C3's 3; the gate in a north-south run from the same wood**; gate C3's 4; hedge 7; bench 8; lamp post lit C3's 60, **unlit the same with its yellow panes dark glass**; flower beds 11 to 13; oak saplings 14 to 16, cherry 17 to 19; hand 20 |
| `crystal` | C3's 21 to 23, each on the frame's last row |
| `torch` | **the brazier C3's 24 on the frame's last row; lit, the flames C3's 62 and 63 stood in its bowl behind its rim** |

Not used: C1's 8 (a whole heart, not a piece), 44 (a thin pickaxe), 55 (a sprinkler like a lamp stand); C3's 25, 26 (campfires with
logs), 43, 46 to 48 (the second tries of the shuttle and the animals), 50 to 57, 59, 61 to 63
(second tries no better than the first), and the second tries of the soil, the ladder, the lift,
the fence, the gate, the rug and the seed.

**The palette.** The items' reds, pinks and yellows, the pale blues of water and ice, and more of
the soil's, the wood's and the plants' browns and greens lie far from the 72: the fitting script adds
32 colours they draw (the same k-means, from those more than about 8 units from the 72), after a
`# phase C:` line. The master palette is 104; the first 72 are as they were.


## Phase D: the ground, the water, the edges and the trees (2026-11-28)

**The style picture** (`phase-d/style_d.png`, 256x176, made by script, no generation): phases A to
C's art as drawn in the game standing on a plain field of the palette's `86a151` with specks of
`698645` and `90b862`, and a path of plain earth in the browns of phase C's dirt path (`b18960`,
`9a744e`, `805c39`): five villagers and the wanderer on the path; the slime, the hen, the sheep, the
cow, the brambles, the breakables, the field rocks, forage, a strip of tilled soil with crops, the
stone path, the hedge and the gate on the grass. No pack art.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| D1 | `create_topdown_tileset`, pro | lower "packed light brown dirt path, warm earthy, a few small pebbles, tiny cosy medieval farming RPG"; upper "soft light green meadow grass, short and even, small tufts, tiny cosy medieval farming RPG" | 16 px, `style_image_url` the style picture, raggedness 0.35, transition 0, both walkable, medium detail, medium shading, view high top-down | 15 | tileset `bd572ed3-7838-433c-b60f-13e2af3cbb34` (base tiles: path `493ed186-c2c1-420b-8b5d-1dc265d970ab`, grass `92876eeb-7407-455d-928b-90b270344665`), 16 tiles in `phase-d/D1/sheet.png` with `metadata.json`; 9 colours, the grass `7e9c47`, the path `ae8058`. Shown to the user at the phase's first stop |
| D2 | `create_topdown_tileset`, pro | lower "calm clear pond water, soft blue with a few light ripples, tiny cosy medieval farming RPG"; upper D1's grass (`upper_base_tile_id` `92876eeb-...`, pasted exactly); transition "a low bank of brown earth with a thin line of white foam where it meets the water" | 16 px, transition 0.25, the style picture, water not walkable, medium detail, medium shading | 15 | tileset `d2dd084e-a557-41b9-a89c-6652d1854402` (water base tile `f8ea11bd-48b0-409a-a439-677526fa933f`), `phase-d/D2/sheet.png` with `metadata.json`: the water `5984a6` with a few light ripples, a bank of earth a few pixels deep and a line of cream foam |
| D3 | `create_tiles_pro`, style mode | 16 numbered tiles (below) | `style_images`: D1's quiet grass, its path, a grass edge, phase C's stone path and stone floor (`phase-d/style_tiles/`), `outline_mode` segmentation | 10 | tiles `88992c73-23e2-4a83-80c5-9600207cd4f6`, `phase-d/D3/tile_0..15.png` |
| D4 | `create_tiles_pro`, style mode | 16 numbered tiles (below): walls, pillars, the pit's far wall, the quarry's faces, the mine's mouth, the ladder, and second tries | `style_images`: D3's dungeon floor, flagstones, quarry earth and stone face, and D1's quiet grass; `outline_mode` outline | 10 | tiles `65257f53-3d3a-4004-8816-6404b9a33b0b`, `phase-d/D4/tile_0..15.png` |
| D5 | `create_1_direction_object` | shared "tiny flat detail lying on the ground, seen from straight above, very small and subtle, few pixels, soft colours, tiny cosy medieval farming RPG"; 64 `item_descriptions` (below): the 26 ground details, three lily pads, and second tries | 16 px, top-down; style pictures the wanderer's south, phase C's tall grass, cut grass, fallen blossoms, field rock and bog mushrooms; no palette | 10 | object `91b87da7-a38e-46cf-b9f5-8aa601c33ddb`, all 64 in `phase-d/D5/` |
| D6 | `create_1_direction_object` | shared "a tree standing on the ground, trunk foot at the bottom middle of the canvas," + the style sentence; 16 `item_descriptions` (below) | 48 px (the style pictures padded to 48x48: the wanderer and Bram at its foot for scale, phase C's oak and cherry saplings, bush and great boulder); top-down; no palette | 10 | object `969b41a6-b178-48e3-8cc8-080ade3db12e`, all 16 in `phase-d/D6/` |

**D3's words:** 1). dungeon floor of dark grey worn flagstones, square stones with thin dark joints 2). raised walkway of large pale grey flagstones, square stones with dark joints 3). soft wet marsh ground, flat dark moss green, a little damp 4). packed brown quarry earth with small grey grit 5). wooden boardwalk, planks running top to bottom 6). wooden boardwalk, planks running left to right 7). a deep dark pit, black hole with stone rim 8). stone stairway going down into darkness, steps seen from above 9). short grey stone steps going up, seen from above 10). earth cliff face, vertical wall of packed brown earth with roots and stones 11). cut stone cliff face, vertical wall of grey stone blocks 12). thick tall green reeds in shallow water, seen from above 13). dense marsh reeds with brown cattail heads, seen from above 14). top of a rough grey rock wall seen from above, cracked stone 15). top of a rocky outcrop of grey stone seen from above 16). calm clear soft blue pond water with light ripples. (The files count from 0: `tile_0` is 1).)

**D4's words:** 1). top of a thick dungeon wall seen from above, dark grey stone blocks 2). a square stone pillar seen from above, grey cut stone with a dark rim 3). a deep black pit whose far wall of grey stone shows along its top edge, darkness below 4). the face of a rough grey rock wall in a quarry, cracked stone, seen from the front 5). a mine entrance, a dark arched opening cut into a grey rock face with wooden beams 6). a wooden ladder leaning up a grey rock wall, seen from the front 7). soft marsh ground, plain dull moss green with a few darker damp spots 8). dungeon floor of dark grey square flagstones, the joints on the edges of the tile 9). top of a rough grey rock wall seen from above, plain cracked stone 10). a stone pillar seen from above, round grey column top 11). dark grey dungeon flagstone floor, four stones, worn and plain 12). the face of a packed brown earth bank, roots and small stones 13). the face of a quarry wall of grey rock above brown earth 14). a mine entrance, black opening in grey rock with a timber frame 15). plain soft green marsh moss ground, quiet 16). a pale grey raised stone walkway of flagstones, plain.

**D5's words, slot by slot:** 0 "a small patch of three-leaf clover lying flat, tiny"; 1 "two tiny clover leaves lying flat"; 2 "three tiny white daisies with yellow middles, flat on the ground"; 3 "a few tiny yellow buttercup flowers, flat on the ground"; 4 "a few short thin green grass blades"; 5 "a small sparse tuft of short green grass blades"; 6 "a soft patch of lighter sunlit green grass, a few pale strokes"; 7 "a soft patch of darker shaded green grass, a few dark strokes"; 8 "two tiny grey pebbles"; 9 "a small worn bare spot of brown earth"; 10 "three tiny grey pebbles on dirt"; 11 "two faint short cart ruts, thin dark lines in dirt"; 12 "a tiny green weed sprig"; 13 "a small patch of pale sandy specks"; 14 "one small flat grey stone set in the ground"; 15 "a few tiny dark specks of grit"; 16 "a thin dark crack in a stone floor"; 17 "a small patch of green moss"; 18 "a few specks of pale dust"; 19 "a short thin crack in pale flagstone"; 20 "a few tiny grey stones and grit"; 21 "small crumbs of rock rubble"; 22 "a thin dark crack in brown earth"; 23 "a small patch of dark green bog moss"; 24 "a small dark damp patch of mud"; 25 "a tiny marsh grass sprig"; 26 "a green lily pad floating on water, seen from above, with a notch"; 27 "two small green lily pads floating on water, seen from above"; 28 "a green lily pad with a small pink water lily flower, seen from above"; 29 "clover leaves, three tiny green trefoils, flat"; 30 "a single tiny clover"; 31 "two tiny white daisies, flat"; 32 "two tiny yellow buttercups, flat"; 33 "three short thin grass blades"; 34 "a sparse tuft of short grass"; 35 "a few pale yellow-green strokes of sunlit grass"; 36 "a few dark green strokes of shaded grass"; 37 "one tiny grey pebble and a smaller one"; 38 "a worn spot of bare earth, small"; 39 "tiny pebbles scattered on dirt"; 40 "faint ruts in a dirt path"; 41 "a little green sprout on a path"; 42 "pale sand specks"; 43 "a small flat stepping stone"; 44 "dark grit specks"; 45 "a hairline crack in stone"; 46 "a tuft of moss on stone"; 47 "pale dust specks"; 48 "a crack in a flagstone"; 49 "grit and tiny stones"; 50 "rubble crumbs"; 51 "a crack in packed earth"; 52 "bog moss tuft"; 53 "a damp dark spot"; 54 "a reed sprig"; 55 "a round green lily pad, seen from above"; 56 "a big green lily pad, seen from above"; 57 "a lily pad with a white flower"; 58 "a tiny pink flower petal lying flat"; 59 "a small fallen green leaf lying flat"; 60 "a tiny brown twig lying flat"; 61 "a few tiny blue forget-me-not flowers, flat"; 62 "a tiny purple violet flower, flat"; 63 "a small grey mushroom ring, tiny, flat". (Slots 42 and 47 came back empty.)

**D6's words, slot by slot:** 0 "a small round broadleaf tree, a full round leafy green crown on a short brown trunk"; 1 "a big old oak tree, a wide lumpy dark green crown filling the canvas, a thick brown trunk with roots"; 2 "a small pine tree, a dense dark green conical fir with layered boughs and a short trunk"; 3 "a big cherry tree in full blossom, a wide round crown of soft pink blossoms, a brown trunk with roots"; 4 "a small cherry tree in blossom, a round crown of soft pink blossoms on a short trunk"; 5 "a weeping willow tree, long drooping green branches hanging down like a curtain, a short brown trunk with roots"; 6 "a small weeping willow, drooping light green fronds over a short trunk"; 7 "a small round broadleaf tree, bright leafy crown, short trunk, simple"; 8 "a big oak tree, broad round crown of green leaves with lighter tops, thick trunk"; 9 "a pine tree, tall dark green fir, pointed top, short trunk"; 10 "a big blossoming cherry tree, pink and white blossoms, dark brown trunk"; 11 "a small cherry tree, pale pink blossom crown, thin trunk"; 12 "a weeping willow by a pond, long hanging green fronds, gnarled roots"; 13 "a small willow, round drooping crown of thin green leaves"; 14 "a bushy broadleaf tree with a rounded crown"; 15 "a sturdy oak tree with a wide crown".

**Spent in phase D: 70 generations** (the plan's estimate 230 with retries, cap 330): D1 and D2 15 each, D3 to D6 10 each. No call was made again. The balance before was 1,845; after, 1,775.

## What phase D used (the fitting script: hand edits in **bold**)

| Sheet, place | From |
|---|---|
| atlas rows 0 and 8, grass by height | D1's whole grass tile, **quieted (its tufts' two dark marks taken to the mid green: the user's "quiet grass")**; **heights 1 to 7 the same tile with every colour brought by the ratio of that height's plain colour to the meadow's** (a little lighter on each rise, then olive, sand and pale stone) |
| row 1, stairs | D3's 9 (grey stone steps), every height |
| row 2, path | D1's whole path tile, every height |
| row 10, ledge | D3's 2 (pale flagstones), every height |
| row 4: dungeon floor, stairway, pit, pit with its far wall | D4's 11, D3's 8, **the pit the darkness of D4's 3, its rows 9 to 12 repeated down the cell** (D3's 7, PixelLab's own pit, is one round hole and made a crypt's trench a chain of holes), D4's 3 |
| row 5: dungeon wall, pillar | D4's 1, D4's 2 |
| row 11 and (5, 3), water | D2's whole water tile, **its brightest ripples taken to its soft one (the glints are the surface's, drawn in code); frames 2 to 4 the same with its ripples moved along four pixels a frame** (only the water moves) |
| (7, 6), lily pad | D5's 55, **its outline taken off** |
| (2, 22), closed canopy | **a square of the oak's crown (D6's 1), its clear corners filled from across it** |
| row 23: marsh, its solid twin, the two boardwalks, the two reeds | D4's 7 (twice), D3's 5, 6, 12, 13 |
| row 25: the quarry's earth and twin, rock wall, its face, the outcrop, the mine's mouth, the ladder | D3's 4 (twice), D4's 9, D4's 4, D3's 15, D4's 5, D4's 6 |
| `ground_edges.png`, fringe | **each piece made from D1's corner tiles by quarters: each quarter from the Wang tile of its own two sides, moved out toward them so the grass laps about five pixels over the path; only the green kept; the corner pieces half as far, the grass made to reach the very corner; heights 1 to 7 toned as the grass** |
| `ground_edges.png`, bank | **D2's corner tiles laid the same way, moved out by how far their grass reaches so the earth begins on the water cell's edge; all but the water kept and brought to two colours (the earth's lightest common brown `76472d`, the foam `dbd8cd`), never deeper than five pixels; a south bank, which D2 draws as one row of earth, given a broken line of foam** |
| `ground_edges.png`, faces | earth D4's 12, stone D3's 11, each its lowest twelve rows |
| `ground_details.png` | D5's 1, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 13, 43, 44, 45, 46, 18, 19, 49, 50, 51, 52, 53, 54 in `GroundDetails.FRAMES`' order; **each with its dark outline (or the square of ground it was drawn on) taken off, shrunk by whole steps to 44 pixels at most inside the cell's middle 14, and brought onto its own ground's colours** (the daisies and buttercups keep the master palette's white `fcf8ef` and yellow `e8cb44`; the dust the dungeon floor's own greys, the moss the marsh's dark greens, the quarry's marks its earth's browns) |
| `scenery.png` | broadleaf D6's 14, oak 1, pine 9, cherry 3, cherry_b 10, willow 5, willow_b 13, **each stood with its trunk's foot on (24, 45)** |

(The D3 and D4 numbers in this table count from 1, as their words do: D3's 9 is `D3/tile_8.png`.)

**The palette.** The ground's greens, the water's blues, the stone's greys and the blossoms' pinks
lie far from the 104: the fitting script adds 32 colours they draw (the same k-means, from those
more than about 8 units from the 104), after a `# phase D:` line. The master palette is 136; the
first 104 are as they were. Every picture of the phase is brought onto it, but the grass at the
heights above the meadow, which is the meadow's tile in another tone, as the pack's was.

## Phase E: buildings, interiors and the walls' relief (2026-11-28)

Built in the phase D session, at the user's word ("start phase E here"). **The style pictures:**
for the tile calls, five 16x16 tiles of the game as it stood after phase D (`phase-e/style_tiles/`:
the meadow's grass, the path, the dungeon floor, phase C's wooden and stone flooring); for the
object calls, the wanderer's south, phase C's workbench, chest, bench, pot, berry bush and field
rock and Bram's lower half (16x16), or the same padded to 32x32 and 48x48 with the people at the
foot for scale. No palette (phase A's finding): the fitting script brings the picks onto the
master palette.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| E1 | `create_tiles_pro`, style mode | 16 numbered tiles (below): five roof surfaces, the house walls, the chapel's, the barn's, the site | the five style tiles, `outline_mode` outline | 10 | tiles `60cbb529-2d09-474e-99f1-ef79e525faea`, `phase-e/E1/tile_0..15.png` |
| E2 | `create_tiles_pro`, style mode | 16 numbered tiles (below): floors, rug, doormat, inner walls, the walls' faces and tops, the ruin, the timber stack, the chapel's door, a pillar, a counter | the same | 10 | tiles `00c31ff5-ccc6-4ac5-a8e9-35106295a107`, `phase-e/E2/tile_0..15.png` |
| E3 | `create_1_direction_object` | shared "small prop or furnishing of a cosy medieval farming village," + the style sentence; 64 `item_descriptions` (below) | 16 px, top-down, eight style pictures | 10 | object `ec003872-141a-42f7-95ec-85dc8f0b4048`, all 64 in `phase-e/E3/` |
| E4 | `create_1_direction_object` | shared "a larger prop of a cosy medieval farming village, filling the canvas," + the style sentence; 16 descriptions (the well, the silo, the chapel's cross and a pillar, four ways each), the rest of the 64 the tool's own | 32 px, six style pictures padded to 32x32 | 10 | object `8be3b141-ce31-439e-9ea1-217afadb6010`, all 64 in `phase-e/E4/` |
| E5 | `create_1_direction_object` | shared "a village market stall, three cells wide and two tall, a wooden counter under a striped cloth awning, front view, filling the canvas width," + the style sentence; 16 descriptions of stalls | 48 px, six style pictures padded to 48x48 | 10 | object `f27b83e2-d3e9-490d-8973-010a6c2cbd51`, all 16 in `phase-e/E5/` |

**E1's words:** 1). clay roof tiles seen from the front, rows of rounded terracotta orange-red roof tiles 2). blue grey slate roof seen from the front, rows of overlapping slates 3). golden straw thatch roof seen from the front, thick bundled straw 4). wooden shingle roof seen from the front, rows of overlapping brown wooden shingles 5). roof of green painted wooden boards seen from the front, vertical boards 6). half-timbered upper house wall, cream plaster panels between dark brown wooden beams 7). half-timbered upper house wall with a small window of four warm glass panes in its middle 8). house ground floor wall of pale grey-beige stone blocks 9). house stone wall with a small square window of dark glass in its middle 10). a wooden plank house door with iron hinges, framed by stone 11). chapel wall of grey cut stone blocks 12). chapel wall of grey stone with a tall narrow arched window 13). barn wall of red-brown vertical wooden planks 14). barn loft door of red planks with a small four-pane window in its middle 15). a wide barn door of brown planks with a diagonal brace 16). dug brown earth of a building site with a few wooden stakes.

**E2's words:** 1). indoor floor of light brown wooden planks 2). a woven rug with red and cream stripes, filling the tile 3). a doormat of woven straw, filling the tile 4). interior house wall of cream plaster above a dark wooden skirting board, seen from the front 5). top of an interior timber wall seen from above, dark wooden beam 6). the front face of a dungeon wall of dark grey stone blocks 7). top of a dark grey stone dungeon wall seen from above 8). the front face of a ruined wall of mossy green-grey stone blocks 9). top of a mossy ruined stone wall seen from above 10). the front wall of a ruined hut of old weathered grey planks 11). a fallen broken thatch roof, old and mossy, seen from above 12). a stack of cut timber planks lying on dug brown earth 13). left half of a tall arched wooden chapel door with iron bands 14). the front face of an interior wall of timber planks 15). a short round stone pillar seen from the front 16). a market stall counter of wooden planks seen from the front.

**E3's words, slot by slot:** 0 "a small round leafy green tree with a short trunk"; 1 "a chunky grey rock"; 2 "a section of wooden fence, two posts and two rails, front view, filling the width"; 3 "a small wooden table, front view"; 4 "a wooden bed with a white pillow and a blue blanket, head at the top"; 5 "a wooden wall shelf with jars and books, front view"; 6 "a wooden barrel with iron hoops"; 7 "a stone hearth fireplace with a small fire, front view"; 8 "a small clump of red flowers with green leaves"; 9 "a small clump of yellow flowers with green leaves"; 10 "a small clump of blue flowers with green leaves"; 11 "a small tuft of green grass"; 12 "a few small grey pebbles"; 13 "two small orange mushrooms"; 14 "a small vegetable patch, leafy greens in dark soil"; 15 "a wooden crate"; 16 "a small wooden keg standing upright"; 17 "a bale of golden hay"; 18 "a stack of cut logs, ends showing"; 19 "an old tree stump"; 20 "an iron street lamp post with a lantern on top, tall and thin"; 21 "a standing stone, an old grey monolith with moss"; 22 "a wooden water bucket"; 23 "a washing line with white and blue clothes hanging, front view, filling the width"; 24 "a short wooden post"; 25 "a wooden chair, front view"; 26 "a wooden cupboard with two doors, front view"; 27 "a wooden weaving loom with red yarn"; 28 "a green plant in a clay pot"; 29 "a tall candle stand with a lit candle"; 30 "a wooden shop counter, front view, filling the width"; 31 "a small round wooden stool"; 32 "a tall wooden bookcase full of books"; 33 "a short brick chimney with a dark top"; 34 "a hanging wooden shop sign with a red apple painted on it"; 35 "a small round puff of grey chimney smoke"; 36 "a few cattail reeds with brown heads"; 37 "a small flat patch of green moss"; 38 "three wooden planks laid side by side on the ground, seen from above"; 39 "a mossy grey stone"; 40 "a wooden post with a hanging iron lantern, unlit"; 41 "a dark ragged hole in a thatch roof, seen from above"; 42 "a short piece of mine cart rails on wooden sleepers, seen from above"; 43 "a small pile of rock rubble"; 44 "a small vein of pale blue crystals in grey rock"; 45 "a wooden mine timber prop, an upright post with a crossbeam on top"; 46 "a wooden wall rack with a rake, a spade and a scythe hanging, front view"; 47 "grain sacks stacked on a wooden crate"; 48 "a wooden post with a hanging iron lantern glowing warm yellow"; 49 "a short round stone pillar, front view"; 50 "a wooden bed with a cream pillow and a red quilt, seen from above"; 51 "a stone fireplace with burning logs, front view"; 52 "a black iron lamp post with a glass lantern, tall and thin"; 53 "a rope washing line between two posts with shirts hanging"; 54 "a weaver's loom, wooden frame with threads"; 55 "a long wooden shop counter, front view"; 56 "a small stone chimney stack"; 57 "a small square wooden sign hanging from a bracket with an apple on it"; 58 "a rack of garden tools on a wooden board"; 59 "an oak keg on a stand"; 60 "a wooden table with a cloth, front view"; 61 "a wooden shelf with pots"; 62 "a tall wooden wardrobe, front view"; 63 "a bookshelf with colourful books".

**E4's words, slots 0 to 15:** "a round stone village well with a small wooden roof and a bucket on a rope"; "a round wooden grain silo with a conical shingle roof"; "a wooden cross on a chapel gable, wide"; "a tall round stone pillar, a column with a base and a capital, front view"; "an old stone well with a wooden crank"; "a tall wooden silo with iron bands and a pointed roof"; "a stone cross on top of a chapel roof"; "a grey stone column, front view"; "a round well of grey stones, a little wooden roof on two posts"; "a farm silo, round tower of planks with a cone roof"; "a small wooden church cross"; "a square stone pillar, front view"; "a village well, stone ring and a rope bucket"; "a round grain silo of red wood"; "a wooden cross with a little roof"; "a dungeon stone column, front view".

**E5's words, slots 0 to 15:** "a wooden market stall with a red and cream striped awning and a counter with vegetables, front view"; "... a green and cream striped awning, crates of produce on the counter"; "a market stall with a red striped cloth roof on four posts and a wooden counter"; "a farmer's stall with a striped canopy, baskets of eggs and vegetables on the counter"; "a wooden vendor stall with an orange striped awning and a plank counter"; "a market stall with a cream canvas awning with red stripes, apples and turnips on the counter"; "a small village market booth with a striped roof and a counter"; "a wide wooden stall with a red striped awning, empty counter"; slot 0 again; "a wooden market stall with a blue and cream striped awning"; "a rustic market stall, plank counter, sacks and baskets, striped awning"; "a farmers market stall with a striped canopy and wooden posts"; "a wooden market stall with a red and cream striped awning, wide"; "a market stall with a scalloped striped awning and a wooden counter"; "a produce stall with a striped awning"; "a wooden stall with a red awning and a counter of goods" (each ending "front view").

**Spent in phase E: 50 generations** (the plan's estimate 140 with retries, cap 200): five calls of 10. No call was made again. The balance before was 1,775; after, 1,725.

## What phase E used (the fitting script: hand edits in **bold**)

The D-style numbers for the tile calls count from 1, as their words do (E1's 1 is `E1/tile_0.png`);
the object calls' are their slots.

| Place | From |
|---|---|
| the five roofs (clay rows 3, 7, 16; slate 3, 7, 16, 17; thatch 17, 18; shingle and green boards 30, 31) | **each roof's nine pieces made from one surface (E1's 1 to 5): the middle as drawn; a gable end its outline and a barge board of the roof's own darkest colour three pixels wide; the ridge row a cap of the roof's shades along its top; the eave row a shadow and its outline along its foot; the corners both** |
| `wall_upper`, `wall_upper_b`, `wall_upper_window` | E1's 6, **6 mirrored**, 7 **with its glass painted where `WindowGlow.GLASS` says (5, 4, 6 by 7), warm, with a mullion** |
| `wall` (3, 3), `wall_window` (4, 7), `door` (0, 4) | E1's 8, 9 **(its glass at (5, 5), 6 by 4)**, 10 |
| the chapel's wall, window, doors | E1's 11, 12; E2's 13 and **it mirrored for the right half** |
| floor, rug, doormat, inner wall (rows 4, 5) | E2's 1, 2, 3, 4 |
| `stone` (7, 3) | E2's 9 |
| tree, rock, fence (row 3) | E3's 0, 1, 2, **stood on the meadow's grass**; the same on clear ground for row 9 |
| table, bed, shelf, barrel, hearth (row 5); chair, cupboard, loom, plant, candle, counter, stool, bookcase (row 15); tool rack, sacks (row 33) | E3's 3, 4, 63, 6, 7; 25, 26, 27, 28, 29, 30, 31, 32; 46, 47, **each stood on E2's floor** |
| flowers, tuft, pebbles, mushroom, crops (row 6) | E3's 8 to 14 |
| the well's four quarters (row 9) | E4's 0, in its 32x32 cell |
| crate, keg, hay, logs, stump, lamp, standing stone, bucket (row 13) | E3's 15 to 22 |
| the stall's six quarters, washing line, post (row 14) | E5's 0 **stood on the foot of 48x32**, E3's 53, 24 |
| chimney, cross, shop sign (row 20) | E3's 33, E4's 10 **cut in its two halves**, E3's 34 |
| smoke (row 21) | E3's 35, **frames 2 to 4 the same a pixel higher each** (the game shows the first) |
| the tree marks (row 22, but the canopy) | **phase D's pine, oak, cherry and willow shrunk to a cell** (Scenery stands the tall ones; these are never seen) |
| the ruined hut (row 23, columns 6 and 7) | E2's 10, 11 |
| cattail, moss, planks, mossy rock, lantern post, roof hole, lantern lit (row 24) | E3's 36, 37, 38, 39, **48 with its warm glass darkened**, 41, 48 |
| rails, rubble, crystal vein, timber prop (row 26) | E3's 42 to 45 |
| the site, its timber, the barn's wall, loft and door (row 28) | E1's 16, E2's 12, E1's 13, 14 **(its glass at (5, 5), 6 by 5)**, 15 |
| the silo's four quarters (row 29) | E4's 1 |
| `relief.png`, faces and tops | stone E2's 6 and 7, timber E2's 4 and **the floor's planks in a dark stain** (E2's 5, its beam top, repeated round a room as a busy grid), ruin E2's 8 and 9; **each face 24 tall: its own top eight rows above it, lit along its top row and dark along its foot** |
| `relief.png`, pillar | E4's 3, **its foot on row 26 and at most 27 rows tall** |
| `relief.png`, ridges | **each roof's ridge cap, its ends sloped, from the roof's own surface (above)** |

Not used: E1 and E2's others are all used but E2's 14 to 16 (a timber face, a pillar tile and a
counter tile: the relief's and the furniture's come from the others); E3's second tries but 53 and
63; E4's other wells, silos, crosses and pillars and the tool's own fill; E5's other stalls.

**The palette.** The roofs' reds, slates and straw, the plaster's creams, the barn's reds and the
furniture's woods lie far from the 136: the fitting script adds 32 colours they draw (the same
k-means), after a `# phase E:` line. The master palette is 168; the first 136 are as they were.

## Phase F: the tools in his hands (2026-11-28)

Built in the phase D session, at the user's word ("Approve, start F"). The tools in his hands are
phase C's icons where the icon's own angle serves (the side poses: the icon as drawn, and turned
round for the blow) and one call for what a turn of the icon cannot give: the can tipped and seen
from each side, and the hoe, pickaxe and axe held straight up. **The style pictures:** the
wanderer's south and phase C's icons of the hoe, the can, the pickaxe, the sprinkler and the axe,
16x16 each. No palette.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| F1 | `create_1_direction_object` | shared "a farm tool held in a hand, small and clear, the same tool as the icons," + the style sentence; 36 `item_descriptions` (below), the rest of the 64 the tool's own | 16 px, top-down, six style pictures | 10 | object `c33e4e57-73a5-452c-a412-5211d147ab76`, all 64 in `phase-f/F1/` |

**F1's words, slot by slot:** 0 "grey tin watering can tipped forward, spout pointing down to the right, pouring a few drops, side view"; 1 "grey tin watering can tipped forward pouring water, side view, spout low on the right"; 2 "grey tin watering can tipped so its spout points down, a trickle of water falling"; 3 "grey tin watering can tilted forward, spout down, side view"; 4 "grey tin watering can seen from the front, tipped toward the viewer, spout pointing down at us"; 5 "grey tin watering can seen from the front, held low, handle on top"; 6 "grey tin watering can seen from the front, tilted forward, water dripping"; 7 "grey tin watering can seen from the front, spout toward the viewer"; 8 "grey tin watering can seen from behind, held up, handle on top"; 9 "grey tin watering can seen from behind, tilted away, spout hidden"; 10 "grey tin watering can seen from behind, its back and handle"; 11 "grey tin watering can upside down, mouth down, dipped to fill, side view"; 12 "farming hoe swung down toward the viewer, flat iron blade at the bottom, handle pointing up and away, foreshortened, seen from the front"; 13 "farming hoe seen from the front, blade down at the bottom, handle short and straight up"; 14 "farming hoe raised straight up over the head, blade at the top, handle straight down, seen from behind"; 15 "farming hoe held straight up, blade at the top, front view"; 16 "mining pickaxe swung down toward the viewer, iron head across the bottom, handle pointing up, seen from the front, foreshortened"; 17 "mining pickaxe seen from the front, head at the bottom, handle up"; 18 "mining pickaxe held straight up, iron head across the top, handle straight down, front view"; 19 "mining pickaxe raised high over the head, head across the top, seen from behind"; 20 "wood axe swung down toward the viewer, iron blade at the bottom, handle up, seen from the front, foreshortened"; 21 "wood axe seen from the front, blade at the bottom, handle up"; 22 "wood axe held straight up, iron blade at the top, handle straight down, front view"; 23 "wood axe raised high over the head, blade at the top, seen from behind"; 24 "small brass garden sprinkler on a round base, held low, side view"; 25 "small brass garden sprinkler, front view, nozzle on top"; 26 "small brass garden sprinkler seen from behind"; 27 "grey tin watering can tipped forward, spout pointing down to the right, side view, simple"; 28 "grey tin watering can seen from the front tipped toward the viewer, simple"; 29 "grey tin watering can seen from behind, simple"; 30 "farming hoe seen from the front, blade at the bottom, simple"; 31 "mining pickaxe seen from the front, head at the bottom, simple"; 32 "wood axe seen from the front, blade at the bottom, simple"; 33 "farming hoe held straight up, blade at the top, simple"; 34 "mining pickaxe held straight up, head at the top, simple"; 35 "wood axe held straight up, blade at the top, simple".

**Spent in phase F: 10 generations** (the plan's estimate 40 with retries, cap 70). The balance before was 1,725; after, 1,715.

## What phase F used (the fitting script: hand edits in **bold**)

Each picture is laid in the 40x56 frame by the middle of its picture, his feet at (20, 40), his
head rows 26 to 32 and his hands about row 34; the side row faces left (the game mirrors it).

| Frames | From |
|---|---|
| hoe, pickaxe, axe, facing down: raised, struck | F1's 15, 18, 22 over his right shoulder (centre (24, 22)); **the same turned upside down** before him (20, 42) |
| the same, facing up (drawn behind him): raised, struck | F1's 15, 18, 22 over his head (21, 25); swung out before him, up the screen (20, 19) |
| the same, facing left: raised, struck | **phase C's icons as drawn** behind his back (26, 26); **the icon turned round**, its head to the ground before him (12, 38) |
| the can, facing down: pour, dip | F1's 4 before him (20, 37), lower (20, 41) |
| the can, facing up: pour, dip | F1's 9 before him, up the screen (20, 24), (20, 22) |
| the can, facing left: pour, dip | F1's 0 and 11, **mirrored** to pour to the left (12, 35), (13, 39) |
| the sprinkler: reach | **phase C's sprinkler icon**, low before him (20, 39), (20, 26), (12, 38) |
| copper and iron | **the plain frames with each grey the icon's recolouring changed taken to its metal colour** (another grey to the change of the icon's grey nearest it in lightness), so the three tiers are one shape, as the icons are |

Not used: F1's other cans, the tools seen head-on (12, 13, 16, 17, 20, 21: foreshortened, they read
as a stick with a blob), the sprinklers (24 to 26: bottles), and the tool's own fill.

## Phase G: the title, the UI, and the pack taken out (2026-11-28)

Built in the phase D session, at the user's word ("Approve, start G").

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| G1 | `create_image_pro` | "Title screen picture for a cosy medieval farming RPG: an evening over a small village. A deep night-blue sky at the top fading to violet, then warm orange and gold low over the far purple hills; a crescent moon and a few faint stars; an old dark stone keep with two towers on a round hill on the right side; dark pine woods along the hills; in the foreground a green meadow with a small village of half-timbered houses with thatch, clay and slate roofs, warm lit windows, a dirt road winding up from the bottom, and pink cherry trees in blossom among the houses. Pixel art, calm and cosy, the same layout as the reference picture." | 640x360, no transparent background; `reference_images` the old title picture (usage: "the layout: where the keep, the hills, the woods, the houses, the road, the cherry trees, the moon and the sky's colours are"); `style_image_url` the village square after phase E brought to 640x360 (`phase-g/style_world.png`) | 25 | job `5ade14df-7d3a-4c68-a4b6-cdd611e559ea`, `phase-g/G1/title.png` |
| G2 | `create_ui_asset` | "a cosy medieval RPG dialogue box frame: a thin border of dark brown carved wood with a narrow warm gold trim along its inner edge, small gold cap ornaments on the four corners, the inside plain dark brown wood, pixel art, crisp 1 px dark outline on the outside" | 256x256, `color_palette` "dark brown wood and warm gold", no background | 10 | ui asset `e2dd9e26-20c6-49f0-bad7-f34a304440b0`, `phase-g/G2/panel.png` (drawn two pixels to one) |
| G3 | `create_1_direction_object` | "a round clock dial for a cosy medieval farming RPG, filling the canvas: a brass rim, the left half a pale blue day sky with a golden sun, the right half a deep blue night sky with a cream crescent moon and stars, the lower quarter of each half a band of land, seen straight on, pixel art, dark outline" | 32 px, no style pictures | 10 | object `bb0ca6f3-9d85-4b29-b51d-07e2673ad335`, all 64 in `phase-g/G3/` |

**Spent in phase G: 45 generations** (the plan's estimate 70 with retries, cap 110). The balance before was 1,715; after, 1,670.

## What phase G used (the fitting script: hand edits in **bold**)

| Picture | From |
|---|---|
| `ui/title/backdrop.png` | G1 as drawn; **the keep's five lit windows painted the tower's own dark** (the screen lights the one `TitlePicture.WINDOW` names, in the right tower, until the game is finished); **fourteen dim stars painted where `TitlePicture.STARS` says**, in the dark sky |
| `ui/art/ui_parts.png`, the frame | **drawn by script in G2's layers** (read across its border: the outline `140e0b`, the woods `6b3e24` and `4e2c19`, the gold `dda121` and its dark `a76a15`, the gold's light `fedb60`): each edge the five layers outline outermost, each corner a gold cap |
| `ui/art/ui_parts.png`, the dial | G3's candidate 1, as drawn |

`TitlePicture` moved to the picture: `SKY_TOP` `1c1b47` (warmed by `PixelGrade.warm()` it is the
painted top row's `191849`), `HORIZON` 130 (the far hills' tops), `WINDOW` (537, 91, 3, 4), the
stars, and eight cherry trees' feet (each crown's middle 26 rows above its foot).

## After the plan: a bigger hero without his pack, the villagers at his size (2026-11-28)

The user, having played: "the main charachter is to small and take the backback of him". Asked how
tall and whether the villagers grow too: "About 20 px", "Villagers too". Shown the new hero and
villagers before the animations: "Yes, go ahead". Raw output under `art/pixellab/hero-24/` and
`art/pixellab/villagers-24/`.

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| H1 | `create_character` v3 | "a young farmer and wanderer, short brown hair under a soft brown hood, a dusty blue tunic with a brown leather belt, brown trousers and brown boots, empty hands, NO backpack, no bag, no bedroll, nothing on his back," + the style sentence | 24 px, low top-down | 2 | **character `87a821aa-328f-48f0-a5be-c879d020757f`, the new hero** (22 px tall; from behind, his hood and a short cape) |
| H2 | `create_character` v3 | "a cheerful young man, a farmer, a brown hood over short brown hair, a dusty blue tunic belted with brown leather, brown trousers, brown boots, nothing carried and nothing on his back," + the style sentence | 24 px | 2 | `4ec30538-...`, not used (hood down) |
| H3 | `create_character` v3 | "a young male farmer in a brown hooded cowl, short brown hair, round friendly face, a plain dusty blue tunic, brown belt, brown trousers and boots, no backpack," + the style sentence | 24 px | 2 | `0907c5b1-...`, not used (grey, older) |
| H4 | `create_character` v3 | H1's words | 20 px | 2 | `eace4975-...`, not used: 18 px tall and another person (hood down, long hair) |
| H5 | `create_1_direction_object` | "a villager of a cosy medieval farming village, standing facing the viewer, the same size and style as the style pictures," + the style sentence; 64 `item_descriptions`, eight of each villager in A9's order with A9's words | 24 px (the style pictures H1's south and east) | 10 | object `790c63a7-70ee-4acd-b19d-b37798d22ac4`, all 64 in `villagers-24/` |
| H6 to H15 | `animate_character` on H1 | A3's walk (v3, south, north, west), `running-6-frames`, `taking-punch` (not used), `falling-back-death` (south), A8's hold (v3, south), A10's swing (v3), A11's chop (v3), A13's pour (v3), `picking-up` (not used), A15's skeleton walk (north) | as phase A's | 26 | groups named `phase-a-*`, in `hero-24/87a821aa-.../Idle/animations/` |
| H16 | `animate_character` v3 on H1 | "flinching back from a blow: the body jolts backwards, head tipped back, arms raised a little in front, then recovering" | south, north, west, 4 frames | 3 | `phase-a-hurt-v3` (the template's drew him without his hood) |
| H17 | `animate_character` v3 on H1 | "crouching down low and reaching both empty hands to the ground just in front of the feet, as if setting something down or picking it up, then holding the crouch" | south, north, west, 4 frames | 3 | `phase-a-reach-v3` (the template's drew a pack on his back from the side) |

**Spent: 50 generations** (the balance before 1,670, after 1,620).

**What became what.** The hero's sheet by phase A's script (`fit_hero_big.py` with the session's
notes): idle the rotations; blink and breathe by script; walk v3 (facing down its frames 1 to 5 and
2 again, its first frame's face drawn dark), facing up the skeleton walk; run the template; windup,
slash, follow the swing (1, 4, 5; facing up 1, 3, 5); hold the hold's frame 3; fallen
`falling-back-death`'s last; hurt and reach the v3 clips' frame 2; raise and strike the chop's 2 and
4; pour the pour's 2 (facing up its first, the back view). **By script (P14):** the swing's blade
and the pour's water drops taken off, and loose bits apart from the body; the villagers H5's 0, 8,
16, 24, 32, 40, 48, 56, each cut to the 16-wide frame round its middle (Edda's crook loses an outer
column), breathing and blinking by script; **Pip three rows shorter** (two of his body, one of his
legs), a child. The tools in his hands re-laid about four rows higher, at the bigger hero's hands
(`fit_held_big.py`).

## The cat hero (2026-11-29; `docs/progress/cat-hero-plan.md`)

The user's request: "we are making a change this will be the main characther", with their picture
`art/incoming/hero-cat-reference.png` (a grey tabby cat adventurer, three-quarter view, walking).
Asked, they chose (K1 to K4): both ways, pick by eye; 22 px with the ears; no sword or bedroll on
his back; the villagers stay people. Raw output under `art/pixellab/cat-hero/<character id>/`.
The user's picture and today's hero's south rotation (H1) were uploaded (`get_upload_url`, free)
for C4: `upload:587c3532-...` and `upload:6fe3e8c0-...`.

**Step C1, the cat as a still:**

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| C1 | `create_character` v3 | "a grey tabby cat adventurer walking upright like a person, a cat's head with pointed ears and green eyes, a red scarf round the neck, a brown leather jerkin with a belt and small pouches, a blue cape with a thin gold edge, bandaged forearms, white paws, a long striped grey tail, empty paws, NO sword, nothing on his back, no backpack, no bedroll," + the style sentence | 24 px, low top-down | 2 | `86e16b71-7e9f-4482-9534-0e9ce98a7dc2` ("K1" in the stills): 20 px, green eyes, the tail up beside him |
| C2 | `create_character` v3 | "an anthropomorphic grey tabby cat hero standing on two legs, round friendly cat face with big green eyes and tall pointed ears, dark grey stripes, a red neckerchief, a brown leather vest belted at the waist, a short blue cloak with gold trim over the shoulders, white bandages wrapped round the forearms, white paws and white chest, a striped tail curling behind, nothing carried and nothing on his back," + the style sentence | 24 px | 2 | `61830f57-f1b3-4345-9a81-aa2556fe9def` ("K2"): 22 px, the eyes drawn pale, not green |
| C3 | `create_character` v3 | "a small brave tabby cat wanderer walking on his hind legs, grey fur with dark tabby stripes, green eyes, pointed cat ears, red scarf, brown leather jerkin with a belt, blue cape with a gold edge hanging behind, bandaged arms, white paws, grey striped tail, empty hands, no weapon, no backpack, no bedroll, chibi with a large cat head and a short body, few flat colours, simple shapes that read at small size," + the style sentence | 24 px | 2 | `5fc151b4-c004-4c2b-bcea-91a51f098dd2` ("K3"): 21 px, the cape's gold edge at its hem |
| C4 | `create_character` pro | "a grey tabby cat adventurer walking upright: green eyes, red scarf, brown leather jerkin with a belt and pouches, blue cape with a gold edge, bandaged forearms, white paws, striped tail. Empty paws, NO sword on his back, no bedroll, no backpack. Tiny cosy medieval farming RPG sprite, top-down three-quarter view, dark outline, warm earthy colours, light from the top left." | `concept_image_url` the user's picture, `style_image_url` H1's south (trimmed to 14x22), size 32, low top-down | 10 | `751b6090-84c7-41a0-bc71-64b8cfddc23f` ("P1"): 22 px on a 32x32 canvas, the gold-edged cape, scarf, bandages, stripes and tail |

**Spent in C1: 16 generations.** The balance after: 1,574 (the brief said 1,620 before; the 30
between were not spent by this work).

**The stills** were taken by `tools/capture.gd` (shots 1 and 8) with a stand-in sheet, each
candidate's south, north and west rotation in every column, stood on (16, 24); the real sheet was
put back from git afterwards. The colours are PixelLab's raw ones, not yet on the master palette.
The scripts and pictures are with the session's notes (`cat-hero/`).

**Step C2, his poses** (all `animate_character` on C4, `751b6090-...`; v3 clips without a palette;
the words are phase A's and H16/H17's, so the clips carry the same names in
`cat-hero/751b6090-.../Idle/animations/`):

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| C5 | v3 | A3's walk | south, north, west, 6 frames, no first frame | 3 | `phase-a-walk-v3` (group `cc19592a-...`) |
| C6 | template | `running-6-frames` | south, north, west | 3 | `phase-a-run` (`c8b8e8cb-...`); facing up not used: his jerkin showed through the cape |
| C7 | template | `falling-back-death` | south | 1 | `phase-a-fallen` (`3daa2418-...`) |
| C8 | v3 | A8's hold | south, 4 frames | 1 | `phase-a-hold` (`15e53cb1-...`) |
| C9 | v3 | A10's swing | south, north, west, 6 frames | 3 | `phase-a-swing` (`57a2e822-...`); facing left not used: the cape turned red and a blade appeared |
| C10 | v3 | A11's chop | south, north, west, 6 frames | 3 | `phase-a-chop` (`881b684d-...`); facing left not used: a long pole in his paws |
| C11 | skeleton-v3 | template `walking`, stride 1.5, arm_swing 1.2, leg_extension 0.5 (A15's) | north | 3 | `phase-a-walk-skel` (`e0929dce-...`) |
| C12 | v3 | A13's pour | south, north, west, 4 frames | 3 | `phase-a-pour` (`3cd71cc0-...`) |
| C13 | v3 | H16's hurt | south, north, west, 4 frames | 3 | `phase-a-hurt-v3` (`ebb612c5-...`) |
| C14 | v3 | H17's reach | south, north, west, 4 frames | 3 | `phase-a-reach-v3` (`b106aae6-...`) |
| C15 | v3 | "a quick slash with an empty paw, nothing held: wind the arm back behind the shoulder, swing it hard forward across the body, and follow through low; the blue cape stays blue and hangs behind" | west, 6 frames | 1 | `phase-a-swing-w2` (`6cfcb890-...`): its first three frames used |
| C16 | v3 | "chopping with both bare empty paws clasped together, nothing held, no tool: raise both paws high overhead, then bring them down hard in front toward the ground, bending forward" | west, 6 frames | 1 | `phase-a-chop-w2` (`a933d477-...`) |
| C17 | v3 | "running fast away from the viewer, seen from behind: legs pumping, arms swinging, the blue cape covering the back and flapping, a looping run cycle" | north, 6 frames | 1 | `phase-a-run-n2` (`cec0b26e-...`) |

**Spent in C2: 29 generations** (45 for the cat in all). The balance after: 1,545.

## What the cat hero used (the fitting script `cat-hero/fit_cat.py`: hand edits in **bold**)

| Column | Down | Up | Side |
|---|---|---|---|
| idle | the rotation | the rotation, **the tail's tip below his feet cut** | the rotation |
| blink | idle, **the green eyes shut** (the upper row fur, the lower the dark stripe) | idle (seen from behind) | idle, **the eye shut** |
| walk 1 to 6 | C5, its six | C11, its six | C5, its six |
| windup, slash, follow | C9 1, 3, 5, **the blade taken out** | C9 1, 3, 5, **the blade taken out** | C15 0, 1, 2 |
| hold | C8 frame 2 (south) in every row | | |
| fallen | C7's last frame (south) in every row | | |
| breathe | idle, **the head a row lower** | the same | the same |
| hurt | C13 frame 1 | C13 1 | C13 1 |
| run 1 to 6 | C6, its six | C17, its six | C6, its six |
| raise, strike | C10 frames 3, 5 | C10 2, 4 | C16 1, 3 |
| pour | C12 frame 2, **the water drops taken off** | C12 0 | C12 2, **the drops taken off** |
| reach | C14 frame 2 | C14 2 | C14 1 |

**By script, for every frame (P14):** each pixel the nearest of the colours his own eight rotations
are drawn in (the templates let the cape drift to a loud royal blue); then **the vibrant plan's
change** (`vibrant/vivid.py`, `remap(rgb, chroma=1.5, lift=1.3, green_hue=8.0)`), as every other
picture had on 2026-11-29; then onto the master palette, to which **seven colours were added** after
a comment line (`# cat hero:`; his cape's blues, his nose and ears' pinks, his eyes' green).
**Seen from behind and from the side** he is drawn a row or two taller than from the front (the ears
stand higher): rows 8 and 11 above his soles (behind) and row 9 (side), in the cape, are taken out
of every frame of those rows, so the ears keep their tips and his height holds steady in a row.

## The sword's other attacks (2026-11-29; `docs/progress/attacks-shield-bow-plan.md`, step B)

The user's request: "add more attack animations and add 3 different attacks"; step A made the
heavy blow, the spin and the lunge play, and step B gives them poses of their own. All four calls
are on the cat, `751b6090-84c7-41a0-bc71-64b8cfddc23f`, without a palette; the raw frames are
under `art/pixellab/attacks/751b6090-.../Idle/animations/<name>/<direction>/`.

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| S1 | `animate_character` v3 | "an overhead chop with one empty paw, nothing held, no weapon: raise the right arm high straight above the head, then bring it down hard in front, bending forward a little, and follow through low; the blue cape stays blue and hangs behind" | south, north, west, 6 frames, no first frame | 3 | `attack-heavy` (group `f2cd186a-8035-4e76-9226-e16a3cb49471`) |
| S2 | `animate_character` v3 | "crouching ready to spin with empty paws, nothing held, no weapon: knees bent, the body twisted away, one arm drawn back low behind the hip, holding the pose still and tense; the blue cape stays blue and hangs behind" | south, north, west, 4 frames, no first frame | 3 | `attack-charge` (`0d122988-6e26-497b-b50a-57afa22f1686`) |
| S3 | `animate_character` skeleton-v3 | the library move `spin_once` ("spinning around once on the spot with one arm stretched out, nothing held") | south, 8 frames | 3 | `attack-spin` (`ea79579f-3f0f-4941-bdab-b9651b651d7f`): front, turned away, back, turned round, then front again |
| S4 | `animate_character` v3 | "a lunging thrust with one empty paw, nothing held, no weapon: draw the arm back, then take a long step forward and stab the paw straight ahead with the arm fully stretched, then pull back; the blue cape stays blue and flows behind" | south, north, west, 6 frames, no first frame | 3 | `attack-lunge` (`c8259523-606d-43a5-a9c9-9b7475317ecf`) |

**Spent in step B: 12 generations.** The balance after: 1,533.

**Step C, the shield** (the user's "Training yard", "Hold F", "Stand, stop it" and "In his own frames"):

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| S5 | `animate_character` v3 | "raising a round wooden shield with an iron rim in front of the body on the left arm, crouching a little behind it, braced and still; then the shield jolts back as a blow lands on it and he holds firm; the blue cape stays blue and hangs behind" | south, north, west, 4 frames, no first frame | 3 | `block-shield` (group `296a9cfd-e165-49bc-9a19-baa4d27a74ed`); from behind its frames 1 and 2 drew a shield at each side, so frame 0 (its edge at his side) is used |
| S6 | `create_1_direction_object` | description "item icon, round wooden shield of planks with an iron rim and a small round iron boss in the middle, seen from the front," + the style sentence; eight `item_descriptions` of shields (plain, a buckler, planks up and down, a band across, three rivets, chunky, from the side, a red stripe), the rest from the description | top-down, 16 px, eight of today's icons as style pictures (sword, bow, bomb, lantern, iron sword, pickaxe, axe, hoe) | 10 | object `ce3ef5dc-c707-40d1-80a3-b00a3c23ace2`, 64 candidates in `attacks/shield-icon/`; candidate 0 used |

**Spent in step C: 13 generations.** The balance after: 1,520.

**Step D, the bow** (the user's "At the loose" and "In his own frames"):

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| S7 | `animate_character` v3 | "shooting a wooden short bow: raise the bow in the left paw and nock an arrow, pull the string back to the cheek with the right paw and hold at full draw, then release the string so the arrow flies and the right paw springs back; the blue cape stays blue and hangs behind" | south, north, west, 6 frames, no first frame | 3 | `bow-shot` (group `f28546c0-e36a-4291-8676-f60eaffa75cd`) |

**Spent in step D: 3 generations; in the whole plan 40.** The balance after: 1,517.

## What the attacks used (the fitting script `attacks/fit/fit_attacks.py`: hand edits in **bold**)

| Column | Down | Up | Side |
|---|---|---|---|
| heavy raise, blow, follow | S1 frames 1, 3, 4 | S1 1, 3, 4 | S1 2, 3, 4 |
| charge | S2 frame 2 | S2 2 | S2 2 |
| spin 1 to 4 | S3 frames 0, 2, 3, 4, **mirrored** (so he turns the blade's way, clockwise on the screen), the same in every row; **in the two back views (2, 3) the pinks PixelLab left on the back of his head turned to his fur** | | |
| lunge back, lunge, recover | S4 frames 1, 3, 5 | S4 1, 3, 5 | S4 1, 3, 5 |
| bow draw, full, loose | S7 frames 2, 3, 4 | S7 1, 3, 4, **the specks where the bow faded as it was loosed cleared** | S7 1, 3, 4 |
| block, block hit | S5 frames 1, 2 | S5 frame 0, **the hit the same a row lower; the shield's edge, given his nose's pink by his own colours, turned to his leather's brown** | S5 1, 2 |

**By script, as his 75 frames were (fit_cat.py's own steps):** each laid over his rotation by its
shape, held to his own colours, the tail's tip cut from behind, the cape shortened from behind and
the side, stood on his soles, brightened as the vibrant plan did, and onto the master palette (no
colour added). **No blade was taken off:** the clips drew none, and his paws are white, which the
blade's removal would have taken too. The first 25 columns of the sheet are as they were.

**The shield's icon** (`attacks/fit/fit_icon.py`): S6's candidate 0, made solid, brightened as the
vibrant plan did, onto the master palette, laid at the end of `items.png` with its white flash.

## Wandering villagers, W2: the five outdoor villagers as characters (2026-11-29; `docs/progress/wandering-villagers-plan.md`)

The user's choice "Four-way walking". Each villager's front frame of today's `villager.png` (after
the vibrant remap) laid at x 8 in a 32x32 canvas is the reference (kept by v3 as drawn, as the
south view). Words: the villager's A9 words + the style sentence (Henrik's "muted green and brown
colours"). Settings: `create_character` v3, reference, `n_directions` 4, low top-down; no palette.
Raw rotations under `art/pixellab/villager-walk/<name>/`. A first try of all five failed (PixelLab
down for over half an hour: no character made, nothing charged).

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| W1 | `create_character` v3, reference | Pip's words + the style sentence | as above | 1 | `efd9b803-a422-46ef-a95e-578c3c67ec53`, `villager-walk/pip/`: **used** |
| W2 | `create_character` v3, reference | Rolf's words + the style sentence | as above | 1 | `7009e9ad-efea-4789-a01a-aa969182b717`, `rolf/`: not used (spear gone from the side) |
| W3 | `create_character` v3, reference | Oda's words + the style sentence | as above | 1 | `4e83d024-d0f3-4c1d-8a73-bbd812ae590a`, `oda/`: **used** |
| W4 | `create_character` v3, reference | Edda's words + the style sentence | as above | 1 | `b5aa96dc-5ea0-43ee-8343-749e07ce4d33`, `edda/`: not used (crook gone from the side) |
| W5 | `create_character` v3, reference | Henrik's words + the style sentence | as above | 1 | `2eab02b0-2f32-4945-953d-61118c4f0cb6`, `henrik/`: not used (his face on his back view) |
| W6 | `create_character` v3, reference | "Guard Rolf, village guard, iron helmet, chainmail under a blue tabard, holding a tall wooden spear upright in one hand, the spear always held and seen from every side." + the style sentence | as above | 1 | `99d88dbc-c3ea-4791-9ca5-d938218dd3b7`, `rolf-2/`: **used** (the spear faint from the side) |
| W7 | `create_character` v3, reference | "Shepherd Edda, sturdy shepherd woman, straw hat, grey wool shawl over a brown dress, holding a tall wooden shepherd's crook upright in one hand, the crook always held and seen from every side." + the style sentence | as above | 1 | `8e7ebac5-3df0-4937-bba6-9a753838d129`, `edda-2/`: **used** |
| W8 | `create_character` v3, reference | "Old Henrik of the marsh, thin old man with grey stubble, wide reed hat, patched olive coat, muddy boots; from behind only the back of his reed hat and his coat are seen, never his face." + the style sentence (muted) | as above | 1 | `9c68f834-8ea2-47b0-968b-9ee95c0c06a4`, `henrik-2/`: **used** |

**Spent in W2: 8 generations** (the plan's estimate 10). The balance before 1,533 (the attacks
session had spent 12 since 1,545); after, 1,525.

**Fitting** (`wandering/w2/fit_figures.py` with the session's notes): each rotation onto the master
palette by the nearest colour in Lab (the worst 16.5, Rolf's west; no colour added), stood with its
lowest row on row 31 and its middle on column 16. The south views are today's fronts exactly.
**By script (P14):** Pip's east, north and west made his front's 19 rows, as his front was (sides:
two rows of his body and one of his legs; back: two of his hair and one of his legs).

## Wandering villagers, W3: their walks (2026-11-29)

All `animate_character` v3, 6 frames, `keep_first_frame` false, on W2's used characters; frames
under `art/pixellab/villager-walk/<take>/walk/<direction>/` (and `walk-2/` for the second tries).
Each direction 1 generation.

| # | Character | Words | Directions | Cost | Result |
|---|---|---|---|---|---|
| V1 | Pip `efd9b803-...` | "walking forward with big clear steps, legs lifting and stepping wide apart, arms swinging, a looping walk cycle" (phase A's A3) | south, north, west | 3 | group `d1c274cc-a456-44be-a141-635e50c55842`: **used** |
| V2 | Rolf `99d88dbc-...` | A3's | south, north, west | 3 | group `71931caa-1825-46bd-a530-8a390c4cf85b`: south and north **used**, west not (no spear) |
| V3 | Oda `4e83d024-...` | A3's | south, north, west | 3 | group `cb7345dd-23dd-4ce9-8920-dde22c56f444`: south and west **used**, north not (she swelled and spread) |
| V4 | Edda `8e7ebac5-...` | A3's | south, north, west | 3 | group `7512664b-7a11-41b7-84f6-6599216951d9`: north **used**; south (she shrank, the crook went) and west (the crook went) not |
| V5 | Henrik `9c68f834-...` | A3's | south, north, west | 3 | group `fce08137-84bd-4f3a-86c1-cdea0ec277d3`: **used** |
| V6 | Oda | "walking away at a steady pace, legs stepping, arms swinging gently at the sides, the body the same size in every frame, a looping walk cycle" | north | 1 | group `22b0a9e3-e4c3-4dab-94f3-94d03a4c27ef`: **used** |
| V7 | Edda | "walking at a steady pace, legs stepping, one hand always gripping the tall crook upright beside her as she walks, the body the same size in every frame, a looping walk cycle" | south, west | 2 | group `6dedd77e-df96-4ba6-923f-89c5d388b2d7`: **used** |
| V8 | Rolf | "walking at a steady pace, legs stepping, one hand always gripping the tall spear upright beside him as he walks, the helmet kept on, a looping walk cycle" | west | 1 | group `07646e71-4bc0-4bec-8313-589585a57146`: **used** (its third frame his standing side pose too) |

**Spent in W3: 19 generations** (the plan's estimate 15). The balance after: 1,490 (1,525 before; the attacks session spent 16 meanwhile).

**What became what** (`wandering/w3/fit_walks.py` with the session's notes): for each of Pip, Rolf,
Oda, Edda and Henrik, the six frames of the walk facing south, north and west as drawn, then the
rotations' north and west for standing (Rolf's standing west V8's frame 3); onto the master palette
by the nearest colour in Lab (the worst 16.5), every frame on row 31, a walk's frames on one shared
column so the body sways as drawn; Pip's frames his front's 19 rows (W2's rule, back views from his
hair). `gameplay/art/villager_walk.png`, 100 frames with the white flash row.

## The polish plan's probe (2026-11-30; `docs/progress/polish-plan.md`, section 6)

| # | Tool | Words | Settings | Gens | Result |
|---|---|---|---|---|---|
| Q1 | `create_1_direction_object` | description: "small prop of a cosy medieval farming RPG," + the style sentence; 16 `item_descriptions` (below), the other 48 slots from the description | top-down, 16 px (64 candidates), style pictures five of the game's own 16 px frames: `placed.png`'s bench (12), hedge (11), red flower bed (14) and gate (7), `crafted.png`'s chest (0); no palette | 10 | object `437f9a6f-1b48-4e6e-9ee7-e846a580c123`, all 64 in `polish-probe/` (`frame_<i>.png`), a contact sheet `polish-probe/sheet.png`; left in review on PixelLab (nothing kept or fitted) |

**Q1's words, slot by slot:** 0 "a wooden farm fence running up and down the screen seen from above
at a slant: one post at the bottom and two thin rails going straight up out of the top edge"; 1 "a
wooden farm fence running up and down the screen, two parallel vertical rails and one short post,
top-down three-quarter view"; 2 "a wooden fence corner post seen from above, rails leaving to the
right and downward"; 3 "a section of wooden farm fence, two posts joined by two horizontal rails,
front view, filling the width"; 4 "a wooden hen nesting box full of straw with a brown egg, front
view"; 5 "a long low wooden feed trough with grain in it, front view"; 6 "a heap of loose golden
straw on a barn floor, seen from above"; 7 "a wooden hay rack fixed to a wall, full of hay, front
view"; 8 "a wooden barn stall half-door, front view"; 9 "a grey metal milk pail, front view"; 10 "a
wooden perch bar for hens on two legs, front view"; 11 "a burlap sack of grain, front view"; 12 "a
short square stone chimney stack on a roof, grey stones, dark smoky top, seen from above at a
slant"; 13 "a short red brick chimney stack with a dark opening on top, seen from above at a
slant"; 14 "a cream plastered interior wall with dark timber beams, front view, filling the whole
square edge to edge"; 15 "a wooden plank interior wall with a small shelf of clay jars, front
view, filling the whole square edge to edge".

## The polish plan's step E (2026-12-01; `docs/progress/polish-plan.md`, "E as built")

| # | Tool | Words | Settings | Gens | Result |
|---|---|---|---|---|---|
| PE1 | `create_1_direction_object` | description: "small furnishing inside a cosy medieval farm's hen coop or cow barn," + the style sentence; 32 `item_descriptions` (below), the other 32 slots from the description | top-down, 16 px (64 candidates, the size set by the style pictures), seven of the game's own 16 px pictures as style: `placed.png`'s bench and gate, `crafted.png`'s chest, the atlas's crate, keg, hay and logs (row 13); no palette | 10 | object `cb012e15-196b-4ec7-98f3-727166e78b88`, all 64 in `polish-e/E2/` (`frame_<i>.png`, a contact sheet `sheet.png`); left in review on PixelLab |

**PE1's words, slot by slot** (each as written): 0 "a wooden hen nesting box full of golden straw
with one brown egg, front view, filling the width"; 1 "... no egg ..."; 2 "... with two eggs ..."; 3
"a square wooden nest box open at the front, straw spilling over its lip, front view"; 4 "a hen
roost: a wooden frame with two thin horizontal perch bars, front view, filling the width"; 5 "a
wooden hen roost ladder of three thin rungs leaning on the wall, front view, filling the width"; 6
"a long thin wooden perch pole on two short posts, front view, filling the width"; 7 "a small wooden
hen feeder box full of yellow grain, front view"; 8 "a round tin hen feeder with grain around its
foot, front view"; 9 "a shallow wooden water trough for hens, front view"; 10 "a burlap sack of
grain tied at the top, front view"; 11 "an open burlap sack of grain, front view"; 12 "loose golden
straw scattered thinly on wooden floorboards, seen from above, filling the whole square edge to
edge"; 13 "a thick bed of golden straw seen from above, filling the whole square edge to edge"; 14
"a few wisps of straw on wooden floorboards, seen from above, filling the whole square edge to
edge"; 15 "a wooden hay rack on the wall full of hay over a feed trough, front view, filling the
width"; 16 "a long wooden feed trough full of hay, front view, filling the width"; 17 "a wooden hay
rack of slats full of hay, front view, filling the width"; 18 "a wooden barn stall half-door with an
iron latch, front view, filling the width"; 19 "a wooden stall partition of planks with a post,
front view, filling the square"; 20 "a grey metal milk churn with a lid, front view"; 21 "a wooden
milk pail with an iron band, front view"; 22 "a tin milk pail with a handle, front view"; 23 "a
square bale of golden hay tied with twine, front view"; 24 "a round heap of hay, front view"; 25 "a
pitchfork standing in a small heap of hay, front view"; 26 "a wooden water trough for cows, front
view, filling the width"; 27 "a wooden salt lick block on a post, front view"; 28 "a wooden
three-legged milking stool, front view"; 29 "a wooden bucket of oats, front view"; 30 "a wooden
grain bin with a lid, front view"; 31 "a cow's bell on a leather strap hanging on a peg, front view".

**What became what** (the user's "As shown"): the coop's nest boxes 0 (`nest_egg`), 1 (`nest_straw`),
2 (`nest_eggs`), its roost 4 (three cells), feeder 7, sack 11; the barn's hay racks 15, stall doors
18, milk churn 20, grain bin 30, bales 23, pail 21; straw 12 on both floors. Each brought onto the
master palette by the nearest colour in Lab (worst 13), stood on the floor tile. **Not generated:**
the fence's north-south pieces (by script from the fence's own wood, the user's "B two rails"), the
chimneys (by script, the user's "B drawn" over the probe's slots 12 and 13), the back wall (by
script on the inner wall's face) and the canopy (by script from `scenery.png`'s oak crowns, the
user's "A oak crowns"). **Spent in step E: 10 generations** (of the 60 allowed); the balance after,
1,470.

## The lava cavern, its probe and step 1 (2026-12-01; `docs/progress/lava-cavern-plan.md`)

**The probe** (made for the plan, moved here from it when the build began): raw output in
`lava-probe/` (`L1/`, `L2/`), the style tiles cut from the game in `lava-probe/style/`, the
mock-up's script `lava-probe/mock.py`. Balance 1,460 before, 1,449 after.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| LP1 | `create_tiles_pro`, style mode | 16 numbered tiles (the plan's "LP1's words") | `style_images` six of the game's 16 px tiles: the quarry's earth, rock wall, wall face and outcrop (atlas row 25), and `rocks.png`'s gold ore and crystal rocks laid on the earth; `outline_mode` segmentation; no palette | 10 | tiles `69ab422b-3cae-47ef-820c-387af6b3cd5a`, `lava-probe/L1/tile_0..15.png` |
| LP2 | `create_topdown_tileset`, standard | lower "molten lava pool, glowing bright orange and yellow with dark crust swirls"; upper "dark cave floor of cooled basalt, black-brown volcanic rock, cracked and dusty"; transition "a low rim of dark rock with a thin glowing red edge where it meets the lava" | 16 px, transition 0.25, raggedness 0.35, lava not walkable, floor walkable | 1 | tileset `3105f94e-ad68-436a-bc26-9784f2166fe2`, `lava-probe/L2/` |

**Step 1, the cavern.** Raw output in `lava/LC1/` and `lava/LC2/`, the style pictures in
`lava/style/`, the fitting script `lava/fit/fit_lava.py` (with `oklab.py` and `lift.py`; run from
the project root with `PYTHONPATH=art/pixellab/lava/fit`). Balance 1,449 before, 1,414 after: this
step's two calls are 25; the other 10 were another session's, made in the same hour.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| LC1 | `create_tiles_pro`, style mode | 16 numbered tiles (below) | `style_images` six 16 px tiles (`lava/style/`): the quarry's earth, rock wall, wall face and ladder (atlas row 25), and LP1's lava (1) and crust (3); `outline_mode` segmentation; no palette | 10 | tiles `431c4c88-cc79-494f-86ad-c07b29f7f35c`, `lava/LC1/tile_0..15.png`, `sheet_x8.png` |
| LC2 | `create_topdown_tileset`, pro | lower "molten lava pool, glowing bright orange and yellow with slow dark crust swirls, tiny cosy medieval farming RPG"; upper "dark grey-brown basalt cave floor, worn flat and quiet, tiny cosy medieval farming RPG"; transition "a low rim of dark rock with a thin glowing red edge where it meets the lava" | 16 px, transition 0.25, raggedness 0.35, `style_image_url` `lava/style/cavern_style.png` (320x176, made by script: the floor's sketch laid with LC1's lava, crust, wall and face, the floor lifted, the game's plain rock and the cat hero), lava not walkable, floor walkable, medium detail, medium shading, view high top-down | 15 | tileset `00a9b14b-0b36-468d-af80-18b0b7a1bfe4` (base tiles: lava `81a14c36-6ad4-4eae-b291-57a30300a2a3`, floor `abc1da8e-eaf2-48fc-8d75-ebc4784fbd62`), `lava/LC2/sheet.png` with `metadata.json` |

**LC1's words:** 1). glowing molten lava, bright orange and yellow, slow dark crust swirls, filling
the whole tile edge to edge 2). molten lava, deep orange with yellow hot spots and a few thin dark
cooling swirls, filling the whole tile 3). dark basalt cave floor, warm dark grey-brown volcanic
rock, worn flat and quiet, a little lighter than black 4). dark grey-brown basalt cave floor with a
few small cracks and grit, quiet 5). top of a rough dark volcanic rock wall seen from above, cracked
black-brown stone 6). the face of a dark volcanic rock wall seen from the front, a faint orange glow
at its foot 7). cooled lava crust, dark basalt plates with thin glowing orange cracks between them
8). a wooden ladder leaning up a dark volcanic rock wall, seen from the front 9). a thin scatter of
pale grey ash lying on dark basalt floor 10). the face of a dark volcanic rock wall with a thin
glowing orange ember seam running down it 11). molten lava, orange and gold, gentle swirls of darker
orange, filling the whole tile 12). plain dark warm grey basalt ground, worn smooth, quiet 13). top
of a dark volcanic rock wall seen from above, black-brown boulders packed together 14). the face of
a dark basalt rock wall seen from the front, rough vertical stone 15). cooled black lava crust with
faint red glowing cracks 16). a dark volcanic rock wall face with a small glowing orange vein of
embers. (The files count from 0: `tile_0` is 1).)

## What step 1 used (the fitting script: hand edits in **bold**)

| Sheet, place | From |
|---|---|
| atlas (0, 38), lava | LC1's 1, whole |
| atlas (1..3, 38), lava's other frames | **LC1's 1 rolled along (4, 4) pixels a frame, wrapping** (as the water's frames were made; the plan's L6) |
| atlas (4, 38) and (5, 38), basalt floor and its solid twin | **made by script from PixelLab's basalt colours** (LC1's 3 and 4: each of PixelLab's floor tiles is a lighter square in a darker frame, which laid cell by cell shows a grid): the plain colour with a fixed grain of 11% its darker colour, 2% the darkest and 4% LC1's 4's grit, **lifted 0.13 in OKLab lightness** (L7) |
| atlas (6, 38), basalt wall | LC1's 5, **lifted 0.08** (its dull pixels; anything glowing kept) |
| atlas (7, 38), its face | LC1's 6, **lifted 0.08** |
| atlas (0, 39), crust | LC1's 7, **its dull plates lifted 0.09**, its glowing cracks kept |
| atlas (1, 39), ladder up | LC1's 8, **lifted 0.08** |
| atlas (2, 39), ash | **LC1's 9's pale drift alone (lightness over 0.62, grey), the floor under it taken away** |
| atlas (3, 39), ember seam | **LC1's 16's glowing vein and the dark pixels at its edges, the rest taken away** |
| `ground_edges.png` row 10, the rim's sides | **LC2's four edge tiles (floor on one side, lava on the other): the rows (or columns) of rim between them, moved so the rim begins at the lava cell's edge, three pixels deep; a cell's piece is the union of its sides' strips. The south rim, which LC2 draws one row deep, is the north rim mirrored** |
| `ground_edges.png` row 10, the rim's corners | **made by script from the north rim: an arc of it round the corner pixel, each pixel the rim's row at its distance from the corner** (LC2's corner tiles keep their rim about the tile's middle, too far in to move out whole) |

**The palette.** The lava's oranges and reds, the rim's near blacks and the basalt's warm greys lie
far from the 175: the fitting script adds 12 colours (k-means over the 92 colours drawn more than
0.035 from the 175, or 0.012 for the basalt's quiet greys, which a near miss split into blotches;
centres closer than 0.045 merged) after a `# lava:` line. The master palette is 187; the first 175
are as they were. Every picture of the step is brought onto it by the nearest colour in OKLab
(worst 0.044).

## The sword (2026-12-01; `docs/progress/sword-plan.md`)

The probe was one call, made while the plan was written; step 1 made no new call: it fits two of
the probe's 64 candidates, the ones the user chose (D2: 3, the Wooden Sword, and 10, the Iron
Sword). The balance was 1,449 before the probe and 1,414 after: the other 25 were spent by other
sessions in the same minutes.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| SW1 | `create_1_direction_object` | description "a short one-handed sword standing straight up, point at the top, pommel at the bottom, centred, the whole sword filling the canvas height, seen flat from the side," + the style sentence; 16 `item_descriptions`: four wooden swords upright, four iron swords upright, a long thin and a short stubby of each, a wooden and an iron at a diagonal, a wooden and an iron from a high angle; the other 48 from the description | top-down, 24 px (the style pictures: the Wooden and Iron Sword icons padded to 24x24, the cat standing and slashing, cropped to 24x24, all in `sword-probe/style/`), no palette | 10 | object `a5dac5e3-70d4-4ae2-b407-c94886001f43` (left in review), all 64 in `sword-probe/upright-24/` |

## What the sword's step 1 used (the fitting script `sword-probe/fit/sword_sheet.py`: hand edits in **bold**)

| Sheet, place | From |
|---|---|
| `sword.png` `wood_0` to `wood_31` | SW1's candidate 3 (`upright-24/frame_3.png`), onto the master palette's first 175 colours (nearest in OKLab: the lava cavern's 12 are not used), its grip the pixel (12, 21), 20 px below its point; turned by script to 32 angles (Scale2x three times, turned, each pixel a vote of the 6x6 samples inside it; right, down, left and up turned exactly), then cleaned by script: pinholes filled with their darkest side, lone specks taken off, the shape's edge made the outline (its darkest outline colour) where the turn had left a blade's colour, 3 or 4 pixels an angle |
| `sword.png` `iron_0` to `iron_31` | SW1's candidate 10 (`upright-24/frame_10.png`), the same steps, its grip (12, 21) too; 1 to 4 pixels an angle cleaned |
| the flash row | the shape of each frame, white |

No hand edits. Every point lies 19.7 to 20.4 px from its grip along its angle (a test holds it to
20 +- 1). The stills of play are made by `sword-probe/fit/sword_stills.gd`, a one-off run by its path.

## The Cragboar (2026-12-01; `docs/progress/quarry-charger-plan.md`)

**The probe** (made for the plan; its words and what it showed are kept here as the plan asked):
raw output in `quarry-charger-probe/P1/`, the style pads in `quarry-charger-probe/style-pads/`.
Balance 1,470 before, 1,460 after.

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

**Step 2, its art.** Raw output under `quarry-charger/` (`Q1/`, the 64 candidates and their
`sheet.png`; `<character id>/`, each character's rotations and animations), the fitting script
`quarry-charger/fit/fit_cragboar.py` (with `oklab.py`, and `vivid.py` and `oklab_v.py`, the
vibrant plan's remap). Balance 1,414 before, 1,391 after: 23 generations (the plan's estimate
about 25).

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| Q1 | `create_1_direction_object` | description "small stone boar monster of a cosy medieval farming RPG mine, seen straight from the front facing the viewer, symmetrical, low and heavy, built to charge," + the style sentence; 20 `item_descriptions` (below), the rest of the 64 the description's | top-down, 24 px; style pictures P1's candidates 7 and 15, the cat hero's and the goblin's pads (`quarry-charger-probe/`); no palette | 10 | object `e7aebe91-f3e5-41e4-9d16-5b75115cfd1b`, all 64 in `quarry-charger/Q1/` (left in review on PixelLab); **candidate 1 the front** (straight on, symmetrical, amber eyes, tusks), candidate 9 the back |
| Q2 | `create_character` v3, reference, quadruped (template `bear`) | "a small stocky boar made of grey quarry stone, a crest of jagged rock spikes along its back with rust-orange copper ore glints, two short pale stone tusks, small glowing amber eyes, four stubby legs, low and heavy," + the style sentence | reference Q1's 1 laid in a 32x32 canvas (`Q1/reference_32.png`, its feet on row 29), 4 directions, low top-down | 1 | `8e9955b1-8058-4b54-8cd4-52aeb469501f`: not used (from behind tall and thin, 28 rows) |
| Q3 | `create_character` v3, reference, quadruped (`bear`) | Q2's, with "short and low" and "a compact body no longer than it is tall" | as Q2, and `direction_images` north: Q1's 9 laid the same way (`Q1/north_32.png`) | 1 | **`641555f8-7074-4232-864c-3b19e76c8e61`, used**: the front and back as given, the sides 30 px long with the crest along the back |
| Q4 | `animate_character` template | `walk-4-frames` | all four directions | 4 | group `10e83916-2553-4df1-89e6-6290e1595bf0`: west used; south and north not (a rounder, bear-like head; red and yellow flecks from behind) |
| Q5 | `animate_character` v3 | "winding up to charge: head lowered with the tusks forward, one front hoof pawing and scraping the ground, back hunched, the body staying in place" | south, north, west, 4 frames, no first frame | 3 | group `9fd5c72a-6ad1-4de2-a25d-35d683ab2c63` |
| Q6 | `animate_character` v3 | "charging at full speed, head down with the tusks forward, legs stretched out in a fast gallop, a looping run cycle" | south, north, west, 4 frames, no first frame | 3 | group `f99147f3-e6a9-43b3-a0ed-a019766c915d` (cyan and white specks round some frames, taken off by script) |
| Q7 | `animate_character` v3 | "dazed and stunned after crashing: slumping down flat onto its belly, legs splayed out, head drooping low, eyes shut, staying slumped" | south, 4 frames, no first frame | 1 | group `0cb0a308-aba9-4d59-a199-acfb39f77354` |

**Q1's words:** 0-3 "a stocky boar made of grey quarry stone, seen straight from the front facing
the viewer, symmetrical, a crest of jagged rock spikes along its back with rust-orange copper ore
glints, two short pale stone tusks either side of a flat snout, small glowing amber eyes, four
stubby legs, head low"; 4-7 "a rock boar monster facing the viewer head on, front view,
symmetrical, round body of rough grey stone, rock spikes on its back tipped with copper ore, two
pale curved tusks, glowing amber eyes, short legs planted"; 8-11 "a grey stone boar seen from
straight behind, back view facing away from the viewer, symmetrical, a ridge of jagged rock spikes
with copper ore glints down its back, a short stubby stone tail, four stubby legs, its tusks just
showing either side of its head"; 12-15 "a stocky boar of grey quarry stone seen from the side
facing left, a crest of jagged rock spikes with copper ore glints along its back, short pale stone
tusks, a small glowing amber eye, four stubby legs, body filling the width"; 16-17 "a stone boar
facing the viewer straight on, front view, symmetrical, pawing the ground with its head down and
tusks forward, angry, ready to charge, rock spikes on its back with copper ore, amber eyes"; 18-19
"a stone boar facing the viewer straight on, front view, symmetrical, dazed and slumped flat on its
belly, eyes shut, legs splayed, rock spikes on its back with copper ore". (The tool laid the
candidates in its own order: the fronts are 0 to 3 and 16, 17, the backs 8 to 11, the sides facing
right 40 to 43.)

## What the Cragboar's step 2 used (the fitting script `quarry-charger/fit/fit_cragboar.py`: hand edits in **bold**)

All from Q3's character `641555f8-...` (`Idle/`). An animation's canvas is 40 or 44 px, the
rotations' 32: a frame keeps its column on the rotation (the margin taken off), and its lowest row
is stood on row 23 of a 32x24 frame.

| Frame | From |
|---|---|
| `front` | the south rotation (Q1's 1, as given) |
| `front_step` | Q6 south frame 3, its specks taken off |
| `front_windup` | Q5 south frame 1 (a front hoof out, pawing) |
| `front_rush` | Q6 south frame 2 |
| `back` | the north rotation (Q1's 9, as given) |
| `back_step` | Q5 north frame 0 |
| `back_windup` | Q5 north frame 3 (hunched) |
| `back_rush` | Q6 north frame 0 |
| `side` | the west rotation |
| `side_step` | Q4 west frame 1 |
| `side_windup` | Q5 west frame 1 |
| `side_rush` | Q6 west frame 1, its specks taken off, **and two white pixels of its dust left on its outline at (24, 6) and (24, 7)** |
| `dazed` | Q7 south frame 1 (slumped, its eyes shut) |
| the flash row | each frame's shape, white |

**By script (P14), every frame:** only the largest group of touching pixels kept (the beast, not
the specks round it); each colour through **the vibrant plan's change** (`vivid.py`, as the cat
hero's were: PixelLab drew in the colours of before it), then onto the master palette as it stands
(187) by the nearest colour in OKLab (worst 0.050): 50 of its colours, none added.

## The lava cavern's step 2 (2026-12-02; `docs/progress/lava-cavern-plan.md`, "Step 2 as built")

Raw output in `ember/E1/` (`frame_0..63.png`), the style pictures in `ember/style/` (the game's own
16 px pictures: the Iron Pickaxe, Hoe and Watering Can icons, the gold ore and gold bar icons, the
gold ore and crystal rocks, and the 16 px wanderer), the fitting script `ember/fit/fit_ember.py`
(run from the project root with `PYTHONPATH=art/pixellab/lava/fit`; it refuses to run twice).
Balance 1,391 before, 1,381 after.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| E1 | `create_1_direction_object` | description: phase C's shared words, "small item icon or prop of a cosy medieval farming RPG, tiny cosy medieval farming RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left"; 23 `item_descriptions` (below) | name "ember tier", view top-down, `style_images` the eight in `ember/style/`, no palette | 10 | object `6ab0cda9-47bf-4adf-8468-1120c4054ff3` (left in its review state), `ember/E1/frame_0..63.png` |

**E1's words** (the files count from 0): 0 to 3, the ore: "item icon, lump of dark volcanic rock
holding bright red-orange glowing ember crystals"; "item icon, chunk of black basalt rock with three
glowing red-orange ember crystals poking out"; "item icon, rough dark rock with a cluster of fiery
orange ember crystals glowing in it"; "item icon, a nugget of glowing ember ore, dark red crystal
shards with bright orange cores in a dark stone". 4 to 7, the bar: "item icon, ingot of glowing ember
metal, deep red with bright orange hot edges, a trapezoid bar"; "item icon, ingot of dark red ember
metal with a fiery orange shine, a trapezoid bar"; "item icon, bar of smelted ember metal, crimson
and orange like cooling embers, a trapezoid bar"; "item icon, a trapezoid ingot of red-orange ember
metal with a bright yellow glint". 8 to 13, the rock, each ending "tiny cosy medieval farming RPG
sprite, dark outline, warm earthy colours, light from the top left": "grey cave rock with bright
red-orange glowing ember crystals growing out of it"; "dark grey cave rock with glowing red ember
crystals in it"; "grey cave rock with fiery orange ember ore crystals poking out of its top"; "chunky
grey cave boulder with a vein of glowing red-orange ember crystals"; "grey cave rock with small bright
red ember gems glowing in it"; "grey and black cave rock holding glowing orange ember crystals". 14 to
19, the tools: "item icon, pickaxe with a wooden handle and a dark red ember metal double pointed head
glowing orange at its edges"; "item icon, mining pickaxe, wooden handle diagonal, crimson ember metal
head across the top with fiery orange tips"; "item icon, garden hoe with a long wooden handle and a
small square dark red ember metal blade glowing orange at its edge"; "item icon, farming hoe, wooden
handle diagonal, crimson ember metal blade at the top with a fiery orange edge"; "item icon, watering
can of dark red ember metal with orange glowing trim, a long spout to the right and a handle on top";
"item icon, crimson ember metal watering can with a long spout, seen from the side, spout to the
right, bright orange rim". 20 to 22, simpler: "item icon, lump of dark rock with red-orange glowing
ember crystals, simple"; "item icon, ingot of red ember metal, simple trapezoid bar"; "grey cave rock
with red-orange ember crystals in it, simple, tiny cosy medieval farming RPG sprite, dark outline".

## What step 2 used (the fitting script `ember/fit/fit_ember.py`: hand edits in **bold**)

| Sheet, place | From |
|---|---|
| `items.png` 81, `ember_ore` | E1's 3, whole |
| `items.png` 82, `ember_bar` | E1's 4, whole |
| `items.png` 83 to 85, the Ember Pickaxe, Hoe and Can | **the plain tool's icon, each pixel the copper icon changes (its grey iron) taken to the ember metal by the grey's lightness** |
| `rocks.png` 11, `ember_ore` | E1's 8, whole |
| `held_tools.png`, the last 18 (`ember_<tool>_<facing>_<pose>`) | **the plain tool's frame, its iron taken to the ember metal as the icons'** |
| the flash rows | each picture's shape, white |

**The ember metal:** seven of the master palette's lava colours, chosen to match E1's own ember tools
(its 14 to 19: dark crimson, red and orange with a yellow-orange glint), each grey of the plain iron
going to one by its OKLab lightness (under 0.49, 0.55, 0.63, 0.72, 0.79, 0.90, and above): 5e0a02,
740a02, ae0111 (twice), ce2f09, fd6103, ec9034. **E1's own tools were not used whole:** the tiers of
each tool share one shape. **The palette:** E1's candidates onto the master palette (187) by the
nearest colour in OKLab (worst 0.049); no colour added.

## The hero's backpack, a trial (2026-12-04; `docs/progress/hero-backpack-plan.md`)

The user's request: "fix the animation of the hero why is something moving at the front of him make
him have a backpack and no moving animation of his clothes". A trial of the two likely ways, shown
as stills in `docs/progress/hero-backpack/`; nothing in the game changed. Raw output under
`art/pixellab/hero-backpack/`. No palette in any call.

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| K1 | `character_equipment` make_item | slot `back`, "a small brown leather backpack with two shoulder straps and a buckled flap, worn over the blue cape", named "Backpack" | on the cat, `751b6090-...` | 6 | item `f8b37fad-0d4b-4dbc-90aa-f33b7f856882`, a layer on each of the eight rotations (`hero-backpack/equipment-backpack/`): a small pack from behind, straps from the front, **from the side only a wavy strap**; not used. It grew the cat's canvas to 44x44 (nothing scaled; his animations keep theirs) and is worn by him on the website (free to take off) |
| K2 | `create_character_state` | "wearing a small brown leather backpack with two shoulder straps on his back, over the blue cape; the straps show on his chest from the front; the blue cape is shorter and hangs straight and still behind him; everything else the same" | state "Backpack", `use_color_palette_from_reference` | 10 | `9beb82f1-01ce-4d5e-9a46-c5f294160920`, 44x44, eight rotations (`hero-backpack/state-backpack-9beb82f1/rot_*.png`): the same cat with a clear pack from behind and the side, straps in his jerkin's brown from the front |
| K3 | `animate_character` v3 | A3's walk + "; the blue cape, the red scarf and the backpack stay perfectly still and keep the same shape in every frame, only the legs, arms and tail move" | on K2; south, north, west, 6 frames, no first frame | 3 | `backpack-walk-still` (group `8cb7bd77-3870-4ecd-b424-d4cc811f4874`): the pack steady, **the cape still sways** (from behind its hem flares in frames 3 to 5) |
| K4 | `animate_character` v3 | "running at a steady jog with quick clear steps, legs lifting and pumping, arms swinging, body upright and leaning only a little, a looping run cycle; the blue cape, the red scarf and the backpack keep the same shape in every frame, only the legs, arms and tail move" | on K2; south, west, 6 frames, no first frame | 2 | `backpack-run-still` (group `9642d115-8c1e-412f-a7c4-c0e3229bc7db`): cleaner than C6's run, the cape still flares from the front in frame 4 |

**Spent in the trial: 21 generations.** The balance after: 1,360.

**By script (the trial's, with the session's notes, `hero-backpack/`):** the pack is the pixels where
K2's rotations differ from the cat's own, its browns and their outline; both ways bring colours onto
the master palette as the cat's were (the vibrant plan's change, then the nearest colour; near-black
to the outline's black), stand each rotation in his frame by the rows taken out of his cape (none
from the front, two from behind, one from the side), and **hold the cape and scarf** to one frame
(the idle, or a run's first frame) moved only as far as his head moves, his body and limbs laid over
it, the outline drawn round again.

## The hero's backpack, built (2026-12-04; `docs/progress/hero-backpack-plan.md`, "As built")

The user chose Way C, the mix, with the cape kept and held still, the straps lightened by script, and
the cape held in the shield and bow poses. One more call; raw output under
`art/pixellab/hero-backpack/state-backpack-9beb82f1/Backpack/animations/backpack-run-still/north/`.

| # | Tool, mode | Words / template | Settings | Cost | Result |
|---|---|---|---|---|---|
| K5 | `animate_character` v3 | K4's words | on K2; north, 6 frames, no first frame, into K4's group | 1 | `backpack-run-still` north: the run from behind, steadier than his old one; used |

**What became what:** the run's 18 frames (columns 15 to 20) are K4's south and west and K5's north,
fitted and held still by script. The pack laid on his other frames is cut from K2's rotations (south
not used: its straps were brown on his brown jerkin, and the straps are drawn by script). K1 and K3
were not used. **Spent on the backpack: 22 generations** (the trial's 21 and K5). The balance after:
1,359.

## Wasteland N1 (2026-12-16; `docs/progress/N1-plan.md`): the look tried in stills

Trial pieces for three looks of the wasteland, shown only in stills (`docs/progress/wasteland/N1/`):
**nothing here is in the game.** Raw output under `art/pixellab/wasteland-n1/` (`W1/` to `W4/`, each
with a `sheet.png`; the style pictures sent are in `style/`). The balance before: 1,359. After:
**1,319** (40 spent; the month refills on 2026-12-28).

**The style sentence for the wasteland** (the drawing half of the old sentence kept, the mood half
changed): *"tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape,
dark outline, warm earthy colours, light from the top left"*.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| W1 | `create_tiles_pro`, style mode | "1). dry cracked earth, pale ochre, a few thin dark cracks, quiet and plain, filling the whole tile edge to edge 2). dry dusty ground, plain warm tan, a fine grain of small specks, very quiet, filling the whole tile 3). parched grey-brown earth with small stones and grit, quiet, filling the whole tile 4). dried dead grass the colour of straw, short and even, a few pale tufts, quiet, filling the whole tile 5). dried yellow-brown meadow grass, sparse, with a little bare earth showing through, filling the whole tile 6). pale withered grass, dull olive and straw, short and flat, very quiet, filling the whole tile 7). an old packed dirt road, darker brown earth with two faint wheel ruts and a few pebbles, filling the whole tile 8). an old road of broken grey paving stones with dust between them, worn and uneven, filling the whole tile 9). low murky pond water, dull grey-green with a few pale ripples, filling the whole tile 10). freshly dug dark brown earth, loose clods, filling the whole tile 11). dry earth stained rust orange, iron flakes and dark oil spots, filling the whole tile 12). rubble of broken pale stone and splintered timber lying on dry earth, seen from above, filling the whole tile 13). dry earth strewn with small bits of rusted iron scrap, seen from above, filling the whole tile 14). hard baked clay ground, wide shallow cracks in a net, warm light brown, filling the whole tile 15). plain dry earth, warm ochre brown, almost flat colour with faint specks, filling the whole tile 16). old riveted iron floor plates, rusted brown-orange, seen from above, filling the whole tile" | `tile_type` square_topdown, `outline_mode` segmentation, five style tiles sent as uploads (the game's grass, path, quarry earth, water and marsh ground: `style/grass.png` and the rest), no palette | 10 | `4ff91fc9-e393-408a-8261-39100e9b91d6`, 16 tiles of 16 px (`W1/tile_0.png` is the first description). All usable as ground. 0 cracked pale ochre (its cracks repeat in sight when tiled), 1 flat tan, 2 grey-brown grit, 3 straw grass with tufts, 4 yellow-brown dried grass, 5 olive withered grass, 6 a rutted road (streaks upright), 7 broken paving, 8 murky water, 9 dug earth, 10 rust-stained, 11 rubble, 12 scrap-strewn, 13 baked clay in a net, 14 plain ochre with specks, 15 iron plates |
| W2 | `create_tiles_pro`, style mode | "1). golden straw thatch roof seen from the front, old and grey in places, a patch of riveted rusty iron plate over a hole 2). old thatch roof seen from the front, weathered dull straw, a wooden board patch nailed over it 3). blue grey slate roof seen from the front, several slates missing, a patch of rusty iron plate 4). clay roof tiles seen from the front, faded terracotta, some tiles broken, a patch of grey planks 5). roof of overlapping rusted iron plates with rivets seen from the front, brown and orange rust 6). roof of mismatched patched boards and iron plate seen from the front 7). half-timbered upper house wall, grey dirty plaster panels between dark weathered wooden beams, cracks 8). half-timbered upper house wall with a small window boarded over with two planks 9). half-timbered upper house wall with a small window of four panes, one pane glowing warm yellow, the others dark 10). house ground floor wall of pale stone blocks, weathered, a riveted rusty iron plate patching a hole 11). house stone wall with a small square window boarded over with planks 12). house stone wall with a small square window with a warm yellow light inside 13). a heavy wooden plank house door banded with rusty iron, framed by stone 14). house ground floor wall of old pale stone blocks, cracked, dust at its foot 15). a wall of upright rusted iron plates riveted together, seen from the front 16). a wall of old grey weathered planks with a nailed iron patch, seen from the front" | `tile_type` square_topdown, `outline_mode` outline, eight style tiles sent as uploads (the game's clay, slate and thatch roofs, the upper wall, the stone wall, the door and both windows), no palette | 10 | `450f1760-fc4d-45a3-830b-1786745dece5`, 16 tiles of 16 px. The roofs, the stone walls, the boarded window and the door are good. **The half-timbered tiles (6 to 8) have near-black teal beams**, unlike the game's brown: not used (the game's own upper wall was weathered by script instead) |
| W3 | `create_1_direction_object` | description: "a great rusted iron engine or ruin of old ironwork, long dead, half sunk in dry ground, filling the canvas, " + the style sentence. Sixteen items, in order: a digging drum on its side with a toothed wheel at its nose; a digging drum with a ring of teeth, in a mound; a ploughing engine (a long frame, five blades, two broad wheels); a plough frame with spoked wheels, tilted; a toppled watch engine ("a squat round kettle body, one great dark lamp, short folded legs, not shaped like a person"); a fallen watch engine (a fat riveted pot body, a single large dark lamp, stubby legs); a tall timber pole with an iron cross-arm, two dark dead glass lamps and a loose wire; a leaning wooden lamp pole with one broken dark lantern; a big scrap heap (plates, pipes, a broken spoked wheel); a scrap heap of plates and gear wheels; a huge gear wheel half buried upright; a broken boiler cylinder split open; a great iron engine wheel lying flat; a chimney pipe and plates of a buried engine out of a mound; a great dead digging engine's hull sunk in cracked earth; a great dead ploughing engine sunk in cracked earth | view top-down, 64 px (16 candidates), three style pictures as base64 (`style/big_hero_bram.png`, `big_well.png`, `big_boar_rocks.png`, cut to 31 colours to be small; the Warden left out so nothing leaned toward a person's shape), no palette | 10 | object `ffeb85ea-812a-4e20-bc2b-b21e12c013df` ("wasteland n1 large pieces"), left in review on the website; `W3/frame_0.png` to `frame_15.png` in the items' order. All sixteen good and **none shaped like a person**. Frame 4 (an iron ball on four legs with a lens) is the nearest to "a robot": not used. **The first try of this call was refused** before anything was charged: a style picture's base64 had a letter wrong |
| W4 | `create_1_direction_object` | description: "tiny thing of a dry dead land, lying or standing on bare dry earth, very small, few pixels, " + the style sentence. Sixty-four items, in order: 0 a small tuft of dry dead grass, pale straw; 1 short dry straw blades; 2 a sparse withered brown tuft; 3 a thin dark crack; 4 a small net of fine cracks; 5 two tiny grey pebbles; 6 three small stones and grit; 7 pale dust specks; 8 a rusted bolt and nut; 9 a bent piece of rusty plate; 10 a tiny rusted gear half buried; 11 a rusty wire coil; 12 a dark oil stain; 13 a dead weed sprig; 14 a withered flower; 15 dry fallen leaves; 16 a shard of broken glass; 17 a green sprout through cracked earth; 18 a hardy green weed with a yellow flower; 19 a dead lamp post (black iron, a dark broken lantern); 20 a leaning old iron lamp post; 21 a small dead bush; 22 a dry thorn bush; 23 a tall clump of dry yellow grass; 24 a small heap of rusted scrap; 25 a scrap heap with a broken gear; 26 a rusty iron barrel with rivets; 27 a crate patched with plate; 28 a fence of rusty plates and a post; 29 an old wooden fence, one rail broken; 30 an old stump, grey and dry; 31 a cracked clay pot; 32 a rain barrel with a lid; 33 a round stone well boarded over; 34 a pile of pale stone rubble and a beam; 35 a rusted pipe sticking up; 36 a large rusted cog lying flat; 37 a leaning signpost with a blank board; 38 a ring of stones round cold ash; 39 a stake with a rag; 40 a dry grass tuft, straw; 41 dead grass blades; 42 a crack, a thin dark line; 43 a forked crack; 44 small pebbles, grey and tan; 45 specks of rust; 46 a rusty nail and washer; 47 a scrap of rusted iron; 48 a tiny sprout, two green leaves; 49 a dead iron street lamp; 50 an unlit old lamp post with a cracked lantern and a trailing wire; 51 a dead bush of bare twigs; 52 a clump of tall dry reeds; 53 a heap of rusty scrap; 54 a dented iron cask with rivets; 55 a crate of salvaged iron parts; 56 a fence of patched planks and plate; 57 a broken wooden fence; 58 a dry cracked stump; 59 a heap of pale stone rubble; 60 a bent rusted rod; 61 a half-buried cog wheel; 62 a patch of dry moss; 63 a small drift of pale sand | view top-down, 16 px (64 candidates), five style pictures as base64 (`style/s16_tuft.png`, `s16_rock.png`, `s16_lamp.png`, `s16_stump.png`, `s16_pebbles.png`), no palette | 10 | object `ad797b98-4748-49f7-ba4d-ea003b6b83e6` ("wasteland n1 small pieces"), left in review on the website; `W4/frame_0.png` to `frame_63.png` in the items' order. All sixty-four usable |

**What became what in the stills** (by the scratchpad's `build_look.py` and `make_props.py`; each
piece first lifted toward the vibrant palette in OKLab, lightness to the power 1/1.10 and chroma
x1.30; **not** snapped to the master palette, which is N2's work):
- The ground at heights 0 to 3 (atlas rows 0 and 8): W1 14 for looks A and B (lightened), W1 3 for C.
  The road (row 2): W1 7 for A and B, W1 2 for C. The fringe (`ground_edges.png` rows 0 to 7) was
  refilled with the new ground's pixels by script.
- The ground's details, frames 0 to 9 (A and B): W4 3, 43, 0, 48, 1, 40, 7, 4, 5, 8. For C: frames 0,
  1, 4, 5 from W4 1, 42, 0, 40.
- The three flowers and the tuft (row 6; A and B): W4 21, 23, 22 and 2. The lamp post (5, 13): W4 19.
- Roof patches, each laid into one piece of a roof: the plate of W2 0 on the thatch's right eave, the
  board of W2 1 on the thatch's left top, the planks of W2 3 on the clay's left eave, the plate of
  W2 2 on the slate's right top; two holes drawn by script. The stone wall: W2 13. The ground-floor
  window: W2 10 (boarded). The door: W2 12.
- The hulks and poles (sprites in the scene, a soft shadow baked under each): W3 0 (drum), 3
  (plough), 5 (watch engine), 6 (pole), 7 (leaning pole), 9 (scrap heap), 10 (gear), 13 (chimney),
  14 (digging hull), 15 (sunk plough). The wires were drawn by script.
- By recolour only, no PixelLab: the roofs, the upper walls and their windows weathered, the water
  made murky, the lily pads, tall grass, weeds and bush withered, and for looks B and C every
  picture of `world/tiles`, `gameplay/art` and `gameplay/player` remapped as one.
- Not used: W1 0, 1, 4 to 6, 8 to 13, 15; W2 4 to 9, 11, 14, 15; W3 1, 2, 4, 8, 11, 12; most of W4.
  They are there for N2 and N3 to draw on.

## Wasteland N2 (2026-12-16; `docs/progress/N2-plan.md`): the ground and the sky

Look B of N1, "dust" (a working choice, not the user's approval), put into the game. One call; the
rest of what changed was N1's pieces and recolour by script. Raw output under
`art/pixellab/wasteland-n2/` (`W5/tile_0.png` to `tile_15.png` and a `sheet.png`; the style tiles
sent are in `style/`). The balance before: 1,319. After: **1,309** (10 spent; 50 spent in the pivot
so far; the month refills on 2026-12-28).

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| W5 | `create_tiles_pro`, style mode | "1). an old road of hard packed earth, plain grey-brown, very quiet and even, three small flat grey stones pressed into it, filling the whole tile edge to edge 2). an old cart road of packed earth, plain dull brown, almost flat colour with a few faint specks and one flat stone, filling the whole tile 3). a worn road of pale grey trodden dust, very plain, a few tiny pebbles, filling the whole tile 4). an old road of packed grey-brown earth with a few flat worn paving stones half buried in it, mostly plain earth, filling the whole tile 5). a road of fine grey gravel pressed flat, very quiet even grain, filling the whole tile 6). an old road of hard dark clay, plain, with two short thin cracks, filling the whole tile 7). plain dry earth, pale warm tan, almost flat colour with very faint specks, very quiet, filling the whole tile 8). dry dusty ground, plain sandy tan with a fine even grain of tiny specks, filling the whole tile 9). dry pale earth with three very faint thin hairline cracks, quiet and plain, filling the whole tile 10). wind-swept pale dust with faint soft ripples, plain warm tan, filling the whole tile 11). drying marsh mud, dull olive brown, plain and quiet, a few flecks of dead moss, filling the whole tile 12). dried cracked mud of an old fen, dark grey-brown, faint fine cracks, a little dull green moss, filling the whole tile 13). low murky pond water, dull grey-green, still, a few short pale ripples, filling the whole tile 14). shallow muddy water, dull brown-green, quiet, a few pale ripple dashes, filling the whole tile 15). dry earth of an old abandoned field with faint shallow furrows, plain tan, filling the whole tile 16). plain dry ground strewn with a few tiny grey stones and grit, warm tan, quiet, filling the whole tile" | `tile_type` square_topdown, `outline_mode` segmentation, six style tiles sent as uploads (`style/n1_dry_earth.png`, N1's W1 tile 14; `n1_grey_earth.png`, W1 tile 2; the game's `path.png`, `quarry_earth.png`, `water.png` and `marsh.png`), no palette | 10 | `bed4d15b-4873-4c89-b734-f58d93cc31c7`, 16 tiles of 16 px (`W5/tile_0.png` is the first description). All usable. 0 a grey-brown packed road with three flat stones (232 of its 256 pixels one colour), 1 a brown road, 2 pale grey dust, 3 paving in earth, 4 gravel, 5 dark clay, 6 pale tan and flat, 7 tan in two colours, 8 pale earth with faint hairline cracks, 9 wind ripples, 10 olive-brown marsh mud, 11 cracked fen mud, 12 murky grey-green water, 13 muddy brown-green water, 14 furrows, 15 tan with grit |

**What became what in the game** (by the scratchpad's `n2_build.py`, kept with the session's notes;
each PixelLab piece first lifted in OKLab, lightness to the power 1/1.10 and chroma x1.30, then
brought through the same dust remap as the palette, then onto the palette):
- **The ground at heights 0 to 7** (atlas rows 0 and 8, and the ground under the tree, the rock and
  the fence in row 3): N1's **W1 tile 14** (plain ochre with specks), cut to three colours and
  shifted to the plain colour `dbae76`; each rise is the same tile brought by one ratio, as before.
- **The old road** (row 2, one picture at every height as the path was): **W5 tile 0**, cut to four
  colours; its plain colour `9c8468`. N1's stills used W1 7 (ruts), whose streaks stood upright on a
  road running east to west and whose plain colour was too little of the tile for the tests.
- **The fringe** (`ground_edges.png` rows 0 to 7): refilled with the new ground's pixels by script,
  its marks one darker lip (`c2975f` at height 0); shapes untouched.
- **The ground's details, frames 0 to 9:** N1's W4 3 (`hairline`), 43 (`forked_crack`), 0
  (`dry_tuft`), 48 (`sprout`, kept green), 1 (`straw`), 40 (`dead_tuft`), 7 (`dust_specks`), 4
  (`crack_net`), 5 (`pebbles`), 8 (`bolt`); each snapped to colours the ground's own pictures have,
  and the two cracks brought 35% toward the ground's colour so they read as cracks, not twigs.
  Frames 10 to 15 (the path's) are the old pictures recoloured toward the new road.
- **The three flowers and the tuft** (row 6, columns 0 to 3): N1's W4 21 (a dead bush), 23 (tall dry
  grass), 22 (a thorn bush) and 2 (a withered tuft). Their tile names (`flowers_red` and so on) are
  the maps' and did not change.
- **By recolour only, no PixelLab:** the water (the old tiles made murky, their movement kept), the
  marsh's ground, reeds, cattails and moss (half withered), the lily pads, tall grass, weeds and
  bush (withered), and every other picture through the palette's remap.
- **Not used:** W5 1 to 15. Tiles 10 to 13 (marsh mud and murky water) were drawn as spares; the
  recoloured old tiles kept the marsh's look and the water's four moving frames, which one new tile
  could not.

## Wasteland N3 (2026-12-22; `docs/progress/N3-plan.md`): ruins

The houses, the insides, the props, the homestead's overgrowth and the title drawn again as patched
and scavenged things (a working choice, not the user's approval). Five calls; the rest was N1's
unused pieces (W2 and W4) and work by script. Raw output under `art/pixellab/wasteland-n3/` (`R1/`
to `R5/`, each with a `sheet.png` of its candidates but R5, and the style pictures cut for R3 and R4
in `style/`). Every style picture was one from before N2's dust, so that each piece could go the
way N2's went (lifted, dusted, then onto the palette). The words given to PixelLab name no place,
person or project. The balance before: 1,309. After: **1,219** (90 spent, 25 of them on a second title picture that was not wanted, see R5; 140 spent in the pivot so
far; the month refills on 2026-12-28).

The style sentence, as N1's: "tiny weathered survival RPG sprite, top-down three-quarter view, chunky
readable shape, dark outline, warm earthy colours, light from the top left".

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| R1 | `create_tiles_pro`, style mode | "1). half-timbered upper house wall seen from the front, dirty grey-cream plaster panels with cracks and stains between dark brown weathered wooden beams 2). half-timbered upper house wall with dark brown wooden beams and a small window of four dark glass panes in its middle, an old plank nailed across the wall under the window, stained plaster 3). old chapel wall of grey cut stone blocks seen from the front, cracked, one stone missing, dust and stains 4). old chapel wall of grey cut stone with a tall narrow arched window, dark and empty, a crack running from it 5). left half of a tall arched chapel door of old grey-brown planks with rusty iron bands, set in grey stone 6). old barn wall of weathered grey-brown vertical wooden planks, one plank missing, a riveted rusty iron plate nailed over a hole 7). old barn loft door of weathered planks with a small window of four dark panes in its middle, rusty hinges 8). a wide barn door of old weathered brown planks with a diagonal brace and rusty iron bands 9). old wooden shingle roof seen from the front, rows of grey weathered overlapping shingles, a few missing 10). roof of old mismatched boards seen from the front, vertical grey-green faded boards, one board replaced by a strip of rusty iron plate 11). indoor floor of old worn wooden planks, gaps between them, scuffed and dusty, a nail head 12). a threadbare old woven rug, faded dull red and tan stripes, frayed and worn thin, filling the tile 13). a doormat of old brown sacking cloth, frayed edges, filling the tile 14). interior house wall of stained cracked grey-cream plaster above a dark wooden skirting board, seen from the front 15). a stack of salvaged old timber planks and a rusty iron plate lying on dug brown earth 16). the front of a trader's counter knocked together from old planks and a rusty iron plate, seen from the front" | `tile_type` square_topdown, `outline_mode` outline, 16 px; eight style tiles, uploaded: N1's `style/roof_thatch.png`, `wall_upper.png`, `wall_upper_window.png`, `wall_stone.png`, `door.png`, `roof_slate.png`, `wall_window.png` and phase E's `style_tiles/wood_floor.png` (all as they stood before N2's dust); no palette | 10 | tiles `2667a7aa-c909-4204-857c-b2213be8c5be`: 16 tiles, `R1/tile_0.png` to `tile_15.png` |
| R2 | `create_1_direction_object`, 64 candidates at 16 px | "small furnishing or prop of a poor patched-up village long after its great engines stopped, scavenged and mended, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) a rough old wooden table knocked together from mismatched planks, one leg mended with wire, front view 1) a small table made of an old door laid on two crates, front view 2) a narrow cot bed with a patched grey-brown blanket and a small grey pillow, head at the top 3) a wooden bed with a patched quilt of dull brown and faded blue squares and a cream pillow, head at the top 4) a rough wooden wall shelf with glass jars, tins and small rusty iron parts, front view 5) a shelf of old planks with jars, a coil of wire and folded cloth, front view 6) an old wooden barrel with rusty hoops and a small iron plate patch 7) a rough stone hearth fireplace blackened with soot, a small fire, front view 8) a hearth of piled stones with a small fire and a dented iron pot, front view 9) an old wooden chair with one leg bound with wire, front view 10) an old wooden cupboard with two doors, one door patched with a rusty iron plate, front view 11) an old wooden weaving loom with grey-brown thread, front view 12) a small green sprout growing in a rusty tin can 13) a short candle stub burning on a rusty iron stand 14) a trader's counter of old planks and a rusty iron plate, front view, filling the width 15) a small round wooden stool, old and worn 16) a tall old wooden bookcase, half empty, a few books, jars and rusty parts, front view 17) a wooden wall rack with a shovel, a saw and a coil of wire hanging, front view 18) patched grain sacks stacked on an old crate 19) a stack of old grey timber beams and planks, ends showing 20) a dry grey fallen branch lying on the ground 21) a fallen old grey timber beam lying on the ground, cracked 22) an old dry grey tree stump, cracked 23) a cracked old clay pot, dull brown 24) a low tangle of dry dead brown weeds 25) a round dry thorn bush of bare grey-brown twigs 26) a small heap of pale stone rubble 27) a heap of broken pale masonry blocks 28) a great cracked block of old pale stone wall, half buried 29) a chunky dusty grey-tan rock, no moss 30) an old wooden water bucket with a rope handle 31) a rope washing line between two posts with grey rags and sacking hanging, front view, filling the width 32) a short leaning old wooden post 33) an old black iron lamp post with a small oil lantern hung from its hook, tall and thin 34) a tall thin old wooden post with a small iron oil lantern hung on a nail 35) a short rusty iron stove pipe chimney with a cap 36) a hanging old wooden sign board with a glass jar painted on it 37) a hanging old wooden sign board with a pair of scales painted on it 38) small bits of rusted iron half buried in the ground, a bent plate and a bolt, flat, seen from above 39) a few rust flakes and a small broken iron tooth on the ground, flat, seen from above 40) a wooden post with a hanging iron lantern, unlit, old 41) a grey stone with dry pale lichen 42) a small wooden crate patched with a rusty iron plate 43) a dented old iron cask with rivets 44) a bale of old grey-gold straw tied with wire 45) a rough old wooden table, scratched, with a tin cup on it, front view 46) an old bed with a grey wool blanket with one patch and a flat pillow, head at the top 47) a wooden shelf with dusty jars and tins, front view 48) a stone fireplace with burning sticks, soot-stained, front view 49) an old cupboard of mismatched planks with two doors, front view 50) a tall bookcase with a few old books and empty shelves, front view 51) an old wooden chair, worn, front view 52) a long counter of old planks, front view, filling the width 53) a wooden loom frame with threads, old, front view 54) a rack of old tools on a wooden board, front view 55) an old iron street lamp post with a glass lantern on top, rusty, tall and thin 56) a washing line with patched grey and brown cloth hanging, front view, filling the width 57) a small square old wooden sign hanging from a rusty bracket with a jar painted on it 58) a short stone chimney stack black with soot 59) a pile of old planks and beams, salvaged timber 60) a low dead bush of dry brown twigs 61) a heap of pale rubble with a broken beam 62) a broken piece of old pale stone wall 63) a small rusty iron brazier with cold ash | `view` top-down; eight style pictures (phase E's raw `E3/frame_03`, `04`, `06`, `15`, `20`, `26`, `32`, `19`: table, bed, barrel, crate, lamp, cupboard, bookcase, stump); no palette | 10 | object `0e2aba24-b15a-4f76-98ad-4a8e31b37bd6`: `R2/frame_00.png` to `frame_63.png` |
| R3 | `create_1_direction_object`, 64 candidates at 32 px | "a larger prop of a poor patched-up village long after its great engines stopped, mended with old boards and rusty iron plate, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) an old round stone village well, its small wooden roof patched with a rusty iron plate, a bucket on a frayed rope 1) an old stone well with a wooden crank and a patched plank roof on two posts, one plank replaced by rusty iron 2) a round well of pale cracked stones, a small roof of rusty riveted iron plate on two leaning posts, a rope bucket 3) an old village well, cracked stone ring, mended wooden roof with one rusty iron plate, a dented iron bucket 4) a round stone village well with a little sagging wooden roof, boards missing, a patched bucket on a rope 5) an old stone well, weathered grey roof shingles with a rusty plate nailed on, rope and bucket 6) a round old wooden grain silo patched with rusty iron plates, a conical roof of old grey shingles 7) a tall round silo of weathered grey-brown planks with rusty iron bands and a patched pointed roof 8) a farm silo, a round tower of old planks and riveted rusty iron plate, a cone roof with a plate patch 9) a round wooden grain silo, old and grey, mended with boards and a rusty plate, conical shingle roof 10) a tall wooden silo with rusty iron bands, a pointed roof of mismatched old boards 11) a round grain silo of old weathered wood with a rusty iron door and a patched cone roof 12) a heap of rusted iron scrap, plates, pipes and a broken gear wheel 13) a great rusted gear wheel half buried upright in dry earth 14) a dented rusted iron boiler lying on its side, split open 15) a pile of pale stone rubble and broken grey beams (the other 48 candidates were PixelLab's own further tries) | `view` top-down; four style pictures, 32 px crops of N1's `style/big_*.png` (`wasteland-n3/style/s32_well.png`, `s32_silo.png`, `s32_hero.png`, `s32_props.png`); no palette | 10 | object `db6dcdad-9221-4079-9847-123a219fda45`: `R3/frame_00.png` to `frame_63.png` |
| R4 | `create_1_direction_object`, 16 candidates at 48 px | "a larger thing of a poor patched-up village in a dry dead valley long after its great engines stopped, filling the canvas, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) a market stall three cells wide: a wooden counter under a patched awning of faded brown and grey tarpaulin sewn from mismatched cloth, on four posts, glass jars, tins and small rusty iron parts on the counter, front view 1) a trader's stall, a plank counter under a sagging awning of patched dull red and grey canvas, jars, a coil of wire and scrap parts on the counter, front view 2) a wooden vendor stall with an awning of old sacking and one faded red stripe, patched with squares of cloth, tins and jars on the counter, front view 3) a wide wooden market stall with a mended tarpaulin roof on four posts, rusty tools, jars and folded cloth on the counter, front view 4) a rustic trader's stall, plank counter, sacks and jars, an awning stitched from faded mismatched cloth, front view 5) a dead watch engine of old ironwork: a hooded iron lamp housing with one round dark glass, standing high on three long thin splayed iron struts like a tripod, one strut buckled, rusted, no arms, no head, no face, not shaped like a person or an animal, tall and narrow 6) a tall rusted iron tripod of three splayed riveted struts carrying a dark hooded lamp housing with a round unlit glass, a loose hanging wire, long dead, tall and narrow 7) an old iron watch lamp on a tall three-legged frame of riveted struts, the big lamp dark under a small iron hood, leaning a little, rust and dust, tall and narrow, not shaped like a person 8) a tall narrow dead engine: a boxy iron lantern head with a dark round lens and a little peaked hood, on three thin spread legs of rusty iron pipe, one leg bent, standing in dry earth 9) a rusted watch lantern of the old engines: a hooded drum-shaped lamp, dark, on a tall tripod of iron struts with cross braces, tall and narrow, no arms, no face 10) a tall thin rusty iron tripod with a dark hooded lamp on top, half sunk in dry earth, leaning, a broken strut 11) a short timber lamp-line pole with one dark dead iron lantern on a single cross-arm and a broken hanging wire, standing in dry earth 12) a short leaning timber pole with one cross-arm, a single broken dark lantern and a trailing wire 13) a great rusted toothed digging wheel half buried in dry earth 14) a market stall with a scalloped awning of patched grey-brown cloth and a wooden counter with jars and tins, front view 15) a wooden stall with a patched canvas awning and a counter of scavenged goods, jars, wire and parts, front view | `view` top-down; five style pictures, 48 px crops of N1's `style/big_*.png` (`s48_stall.png`, `s48_hero_bram.png`, `s48_well.png`, `s48_props.png`, `s48_silo.png`); no palette | 10 | object `4dd0731d-8a00-4bf1-b6fa-1e683184aeb5`: `R4/frame_00.png` to `frame_15.png` |
| R5 | `create_image_pro`, 640x360, one candidate | "title backdrop of a top-down pixel art survival RPG, a wide view at dusk over a dry dead valley and its last small village: dusty purple and rust-orange evening sky with a thin crescent moon and a few stars, bare brown hills, a small ruined stone keep on a far hill to the right, a pale dirt road running up through the middle of dry cracked tan earth, a handful of small patched half-timbered houses with mended thatch and slate roofs and rusty iron plates nailed on, warm lit windows, thin dead timber poles with dark lanterns along the road, dry scrub and rubble, one great dead rusted digging engine half sunk in the earth on the left with a huge toothed wheel, long dead, and one single small tree in pink blossom by the road as the only living colour; no people, no text, weary but hopeful mood" | `no_background` false; one reference picture, the title as it stood before N2 (`git show 77533a9:ui/title/backdrop.png`), usage "composition and layout: the sky above, the far keep on its hill at the right, the road up the middle, the small houses below; keep the houses small and the same scale"; the same picture as the style image, `style_copy` outline, detail, shading (not its colours); no palette. **Sent twice:** the first job (`f2ae545c-b373-44ed-af46-f515e769de22`) reported after ten minutes that a GPU worker had dropped it and that nothing was charged, and the balance then showed nothing taken, so the same words were sent again; **PixelLab finished the first job afterwards and charged it too** (the balance at the end of the phase, and a second picture in the gallery) | 50 (25 each) | image `14462fe0-aa38-4237-9330-27bdc53f79e2`, gallery `e8a99176-1e7f-52e4-93f3-7c008dcec1c7`: `R5/title.png` (the title); the first job's picture, gallery `f771e979-74f7-5976-a57e-eeec1ee4bfb7`: `R5/title_not_used.png` |

**What became what in the game** (by the scratchpad's `n3_build.py` and `n3_title.py`, kept with the
session's notes in `wasteland-n3-scripts/`; each PixelLab piece lifted and dusted as N2's were, then
snapped to the nearest palette colour that is not a green, within 0.040 in OKLab; one colour was
farther and stands in the palette's new block, `# ruins:`):
- **Roofs** (clay, slate, thatch, shingle, green: the nine pieces of each, in their places): the
  pictures N2 left, with a few slipped or missing pieces darkened by script, and two patches a roof:
  a rusted plate on the top row's right end and a grey board on the eave's left (the big barn's green
  roof a rusty strip), with a small board on the plain top piece of the thatch and the shingles. The
  plate is cut from N1's **W2 tile 14**, the boards from **W2 tile 15**, the strip from **R1 tile 9**;
  each has a dark edge and four nails drawn by script.
- **The stone wall of the houses** (`wall`): N1's **W2 tile 13** (cracked stone). **Its window**
  (`wall_window`): the same tile with the old window's frame and glass put back exactly where they
  were (WindowGlow lights that glass), a board under the sill and one over the lintel (W2 15).
  **The door** (`door`): **W2 tile 12**.
- **The upper floor:** `wall_upper` **R1 tile 0**, `wall_upper_b` the same mirrored,
  `wall_upper_window` **R1 tile 1** with the old frame and glass put back where they were.
- **The chapel:** `chapel_wall` **R1 tile 2** (its missing stone filled by script, since the tile
  repeats), `chapel_window` **R1 tile 3**, the door **R1 tile 4** and its mirror.
- **The barn:** `barn_wall` **R1 tile 5** with its plate taken off by script (the tile repeats) and
  its black gaps softened; `barn_loft` **R1 tile 6** with the old panes put back where they were;
  `barn_door` **R1 tile 7**; `site_timber` **R1 tile 14**.
- **Insides:** `floor` **R1 tile 10**, made paler and flatter by script so the furniture reads on it;
  `rug` **R1 tile 11** (its grey border cut away); `doormat` the middle of **R1 tile 12** laid on the
  floor with a dark edge; `inner_wall` **R1 tile 13**.
- **Furniture, each stood on the new floor in the cell of what it replaced** (R2's candidates):
  table **0**, bed **46**, shelf **16** (the half-empty case: candidate 4, a wall shelf, read as a heap in the rooms), barrel **6**, hearth **7**, chair **9**, cupboard **10**, loom
  **53**, plant **12** (a sprout in a tin, remapped gently so it stays green), candle **13**, counter
  **14**, stool **15**, bookcase **50**, the shed's tool rack **17** and sacks **18**. **What the coop
  and the barn hold** (nests, roost, feeder, racks, churn, bin, bale, pail) keeps its picture: each
  was lifted off the old floor by script and laid on the new one.
- **Out of doors** (R2's candidates): the maps' rock **41** (on the ground tile and as a prop), crate
  **42**, cask **43**, straw bale **44**, timber stack **19**, stump **22**, lamp post **55**, bucket
  **30**, washing line **31**, post **32**, the shop's sign **36** (a jar), and the Decor mushrooms
  **38** (bits of rusted iron).
- **The well:** **R3 candidate 3**. **The silo:** **R3 candidate 6**. Each cut into its four tiles
  with its foot on the row the old one's stood on.
- **The market stall:** **R4 candidate 3**, shortened by script from 42 rows to the stall's 32 (the
  posts between the awning and the counter cut), then cut into its six tiles.
- **The dead watch engine** (`world/tiles/watch_engine.png`, new): **R4 candidate 9**, stood in a
  48x48 picture with its struts' foot on (24, 45).
- **The breakables** (`breakables.png`): pot **R2 23**, branch **R2 20**, stump **R2 22**, weeds N1's
  **W4 21** (a dead bush), bush **R2 25** (thorn), log **R2 21** (an old beam). **The land's rocks**
  (`rocks.png` frames 8 to 10): **R2 26** (pale rubble), **R2 27** (broken masonry), **R2 62** (a great
  block of old wall). The white flash rows were made again from the new shapes.
- **The title** (`ui/title/backdrop.png`): **R5**, lifted and dusted but never snapped (the title
  keeps colours of its own, as the old one did); its one tree in blossom remapped gently; its top two
  rows made one colour (`TitlePicture.SKY_TOP` names it); the keep's window painted dark where the
  screen lights it, which is where the old window was.
- **By script only, no PixelLab:** `relief.png`'s plaster (the timber room's faces and its back wall
  stained grey, a few cracks drawn).
- **Not used:** R1 8 and 15; R2's other candidates (among them a brazier, a stove pipe, scales on a
  sign, an unlit lantern post: spares for N4 and N5); R3's other 62 (scrap heaps, a boiler, a great
  gear, carts, a water tower: spares for N6 and N8); R4's other stalls and engines, its two lamp-line
  poles and its digging wheel; R5's other title picture (`R5/title_not_used.png`: a larger wheel, more dead trees, a keep fallen further); N1's W3.

## Wasteland N4 (2026-12-22; `docs/progress/N4-plan.md`): thirst and scarcity

Six item icons and the new look of the coin, the "chit" (a working choice, not the user's approval).
One call, fitted by script. Raw output
under `art/pixellab/wasteland-n4/` (`I1/` with a `sheet.png` of its 64 candidates, and the eight
style pictures in `style/`: the game's own icons of the bomb, the lantern, the berry jam, stone, the
copper bar, the iron bar, the milk and the can's water, frames 3, 12, 36, 46, 53, 54, 69 and 21 of
`items.png` as N2 left them). The words given to PixelLab name no place, person or project. The
balance before: 1,219. After: **1,209** (10 spent; 150 spent in the pivot so far; the month
refills on 2026-12-28). The object is still marked "review" on PixelLab: nothing was selected or
dismissed there.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| I1 | `create_1_direction_object`, 64 candidates at 16 px | "small item icon or prop of a dusty survival RPG long after its great engines stopped, scavenged and mended, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) item icon, a traveller's round tin water flask with a cork stopper and a brown leather strap, dented 1) item icon, a dented grey tin canteen with a cork and a leather shoulder strap, seen from the front 2) item icon, a round leather-covered water flask with a brass cap and a strap 3) item icon, a small flat tin flask with a cork stopper, scratched, upright 4) item icon, an old water canteen of dull grey metal wrapped in brown cloth, cork on top 5) item icon, a gourd-shaped tin water bottle with a cork and a cord 6) item icon, a round pewter flask with a cork, a leather strap looped at its neck 7) item icon, a water flask of patched leather with a wooden stopper 8) item icon, a tin cup full of clear blue drinking water, a white shine on the water 9) item icon, a small dented tin mug of clean bright blue water seen from above at an angle 10) item icon, a clear bright blue water droplet with a white shine, clean water 11) item icon, a small glass jar of clear blue water with a cork 12) item icon, a tin cup of clean pale blue water, steam-free, simple 13) item icon, a wooden cup of clear blue water with a highlight 14) item icon, two bright clean blue water drops with white shine 15) item icon, a tin cup full of murky green-brown pond water with bits floating 16) item icon, a small dented tin mug of dirty olive-brown ditch water 17) item icon, a murky olive-green water droplet with a brown tinge, dirty water 18) item icon, a small glass jar of cloudy green-brown swamp water with a cork 19) item icon, a tin cup of muddy brown water with a green scum 20) item icon, a wooden cup of dark murky green water 21) item icon, two dull green-brown dirty water drops 22) item icon, a small pile of rusty iron scrap: a bent plate, a bolt and a broken gear tooth 23) item icon, a handful of rusted iron bits, a bent plate and two bolts 24) item icon, a bent rusty iron plate with rivets and a small cog beside it 25) item icon, a little heap of rust-brown metal scraps and a broken gear 26) item icon, a torn square of rusty riveted iron plate 27) item icon, a broken rusty gear wheel, half of it, with a bolt 28) item icon, rusty nails, a bolt and a bent strip of iron in a small pile 29) item icon, a chunk of rusted iron machine part with a pipe stub 30) item icon, a neat coil of old copper wire, orange-brown, tied with a twist 31) item icon, a small spool of dull copper wire, wound on a wooden reel 32) item icon, a looped coil of thin dark iron wire with copper glints 33) item icon, a round coil of orange copper wire with one loose end 34) item icon, a bundle of old wire coiled in a ring, copper and grey 35) item icon, a wooden reel wound with copper wire, seen from the side 36) item icon, a tangle of copper wire rolled into a ring 37) item icon, a small clear glass lamp chimney, a glass tube bulging in the middle, pale blue-white glass with a shine 38) item icon, a round glass lantern globe, clear pale glass with a white highlight, a small crack 39) item icon, a pane of pale blue-white glass with a chipped corner and a shine 40) item icon, a clear glass lamp cover, bell shaped, pale and shiny 41) item icon, two shards of pale blue-white glass with white glints 42) item icon, a small clear glass bulb from an old lamp with a brass collar 43) item icon, a glass lantern chimney, tall clear glass with a highlight 44) an old wooden travelling trunk with rusty iron bands and a patched lid, closed, front view 45) an old wooden trunk with iron bands, its lid open and empty inside, front view 46) a wooden crate mended with a rusty iron plate, lid nailed shut, a faded mark on the side 47) a wooden crate with its lid off, empty, straw inside 48) a small heap of rusty iron scrap, plates, pipes and a broken gear wheel 49) a small heap of rusted scrap metal with a bent pipe sticking up 50) a low picked-over heap of a few rust flakes and a bent plate 51) the rusted shell of a small dead machine, a riveted iron drum split open, half sunk in dry earth 52) a rusted iron engine block with a broken flywheel, dead and half buried 53) the empty rusted hull of a small digging engine, riveted plates, one side torn open 54) a short-handled digging shovel with a worn iron blade, item icon 55) a rusty iron spade with a wooden handle, diagonal, item icon 56) item icon, a small brass token stamped with a cog, a round worker's tally token 57) item icon, a round stamped brass chit with a square hole in the middle 58) item icon, a square brass token with clipped corners stamped with a small gear 59) item icon, a dull brass disc token with a stamped number and a notch 60) item icon, a strip of dried meat on a stick 61) item icon, a tin of preserved beans with a faded label, dented 62) item icon, a roll of grey bandage cloth 63) item icon, a small oil can with a thin spout, rusty | view top-down; eight style pictures (above); no palette | 10 | object `d7ac41b7-0394-4383-a88a-2100853ff566`; `wasteland-n4/I1/frame_00.png` to `frame_63.png` |

**What became what in the game** (by `n4_build.py`, kept with the session's notes in
`wasteland-n4-scripts/`; it reads every picture as N3 left it, from commit 5c48da1, so it can be run
again; each PixelLab piece lifted and dusted as N2's were, then snapped to the nearest palette colour
within 0.040 in OKLab; six blues and pale glass colours were farther and stand in the palette's new
block, `# scavenge:`):
- **`items.png` frames 86 to 91, after the Ember five:** the Flask **I1 6** (a round pewter flask
  with a cork), Sweet Water **I1 8** (a tin cup of clear blue water; remapped gently, so it stays
  blue), Ditch Water **I1 16** (a mug of olive-brown water), Scrap **I1 26** (a torn riveted
  plate), Engine Wire **I1 33** (a coil of copper wire), Lamp Glass **I1 40** (a bell-shaped glass
  cover). The white flash row was made again for those frames.
- **`items.png` frame 6, the coin, in its place:** the chit **I1 58** (a square brass token with
  clipped corners, stamped with a small gear). Every list that shows coins shows it.
- **`gameplay/art/searchables.png`** (new: five frames of 16x16 and their flash row, each filling
  its one cell and standing on its frame's last row, `Searchable.DRAW_AT`): the old trunk **I1 44**
  and the same open and empty **I1 45**, the scrap heap **I1 49** and the same picked over
  **I1 50**, the engine husk **I1 51** (stray specks beside a candidate taken out by script).
  A first fitting used N3's paid-for spares at 32 px (R3 34, 12 and 14): in the capture shots
  they stood as big as the well beside the hero, so they are not in the game.
- **By code only:** the thirst bar and its drop (`ui/thirst_bar.gd`), a searchable's glint while it
  is worth searching and its duller tint once searched (`Searchable`).
- **Not used:** I1's other 52 (seven more flasks, cups and drops of both waters, more scrap, wire
  and glass, two crates at 16 px, a small heap and two husks at 16 px, two shovels for N6, three more tokens, dried meat, a tin of beans, a bandage roll and an oil can:
  spares for N5, N6 and N9).

## Wasteland N5 (2026-12-22; `docs/progress/N5-plan.md`): people and monsters

The eight people re-dressed and the seven monsters redrawn (working choices, not the user's
approval). Six calls of 64 candidates, six characters made from a picked candidate each, and
their clips; fitted by script. Raw output under `art/pixellab/wasteland-n5/`: `M1/`, `V1/`, `M2/`,
`M3/`, `V2/`, `M4/` (each its 64 candidates and a `sheet.png`), `style/` (the style pictures each
call was given), `walk-refs/` (the 32x32 pictures the six characters were made from) and `walk/`
(each character's four rotations and its clips, as PixelLab's own ZIP lays them). The words given
to PixelLab name no place, person or project. The balance before: 1,209. After: **1,119** (90
spent; 240 spent in the pivot so far; the month refills on 2026-12-28). The six objects are still
marked "review" on PixelLab: nothing was selected or dismissed there.

**One call was wasted: V1** drew the eight people at 16 px, where the game's villagers are 22 rows
tall (they were made at 24 px in phase A). Its 64 candidates are kept and not used; V2 drew them
again at 24 px. **M2's Ram Engine** (at 24 px, eight candidates among its 64) read badly from the
side, and M4 drew it again at 32 px. Three `animate_character` calls were refused for want of job
slots ("need 3 job slots but only 2 available") and cost nothing: sent again one at a time. No
job said it failed.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| M1 | `create_1_direction_object`, 64 candidates at 16 px | "small creature or thing of a dry dead valley long after its great engines stopped, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 5) a small squat tamping engine: a dented rusty iron pot body riveted from plates, sitting on one short thick coiled spring with a round iron foot plate, one small round dark lamp glass under a little hood on its front, no arms, no legs, no face, front view, sitting still 6 to 8) a little pounding engine of old iron: a round riveted drum like a fat kettle with a single small glowing amber lamp eye, on one stubby sprung piston foot with a flat foot plate, rust and dust, no arms, no face, front view 9 to 10) a small squat tamping engine squashed down flat and wide, its spring pressed flat under it: a dented rusty iron pot body, one small round dark lamp glass under a little hood, a round foot plate, no arms, no face, front view 11) a small squat tamping engine stretched tall in the middle of a hop, its coiled spring pulled long under it: a dented rusty iron pot body, one small round dark lamp glass under a little hood, a round foot plate, no arms, no face, front view 12 to 16) a big dusty moth flying, seen from the front, wings spread wide to both sides, a furry soot-grey body, grey-brown wings each with one pale ring eye spot, two feathery antennae, two tiny pale eyes 17 to 19) a big soot-grey moth flying with both wings raised high above its body in a V, furry body, pale eye spots on the wings, feathery antennae, front view 20 to 22) a big soot-grey moth resting with its wings folded down close around its furry body like a cloak, feathery antennae, pale eye spots, front view, small 23 to 25) a large ash-brown moth, wings spread wide, dusty wings with pale bands and a dark eye spot each, furry body, feathery antennae, front view 26 to 31) a stray light: a small floating ball of cold pale blue-white light with a bright white core and a short wavering tail of light trailing below it, a faint thin broken wire filament inside, no eyes, no face, glowing 32 to 34) a loose lamp light adrift: a pale cyan-white glow shaped like a teardrop of light with a curl of light at its top, white hot core, no eyes, no face, glowing softly 35 to 37) a stray light flaring: a bright white-hot ball of light with short rays, larger and brighter, pale blue rim, no eyes, no face 38 to 41) an old iron street lamp post, tall and thin, its glass lantern on top dark, cracked and empty, unlit, rusty, a short broken wire hanging from it 42 to 45) a dead street lamp: a tall thin rusty iron post leaning a little, the lantern on top broken open and dark, no light, dusty grey 46 to 49) a small hopping road engine: an upturned rusty iron bell on a single spring leg with a wide round foot, a round dark glass port in its side, rivets, no arms, no face, front view 50 to 51) a small round rusty iron engine like a dented cooking pot with a hooded lamp glass, squatting low on a wide spring foot, front view, no arms, no face 52 to 54) a big dusty grey moth with its wings held straight down below its body at the bottom of a wingbeat, furry body, feathery antennae, pale eye spots, front view 55 to 57) a dark soot-brown moth, wings spread wide, pale tan eye spot on each wing, pale furry body, feathery antennae, front view 58 to 63) a wandering pale light like a small lantern flame without a lantern, blue-white, a thin thread of light rising from its top, no eyes, no face, glowing | view top-down; style pictures: eight of the game's own pictures at 16 px (`style/`); no palette | 10 | object `73b56cb6-3f16-4658-9cf9-e9dc8d21ba05`, 64 candidates in `M1/` |
| V1 | `create_1_direction_object`, 64 candidates at 16 px | "tiny villager of a poor patched-up village long after its great engines stopped, standing facing the viewer, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 7) a kindly old village elder, bald head, long white beard, a long patched coat of dark moss green over grey, a rope belt, a faded scarf, wooden walking staff, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 8 to 15) a cheerful woman trader, auburn hair in a bun, a dark grey-blue work shirt with rolled sleeves, a patched rust-brown leather apron with a big pocket, two small dark eyes, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 16 to 23) a young woman weaver with long dark hair in a braid, a faded plum dress mended with odd squares of cloth, a grey woven shawl, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 24 to 31) a small cheerful village child, messy blond hair, freckles, a patched rust-red jumper too big for him, short brown trousers, a little scarf, very small, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 32 to 39) a village watchman, a dented iron helmet, brown beard, a faded blue tabard over a padded brown coat, one shoulder plate of old rusty iron, holding a spear upright, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 40 to 47) a sturdy farmer in a wide frayed straw hat, a dull green work shirt, patched brown overalls with one odd patch, a neckcloth, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 48 to 55) a sturdy shepherd woman, straw hat, a grey wool wrap over a patched brown dress, a shepherd's crook in one hand, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 56 to 63) a thin old man of the marsh with grey stubble, wide reed hat, a long patched olive oilcloth coat, a grey scarf, muddy boots, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, muted green and brown colours, light from the top left | view top-down; style pictures: eight of the game's own pictures at 16 px (`style/`); **the wrong size, not used**; no palette | 10 | object `a26bb87e-8512-4a2e-82be-2c91c9fe4b50`, 64 candidates in `V1/` |
| M2 | `create_1_direction_object`, 64 candidates at 24 px | "a danger of a dry dead valley long after its great engines stopped, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 7) a hooded scavenger who breaks up dead engines, standing facing the viewer straight on: a dusty brown hooded cloak, a grey cloth wrapped over nose and mouth, dark patched clothes, a coil of wire at the belt, a short wooden bow held in one hand, a quiver on the back, small and narrow as a villager, two small dark eyes 8 to 11) a small wary scrap breaker in a rust-red hood and a patched grey coat, a scarf over the lower face, a short bow in hand and arrows on the back, standing facing the viewer straight on, narrow as a villager, two small dark eyes 12 to 15) a hooded scavenger with a cloth-wrapped face drawing a short wooden bow, the arrow pointing down toward the viewer, dusty brown hooded cloak, dark patched clothes, facing the viewer straight on, narrow as a villager 16 to 23) a low heavy quarry engine seen straight from the front, symmetrical: rusty riveted iron, its whole front one thick flat scarred ram plate, a hooded lamp drum with one small round amber lamp glass above the plate, four short thick iron legs, squat and wide, no arms, no face 24 to 27) a squat battering engine of old riveted iron seen from the front: a wide heavy wedge-shaped ram plate across its front with dents and scrapes, a round boiler body behind, one small amber lamp glass under a hood on top, four stubby iron legs, no arms, no face 28 to 35) a low heavy quarry engine seen straight from behind, symmetrical: the round riveted iron boiler back of it, a short stove pipe on top, rust streaks, four short thick iron legs, squat and wide, no arms, no face 36 to 47) a low heavy quarry engine seen from the side, facing left: a long riveted rusty iron boiler body on four short thick iron legs, a thick flat ram plate at its front on the left, a hooded lamp drum with a small amber lamp glass above the plate, a short stove pipe at the back, long and low, no arms, no face 48 to 51) a squat battering engine of old riveted iron seen from the side, facing left: a round boiler body low on four stubby iron legs, a heavy wedge ram plate at the front on the left, a small hooded amber lamp glass above it, a short pipe at the back, no arms, no face 52 to 55) a low heavy quarry engine seen from the front winding up to charge: sunk back low on its four short legs, its thick flat ram plate lowered toward the ground, its small amber lamp glass burning bright, rusty riveted iron, symmetrical, no arms, no face 56 to 59) a low heavy quarry engine seen from the front, stalled and slumped down on its belly, its legs splayed out, its ram plate dented and tilted, its lamp glass dark, rusty riveted iron, no arms, no face 60 to 63) a low heavy quarry engine seen from the side, facing left, rushing forward at full tilt: its long riveted boiler body stretched low, the thick ram plate thrust forward on the left, its four short iron legs flung out front and back, amber lamp glass bright, no arms, no face | view top-down; style pictures: eight pictures at 24 px (`style/`); no palette | 10 | object `168a411c-76ad-4a07-898c-bdde04814a23`, 64 candidates in `M2/` |
| M3 | `create_1_direction_object`, 64 candidates at 40 px | "a great old engine or a dark thing of a dry dead valley long after its great engines stopped, filling the canvas, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 11) a great walking watch engine seen from the front, symmetrical: a big hooded riveted iron lamp drum with one large round dark lamp glass in the middle of its front, standing on four thick braced iron legs spread wide, cross braces between the legs, rivets, rust and dust, massive and squat, no arms, no head, no face, not shaped like a person, not a robot, filling the canvas 12 to 19) a great old watch engine on three thick braced iron legs, seen from the front: a wide riveted iron lamp drum under a peaked iron hood at the very top, one large round dark lamp glass in the middle of the drum, struts and cross braces, heavy foot plates, rust and dust, tall and massive, no arms, no head, no face, not a person, not a robot, filling the canvas 20 to 23) a great walking watch engine seen from the front, symmetrical: a big hooded riveted iron lamp drum with one large round lamp glass burning gold in the middle of its front, standing on four thick braced iron legs spread wide, cross braces, rivets, rust, massive and squat, no arms, no head, no face, not a person, not a robot, filling the canvas 24 to 27) a great walking watch engine in mid stride seen from the front: a big hooded riveted iron lamp drum with one large round dark lamp glass, one thick braced iron leg lifted and set forward, the others planted wide, the drum tilted a little, rust and dust, massive, no arms, no head, no face, not a person, not a robot, filling the canvas 28 to 31) a great watch engine stalled and sagging seen from the front: its big hooded riveted iron lamp drum sunk down low between its thick braced iron legs, the legs bent and splayed wide, its large round lamp glass dark, a strut hanging loose, rust and dust, no arms, no head, no face, not a person, not a robot, filling the canvas 32 to 39) a huge old iron watch engine, front view, symmetrical: a round riveted drum like a great kettle with a wide hooded lamp glass, carried high on four heavy jointed iron legs with cross struts and big flat feet, dark iron with rust streaks and a few brass rivets, no arms, no head, no face, not a person, not a robot, filling the canvas 40 to 51) a hanging pall of black engine smoke and soot, wide and low like a dark cloud, its ragged hem thinning to wisps below, two small pale cold lights in it like dim lamp glasses, a few thin broken wires hanging in it, no hood, no arms, no hands, no face, no skull, floating 52 to 57) a drifting mass of dark grey-violet smoke and soot from a dead engine, billowing and wide, torn streamers of smoke trailing from its underside, two small pale blue-white lamp lights deep inside it, no hood, no arms, no hands, no face, no skull, floating 58 to 63) a pall of black engine smoke drawn in tight into a small dense knot, bound round by a ring of pale light, its two small lamp lights shut to thin slits, the wisps of its hem pulled in close, no hood, no arms, no hands, no face, no skull, floating | view top-down; style pictures: six pictures at 40 px (`style/`): the dead watch engine among them, so the Vigil shares its drum and struts; no palette | 15 | object `10ceeac9-6e6b-4886-b6f0-92619c6367f8`, 64 candidates in `M3/` |
| V2 | `create_1_direction_object`, 64 candidates at 24 px | "a villager of a poor patched-up village long after its great engines stopped, standing facing the viewer, the same size and style as the style pictures, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 7) a kindly old village elder, bald head, long white beard, a long patched coat of dark moss green over grey, a rope belt, a faded scarf, wooden walking staff in one hand, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 8 to 15) a cheerful woman trader, auburn hair in a bun, a dark grey-blue work shirt with rolled sleeves, a patched rust-brown leather apron with a big pocket, two small dark eyes, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 16 to 23) a young woman weaver with long dark hair in a braid, a faded plum dress mended with odd squares of cloth, a grey woven shawl over her shoulders, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 24 to 31) a small cheerful village child, messy blond hair, freckles, a patched rust-red jumper too big for him, short brown trousers, a little scarf, small, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 32 to 39) a village watchman, a dented iron helmet, brown beard, a faded blue tabard over a padded brown coat, one shoulder plate of old rusty iron, holding a tall wooden spear upright in one hand, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 40 to 47) a sturdy farmer in a wide frayed straw hat, a dull green work shirt, patched brown overalls with one odd patch, a neckcloth, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 48 to 55) a sturdy shepherd woman, straw hat, a grey wool wrap over a patched brown dress, holding a tall wooden shepherd's crook upright in one hand, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 56 to 63) a thin old man of the marsh with grey stubble, wide reed hat, a long patched olive oilcloth coat, a grey scarf, muddy boots, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, muted green and brown colours, light from the top left | view top-down; style pictures: eight pictures at 24 px (`style/`): the villagers as phase A's call drew them; no palette | 10 | object `22491e26-3ee9-431a-b9a4-be5ce80d34e0`, 64 candidates in `V2/` |
| M4 | `create_1_direction_object`, 64 candidates at 32 px | "a low heavy quarry engine of rusty riveted iron with a thick ram plate at its front, in a dry dead valley long after its great engines stopped, the same engine as in the style pictures, filling the canvas, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 15) a low heavy quarry engine seen from the side, facing left: a thick flat scarred iron ram plate standing upright at its front on the left, a hooded lamp drum with one small amber lamp glass above the plate, a long round riveted rusty iron boiler body behind it, a short stove pipe at the back on the right, standing on four short thick iron legs, long and low, no wheels, no arms, no face 16 to 23) a squat battering engine of old riveted iron seen from the side, facing left: a round boiler body low on four stubby iron legs, a heavy upright ram plate across its front on the left with dents and scrapes, a small hooded amber lamp glass on top just behind the plate, a short pipe at the back, no wheels, no arms, no face 24 to 31) a low heavy quarry engine seen from the side, facing left, walking: a thick flat ram plate upright at its front on the left, a hooded amber lamp glass above the plate, a long riveted rusty iron boiler body, a short stove pipe at the back, one front leg and one back leg of its four short thick iron legs lifted in mid step, no wheels, no arms, no face 32 to 39) a low heavy quarry engine seen from the side, facing left, winding up to charge: sunk back low on its back legs, its thick flat ram plate at the front on the left lowered to the ground, its small amber lamp glass burning bright, long riveted rusty iron boiler body, short stove pipe at the back, four short thick iron legs bent, no wheels, no arms, no face 40 to 47) a low heavy quarry engine seen from the side, facing left, rushing forward at full tilt: its thick flat ram plate thrust forward on the left, its small amber lamp glass burning bright above the plate, its long riveted rusty iron boiler body stretched low, its four short thick iron legs flung out front and back in a gallop, stove pipe at the back, no wheels, no arms, no face 48 to 51) a low heavy quarry engine seen straight from the front, rushing at the viewer, symmetrical: its whole front one thick flat scarred ram plate held low and large, a hooded lamp drum with one small round amber lamp glass burning bright above the plate, its short thick iron legs spread wide, rusty riveted iron, no arms, no face 52 to 55) a low heavy quarry engine seen straight from the front, standing, symmetrical: its whole front one thick flat scarred ram plate, a hooded lamp drum with one small round amber lamp glass above the plate, four short thick iron legs, rusty riveted iron, squat and wide, no arms, no face 56 to 59) a low heavy quarry engine seen straight from behind, symmetrical: the round riveted iron boiler back of it, a short stove pipe on top, rust streaks, four short thick iron legs, squat and wide, no arms, no face 60 to 63) a low heavy quarry engine seen from the front, stalled and slumped down on its belly, its legs splayed out, its ram plate dented and tilted, its lamp glass dark, rusty riveted iron, no arms, no face | view top-down; style pictures: six pictures at 32 px (`style/`): M2's best Ram Engines enlarged, and the game's own; no palette | 10 | object `adfda773-e805-46c7-a44c-38d5cfaf59af`, 64 candidates in `M4/` |
| C1 | `create_character`, v3 from a reference picture | "a small cheerful village child, messy blond hair, freckles, a patched rust-red jumper too big for him, short brown trousers, a little scarf, small. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: V2 27 on a 32x32 canvas (`walk-refs/`) | 1 | character `aeb34e47-e7c5-4949-8941-10325bd7a52d` (Pip): south, east, north, west in `walk/` |
| C2 | `create_character`, v3 from a reference picture | "a village watchman, a dented iron helmet, brown beard, a faded blue tabard over a padded brown coat, one shoulder plate of old rusty iron, holding a tall wooden spear upright in one hand, the spear always held and seen from every side. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: V2 34 on a 32x32 canvas (`walk-refs/`) | 1 | character `ae8d5a97-6f3b-4d2e-afdd-b5861ed78e0b` (Guard Rolf): south, east, north, west in `walk/` |
| C3 | `create_character`, v3 from a reference picture | "a sturdy farmer in a wide frayed straw hat, a dull green work shirt, patched brown overalls with one odd patch, a neckcloth. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: V2 46 on a 32x32 canvas (`walk-refs/`) | 1 | character `8184be74-a19b-4970-bd16-62b19d6308a3` (Farmer Oda): south, east, north, west in `walk/` |
| C4 | `create_character`, v3 from a reference picture | "a sturdy shepherd woman, straw hat, a grey wool wrap over a patched brown dress, holding a tall wooden shepherd's crook upright in one hand, the crook always held and seen from every side. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: V2 48 on a 32x32 canvas (`walk-refs/`) | 1 | character `8d609a21-3bbd-4248-a283-b5e03db3f175` (Shepherd Edda): south, east, north, west in `walk/` |
| C5 | `create_character`, v3 from a reference picture | "a thin old man of the marsh with grey stubble, wide reed hat, a long patched olive oilcloth coat, a grey scarf, muddy boots; from behind only the back of his reed hat and his coat are seen, never his face. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, muted green and brown colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: V2 60 on a 32x32 canvas (`walk-refs/`) | 1 | character `b92ce39b-7da8-4fd1-9527-492b8887863f` (Old Henrik): south, east, north, west in `walk/` |
| C6 | `create_character`, v3 from a reference picture | "one of the people who break up dead engines for parts and guard their pickings with a short bow: a hooded figure in layered dusty cloth, the face wrapped in cloth, a short wooden bow held in one hand, a quiver on the back, no armour, no spikes. tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" | 32x32, 4 directions, view low top-down; the reference: M2 1 on a 32x32 canvas (`walk-refs/`) | 1 | character `e542c92c-fe22-4ecb-98fa-1b2451892afe` (the Breaker): south, east, north, west in `walk/` |
| A1 | `animate_character`, v3 custom | "walking forward with big clear steps, legs lifting and stepping wide apart, arms swinging, a looping walk cycle" | C1 (Pip), directions south, north, west, 6 frames, clip "walk" | 3 | frames of 36x36 in `walk/` |
| A2 | `animate_character`, v3 custom | "walking at a steady pace, legs stepping, one hand always gripping the tall spear upright beside him as he walks, the helmet kept on, a looping walk cycle" | C2 (Guard Rolf), directions south, north, west, 6 frames, clip "walk" | 3 | frames of 36x36 in `walk/` |
| A3 | `animate_character`, v3 custom | "standing still, raising the short bow and drawing the string far back with an arrow nocked, aiming straight ahead, holding the full draw" | C6 (the Breaker), directions south, west, 4 frames, clip "draw" | 2 | frames of 36x36 in `walk/` |
| A4 | `animate_character`, v3 custom | "walking at a steady pace with clear steps, legs lifting and stepping, arms swinging gently at the sides, the body the same size in every frame, a looping walk cycle" | C3 (Farmer Oda), directions south, north, west, 6 frames, clip "walk" | 3 | frames of 36x36 in `walk/` |
| A5 | `animate_character`, v3 custom | "walking at a steady pace, legs stepping, one hand always gripping the tall crook upright beside her as she walks, the body the same size in every frame, a looping walk cycle" | C4 (Shepherd Edda), directions south, north, west, 6 frames, clip "walk" | 3 | frames of 36x36 in `walk/` |
| A6 | `animate_character`, v3 custom | "walking forward with big clear steps, legs lifting and stepping wide apart, arms swinging, a looping walk cycle" | C5 (Old Henrik), directions south, north, west, 6 frames, clip "walk" | 3 | frames of 36x36 in `walk/` |
| A7 | `animate_character`, v3 custom | "walking away at a steady pace, legs stepping, arms swinging gently at the sides, the head and the messy hair keeping the same round shape in every frame, the body the same size in every frame, a looping walk cycle" | C1 (Pip), directions north, 6 frames, clip "walk2" | 1 | frames of 36x36 in `walk/` |
| A8 | `animate_character`, v3 custom | "walking at a steady pace, legs stepping, holding a tall wooden spear upright in front of him in one hand the whole time, the whole spear seen in every frame, the helmet kept on, a looping walk cycle" | C2 (Guard Rolf), directions west, 6 frames, clip "walk2" | 1 | frames of 36x36 in `walk/` |

**What became what in the game** (by `n5_build.py`, with `n5_people.py` and `n5_lib.py`, kept with
the session's notes in `wasteland-n5-scripts/`; they read every picture as N4 left it, from commit
e07a05d, so they can be run again; each PixelLab piece lifted and dusted as N2's were, then snapped
to the nearest palette colour within 0.040 in OKLab; nine colours were farther and stand in the
palette's new block, `# creatures:`; the Straylight went through the gentle remap, so it stays
blue; **hand edits, all by script, in bold**):
- **`slime.png`, the Tamper** (a dented iron pot on one sprung foot, one dark lamp glass): rest
  **M1 1**; hop **M1 11** (its spring pulled long); **wide: M1 1 with two rows of its spring taken
  out and two columns of its pot doubled.**
- **`bat.png`, the Lampmoth:** rest **M1 21** (wings folded); down **M1 13** (wings spread);
  **up: M1 13 with each wing sheared upward from the body (0.42 of a row a column).**
- **`wisp.png`, the Straylight:** a **M1 61**, b **M1 62** (a thin blue-white flame), flare
  **M1 36** (a burst of light). `Enemy.WISP_COLOR` (`eefbfa`) is still a colour of its core.
- **`goblin.png`, the Breaker** (a hooded figure in dusty cloth, the face wrapped, a short bow):
  front **C6's south** (made from M2 1), **narrowed from 18 columns to 16**; front, bow drawn
  **M2 15**; back **C6's north, narrowed by 3**; side **C6's west, narrowed by 2**; side, bow drawn
  **frame 2 of the draw clip's west (A-row "draw"), the 16 columns from x = 9: the bow's tips are
  cut by the 16 px frame.**
- **`cragboar.png`, the Ram Engine, all M4** (a low riveted engine with a ram plate and a lamp; it
  came out on wheels, though the words said "no wheels"): front **54**; **front_step 54 bobbed a
  row; front_windup 54 with its lamp brightened, sunk a row;** front_rush **48, its lamp
  brightened**; back **56**; **back_step 56 bobbed; back_windup 56 sunk;** back_rush **57,
  bobbed**; side **0**; side_step **28**; side_windup **17** (its lamp bright); side_rush **36**;
  dazed **60** (slumped to one side). Its side is 22 to 26 px long where the boar's was 30.
- **`warden.png`, the Iron Vigil** (the dead watch engine's hooded lamp drum on braced struts):
  stand **M3 0**; step **M3 25** (a strut lifted); gaze **M3 20** (the lamp lit amber);
  stunned **M3 30, narrowed from 35 columns to 32**. The lit glass is at (0, -17) from its feet:
  `Boss.EYE_AT`.
- **`shade.png`, the Crypt Pall** (a hanging clot of soot with two pale lights): drift_a **M3 40**
  and drift_b **M3 43, each narrowed from 36 columns to 32**; bound **M3 60** (drawn in tight, a
  pale ring round it). Its lowest row is 38, as the Shade's was.
- **`villager.png`, the eight people, all V2:** Bram **0**, Tilda **11**, Wenna **22**, Pip **27**,
  Rolf **34**, Oda **46**, Edda **48 (narrowed from 18 columns to 16)**, Henrik **60**. **For each:
  breathing is the top 11 rows a row higher; the blink is the eyes' pixels (columns 11 and 14 of
  the 24 px picture, row 7 or 8) painted the skin beside them. Pip is three rows shorter than
  PixelLab drew him: two rows of his hair and one of his jumper taken out, in every picture of him.**
- **`villager_walk.png`, the five who walk:** each walker's `walk` clip south, north and west, six
  frames each (Pip's north and Rolf's west from `walk2`), **each frame moved so its lowest row is
  row 31**; the up-stand is the character's north and the side-stand its west (**Rolf's: frame 3 of
  his `walk2` west, where he holds his spear**); **Rolf's first west frame was given the spear's two
  columns from his second.**
- **`greybox_tiles.png`, atlas cell (7, 9), the dead lamp post: no PixelLab,** the lit post's own
  tile (cell (5, 13)) changed by script: the glass dark with one pane out, the cap's finial knocked
  to one side, the crossbar's left arm hanging.
- **Not used:** V1 (all 64, the wrong size); M1's dead lamp posts (the tile was made from the
  game's own lamp instead) and its other Tampers, moths and lights; M2's other Breakers and all
  its Ram Engines; M3's other Vigils and Palls; V2's other 56 people; M4's other 51; the east
  rotations of the six characters (the game mirrors west); the first `walk` clips of Pip's north
  (ear-like tufts of hair) and Rolf's west (no spear).

## Wasteland N6 (2026-12-22; `docs/progress/N6-plan.md`): zones, part one

The shovel's icon, the clay, two tiles of dug earth and the shovel upright for his hands (working
choices, not the user's approval). One call, fitted by script. Raw output under
`art/pixellab/wasteland-n6/Z1/` (the 64 candidates as `frame_00.png` to `frame_63.png`, and a
`sheet.png` of them all). The eight style pictures were N4's (`art/pixellab/wasteland-n4/style/`).
The words given to PixelLab name no place, person or project. The balance before: 1,119. After:
**1,109** (10 spent; 250 spent in the pivot so far; the month refills on 2026-12-28). The object
(`8bbac1c1-db95-4ada-8b67-447a360743d3`) is still marked "review" on PixelLab: nothing was selected
or dismissed there. N4's paid-for spares (two shovels at I1 54 and 55) were looked at first: the
shovel's icon here is the new call's, which suits the upright one beside it.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| Z1 | `create_1_direction_object`, 64 candidates at 16 px | "small item icon or prop of a dusty survival RPG long after its great engines stopped, scavenged and mended, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) item icon, a lump of wet grey-brown potter's clay, rounded, with a thumb dent 1) item icon, a rounded lump of red-brown clay dug from the ground 2) item icon, two lumps of pale grey clay, one on the other 3) item icon, a block of ochre clay cut with a spade, slightly shiny 4) item icon, a ball of dull orange-brown clay with a fingerprint 5) item icon, a clod of sticky grey clay with a flat cut side 6) item icon, a heap of three small clay lumps, warm brown 7) item icon, a thick slab of raw clay, tan and grey 8) ground tile seen from straight above, a full square of freshly dug dark brown earth, turned clods, no grass, flat, fills the whole square 9) ground tile seen from straight above, a full square of dug-over dry earth with spade marks, darker than dust, flat, fills the whole square 10) ground tile seen from straight above, a full square of loose turned soil with small stones, flat, fills the whole square 11) ground tile seen from straight above, a full square of dark crumbly dug earth with a few pale pebbles, flat, fills the whole square 12) ground tile seen from straight above, a full square of rough brown dug dirt with short spade cuts, flat, fills the whole square 13) ground tile seen from straight above, a full square of churned up earth, warm dark brown, lumpy, flat, fills the whole square 14) ground tile seen from straight above, a full square of dug ground, dry clods of grey-brown earth, flat, fills the whole square 15) ground tile seen from straight above, a full square of bare turned earth with a root end and a pebble, flat, fills the whole square 16) ground tile seen from straight above, a full square of shallow scraped earth, darker brown than dry dust, even texture, fills the whole square 17) ground tile seen from straight above, a full square of dug soil in soft clumps, even dark umber, fills the whole square 18) ground tile seen from straight above, a full square of spaded earth, two tones of brown, speckled, fills the whole square 19) ground tile seen from straight above, a full square of dark loam turned over, tiny highlights on the clods, fills the whole square 20) a flat patch of freshly dug dark earth on the ground, round-cornered, seen from above, low, no hole 21) a flat patch of turned brown soil with clods at its edge, seen from above, low, no hole 22) a flat square patch of dug dry dirt with a darker rim, seen from above 23) a flat patch of scraped bare earth with spade marks, seen from above 24) a digging shovel standing perfectly upright, blade down at the bottom and wooden handle straight up, worn iron blade, vertical 25) a spade held upright, vertical wooden shaft with a D handle on top and a grey iron blade at the bottom 26) a short digging shovel, perfectly vertical, pointed iron blade at the bottom, wooden handle up 27) a rusty spade, vertical, square blade at the bottom, straight wooden handle up 28) a digging shovel standing upright, handle at the top, round-pointed grey blade at the bottom, vertical 29) a shovel upside down, vertical, grey iron blade at the top and wooden handle down 30) a spade upside down, vertical, square iron blade at the top, handle pointing down 31) a digging shovel lying exactly horizontal, blade to the right, wooden handle to the left 32) a low pile of pale broken stone rubble and brick bits, grey and tan, on the ground 33) a small heap of broken masonry, pale stone blocks and dust 34) a heap of grey rubble with a broken stone block on top 35) a low mound of pale stone chips and two cracked blocks 36) a pile of broken wall stones, sandy grey, with a rusty bolt 37) a small pile of rubble, pale stones and a bent iron bar sticking out 38) a heap of crumbled stone and mortar, light grey and tan 39) a pile of three broken pale stone blocks and gravel 40) a low heap of rubble and broken tiles, dusty 41) a small pile of pale rubble with a cracked slab leaning on it 42) a stack of old weathered grey timber beams, three short beams, lying on the ground 43) a pile of old sawn planks and a beam, grey-brown weathered wood, lying flat 44) two old squared timber beams lying crossed, dry and cracked, grey-brown 45) a short stack of old wooden beams with rusty nails, weathered 46) a heap of broken grey planks and a fallen beam 47) an old fallen roof beam, thick, squared, cracked, lying on the ground with a plank across it 48) three old fence posts and a plank lying in a pile, sun-bleached wood 49) a stack of old sleepers, dark weathered wood, neatly piled 50) a fallen timber frame piece, two beams joined at a corner, grey old wood 51) a pile of old dry timber, squared beams with iron brackets 52) a small heap of rusty iron scrap, plates and a pipe 53) a small heap of rusted scrap metal with a gear wheel 54) a low heap of rust flakes and bent plates 55) a small pile of scrap iron with a coil of wire 56) item icon, a short-handled digging shovel with a worn grey iron blade, diagonal 57) item icon, a spade with a wooden D handle and a grey iron blade, diagonal 58) item icon, a small trenching shovel, pointed iron blade, short wooden handle, diagonal 59) item icon, a rusty shovel head on a new wooden handle, diagonal 60) item icon, a rough clay brick, sun-dried, tan 61) item icon, two sun-dried mud bricks stacked 62) item icon, a bundle of dry roots tied with twine 63) item icon, a handful of dark earth in a little heap | 16x16, view top-down, no palette, the eight style pictures | 10 | 64 candidates in `Z1/` |

**What became what in the game** (by `n6_build.py`, kept with the session's notes in
`wasteland-n6-scripts/`; it reads every picture as N5 left it, from commit 7203acf, so it can be run
again; each PixelLab piece lifted and dusted as N2's were, then snapped to the nearest palette colour
within 0.040 in OKLab; **no colour was farther, so the palette has no new block and is still 276
colours**):
- **`items.png` frames 92 and 93, after N4's six:** the Shovel **Z1 56** (a short-handled digging
  shovel, blade at the lower left) and Clay **Z1 1** (a rounded lump of red-brown clay). The white
  flash row was made for those frames.
- **`soil.png` frames 4 and 5, after the field's four:** dug earth, `dug` **Z1 10** and `dug_b`
  **Z1 13** (each a full square of turned earth; **the few clear pixels at a candidate's corners
  were given the colour of the nearest painted one**, so the tile fills its cell). `DugEarth` lays
  one or the other by the cell's place and draws a rim one pixel wide in the earth's own darkest
  brown (`362314`, a palette colour) where no dug earth lies beside it.
- **`held_tools.png` frames 93 to 98, after the Ember tools:** the shovel in his hands, six frames
  in the hoe's order (down, up and side, each raised and struck). Down and up are the upright
  shovel **Z1 25** (blade down for the strike facing down, **turned over by script** for the three
  where it is raised or points away); side is the icon **Z1 56** (**turned half round by script**
  for the raise). **Each is laid with its middle on the middle of the plain hoe's picture in the
  same pose**, so it sits at his paws as the hoe does. The flash row was made for the six.
- **`greybox_tiles.png`, atlas cell (7, 27), the marker of old timber: no PixelLab,** a grey-brown
  square with two rows of dots in the style of the row's other markers, painted by script. A
  marker is never seen in play (the area clears it as it loads).
- **No new picture, by choice:** dead scrub, thorn and old timber are the homestead's weeds, bush
  and log (`breakables.png`, already dead scrub, thorn and old timber since N3); rubble is the
  pale rubble of `rocks.png` frame 8; the three new scrap heaps are N4's heap.
- **Not used:** Z1's other 59 (seven more lumps of clay, ten more dug tiles and four flat patches,
  six more upright shovels and one lying, ten heaps of pale rubble, ten piles of old timber, four
  small scrap heaps, three more shovel icons, two clay bricks, a bundle of roots and a handful of
  earth: spares for N7 and N8, where rubble, timber and brick may want pictures of their own).

## Wasteland N7 (2026-12-22; `docs/progress/N7-plan.md`): zones, part two

The camp's five things to set down: two walls, a door, a chest and a fire (working choices, not the
user's approval). One call, fitted by script. Raw output under `art/pixellab/wasteland-n7/C1/` (the
64 candidates as `frame_00.png` to `frame_63.png`, and a `sheet.png` of them all). The eight style
pictures were N4's (`art/pixellab/wasteland-n4/style/`). The words given to PixelLab name no place,
person or project. The balance before: 1,109. After: **1,099** (10 spent; 260 spent in the pivot so
far; the month refills on 2026-12-28). The object (`a2d2655a-965c-42db-9f82-032d458cc278`) is still
marked "review" on PixelLab: nothing was selected or dismissed there. The spares already paid for
were looked at first (N4's I1 to I3, N6's Z1): they hold ten heaps of rubble, ten piles of timber and
two clay bricks, but no wall seen from the front, no door, no chest and no fire, so one call was made.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| C1 | `create_1_direction_object`, 64 candidates at 16 px | "small prop of a dusty survival RPG long after its great engines stopped, scavenged and mended, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) a short thick section of wall built of sun-dried tan clay bricks, front view, flat top and front face, filling the whole width of the square 1) a square block of mud brick wall, tan and ochre, three courses of bricks on its front, a flat lighter top, filling the whole square 2) a section of low clay wall, rough hand-made bricks, pale mortar lines, front view, filling the whole width 3) a thick wall piece of packed clay and straw, smooth tan front with a crack, flat top, filling the whole square 4) a wall segment of clay bricks with a darker base course, front view, flat top, filling the whole width of the square 5) a square wall block of rammed earth, warm tan, with faint layers, flat lighter top, filling the whole square 6) a short wall of clay bricks, two bricks chipped, front view, flat top edge, filling the whole width 7) a clay brick wall section seen from the front and a little above, top face lighter than the front face, filling the whole square 8) a pillar of clay bricks, square, seen from the front and a little above, flat top 9) a square post of stacked mud bricks with a flat cap, front view 10) a section of wall made of rusted riveted iron plates nailed onto old timber, front view, flat top, filling the whole width of the square 11) a square wall block of patched rusty iron plates, rivets along the edges, a grey plate and a red-brown plate, filling the whole square 12) a wall piece of overlapping rusted metal sheets on a wooden frame, front view, filling the whole width 13) a section of scrap iron wall, three upright rusty plates bolted side by side, flat top rail, filling the whole square 14) a wall segment of dull grey iron plate with rust streaks and four rivets, front view, flat top, filling the whole width of the square 15) a square wall block of salvaged iron plates on dark timber posts, warm rust and grey, filling the whole square 16) a short wall of riveted iron sheets with a wooden top rail, front view, filling the whole width 17) a rusted plate wall section seen from the front and a little above, a narrow lighter top edge over the front face, filling the whole square 18) a square timber post capped with a rusty iron plate, front view 19) a thick post of old wood bound with two rusty iron bands, flat cap, front view 20) a door of old upright planks with two rusty iron bands, in a timber frame, closed, front view, filling the whole square 21) a plank door with a crosspiece and an iron ring handle, in a dark wooden frame, front view, filling the whole square 22) a low door of mismatched old planks with iron hinges, timber frame, closed, front view, filling the whole square 23) a wooden door of grey-brown planks patched with a small rusty plate, in a frame, front view, filling the whole square 24) a sturdy plank door with a Z brace and an iron latch, timber posts on both sides, front view, filling the whole square 25) a doorway with a closed door of old boards, iron bands, a lintel beam across the top, front view, filling the whole square 26) a narrow open doorway between two timber posts with a lintel, seen from the front, empty inside 27) a wooden door standing open seen edge-on between two timber posts, front view 28) a flat door threshold of old planks on the ground seen from straight above, two short posts at the ends 29) a wooden door frame, two posts and a top beam, no door, front view, filling the whole square 30) a sturdy chest of old planks with rusty iron bands and a latch, closed lid, front view and a little above 31) a low wide storage chest of grey-brown wood with iron corners and a hasp, closed 32) a field chest knocked together from old boards, a rusty plate on its lid, rope handles, closed 33) a strong wooden box chest with two iron straps and a small lock plate, closed, lid seen from a little above 34) a scavenger's chest of mismatched planks bound with wire and an iron band, closed 35) a squat wooden trunk with a flat lid, rusty hinges and a handle on the side, closed 36) a small strongbox of dark timber and riveted iron plate, closed 37) a chest of old planks with a rounded lid and two rusty bands, closed, front view and a little above 38) a small campfire in a ring of grey stones, low orange flames on dark sticks 39) a watch fire, a ring of stones with a small steady flame and glowing embers 40) a low fire of sticks burning in a circle of rough stones, seen from a little above 41) a small fire pit ringed with stones, bright embers and a short yellow flame 42) a campfire in a shallow ring of pale stones with two crossed logs and a small flame 43) a fire burning in a rusty iron brazier bowl set on three stones, low flame 44) a ring of blackened stones with glowing orange coals and a small flame, seen from above 45) a small fire in a ring of stones with an old dented iron pot standing beside it 46) ground tile seen from straight above, the flat top of a clay brick wall, tan bricks in rows, fills the whole square 47) ground tile seen from straight above, the top of a mud brick wall, two rows of bricks end to end, pale mortar, fills the whole square 48) ground tile seen from straight above, the flat top of a rammed earth wall, smooth tan with small cracks, fills the whole square 49) ground tile seen from straight above, the top of a clay wall, even ochre with a darker rim along two sides, fills the whole square 50) ground tile seen from straight above, a flat sheet of rusted riveted iron plate, fills the whole square 51) ground tile seen from straight above, the top of a wall of old timber capped with rusty iron, fills the whole square 52) ground tile seen from straight above, two rusty iron plates side by side with rivets, fills the whole square 53) ground tile seen from straight above, a dull grey iron plate with rust at its edges, fills the whole square 54) a section of wall of clay bricks with a narrow window slit, front view, filling the whole width 55) a clay brick wall end, the wall stops at a neat brick edge on the right, front view 56) a section of rusty iron plate wall with a wooden brace across it, front view, filling the whole width 57) a wall of upright old planks nailed to a rail, grey weathered wood, front view, filling the whole width of the square 58) a square wall block of stacked old timber beams, ends showing at the sides, filling the whole square 59) a wall of woven dry branches between two posts, front view, filling the whole width 60) a low wall of piled pale rubble stones, front view, filling the whole width of the square 61) a wooden crate chest with a lid and a rope loop, closed, seen from a little above 62) a cold fire ring, a circle of stones with grey ash and charred sticks, no flame 63) a small heap of glowing embers and ash in a ring of stones, no flame | view top-down; 8 style pictures (N4's); no palette | 10 | 64 candidates; five used |

**What became what in the game** (by `n7_build.py`, kept with the session's notes in
`wasteland-n7-scripts/`; it reads the sheet and the palette as N6 left them, from commit 918a0d1, so
it can be run again; each PixelLab piece lifted and dusted as N2's were, the fire through the gentle
remap so its flame stays bright, then snapped to the nearest palette colour within 0.040 in OKLab;
**two colours were farther and joined the palette as a block `# camp:` before `# hud:`: `4d1a02`, a
charred brown, and `ef8924`, the flame's orange. The palette is 278 colours**):
- **`placed.png` frames 29 to 41, after the 29 that were there (none moved):**
  - **`clay_wall` (C1 0)** and **`plate_wall` (C1 17)**, four frames each. PixelLab's candidate is
    a wall section seen from the front and a little above; **the frames are built from its rows by
    script**: the block stands in columns 1 to 14 of its cell, every row painted (a dark top edge,
    a pale top, the face in courses, a dark foot; a clear corner of the candidate takes the
    nearest painted pixel of its row). `_over_e` is the two columns at the cell's east side
    painted with the block's own inside, so a run east and west has no seam (mirrored for the
    west). `_over_n` paints the top edge away where a wall stands north. `_s` paints the face
    over with the pale top where a wall stands south, so a run north and south is one strip of
    wall top that ends in a face. **That strip of top is laid by script**: the top's
    commonest colour flat, with a fleck of its second here and there (the candidate's own
    flecks, row under row, read as planks).
  - **`plank_door` (C1 20)**, three frames: the door in its frame set a row lower, its foot on the
    cell's last row; `plank_door_over_e`, its posts carried to the cell's edge toward a wall;
    `plank_door_ns`, **drawn by script from the door's own colours**: the door seen from above in
    a run going north and south, the leaf's top edge as a bar four pixels wide down the cell.
  - **`field_chest` (C1 31)** and **`watch_fire` (C1 39)**, one frame each, the biggest joined
    part of the candidate stood with its lowest row on row 14 and centred. The fire is one
    picture: nothing in it moves.
  - The white flash row was made for the thirteen. A placeable's frame is its icon: `items.png`
    did not change.
- **Not used:** C1's other 59 (nine more clay walls and posts, nine more plate walls and posts,
  nine more doors and door frames, seven more chests and a crate, seven more fires and two cold
  ones, eight wall tops seen from above, a plank wall, a timber wall, a woven wall, a rubble wall,
  two walls with a slit or an end and a plate wall with a brace: spares for N8 and N10, where a settlement may want a
  second door, a wall of planks or a cold fire ring).

## Wasteland N8 (2026-12-22; `docs/progress/N8-plan.md`): the Ploughlands

The great hulks that stand on the wide new map (working choices, not the user's approval). **Seven
of the eight are spares already paid for**: N3's raw candidates were looked at first
(`art/pixellab/wasteland-n3/R3/`, 64 candidates at 32 px, and `R4/`, 16 at 48 px), and seven pieces of dead ironwork among
them stand as they are, so no call was made for them. **One call** was made for the map's landmark,
the Great Plough, which is eight cells wide and was in no spare. Raw output under
`art/pixellab/wasteland-n8/P1/` (`frame_00.png` to `frame_03.png`, and a `sheet.png` of the four);
the style picture is `art/pixellab/wasteland-n8/style/s128_ironwork.png` (eight of N3's raw pieces,
R4 13, R3 14, R3 13, R4 09, R3 12, R3 58, R3 25 and R3 31, pasted at their own scale on a clear
128 by 128 canvas, since a 128 px style picture sets the size of what comes back). The words given
to PixelLab name no place, person or project. The balance before: 1,099. After: **1,089** (10
spent; 270 spent in the pivot so far; the month refills on 2026-12-28). The object
(`d2861cad-e5fa-49d4-8188-bd4936508036`, job `280366ed-1689-4b03-89d1-729f9b3db293`) is still marked
"review" on PixelLab: nothing was selected or dismissed there.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| P1 | `create_1_direction_object`, 4 candidates at 128 px | "one single huge dead ploughing engine half sunk in dry earth, long dead and rusted, as wide as the canvas, seen from its long side, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0) "one single huge dead ploughing engine as wide as the canvas, seen from its long side: a long low hull of rusted riveted iron plate on great spoked iron wheels half sunk in dry earth, a row of five huge curved plough blades along its lower side dug into the ground, a short broken smokestack at one end, no windows, no person" 1) "one single great rusted plough of the old engines as wide as the canvas, seen from its long side: a long heavy iron beam carried on two huge spoked iron wheels, a row of big curved plough shares hanging under it and buried in the dry earth, a boxy riveted boiler at one end with a bent stack, long dead, half buried" 2) "one single enormous dead field engine as wide as the canvas, seen from its long side: a long rusted iron body like a boiler on its side with riveted bands, three huge iron wheels sunk to their hubs in dry earth, a gang of great curved plough blades at the back, a broken chimney, dust and rust, no person" 3) "one single long dead iron ploughing machine as wide as the canvas, seen from its long side, tilted and half sunk in dry cracked earth: riveted rusty plates, one huge toothed wheel at the front, a row of great hooked plough blades along its side, a fallen smokestack lying beside it, no windows, no person" | view top-down, no palette, one style picture (`s128_ironwork.png`, uploaded) | 10 | object `d2861cad-e5fa-49d4-8188-bd4936508036`, four candidates |

**What became what in the game** (by `n8_build.py`, kept with the session's notes in
`wasteland-n8-scripts/`; it reads the palette as N7 left it, from commit c12234c, so it can be run
again; each piece lifted and dusted as N2's were, then snapped to the nearest palette colour that
is not a green, within 0.040 in OKLab, as N3's ironwork was; **no colour was farther, so the
palette did not change: still 278 colours**):
- **`world/tiles/hulks.png`, a new sheet, seven frames of 48 by 48** (`HulkArt.FRAMES`), each a
  candidate of N3's at its own size (32 px from R3, 48 px from R4), cut to what is drawn, its
  lowest pixels on row 46 of its frame, centred:
  `digging_wheel` (N3 R4 13), `great_gear` (R3 13), `split_boiler` (R3 14), `crane` (R3 31),
  `water_tower` (R3 24), `tank` (R3 36), `stack_boiler` (R3 25). **One hand edit by script:** the
  water tower's tank held blue water (`667a89` and two pale glints); it is painted as an empty dark
  tank (`241e19`, `362314`), since the valley's water is low and this tower is dry.
- **`world/tiles/great_plough.png`, a new picture, 128 by 72:** P1's candidate 0, cut to its
  painted box and stood with its lowest pixels on row 70.
- **Not used:** P1's 1, 2 and 3 (a plough on two wheels, a boiler on three wheels, and a plough
  tilted and half sunk, which is kept as a spare for a second great wreck in N10). Of N3's spares
  nothing with tyres, a motor car's shape or a warning sign was used: those would read as another
  game's wasteland.

## Wasteland N9 (2026-12-23; `docs/progress/N9-plan.md`): scavenged weapons

Two blades for his paws and four item icons (working choices, not the user's approval). **Three
calls, 35 generations**, fitted by script. Raw output under `art/pixellab/wasteland-n9/`: `W1/`,
`W2/` and `W3/` (each its 64 candidates as `frame_00.png` to `frame_63.png` and a `sheet.png` of
them all), and the style pictures in `style/`: the game's own Wooden Sword and Iron Sword standing
upright (from `gameplay/art/sword.png`) and the hero standing and mid-slash, each on a clear
canvas of 40 px (`s40_*.png`, for W1) and of 24 px (`s24_*.png`, for W2), since the largest style
picture sets the size of what comes back. W3's eight style pictures were N4's item
icons (`art/pixellab/wasteland-n4/style/`). **No spare was used:** the earlier phases' calls asked
for ironwork, item icons, creatures and camp pieces, none of them an upright blade to turn to 32
angles; their candidates were not looked through again. The words given to PixelLab name no place,
person or project. No palette in any call. The balance before: 1,089.
After: **1,054** (35 spent; 305 spent in the pivot so far; the month refills on 2026-12-28). The
three objects are still marked "review" on PixelLab: nothing was selected or dismissed there.

| # | Tool, mode | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| W1 | `create_1_direction_object`, 64 candidates at 40 px | "a long pole weapon standing straight up, iron point at the top, wooden pole down to the bottom, centred, the whole weapon filling the canvas height, seen flat from the side, a single thin upright object, scavenged and mended, tiny weathered survival RPG sprite, chunky readable shape, dark outline, warm earthy colours, light from the top left" Sixteen things, four candidates of each: 0) "a pike standing straight up: one long curved rusty iron tine from a farm harrow as its point at the top, lashed with copper wire to a long straight wooden pole, the pole running to the bottom of the canvas" 1) "a pike standing straight up: a long straight spike of dark rusted iron at the top bound with turns of copper wire to a pale wooden pole that fills the rest of the canvas height" 2) "a home-made pike standing straight up: a long narrow hooked iron tine at the top, wire binding below it, a long brown wooden shaft to the bottom" 3) "a pike standing straight up: a thick square iron spike from an old farm machine at the top, three bands of orange copper wire, a straight grey-brown wooden pole" 4) "a long pole weapon standing straight up: a slightly curved rusty iron tooth as the point, wrapped with wire onto a long wooden staff, very thin, filling the canvas height" 5) "a pike standing straight up: a long tapering iron tine, rust brown with a pale worn edge, bound to a wooden pole with copper wire, the pole ending in a small iron cap at the bottom" 6) "a scavenged spear standing straight up: a leaf-shaped point cut from rusted iron plate, wire lashing, a long straight wooden pole" 7) "a pike standing straight up: a harrow tine bent like a shallow hook at the top, dull grey iron with rust, wire bound to a long pale ash pole" 8) "a long pike standing straight up: a narrow iron spike, a short crossbar of scrap iron under it, copper wire, a long dark wooden pole to the bottom of the canvas" 9) "a pike standing straight up: two turns of thick wire holding a long rusty iron tine to a wooden pole, the tine a third of the whole length, the pole two thirds" 10) "a pole weapon standing straight up: a long straight rusted iron rod sharpened to a point at the top, set in a wooden pole with an iron collar and wire" 11) "a pike standing straight up: a curved tine from a farm rake of dark iron, pale scratches on its edge, bound with orange wire to a long wooden handle" 12) "a pike standing straight up, very plain: a long grey iron spike and a long brown wooden pole joined by a wire binding in the upper third" 13) "a pike standing straight up: a broad rusty iron tine with a notch, lashed to a pole of old timber with copper wire and a strip of cloth" 14) "a long home-made pike standing straight up: a harrow's iron tooth on a long straight pole, the iron dark red-brown, the wood pale tan, wire binding bright orange" 15) "a pike standing straight up: a slim iron point, a wrapped wire grip halfway down the wooden pole, the pole reaching the bottom of the canvas" | view top-down; four style pictures (`style/s40_wooden_sword.png`, `s40_iron_sword.png`, `s40_cat_south.png`, `s40_cat_slash.png`); no palette | 15 | object `b938e331-a729-4411-9186-48e05e7b125c`, job `7a0a9dc3-50c7-4dba-a9d3-8cb59b586e3b`: 64 candidates, `W1/` |
| W2 | `create_1_direction_object`, 64 candidates at 24 px | "a short broad one-handed blade standing straight up, point at the top, grip and pommel at the bottom, centred, the whole blade filling the canvas height, seen flat from the side, cut from the curved iron share of an old plough, scavenged and mended, tiny weathered survival RPG sprite, chunky readable shape, dark outline, warm earthy colours, light from the top left" Sixteen things, four candidates of each: 0) "a short broad heavy blade standing straight up, made from a plough's iron share: a wide slightly curved blade of dark rusted iron with a pale ground edge, point at the top, a grip wrapped in brown leather at the bottom" 1) "a broad cleaver-like short sword standing straight up, cut from a rusty plough share: wide near the top, a blunt angled point, rust brown with a bright worn edge, a short wooden grip bound with wire" 2) "a short heavy chopping blade standing straight up: a wide wedge of old plough iron, darker at the back and pale at the edge, a small scrap iron guard, a grip wrapped in cloth, a round pommel" 3) "a short wide blade standing straight up made from a curved plough share, the blade leaf shaped and thick, dull grey iron with rust patches, grip of wood with two rivets" 4) "a broad short sword standing straight up: a plough share ground to an edge, wide and slightly bent to one side, rust red and grey, a leather wrapped handle at the bottom" 5) "a heavy short blade standing straight up: wide flat iron blade with a slanted tip like a plough's share, a notch near the grip, grip wound with copper wire" 6) "a short broad blade standing straight up, very plain: a wide rusty iron blade with a pale edge and a brown wrapped grip, no guard" 7) "a broad falchion-like blade standing straight up made of old farm iron: wide belly near the point, dark rust with a light edge, a short crossguard of scrap, a wooden grip" 8) "a short thick blade standing straight up, a plough share on a handle: triangular iron blade wide at the base and pointed at the top, rust brown, bound to a wooden grip with wire" 9) "a short broad machete-like blade standing straight up cut from rusted iron plate, a pale sharpened edge on one side, a hole near the tip, a grip wrapped in leather strips" 10) "a heavy short sword standing straight up: a wide blade of dark iron with rivets along its back, the edge worn bright, a grip of two wooden slabs" 11) "a short wide blade standing straight up made from a plough's share, the curve of the share still showing, red-brown rust, a silver-grey edge, a dark wooden handle with a wire wrap" 12) "a broad short blade standing straight up, symmetric, like a wide rusty iron leaf with a pale edge all round, a short guard and a brown grip" 13) "a chunky short chopping blade standing straight up: squared tip, wide iron blade, rust streaks, a pale edge, a grip wrapped in grey cloth and wire" 14) "a short broad blade standing straight up cut from a plough share: asymmetric, one straight back and one curved cutting edge, dark rust, a leather grip and a small iron pommel" 15) "a short heavy blade standing straight up: a wide wedge of rusted iron with a bright edge, bolted between two wooden grip scales, a loop of wire at the pommel" | view top-down; four style pictures (`style/s24_wooden_sword.png`, `s24_iron_sword.png`, `s24_cat_south.png`, `s24_cat_slash.png`); no palette | 10 | object `c34f126f-fb9b-4387-9cf1-4f72ab6bfb42`, job `b2de5755-5bf6-411e-a409-b45968ee70cb`: 64 candidates, `W2/` |
| W3 | `create_1_direction_object`, 64 candidates at 16 px | "small item icon of a dusty survival RPG long after its great engines stopped, scavenged and mended, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing, all beginning "item icon,": 0 to 11 bows of spring steel strung with wire (0: "a bow made from a curved strip of rusty spring steel strung with copper wire, upright, a cloth-wrapped grip in the middle"); 12 to 23 arrows headed with pale glass (21: "four arrows side by side with sharp pale glass tips, pointing up"); 24 to 35 short broad blades of plough iron, diagonal; 36 to 47 pikes of a harrow's tine on a pole, diagonal; 48 to 63 a bow with an arrow, bows seen from each side, a quiver, loose glass heads, a lone tine, a lone share, a leaf spring, a blade without a handle, and plain upright ones of each. The sixty-four in full are in this session's notes (`wasteland-n9-scripts/calls.json`). | view top-down; eight style pictures (N4's: the bomb, the lantern, the berry jam, stone, the copper bar, the iron bar, the milk, the can's water); no palette | 10 | object `2688fa18-4c1d-47b0-a936-ea617b426b56`, job `87140727-aa71-43a4-ae4a-e3dcb8e7d4b5`: 64 candidates, `W3/` |

**What became what in the game** (by `n9_build.py`, kept with the session's notes in
`wasteland-n9-scripts/`; it can be run again: it cuts `items.png` back to its 94 icons first. Each
picture is lifted and dusted as N2's were, then snapped to the nearest palette colour that is not
the HUD's; **no colour was farther than 0.037 in OKLab, so the palette did not change: still 278
colours**):
- **`gameplay/art/scrap_blades.png`, a new sheet: 64 frames of 64 by 64 over a flash row, the grip
  at (32, 32)** (`SwordArt.BIG_SHEET`). Frames 0 to 31, **the Plough Blade: W2's candidate 12**,
  its grip taken at (12, 19) of its 24 px picture, 18 px from grip to point. Frames 32 to 63,
  **the Harrow Pike: W1's candidate 1**, its grip at (19, 33) of its 40 px picture, 28 px from
  grip to point; **one edit by script:** its pole, six pixels wide as drawn, is four from row 29
  of its picture down (the two middle columns taken out and the halves closed up), since a
  pole that thick read as a log in his paws. Each is turned to 32 angles as the swords were (Scale2x three times, turned,
  and a vote of each pixel's 64 samples), then cleaned (pinholes filled, specks dropped, a dark
  outline, nothing drawn past its length, the point put back where the turn rounded it off): the
  point lies 17.45 to 18.24 px from the grip in the Plough Blade's 32 frames and 27.46 to 28.28
  in the Pike's.
- **`gameplay/art/held_bows.png`, a new sheet: nine frames of 32 by 32 over a flash row** (three
  facings by drawn, full draw and loosed). **No call:** the bow's own pixels in the hero's nine
  bow frames (columns 38 to 40 of `player_sheet.png`, picked by their colour and place), painted
  again as grey spring steel with a copper wire binding at each tip. Laid over him, it covers his
  wooden bow pixel for pixel; no hero frame changed.
- **Four icons at the end of `gameplay/art/items.png`** (frames 94 to 97, now 98 icons):
  `plough_blade` and `harrow_pike` are **the weapons' own pictures made small by script** (the
  blade at 0.66 of its size, the pike's head and binding at 0.76, each laid on the icon's
  diagonal), since W3's icons of them came out too dark to tell from scrap; `spring_bow` is
  **W3's candidate 0** and `shard_arrow` **W3's candidate 21**.
- **Not used:** W1's and W2's other 63 each (hooked tines, cleavers, a falchion: kept as spares
  for a third blade), and W3's other 62.

## Wasteland N10 (2026-12-23; `docs/progress/N10-plan.md`): settlements and the new story

Three new people for `villager.png` (working choices, not the user's approval). **One call, 10
generations**, fitted by script. Raw output under `art/pixellab/wasteland-n10/P1/` (its 64
candidates as `frame_00.png` to `frame_63.png` and a `sheet.png` of them all). **The spares were
looked through first:** N5's `V2/` holds 56 unused people, but they are seven more of each of the
same eight villagers, so any of them would be a twin of somebody the player knows; none was used.
The style pictures are the eight villagers as N5's V2 drew them (`art/pixellab/wasteland-n5/V2/`,
candidates 0, 11, 22, 27, 34, 46, 48 and 60, 24 px each), uploaded as they are. The words given to
PixelLab name no place, person or project. No palette in the call. The balance before: 1,054.
After: **1,044** (10 spent; 315 spent in the pivot so far; the month refills on 2026-12-28). The
object is still marked "review" on PixelLab: nothing was selected or dismissed there.

| Call | Tool | Words | Settings | Cost | Result |
|---|---|---|---|---|---|
| P1 | `create_1_direction_object`, 64 candidates at 24 px | "a person of a poor patched-up valley long after its great engines stopped, standing facing the viewer, the same size and style as the style pictures, tiny weathered survival RPG sprite, top-down three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top left" Each candidate its own thing: 0 to 20) a weathered woman of fifty who gleans scrap, grey-streaked dark hair tied back under a faded ochre headscarf, a heavy patched canvas coat of dull brown, a coil of wire hung over one shoulder, sturdy boots, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 21 to 41) a thin young woman with short cropped black hair and a smudge of soot on one cheek, a patched mustard-yellow jacket too big for her with rolled sleeves, dark trousers, a satchel strap across her chest, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left 42 to 63) a stooped old quarryman with a big grey moustache, a soft dark cloth cap, a coal-dusted grey jacket over a rust-red neckerchief, a coil of rope over one shoulder, standing facing the viewer, tiny weathered survival RPG sprite, dark outline, warm earthy colours, light from the top left | view top-down; eight style pictures at 24 px (N5's V2: the eight villagers); no palette | 10 | object `be0bc2c4-7365-4983-8643-c79092c8b858`, job `3d0d969b-c16e-4b63-b277-9becf045487c`: 64 candidates, `P1/` |

**What became what in the game** (by `n10_people.py`, kept with the session's notes in
`wasteland-n10-scripts/`; it reads the sheet's first 24 frames and adds nine):
- **`gameplay/art/villager.png`, nine frames added at its end (33 frames now, 528 by 64):**
  frames 24 to 26 **Gleaner Maud, P1's candidate 16** (the coil of wire at her side); 27 to 29
  **Nell, P1's candidate 32**; 30 to 32 **Liftkeeper Hod, P1's candidate 53** (the rope over his
  shoulder). Each is fitted as N5's eight were: cut to its shape (15, 14 and 15 columns wide, so
  no column was taken out), lifted and dusted as N2's pictures were, snapped to the nearest
  palette colour that is not the HUD's, and stood at the foot of its 16 by 32 frame. **No colour
  was farther than 0.037 in OKLab, so the palette did not change: still 278 colours.**
  **By script (P14):** breathing is the top eleven rows a row higher; the blink is the eyes'
  pixels (columns 10 and 13; row 8 for Maud, rows 7 and 8 for Nell and Hod) turned to the skin
  beside them. The white flash row is made from the shapes.
- **Not used:** P1's other 61 (among them Maud with a wrench or a sack, Nell with a hammer, Hod
  with a pickaxe or a lantern: kept as spares, and none with a tool was wanted).

## The old city: concept pictures (2026-12-28; `docs/progress/old-city-plan.md`)

What the look aims at; **none is in the game.** Three calls of `create_image_pixen`, 1 generation each
(3 spent; 3,041 left), 640x360, high top-down, highly detailed, seed 11, no palette. Raw output under
`art/pixellab/old-city/concepts/`.

| Call | Words | Job | File |
|---|---|---|---|
| OC1 | "top-down pixel art game scene, a street in a dead old brick city taken over by survivors: worn four-storey brick tenements with flat tar roofs, parapets and rusted fire stairs, boarded shop fronts with faded awnings, cracked grey cobbles with tram rails, a rusted old tram standing dead in the road, bent iron street lamps, patched with scrap metal and planks, dusty pale evening light, muted tan, brick red and slate colours, a small grey tabby cat adventurer in a blue cape walking up the street" | `6b4ac6d8-a422-4659-85e5-4ad0f81e662d` | `street.png` |
| OC2 | "top-down pixel art game scene, inside a sealed underground shelter of riveted green-grey steel: a great round steel plug door with a hand wheel and two round amber lamps like eyes, standing half open, steel plate floor with a worn painted copper stripe, pipes along the walls, rows of bunk beds, a dead tiled canteen, dim amber lamps, moss and roots breaking in through a crack, a small grey tabby cat adventurer in a blue cape before the door, no writing, no numbers" | `de00de92-f378-47d3-ae5d-3d74e68ddfda` | `hollow_door.png` |
| OC3 | "top-down pixel art game scene, a hidden garden growing in the great hall of an abandoned underground steel shelter: a single small tree in pink blossom under a shaft of daylight from a broken skylight, planter beds gone wild, riveted steel walls with pipes, rows of small round cat-sized doors along the walls, a painted mural of a sun, dim amber lamps, a small grey tabby cat adventurer in a blue cape looking up at the tree, quiet and hopeful, no writing" | `ebdb1ae5-cfee-4dd7-b07e-cb806f7cb859` | `garden_hollow.png` |

## The old city, step 1 and what step 2 is made of (2026-12-28; `docs/progress/old-city-plan.md`)

Five calls, 10 generations each: **50 spent, about 2,991 left.** Raw output under
`art/pixellab/old-city/` (`T1`, `T2`: `tile_00` to `tile_15`; `O1` to `O3`: `frame_00` to `frame_63`).
No palette in any call; nothing picked or dismissed on PixelLab's side; none failed.

| Call | Tool and settings | Words | Id |
|---|---|---|---|
| T1 | `create_tiles_pro`, 16 px, seed 11, style pictures the game's own wall, chapel stone, slate and window tiles | "Tiles for a tiny weathered survival RPG in a dead old brick city of the 1920s, muted dusty colours, chunky readable shapes, soft quiet contrast, no writing": 1 brick wall, 2 sash window, 3 iron fire stair, 4 boarded shop front, 5 shop front with a pane, 6 green tenement door, 7 soot-dark stone, 8 pointed church window, 9 cobblestones, 10 tar roof, 11 roofing felt, 12 rusted corrugated iron, 13 checkered tiles, 14 floor boards, 15 peeling wallpaper, 16 stone cornice | `dad592e2-9e05-4188-b6fb-1435934df97d` |
| T2 | the same, style pictures wall, chapel stone, slate | "a sealed underground shelter of riveted green-grey steel": 1 riveted wall, 2 wall with two copper pipes, 3 wall with a vent, 4 a thick wall's top, 5 floor plates, 6 floor with a worn copper stripe, 7 rusted floor, 8 iron grating, 9 steel stairs, 10 torn floor edge over a pit, 11 floor hatch, 12 sliding door with a keyhole, 13 cream canteen tiles, 14 moss and roots in a crack, 15 shutter bars, 16 cracked concrete | `3eb39b53-db4a-4391-a4af-1da14dc1b516` |
| O1 | `create_1_direction_object`, 64 of 16 px, style pictures the game's crate, keg, lamp and stool | "old city small things": street lamps, dustbins, milk crates, brick stacks, planks, hydrants, bollards, railings, chimney stacks with pots, water tanks, a flat's furniture | `844e02a8-bd5d-414e-818b-0dbef552959e` |
| O2 | the same, 64 of 32 px, style picture the well | "old city large things": street pumps, a great round steel door with a hand wheel and two round amber lamps like eyes (lit and dead), pipe columns, bunks, shelves of tins, machines | `a4acc168-eacc-4772-905d-8df15dfc4e47` |
| O3 | the same, 64 of 16 px, style pictures crate, keg, lamp | "hollow small things": lockers, tins, jars, shelter lamps lit and unlit, steel crates on runners, red and blue signal lamps, floor switches, small round doors with eyes lit and dead, steel doors with a copper lock, wall switches | `33f7047f-fb0c-42ff-917f-1d495396b145` |

**Fitted (step 1)** by `city_build.py` (kept with the session's notes): tiles moved to the dusty palette
by lightness alone (N2's dusting turned the bricks golden and the steel olive), objects lifted and dusted
as before. **What became what:** T1/1 the brick, in four colours by its own light and dark; T1/2 the sash
window's frame, its glass redrawn where the night's light is; T1/3 the fire stair; T1/6 the door; T1/7 the
chapel's stone; T1/10 to 12 the three roofs' surfaces; T1/13 the checkered floor where the rug was; T1/14
the boards; T1/15 the paper's stripes, redrawn. By script from those: every roof's parapet, coping and
cornice, the shop fronts round the old glass, the setts, the corners. O1: 0 the lamp (its hood and glass a
size up; the dead lamp is the same post, its hood hanging), 6 the dustbin, 10 the milk crate, 12 the bricks,
15 the planks, 23 the bucket, 30 and 31 the chimneys, 32 the water tank, and the furniture 7, 36, 39, 42, 44, 49,
50, 57, 58, 61, 63; the railings and the roofs' hatch and vent are drawn by the script. O2: 5 the pump. **Not used:** T1/4, 5, 8, 9 and 16, whose shapes did not fit their cells.
