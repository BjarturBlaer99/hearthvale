# A clearer screen, help for a new player, and a quest on the screen: plan

The user's request (2026-12-04): "improve the UI and add better insctructions for the player on how
to play and add a new quest tracking feature".

**Approved by the user on 2026-12-04, as recommended** ("Approve as recommended": all seven
answers of section 9 as recommended). Each step is built in a session of its own.

This is new work beyond every finished plan, so this is a plan only: nothing is built until the user
approves it. It has four steps, each stopped for review as the pivot's rule asks (all tests pass, new
logic has tests, the step is committed, a summary and pictures).

The pictures are in `docs/progress/ui-help-quests/`. Each `*_before_after.png` is the game as it
stands on the left and a mock-up on the right. The mock-ups are the real areas and the real HUD,
with the proposed pieces laid over them in the game's own face and frame (`PanelFrame`). They were
drawn by a scratch script that is not in the project. They show what is proposed, not finished work.

## 1. What a new player meets today

Seen in 22 capture shots (`tools/capture.gd`: 49, 50, 59, 61, 98, 105, 117, 120, 123, 128, 130,
133, 135, 139, 150, 152, 159, 168, 210, 211, 222, 245) and in the code.

1. **The quest is out of sight.** The main quest is the new player's guide, but it shows only in
   the pause menu's quest log (Esc, then Quests). Nothing on the screen says what to do next. The
   only sign is "New quest: A Place of Your Own" at the top for 3.5 seconds (shot 128).
2. **Words over the world are hard to read.** The notices at the top and the prompt at the bottom
   are gold letters with no backdrop. Over the thatch they almost vanish: in shot 139, "Quest
   updated" and "Quest complete" sit on a yellow roof. The prompt "[Right click] Pick the Turnip"
   (shot 117) and build mode's "Fence x30" (shot 168, green) sit on bright grass.
3. **The key help is crowded, and partly wrong.** The box at the top right has three dense lines.
   It says "Tab: food", but Tab opens Food and Pack. It doesn't mention the sword's key (Space), the
   item key (Q), the shield (F) or build mode (B). The game has no other page that lists the keys.
4. **What is in hand has no name.** The item bar shows pictures only. Three bags of seeds look
   alike (shot 117), and nothing says which one is lit.
5. **The quest log is plain.** Objectives are ASCII boxes, "[ ]" and "[x]". A finished quest is
   told apart only by the words "(done)". Its help line says "W / S: choose", while every other
   menu says "Click: ...".
6. **The workbench doesn't say what is short.** "Needs: Wood 4 of 10, Copper Bar 1 of 1" (shot
   150) shows both lines in the same colour. The player has to work out which one is missing.
7. **Nothing explains a system when it first comes up:** tilling, watering, energy, night, build
   mode, the mine. The quest's journal covers the first steps (the hoe, the seeds, the pond) and no
   more.

What works and stays as it is: the boxes' frame and dark wood, the heading face, the corner box with
hearts, energy, day and area, the dial, the item bar, the Tab menu's icons, and the mouse pointing
in every menu.

## 2. The steps

| Step | What | New data | Save |
|---|---|---|---|
| 1 | Easier to read: bands behind words, a truer key box, the name of what is in hand, the workbench's shortfall | none | unchanged |
| 2 | Quest tracking: one quest on the screen, chosen in the quest log; the quest log tidied | none | `"tracked"`, read with a default, still version 6 |
| 3 | How to play: a page in the pause menu, its topics from data | `data/help/` | unchanged |
| 4 | Tips: a short tip the first time something comes up, from data | `data/tips/` | `"tips_seen"`, read with a default, still version 6 |

Each step stands on its own and could be stopped after. Step 2 comes before help because it is the
most concrete part of the request and changes the most for a new player.

## 3. Step 1: easier to read

Picture: `1_a_game_begins_before_after.png` (the band behind the notice, the shorter key box),
`2_on_the_farm_before_after.png` (the band behind the prompt, the name by the bar).

- **U1. A band behind words that lie over the world.** The notice lines at the top, the prompt and
  the message line at the bottom, and build mode's words each get a dark band (the HUD's dark,
  about 60% opaque, no frame). The band fits the longest line and grows with joined notices. It
  fades with its words. Pure part: `TextBand.rect_for(width, lines, centre_x, top)` in `ui/` or
  `core/menus/`, with tests: the band hugs the words, has 5 px on each side, and is whole pixels.
- **U2. The key box tells the truth, in two lines.** "WASD: move   Shift: sprint   Tab: food and
  pack" and "Left click: use   Right click: talk / take   Esc: menu". The box fits its words, as the
  corner box does (today the box is a fixed 228 px). Build mode's three lines stay, in a box fitted
  the same way. The full list of keys goes on step 3's Controls page. Settings' "Controls hint: On"
  still hides it.
- **U3. The name of what is in hand, by the bar.** When the hand changes (the wheel, 1 to 9, a new
  thing picked up, the last seed used), its name and count ("Carrot Seeds x3") show right of the
  item bar on a band for 2 seconds, then fade. Nothing shows for an empty hand. Pure part:
  `HandName.words(entry)` with tests. The HUD only follows it (`AreaController._follow_hud()`, as
  the polish plan asks).
- **U4. The workbench marks what is short.** In "Needs:", a line he is short of ("Wood 4 of 10")
  is in the refused colour (`AreaHud.BUILD_REFUSED`'s red) and a line he has is plain. It is drawn
  as the greyed lines are, on a second label in the same place. `need_lines()` stays as it is, and
  `short_lines()` is added for tests.

Done when: the four show in capture shots (a new shot after 248 for each), the HUD's tests carry
the new hint words, and the suite is green.

## 4. Step 2: quest tracking

Pictures: `1_a_game_begins_before_after.png` and `2_on_the_farm_before_after.png` (the tracker
under the corner box), `3_the_quest_log_before_after.png` (the quest log).

- **T1. One quest on the screen.** A framed box under the corner box shows the tracked quest's
  title in gold with a small pennant, then its current stage's objectives. Each objective has a
  drawn box, ticked and dimmed when it is done. Up to four lines show; the box is no wider than the
  corner box's `BOX_MAX` (192 px), and a longer line ends in an ellipsis. A stage with no
  objectives shows the title alone. Like the item bar, the box grows faint while the hero stands
  under it (`ItemBar.fade_for()`'s rule).
- **T2. Which quest it shows** is pure, `QuestTracking.shown(chosen, quests, main)` in
  `core/quests/`:
  1. the quest the player chose, while it is active;
  2. else the main quest (`auto_start`), while it is active;
  3. else the first active quest in the quest log's order;
  4. else none, and the box hides.

  So a new game shows the main quest with no choice made. A finished quest gives way by itself.
- **T3. Choosing in the quest log.** A click reads a quest, as today. A click on the quest already
  highlighted (or Enter on it) tracks it, with the `menu_select` sound. The tracked quest has the
  pennant beside its title. A finished quest can't be tracked. The help line becomes "Click: read
  Click again: show on screen   Esc: back".
- **T4. The quest log tidied** (it is the page the tracker sends you to):
  - objectives get the same drawn boxes as the tracker, not "[ ]" and "[x]";
  - finished quests are greyed on a second label, as the workbench greys what can't be made,
    instead of being marked "(done)";
  - the help line says "Click: read" as the other menus do.
- **T5. Settings: "Quest tracker: On/Off"**, kept in `settings.cfg` with the others
  (`SettingsData.KEYS` gains `show_tracker`, on by default).
- **The save:** `GameState.tracked_quest: StringName` is written as `"tracked"` (the quest's id, or
  `""` when none was chosen), and **the version stays 6.** It is read with a default, as crafting's
  `home` and `found` are: a save without it reads `""`, and rule 2 then shows the main quest. A
  tracked id that names no quest is ignored. Tests:
  - the fixture `tests/fixtures/saves/v6_buildings_before_animals.json` loads with `tracked_quest`
    `""` and the tracker on the main quest;
  - `"tracked"` survives `to_dict()` and `from_dict()`;
  - an unknown id reads as `""`.
- **Events:** the tracker updates on `EventBus.quest_updated` and `quest_announced`, and when the
  setting changes, not every frame.

Done when: the tracker shows in every area that has a HUD, the quest log tracks with two clicks,
the save keeps the choice, `QuestTracking` and the save are tested, capture shots show the tracker
at three points of the main quest, and the suite is green.

## 5. Step 3: How to play

Pictures: `4_the_pause_menu_before_after.png` and `5_how_to_play_before_after.png`.

- **H1. A line in the pause menu: "How to play"**, after Quests. The menu goes from seven lines to
  eight: Resume, Save, Quests, How to play, Friends, Item bar, Settings, Quit to title. The box
  grows by a line.
- **H2. The page** has the quest log's shape: topics above the rule and the chosen topic's words
  below it. The mouse points and clicks, the wheel steps, and Tab or Esc go back (`MenuInput`,
  `MenuCursor`, `MenuPointer`). Five topics show and the list scrolls past them
  (`MenuCursor.window_top()`), with the count in the corner.
- **H3. The topics are data,** one file each in `data/help/` (`docs/data/help.schema.json`:
  `id`, `title`, `order`, `text`), so a new topic is a file. `DataRegistry` loads them as a new
  kind, `help`. The words may name a key by its action, in braces (`{attack}`, `{block}`,
  `{build}`; `{move}` gives "WASD"). `HelpText.fill(text, names)` (pure) puts in the key's name read
  from the input map, so a change in `tools/setup_input_map.gd` changes the page. Tests:
  - every brace names an action;
  - every topic's words fit the box (measured as `story_days_test.gd` measures the quest's stages);
  - the topics come in their `order`.
- **The seven topics,** drafted here for the user to read; the words are the step's to settle:
  1. **Controls:** walk, sprint (it spends energy), use what is in hand, the sword, talk / take /
     open, the item, the shield, food and pack, build, choosing on the bar, the menu.
  2. **Your day: energy, food and sleep:** a day runs from 06:00 to 02:00. Work and sprinting spend
     the green bar, and food brings it back (Tab). Sleep in your bed to wake rested. At 02:00, or
     with no energy left, you wake at home with half a bar and a tenth of your coins gone.
  3. **Farming:** till with the hoe, sow, water each morning (fill the can at the pond or a well).
     A crop grows a stage each watered morning and withers after two dry ones. Pick it with a right
     click; Tilda buys what you grow.
  4. **What you carry:** the bar and choosing on it, Food and Pack, dropping a stack, the menu's
     Item bar to arrange it, the chest at home.
  5. **Your land: building:** B on your farm, the build bar, left click sets down, right click
     takes up, and the workbench's Place and Build tabs.
  6. **Fighting:** the slash, the heavy blow, the spin, the lunge, the shield, the bow; hearts are
     your life, and food mends them.
  7. **Friends and favours:** talk each day, gifts, and what two, three and four marks bring.

Done when: the page shows every topic, its words are from data and fit, its tests pass, the pause
menu's tests carry eight lines, and the suite is green.

## 6. Step 4: tips the first time

Pictures: `1_a_game_begins_before_after.png` and `2_on_the_farm_before_after.png` (the "Tip" box at
the bottom left).

- **P1. A tip** is a small framed box at the bottom left, "Tip" in gold over at most two lines. It
  shows for 8 seconds, or until he enters another area, and then fades. One tip shows at a time,
  with 4 seconds at least between two tips. A tip never shows during a conversation, a menu, build
  mode or a fall, and never twice.
- **P2. The tips are data,** in `data/tips/tips.json` (a list, loaded as items are;
  `docs/data/tip.schema.json`). Each has an `id`, its `words`, an `order`, and `when`, made of one
  or more of five checks, all of which must hold:
  - `area`: he is in that area;
  - `holding`: an item id or item type is in hand;
  - `condition`: any condition of `CONDITIONS_AND_EFFECTS.md`;
  - `energy_below`: a number;
  - `from_hour`: "20:00", outdoors.

  `Tips.next(tips, context)` (pure, `core/help/`) picks the first unseen tip whose checks hold. Its
  tests cover each check, the order, and seen tips. A new tip is a line of data.
- **P3. Shown once:** `GameState.tips_seen` (a list of ids) is saved as `"tips_seen"`, **and the
  version stays 6.** A new game starts with none seen. **A save without the key counts every tip as
  seen:** a game begun before tips is no new player's, and the How to play page is there. Tests: a
  v6 fixture loads with every tip seen, a new game with none, and the list survives a save.
- **P4. Settings: "Tips: On/Off"** (`SettingsData`, on by default).
- **The first ten tips,** drafted for the user to read; the words are the step's to settle:
  1. In Hearthvale on the first stage of the main quest: "Your farm lies west, down the lane. Esc
     opens the menu: How to play is there."
  2. In the farmhouse: "Right click takes things, opens doors and talks. Your bed ends the day."
  3. The hoe in hand: "Face the field's clear corner and left click to till. The wheel or 1-9
     choose what is in hand."
  4. Seeds in hand: "Seeds go in tilled soil: face it and left click. Water them each morning, or
     they wither."
  5. The can in hand: "Left click on tilled soil to water it. Fill the can at the pond."
  6. The sword in hand: "Space or left click: slash. Press again for a heavy blow; hold and let
     go for a spin."
  7. Energy under 25: "You are tired, and slower. Eat (Tab) or go to bed."
  8. Outdoors from 20:00: "Night falls, and monsters grow bolder. Be in bed by 02:00."
  9. On the farm, carrying something to set down: "B opens build mode on your own land."
  10. In the quarry's hall: "Rocks want a pickaxe. Each floor's ladder down is in sight."

Done when: the ten tips show at their moments (capture shots), each only once, the setting turns
them off, the tests pass, and the suite is green.

## 7. What is not in this

- No arrow or marker in the world pointing to an objective. That would need a place for each
  objective in the quest data. It can be asked for later.
- No change to the corner box, the hearts, the energy bar, the dial, the item bar's slots, the Tab
  menu, the shops, the chest, the title screen or the ending.
- No new quests or story, and no change to a quest's words. The tracker shows the objectives as
  they are written.
- No new keys: How to play is reached from the pause menu.
- No new art. The pennant, the boxes and the bands are drawn in code, as the hearts are.
- No change to timing, hits, energy or prices.

## 8. Risks

- **Tests that count the menus.** The pause menu's seven lines (`menus_test.gd`,
  `bar_menu_test.gd`, `quit_save_test.gd`, `PauseMenu.BAR`'s place), the settings' five
  (`settings_data_test.gd`, `menus_test.gd`, `pointer_test.gd`), the quest log's "(done)"
  (`quests_test.gd`) and the key box's words (`item_bar_test.gd`, `build_mode_test.gd`) all change.
  Each step changes its own tests, and CLAUDE.md's lines on them are the coordinator's to update
  (the pause menu "has seven lines now").
- **Room on a 640 by 360 screen.** The corner box and the tracker reach about 115 px down the left
  side. The fade when he stands under it, the setting to hide it, and the four-line limit keep it
  from covering play. The tip box sits at the bottom left, clear of the item bar in the middle.
- **Tips can nag.** They are shown once each, at most one at a time, never in menus or
  conversations, and there is a setting to turn them off. An old save sees none.
- **Words.** The help topics and tips are new text. They are drafted here and settled with the user
  at steps 3 and 4. The project's rule is to write no content beyond what the step needs.
- **The HUD's performance.** The tracker, the name by the bar and the tips follow changes
  (`_follow_hud()`), not every frame, as the polish plan's rule asks.
- **Saves.** Two new keys, both read with a default: no version bump and no migration, as crafting's
  fields were added. Each step's tests load a v6 fixture to hold that.

## 9. Questions, each with a recommendation

1. **Which quest does the tracker show before the player chooses?** Recommended: the main quest
   while it lasts, then the first active quest (T2). Other: nothing until the player chooses one.
2. **How is a quest chosen for the screen?** Recommended: click it in the quest log, then click it
   again (T3). Other: a line "Show on screen" under the quest's words.
3. **Can the tracker be hidden?** Recommended: yes, "Quest tracker: On/Off" in Settings, on by
   default (T5).
4. **The key box at the top right:** recommended two true lines with the full list on the How to
   play page (U2). Other: keep three lines, corrected.
5. **Where does How to play go?** Recommended: a line in the pause menu after Quests (H1). Other:
   also on the title screen.
6. **Tips for an old save:** recommended none, since that game is no new player's (P3). Other: show
   them as for a new game.
7. **The order of the steps:** recommended 1 (easier to read), 2 (tracking), 3 (How to play), 4
   (tips). Other: tracking first.

## Step 1 as built (2026-12-04)

**Approved by the user on 2026-12-04** ("Approve", said in the coordinator session after the summary and the pictures). **Played by hand on 2026-12-06: "it feels right"** (from the working tree, with step 2 still uncommitted: no approval of step 2).

Built in a session of its own, as the plan wrote it. Pictures in `docs/progress/ui-help-quests/step-1/`:
capture shots 249 to 252, and shots 1, 117, 150 and 168 before (left) and after (right).

- **U1, the bands.** `TextBand` (`core/menus/text_band.gd`, pure): `rect_for(width, lines, centre_x,
  top, line_height)` for centred words and `rect_from(width, lines, left, top, line_height)` for words
  from a left edge; 5 px each side (`PAD`), 1 px above and below (`PAD_Y`), whole pixels, empty with no
  words. `WordBand` (`ui/word_band.gd`) is a `ColorRect` made a child of its label
  (`WordBand.behind(label)`), drawn behind it (`show_behind_parent`), so it hides and fades with its
  words and has no fade of its own; colour `(0.04, 0.03, 0.06, 0.6)`. The HUD fits it whenever the
  words change: `show_notice()`, `show_message()`, `set_prompt()` (which now returns at once when the
  words are the same), `show_build()`. Labels with bands: `Notice`, `Message`, `Prompt`,
  `BuildWords`, `HandName`. Tests read `hud.band_rect(&"notice" | &"prompt" | &"message" | &"build" |
  &"hand")`.
- **U2, the hint.** `AreaHud.PLAY_HINT` is the two lines; `_fit_hint()` sizes `HintPanel` to the
  words (`HINT_PAD` 5, `HINT_PAD_Y` 2): 233 by 26 px in play (it was 228 by 36), and fitted again on
  entering and leaving build mode, whose `BUILD_HINT` is unchanged. The hint's words moved a pixel left
  (`offset_right` -11) so the box hangs at 6 px from the right edge as it did. `hud.hint_rect()` for
  tests. The Controls page of step 3 is where the other keys go (Space, Q, F, B, the wheel).
- **U3, the name in hand.** `HandName.words(entry, count_of, names)` (`core/inventory/hand_name.gd`,
  pure): the name alone for what uses nothing up, "Name xN" for what is used up itself (seeds, bombs,
  the sprinkler), "Name (Ammo xN)" for the bow and the cans, "" for an empty hand. The HUD's label
  `HandName` (made in code, after the item bar) stands `HAND_NAME_GAP` (8 px) right of the bar, clear of
  its arrow, centred on the slots, for `HAND_NAME_TIME` (2 s), then fades over `HAND_NAME_FADE` (0.5 s),
  as faint as the bar when he stands under it, and hidden whenever the bar is.
  `AreaController._follow_hand_name()`, called from `_show_bar()` (so only when the pack, the hand or
  the bar changes, `_follow_hud()`'s rule), shows it when the id in hand changes, keeps its count true
  while it shows, and says nothing the first time it looks (arriving in an area is no change). The last
  seed used puts the sword in hand, and "Wooden Sword" shows. `hud.show_hand_name()`,
  `update_hand_name()`, `hand_name_text()`.
- **U4, the shortfall.** `Crafting.short_of(recipe, held)` (pure) gives a flag a need, in
  `need_lines()`'s order. `craft_menu.tscn` has `Panel/NeedsShort` over `Panel/Needs`, red
  (`AreaHud.BUILD_REFUSED`); a line is on one of them and blank on the other. `need_lines()` and
  `needs_text()` (both labels read together) are as they were; `short_lines()` and `short_flags()` are
  new.
- **Tests.** New: `tests/core/menus/text_band_test.gd`, `tests/core/inventory/hand_name_test.gd`,
  `tests/ui/readable_hud_test.gd`; `crafting_test.gd` gains the shortfall. `item_bar_test.gd` and
  `mouse_test.gd` carry the new hint words (`build_mode_test.gd`'s "WASD: move" still holds). The whole
  suite: 1,609 cases, 0 failures.
- **Not changed:** the corner box, the hearts, the energy bar, the dial, the item bar's slots, the
  save (still version 6), the data. Seen in capture shots, not played by hand.

## Step 2 as built (2026-12-04 to 2026-12-06)

Built in a session of its own, as the plan wrote it (T1 to T5 and the save). Pictures in
`docs/progress/ui-help-quests/step-2/`: capture shots 253 to 257, and shots 1, 61, 117 and 139
before (left) and after (right). **Played by hand from the title on 2026-12-06: "it feels
right".** **Approved by the user the same day** ("Approve, start step 3", said in the
coordinator session after playing it).

- **T2, which quest.** `QuestTracking` (`core/quests/quest_tracking.gd`, pure): `shown(chosen,
  quests, main)` (the choice while active, else the main quest while active, else the first active
  one in the log's order, else `&""`), `entry_of()`, `is_active()`, `can_track()` (an active quest
  only), `objectives_shown(objectives, room)` (all when they fit; else those done give way first,
  then the last) and `objective_words()` (" (optional)" after an optional one). `LINES` is 4,
  `OBJECTIVE_LINES` 3. `QuestRunner.main_quest()` is the quest that begins by itself;
  `Quests.tracked_id()` and `Quests.tracked_entry()` put the two together.
- **T1, the box.** `QuestTracker` (`ui/quest_tracker.gd`, a `PanelFrame` made in code by the HUD,
  `hud.tracker`): 5 px under the corner box (`AreaHud.TRACKER_GAP`), in line with it, its dark
  (0.55), the title in the notices' gold with the pennant after it, each objective after a drawn box
  (ticked in gold and its words dimmed when done), lines 11 px with a 1 px gap, 5 px in from the
  frame, no wider inside than `AreaHud.BOX_MAX` (each line's own label ends in an ellipsis). A
  stage with nothing to do shows the title alone; no quest hides it. It fades to `ItemBar.FADED` while
  the hero stands under it (`fade_for()`, called beside the item bar's). `QuestMarks`
  (`ui/quest_marks.gd`, pure geometry and two draw functions): the 7 px box, the tick, the pennant
  (a pole of 8 and a flag of 4, 3, 2, 1). The area works the tracker out again only when it is due
  (`AreaController._tracker_due`): on `quest_updated`, `quest_announced`, the new
  `EventBus.quest_tracked`, `flag_set`, `item_added`, `day_started` and any change of the pack's
  hash, once at the next `_follow_hud()` however much changed. `hud.show_tracker(entry)`,
  `hud.tracker_shown()`; for tests `tracker.shown_title()`, `shown_objectives()`, `shown_ticks()`,
  `shown_id()`, `pennant_at()`.
- **T3, choosing.** In the quest log a click reads a quest; a click on the quest the last click
  read shows it on the screen (`GameState.track_quest()`, the sound `menu_select`), and pointing
  first does not count as a click (`DECISIONS.md`). Enter (or E) on a quest shows it at once; on
  Back it goes back. A finished quest is refused, with no sound. The quest on the screen has the
  pennant after its title. `QuestLog.click(line)`, `confirm()`, `track_selected()`,
  `pennant_quest()`, `help_text()`. Help: "Click: read   Click again: show on screen   Esc: back".
- **T4, the log tidied.** No "[ ]" or "[x]": the journal is `Panel/Detail` and the objectives are
  `Panel/Objectives` under its last line, each after a drawn box (`shown_ticks()`). Finished quests
  are on `Panel/Done`, greyed, in the list's place, with no "(done)" (`greyed_lines()`;
  `shown_lines()` is both labels' lines). The marks are drawn by a `Marks` control over the whole
  log, after the box (not one of the box's parts: `polish_test.gd` wants those below the rule). The
  count moved up under the list, right, above the rule.
- **T5, the setting.** `SettingsData.SHOW_TRACKER` (`show_tracker`, on by default, kept in
  `settings.cfg` under `hud`), "Quest tracker: On", the sixth setting; the settings box had room for
  the seventh line and is unchanged.
- **The save.** `GameState.tracked_quest` is written as `"tracked"` (the id, or `""`); **still
  version 6**. Read with a default: a save without it, one that names no quest of the game, or not a
  word reads `""`. `GameState.track_quest(id)` refuses an unknown, unstarted or finished quest and
  emits `EventBus.quest_tracked` when the choice changes; `clear()` empties it.
- **Tests.** New: `tests/core/quests/quest_tracking_test.gd` (14), `tests/ui/quest_tracker_test.gd`
  (16: the box, a tick at the next look, worked out only on a change, the title alone, the
  ellipsis, done ones giving way, the fade, the choice and a finished one giving way, the setting,
  two clicks, pointing then a click, Enter and a finished quest, the marks in whole pixels, the save
  round trip, an unknown id, the fixture `v6_buildings_before_animals.json` loading with `""` and the
  main quest on the screen). Changed: `quest_runner_test.gd` (`main_quest()`),
  `settings_data_test.gd`, `menus_test.gd` (the seventh line, hiding the tracker), `quests_test.gd`,
  `story_days_test.gd` and `pointer_test.gd` (no "[ ]", no "(done)", the help line).
- **Found, not fixed:** `tests/ui/menus_test.gd` run on its own hangs at its second case
  (`test_the_keeps_window_goes_dark_on_the_title_once_the_game_is_finished`) and never ends; it does
  the same at 2208603, before this step. In the whole suite it passes. A run killed there leaves
  `slot_992.json` behind, and the next run's first title case then sees a "Continue".


## Step 3 as built (2026-12-06)

**Approved by the user on 2026-12-06** ("Approve, start step 4", shown the summary and the
pictures). Not played by hand.

Built in a session of its own, as the plan wrote it (H1 to H3 and the seven topics), and nothing of
step 4. Pictures in `docs/progress/ui-help-quests/step-3/`: capture shots 258 to 261, and the pause
menu before (shot 130, taken from a copy of the last commit) and after (258), and shot 222 on the
farm before and after.

- **H1, the line.** The pause menu has eight lines: Resume, Save, Quests, How to play, Friends,
  Item bar, Settings, Quit to title (`PauseMenu.HELP`, `&"help"`). Its box grows by a line (11 px:
  the panel is 220 by 237, 6 px higher and 5 px lower than it was); the note and the help line move
  down with it.
- **H2, the page.** `HowToPlay` (`ui/how_to_play.gd` and `.tscn`, `pause_menu.how_to_play`), a
  page of the pause menu in the quest log's shape, in a bigger box (300 by 232, `DECISIONS.md`):
  the heading "How to play", the topics above the rule, five at a time
  (`MenuCursor.window_top()`), the count in the corner ("1/8 v"), the chosen topic's words below
  the rule (nine lines of room), and "Click: read   Esc: back". The list ends with "Back". Pointing
  at a topic reads it, a click reads it, the wheel steps, a click on "Back", Tab or Esc go back to
  the pause menu, and resuming closes it. It works while paused. For tests: `shown_lines()`,
  `all_lines()`, `corner_text()`, `shown_words()`, `help_text()`, `click()`, `line_under()`.
- **H3, the data.** One file a topic in `data/help/` (`docs/data/help.schema.json`: `id`,
  `title`, `order`, `text`), loaded by `DataRegistry` as the kind `help` (`get_help()`,
  `entries(&"help")`), which refuses a topic without its fields, an `order` that is not a whole
  number, and a brace that names no action of the input map. `HelpText` (`core/help/`, pure):
  `fill(text, names)`, `braces(text)`, `is_known(name, actions)`, `names(events_by_action)` (the
  first key or mouse button of each action; "Left click", "Right click", "Wheel", "Esc"; a pad's
  are never named), the groups `{move}` ("WASD") and `{slots}` ("1-9"), and `in_order(topics)`
  (by `order`, ties by id). The page fills the words as it opens (`HowToPlay.key_names()` reads
  `InputMap`), so a change in `tools/setup_input_map.gd` changes the page.
- **The seven topics,** each checked against the code and the data (in the order they show; the
  keys as the page shows them):
  1. **Controls:** "WASD: walk   Shift: sprint (spends energy) / Left click: use what is in hand
     Space: sword / Right click: talk, take, open   Q: tool or item / F: shield up   Tab: food and
     pack / B: build mode, on your own farm / Wheel or 1-9: choose what is in hand / Esc: the
     menu, quests, saving and this page".
  2. **Your day: energy, food and sleep:** "A day runs from 06:00 to 02:00. Work, the sword and
     sprinting spend your energy, the green bar. Low on it, you are slower, and then you can't
     sprint. / Eat to get it back: Tab opens Food, and a click eats. Cook at the hearth in your
     farmhouse; some dishes mend hearts too. / Sleep in your bed to wake rested. Stay up until
     02:00, or run out of energy, and you wake at home with half your energy and a tenth of your
     coins gone."
  3. **Farming:** "Your field lies south of your farmhouse. Clear the weeds, rocks and logs first,
     with the sword, the pickaxe and the axe. / Till the soil with the hoe and sow seeds in it: with
     either in hand, face the soil and use Left click. Water it with the can each day; fill the can
     at water or at a Well. / A crop grows a stage each morning after a watering, and withers after
     two dry days. Pick it with Right click when it is ripe. Tilda sells seeds and buys what you
     grow."
  4. **What you carry:** "The bar at the bottom holds what you can have in hand: the sword, tools,
     seeds, the bow. Wheel or 1-9 choose; each thing keeps its slot. To arrange the bar, open the
     menu (Esc) and choose Item bar. / Tab opens two lists: Food, where a click eats, and Pack, all
     you carry. Choose a line in Pack to drop the whole stack at your feet; Right click takes it
     back. / A storage chest at home holds more. Make one at the workbench."
  5. **Your land: building:** "On your own farm, B opens build mode. Choose on the build bar with
     Wheel or 1-9, point with the mouse, Left click to set a thing down and Right click to take it
     up. The bar's first slot, the hand, lifts a thing to move it. / Things to set down are made at
     the workbench (its Place tab) or bought from Tilda. Its Build tab makes the kits for the Well,
     the Silo, the Coop, the Barn and the Shed: set one down and it stands the next morning."
  6. **Fighting:** "Space swings the sword (Left click too, with it in hand). Press again as it
     follows through for a heavy blow. Hold it through a swing and let go for a spin. Press it while
     sprinting to lunge. / With a shield, hold F: a blow from the front costs no hearts. Put the bow
     in hand and use Left click to shoot; it wants arrows. / Hearts are your life. Monsters may drop
     one, and some dishes mend them. Monsters out of doors grow bolder at night."
  7. **Friends and favours:** "Talk with the folk of Hearthvale each day. Once a day you may give
     each one a gift of food or something to cook with: talk, and choose "I brought you
     something." A gift they like counts for more. / Friendship grows in marks, five at the most;
     Friends in the menu shows them. At two marks a friend may teach you a recipe or ask a favour,
     and some ask one at three. At four each has a present for you. / A favour is a quest, kept in
     Quests."

  Checked: the day's ends (`time.json`), the costs and the two lines of 25 and 10
  (`energy.json`), a collapse and 02:00 (`GameState.collapse()`: half the bar, a tenth of the coins,
  30 at most, which the words leave out), sleep filling energy and hearts, the dishes that give
  hearts (cooked ones only), the field's place, `ToolUse` filling the can at any water and the
  Well, `farm.json`'s two dry mornings, the left click's fall-back to the sword
  (`AreaController.use_hand()`), the chest made at the workbench's "Make", Tilda's wares, the five
  kits, the four attacks, the shield's front, the slime's heart, the night's rules, and the marks
  in `friendship.json` and the eight villagers' conversations (a favour or a recipe at two, a
  favour at three for Tilda, Oda, Wenna and Edda, a present at four for all eight).
- **Tests.** New: `tests/core/help/help_text_test.gd` (7: filling, braces, names from events,
  the groups, known braces, the order) and `tests/ui/how_to_play_test.gd` (8: the topics in their
  order from data, every brace a key and filled in, every topic fits the box as `story_days_test`
  measures the quest log, the Controls' keys, the eight lines and the page opening from a click,
  pointing and the wheel and the scroll and Back, Tab and Esc and resuming, and the registry naming
  a bad topic, with the fixture `tests/fixtures/bad_help/`). Changed: `menus_test.gd` and
  `bar_menu_test.gd` (eight lines; the item bar's line is the sixth), `pointer_test.gd` (the
  lines after Quests one further down), `polish_test.gd` (the page's heading and frame with the
  other boxes'). `tools/capture.gd`: shots 258 to 261, and shot 222 steps five lines to the item
  bar.
- **Not changed:** the save, the quest log, the settings, the HUD, any other data.

## Step 4 as built (2026-12-06)

**Approved by the user on 2026-12-06** ("Approve step 4", shown the summary and the pictures).
Not played by hand. With it the plan is finished.

Built in a session of its own, as the plan wrote it (P1 to P4 and the ten tips), and nothing
beyond it but the sixth check, `carrying` (below). Pictures in `docs/progress/ui-help-quests/step-4/`:
capture shots 262 to 271 (each tip at its moment), shot 50 (the settings with "Tips: On"), and
shots 262 and 265 before (left, tips off) and after (right). Not played by hand.

- **P1, the box.** `TipBox` (`ui/tip_box.gd`, a `PanelFrame` made in code by the HUD, `hud.tip`):
  at the bottom left, 6 px from the screen's side and bottom (the corner box's margin), its dark
  as the tracker's (0.55), "Tip" in the `Heading` face (16, as every heading; the face shows it
  in capitals) over one or two lines at 8 px, 5 px in from the frame, as wide as its widest line
  and never wider inside than `WIDE_MOST` (204 px), so it stays clear of a full item bar (which
  starts at x 222). It shows for `SHOW_TIME` (8 s), fades over `FADE_TIME` (0.5 s), and the next
  may come `REST_TIME` (4 s) after it has gone. While he is busy (a conversation, a list, build
  mode, a fall or a collapse, on his way out: `AreaController.tip_busy()`) it is out of sight and
  its time stands still (`set_held()`); it comes back when he is free. Entering another area ends
  it (each area has its own HUD), and the rest is counted within an area. It grows faint while
  the hero stands under it, as the item bar and the tracker do. No sound.
- **P2, the data.** `data/tips/tips.json`, a list (`docs/data/tip.schema.json`), loaded by
  `DataRegistry` as the kind `tips` (`entries(&"tips")`), which refuses a tip whose words are
  more than two lines, whose `order` is not whole, whose checks name no area, item or item type,
  an unknown check, a bad hour or energy, a bad condition (checked as every condition is), and a
  brace that names no action of the input map. Each tip has `id`, `order`, `words` (two lines at
  most, broken by "\n"; keys in braces, filled by `HelpText.fill()` from the input map as the tip
  shows) and `when`: the plan's five checks (`area`, `holding`, `condition`, `energy_below`,
  `from_hour`, out of doors) and a sixth, `carrying` (an item id or type anywhere in the pack),
  which the ninth tip needs: a placeable is never in hand, and no condition asks for a type
  (`DECISIONS.md`). `holding` and `carrying` take an id, a type, or a list. `Tips`
  (`core/help/tips.gd`, pure): `next(tips, context)` (the first unseen tip in `order`, ties by
  id, whose checks all hold; the condition is asked last), `holds()`, `is_one_of()`,
  `minute_of()` (an hour before the day's start is after midnight), `in_order()`, `lines_of()`
  and `problems()`.
- **When it looks.** The area asks `Tips.next()` only when something has changed
  (`AreaController._tips_due`, at the next `_follow_hud()`): arriving, the hand, the pack, a
  talk or a list opening or closing, a flag, a quest, the minute, the energy by a whole point, a
  morning, the setting. It keeps asking while a tip can't show yet (busy, a tip showing, the rest
  after one), so a moment that came meanwhile is shown after. `tip_context()` is what it reads.
- **P3, the save.** `GameState.tips_seen` (ids, in the order shown) is written as `"tips_seen"`;
  **still version 6**. `GameState.see_tip(id)` marks one; a tip counts as seen the moment it
  shows. A new game has seen none. Read with a default: a save without the key (or with one that
  is not a list) has seen every tip there is, so an old game is not flooded with tips.
- **P4, the setting.** `SettingsData.SHOW_TIPS` (`show_tips`, on by default, kept in
  `settings.cfg` under `hud`), "Tips: On", the seventh setting; the settings box had room for the
  eighth line and is unchanged. Turned off, a tip showing goes at once, none shows, and none is
  marked seen, so turning it on again finds them.
- **The ten tips,** each claim checked against the code and the data (keys as the box shows
  them):
  1. `farm_lies_west`, in Hearthvale while the main quest is at its first stage (`settle`): "Your
     farm lies west, down the lane. / Esc opens the menu: How to play is there."
  2. `in_the_farmhouse`, in the farmhouse: "Right click takes things and talks to folk. / Use it
     on your bed to sleep and end the day." (The plan's "opens doors" is left out: doors are
     walked through.)
  3. `the_hoe`, a hoe of any tier in hand: "Face the field's clear corner; Left click tills. /
     Wheel or 1-9 choose what is in hand."
  4. `seeds`, seeds in hand: "Sow seeds in tilled soil: face it, use Left click. / Water them
     each day; two dry days kill them." (`farm.json`'s `wither_after` 2; a withered crop is dead.)
  5. `the_can`, a watering can of any tier in hand: "Face tilled soil and use Left click to water
     it. / Face the pond and use it to fill the can." (`ToolUse`: the can fills at water.)
  6. `the_sword`, a sword in hand: "Space: slash, and press again for a heavy blow. / Hold it
     through a slash and let go for a spin."
  7. `tired`, energy under 25: "You are tired, and slower. / Eat something (Tab) or go to bed."
     (`energy.json`'s `low` below 25: slower.)
  8. `night`, out of doors from 20:00: "Night falls, and monsters outside grow bolder. / Be in
     bed by 02:00, or wake at home poorer." (`night.json`; at 02:00 he wakes at home with a tenth
     of his coins gone.)
  9. `build_mode`, on the farm carrying a placeable or a kit: "B opens build mode here, on your
     own land: / set down what you have made or bought."
  10. `the_quarry`, in the quarry's hall: "Rocks below want a pickaxe; Tilda sells one. / Each
      floor's ladder down is in sight." (Tilda sells the Pickaxe; the ladder in sight since
      2026-12-03.)
- **Tests.** New: `tests/core/help/tips_test.gd` (12: each check, an id, a type and a list, the
  condition asked last, the hour into the small hours, every check at once, the order and ties,
  seen tips, the words filled, the data's problems) and `tests/ui/tips_test.gd` (15: the ten in
  their order from data, every brace a key and every line within the box, each tip the one its
  moment brings and never twice, the registry naming a bad tip with the fixture
  `tests/fixtures/bad_tips/`, the first tip of a new game at the bottom left in whole pixels and
  clear of a full bar and the tracker, its time and the rest before the next, never twice through
  another area and a save, none while in a list and the moment kept, the fade, tips at their
  moments in five areas, the setting off and on, the settings' eighth line, the save round trip,
  a save without the key, and the fixture `v6_buildings_before_animals.json` loading with every
  tip seen). Changed: `settings_data_test.gd` (seven settings) and `menus_test.gd` (the settings'
  lines). `tools/capture.gd`: shots 262 to 271 (`TIP_MOMENTS`), and every other shot is taken with
  every tip seen, so the older shots look as they did.
- **Not changed:** the save's version, the HUD's other parts, the How to play page, any other data.
