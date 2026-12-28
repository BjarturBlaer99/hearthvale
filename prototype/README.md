# Tabbyhollow

The main game since 2026-12-28; it began as the small version, a prototype, and the folder keeps that
name. Three places: the **bunker** (the cat's home), its **garden**, and the **street** outside the great
door. A world of cats, long after the Bright War: the story and what is still to come are in
`docs/progress/cat-world-plan.md`. A Godot 4.7 project of its own: the big game never loads it, and its saves are in a folder of
their own (`%APPDATA%/Godot/app_userdata/Tabbyhollow Prototype`).

```powershell
godot --path prototype
```

| Key | What it does |
|---|---|
| W A S D, arrows | walk; Shift runs |
| Left click, Space | use what is in hand; again at once a heavy blow, held a spin, running a lunge |
| Right click, E | the crew, doors, heaps, the stove, ripe crops |
| Wheel, number keys | choose what is in hand |
| F | the force shield |
| R | drink from the flask |
| B | build, on the bare lot over the road |
| Tab, X, Esc | the pack; drop what is in hand; pause |

## Checks

```powershell
godot --headless --path prototype --fixed-fps 60 -s res://tests/run_rules.gd
godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd
godot --path prototype -s res://tests/shots.gd -- <folder>
godot --path prototype -s res://tests/speed.gd
```

`run_rules.gd` checks the rules, the data, the saves and that everything can be walked to (`-- part=1` to `part=3` for a
third of them). `play.gd`
plays the whole game from the title to the ending through the keys and the mouse (`-- seed=3` for
other luck, `-- part=1` to `part=7` for one part). `shots.gd` takes pictures and `speed.gd` times a
frame; those two open a window.

## Where things are

- `data/`: every item, recipe, price, quest, conversation, enemy and rule. Ids are the ones the first saves
  count by, so some are older than the names: `sweeper` is the stray, `moth` the shimmer, `ram` the
  shardback, `clock` the Tall One, `spring` the sun core, `coal` a power cell.
- `data/crew.json`: when and where the crew work, sit and sleep, what their work gives, how they fight.
- `data/works.json`: what can be built at the plan table, what each needs, and what is said at the feast. How much each food
  fills the pot is `fills` in `items.json`.
- `scripts/`: the game. `state.gd` is what is saved and every rule that needs no picture. `person.gd` is one of the
  crew at home, `mate.gd` the one who came along, `guest.gd` one of them at the feast, `plan_page.gd` the plan table's
  screen, `last_page.gd` the last page.
- `art_src/`: the Python scripts that draw every picture in `art/`, dot by dot. No PixelLab.
  `future.py` has the figures and the things, `ruins.py` the towers, signs and sky; the others put them
  into the game's sheets. `works.py` draws what the works add to the bunker, and the plan. `concepts.py` draws the concept pictures from the same functions.
- `audio/` and the two typefaces in `ui/` were made by the big game's own code.
