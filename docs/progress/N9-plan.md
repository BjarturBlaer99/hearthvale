# N9, "Scavenged weapons": the plan (2026-12-22)

The wasteland pivot's ninth phase (`docs/progress/wasteland-pivot-plan.md`, section 4.3 and the
phase table): two new melee weapons and one new ranged weapon, found in ruins and made at the
workbench from scrap. **Every choice here is a working choice, not the user's approval, and theirs
to change.**

**Where this stands: built (2026-12-23).** What was built, what differs from this plan, every
number and every working choice are in "As built" at the end. The plan below is as it was
written before the building began; where the two differ, "As built" is right.

## 1. The three weapons

| | Plough Blade | Harrow Pike | Spring Bow |
|---|---|---|---|
| id | `plough_blade` | `harrow_pike` | `spring_bow` |
| What it is | A short, broad, heavy blade ground from a dead plough's share | A long tine off a dead harrow, bound to a pole with Engine Wire | A bow whose limbs are an engine's leaf spring, strung with Engine Wire |
| Type | `weapon_melee` | `weapon_melee` | `weapon_ranged` |
| How it differs | Hits hardest; short and slow; tiring | Reaches furthest; hits as the Iron Sword; a little slow | Hits harder and flies faster than the Bow; slower to draw; shoots its own arrows |

And its ammunition: **Shard Arrows** (`shard_arrow`, type `ammo`), arrows headed with Lamp Glass.
The Spring Bow shoots only these; the Bow shoots only its own arrows.

No firearms, no powder, nothing that glows or shoots light. All three are farm and engine
ironwork turned to a weapon, which is the setting's own.

## 2. The numbers, beside the old ones (all working choices)

| | Wooden Sword | Iron Sword | Plough Blade | Harrow Pike |
|---|---|---|---|---|
| Damage (a slash) | 2 | 3 | **4** | **3** |
| Knockback | 40 | 44 | **52** | **40** |
| Time of a slash | 0.30 s | 0.30 s | **0.38 s** | **0.36 s** |
| Length, grip to point | 20 px | 20 px | **18 px** | **28 px** |
| Energy of each attack | x1 | x1 | **x2** | **x1.5** |

| | Bow | Spring Bow |
|---|---|---|
| Damage | 2 | **3** |
| Knockback | 24 | **30** |
| Arrow's speed | 180 | **220** |
| Draw before the arrow leaves | 0.15 s | **0.25 s** |
| The whole shot | 0.45 s | **0.60 s** |
| Ammunition | Arrows (bought, found) | **Shard Arrows** (made, 60 to a stack) |

- The four attacks' own numbers (`data/rules/attacks.json`) do not change: a heavy blow is still
  the weapon's damage and 1, and so on. No number of an old weapon, monster or attack changes.
- **Why the old ones stay worth carrying:** the Iron Sword is the quickest and the cheapest to
  swing, and it is what Space swings while a tool or a bow is in hand (section 4). The Bow shoots
  faster, and its arrows are bought and found; Shard Arrows must be made from glass.
- For scale: a Tamper has 2 health, a Breaker 4 (6 by night), a Ram Engine 6 (9 on its floors),
  the two bosses 18 and 22.
- The Harrow Pike's spin reaches 36 px round him (8 and 28) where a sword's reaches 28. N11 should
  look at that number first.

## 3. How each is come by
**Made at the workbench's "Make" tab,** each a file in `data/crafting/`, known once the named
thing has been found (`unlock: found`, as the Copper Axe is known once a copper bar is found):

| Recipe | Needs | Known once found |
|---|---|---|
| Plough Blade | 6 Scrap, 2 Iron Bars, 1 Wood | Scrap |
| Harrow Pike | 4 Scrap, 3 Engine Wire, 4 Wood, 1 Iron Bar | Engine Wire |
| Spring Bow | 5 Scrap, 4 Engine Wire, 2 Wood | Engine Wire |
| Shard Arrows x6 | 1 Lamp Glass, 1 Wood | Lamp Glass |

So Scrap, Engine Wire and Lamp Glass each get a use. Whether a recipe's `makes` may give six at
once is *(not checked)*: `bombs.json` is the one to read.

**One of each lying to be found, all in the Ploughlands** (the map N8 left free, and where a
plough's share and a harrow's tine belong), each a pickup with a flag of its own, as the Wooden
Shield lies in the training yard (`took_wooden_shield`):
- the Plough Blade at the foot of the Great Plough (63..70, 21..22), flag `took_plough_blade`;
- the Harrow Pike in the breaking yard (34..46, 34..41), flag `took_harrow_pike`;
- the Spring Bow on the Lookout by its dead watch engine ((41, 9); a Breaker stands there), with
  12 Shard Arrows beside it, flags `took_spring_bow` and `took_shard_arrows`.

The cells are chosen when the map's scene is read: off the zone, off the road, on open ground he
can walk to, with no Decor tile under them. *(Not checked:)* how a pickup is written in a scene,
and `tests/world/ploughlands_test.gd`, which N8's notes say holds the map to having no pickups:
that test changes to name these four. Tilda does not sell any of them, and no quest, person or
line of the story names them (N10).

## 4. The item bar
**Each scavenged blade has a slot of its own on the item bar; the sword's slot is unchanged.**
- Today the bar's first column is "the sword" (`HandBar.SWORD`): the best `weapon_melee` he
  carries, by damage. Space always swings it; a left click swings it when nothing else is in hand.
- A scavenged blade says `"slot": "own"` in its stats. It is then no "sword" for that column
  (`HandBar.is_sword()` false, `CombatRules.best_melee_weapon()` passes over it) and it is a thing
  for the hand (`Inventory.is_equippable()` true), with a column by its own id, like the bow.
- **With a scavenged blade in hand, the left click and Space both swing it,** with all four
  attacks. With anything else in hand, Space swings the sword as now. If he carries no sword at
  all, Space swings the best blade he has.
- In code: `PlayerController.best_sword()` becomes "the blade he swings now" (the one in hand if
  it is a melee weapon he carries, else the best sword, else the best of any melee weapon), and
  `AreaController.use_item()` swings when the thing on the item button is a melee weapon.
- The Spring Bow is `weapon_ranged`, which already has a column by its id beside the Bow's.
- Why not "a better sword in the sword's slot": the two blades are different, not better (one
  hits hard, one reaches far), and with one slot the game would choose for the player by damage
  alone and the Pike could never be swung while he carried the Plough Blade.

## 5. What in the code is generalised (read; none changed yet)
What the pivot plan calls data is only partly so:
- **The blade's length is not the weapon's today.** `attacks.json` gives each attack a `reach` of
  20, and `SwordReach.length(attack)`, `radius()`, `tip()` and `hits()` read that. Change: a
  weapon's stats may say `length`; `CombatRules.weapon_stats()` carries it (and `effort`, the
  energy multiplier, default 1); `AttackRules.stats()` gives `reach` as the weapon's `length` if
  it names one, else the attack's; `SwordReach`'s four take the length; `Sword.swing()` sets its
  radius from the stats it is given; `Sword.blade_pose()` and the charge's glint use the
  weapon's length, not `SwordArt.LENGTH`.
- **`SwordArt` names two swords** (`SWORDS`, 32 frames each on one sheet of 48x48 frames, grip
  at (24, 24)). A 48x48 frame holds a blade at most 23 px from its grip, so the Harrow Pike
  (28) needs bigger frames. Change: `SwordArt` keeps a table by picture name (sheet, first
  frame, frame size, grip, drawn length); `SwordSprite` sets texture, offset and region from
  it. The Plough Blade's 32 frames go on `sword.png` after the Iron Sword's (frames 64 to 95);
  the Pike gets a sheet of its own, `gameplay/art/pike.png`, 32 frames of 64x64 with the grip at
  (32, 32), listed in `art/sheets.json` (38 PNGs). A test holds each picture's drawn length to
  its item's `length`, as one holds the swords to 20 now.
- **Energy:** `PlayerController._start_attack()` spends the attack's cost; it is multiplied by
  the weapon's `effort`.
- **The bow in his paws is painted into the hero's own frames** (columns 38 to 40 of
  `player_sheet.png`), and those frames do not change. The Spring Bow is shown by **an overlay**:
  a small sheet, `gameplay/art/held_bows.png`, nine frames of 32x32 (three facings by draw, full
  and loose), made by script from the bow's own pixels in those nine frames, recoloured to rusted
  spring steel with a wire string, and drawn over him while he shoots with a ranged weapon whose
  stats name it (`"held": "spring_bow"`). No hero frame changes; the plain Bow shows no overlay.
- **The arrow in flight** is drawn in code (`Arrow`: shaft, tip, fletching colours). A ranged
  weapon's ammunition may name its tip's colour; a Shard Arrow's is pale glass.
- `AreaController._shoot()` and `_loose()` already read damage, speed, knockback, draw, cooldown
  and ammunition from the item; "Out of shard arrows." comes from the ammunition's name.
- `BowShot`, `AttackInput`, `HandBar`'s columns, the save and `ItemIcons` need no change of
  shape. **The save stays version 7:** the new things are items in the pack, flags, and names on
  the saved bar.

## 6. Pictures
- **One PixelLab call** (`create_1_direction_object`, 64 candidates at 24 px, top-down, no
  palette, the sword probe's style pictures in `art/pixellab/sword-probe/style/` and N4's item
  icons), about 10 generations, 20 at the most with a second try: upright blades from a
  plough's share, upright long tines on poles, bows of spring steel, glass-headed arrows. The
  spares were not yet looked through (N4's I1, N3's R3 and R4, N7's C1, N5's M2): do that first.
- **Fitted by script, as the swords were** (`art/pixellab/sword-probe/fit/sword_sheet.py` is the
  model: onto the palette, then turned to 32 angles by Scale2x and a vote, cleaned, the point put
  back at its length): the Plough Blade at 18 px in 48x48 frames, the Pike at 28 px in 64x64.
- **Four icons at the end of `items.png`** (frames 94 to 97, after the shovel and the clay):
  `plough_blade`, `harrow_pike`, `spring_bow`, `shard_arrow`, each lifted, dusted and snapped to
  the palette as N4's were (`onto_dust.py`); a colour block before `# hud:` only if a colour is
  too far, named in `tests/art/wasteland_palette_test.gd`.
- A test that wants "the last icons" gets these four after the clay.

## 7. Every new name, checked
Would someone who knows the games the user named think it was taken from one of them?
| Name | Verdict |
|---|---|
| Plough Blade | no: a farm word and a plain one; none of the three games has it |
| Harrow Pike | no: a harrow is a farm tool; the word is in none of them |
| Spring Bow | no: those games have bows named for their wood or metal, a crossbow, a compound bow; a leaf-spring bow is none of them |
| Shard Arrows | no: a plain word for an arrow headed with broken glass |
| "It wants shard arrows." / "Out of shard arrows." | the game's own line with the new name |
No firearm, no pipe or junk gun, no powered fist or saw, no named sword of another game, no
slowed-time aiming, no crafting grid (the workbench's list as it is).

## 8. Tests
New: each weapon's reach is its drawn blade (the picture's point at its `length` in all 32
angles; the hit's radius for each of the four attacks with each blade; a target a hair inside
and a hair outside); each attack's damage, time and energy with each blade; the swords' numbers
unchanged; the Spring Bow's draw, loose, damage, speed and that it spends a Shard Arrow and
never an Arrow (and the Bow the other way); the four recipes, their needs and what unlocks
them; the four pickups, their cells, flags and that nothing is walled in; the item bar (own
slots, the sword's slot unchanged, Space and the click with each in hand, no sword at all); the
overlay shown only for the Spring Bow; the art's sheets, palette and list; a version 7 fixture
written before N9 (`tests/fixtures/saves/v7_before_the_weapons.json`, written by the game at
commit 436a7e3 before any change) loading with all it had. Older tests that will carry new
numbers: every list of items (112 becomes 116), the "Make" tab's count, `art/sheets.json`'s 37,
the icons' count, the Ploughlands' "no pickups". Then bugs planted one at a time, as N7 and N8
did (`plant_bugs.py` in their script folders).

## 9. Order of work
1. This plan. **(done)**
2. The fixture, written by the game as it stands (N8's `write_fixture.gd` is the model).
3. The code: the weapon's length and effort, `SwordArt`'s table, the blade in hand, the overlay.
4. The pictures: spares looked at, one call, the fitting scripts, the icons.
5. The data: four items, four recipes, four pickups in the Ploughlands.
6. Tests; planted bugs.
7. `tools/playtest.gd -- weapons` (all three, both ammunitions, on the Ploughlands' road);
   capture shots from 381; the sheet of new pictures beside the old.
8. The documents (`LOG.md`, `DECISIONS.md`, `TECH_DESIGN.md`, `ASSETS.md`, `prompts.md`), "As
   built" here, the full test run, the commits, the hand-over note.

## Not in this phase
Wear on gear; a weapon that breaks walls or a wall that stops arrows; a new attack or a new way
a monster behaves; anything Tilda sells; people, quests or story words (N10); tunes, the help's
rewrite or a balance pass (N11); the sword plan's steps 3 and 4.

---

# As built (2026-12-23)

**Every choice here is a working choice, not the user's approval, and theirs to change.** Seen in
tests, in capture shots and in films (`docs/progress/wasteland/N9/`); **not played by hand.**
Nothing of N10 or N11: no person, quest or story word names a weapon, nothing is sold, and no old
number changed.

## What changed in play
- **Three weapons and their ammunition are in the game:** the Plough Blade, the Harrow Pike, the
  Spring Bow and Shard Arrows.
- **The Plough Blade** hits hardest (4 where the Iron Sword hits 3), pushes hardest, is two
  pixels shorter than a sword, a little slower, and costs twice the energy in every attack.
- **The Harrow Pike** hits as the Iron Sword does and reaches further: its point is 28 px from
  his paw where a sword's is 20. Facing left or right it strikes a thing two cells off, which no
  sword does; facing up it reaches two cells as a sword does; facing down one cell, as a sword
  does (his paw is held high and far back in those frames). A little slower, half as much
  energy again.
- **The Spring Bow** hits 3 where the Bow hits 2 and its arrow flies faster (220 to 180), but he
  draws it longer (the arrow leaves 0.25 s in, not 0.15; the whole shot 0.60 s, not 0.45). It
  shoots only Shard Arrows; the Bow shoots only Arrows. With none left: "Out of shard arrows."
  and the left click swings his blade, as it does for the Bow.
- **Each blade has a slot of its own on the item bar,** after the sword's and beside the bows'.
  The sword's slot is as it was (his best sword). **With a blade in hand the left click, Space
  and the item's key all swing it,** with all four attacks (the slash, the heavy blow, the spin,
  the lunge) and the charge. With anything else in hand Space swings the sword, as before. A
  hero with no sword at all swings the strongest blade he carries on Space.
- **Made at the workbench's "Make" tab** (four new lines after the Shovel, each known once the
  thing named has been found):

  | Line | Needs | Known once found |
  |---|---|---|
  | Plough Blade | 6 Scrap, 2 Iron Bars, 1 Wood | Scrap |
  | Harrow Pike | 4 Scrap, 3 Engine Wire, 4 Wood, 1 Iron Bar | Engine Wire |
  | Spring Bow | 5 Scrap, 4 Engine Wire, 2 Wood | Engine Wire |
  | Shard Arrows x6 | 1 Lamp Glass, 1 Wood | Lamp Glass |

  So Scrap, Engine Wire and Lamp Glass, which N4 brought in, each have a use for the first time
  beyond the camp's walls.
- **One of each lies in the Ploughlands,** taken with a right click like any pickup and never
  there again: the Plough Blade at (62, 20), north-west of the Great Plough's nose; the Harrow
  Pike at (42, 37), in the breaking yard; the Spring Bow at (40, 10) and twelve Shard Arrows at
  (42, 10), on the Lookout under its dead watch engine, where a Breaker stands.
- **He carries one of a weapon:** a second Plough Blade has no room, at the workbench ("You have
  no room to carry that.") or lying ("You have no room for the Plough Blade."), as for every
  thing that does not stack.
- **A blade can be dropped from the Pack** like any thing; its slot on the bar stays empty and it
  comes back there.
- **In his paws:** each blade is its own picture at 32 angles, swung from his paw as the swords
  are; the Spring Bow is drawn over his own bow through a shot; a Shard Arrow in flight has a
  wider pale head.
- **Nothing else changed:** no monster, no old weapon, no attack's own number, no shop, no
  conversation, no map but the four pickups, no timing of his frames. The save is version 7.

## Every new shown name and word, checked
Would someone who knows the games the user named think it was taken from one of them?
| Shown | Where | Verdict |
|---|---|---|
| Plough Blade | the item, the workbench, the Pack, "You pick up the Plough Blade." | no: a farm word; in none of them |
| Harrow Pike | the same | no: a harrow is a farm tool; in none of them |
| Spring Bow | the same | no: a leaf-spring bow; those games' bows are named for wood or metal, a crossbow, a compound bow |
| Shard Arrows | the same, "Shard Arrows x6" at the workbench | no: a plain word for glass-headed arrows |
| "Out of shard arrows." | the game's own line with the ammunition's name | the game's own |
No other word is new: the refusals, the pickup's words and the workbench's "Needs:" lines are the
game's own. No firearm, nothing with powder, nothing that glows or shoots light, no powered
tool, no named weapon of another game, no slowed-time aiming, no crafting grid.

## Every number set (all working choices)
| | Wooden Sword | Iron Sword | Plough Blade | Harrow Pike |
|---|---|---|---|---|
| Damage: slash / heavy / spin / lunge | 2 / 3 / 2 / 3 | 3 / 4 / 3 / 4 | **4 / 5 / 4 / 5** | **3 / 4 / 3 / 4** |
| Knockback: slash / heavy (spin 48, lunge 56 for all) | 40 / 60 | 44 / 66 | **52 / 78** | **40 / 60** |
| Time of a slash (heavy 0.42, spin 0.50, lunge 0.38 for all) | 0.30 s | 0.30 s | **0.38 s** | **0.36 s** |
| Length, paw to point | 20 px | 20 px | **18 px** | **28 px** |
| The spin's reach round him (length and 8) | 28 px | 28 px | **26 px** | **36 px** |
| Energy: slash / heavy / spin / lunge | 0.5 / 1 / 2 / 1.5 | the same | **1 / 2 / 4 / 3** | **0.75 / 1.5 / 3 / 2.25** |
| Cells reached by a slash: down / up / left / right | 1 / 2 / 1 / 1 | the same | 1 / 2 / 1 / 1 | **1 / 2 / 2 / 2** |

| | Bow | Spring Bow |
|---|---|---|
| Damage | 2 | **3** |
| Knockback | 24 | **30** |
| Arrow's speed | 180 | **220** |
| The arrow leaves | 0.15 s in | **0.25 s in** |
| The whole shot | 0.45 s | **0.60 s** |
| Energy of a shot | 0.5 | 0.5 |
| Ammunition | Arrows (60 to a stack) | **Shard Arrows** (60 to a stack; made six at a time; twelve lie on the Lookout) |

The recipes' needs are the table above. No number of an old weapon, an attack, a monster, an
energy cost or a shop changed. The energy costs are before the Combat skill eases them.

## In code
- **A weapon's own length and effort** (`CombatRules.weapon_stats()`, `weapon_problems()`;
  `AttackRules.stats(attack, weapon)`; `SwordReach`'s `length()`, `radius()`, `tip()`, `hits()`
  taking a blade's length; `Sword.own_length`; `PlayerController._start_attack()` multiplying
  the attack's energy).
- **A slot of its own** (`Inventory.OWN_SLOT`, `has_own_slot()`, `is_equippable()`;
  `HandBar.is_sword()`; `CombatRules.best_melee_weapon()` passing such blades over).
- **The blade he swings** (`CombatRules.blade_in_hand()`, `PlayerController.blade()`;
  `AreaController.use_item()` swinging for a melee weapon in hand; `use_hand()`'s "armed").
- **The pictures** (`SwordArt`'s second sheet and its answers by picture; `SwordSprite.shown`;
  `HeldBows` and `BowOverlay`, new; `PlayerController.shot_with`, `bow_overlay()`,
  `_update_bow()`; `Arrow.ammo` and `LOOKS`; four icons in `ItemIcons`).
- **`DataRegistry`** reports a melee weapon whose `length`, `effort` or `slot` makes no sense.
- **Data:** four items, four recipes, four pickups in the Ploughlands' scene. `art/sheets.json`
  lists 39 PNGs. `docs/data/items.schema.json` names `length`, `effort`, `slot` and `held`.
- **No change of shape** to `BowShot`, `AttackInput`, the save, `attacks.json`, `energy.json`.
- The whole account is `docs/TECH_DESIGN.md`, section 35.

## What differs from the plan
- **Both blades are on one new sheet, `scrap_blades.png`** (64x64 frames). The plan put the
  Plough Blade on `sword.png` after the Iron Sword and the Pike on a `pike.png`; `sword.png`
  is held by its tests to two swords and was left untouched.
- **Three PixelLab calls and 35 generations, not one call of about 10:** a blade drawn at 24 px
  among icons would not turn to 32 angles cleanly, so the pikes were asked for at 40 px (15
  generations), the plough blades at 24 px (10) and the icons at 16 px (10). Under the brief's
  "about 40, never more than 70".
- **The spares of earlier phases were not looked through first,** as the plan said to: those
  calls asked for ironwork, icons, creatures and camp pieces, none of them an upright blade.
- **The Plough Blade's and the Pike's icons are the weapons' own pictures made small by
  script;** W3's icons of them were too dark to tell from scrap. The Spring Bow's and the Shard
  Arrows' icons are W3's.
- **The Pike's pole was narrowed by script** (six pixels to four below its binding).
- **The Plough Blade lies at (62, 20)**, north-west of the Great Plough's nose, not "at its
  foot": the cells at its foot are road, have a Decor tile under them or lie within a cell of
  the zone. **The Pike lies at (42, 37)**: (42, 38) is under the Split Boiler's picture.
- **Facing down the Pike reaches one cell, not two:** his paw is drawn high and behind him in
  the down frames (`attacks.json`'s grips, which did not change), so 28 px from it still falls
  short of a thing two cells below him. Left and right it reaches two.
- **The playtest scenario `weapons` starts in the village's training yard** by the dummy, not on
  the Ploughlands' road: a dummy to strike is the quicker trial.
- **The fixture was written by the game at commit b4af982** (the plan's commit, before any
  change to the game), not 436a7e3; the game's files are the same in both.
- **A craft that can't be made says the game's own "You haven't all it needs."**; the plan
  named no words.

## What fits badly
- **The Spring Bow is hard to tell from the Bow in his paws:** the bow in his frames is a few
  pixels, and the overlay recolours those few (grey steel, a copper binding at each tip). On
  the item bar and in the lists its icon is clear.
- **The Pike reads thick:** a 28 px weapon in the paws of a 22 px cat is long, and at 32 angles
  its tine and binding are a brown spindle more than a slim spike. It is clearly not a sword.
- **Both blades are rust brown on dry tan earth,** nearer the ground's colour than the Iron
  Sword's grey is. The dark outline carries them.
- **Down, the Pike's longer reach buys nothing** (above). N11 or a later look could move the
  down grips, which are the swords' too.
- **The Pike's spin reaches 36 px round him** where a sword's reaches 28: for 3 energy it clears
  a ring two cells wide. N11 should look at that number first.
- **The Plough Blade's cost is easy to miss:** twice the energy is 1 point a slash of a bar of
  300; only the spin (4) is felt. Thirst (N4) makes it dearer when he is dry.
- **Nothing in the game tells the player** that a blade in hand is swung with the left click and
  Space, or that the Spring Bow wants its own arrows, but the bow's own line when he has none.
  The help and the tips are N11's.
- **The weapons lie in plain sight on a map nothing sends him to.** No person, sign or quest
  points at them (N10).
- **Shard Arrows are made, never bought or dropped:** with the twelve found, a player who makes
  none has a dozen shots.
- **A second blade found while he carries one is left lying for good** unless he drops his own:
  there is nothing to do with a spare.
- **Monsters never use these weapons** and nothing was tuned against them: a Breaker (4 health)
  falls to one slash of the Plough Blade by day; a Ram Engine (6) to two of its openings.
- **The item bar is three slots longer** for a hero who carries all three, and the number keys
  reach nine slots: with every weapon and tool the last ones are the wheel's only, as they
  could be before.

## Tests
**2,010 tests pass headless** (1,959 before). 51 are new:
`tests/core/combat/scavenged_weapons_test.gd` (17: each weapon's numbers; a step up and a step
down against the swords and the Bow; a weapon with no length or effort is a sword as it was; a
weapon's length is its reach in every attack; a length, an effort and a slot that make no
sense, and the registry reporting them; a blade with a slot of its own is no sword; the sword's
slot is his best sword whatever he carries; the blade he swings; the bar's columns; a blade lost
and come back; the point at the blade's length from the paw in every attack; the pike reaching
where a sword does not), `tests/world/scavenged_weapons_test.gd` (21: which blade a press
swings on Space, the click and the item's key, with a sword and without; the charge and the
spin with a blade; the cells reached by each blade each way; the picture and the hit as one;
the slash, the heavy blow, the spin and the lunge with each blade for damage, push, time and
energy; the swords unchanged; the Spring Bow's draw, loose, arrow, speed and damage and which
ammunition it spends; the Bow unchanged; a hit spoiling the draw; out of shard arrows; the bow
drawn over him through the shot in four facings and never for the Bow or a blade; the bar's
slots, the wheel, the keys and moving a slot; a dropped blade; the workbench's unlocks, needs
and lines), `tests/art/scrap_blades_test.gd` (7: each picture as long as its data says; both
blades at every angle in order; every frame on the palette with its grip; every frame's point
at its length along its angle; the two not one picture and neither a sword; the Spring Bow over
each of his nine bow frames; the four icons), `tests/autoload/weapons_save_test.gd` (4: the
save still version 7 and a new game carrying none; a blade in hand and each slot saved and
back; the fixture from before N9 loading with all it had; its hero making all three and finding
them lying) and two more in `tests/world/ploughlands_test.gd` (the four pickups on their cells,
off the zone and the road, on open ground he can walk to; each taken once, into its slot, never
lying there again).

**Older tests that carry new numbers:** `tests/art/art_sheets_test.gd` (39 sheets),
`tests/autoload/data_registry_test.gd` (116 items), `tests/world/digging_test.gd` (the "Make"
tab's lines after the Shovel), `tests/world/upgrades_test.gd` (the workbench's whole list),
`tests/world/crafting_chain_test.gd` (the four recipes set aside from its chain),
`tests/world/ploughlands_test.gd` ("nothing of the story's" now allows these four pickups). No
test of a sword, the Bow, an attack, a monster or the save had to change.

**Planted bugs: 142, one at a time, in the new runtime code, data and scene, each put back; all 142 are caught.** (`wasteland-n9-scripts/plant_bugs.py`, its results beside it; run in
three scratch copies of the project at once, deleted afterwards.) In the rules 33 (`Inventory` 5, `HandBar` 1, `CombatRules` 20,
`AttackRules` 3, `SwordReach` 4), in the registry 1, in the pictures' code 33 (`SwordArt` 11,
`SwordSprite` 4, `Sword` 4, `HeldBows` 7, `BowOverlay` 4, `ItemIcons` 2, `Arrow` 1), in the hero
and the area 16 (`PlayerController` 12, `AreaController` 4), in the data 47 (the four items 23,
the four recipes 22, the list of art 2) and in the Ploughlands' scene 12 (a pickup moved, gone,
given another thing, count or flag). At the first run 138 were caught and **4 missed, each
caught since by a stricter test:** the blade held back for a charge said to be a sword's length
(the test now asks its length while charging); a charge that wanted a sword (the test now
charges a blade with no sword in the pack); the bow drawn over him through any stroke after a
shot with the Spring Bow (the test now swings a blade straight after such a shot); and the
empty bow's click falling back only to a sword (the test now clicks an empty Spring Bow with a
blade and no sword, and with neither). **Not planted, because no test can see them:** the
tools, and the build script's pictures beyond what the art tests hold (the length of every
frame, the palette, the frames' order).

## PixelLab
**Three calls, 35 generations:** W1, 64 upright pikes at 40 px (15); W2, 64 upright plough
blades at 24 px (10); W3, 64 item icons at 16 px (10). No palette in any call; the style
pictures were the game's own swords and hero (W1, W2) and N4's item icons (W3). Used: W1's
candidate 1, W2's candidate 12, W3's candidates 0 and 21. Fitted by
`wasteland-n9-scripts/n9_build.py`; no colour joined the palette (278). Balance 1,089 before,
**1,054 after**; **305 of the pivot's 500 spent.** No job failed. The Spring Bow in his paws was
made by script from his own frames, with no call. `art/pixellab/prompts.md` "Wasteland N9" and
`docs/ASSETS.md` have it all.

## Every working choice
The three weapons and what each is; every number in the tables above; the four recipes, their
needs and what unlocks each; a slot of its own for each blade and the sword's slot left as it
was; the left click, Space and the item's key all swinging a blade in hand; a hero with no sword
swinging his strongest blade; the Spring Bow shooting only Shard Arrows and the Bow only
Arrows; six arrows a making and sixty to a stack; one of each lying in the Ploughlands, and the
four cells; twelve arrows beside the bow; nothing sold or bought; the weapon's length as the
reach of all four attacks; the energy multiplied by the weapon; both blades on a sheet of their
own; the Spring Bow shown by laying it over his own bow; the Shard Arrow's pale head drawn in
code; the icons; the pictures chosen among the candidates; the Pike's pole narrowed; the
playtest scenario in the training yard; the shots and films taken.

## For the phases after
- **N10 (settlements and the story).** A weapon is an item: a conversation's `give_item` effect
  gives one (laid at his feet if the pack is full), a quest's reward the same, and a shop sells
  one as a line of data. **If the story gives one that also lies in the Ploughlands, he may
  come to hold a spare he can do nothing with;** either the story's is the one lying (take the
  pickup out of the scene, or set its `took_*` flag when the story gives it) or the pickups
  stay the only ones. A recipe is unlocked by a thing found, a skill's level or a building
  standing; **there is no "taught" crafting recipe** as there is for cooking, so a smith who
  teaches the Plough Blade would need a small new kind of unlock (a flag), or would simply
  hand over a first piece of Scrap. The pickups' flags are `took_plough_blade`,
  `took_harrow_pike`, `took_spring_bow` and `took_shard_arrows`. Nobody's words name a weapon
  yet. The Ploughlands still has no person, sign or quest that sends him there.
- **N11 (the numbers).** In this order: the Pike's spin (36 px round him for 3 energy); the
  Plough Blade's effort (twice may be too little to feel, with a bar of 300); whether the Pike
  should reach two cells facing down (the down grips); the Spring Bow's draw of 0.25 s against
  a Breaker's own shot; six Shard Arrows for one Lamp Glass, and Lamp Glass's share of what
  searching gives (it is the scarcest of the three); the recipes' Iron Bars (each blade wants
  the furnace and so the quarry); whether Tilda should buy or sell any of the four. The two
  bosses have 18 and 22 health: the Plough Blade's heavy blow is 5.
- **N11 (the help and tips).** One tip the first time a blade with a slot of its own is taken
  ("in hand, the left click and Space swing it"), a line in the help's fighting page, and a
  line that the Spring Bow wants Shard Arrows.
- **`tools/play_days.gd`** should, on a day with scrap, wire and glass in the pack: make each
  weapon at the workbench by pressing real keys; put each in hand with its number key; fight a
  day's and a night's monsters with each and write down hits to fell, energy spent and hearts
  lost beside the sword's; shoot the Spring Bow until the arrows run out and see the click
  fall back to the blade; walk to the Ploughlands and take the four pickups.
- **A third blade** is an item, 32 frames at the end of `scrap_blades.png` and its picture's
  name in `SwordArt.SCAVENGED` and `LENGTHS`; W1's and W2's other candidates are spares for it.
