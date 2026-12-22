# N9, "Scavenged weapons": the plan (2026-12-22)

The wasteland pivot's ninth phase (`docs/progress/wasteland-pivot-plan.md`, section 4.3 and the
phase table): two new melee weapons and one new ranged weapon, found in ruins and made at the
workbench from scrap. **Every choice here is a working choice, not the user's approval, and theirs
to change.**

**Where this stands: the plan only. Nothing of N9 is built: no code, data, picture or test has
changed, and no PixelLab call has been made (the balance is still 1,089).** The session that
wrote this plan ran out of its usage allowance after the reading; what it read and decided is
below, so the next session can start at "Order of work", step 2. What is marked *(not checked)*
was not read in the code and must be looked at first.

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
