# The ladder in sight (2026-12-03)

The user: "In the mine make the stairs appear with no effort you dont have to mine the correct place to
find it its visible at all times". One step, stopped for review. The coordinator owns `CLAUDE.md`.

**Status: built (commit 0833b5e) and approved by the user on 2026-12-03 ("Approve", shown the
summary and shots 243 and 244). Not played by hand.**

## The rule
- The day's roll (`MineRolls.roll()`) shuffles a floor's rock places as before and hands out the ore as
  before. The ladder takes one plain place, as before, but **no rock stands there**: the place is left out
  of the roll's `kinds`, and the area frees that rock as the floor loads and puts the ladder down at once.
  Floors 1 to 9 (floor 9's leads to the Ember Hollow); floor 10 has none.
- **Reached with no effort:** the ladder's place is the first plain place in the day's order that
  `MineRolls.open_cells()` finds open: he can walk up to it from the arrival with no rock broken, and its
  rock walls nothing in (floor 9's heart piece stays walled in). Floors 3 and 7 have places shut in by
  other rocks, so this matters. With no open plain place, the first plain place (none such today).
- "A ladder leads down." and the `secret` chime when it showed are removed.
- No new save version. Ore counts, rock kinds, the lift, the ladder up, falls and the hall unchanged.

## The work
1. `core/mining/mine_rolls.gd`: `roll()` takes `open`, leaves the ladder's place out of `kinds`;
   `open_cells()`. `GameState.mine_roll()` passes `open`. `AreaController.roll_rocks()` frees the
   ladder's rock and calls `_show_ladder()`; `_on_rock_broken()` loses its ladder branch;
   `LADDER_WORDS` goes.
2. Tests: `mine_rolls_test.gd` (the place, the open places, the ore unchanged), `quarry_test.gd` (in sight
   on arrival on every floor for eight days, reached round the rocks, opens nothing walled in, not where
   he arrives or a monster starts), `ember_hollow_test.gd`, `mining_skill_test.gd`.
3. `tools/play_days.gd` (walks to the ladder once the ore is worked), `tools/capture.gd` (shot 230 no
   longer breaks a rock; new shots 243 and 244), `docs/GDD.md`, `docs/TECH_DESIGN.md` §27 and §29.
4. The whole suite; one `ember speed=4` run; pictures in `docs/progress/ladder-in-sight/`.
