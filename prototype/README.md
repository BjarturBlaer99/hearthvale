# Tabbyhollow

The main game since 2026-12-28; it began as the small version, a prototype, and the folder keeps that
name. Three places: the **bunker** (the cat's home), its **garden**, and the **street** outside the great
door. A Godot 4.7 project of its own: the big game never loads it, and its saves are in a folder of
their own (`%APPDATA%/Godot/app_userdata/Tabbyhollow Prototype`).

```powershell
godot --path prototype
```

| Key | What it does |
|---|---|
| W A S D, arrows | walk; Shift runs |
| Left click, Space | use what is in hand; again at once a heavy blow, held a spin, running a lunge |
| Right click, E | people, doors, heaps, the stove, ripe crops |
| Wheel, number keys | choose what is in hand |
| F | the shield |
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

`run_rules.gd` checks the rules, the data, the saves and that everything can be walked to. `play.gd`
plays the whole game from the title to the ending through the keys and the mouse (`-- seed=3` for
other luck, `-- part=1` to `part=4` for one part). `shots.gd` takes pictures and `speed.gd` times a
frame; those two open a window.

## Where things are

- `data/`: every item, recipe, price, quest, conversation, engine and rule.
- `scripts/`: the game. `state.gd` is what is saved and every rule that needs no picture.
- `art_src/`: the Python scripts that draw every picture in `art/`, dot by dot. No PixelLab.
- `audio/` and the two typefaces in `ui/` were made by the big game's own code.
