# The cat world: a new story for the main game (2026-12-28)

**Where it stands: steps 1 and 2 of 4 are built** (2026-12-28). After the pictures they were asked "Should I
start building the game from these pictures?" and answered "Yes, build it"; of step 2, "start on the crew in the
bunker". Steps 3 and 4 wait for their word.

## What the user asked for
Word for word:

> "i want to change the story, the world was in a nuclear war, the surface is apocolyptic and dangerous but
> the cat was able escape to the bunker, while the nucelar war was going on allong with other cats(its a cat
> world, no humans, instead of humans there are cats, ) so the goal of the game is to restore society and it
> begins inside the bunker, but the cat and his crew have to go on missions on the outside to gather
> resources, but the outside is full of savage cats(survivors of the nuclear war), monsters, and strange
> beings, eventually we are able to make a society in the bunker, keep the cherry blossom room. it will grow
> with a fake sun inside the bunker, also this happens in the very distant futures so the weapons and stuff
> and tech should be very futuristic."

Then: "create concept art fyrst".

Three questions were asked, and they chose:
- **The city:** "Old street, future ruins". Their street stays; dead future towers stand behind it.
- **Missions:** "In new places too". New places are added one at a time, each drawn and tested.
- **The crew:** "One comes with you". One cat follows him and fights beside him; the others live and work in
  the bunker.

## The pictures (`docs/progress/cat-world/`)
Drawn by script (`prototype/art_src/future.py`, the figures and things; `prototype/art_src/concepts.py`, the
scenes), over the game's own street, bunker and garden. No PixelLab, nothing downloaded.

| Picture | What it shows |
|---|---|
| `street_day.png` | The street by day: towers, a hover-tram, a crater, Tilda and the cat against strays and a shardback |
| `street_night.png` | The same street by night: the Tall One, shimmers, the force shield |
| `bunker.png` | The bunker as it might stand late in the game, with cats living and working in it |
| `garden.png` | The cherry blossom room under its machine sun |
| `crew_and_enemies.png` | The crew, the enemies and the weapons, with their names |

Draw them again, from `prototype/art_src`: `python -B concepts.py ../../docs/progress/cat-world`

## Working choices (not the user's words; all theirs to change)
- **The story.** Tabbyhollow is the bunker's name. The war is called the Bright War. The stores are nearly
  empty and the garden's sun is failing. It ends with a feast under the cherry tree.
- **The crew** are the three people the game already has, now cats: Old Bram (mends things, a long beam),
  Tilda (keeps the stores, fights heavy), Pip (young, quick, a scout).
- **The enemies,** each on the way of fighting an engine has today: stray (sweeper), shardback (ram), shimmer
  (moth, night only), the Tall One (the Night Clock; it swallowed the sun core the garden needs). A beaten
  stray drops what it carries and runs away: it is a cat, so it isn't killed.
- **The weapons and tools:** old arc blade, nova blade, pulse caster, force shield, shock charge, lamp drone,
  arc axe, pulse pick, light spade.
- **Restoring society:** a plan table in the bunker lists works. Each needs what missions bring home, changes
  the bunker to look at, and brings new cats in.

This lifts two of `CLAUDE.md`'s old lines, on the user's word: the cause is now a nuclear war, and ranged
weapons of the far future are in. The rest of that list still holds.

## The order
1. The new story, people, enemies, things and street, in the three zones there are. The player's save (day 2)
   must still load.
2. The crew living in the bunker, their work, and the one who comes along.
3. The plan table, the works and the new ending (`society-plan.md`). Built.
4. New places for missions, one at a time.

Each step ends with every check passing, pictures shown, and the user's word before the next.

## Step 1 as built
Fights, timing, hits, collisions, prices and numbers are what they were; the pictures, names, words and the
look of things are new. Every id, flag and quest step keeps its old name, so `State.VERSION` is still 1: a copy
of the user's save (day 2) was opened, and Old Bram's next talk gave what it should.

- **Crew:** Old Bram, Tilda and Pip are cats, in the places they had. Living in the bunker is step 2.
- **Enemies:** stray, shimmer, shardback, the Tall One (`art_src/foes.py`). A beaten stray drops its things and
  runs off; the others burst. The Tall One sits down and its eye goes dim when it can be hurt most.
- **Things:** arc blade, nova blade, pulse caster (it shoots light), force shield (a wall of light), shock
  charges, lamp drone (it flies at his shoulder), arc axe, pulse pick, light spade and hoe, mist can, light
  fence, glow post, ward beacon, power cells, nova ore and bars, logic chips.
- **Street:** the user's picture as it was, with signs of light, burned places that glow, a hover tram and supply
  pods; behind it a sky with dead towers, by day and by night, that moves half as fast as the street.
- **Garden:** a dead machine sun and weak cold lamps until the sun core is set. Then the sun comes up before his
  eyes, the tree fills with blossom, and petals fall for good.
- **Words:** the opening, all talk, quests, tips and the ending; "The story" is a page in How to Play.
- **Checks:** three new ones in `tests/rules.gd` (a beaten stray, the names an old save uses, no words of the old
  story). `tests/play.gd` was taught to walk to a sun core that fell far from him and to eat before going home.

### Known to be wrong, or left
- The towers show when he is on the pavement or near the fallen house; from the lower road the houses hide them.
- The bunker's rooms and the title picture are as they were (step 3 rebuilds the bunker).
- The sounds are the old ones: the Tall One and the caster still sound like a clock and a bow.
- Somebody with an older save never sees the new opening, only the page in How to Play.
- Nobody has played it by hand yet: only the script has.

## Step 2 as built
The plan is `crew-plan.md`; pictures of the game are in `cat-world/step-2/`. **How it is done is working choices.**

- **At home:** the crew work by day, sit by the stove from 19:00 (under the cherry tree once the sun is lit), sleep
  in the bunks from 23:00, and walk from one to the next through the rooms. Hours, places and work are data
  (`data/crew.json`). Nobody stands in the street any more; Tilda trades at home, or wherever she is with him.
- **Work:** two kinds each, asked for by "About your work". What they made lies in a box by his bunk in the morning.
- **One comes along** at "Come with me", until he sleeps or says "You go on home". They walk where he walked, go for
  what a blow can hurt just then, and sit down for 14 seconds when they have had enough, or until he helps them up.
  Tilda hits for 3 close by, Old Bram for 2 from afar, Pip fast and light, and Pip brings him what lies about.
- **Strays** go for whoever is nearer. The other enemies are as they were, and only hurt him.
- **The first day:** Old Bram is in the workshop and gives the shield before the great door will open. A new errand,
  "Nobody Goes Alone", shows both new things.
- **Saves:** `State.VERSION` is 2. A copy of the user's save (day 1, 12:20) was opened and went on at the same step.

### Known to be wrong, or left
- Fights are a little easier for two: the Tall One lasts the script about 20 turns, where it was 22 to 29. Nobody has
  played it by hand yet, so how hard it should be is a guess.
- Walking from place to place at home, the crew go through each other and through small things in the way.
- Whoever comes along can lose their way round a corner; after a moment they turn up again beside him.
- Shock charges don't hurt the crew. Only strays go for them, not the shardback, the shimmer or the Tall One.
- The bunker's rooms are the old ones, but for Tilda's shelves and the box: step 3 rebuilds them.

## Step 3 as built
The plan is `society-plan.md`: a goal, a home for nine and a feast, and a loop that serves it. The user chose it "With the
food pot". It came in three pieces, all told there: the plan table, the water, the kitchen with Hazel and the pot; on "Build
the next group" the star forge with Soot, the closed room with Fern, and the sun as a part of the plan; and on "Build the
last group" the light over the door with Dot and Button, the school, and the feast, which is the new ending. Step 4 waits
for their word.

## Known faults in the pictures
- They are pictures, not the game: how the fights feel is not shown by them.
- In the game the street is seen closer to the ground. For the towers to show, the view must rise there.
