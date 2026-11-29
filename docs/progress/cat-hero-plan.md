# The hero becomes a tabby cat (plan)

The user's request, 2026-11-29: "we are making a change this will be the main characther", with a
picture of their own, now `art/incoming/hero-cat-reference.png` (256x256, kept as it came).

**The picture:** a grey tabby cat adventurer walking upright, seen three-quarter from the front:
green eyes, a red scarf, a brown leather jerkin with a belt and pouches, a blue cape with a gold
edge, bandaged forearms and white paws, a sword on his back and a rolled bedroll strapped behind.

**The goal:** the hero, in every one of his 75 frames, is this cat. Nothing else in play changes:
his frame (32x32), his feet (16, 24), his collisions, the sword's reach (`CombatRules.SWORD_REACH`)
and every timing stay as they are. Art never changes play.

## What the user has decided

**2026-11-29, asked the four questions of section 6, all four as recommended:**

- **K1 "Both, pick by eye":** a few v3 tries from words and one or two pro tries from the picture,
  shown beside the picture; the user picks.
- **K2 "22 px, ears included":** his head top (the ears' tips) stays on row 2, as now.
- **K3 "Neither":** no sword and no bedroll on his back; the cape, scarf, jerkin and bandages stay.
- **K4 "Stay people":** the villagers are not changed; step C3 is not built.

**2026-11-29, step C1:** shown four cats beside the picture and as stills in the village (by Pip)
and in Bram's house, the user chose **K5 "P1, from your picture"**: the pro character
`751b6090-84c7-41a0-bc71-64b8cfddc23f` (`prompts.md`, C4), 22 px on a 32x32 canvas. 16
generations spent (C1 to C4).

## 1. How today's hero was made (what this plan reuses)

Yesterday's bigger hero (`pixellab-art-plan.md`, "After the plan"; `art/pixellab/prompts.md`, H1 to
H17) was made in three moves, and the cat is made the same way:

1. **The character:** `create_character` v3 from words at 24 px (H1), 22 px tall, low top-down,
   eight directions. 2 generations a try.
2. **His poses:** `animate_character` on that character: a v3 walk (south and west) and a
   skeleton-v3 walk (north), the `running-6-frames` template, `falling-back-death`, and v3 clips
   asked in words for the hold, the swing, the chop, the pour, the hurt and the reach (H6 to H17,
   32 generations).
3. **The fitting,** by a one-off script (`fit_hero_big.py` with phase A's `palette.py`, kept with
   the notes): each clip laid over the idle by its shape, stood on his soles (row 23, column 16),
   the blink and the breath made by script, the blade PixelLab draws in the swing and the pour's
   drops taken off, and every colour brought onto the master palette. `fit_held_big.py` laid the
   tools in his hands at his hands.

The sheet keeps its 25 columns in three rows: idle, blink, walk 1-6, windup, slash, follow, hold,
fallen, breathe, hurt, run 1-6, raise, strike, pour, reach; rows facing down, up and left.

## 2. Making the cat (question 1)

**The picture can't be handed to v3 as it is.** PixelLab's v3 takes a reference picture as the
character's front view: it must face the viewer straight on, or every direction comes out turned.
The user's cat walks in three-quarter view, and it is a painting at 256 px, not a 24 px sprite.
Two ways that work:

- **v3 from words** (what made today's hero): the picture described closely ("a grey tabby cat
  adventurer walking upright, green eyes, red scarf, ...") at 24 px. 2 generations a try; every
  animation call is then exactly yesterday's. It reads the words, not the picture, so the
  likeness is as good as the words.
- **Pro from the picture:** `create_character` in pro mode takes the picture itself as concept art
  ("the look kept, not the pose") and draws the eight directions. 10 generations a try. Its
  smallest figures are larger than 22 px, so it may need shrinking by script, which loses detail.

**Recommended: both, and pick by eye.** A few v3 tries and one or two pro tries (about 30
generations at most), shown beside the user's picture.

## 3. Show him first (before any animation)

Before a single animation is made, the best candidates are shown as stills **in the game's view**:
laid into a real capture shot of the village at noon, next to a villager, at the game's size and
at 4x, beside today's hero and the user's picture. Nothing in the game changes for this (the shots
are put together by script in the session's notes). **The user says yes to one** (or asks for
another try) before step C2.

## 4. The steps

- **C1, the cat as a still.** The candidates (section 2), the stills in the village shot (section
  3). Every call logged in `art/pixellab/prompts.md`. Stop: the user picks one.
- **C2, his poses and the sheet.** H6 to H17 made again on the cat (the same words and templates;
  a pose that comes out wrong asked again in words, as H16 and H17 were). Fitted by yesterday's
  script, adapted:
  - the blink finds green cat's eyes in grey fur, not a face's skin (by script, P14);
  - the swing's blade taken off as before; **what he wears on his back** as question 3 says;
  - his colours onto the master palette as it is then (section 5), a few new ones added after a
    comment line if the cat needs them (the ones already there never change);
  - **`Sword.HAND`** (his belt, now (0, -8)) and **`PlayerController.HOLD_OFFSET`** (his raised
    paws, now (-8, -37)) moved only if the cat's paws and belt sit elsewhere: where the blade and
    what he holds up are drawn, never reach or timing;
  - **the tools in his hands** (`held_tools.png`) re-laid at his paws if they moved
    (`fit_held_big.py`);
  - his reflection is laid from his soles and needs nothing.
  Then all tests, before-and-after capture shots and films (`tools/capture.gd`: the village, the
  swing, the hold, the walk, the run, the fall, the hurt, the hoe, the can, the pickaxe, the axe),
  `docs/ASSETS.md`, `art/README.md`, `LOG.md`. Commit, stop for review.
- **C3, only if question 4 says the villagers change too** (one call of 64, as H5, the cat as
  style; each fitted to its 16x32 frame, breathing and blinking by script). Commit, stop for
  review.
- **At the end:** `CLAUDE.md`'s hero lines (the hero is the user's tabby cat, made with PixelLab),
  and the user plays him by hand.

## 5. The other session in this folder

[Brighter, vibrant colours and no border trees](#local_02ee8a29-d07b-402c-adeb-88bf5ee56962) is
working in this folder at the same time (`docs/progress/vibrant-plan.md`). Its step V1 brightens
the master palette `art/palettes/hearthvale.gpl` as a whole and remaps every sheet, the hero's
too, and it edits `prompts.md` and the art tests.

- **C1 touches no shared file:** the stills are made in the session's notes.
- **Before C2 writes the hero's sheet, `held_tools.png`, the palette or `prompts.md`,** this
  session checks `git log` and `git status`. If V1 is committed, the cat is fitted onto the new
  palette. If V1 is still being built, this session asks that session once and they agree an
  order (most likely: V1 first, then the cat onto its palette). Its uncommitted changes are never
  overwritten.
- **Agreed (2026-11-29, that session's message):** the brightened master palette is committed
  (`6e19e09`, "Vibrant V1: the master palette brightened"); the cat is fitted onto that
  `hearthvale.gpl`. Its change is OKLab chroma x1.5, lightness 1-(1-L)^1.3, olive hues (95 to
  150) up to 8 degrees greener (`vibrant/vivid.py` in the shared notes, `remap(rgb, chroma=1.5,
  lift=1.3, green_hue=8.0)`; the old-to-new table `vibrant/palette_table.json`). From then on
  that session doesn't touch `player_sheet.png`, `held_tools.png`, their `.gpl` files,
  `prompts.md` or the art tests; its V2 touches only `build_maps.gd`, the outdoor scenes and
  the map tests.

## 6. Questions for you

1. **How to make him:** **both ways, pick by eye (recommended)**; v3 from words only (cheapest,
   the same as today's hero); or pro from your picture only.
2. **His height in the 32x32 frame:** **as tall as now, ears included, about 22 px
   (recommended):** his head top stays on row 2, and the raised-arm poses (hold, raise, windup)
   keep the row or two of room they need above him. Or ears above the head, about 24 px (he fills
   the frame to its top row, and a paw raised above the ears is cut off). Or a little smaller.
3. **The sword and the bedroll on his back:** **neither (recommended):** yesterday you had the old
   hero's pack taken off, and the game draws its own blade when he swings, so a sword on his back
   would make two swords in a swing. The cape, scarf, jerkin and bandages stay. Or the sword only,
   or both as in the picture.
4. **The villagers:** **stay people (recommended):** the request is the hero. Or they become
   animal folk too (step C3, about 10 to 20 generations).

## 7. The budget

The balance is 1,620 generations until 2026-12-28. **C1 about 15, at most 30** (v3 tries at 2,
pro tries at 10). **C2 about 35, at most 60** (yesterday's poses cost 32). **C3, if asked, 10 to
20.** About 50 in all without C3, at most 110; a step that would spend half again its estimate
stops and asks (P13).

## 8. Risks

- **A small cat loses detail.** At 22 px the picture's pouches, bandages, gold edge and stripes
  become a pixel or two each; the stripes may read as noise. The stills show it before anything
  is animated.
- **The ears and the tail.** Ears take rows from the head; the tail sweeps out to the side and
  behind. Both stay inside the 32x32 frame (the frame is 32 wide round his middle), but PixelLab's
  animations may draw the tail differently from frame to frame.
- **Words against a picture.** v3 from words may draw a different cat (yesterday a 20 px canvas
  drew another person); pro reads the picture but draws bigger. Hence trying both.
- **The colour session.** If V1 lands while C2 is being fitted, the cat is fitted again onto the
  new palette (the script runs in seconds).
