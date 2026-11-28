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
