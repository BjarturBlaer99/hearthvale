# A goal, and a loop that serves it (2026-12-28)

Step 3 of `cat-world-plan.md`. **All three of its pieces are built** (told at the end), on the user's "With the food
pot", "Build the next group" and "Build the last group". The user, after a short look at step 2: "it looks good and feels good but lets focus on the gameplay what is the
goal of the game and what is the game loop?"; and of the proposal below: "Yes, draw it up". From the story they asked for:
"the goal of the game is to restore society and it begins inside the bunker". **The works, costs, names and numbers are
working choices, theirs to change.**

Pictures, in `cat-world/step-3/`: `plan_table.png` (the screen), `bunker_growing.png` (today, halfway, finished),
`feast.png` (the ending). Drawn by `prototype/art_src/growing.py`; the screen with the game's own menu parts.

## What is wrong today
The goal is the garden's sun, which the script reaches on day 3. After it nothing gives a reason to go out: 8 things at the
workbench, and then what he finds is mostly for selling. Restoring society is told, not played.

## The goal
**Turn a shelter for four cats into a home for nine,** and sit down to a feast with all of them under the cherry tree.
How far he has come is seen by looking round the bunker, and by the row of nine paws at the plan table.

## The loop
Choose a work at the plan table, go out with one of the crew for what it needs, bring it home, build it. The bunker
changes, somebody new moves in, and he can do something he could not do before. Then choose again.

## The works
Three parts. A part opens when the one before it is done; inside a part he chooses the order. The garden's sun is open
from the start, as the Tall One is today.

| Work | What it needs | What it gives | Who comes |
|---|---|---|---|
| **A roof that holds** | | | |
| The plan table | 6 scrap, 2 wire, 1 logic chip | he can choose what to build | |
| Water in the pipes | 1 copper bar, 6 clay, 3 wire | the garden waters itself | |
| The kitchen | 12 stone, 8 clay, 12 scrap, 1 glass | a cooked dish every morning | Hazel, who cooks |
| **Light and fire** | | | |
| The star forge | 3 nova bars, 6 chips, 16 stone | bars are ready at once, not the next morning | Soot, a stray he drove off, who comes back hungry |
| The closed room | 3 shock charges, 20 wood, 40 fibre, 15 scrap | a fourth room with beds, one heart more, and whoever sits down in a fight is up sooner | Fern, who heals |
| The garden's sun | the sun core from the Tall One, 2 copper bars, 4 wire | the tree in full blossom, and crops ripe a day sooner | |
| **A home** | | | |
| The light over the door | 5 glass, 3 copper bars, 8 chips, 10 power cells | at night nothing wild comes nearer than the fallen tram | Dot and Button, two young ones who saw it |
| The school | 24 wood, 3 nova bars, 30 fibre, 30 scrap | his four skills grow twice as fast | |
| The feast | 2 pies, 2 stews, 2 soups, 2 loaves, 5 blossoms, everybody at home | the ending; then play goes on | |

"Water in the pipes" takes the place of the pipes made at the workbench today. The Tall One stops being the end and
becomes a big step in the middle.

## How long it takes
Reckoned with the game's own loot, 300 games each, for somebody who gathers this share of what the street holds in a day:

| Share | All the works but the feast | The slowest game |
|---|---|---|
| a third | day 16 | day 29 |
| half | day 11 | day 19 |
| two thirds | day 9 | day 12 |

A day is 14 minutes, so half is about two and a half hours. The first costs tried were lopsided: glass alone held the end
up for eight days while 180 scrap lay unused. Nights, selling and buying are not counted; they only make it quicker. It is
a reckoning, not play.

## Does the crew eat? The user: "With the food pot"
A pot in the kitchen, and each cat eats one portion a day: 4 at first, 9 at the end. A raw turnip is one portion, a stew
five. If the pot is empty nobody works that day; nobody starves. **For it:** the garden and the cooking matter every day,
and there is always a reason to go out. **Against it:** one more thing to see to. Without it all else stands.

## Building it
In three pieces, each played and shown before the next, as the three parts are: first the table, the water and the
kitchen with Hazel; then the forge, the closed room and Soot and Fern; then the light, the school, Dot and Button and the
feast. Old saves go on: `State.VERSION` goes to 3, and a sun already lit counts as built. New places for missions are step
4 and not in this.

## The first piece as built (2026-12-28)
Pictures of the game: `cat-world/step-3/built/`. **How it is done is working choices, theirs to change.**

- **The plan table** stands dark by the great door. Old Bram tells of it, and of what Tabbyhollow was made for, once he
  has told of the Tall One; mending it starts the errand "A Roof That Holds". On it are all nine works; the later ones
  can be looked at, and say that Old Bram is still drawing them. What he chooses is shown under the errand, with what he
  has and needs, whenever that changes or he stands still.
- **Water in the pipes** puts a steel basin where the rain barrel stood, and the tilled beds are watered every morning. It
  took the place of the Mist Line at the workbench; a save that had the Mist Line has the water.
- **The kitchen** puts tiles, a shelf and pans by the stove. The next morning Hazel stands by the great door. Spoken to,
  she moves in: a bunk, a place at the stove of an evening, and a hot dish in the box each morning. She doesn't come
  along outside.
- **The pot** starts with 12 portions. Each cat, himself among them, takes one each night. If there isn't
  enough, what there is goes, and nobody works until he has filled it: they sit by the empty pot and say so. As soon as
  there is enough they eat and get up again. Tilda still trades. It holds 40 at most.
- **Raw berries and mushrooms don't fill it.** With them the street alone fed everybody and the garden didn't matter.
  Reckoned over 14 days, 400 games each: somebody who searches half the street and grows nothing has 4 hungry nights,
  the first on day 8; with three beds of turnips, none.
- **Saves** are version 3. Copies of the user's save (day 1, 13:10) and of the older one from before the crew were opened
  and go on; their own files are unchanged.

### Known to be wrong, or left
- Nobody has played it by hand. The script takes two or three days over this piece once it sets about it.
- Building something has the workbench's sound, and Hazel speaks with the same voice as the others at another pitch.
- Food can't be taken out of the pot again.
- The main story still ends with the sun; the feast is the third piece.

## The second piece as built: Light and Fire (2026-12-28)
The user, asked "Do you want to play it before I build more?": "Build the next group". So it stands on the first piece
without their having played that; what they say of either may turn both. Pictures of the game: `cat-world/step-3/built/`.
**How it is done is working choices, theirs to change.**

- **The second part opens** when the table, the water and the kitchen stand. A new errand, "Light and Fire", tells of it.
  The third part still says that Old Bram is drawing it.
- **The star forge** (3 nova bars, 6 chips, 16 stone) stands where the brick furnace stood, and lights the floor before it.
  A bar is ready at once and still takes its ore and a power cell. What lay in the old furnace comes out of the new one.
  Coloured lights hang round the bunks.
- **Soot** is at the great door the next morning: a stray the cat once drove off and didn't chase. Spoken to, he gives
  back 25 chits that were never his. He carries a box from the door to the workshop and goes back for the next, all day,
  and some of what he drags in lies in the box in the morning: wood, stone, scrap, fibre, clay, copper ore or tins. The gaps
  on Tilda's shelves are filled. Until there is a bed for him he sleeps on the floor by the forge.
- **The closed room** (3 shock charges, 20 wood, 40 fibre, 15 scrap). Until then rubble lies at the end of the walkway, to be
  looked at. Cleared, the walkway goes on to a fourth room with four beds and a sick bed. He has one more heart, and one of
  the crew who sits down in a fight gets up by themselves after 7 seconds, not 14.
- **Fern** heard the bangs. She stands by the sick bed; spoken to while he is hurt, at any hour but the night, she gives him
  all his hearts back.
- **The garden's sun** takes 2 copper bars and 4 glow wire as well as the core. Old Bram says so beforehand, the plan shows
  it, and the sun itself says what is short; the core stays his. Under it every crop is ripe a day sooner. A sun that shines
  in an older save counts as built. The words after it no longer say that the game is over.
- **Food for seven,** reckoned over 21 days, 400 games each: who searches half the street and grows nothing goes hungry 11
  nights; three beds of turnips without the sun, 1; under the sun, none.
- **Saves** are version 4. Copies of the user's save (day 1, 13:10) and of the older one were opened and go on; their own
  files are unchanged.

### Known to be wrong, or left
- Nobody has played either piece by hand.
- Soot and Fern don't come along outside, and like Hazel each does one kind of work.
- Soot walks through whoever stands in his way, himself among them, as all the crew do.
- The forge has the old furnace's sound, the three bangs the workbench's, and the two new voices are the old one at other
  pitches.
- A crop that is half grown when the sun comes up may be ripe at once.

## The third piece as built: A Home (2026-12-28)
The user, asked "Shall I build the last group next?": "Build the last group". Built as shown in the table and the pictures
above. Pictures of the game: `cat-world/step-3/built/`. **How it is done is working choices, theirs to change.**

- **The third part opens** when the forge, the closed room and the sun stand. An errand, "A Home for Nine", tells of it, and
  gives 100 chits when it is done.
- **The light over the door** (5 glass, 3 copper bars, 8 chips, 10 power cells): a lamp over the great door, seen from inside
  and out in the street, where it lights his end of the road and throws a beam past the roofs. When night falls the strays
  this side of the fallen tram run off, the rest keep to their own end, and what comes after him stops at the tram. The Tall
  One minds it no more than it minds the ward beacons.
- **Dot and Button** are at the great door the next morning. Spoken to, they move in: two of the four new beds, a place by
  the pot and one under the tree. They are small and do no work. Until there is a school they play in the garden by day.
- **The school** (24 wood, 3 nova bars, 30 fibre, 30 scrap) fills the empty half of the fourth room: a lit board, books, a low
  table. All four skills grow twice as fast. Dot and Button are at the table by day, and Pip teaches them from two to five;
  what he was asked to do is still in the box in the morning.
- **The feast** (2 pies, 2 stews, 2 soups, 2 loaves, 5 blossoms) is laid at the plan table once all nine are at home and
  spoken to, last of all. It is the ending: the long table under the tree, a word from each of them, then a last page with
  the name, how many cats, which day, and what he has done. He sleeps, and play goes on the next morning. Nobody touches the
  pot that night, the coloured lights stay in the garden, and each of the crew has something to say of it.
- **Food for nine,** reckoned over 28 days, 400 games each: who searches half the street and grows nothing goes hungry 18
  nights; three beds of turnips without the sun, 7; under the sun, none.
- **Saves** are version 5. A game with the first two parts done is given the new errand.

### Known to be wrong, or left
- Nobody has played any of the three pieces by hand. The script takes about ten days over this one, most of them waiting
  for two pumpkins.
- By the end the garden grows far more turnips than nine can eat: the script had forty left over.
- Of an evening nine sit close together round the pot.
- Dot and Button don't come along outside, do no work, and say few things.
- The lamp and the school are built with the workbench's sound, the feast has the sound of something solved, and there is no
  music of its own for it.
