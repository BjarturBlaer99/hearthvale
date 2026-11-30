# Three attacks, a shield and the bow drawn (plan)

The user's request, 2026-11-29: "add more attack animations and add 3 different attacks also also a
block with a shield and a real animation for using the bow".

**The goal:** the hero (the user's tabby cat) has three new ways to use his sword, each with poses
of its own; he can raise a shield and block; and the bow is drawn and loosed in every facing, not
shown with the sword's swing as it is today. Unlike the art passes, **this plan changes play**:
the attacks, the block and (if the user says so) when an arrow leaves the bow. Every number is in
data (`data/rules/`), read by pure, unit-tested rules, and none of them is settled until the user
approves it.

## What the user has decided

**2026-11-29, asked the six questions of section 7, all six as recommended:**

- **A1 "Heavy, spin, lunge":** the slash stays; a heavy blow pressed again as it follows through, a
  spin charged by holding and let go, a lunge from a sprint, with the numbers of section 2.
- **S1 "Training yard":** a Wooden Shield lies beside the Wooden Sword (flag `took_wooden_shield`).
- **K1 "Hold F":** F, or a pad's left trigger; the mouse's two buttons stay as they are.
- **B1 "Stand, stop it":** he stands while blocking, the keys turn him; a hit from the front costs
  no hearts and no drain, a quarter of the push, 2 energy; from the side or behind it lands.
- **W1 "At the loose":** the arrow leaves 0.15 s into the shot, which still lasts 0.45 s; a hit
  during the draw spoils it and spends nothing.
- **P1 "In his own frames":** PixelLab draws the bow and the shield in his new poses.

**2026-11-29, "Start step A".** Step A is built (section 8). Shown the summary and the six films
before and after, the user said **"Approve, start B"**. Step B is built (section 9); shown the
summary, the new poses and the films, the user said **"Approve, start C"**. Step C is built
(section 10); shown the summary, the block's poses, the icon and the films, the user said
**"Approve, start D"**. Step D is built (section 11); shown the summary, the bow's poses and the films, the user said
**"Approve the plan"** (2026-11-30). The plan is finished. Nothing of it has been played by hand.

## 1. How it is today

- **One attack.** Space (or the left click with the sword in hand) swings the best sword held
  (`PlayerController.swing()`, on the press). The motor's `attack` state stands him still for the
  sword's `cooldown` (0.3 s; 1.3 times as long under 25 energy). The `Sword` HitBox is a 120° arc,
  28 px from his feet (`CombatRules.SWORD_REACH`), live for the whole swing, hitting each target
  once; a blow never passes a wall, a closed door or higher ground (`clear_between`). Damage and
  knockback are the sword's data (Wooden Sword 2 and 40, Iron Sword 3 and 44). A swing costs 0.5
  energy (`energy.json`), a tenth less a level of Combat. The blade is drawn in code (`Sword._draw`)
  from `Sword.HAND`, his belt.
- **His pictures:** `gameplay/player/player_sheet.png`, 25 columns of 32x32 in three rows (down,
  up, side facing left), feet at (16, 24). A swing shows windup, slash and follow by its progress
  (`PlayerAnimator.WINDUP_UNTIL` 0.18, `FOLLOW_FROM` 0.6).
- **No shield, no block.** A hit that touches his HurtBox costs its damage (half a heart, a whole
  heart in the crypt or from a boss), pushes him back and leaves him invincible for 1 s; a Bogwisp
  also takes 15 energy.
- **The bow** (found in the Old Keep; `weapon_ranged`, damage 2, knockback 24, cooldown 0.45, speed
  180) is used from the item bar or Q: the arrow leaves **at the press** (`AreaController._shoot`)
  and the motor's `attack` state stands him still for 0.45 s. **He shows the sword's swing frames
  with no blade:** the bow has no pose of its own. With no arrows the left click gives the sword
  back (`GameState.is_out_of_ammo()`).
- **Keys:** WASD move, Shift sprint, Space / J the sword, Q / K the item, Tab the menu, B build,
  Esc pause, 1 to 9 and the wheel the item bar; left click uses what is in hand, right click
  interacts. **Free:** E, F, R, C, Ctrl, the middle mouse button, a pad's triggers.

## 2. The three attacks (question 1)

**Recommended (A1): the slash stays as it is, and three new attacks come out of it**, each chosen by
how the button is used, so the left click and Space do all of them and no key is added:

| Attack | How | Arc | Reach | Damage | Knockback | Time | Energy |
|---|---|---|---|---|---|---|---|
| **Slash** (today's) | a press | 120° | 28 px | the sword's | the sword's | the sword's (0.3 s) | 0.5 |
| **Heavy blow** | press again while the slash follows through (from 0.6 of it until 0.15 s after it ends) | 60° straight ahead | 30 px | the sword's + 1 | x1.5 | 0.42 s | 1.0 |
| **Spin** | keep the button held after a slash; at 0.6 s more he is charged (a pose and a glint), let go to spin | 360° | 26 px | the sword's | 48 | 0.5 s | 2.0 |
| **Lunge** | press while sprinting | 40° | 36 px | the sword's + 1 | 56 | 0.38 s | 1.5 |

- The heavy blow is an overhead chop: slow and narrow, for a single foe. The spin clears what
  surrounds him (grass, slimes, bats). The lunge carries him 14 px the way he runs, through the
  terrain rules (it stops at a wall and may drop off a ledge, as walking does), and reaches the
  furthest.
- **Charging:** while he holds the charge he stands still and the keys only turn him (simplest
  for the art: one pose a facing). Let go before he is charged, and nothing happens. A hit ends the
  charge.
- **As today, for all four:** the HitBox is live for the whole stroke and hits each target once;
  nothing passes a wall; tired (under 25) each stroke lasts 1.3 times as long; Combat eases each
  cost by a tenth a level; every attack is a `sword` blow, so crystal switches, the dummy, grass and
  pots take them as they take a slash, wood is only knocked (the axe's), and the bosses keep their
  rules (the Warden is hurt only when stunned, the Shade only when bound).
- **The blade stays drawn in code** (`Sword`), with a shape for each: the heavy blow brought down
  from over his head, the spin a full circle with its trail, the lunge straight out.

**Other ways (the user's call):**

- **A2, a three-blow combo:** slash, a backhand slash the other way, then an overhead finisher, each
  pressed in time while the last follows through. Simple to learn; the three are close to each other.
- **A3, three in all:** tap for the slash, hold for the spin, sprint for the lunge; no heavy blow.

**In code:** `data/rules/attacks.json` (each attack's arc, reach, damage added, knockback, time,
blow, energy, lunge, and the combo and charge windows); `AttackRules` (`core/combat/`, pure) reads
it and says which attack a press, a hold, a release or a sprint makes, and each attack's numbers
for a given sword; `AttackInput` (pure) follows the button's presses and holds over time, so the
choice is tested without a window. The motor's `attack` state carries which attack and the lunge;
`Sword` takes its arc and reach per attack; `energy.json` gains `heavy`, `spin` and `lunge`, and
the Combat skill eases them (`skills.json`'s `eases`). Unit tests for all of it.

## 3. The shield and the block (questions 2, 3 and 4)

**Where it comes from (recommended S1):** a **Wooden Shield** lies in Hearthvale's training yard
beside the Wooden Sword, a pickup with its flag (`took_wooden_shield`); an older save finds it lying
there. Others: Tilda sells it (40 coins), or the workbench's "Make" tab makes it (8 wood and a copper
bar, known once a copper bar is found).

- **It is carried, like the Lantern:** a new item type `shield`, never on the item bar, shown in the
  Tab menu's Pack. One shield in the game. **The save needs no new version:** an item in the pack
  is the format as it is; the item schema and `DataRegistry` learn the type.

**The key (recommended K1): hold F, or a pad's left trigger.** The left click stays "use what is in
hand" and the right click "interact". Others: hold the right click where there is nothing to talk
to or use (it still interacts first: this bends the user's rule of 2026-11-13), or hold the middle
mouse button.

**What a block does (recommended B1):**

- While held he **stands still** (the keys turn him, four ways), and can't swing, shoot, use an
  item or sprint. Raising it is at once and costs nothing.
- **A hit from the front** (its source inside the 120° he faces, measured from his feet as the
  sword is): no hearts lost, no energy drained by a Bogwisp, a quarter of the push, 0.3 s in which
  he can't be hit again (so a slime pressing on the shield isn't a blow a frame), a clink and a
  spark. **Each blow blocked costs 2 energy** (Combat eases it). An arrow from the front stops on
  the shield. A boss's blow is blocked like any other.
- **From the side or behind** the hit lands as today.
- Others: he walks at half speed while blocking (three more clips, a walk with the shield up), or a
  block halves a blow instead of stopping it.

**In code:** `data/rules/shield.json` (the arc, the push kept, the guard time, the energy a blow);
`BlockRules` (`core/combat/`, pure: whether a hit from a source is blocked, and what is left of it);
the input action `block` (`tools/setup_input_map.gd`); a `block` state in the motor (standing,
turning); `PlayerController._on_hit_taken` asks the rules first. Unit tests, and an area test with a
slime, an archer's arrow and a Bogwisp from the front and from behind.

## 4. The bow drawn and loosed (question 5)

**Recommended (W1): the arrow leaves at the loose.** A press raises the bow and draws (0.15 s), the
arrow flies at 0.15 s, and he lowers the bow for the rest of the bow's 0.45 s: **the shot as a whole
lasts as long as today, but the arrow leaves 0.15 s later.** The arrow and its energy are spent at
the loose; a hit during the draw spoils the shot and spends nothing. (Tests that look for the arrow
at once after `use_item()` step the motor to the loose first.)

**Others:**

- **W2, hold to draw:** the bow is drawn while the button is held and loosed when it is let go; a
  full draw (0.5 s) flies faster and hits for 3. A new way to play the bow.
- **W3, art only:** the arrow leaves at the press, as now; the pictures show the bow at full draw,
  then the loose. Nothing in play changes, but the draw is seen after the arrow has gone.

Three poses a facing: **draw** (the bow raised, the string pulled), **full draw**, **loose** (the
string let go, the arm following). By the stroke's progress, as the swing's are.

## 5. The art (question 6)

- **The cat's frames are made as his 75 were:** `animate_character` v3 on his PixelLab character
  `751b6090-84c7-41a0-bc71-64b8cfddc23f` (south, north, west; no palette in the call; words in the
  style of C9 and C15), and fitted by a copy of the cat's script (`fit_cat.py`, extended in this
  plan's own notes folder): each frame held to his own colours, brightened as the world was (the
  vibrant remap), stood on his soles (row 23, column 16), the blade PixelLab draws taken off, the
  tail's tip cut from behind, and the back and side views shortened so his ears fit. Every call is
  logged in `art/pixellab/prompts.md`; the raw output goes under `art/pixellab/attacks/`.
- **New columns go at the end of each row, in this order (16), so no frame moves:**

| Columns | Poses | Step |
|---|---|---|
| 25 to 27 | heavy raise, heavy blow, heavy follow | B |
| 28 | charge (the sword held back, ready) | B |
| 29 to 32 | spin 1 to 4 (one clip turning, the same frames started at each row's facing) | B |
| 33 to 35 | lunge back, lunge, lunge recover | B |
| 36, 37 | block, block hit (the shield jolted) | C |
| 38 to 40 | bow draw, bow full draw, bow loose | D |

  The sheet grows from 25 to 41 columns (800 to 1,312 px wide); `PlayerAnimator`, `art/sheets.json`
  and `tests/art/` are told. His feet, his size, his collisions and every old frame stay.
- **The bow and the shield (recommended P1): drawn by PixelLab in his own frames.** They are seen
  only in those poses, and there is one bow and one shield, so nothing needs to change with the item
  (the blade is in code because there are two swords and its length is the reach). A few colours of
  wood and iron may join the master palette after a comment line (`# attacks:`). Others: a held
  sheet laid at his paws by script, as the tools are (`held_tools.png`, at its end), or drawn in
  code as the blade is.
- **The shield's icon** (for the Pack and a pickup) is a new picture at the end of `items.png`, made
  as phase C's icons were.
- **Generations:** a v3 clip of 32 px costs 1 a direction, so a pose in three facings is 3. About
  16 first tries (heavy 3, charge 3, spin 1, lunge 3, block 3, bow 3) and the shield's icon (2 to
  4); with retries, **30 to 60 of the 1,545 left this month.**

## 6. The steps, each built, tested, committed and stopped for review

Each step ends with all tests passing, new logic tested, the work committed, and before-and-after
capture shots and films (`tools/capture.gd`: new shots after 224, and films of each stroke). Push or
merge only when the user says.

- **A, the attacks in play:** the rules, the data, the input, the motor, the blade's shapes, the
  energy. Until B, the new attacks show frames he has (the heavy blow his raise and strike, the spin
  his slash turning through the four facings, the lunge his windup and slash). A playtest scenario
  to try them (`tools/playtest.gd -- attacks`, the training yard with the dummy and slimes nearby).
- **B, the attacks' poses:** 11 columns, the PixelLab clips and the fitting. Pictures only.
- **C, the shield:** the item, its place, its icon, the key, the block's rules and state, and its two
  poses.
- **D, the bow:** the draw and the loose (its timing if W1 or W2), and its three poses.

**What changes with it:** `docs/GDD.md` §5 (the actions' energy, the keys, the weapons' table),
`docs/TECH_DESIGN.md` §4 and §14, `docs/DECISIONS.md`, and CLAUDE.md's lines on the hero (his 25
columns, the swing, the bow, the mouse). Tests that count his columns, time a swing or look for the
arrow at once carry the new numbers.

**Shared files:** another session ("Outdoor villagers walk around") may be editing
`art/sheets.json`, `art/pixellab/prompts.md`, tests and docs in this folder. Before writing one,
check `git status` and `git log`, never overwrite another session's uncommitted changes, and commit
only this plan's files.

## 7. The questions for the user

1. The three attacks: A1 (slash plus heavy blow, spin and lunge, with the numbers of section 2),
   A2 (a three-blow combo) or A3 (three in all).
2. Where the shield comes from: the training yard, Tilda, or the workbench.
3. The block's key: F (and a pad's left trigger), the right click where there is nothing to
   interact with, or the middle mouse button.
4. What a block does: B1 (standing, from the front, stops the blow for 2 energy), walking at half
   speed, or halving a blow.
5. The bow: W1 (the arrow at the loose, 0.15 s later), W2 (hold to draw), W3 (art only).
6. The bow and shield's pictures: in his frames, a held sheet, or in code.

## 8. Step A as built (2026-11-29)

**What is in play:** the four attacks of section 2, with its numbers, from `data/rules/attacks.json`
(new, checked on load), read by `AttackRules` (`core/combat/`, pure). `AttackInput` (pure) follows
the sword's button over time: a press, a press again as a slash follows through (queued until it
ends) or within 0.15 s after it, the button held through a slash (a charge as it ends, a spin when
let go once charged), and a press while sprinting. `PlayerController.swing()` is the press (Space,
and the area's left click, call it as before); `_follow_attacks()` steps `AttackInput` after the
motor each physics frame. The motor's `attack` state knows which attack it is (`attack_kind()`) and
carries a lunge through the terrain rules; a new `charge` state stands him and lets the keys turn
him. `energy.json` gains `heavy` 1, `spin` 2, `lunge` 1.5, and Combat eases them (`skills.json`).
The `Sword` HitBox takes each attack's arc and reach; the blade is drawn in code for each (raised
and brought down, round him once, thrust out, held back with a glint while charged) and behind him
when it points up.

**Pictures until step B** (`PlayerAnimator.STAND_INS`): the heavy blow his raise and strike, the
lunge the swing's wind-up, slash and follow, the charge the wind-up, and the spin the slash turning
through the four facings from his own (`SPIN_TURN`).

**Chosen in building** (in `docs/DECISIONS.md`): only a slash leads on (no heavy after a heavy, a
lunge or a spin); "held" is Space or the left click; a press made in code never charges; a lunge
wants him running; a charge ends with nothing if he is stopped or hit; no new sound.

**Tests:** `tests/core/combat/attack_rules_test.gd` (8), `attack_input_test.gd` (12),
`tests/world/attacks_test.gd` (9, played through the hero's own physics step with the buttons held),
`tests/gameplay/sword_test.gd` (2), and new cases in `player_motor_test.gd` (3) and
`player_animator_test.gd` (2); `skills_test.gd` names the three new costs. No old test changed its
numbers: the old tests step the motor alone, where no combo runs.

**To try it:** `godot --path . -s res://tools/playtest.gd -- attacks` (the training yard, two cells
west of the dummy, with the Wooden Sword). Films: `tools/capture.gd -- <dir> film sword_heavy_down
sword_heavy_side sword_spin sword_spin_up sword_lunge_side sword_lunge_up` (pressed as a player
would, so the same films on the commit before show what those presses did then: two slashes or
one, and a slash standing).

**Fits badly, for step B:** the stand-in frames (the heavy blow's raise is both paws clasped over
his head, the tool's; the spin jumps between four facings); the heavy blow's blade, brought down
toward the viewer, reads as a stick held out below him when he faces down.

## 9. Step B as built (2026-11-29)

**His own poses for the three attacks:** eleven columns at the end of each row of
`gameplay/player/player_sheet.png` (now 36 columns, 1,152 px wide): heavy raise, heavy blow, heavy
follow, charge, spin 1 to 4, lunge back, lunge, lunge recover. Four PixelLab clips on the cat
(`art/pixellab/prompts.md`, S1 to S4: v3 for the heavy blow, the charge and the lunge in three
facings, skeleton-v3's `spin_once` for the spin), 12 generations (balance 1,533), fitted by
`fit_attacks.py` (the cat's script's own steps; in the notes folder `attacks/fit/`). The first 25
columns are as they were, pixel for pixel; no colour joined the palette.

**One change from section 5's table:** the spin is **four frames, the same in every row**, one
clip seen from the front turning once (front, turned left, back, turned right), mirrored so he
turns the way the blade does. `PlayerAnimator` starts the turn at the frame that faces his way
(down 0, left 1, up 2, right 3) and shows the front row's frames (`spin_step()`), so every facing,
right included, turns the same way as the blade. The stand-ins of step A are gone
(`STAND_INS`, `SPIN_TURN`); the heavy blow follows through from 0.75 (`HEAVY_FOLLOW_FROM`).

**Fits badly:** the heavy blow from behind (up) hardly moves his arm (the cape flares; the blade
in code carries the blow); from the front the lunge's paw out toward the viewer reads as a crouch;
the spin's turned-away frame still shows a little of his face's side.

**Tests:** `player_animator_test.gd` names the new columns and checks the heavy blow's, the
lunge's, the charge's and the spin's frames from every facing; `art_sheets_test.gd` names four of
them; the sheet tests check every new frame is painted and stands on his feet. Films before
(step A's stand-ins) and after: `tools/capture.gd -- <dir> film sword_heavy_down sword_heavy_side
sword_spin sword_spin_up sword_lunge_side sword_lunge_up`.

## 10. Step C as built (2026-11-29)

**The Wooden Shield** (`wooden_shield`, a new item type `shield`, carried as the Lantern is, never
on the item bar, in the Tab menu's Pack) lies in the training yard beside the Wooden Sword at
(5, 29), an `ItemPickup` with the flag `took_wooden_shield`; an older save finds it lying there.
Picked up, it says "You pick up the Wooden Shield. Hold F to raise it." (an item's data may name
its `taken_words`). **The save is as it was** (an item in the pack).

**The block:** the action `block`, F or a pad's left trigger (`tools/setup_input_map.gd`). While he
holds it, carries a shield and is free to act and on his feet, the motor's `block` state stands
him and the keys turn him four ways; he can't swing, shoot or use an item (`use_item()` refuses).
A blow whose source is inside the 120 degrees he faces (`BlockRules`, `data/rules/shield.json`,
checked on load) is taken on the shield (`PlayerMotor.take_blocked()`): no hearts, no energy
drained (a Bogwisp's), a quarter of its push (the shield stays up), 0.3 s in which no blow lands
(`guard_left`; he doesn't blink), a clink and a spark, and 2 energy (`energy.json`'s `block`,
eased by Combat). An arrow from the front stops on it. From the side or behind a blow lands as
before. Let go, the shield comes down.

**Pictures:** two columns at the end of each row of the hero's sheet (38 now): `block` and
`block_hit` (shown for 0.2 s after a blow is stopped), PixelLab's clip with the shield in his
paws (`prompts.md` S5; from behind only its edge shows, and the jolt is that frame a row lower);
the shield's icon at the end of `items.png` (S6, candidate 0 of 64). 13 generations (balance
1,520). The first 36 columns and the first 80 icons are as they were.

**Tests:** `tests/core/combat/block_rules_test.gd` (4), two motor cases, `tests/world/shield_test.gd`
(7: the pickup and its words; an arrow from the front and from behind; a Bogwisp's touch from the
front pushes a quarter as far and drains nothing, unguarded it costs hearts and 15; no walking,
swinging or bombs with it up; no shield, no block), `tests/art/shield_art_test.gd` (2); the
registry's item list, the axe icons' place ("the three after the cow") and the skills' list of
costs carry the shield. Films before (the same keys and arrow on the commit before) and after:
`tools/capture.gd -- <dir> film shield_block_side shield_block_down shield_block_up
shield_from_behind`. `tools/playtest.gd -- shield` (the North Fields between a slime and the
archer) and `-- attacks` (the yard, with the shield too).

**Fits badly:** the shield is drawn in his own colours (his frames are held to them), so it is the
jerkin's browns and the cape's gold, not the icon's orange wood; the icon fills its 16 px, larger
than the tools beside it.

## 11. Step D as built (2026-11-29)

**The arrow leaves at the loose (W1).** A press of the item key (or the left click with the bow in
hand) starts the motor's attack as a shot (`BowShot.KIND`, `core/combat/bow_shot.gd`, pure) lasting
the bow's `cooldown`, 0.45 s as before, with its blow at `draw` / `cooldown` (`items.json`'s new
`draw`, 0.15 s). `AreaController._shoot()` waits for the blow (`at_the_blow()`, the motor's
`struck`) and `_loose()` makes the arrow then, the way he faced as he drew, and spends the arrow
and the shot's energy; a stroke cut short before the blow (a hit) spoils the shot and spends
nothing. The left click's fallback to the sword with no arrows is as it was.

**Pictures:** three columns at the end of each row of the hero's sheet (41 now): `bow_draw`,
`bow_full`, `bow_loose`, by `BowShot.pose()` (the draw for the first half of the draw, then full
until the loose, then loosed), from PixelLab's clip with the bow in his paws (`prompts.md` S7, 3
generations; balance 1,517, 40 for the whole plan). The first 38 columns are as they were.

**Tests:** `tests/core/combat/bow_shot_test.gd` (3), `tests/world/bow_test.gd` (3: no arrow until
the loose and the shot as long as before; a hit during the draw spends nothing; the arrow's way),
the animator's shot from draw to loose. **Six old tests that shot the bow now step it to the loose**
(`Steps.to_the_loose()` in `tests/support/area_steps.gd`): `items_test`, `menus_test` (two),
`mouse_test` (two), `sound_test`, `item_bar_test`, `energy_test` and `skills_test`. Films before and
after: `tools/capture.gd -- <dir> film bow_side bow_down bow_up`.

**Fits badly:** from the front and behind PixelLab drew the bow upright at his side rather than
before him; the arrow (drawn in code) leaves from before him, as it always did.
