# The crew at home, and the one who comes along (2026-12-28)

Step 2 of `cat-world-plan.md`. The user: "start on the crew in the bunker". From the story they asked for: "the
cat and his crew have to go on missions on the outside to gather resources"; asked how the crew should be, they
chose "One comes with you". **How it is done, below, is working choices, theirs to change.**

## What it is
1. **They live in the bunker.** Old Bram in the workshop, Pip in the bunk room, Tilda and her shelves by the
   great door. They work by day, sit together from 19:00 (under the cherry tree once its sun is lit), and
   sleep in the bunks from 23:00. They walk from one place to the next. Nobody stands in the street any more.
2. **Each has work.** Two kinds each; he asks them which to do. What they made lies in a box by his bunk in the
   morning.

   | Who | Work |
   |---|---|
   | Tilda | goes through the stores (one thing found); bakes (a loaf) |
   | Old Bram | takes old machines apart (a chip and scrap); winds pulse darts (5) |
   | Pip | sends his little drone up the vent (one find); minds the garden (waters the beds, strokes the hens) |

3. **One comes along.** "Come with me", said to any of them; "You go on home" ends it. One at a time. Whoever was
   out with him that day did no work, so it is a choice.
   - **Tilda** hits slowly and hard, close by. **Old Bram** stands back and shoots a long beam. **Pip** is quick and
     light, and picks up what lies about.
   - Strays go for whoever is nearer. A cat of the crew who has had enough sits down a while and gets up again:
     nobody dies.
4. **The first day** changes a little: Old Bram is at home, so he gives the shield before the great door is opened,
   and a small quest, "Nobody Goes Alone", shows both new things.

## What it does not do
The bunker itself is rebuilt in step 3 (the plan table, the works, more cats). No new places, no new enemies. The
fights of the enemies stay as they are, but for whom a stray goes for.

## Saves
New things to remember: who comes along, how hurt they are, who was out, each one's work, what lies in the box.
`State.VERSION` goes to 2 with a step that carries a version 1 save over. In the main quest "speak to Old Bram"
now comes before "look outside"; the step moves a save that stands on either of the two.

## Checked by
New checks in `tests/rules.gd`: a version 1 save loads; the work is done, and not by the one who was out; every
place they stand in at every hour leaves everything within reach; one comes along through the doors, strikes,
sits down and gets up; a stray turns to the nearer one. `tests/play.gd` plays the new first day and takes one
along. A copy of the user's own save is opened.
