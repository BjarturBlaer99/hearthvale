# The game is called Tabbyhollow (2026-12-04)

The user's choice (2026-12-04): the game's name becomes **Tabbyhollow** (the hero is a tabby cat), and
**the village in the game keeps its name, Hearthvale**. Only the game's own name changes.

**Status: built (commit f982be6) and approved by the user on 2026-12-04 ("Approve", shown the
summary and shot 245). Not played by hand.**

## What changes
- The title screen's name: the `Title` label of `ui/title_screen.tscn`, text in the `Heading` face
  ("HEARTHVALE" to "TABBYHOLLOW"). The title's picture (`ui/title/backdrop.png`) paints no name, so no
  art changes.
- The window's title and the project's name: `project.godot`'s `application/config/name`.
- The docs where they name the game: the headings of `README.md`, `docs/GDD.md`, `docs/TECH_DESIGN.md`,
  `docs/ROADMAP.md` and `docs/ASSETS.md`; the GDD's opening lines ("Hearthvale began as...", "It is
  Hearthvale's own game"); `docs/ASSETS.md`'s "Hearthvale's own" (the game's own work); the title of
  `docs/data/conditions_and_effects.schema.json`; and comments that name the game
  (`tools/play_days.gd`, `tools/setup_input_map.gd`, a test's header).

## What stays
The village (the area, "Hearthvale" on the HUD, every villager's, sign's and quest's words, the ending's
"Hearthvale sleeps"), flags, area ids, class names, file names (`hearth_font.tres`,
`hearth_heading.tres`, `hearthvale.gpl`), the branch and the repository, `docs/HOMESTEAD.md` (the user's
request as written), and the history in `docs/progress/` and `docs/DECISIONS.md` (appended to, not
rewritten). `CLAUDE.md` is the coordinator's: the report says what should change there.

## The saves (the most important part)
Godot keeps `user://` at `%APPDATA%/Godot/app_userdata/<config/name>/` on Windows, so a new name alone
would move it and the player's save, its backup, the settings and the playtest slots would seem to vanish.
**The way chosen:** `application/config/use_custom_user_dir = true` with
`application/config/custom_user_dir_name = "Godot/app_userdata/Hearthvale"`. On Windows the custom
folder is `%APPDATA%/<custom_user_dir_name>`, and Godot keeps the slashes in it, so `user://` is the
very folder it was: nothing is moved or copied, and the player does nothing. Checked first in a scratch
project named Tabbyhollow (`OS.get_user_data_dir()` printed
`C:/Users/bjarturbg/AppData/Roaming/Godot/app_userdata/Hearthvale`). A copy at start-up was the other
way; it would have to decide what to do with two folders, and this needs no code.

A test (`tests/ui/game_name_test.gd`) holds the name on the title and in the project, the custom folder,
and that `user://` ends in `Godot/app_userdata/Hearthvale` on Windows. It reads paths only.

## Judgement calls
- "Hearthvale" in `ROADMAP.md`'s goal ("a vertical slice: Hearthvale, the countryside beyond it") is the
  village: kept.
- The ending's "Hearthvale sleeps" and "Thank you for playing!" are the village and name no game: kept.
- `README.md`'s description under its heading is out of date (an action-adventure), but rewriting it is
  beyond a rename: only the heading changes, with a line saying the old name.
- `docs/ASSETS.md`'s "Until then every row reads: *made in code by Hearthvale's own tool*": the game's own
  work, changed with the rest of "Hearthvale's own".
- `project.godot`'s `config/description` (an out-of-date line) names no game: kept.
- The palette's file name `hearthvale.gpl`, the fonts' `hearth_*`, the shim and tools' names: kept, as
  the task says.
- No capture shot of the title's name was in `tools/capture.gd` beyond its title shot; shot 245 is added:
  the title screen with the new name.
