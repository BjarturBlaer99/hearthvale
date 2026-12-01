# The sword: its look, its reach, a smoother swing (plan)

The user's request, 2026-12-01: "fix how the sword looks like and the range on it and make the
attack animation smoother". Asked two questions, they answered:

- **The look: "The blade is a flat line."** They want a real pixel-art sword (pommel, grip, guard,
  blade) in the cat's paw.
- **The range: "Match the blade."** A blow reaches exactly where the drawn blade reaches: what
  you see is what hits.

## What the user has decided

**2026-12-01, "Approve as recommended":** all eleven decisions of section 8 as recommended. D1
the blade is a picture (F9 overturned for the blade only); D2 the probe's candidates 3 (wood)
and 10 (iron); D3 32 angles; D4 the hit is a sector centred on the grip, as long as the drawn
sword; D5 20 px from grip to point; D6 one length, a grip per attack and facing; D7 the hit live
for the whole stroke, as today; D8 drawn back in the wind-up, an eased sweep to 0.73, resting
after; D9 a smear in whole art pixels, the old trail and ring gone; D10 the body's in-betweens
only on the user's word after step 3; D11 both swords the same length. Step 1 is next, in a
session of its own.

**2026-12-01, step 1 approved:** shown the summary, the stills and the films ("Step 1 as built"),
the user said **"Approve, start step 2"**. Step 2, the reach as the drawn blade, is next, in a
session of its own.

**When the plan was written it built nothing.** It was for the user's review: the findings (section 1), what is
proposed (sections 2 to 4), the steps (section 5), the tests (section 6), the files (section 7),
the decisions to make (section 8, each with a recommendation) and the PixelLab estimate
(section 9). Pictures are in `docs/progress/sword-plan/`; the probe's raw output is in
`art/pixellab/sword-probe/`.

## 1. How it is today, and why it looks wrong

**The blade is drawn in code** (`gameplay/player/sword.gd`, `Sword._draw_blade()`): a dark line 3
px wide with a 1 px line of the blade's colour inside it, and a 2 px crossbar for the hilt. The
wooden sword is tan and the iron sword grey. There is no grip, no point and no shading.

![The slash, filmed today, facing right](sword-plan/before_film_slash_side.png)
![Facing down](sword-plan/before_film_slash_down.png)

*Filmed with `tools/capture.gd ... film`, 0.04 s apart.*

What the films and the code show:

1. **It is drawn at the screen's resolution, not the art's.** The window is 1920x1080 over a
   640x360 game (`canvas_items` stretch), so `draw_line()` lays the blade in screen pixels, three
   to each pixel of the art. A slanted blade steps in finer stairs than the cat beside it, and its
   edges crawl as it turns. The trail and the faint ring at the reach are drawn the same way.
   This is the main reason it reads as "a flat line" that doesn't belong to the picture.
2. **The blade starts at his belt, not his paw.** It is always drawn from `Sword.HAND`, (0, -8)
   from his feet, in every facing and every frame. The paw is somewhere else in most frames: to
   his side facing down, far forward in the lunge, overhead in the heavy blow (picture below:
   magenta is `HAND`, cyan his feet). So the blade comes out of his chest and slides across the
   pose as the frames change under it.

   ![The hero's attack frames, with HAND and his feet marked](sword-plan/hero_attack_frames.png)

3. **The drawn blade is shorter than the hit.** The blade is 0.65 of the reach (18 px from the
   belt at the slash's 28 px), but the hit is a sector of 28 px **from his feet**, and a target
   counts when its own circle (a slime's is 6 px) touches it. So the blow reaches 31 to 39 px
   straight ahead, the blade 10 to 26. Below, the red sector is today's hit, the line today's
   blade, and the circles a slime one and two cells ahead: green is hit, grey missed.

   ![Today's reach against today's blade](sword-plan/before_reach.png)

   Facing down, the blade ends at his feet's row and still hits a slime **two cells** below.
   Facing up, the blade reaches past the first slime, but the second, which the picture seems to
   reach, is missed.
4. **The swing is three held pictures under a blade that turns on its own.** Rebuilt at every
   60 Hz tick from the code's own numbers (a 0.3 s slash is 18 ticks):

   ![The slash today, tick by tick, facing right](sword-plan/before_slash_ticks_side.png)

   - The body shows the wind-up for 3 ticks, the slash for 8 and the follow-through for 7
     (`PlayerAnimator.WINDUP_UNTIL` 0.18, `FOLLOW_FROM` 0.6). During the slash's 8 ticks the body
     doesn't move at all while the blade sweeps half its arc.
   - The blade's angle runs straight from the arc's first edge to its last over the whole
     stroke (`progress` is linear), with no ease. It **already sweeps forward during the
     wind-up**, while the body pulls back, and it is still sweeping in the follow-through, when
     the body has finished.
   - At the end the blade vanishes in one tick and the body jumps to standing.
   - The heavy blow, the spin and the lunge are the same: three pictures (four for the spin), a
     blade from the belt, the lunge's blade drawn from his back.

   `snap_2d_transforms_to_pixel` is on, which is right for the sprites, but `draw_line()`
   geometry isn't snapped by it. Physics and drawing both run at 60 Hz, so the timing of frame
   changes against the motor is not the cause: the swing is choppy because of 1 to 4 above.

**What stays as it is:** the motor's timing (the slash's 0.3 s, the heavy 0.42, the spin 0.5,
the lunge 0.38, the combo and charge windows), when the hit is live (the whole stroke, each
target once), the arcs, damage, knockback, energy, the lunge's 14 px, and that a blow never
passes a wall, a closed door or higher ground (`TerrainQuery.stops_blow`, from his feet).

## 2. The look: a sword drawn as pixel art (D1 to D3)

**Recommended:** the sword is a picture, **PixelLab's**, one for the Wooden Sword and one for the
Iron Sword, drawn pointing up, brought onto the master palette by script like every picture
since the PixelLab art plan, then **turned by script to 32 angles** (one each 11.25°, at the
art's own pixels: scaled up, turned, shrunk back by a majority vote, and each angle cleaned by
hand where the outline broke, P14). The sheet is `gameplay/art/sword.png`: 64 frames of 48x48,
the grip at the middle (24, 24). A `Sprite2D` (`SwordSprite`, beside the HitBox) shows the
nearest angle with the grip on the paw. **It is still a picture, never turned by the engine:** a
turned sprite would show turned pixels, the same fault as today.

**The probe** (one call, 10 generations, 64 candidates; the style pictures were the two sword
icons and the cat, no palette): several read well at the hero's size.

![The 64 candidates](sword-plan/probe_upright_64.png)

The upright ones fit the job best: **3** (wood) and **10** (iron) were tried. On the palette:

![Candidates 3 and 10 on the master palette](sword-plan/probe_picks_on_palette.png)

Turned to 32 angles by script, not yet cleaned by hand (the dark outline thins at some angles,
which the cleaning puts right):

![32 angles of each](sword-plan/probe_32_angles.png)

Both are **22 or 23 px from pommel to point, 20 px from the grip to the point**, about as tall as
he is. The candidate grid has others the user may prefer (9 and 14 wood, 6, 11 and 15 iron; the
diagonal ones, 0, 4, 12, 13, would need turning upright first).

**The blade colour** (`Sword.BLADES`) goes: the picture is the colour. The wooden sword's picture
for `sword`, the iron's for `iron_sword` (`ItemIcons.name_for()`, as today).

**Behind or before him** stays as `Sword.points_up()` says (behind when the blade points up,
away from the viewer). The charge pose (the blade held low and back) shows the angle it points
at, with its glint drawn in whole art pixels.

## 3. The reach: what you see is what hits (D4 to D7)

**Recommended rule (D4):** the hit is the drawn blade. Its sector is centred **on the grip** (the
paw, as drawn in the frame) and its radius is **the sword's length from the grip to the point**,
the same number the picture is measured by. A target counts when its own circle touches it, as
today. The arc stays each attack's (120°, 60°, 360°, 40°), and the wall check stays from his
feet. Since the grip is at his paw, a few rows above his feet, a blade pointing up reaches
further up the screen than one pointing down reaches down. That is what the picture shows.

**Recommended length (D5): 20 px from the grip to the point**, the probe's iron sword as drawn,
and the same for both swords. Below, the blue sector is the hit and the sword is candidate 10.
One cell ahead is hit in every facing. Two cells to the side and two cells down are no longer
hit, because the blade doesn't reach them. Two cells up is now hit, because it does.

![The reach after, the blade and the hit together](sword-plan/after_reach.png)

**Each attack, in numbers.** The furthest a slime's centre may stand straight ahead and still be
hit, in px from his feet (cells in brackets). "Today" is the data's reach from his feet; "after"
is 20 px from the grip, with each pose's grip as estimated from the frames (step 2 measures
them):

| Attack | Arc | Grip (forward, up) from his feet: down / up / side | Facing down: today → after | Up | Side |
|---|---|---|---|---|---|
| **Slash** | 120° | (0, -6) / (0, -10) / (2, -8) | 37 (2.3) → 23 (1.4) | 31 (1.9) → 33 (2.1) | 34 (2.1) → 28 (1.7) |
| **Heavy** | 60° | (0, -3) / (0, -12) / (6, -7): the arm brought down before him | 39 (2.4) → 26 (1.6) | 33 (2.1) → 35 (2.2) | 36 (2.2) → 32 (2.0) |
| **Spin** | 360° | the paw 4 px out along the blade, from (0, -8) | 35 (2.2) → 23 (1.4) | 29 (1.8) → 33 (2.1) | 32 (2.0) → 30 (1.8) |
| **Lunge** | 40° | (0, -2) / (0, -14) / (11, -8): the arm stretched out | 45 (2.8) → 27 (1.7) | 39 (2.4) → 37 (2.3) | 42 (2.6) → 37 (2.3) |

The lunge still carries him 14 px, so it still reaches the furthest. The heavy blow's extra
reach comes from his arm now, not from a number of its own.

**In the data (D6):** `data/rules/attacks.json` keeps each attack's arc, damage, knockback, time,
cost and lunge. Its `reach` becomes **the sword's length from the grip** (20 for all four), and
each attack gains `grip`: `{ "down": [x, y], "up": [x, y], "side": [x, y] }` from his feet, for
the side facing left (mirrored facing right). The spin's grip is the paw's distance out along the
blade. `CombatRules.SWORD_REACH` becomes `SWORD_LENGTH` = 20, the default. **One source:** the
drawing and the hit both read the same grip and length (`SwordReach`, below), so they can't
drift apart. A test holds the picture's tip to that length (section 6).

**Hit timing (D7, recommended: unchanged).** The sector is live for the whole stroke at its full
arc, as today. A target at the arc's far edge is still hit as the stroke begins, before the blade
has swept there. The alternative, a hit only where the blade has passed, would change timing,
which the user didn't ask for.

**What a shorter reach touches:** some puzzles and tests may count on today's two cells. Step 2
checks each crystal switch (three in the dungeons), the Warden's and the Shade's openings, the
training dummy, and every test that strikes something two cells off, and lists what changed. Two
blows that used to reach would now need a step closer.

## 4. Smoother (D8 to D10)

The mock-up below is the same slash, rebuilt offline with candidate 10 turned to 32 angles, held
at `HAND` (step 2 puts it at the measured paw), with D8's motion and D9's smear. The body is
still today's three pictures:

![The slash after, tick by tick, facing right](sword-plan/after_slash_ticks_side.png)
![Facing down](sword-plan/after_slash_ticks_down.png)

**D8, the blade's motion follows the body (recommended):** during the wind-up (the first 0.18)
the blade is drawn **back** 25° behind the arc's first edge, with the body. Through the slash it
sweeps the arc **eased** (fast through the middle, slowing at the end: an ease-out curve), and it
reaches the end at 0.73 of the stroke. Through the follow-through it **rests** at the arc's end,
lowered, until the stroke ends. The heavy blow and the lunge keep their shapes (raised then
brought down; drawn back then thrust) with the same easing; the spin turns at an even speed. Only
the drawing changes: `progress` and the motor's timing are as they were.

**D9, a smear in whole art pixels (recommended):** behind the tip, a crescent of the ground the
point crossed in the last three ticks, from half the blade's length out to its tip. It is drawn
in code on the art's own pixel grid (each point a 1x1 rectangle at whole coordinates, not
`draw_line()` at the screen's resolution), in two colours of the palette (a near-white edge, a
pale blue-grey fill fading behind it), and gone 0.05 s after the blade stops. It replaces today's
trail and the faint ring at the reach: the ring showed where the hit ended, and now the blade
does. The smear is the sword's own. Nothing in the scenery moves.

**D10, more pictures of the body (recommended, its own step, after the user has seen the rest):**
two in-betweens for the slash (early and late, so the body turns with the blade: 5 pictures,
not 3), and the spin's 4 pictures made 8. PixelLab's `animate_character` on the cat, as the
attacks plan's step B did. They go at the end of each row (an older column never moves:
`player_sheet.png` from 41 columns to 47). The heavy blow and the lunge keep their three. With
D8 and D9 in place, the user may find this unneeded. That is why it is a step of its own.

## 5. The steps (each stopped for review, with pictures and films)

1. **The sword's picture (D1 to D3).** Fit the user's two picks onto the palette, turn each to 32
   angles, clean each by hand where needed, and write `gameplay/art/sword.png` (64 frames of
   48x48, the grip at (24, 24)) into `art/sheets.json`, `docs/ASSETS.md` and
   `art/pixellab/prompts.md` (this plan's call and any new one). Show it in play in place of the
   strip, held where the blade is drawn today (`HAND`), **the reach unchanged.** Stop: stills of
   both swords in every facing, and the six sword films.
2. **The reach is the blade (D4 to D6).** Measure each pose's grip from the frames (the paw)
   into `attacks.json`, add `SwordReach` (pure: the grip, the tip, and whether a target is hit),
   and make `Sword` (the HitBox) and `SwordSprite` both read it. Check the puzzles and tests of
   section 3. Stop: the reach pictures (before and after) for every attack and facing, and the
   films with a slime one and two cells off.
3. **Smoother (D8, D9).** The eased motion and the smear; the old trail and ring removed. Stop:
   films at 60 pictures a second (a film option of 1/60 s), before and after.
4. **The body's in-betweens (D10), only on the user's word after step 3.** PixelLab, fitting,
   the animator's new columns. Stop: the films again.

After each: all tests pass, new logic has tests, the work is committed, nothing pushed.

## 6. Tests

- **The reach equals the blade's tip, for every attack and facing** (`tests/core/combat/sword_reach_test.gd`,
  new): for each of the four attacks, the four facings, and angles every 5° across the arc,
  `SwordReach.tip()` lies exactly the radius from the sector's centre. A target whose circle
  reaches 0.5 px inside the tip is hit, and one 0.5 px past it is missed. The centre is the
  grip for that attack and facing, and the side facing mirrors.
- **The picture's tip is where the hit ends** (`tests/art/sword_sheet_test.gd`, new): for each of
  the 64 frames, the furthest opaque pixel from the grip, along the frame's angle, is within 1 px
  of `SWORD_LENGTH` (20). The sheet's size, frames, palette and white flash row are checked like
  every sheet of `gameplay/art/`.
- **One source:** the sprite's position and angle in play equal `SwordReach.grip()` and the
  angle `Sword` hits with, in every attack's pose (an area test, as `tests/world/attacks_test.gd`).
- **Hits in an area:** a slime one cell ahead is hit in every facing. Two cells to the side and
  below it is missed, and two cells above it is hit (D5 as recommended). The lunge reaches its
  2.3 cells.
- **The motor's tests stand as they are:** attack lengths, the combo and charge windows, tired
  strokes, the lunge's carry, energy, the walls. Only the tests that name a reach change
  (`sword_test.gd`'s 26 and 28, `attack_rules_test.gd`'s defaults, `combat_rules_test.gd` where
  it reads `SWORD_REACH`), and only for the numbers.
- **Smoother:** `SwordMotion` (pure) gives the drawn angle by progress: held back in the wind-up,
  the arc's end by 0.73, resting after. The smear's points are whole pixels, between half the
  length and the tip, and none remains 0.05 s after the blade stops.
- **Step 4:** the animator's tests for the new columns, by progress, as for the spin's.

## 7. Files

- New: `gameplay/art/sword.png` (+ `.import` by Godot), `gameplay/art/sword_art.gd` (`SwordArt`:
  the sheet, frame by angle), `gameplay/player/sword_sprite.gd`, `core/combat/sword_reach.gd`,
  `core/combat/sword_motion.gd`, the tests above.
- Changed: `gameplay/player/sword.gd` (the drawing goes to the sprite and the smear; the HitBox
  reads `SwordReach`), `gameplay/combat/hit_box.gd` (an arc's centre may sit off the node:
  the grip), `gameplay/player/player_controller.gd` (the sprite's place and frame each tick),
  `core/combat/combat_rules.gd`, `core/combat/attack_rules.gd`, `data/rules/attacks.json` (and
  its schema in `docs/data/`), `art/sheets.json`, `docs/ASSETS.md`, `art/pixellab/prompts.md`,
  `tools/capture.gd` (a 1/60 s film), `CLAUDE.md` (by the coordinator: the blade is a picture,
  the reach is the blade's), `docs/DECISIONS.md`, `docs/TECH_DESIGN.md` §4.
- Step 4 only: `gameplay/player/player_sheet.png`, `player_animator.gd`, `art/sheets.json`.
- Not touched: the save (nothing in it changes), the motor, the input map, enemies.

## 8. The decisions (recommendations first)

- **D1 The blade becomes a picture.** This overturns the farm look's F9 ("what is drawn in code
  stays drawn") **for the sword's blade only.** The smear and the charge's glint stay drawn in
  code, on the art's pixel grid. *Recommended: yes.*
- **D2 Which pictures.** *Recommended:* the probe's **3** (wood) and **10** (iron), as above.
  Others: pick from the 64 (9 or 14 wood, 6, 11 or 15 iron), or one more call of 10 generations
  for a pair drawn as a pair.
- **D3 How many angles.** *Recommended: 32* (every 11.25°; a slash passes through 11 of them).
  Other: 16 (every 22.5°, half the hand cleaning, visibly steppier).
- **D4 What "match the blade" means.** *Recommended:* the hit is a sector centred on the grip, as
  long as the drawn sword; the target's own circle counts as today; the wall check stays from his
  feet. Other: keep the sector at his feet and draw the sword's tip at its edge. The numbers
  match, but the blade would point at ground it doesn't seem to touch, which is today's fault.
- **D5 How long the sword is.** *Recommended: 20 px from grip to point* (a sword as tall as he
  is): one cell ahead in every facing, two cells up, no longer two cells to the side or down
  (the table in section 3). Others: **26 px** (a sword 29 px long, bigger than he is) keeps two
  cells to the side (34 px) and reaches 29 down; or **16 px** (a short sword) reaches about a
  cell and a quarter, about the reach before the user's word of 2026-11-25.
- **D6 Each attack's reach comes from its pose's grip.** *Recommended:* one length for all four,
  the grip per attack and facing (data), so the heavy blow and the lunge reach further only
  because his arm does. Other: keep a length per attack, so the heavy and the lunge draw a
  longer sword. That doesn't fit a sword that is one picture.
- **D7 When the hit is live.** *Recommended: as today*, the whole arc for the whole stroke.
  Other: only where the blade has swept so far (a change of timing).
- **D8 The blade's motion.** *Recommended:* drawn back in the wind-up, an eased sweep ending at
  0.73 of the stroke, resting through the follow-through. Other: as today, linear over the
  whole stroke.
- **D9 The smear.** *Recommended:* in code, in whole art pixels, three ticks long, two palette
  colours. Today's trail and the ring at the reach go. Others: no smear, or smear pictures from
  PixelLab for each facing (about 10 generations, fixed shapes that follow the angle less well).
- **D10 More body pictures.** *Recommended: as step 4, only if the user still finds the swing
  choppy after step 3.* Two in-betweens for the slash, the spin's four made eight.
- **D11 The wooden and the iron sword are the same length.** *Recommended: yes.* The iron sword
  stays better by its damage (3 to 2) and knockback, not by reach. Other: the iron sword 2 px
  longer.

## 9. PixelLab

- **The probe:** one call, **10 generations**. The balance was 1,449 before and 1,414 after: the
  other 25 were spent by other sessions in the same minutes.

  | # | Tool, mode | Words | Settings | Cost | Result |
  |---|---|---|---|---|---|
  | SW1 | `create_1_direction_object` | description "a short one-handed sword standing straight up, point at the top, pommel at the bottom, centred, the whole sword filling the canvas height, seen flat from the side," + the style sentence; 16 `item_descriptions`: four wooden swords upright, four iron swords upright, a long thin and a short stubby of each, a wooden and an iron at a diagonal, a wooden and an iron from a high angle; the other 48 from the description | top-down, 24 px (the style pictures: the Wooden and Iron Sword icons padded to 24x24, the cat standing and slashing, cropped to 24x24, all in `art/pixellab/sword-probe/style/`), no palette | 10 | object `a5dac5e3-70d4-4ae2-b407-c94886001f43` (left in review), all 64 in `art/pixellab/sword-probe/upright-24/` |

  The scratch scripts that made the pictures above (palette, turning, mock-ups) are in
  `art/pixellab/sword-probe/fit/`; nothing of them is in the game. The call goes into
  `art/pixellab/prompts.md` in step 1, not now, since other sessions write that file.
- **The build:** step 1 **0** (the probe's picks) or **10** (a pair drawn as a pair, D2). Step 4
  **6 to 12** (`animate_character` v3 on the cat, `751b6090-...`: the slash's in-betweens in
  three facings, 3; the spin's eight, 3; one retry of each). **In all: 0 to 22 more**, of the
  1,414 left until 2026-12-28.

## 10. Risks

- **A shorter reach changes play.** Fights and puzzles were tuned at two cells; D5's 20 px gives
  that up to the side and down. Step 2 lists what changed, and the user may choose 26 px instead.
- **Turned pixel art at 32 angles** needs hand cleaning; the probe's untouched turns lose bits of
  outline at some angles. Budget: up to an hour of cleaning in step 1, or 16 angles (D3).
- **The grips are measured from frames PixelLab drew,** whose paws aren't always clear (the up
  row's slash holds the paw low at his left). Where a frame has no clear paw, step 2 picks the
  nearest believable point and says so.
- **The ending of the stroke** still drops the sword in one tick when the stroke ends, as today.
  With D8 the blade rests at the arc's end first, so it reads as lowered and put away, not
  snapped off. If it still jars, a sheathing picture is a later question, not this plan.

## Step 1 as built (2026-12-01): the sword's picture

**What was built.** The blade is a picture now, PixelLab's, and nothing of play changed.

- **The sheet,** `gameplay/art/sword.png`: the probe's candidate 3 (the Wooden Sword) and 10 (the
  Iron Sword), brought onto the master palette (its first 175 colours: the lava cavern's 12 are not
  needed), each turned by script to 32 angles (every 11.25°, angle 0 pointing right, clockwise) at
  the art's own pixels, and cleaned by script. 64 frames of 48x48, wood then iron, the grip at (24,
  24), and the white flash row. Both swords are 23 px from pommel to point and **20 px from the grip
  to the point** at every angle (19.7 to 20.4 measured; D5, D11), with no redrawing: in both
  pictures the grip is the pixel 20 below the point, two rows above the sword's foot.
- **The turn** (`art/pixellab/sword-probe/fit/sword_sheet.py`, an improvement on the probe's mock):
  Scale2x three times (so the outline's diagonals stay one pixel wide), turned about the grip
  pixel's centre, each pixel a vote of the 6x6 samples in it; the four square angles are turned
  exactly. **The cleaning, by script (P14), no hand edits:** pinholes filled with their darkest
  side, lone specks taken off, and every pixel on the shape's edge made the outline where the turn
  had left a blade's colour there (1 to 4 pixels an angle). A lost point would be put back 20 px
  out; none was lost.
- **In play:** `SwordArt` (`gameplay/art/sword_art.gd`: the sheet, `frame_of(picture, angle)`,
  `angle_index()`, `LENGTH` 20) and `SwordSprite` (`gameplay/player/sword_sprite.gd`), a `Sprite2D`
  made by the hero's controller beside the `Sword` HitBox, always just after it in his children.
  Each tick it shows the frame nearest the blade's angle, its grip where the blade was drawn from
  (`Sword.blade_pose()`: `HAND`, over his head in the heavy blow's raise, a little back in the
  lunge's wind-up), the weapon's own sword (`Sword.picture`, from `ItemIcons.name_for()`), and goes
  behind him with the Sword when `points_up()` says so. `Sword` no longer draws the blade strip:
  it keeps the trail, the faint ring at the reach and the charge's glint (now at the picture's
  point). `BLADES` and `blade` stay (a test reads the colour).
- **Unchanged:** the reach, the arcs, the hit, the timing, collisions (step 2 does the reach).

**Tests.** `tests/art/sword_sheet_test.gd`: the sheet's frames in order, the angle chosen, every
frame in the master palette with its grip painted, and each frame's point 20 px from the grip
along its angle, within 1 px (the plan's section 6). `tests/world/sword_sprite_test.gd`: in the
training yard, every tick of the slash, the heavy blow, the spin and the lunge in all four
facings, and the charge: the frame nearest the blade's angle, the grip where the blade is drawn
from, behind him exactly when the blade points up, put away when the stroke ends; the iron
sword's frames for the iron sword; the reach and arc the Sword's. `art_sheets_test.gd` counts 32
sheets. The sword and attack tests pass unchanged.

**Pictures** (`docs/progress/sword-plan/step-1/`):

- Both swords at all 32 angles, enlarged (wood above, iron below):
  ![32 angles of each](sword-plan/step-1/sword_angles.png)
- The hero holding each in every facing and attack, a row a facing (down, up, left, right), caught
  in the game's window as the stroke goes (`sword_stills.gd`; the spin's first two pictures are the
  charge, held back and charged):
  ![Wooden Sword, slash](sword-plan/step-1/hold_wood_slash.png)
  ![Iron Sword, slash](sword-plan/step-1/hold_iron_slash.png)
  The heavy blow, the spin and the lunge: `hold_wood_heavy.png`, `hold_wood_spin.png`,
  `hold_wood_lunge.png`, `hold_iron_heavy.png`, `hold_iron_spin.png`, `hold_iron_lunge.png`.
- The six sword films, before (the last commit's code) above and after below, 0.04 s apart:
  ![The slash facing right](sword-plan/step-1/compare_sword_reach_side.png)
  The others: `compare_sword_reach_down.png`, `compare_sword_reach_up.png`,
  `compare_sword_heavy_side.png`, `compare_sword_spin.png`, `compare_sword_lunge_side.png`.

**What fits badly** (most for steps 2 and 3, as planned):

1. **The hilt is at his belt, not his paw** (`HAND`, as the strip was drawn), so the guard sits on
   his chest and slides across the pose as the frames change. Step 2 lays it at each pose's paw.
2. **It is big beside him:** 23 px, as tall as he is (D5). Facing aside, the slash's first angles
   cover his front.
3. **The heavy blow's raised sword is drawn full length** where the strip was foreshortened to 0.7,
   and facing aside it is over his face for the raise; the lunge's wind-up sword was drawn at 0.55
   and is now whole for its 0.06 s. Facing up, the lunge's sword is behind him and mostly hidden.
4. **The trail and the ring are still drawn at the screen's resolution** (step 3 replaces them).
5. **The Wooden Sword on tilled soil:** its tan blade is near the earth's colours and reads less
   well there than on grass.
6. **The Wooden Sword's guard** has PixelLab's dark reds in it, which read as a speck or two at some
   angles.

Seen in stills and films, not played by hand. No generations spent.
