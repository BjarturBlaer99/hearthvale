# N1: the look, tried in stills (plan)

Phase N1 of the wasteland pivot (`docs/progress/wasteland-pivot-plan.md`, section 7). **Nothing in the
game changes in this phase:** no code, data, map, save or game PNG. What it makes is pictures to choose
a look from, the calls that made their pieces, a pick, and notes for N2.

The setting is decision 1's, **"the engines stopped"**: the valley's people built great engines that
dug, ploughed and kept watch; one year they stopped. Rusted iron hulks half sunk in dry ground, dead
lamp lines, houses patched from plate and timber, the last holdout's few lit windows. The tone is
decision 2's, weary but hopeful, not grim.

**How this phase is run.** The user's word on 2026-12-16 was "finish all milestones", with no stop for
questions. So where the pivot's plan says "you choose by eye", this phase shows the looks, **takes one
as a working choice and says why**, and goes on. That is not the user's choice or approval, and it is
theirs to change: the stills and the sheets are kept so they can.

## 1. The screens
Two of today's screens, by day, taken with `tools/capture.gd` (a game window opens for under a minute):

| Screen | Shot | Why this one |
|---|---|---|
| The village | 1, the village square (the hero at (23, 20), noon) | Three houses with the three roofs (thatch, slate, clay), the crossroads, lamp posts, the well, a stall, the pond, a fenced yard, two people |
| The field | 40, the North Fields' road in (the hero at (20, 25), noon) | Open ground (the first zone of N6), the road, the stream, the fenced crop, a rise, the shepherd, three monsters |

A third, the same village screen at dusk (shot 90's hour, 18:45), is rendered for each look as well:
the lit windows and the hour's light are part of a look.

## 2. The looks
Three, on two questions: what the ground is, and what the colours are. **Both the vibrant palette as
it is and a dustier remap of it are among them** (decision 4).

| Look | The ground | The colours | The light |
|---|---|---|---|
| **A, bright rust** | Bare dry earth, cracked; the road an old packed track | **The master palette as it is** (the vibrant plan's): nothing remapped, only what is drawn changes | Noon white, as today; the grade as today |
| **B, dust** | The same as A | **The whole palette remapped dustier, as one** (the way the vibrant plan remapped it brighter, the other way): colours less rich, pulled a little toward ochre, the darks lifted to a haze | Noon a pale warm haze; dusk longer and redder |
| **C, dry meadow** | Dried grass the colour of straw, bare earth only on the road and where things stand; **green kept where people tend it** (the crops, the holdout's beds) | A milder remap: a little less rich, the wild greens turned to straw | Noon white; dusk as today |

In all three: the houses are the same houses, patched (plate over the thatch, boards over some
windows, a few panes still lit); the lamp posts are dead; one or two iron hulks lie half sunk in the
ground; the hero (the grey tabby cat) and the HUD are as they are today.

## 3. How a still is made
1. **The pieces** from PixelLab (section 4), the way all the art was made: the game's own tiles and
   pictures as style pictures, the style sentence, no palette in the call. The sentence keeps its
   drawing half and changes its mood half: *"tiny weathered survival RPG sprite, top-down
   three-quarter view, chunky readable shape, dark outline, warm earthy colours, light from the top
   left."*
2. **A mock set of pictures** for each look, made by script in the scratchpad: copies of the atlas,
   `ground_edges.png`, `ground_details.png` and a few sheets, with the new tiles laid **in the old
   tiles' own places** (the pivot's rule), the grass's fringe and the ground details recoloured to the
   new ground, and for B and C every colour remapped in OKLab. Brought onto the master palette by the
   nearest colour first, so the stills show what N2 would really ship.
3. **The game draws the still itself.** A wrapper script in the scratchpad runs the project's own
   `tools/capture.gd` with those pictures **swapped in memory** before anything loads them
   (`Resource.take_over_path`), and the hour's light and the screen's grade read from rule files in
   the scratchpad. So the shadows, the edges, the cat, the people, the HUD, the glow and the vignette
   are the game's own, at the game's own scale, and **no file of the project is written**. (Tried
   before this plan was written, with a colour-swapped atlas: it works.)
4. **The large pieces that no map has a place for** (the hulks, the lamp line's wire) are laid over
   the still by script, at whole cells, with a shadow as the game draws one.
5. Saved to `docs/progress/wasteland/N1/`: `today-village.png`, `today-field.png`,
   `look-a-village.png`, `look-a-field.png`, ... `look-c-field.png`, the dusk stills, and one sheet a
   screen with today and every look side by side (`sheet-village.png`, `sheet-field.png`,
   `sheet-village-dusk.png`).

## 4. The PixelLab calls
**At most 40 generations.** The balance before: 1,359 of 2,000 (refilled 2026-12-28). Each call is
logged in `art/pixellab/prompts.md` under "Wasteland N1", its raw output kept in
`art/pixellab/wasteland-n1/`.

| # | Tool | What | Cost |
|---|---|---|---|
| W1 | `create_tiles_pro`, style mode (the game's grass, path, quarry earth, water and stone as style), segmentation | 16 ground tiles: dry cracked earth (three ways), dried grass (three ways), the old road (two ways), low murky water, dug earth, rust-stained ground, rubble | 10 |
| W2 | `create_tiles_pro`, style mode (the game's roofs, walls, door and window as style), outline | 16 house tiles: roofs patched with iron plate (thatch, slate, clay), a roof of plate alone, weathered timber walls, boarded windows (dark, and one pane lit), stone patched with plate, a door banded with iron | 10 |
| W3 | `create_1_direction_object`, 64 px (16 candidates), the game's own pictures padded as style | The large pieces: three kinds of stopped engine half sunk in the ground, a dead lamp-line pole, a scrap heap | 10 |
| spare | one retry of the worst of the three, or small pieces at 16 px (dead scrub, a dead lamp post, scrap) | | 10 |

If the spare is not needed it is not spent.

## 5. Every new thing drawn, checked
The pivot's rule (`CLAUDE.md`, the plan's section 5): *would someone who knows the games the user named
think this was taken from one of them?* Nothing here is named in the game: N1 draws, it names nothing.

| Thing | What it is here | The check |
|---|---|---|
| Dry cracked earth, dried grass, an old packed road, low murky water | Ground | Plain things of any dry land. No glowing pools, no craters, no green or yellow "bad" water |
| Roofs patched with riveted iron plate; boarded windows; a door banded with iron | The same medieval houses, mended with what the engines left | Patched timber and plate is every ruined place's look. **No** sheet-metal shanty town, no painted signs, no numbers, no posters, no bright plastic, nothing of our own world's last century |
| **A digging engine** | A great iron drum on its side with a toothed wheel at its nose, half buried | A tool grown huge, not a creature and not a person. No drill-nosed vehicle with a cab, no tracks like a tank's |
| **A ploughing engine** | A long low iron frame with a row of plough blades and broad iron wheels | A plough grown huge. No tractor, no cab, no engine block of our world |
| **A watch engine** | A squat iron kettle of a body with one great dark lamp and short legs folded under it, toppled | **Not a person's shape:** no head and shoulders, no arms, no helmet, no suit. The rule forbids walking suits of armour, and the first named game's robots are people-shaped or on one wheel: this is neither. One round lamp, dark |
| A dead lamp-line pole | A timber pole with an iron cross-arm, dark glass lamps and a sagging wire | The village's lamp posts joined by a wire. No street lights or pylons of our world, no power lines as such |
| A scrap heap | Plate, pipe and a broken wheel in a heap | Plain. No car parts, tyres, televisions or anything of our world |
| The colours | The game's own palette, as it is or remapped as one | Not a green or brown filter over everything, not a sepia screen: the sky's light stays white at noon unless the look says otherwise |

Not drawn at all, in any look: an atomic war or its marks (craters, warning signs, barrels of waste,
glowing anything), shelters or their doors, wrist gadgets, bottle tops, walking armour, cars, guns,
a world of cubes, any creature or thing of another game.

**Found on the way, for N5:** the Iron Warden as drawn today is a suit of plate armour with a helm
(`gameplay/art/warden.png`). In the new setting it is "an engine that kept watch", and the pivot's
rule names walking suits of armour: N5 should redraw it as an engine, not a suit.

## 6. Not in N1
No change to the game. No new map, no new name, no word of the story, no title picture, no creature,
no person re-dressed. The pieces made here are trial pieces: N2 and N3 make the ones the game ships,
and may use these where they are good enough (section "What N2 needs", below, once built).

## As built (2026-12-16)

**Nothing in the game changed:** no code, data, map, save or game PNG. `git status` shows no tracked
file changed; what is new is this plan, the stills in `docs/progress/wasteland/N1/`, PixelLab's raw
output in `art/pixellab/wasteland-n1/`, and the log entries.

### What was made
- **Four PixelLab calls, 40 generations** (W1 to W4; every word and id in `art/pixellab/prompts.md`,
  "Wasteland N1"). The balance before: 1,359. After: **1,319 of 2,000** (the month refills on
  2026-12-28). The spare was spent on W4, the small pieces at 16 px (64 candidates for one call).
- **Fifteen stills and three sheets** in `docs/progress/wasteland/N1/`:
  - `today-village.png`, `today-field.png`, `today-village-dusk.png`: the game as it is (capture
    shots 1, 40 and 90).
  - `look-a-…`, `look-b-…`, `look-c-…`, each `-village.png` (noon), `-field.png` (the North Fields'
    road in, noon) and `-village-dusk.png` (18:40).
  - `sheet-village.png`, `sheet-field.png`, `sheet-village-dusk.png`: today and the three looks side
    by side, labelled. **These are the ones to look at.**

### How the stills were made (it differs from section 3 in two ways)
- **The game drew them itself.** A wrapper round `tools/capture.gd`, kept in the scratchpad, swaps a
  look's pictures in **in memory** before anything loads them (`ImageTexture.take_over_path()`), so
  the real village and the real field are drawn with the mock pictures: the real maps, hero, people,
  HUD, shadows, light, vignette, grade and glow. No project file is written. So a still is true to
  what the game would show, not a collage.
- **The hulks, the lamp line and its wires stand in the running scene** (sprites added among the
  area's things for the picture, sorted with the hero), not laid over the finished still. The dead
  lamps and the few lit windows are done the same way: the lamps' glows taken out, three of the
  sixteen windows left lit.
- **The pieces keep PixelLab's own colours**, lifted toward the vibrant palette by one function
  (lightness to the power 1/1.10, chroma x1.30 in OKLab). They were **not** snapped to the master
  palette's nearest colour: that is N2's work, with the palette's new colours chosen then.

### The three looks
| | Ground | Colours | Light |
|---|---|---|---|
| **A, bright rust** | bare dry earth (W1's plain ochre tile, lifted), a road of broken grey paving | the palette as it is; new pieces at its richness | the game's own: noon white, the dusk as today |
| **B, dust** | the same pieces as A | **every picture remapped as one, dustier:** chroma x0.60, a warm cast in the middle tones, the darks lifted a little (the function `dust`, below). The hero and the people go with it; the HUD does not | noon a pale warm haze (1.0, 0.965, 0.90); the dusk eased to (1.0, 0.80, 0.64) so warm ground does not turn red |
| **C, dry meadow** | straw-dried grass (W1's dried grass tile), a packed earth road; the flowers and the green tufts kept | a milder remap (chroma x0.84) | noon barely warm (1.0, 0.985, 0.95) |

In all three: thatch, clay and slate weathered and patched (a plate, a board, a hole, each once a
roof), the plaster dirty, the upper windows dark by day, the ground-floor windows boarded, the doors
banded with iron, the lamp posts dead, the pond and the stream low and murky, the wild grass and
bushes withered, the tended field still green. The same hulks in the same places: a toppled watch
engine on the square, a scrap heap by the stall, a plough and a great gear by the east rise, a lamp
line on timber poles along the lane with one wire parted; in the field a digging drum, a sunk
digging hull, a sunk plough, a buried chimney and two poles.

### The pick: Look B, dust
**The working choice, taken on the user's word "finish all milestones" (2026-12-16); not picked by
the user's eye, and theirs to change.** Why B:
- **It reads as weary at a glance and still has warmth.** A's ground is so rich an orange that the
  whole screen shouts, and the rusted hulks (the same orange-brown) sink into it; in B the ground
  steps back and the iron, the roofs and the hero stand off it.
- **The hopeful things carry further.** The tended field's green, the stall's red cloth and the three
  lit windows at dusk are the richest things on B's screen; in A they are one bright thing among
  many, and in C the kept flowers and the busy straw ground still say "meadow".
- **The dusk holds up.** Under the game's own dusk light A turns red from edge to edge; B's eased
  dusk keeps the ground and the houses apart.
- **The ground stays quiet.** C's straw tile has a strong weave that fights the rule the grass keeps
  today (a quiet grain on a plain colour, the details carrying the interest).
- **It is the smaller risk of the two remaps.** B's remap is one function over the whole palette, as
  the vibrant plan's was, and can be turned up or down by one number before N2 bakes it.

What is lost with B: the game is less bright than the user asked for on 2026-11-29 ("B vibrant").
That was asked of the cosy game; decision 4 of the pivot says the colours are chosen from these
stills, and A is here beside it if the user's eye says otherwise. **If the user picks A or C instead,
N2 changes only its colour step:** the pieces are the same.

### What fits badly (in the stills, for N2 and later to mind)
- **The cosy things still on the screen:** the slimes, the goblin, the people's clothes, the red and
  white stall, the scarecrow, the washing line, the clay pots, the hay, the three spots of fallen
  blossom (forage, pink). They are N3's and N5's.
- **The hulks are drawn finer than the rest.** They came from a 64 px call and have smaller pixels of
  detail and softer shading than the 16 px tiles. They read well, but N3 should make its engines with
  the game's own large pictures as style and bring them onto the palette, or simplify these by hand.
- **The watch engine** (an iron pot with one lamp, toppled) is the piece nearest to "a robot". It is
  not a person's shape, but N3 should give it a silhouette more its own (a lamp housing on a tripod
  of struts, say) and N5's Iron Warden must follow it, not the suit of armour it is today.
- **The lamp-line poles are tall** (61 px, nearly three heroes) and hold two lanterns like a street
  light's. N3 should try a shorter pole, and one lamp.
- **Every roof of a kind has its patch in the same place** (the patch is in one piece of the roof's
  nine, so no map was baked again). N3 wants patches laid as Decor, a few kinds, placed by hand.
- **The road** (broken grey paving) is busier than today's path, and its fringe is today's shape
  filled with the new ground: it works, but the paving's blocks are cut by it.
- **Colours in code did not follow the swap:** the water's glints and foam (`WaterSurface`), the
  ground colour at each height (`GreyboxTiles.GROUND_COLORS`), the plot's rim. They show as today's.
- **In B and C the hero and the people are remapped too** (a whole-palette remap takes them with
  it): the cat is a little greyer, his cape a duller blue. The HUD is not remapped and stays bright.
- **The glow at the dead lamps' place is gone, as wanted, but the square is dark at dusk** but for
  the windows. That is the setting; N5's harder nights should count on it.

## What N2 needs (the ground, the water, the colours and the light)

**1. The colours first.** For look B the whole master palette is remapped as one, and every PNG with
it, exactly as the vibrant plan did (`docs/progress/vibrant-plan.md`), but for `ui_parts.png` and
the HUD's colours in code. The function, in OKLab (L lightness 0 to 1, a and b the colour):

```
mid = 4 * L * (1 - L)
L'  = L + 0.035 * (1 - L)
a'  = a * 0.60 + 0.010 * mid
b'  = b * 0.60 + 0.030 * mid
```

A colour that leaves the screen's range is made less rich until it fits, never clipped. Two palette
colours may land on one: check for it, as the vibrant plan did, and nudge by hand. **Worth trying
before it is baked:** chroma x0.70 in place of x0.60 (B is at the dusty end of what still reads as
this game), with the user's eye if they are there.
- This is the second time "the colours already there never change" is set aside; like the first it
  needs saying in `CLAUDE.md` and `docs/ASSETS.md`.
- The colours in code that match the art change by the same function: `GreyboxTiles.GROUND_COLORS`
  (its test holds it to the tiles), `WaterSurface`'s glint, foam and swell, `FarmPlot.RIM`,
  `Enemy.WISP_COLOR`, `TitlePicture.SKY_TOP`, `PixelGrade.INK` if the ink is to soften, and
  `Ambience.NIGHT_POOL_COLOR`. The hearts, the energy bar, the item bar and `PanelFrame.GOLD` stay.
- New colours for the dry ground, the paving and the murky water go **after** the palette's last
  block, under a comment line `# wasteland:`; about 20 (the ground tile has 3 colours, the paving 14,
  the dried grass 17 if it is used for the meadow).

**2. The tiles, each in its own place (no tile moves; no map is baked again for these):**
| Atlas place | Today | Becomes | From |
|---|---|---|---|
| Row 0 and row 8, heights 0 to 3 | grass | dry earth, a little paler each height up | W1 tile 14, lifted (good enough to ship once on the palette; its specks are faint, so the ground details carry the interest) |
| Row 0 and row 8, heights 4 to 7 | sand and pale stone | as they are (remapped) | |
| Row 2 | the path | the old road | W1 tile 7 (paving) as tried; **a new call is wanted** for a quieter road of packed earth with a few flat stones, to sit under the fringe better |
| (5, 3) and row 11's four frames | water | low murky water | today's frames recoloured (L x0.80, a x0.45 - 0.018, b x0.30 + 0.018) keep the movement; W1 tile 8 was not needed |
| (7, 6) | lily pads | dried | recoloured |
| Row 6, the three flowers and the tuft | flowers | dead scrub, tall dry grass, a thorn bush, a withered tuft | W4 21, 23, 22 and 2 (good enough to ship once on the palette) |
| The meadow's tile (grass in another tone) | | the dried grass | W1 tile 3 or 4, quietened: the weave is too strong as it came |
- **`ground_edges.png`:** rows 0 to 7 (the fringe over a path) refilled with the new ground's own
  pixels, a darker line at the lip: done by script in the mock and good enough; the bank (row 8) and
  the faces (row 9) only remapped. The marsh's and the quarry's edges are not looked at here.
- **`ground_details.png`:** the ten grass details (frames 0 to 9) become, as tried: a thin crack, a
  forked crack, a dry tuft, a green sprout (rare: it is the hopeful one), straw blades, a dead tuft,
  dust specks, a net of cracks, two pebbles, a rusted bolt (W4 3, 43, 0, 48, 1, 40, 7, 4, 5, 8). The
  six path details only change colour toward the new road. The data's chances can stay; the dark
  twigs (the crack details) are a little many in the stills, so the cracks' weights might halve.
- **`breakables.png`:** tall grass, cut grass, weeds and the bush withered by recolour (frames 0, 1,
  5, 6): good enough.
- **Not N2's but seen here:** roofs, walls, windows, doors, the lamp post and the hulks are N3's
  (W2's tiles 0 to 3, 10, 12 and 13 and W4's 19 were used and are a fair start).

**3. The light and the grade.**
- `data/rules/time.json`: noon (07:30 to 17:00) from white to **(1.0, 0.965, 0.90)**; 18:30 from
  (1.0, 0.76, 0.58) to **(1.0, 0.80, 0.64)**; 06:00 (1.0, 0.82, 0.68); 19:45 (0.72, 0.56, 0.70);
  21:00 (0.54, 0.54, 0.74); 02:00 (0.48, 0.48, 0.70). **Noon is no longer plain white:** that sets
  aside the user's "Daylight only" of the vibrant plan (noon plain white light); any test that
  reads noon's light as white would need its number. Say so to the user in N2's summary. The
  grade's own rule (white stays white, black stays black) is not touched by this.
- `data/rules/screen.json`: left as it is in the stills (the vignette, the grade and the glow all
  ran). The grade's warm shift by day now sits on warm ground: N2 should look at halving the day's
  shift, and may not need to.
- Lamps: the stills take the dusk glows out of the village's lamp posts. In the game that is N3's
  (which lamps are dead is a matter of the maps), not a rule of the light.

**4. How to check N2 by eye before anything is baked:** the wrapper and the three scripts that made
these stills are kept with the session's hand-over notes (the shared notes folder,
`wasteland-n1-scripts/`): `mock_capture.gd` (the swap in memory, the hour's light from a file, the
props), `build_look.py` (a look's pictures), `make_props.py`, `make_sheets.py`. N2 can point the
wrapper at its own trial pictures and see them in every capture shot without writing a game file.
