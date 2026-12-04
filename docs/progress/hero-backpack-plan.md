# The hero's backpack, and clothes that hold still (plan)

The user's request, 2026-12-04: "fix the animation of the hero why is something moving at the front
of him make him have a backpack and no moving animation of his clothes".

**What it asks:** (1) what moves at his front stops moving; (2) his clothes don't animate: the cape
and the scarf keep their shape in every frame, and only his legs, arms, tail, ears and blink move;
(3) a backpack on his back, seen from behind and the side, its straps from the front. He stays the
same cat (`cat-hero-plan.md`), the same size, in the same 32x32 frames, his feet at
`PlayerAnimator.FEET` (16, 24), his soles on row 23. **Art never changes play:** no timing, hit,
collision, reach or `HOLD_OFFSET` changes; the sheet keeps its 41 columns and three rows
(`art/sheets.json`), so no code should need to change.

This plan builds nothing in the game. A small trial (21 generations, `art/pixellab/prompts.md`,
"The hero's backpack, a trial") is shown in `docs/progress/hero-backpack/`.

## 1. What moves now

`hero-backpack/what-moves.png`: his idle, then each walk and run frame, with the cloth (the cape's
blues and gold edge, the scarf's reds) that is not where the idle has it painted **magenta** and the
cloth that has gone **cyan**.

- **From the front (the thing at his front):** the cape's two gold-edged front panels hang at his
  sides and **swing out and back with every step** (walk 3 to 5 flare widest), and the scarf
  changes shape with them. In the run a panel swings across his body. 6 to 26 pixels of cloth change
  per frame, of 28.
- **From behind:** the cape's hem widens and narrows (walk 2 and 5 most, about 25 pixels), and in
  the run it flares into a bell.
- **From the side:** the cape flaps behind him; in the run it is redrawn in every frame (20 to 31
  of its 40 pixels gone each frame), the clip that was weakest from the start.
- **Standing** (idle, blink, breathe) nothing of his clothes moves: the blink and the breath are made
  by script from the idle.
- **The poses** (the swing, the heavy blow, the spin, the lunge, the tools, the shield, the bow) each
  draw the cape their own way; they show for a tenth to half a second each.

Why: PixelLab draws every frame of a clip anew from words, and its walk and run let a cape swing.
**Asking it in words to keep the cape still is not enough:** the trial's walk (K3) and run (K4) were
asked exactly that, and the cape still flares (`walk.png`, `run.png`: the raw clips before the
script). Stillness has to be made by script, whatever draws him.

## 2. Three ways

### Way A: draw him again from a backpack state

PixelLab's `create_character_state` makes the same cat wearing a backpack (the trial's K2,
`9beb82f1-...`, 10 generations: a clear pack from behind and the side, the same face, fur and
colours). Every clip he has is then made again on it with the same words (C5 to C17 and S1 to S7),
fitted by a script made again from `fit_cat.py` (which is not in the project or the notes: lost
with its session), and the cape and scarf held still by script.

- **Cost:** about 47 generations for the clips (C5 to C17 were 29; S1 to S5 and S7 are 18), and 10
  to 15 for poses tried again, as the side swing, chop and run were: **about 60**, with the 15
  already spent.
- **Touches:** all 123 frames (115 pictures: the spin's 4 are the same in every row), every pose
  drawn anew.
- **For:** the pack is drawn by PixelLab in every pose, turning with him through the spin and the
  swings.
- **Against:** every pose you approved and played ("he feels right", "it felt good") comes back
  different, and some will need asking again; the most work and the most generations.

### Way B: his own frames, the cloth held and the pack laid by script

His 123 frames stay. A script holds the cape and scarf to his idle (moved only as far as his head
moves, so they bob with him), lays his body and limbs over it and outlines it again; then lays the
pack, cut once from the backpack state (the pixels where K2 differs from his own rotations), at its
place, following his head.

- **Cost:** the state, 10 (spent). Nothing more for the walk and the standing frames.
- **Touches:** all 123 frames by script; nothing redrawn.
- **For:** the cheapest, and every approved pose and his walk stay as you know them.
- **Against:** **the run fails** from the front and the side (`run.png`, Way B rows): he leans and
  the old run is too jumbled for the cape to be held onto it, even held to a run frame of its own.
  The pack is one picture laid on, so where an arm reaches back over his back (the bow's draw, the
  slash's wind-up from the side) it lies over the arm unless masked. **The spin's four frames**
  (the same in every row) need the pack chosen by the way each faces (`poses-way-b.png`: today it is
  laid by the row, so the back's pack lands on his front).

### Way C, the mix (recommended)

Way B for everything but the run, and the run drawn again on the backpack state (as K4, in its
three directions), held still by script to its first frame. From behind, Way B's run holds well and
may be kept; the plan asks for north too so you can pick.

- **Cost:** 1 more (K4's north), and 3 to 6 if a run is asked again: **about 5 more, 26 to 30 in
  all** with the trial's 21.
- **Touches:** by script all 123 frames; redrawn 18 (the run's six in three rows).
- **For:** your walk and poses stay; the run, the one clip that can't be saved, becomes cleaner
  than it ever was (`run.png`, Way C rows: from the side a readable cat with a steady cape and pack).
- **Against:** the run's cat is drawn from the backpack state, so its fur is a shade cooler until
  held to his own colours (as `fit_cat.py` did for C6's royal blue), and its pack is PixelLab's
  drawing while the rest wear the laid one (the same pack, cut from the same state).

**The trial's walk from Way A** (K3, fitted and held: the "Way C" rows of `walk.png`) is there to
compare with your own walk held (Way B rows): the mix keeps yours.

## 3. What the trial shows (`docs/progress/hero-backpack/`)

- `stills.png`: standing, front, back and side, today and the two ways, at 1x, 3x (as on a 1080p
  screen) and 8x, on the game's grass.
- `walk.png` and `run.png`: each cycle, today and both ways, every facing, enlarged.
- `walk.gif` and `run.gif`: the same moving, the three side by side at 4x. **The stillness is
  easiest to judge here.**
- `poses-way-b.png`: the pack laid on his other 26 poses.
- `what-moves.png`: section 1.

**Said plainly:** from the front **the straps hardly show** in either way (brown on his brown
jerkin); in Way B's front walk a few black outline stubs are left where the old flaps met his
arms; the trial's scripts are quick and would be tidied in the build (by script, and by hand where
needed, P14); the stills are not laid into a capture shot of the village (no game window was run).

## 4. The steps (once you choose)

1. **The run** (Way C): K4's north, then the three directions fitted. Stop only if a direction
   comes out wrong.
2. **The sheet:** every frame through the script: cloth held, pack laid (the spin by facing),
   colours held to his own and onto the master palette (a new colour only if the pack needs one,
   after a comment line), the stubs cleaned, his feet on (16, 24). One PNG changes,
   `gameplay/player/player_sheet.png` (and its `.gpl`).
3. **Checks:** all tests (the art tests hold the sheet's size, frames, feet, soles and palette);
   before-and-after capture shots and films of the walk, the run, the swing and the tools;
   `docs/ASSETS.md`'s hero line, `prompts.md`, `LOG.md`. Commit, stop for your review.

No save, rule or code change is expected. `held_tools.png` is untouched (his paws don't move). Not
played by hand until you play it.

## 5. Questions for you

1. **Which way?** **The mix, Way C (recommended):** your walk and poses kept with the cape held and
   the pack laid, the run drawn again, about 5 more generations. Or Way B only (the old run kept,
   its cape held as well as it can be: it will still look jumbled from the side). Or Way A,
   everything drawn again (about 45 more, every pose new).
2. **The cape:** **keep it, held still (recommended)**, as you have it now. Or shorter, as the
   backpack state drew it (it hangs to his waist from behind). Or no cape at all, the pack alone
   (nothing left that could swing).
3. **The straps from the front:** **a shade lighter than his jerkin, by script, so they read at the
   game's size (recommended).** Or as PixelLab drew them (hardly seen).
4. **The poses** (sword, tools, shield, bow; a tenth to half a second each): **hold the cape in the
   shield and the bow (poses he holds) and let it follow his body in the quick strokes
   (recommended),** since a swing with a stiff cape can look pasted on. Or hold it in every frame.

## 6. The budget

The balance is 1,360 generations until 2026-12-28 (1,381 before the trial). The trial spent 21.
**Way C about 5 more (at most 10); Way B none; Way A about 45 more (at most 60).** A step that would
spend half again its estimate stops and asks.

## 7. Risks

- **The script's limits:** where an arm or paw crosses the cape, the held cape and the frame's own
  arm must be told apart by colour; his bandaged forearms are cream and his paws white, which the
  cape never is, so this holds for the walk, but a pose may need a hand edit.
- **The pack over an arm** in a few side poses: masked by the frame's own arm where the arm is in
  front, or by hand.
- **The spin:** four frames, four facings, each chosen by hand once.
- **The equipment layer** (K1) is worn by the cat on PixelLab's website and grew his canvas to 44x44
  there; his clips and the game's sheet are untouched. It is free to take off.
- **The other sessions:** this plan touches only `player_sheet.png` and its `.gpl` when built, and
  `prompts.md`, `ASSETS.md` and `LOG.md` by appending. `CLAUDE.md`'s hero lines are the
  coordinator's to change.
