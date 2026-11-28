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
