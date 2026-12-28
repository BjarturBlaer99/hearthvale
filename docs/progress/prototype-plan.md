# The small version: a prototype of three zones

**The main game since 2026-12-28**, on the user's word: asked whether the small version should be the main
game from now on, they answered "Yes, make it main".

**The user's request (2026-12-28), word for word, with three pictures:** "scrap everything you have done
and lets make a prototype a small version of the game that is well polished and has all the mechanics
make the game look excactly like the images just have these three zones and the bunker is the cats home
and has a garden but the city is outside the bunker stop using pixellab and handcraft everything or find
good assets that are free"

The pictures are `art/pixellab/old-city/concepts/street.png`, `hollow_door.png` and `garden_hollow.png`.
**The request is theirs; every choice of how is a working choice, not their approval, and theirs to
change.**

## What "scrap everything" was taken to mean

The old city plan's step 1, built the same day, is undone (commit 5d2e6f0): the big game is as it was at
the end of the wasteland pivot. The big game itself was not deleted. The prototype stands beside it, in
`prototype/`, as a Godot project of its own with a save folder of its own.

## What is in it

- **The bunker**, the cat's home: the bunk room and the room of the great round door, as in the picture,
  and a workshop with the stove, the workbench, the furnace and a chest.
- **The garden**, down the stairs: the blossom tree under the painted sun, 14 beds, a hen house.
- **The street**, outside the great door: the brick houses, the dead tram, the lamps, a fallen house to
  mine, and a bare lot over the road to dig and build on.
- **The mechanics:** walking, running, energy, thirst, hearts; day and night, sleep and collapse; a
  sword with four attacks, a shield, a bow, bombs; three kinds of engine and a boss, the Night Clock;
  clearing, tilling, sowing, watering, harvest; hens; searching, chopping, mining, digging, gathering;
  cooking (7), making (8), smelting (2), things to place (7); chests; a shop; three people, their
  friendship, presents and lessons; four skills; a story and four errands; a pushed crate and a plate;
  tips, help, settings; saving with a backup.
- **Not in it, of the big game:** the other maps and dungeons, sheep and cows, whole buildings, the
  mine's floors and lift, the drawn-over light of the big game's `ScreenEffects`, tool tiers.

## How the pictures were made

Drawn by Python scripts in `prototype/art_src/`, dot by dot. The three pictures were looked at and
measured, never copied into the game. No PixelLab, and nothing was downloaded. The tunes, the sounds and
the two typefaces are the big game's own, made by its code.

## Checked

- `tests/run_rules.gd`: 796 checks, no faults.
- `tests/play.gd`: the whole game played by script from the title to the ending, by keys and mouse, with
  different luck each time. The last fourteen runs all finished with no faults. On one of them he fell once and
  went on the next day.
- A frame takes at most 2.6 ms on this machine (60 frames a second allow 16.7).
- The big game ignores the folder: Godot says so on import, and none of its classes are taken in.
- **Played by the user (2026-12-28), into day 2:** all three zones seen, the three people met, the stairs to
  the garden opened. No script errors. Their words: "it looks so good!" That is about the look; they have
  said nothing yet of how hard the fights are or of the sound.
- **Not done:** no person has met the Night Clock or reached the ending. Those were played by the script.

## Found and put right while playing it by script

- The mainspring could be lost for good if he fell in the same moment as the Night Clock: what lies on
  the ground is now kept, and the spring waits where the Clock fell.
- More things could be held than the item bar had slots for: it has 11.
- A fall late at night could count twice.
- What he breaks on the Night Clock stays broken, should he fall and come back the next night.
- The ram's touch and rush cost less (1 and 2 half hearts), and heaps and bins hold a little more scrap.

Pictures: `docs/progress/prototype/`.
