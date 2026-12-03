# Dropping things, and a pack twice as deep (2026-12-03)

The user's request (2026-12-03): "make the player be able to drop items and also double the amount of
items the player can hold". Three questions were offered and not answered; the coordinator went ahead
with the recommended answers: every stack doubles but coins, small keys and the can's water; dropping is
from the Tab menu's Pack list, the whole stack, after a yes or no.

**Status: built (commit 6e950c0) and approved by the user on 2026-12-03 ("Approve", shown the
summary and the two pictures). Not played by hand.**

## 1. Twice as many of each thing

- There is no limit of slots: each stackable item says its own `max_stack` in `data/items/items.json`.
  Every one of them doubles (bread 10 → 20, berries 20 → 40, ore 30 → 60, wood and stone 50 → 100,
  paths 99 → 198, arrows 30 → 60, bombs 10 → 20) **but** `coin` (999), `small_key` (9) and `water` (10:
  the can's size goes with its tier).
- Things that don't stack stay one. A chest's stacks use the same limit, so they double too.
- `Inventory.capacity()`'s default of 99 for an item with no `max_stack` stays as it is (every stackable
  item in the data names one).
- Tests and tools that name an old limit are put right ("a test that fills a stack of wood fills 100").
  `tools/play_days.gd` reads `max_stack` from the data, so it follows.

## 2. Dropping from the Pack list

- The Tab menu's Pack list stops being look-only. **Choosing a line** (a click, or the menu's confirm
  key) asks **"Drop Turnip x23?"** (the Pack's own "name x count", since the names are singular), or "Drop the
  Pickaxe?" for one, with the lines "Yes" and "No"
  (the cursor starts on "No"). Pointing and clicking work as in every list (`MenuInput`), up and down
  and the wheel move between the two, Tab or Esc go back to the list without dropping.
- **Yes:** the whole stack leaves the pack and lies in the cell he stands on as one `LeftItem`, kept in
  the flags `left/<area>/<x>,<y>/<item>` (`LeftItems`), as a gift a full pack couldn't take already is:
  through leaving the area and through a save, no new save version. He takes it back as any pickup,
  standing on it with interact (the right click), whole, when there is room. Dropped on a cell where the
  same thing lies, the two are one pile. The list stays open, on the next line, and the top of the
  screen says "You set down Turnip x23."
- **Never dropped:** quest things (type `quest`), keys (`key`), coins (`currency`) and building kits
  (`kit`: one of each, and a plan is refused while its kit is carried or set down; a kit on the ground
  would let a second be made). Choosing one of their lines says **"You can't drop that."** in the help
  line, with the refusal sound, and asks nothing.
- **What a tool holds** (the watering can's water) is in the tool and not a line of its own. The rule:
  the water stays while he carries any tool that holds it; **dropping the last such tool pours the water
  out** (it is gone; any pond fills the can again). The water is never laid on the ground as a pickup of
  its own. A bow's arrows and the bombs are stacks of their own and stay.
- **What is in hand:** dropped, its slot on the bar stays empty and it comes back there when picked up
  again (B1's rule, `HandBar.settled()`), and the hand is the sword or nothing, as when a seed runs out.
  Dropping every sword leaves the left click with nothing to swing, as when every sword is taken away.
- Tools, weapons, the shield and the lantern can be dropped: the shield is then not raised, the lantern
  no longer lights the dark.
- In a pit he can't open the menu; in a dungeon or the mine what is dropped lies there, kept by the
  flags, until he takes it.

## Code

- `PackList.why_not_drop(item) -> String` (pure): "" or "You can't drop that.".
  `PackList.drop_question(item, count) -> String` (pure): "Drop Turnip x23?" / "Drop the Pickaxe?".
  `PackList.dropped_words(item, count)`: "You set down Turnip x23.".
- `GameState.drop_item(item_id, area, cell) -> int`, beside `give_item()`: refuses what can't be
  dropped (returns 0), takes the whole stack out of the pack through `add_item()` (so the hand and the
  bar follow their rules), pours out what the last tool held, and adds the count to the flag
  `LeftItems.lying_flag(area, cell, item_id)`. Returns how many were dropped.
- `ItemMenu` gains the question (`asking`, `answer`, `question_text()`, `answer_lines()`) and the
  signal `dropped(item_id)`; the area (`AreaController.drop_from_pack()`) calls `drop_item()` with his
  cell, shows the pickup (`_show_left_items()`), says so, and refreshes the list.
- Tests: `tests/core/inventory/pack_list_test.gd` (the words, what can't be dropped),
  `tests/world/drop_test.gd` (the question by key and by mouse, yes and no, a refusal, the pickup at his
  feet taken back, kept through leaving and a save's dictionary, the can's water, the hand's slot), and
  the limits in the data.
- Capture shots after 240: the Pack list asking to drop, and the dropped pile at his feet.
