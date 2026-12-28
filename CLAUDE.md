# CLAUDE.md: Tabbyhollow

**The main game is in `prototype/`** (the user, 2026-12-28, asked whether the small version should be the
main game from now on: "Yes, make it main"). A grey tabby cat, his bunker, its garden, and the dead city
outside the great door: a small post-apocalyptic survival RPG seen from above, in **Godot 4.7, typed
GDScript**, a project of its own with saves of its own. The folder keeps the name `prototype`.

**The big game** (the Godot project at the top of the repository: `core/`, `world/`, `gameplay/`, `data/`
and the rest) is kept as it stands, and nothing more is planned for it. Work on it only when the user asks
for it by name; its rules are `docs/BIG_GAME.md`, which was this file until 2026-12-28.

Read before writing any code:
1. `docs/GDD.md`, part 1: what the main game is
2. `docs/ROADMAP.md`, "The main game": what is built and what may come next
3. `docs/progress/prototype-plan.md`: how it was made, what it leaves out, what was checked
4. `prototype/README.md`: the keys, the checks and where things are

## What the user has said (each holds until they say otherwise)
- **Three zones:** "just have these three zones": the bunker, "the cats home", which "has a garden", and
  "the city is outside the bunker". Add a zone only on their word.
- **It looks like their three pictures** ("make the game look excactly like the images"):
  `art/pixellab/old-city/concepts/street.png`, `hollow_door.png` and `garden_hollow.png`. Of the result,
  after playing into day 2: "it looks so good!" New art stands beside those pictures and belongs with them.
- **No PixelLab:** "stop using pixellab and handcraft everything or find good assets that are free". Every
  picture is drawn by a script in `prototype/art_src/`. The three pictures are looked at and measured,
  never copied into the game. A free asset is fine by them; before downloading one, tell them the file,
  where it is from, its size and its licence, and ask.
- **"Well polished", with "all the mechanics":** a small thing finished rather than a large thing begun.
- They have said nothing yet of the fights, the sound, the numbers or the ending. **Every choice not
  quoted here is a working choice and theirs to change;** never write down an approval they did not give.

## How to work
- **Build only what the user asks for.** Ask before adding a zone, a mechanic, a person or a creature.
  Scope creep is the main risk on this project.
- Before a larger piece of work write a short plan in `docs/progress/`. After it, add what was done and what
  is known to be wrong to `docs/progress/LOG.md`, and design choices to `docs/DECISIONS.md`.
- At the end of a piece of work every check passes, new rules have checks, the work is committed by explicit
  paths (never `git add -A`: the tree holds untracked files of other work), and the user is shown pictures.
  **Push only when asked.**
- **Write to the user in plain words:** what changed on the screen, not how the code did it.
- Say so before a game window opens and plays by itself for more than a minute.

## Never
- **Never change `config/name` in `prototype/project.godot`.** The player's saves lie in a folder called
  after it: `%APPDATA%/Godot/app_userdata/Tabbyhollow Prototype/saves`. A check holds it. What the player
  sees is "Tabbyhollow" (the window's title is set in `main.gd`, the title picture says the name).
- **Never write to the player's saves from a test or a tool.** Each points `Game.folder` at a folder of its
  own (`user://test_...`). A change to what is saved must still load the player's save: `State.VERSION`
  goes up with a step that carries the old one over, and a check.
- **Never touch the big game's saves** (`%APPDATA%/Godot/app_userdata/Hearthvale`) or its
  `use_custom_user_dir` and `custom_user_dir_name`.
- Do not hand-edit `.import` files or anything under `.godot/`.
- **It is Tabbyhollow's own game.** Near to the games the user named in feeling, never in their things: no
  atomic war or its fallout as the cause, no numbered shelters and no "vault", no cog-shaped door, no blue
  and yellow suits, no mascot, no wrist computer, no bottle caps as money, no walking suits of armour, none
  of those games' creatures, groups or places, no crafting grid, no slowed-time aiming screen. No firearms.
  Of each new name, creature or screen ask: would someone who knows those games think it was taken from one?
- Do not make the art change timing, hits or collisions.

## Commands
```bash
# Play
godot --path prototype
# After adding or changing a picture, a sound or a script with a class_name
godot --headless --path prototype --import
# The rules, the data, the saves, and that everything can be walked to (about 5 s; exit 0 = all well)
godot --headless --path prototype --fixed-fps 60 -s res://tests/run_rules.gd
# The whole game played by script from the title to the ending (about 30 s; seed=<n> other luck, part=1..4 a part)
godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd
# Pictures (needs a window; or only those named), and how long a frame takes (needs a window)
godot --path prototype -s res://tests/shots.gd -- <folder> [title street garden ...]
godot --path prototype -s res://tests/speed.gd
# Draw a picture again after editing its script (run from prototype/art_src)
python -B street.py
```
**This machine:** Godot 4.7.2. `godot` is a shim, `godot.cmd`, on the user PATH (new shells only), in
`C:\Users\bjarturbg\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\`;
use `Godot_v4.7.2-stable_win64_console.exe` there for output that can be read. Python is `C:\Python313\python`
(with PIL). In PowerShell 5.1 never edit text with `Set-Content`: it adds a byte-order mark.

## How it is built (`prototype/`)
- **Data, not code:** items, recipes, prices, quests, conversations, engines, tips and every number are in
  `data/*.json`, read by `Db`. A new item, dish, ware or conversation is data and a picture.
- **`state.gd`** (`State`) is everything that is saved and every rule that needs no picture; it knows nothing
  of scenes. Change the game's facts through it.
- **`main.gd`** holds the zone, the clock, sleep, the fades and what is open over the game. It stops the zone
  (`process_mode`) while a menu, a conversation or a fade is on. **`zone.gd`** is a zone: its picture, the
  ground (`floor_rect`, `solids`, `can_stand`, `slide`), its things (`Thing`) and its engines (`Foe`);
  `zone_bunker.gd`, `zone_garden.gd` and `zone_street.gd` lay out the three.
- **`hud.gd`, `menu.gd`, `talk.gd`, `title.gd`** draw the screen; `ui.gd` has the writing and the boxes.
  Every list takes the keys, the wheel and the mouse's pointer. Words over the world lie on a dark band.
- **Night** is a `CanvasModulate` tint with `PointLight2D`s in `BLEND_MODE_MIX`: a lamplit spot goes to its
  lamp's colour, so lamps that overlap never burn out white.
- **The big game ignores `prototype/`** because it has a `project.godot` of its own; keep it that way.

## Things that have gone wrong
- `Art` keeps every texture it hands out: one that nobody holds is freed, and draws as a white box.
- A script's own errors don't fail `play.gd`: look for `SCRIPT ERROR` in its output as well as its exit code.
- `play.gd`'s hands (`tests/bot.gd`) are clumsier than a person's. When it loses a fight, see what hit it
  before making the engine weaker.
- What lies on the ground is saved (`State.lying`). Anything the story needs must be findable again if he
  falls while it lies there, as the mainspring is.
- "ObjectDB instances were leaked at exit" after a check is harmless.

## Code conventions
Typed GDScript everywhere (`var hp: int = 10`, typed signatures); snake_case files and functions, PascalCase
classes, UPPER_SNAKE constants; one job to a script; no addons.
