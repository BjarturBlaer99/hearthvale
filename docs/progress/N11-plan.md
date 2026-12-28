# N11: sound, help and balance (the wasteland pivot's eleventh and last phase)

Written 2026-12-23, before anything is built. The user's words: "now finish every phase dont stop
unless i tell you to or the game is fnished". So this phase is built to its end with no stop for a
review, and **every choice in it is a working choice, not the user's approval, and theirs to
change.** The pivot's plan gives N11 as: "New tunes baked in code for the main places; How to play
and the tips reworded; ten days played by `tools/play_days.gd` with a report; the numbers settled
with you."

## 1. New tunes

Seven tunes, made in code by `tools/audio/make_audio.gd` as the baked ones always were, for the
places a player spends the game in. One small phrase, the **hearth phrase** (four rising notes and a
step back), is in the title's tune, the holdout's and the steading's, and comes broken up in the
Ploughlands', so the places belong to one valley.

| Tune | Where it plays | What it is for |
|---|---|---|
| `title` *(its own at last; it fell back to the village's)* | The title | The hearth phrase alone, slow, over a long low note: one light in a wide dark |
| `village` | Hearthvale and its houses | The holdout: warm but tired, plucked strings over a slow bass, no drums |
| `homestead` | The steading, the farmhouse and its buildings by day | The same phrase in a lighter key, the most hopeful tune of the seven |
| `homestead_night` | The steading after dark | The steading's tune in long notes, the quietest of all |
| `countryside` | The South Field, the North Fields, the Old Wood by day | Walking out: a steady plucked pulse, a low drum far off, wind under it |
| `ploughlands` *(new id)* | The Ploughlands by day | Wide and empty: long notes far apart, wind, a slow iron knock like a cooling engine |
| `night` | Every place out of doors after dark, the steading apart | Watchful: a low drone, a few high notes, wind, no drums |

- **What the tool gains:** a plucked string, a soft reed-like pad, wind, an iron knock, and an echo
  whose tail runs over the loop's end into its beginning, so a tune joins itself. The songs are twice
  as long as the old ones (16 bars, or 12 for the slowest), so they come round less often.
- **How they stand against the pack.** xDeviruchi's pack was the user's own request of 2026-12-01,
  and the pivot's plan, approved on 2026-12-16, says new baked tunes for the main places. Both are
  kept: `data/rules/music.json` gains a word for a tune, `"plays": "baked"`, and the seven have it;
  **the pack still plays in the marsh, the quarry, the dungeons, both boss fights and the ending.**
  The pack's track, loop and gain stay in the data beside the word, so taking one word out gives a
  place its pack tune back. The Ploughlands' has no pack tune of its own and names the countryside's.
- **The credit stays** on the title and the ending, since the pack still plays.
- **Nobody can hear them here.** What is measured: each tune's length, that every part is as long as
  its song, the step across the loop's seam against the steps inside the tune, the loudest sample
  (no clipping), the average loudness against the old baked tune it replaces, silence at no point
  longer than two seconds, and no steady offset. Whether they are any good is for the user's ears.

## 2. How to play (ten pages; eight before)

The order is a new player's: water and thirst come before the field. Three pages are new or split
(`first_days`, `searching`; `your_day` loses its field words); no id is renamed.

**1. Controls** (`controls`)
> {move}: walk   {sprint}: sprint (spends energy)
>
> {use_hand}: use what is in hand   {attack}: blade
>
> {interact}: talk, take, open, search   {use_item}: tool or item
>
> {block}: shield up   {drink}: drink   {item_menu}: food and pack
>
> {build}: build mode, on your steading and in the wilds
>
> {slot_next} or {slots}: choose what is in hand
>
> {pause}: the menu, quests, saving and this page

**2. Your first days** (`first_days`)
> Your steading lies west of Hearthvale, down the lane past the last cottage. Flask, axe, hoe, can and seeds wait inside the farmhouse door.
>
> The quest "One Hearth More" is your guide: a seed, sweet water, scrap, a shovel, a fire of your own. The box in the corner shows its next step, and Quests in the menu ({pause}) tells the whole of it.
>
> None of it has to wait for the rest. Go where you like, and be in bed by 02:00.

**3. Water and thirst** (`water`)
> The blue bar is your thirst. The day and your work run it down. Thirsty, all work costs more energy; it never costs a heart.
>
> {interact} at a well drinks and fills your flask with sweet water: Hearthvale has one, and your steading can. {drink} drinks from the flask.
>
> Ponds, ditches and the marsh give ditch water, too foul to drink. Boil it at your hearth or at a Watch Fire.

**4. Energy, food and sleep** (`your_day`)
> A day runs from 06:00 to 02:00. Work, fighting and sprinting spend your energy, the green bar. Low on it you are slower, and then you can't sprint.
>
> {item_menu} opens Food, and a click eats. Cook at your hearth; some dishes mend hearts too. Eat every day, or the night gives back less.
>
> Sleep in your bed. Stay up until 02:00, or run out of energy, and you wake at home with half your energy and a tenth of your chits gone.

**5. Searching and digging** (`searching`)
> A glint marks something the old days left. Face it and use {interact}: trunks, engine husks and great hulks give once, a scrap heap again in a few days.
>
> Four Scrap and two Wood make a Shovel at your workbench. With it in hand, {use_hand} digs open ground in the wilds: clay, stone, now and then more. Dug earth stays dug.
>
> The axe cuts wood, a blade cuts scrub, and a pickaxe breaks rock. Tilda sells one; the Old Quarry lies past the North Fields.

**6. Building** (`building`)
> {build} opens build mode on your steading and in the wilds. Choose with {slot_next} or {slots}, point with the mouse, {use_hand} to set down, {interact} to take up. The first slot, the hand, moves things.
>
> The workbench's Place tab makes walls, a door, a chest and a Watch Fire, which boils water. There is no bed out there.
>
> Its Build tab makes the Well, the Silo, the Coop, the Barn and the Shed, for your steading alone; each stands the next morning.

**7. Your field** (`farming`)
> Your field lies south of the farmhouse, across the road. Clear scrub with a blade, timber with the axe and rock with the pickaxe.
>
> Till the soil with the hoe and sow seeds in it: with either in hand, face the soil and use {use_hand}. Water it with the can each day; ditch water does for crops.
>
> A crop grows a stage each morning after a watering, and withers after two dry days. Pick it with {interact} when it is ripe. Tilda sells seeds and buys what you grow.

**8. What you carry** (`carrying`)
> The bar at the bottom holds what you can have in hand: blades, tools, seeds, bows. {slot_next} or {slots} choose; each thing keeps its slot. To arrange the bar, open the menu ({pause}) and choose Item bar.
>
> {item_menu} opens two lists: Food, where a click eats, and Pack, all you carry. Choose a line in Pack to drop the whole stack at your feet; {interact} takes it back.
>
> A storage chest at home, or a Field Chest in the wilds, holds more.

**9. Fighting** (`fighting`)
> {attack} swings your blade ({use_hand} too, with it in hand). Press again as it follows through for a heavy blow. Hold it through a swing and let go for a spin. Press it while sprinting to lunge.
>
> Hold {block} behind a shield: a blow from the front costs no hearts.
>
> The Bow shoots Arrows, the Spring Bow Shard Arrows. A blade made from scrap hits harder or reaches further, and tires you more.
>
> Hearts are your life. Out on the dark roads, monsters are more and bolder at night.

**10. People and favours** (`friends`)
> Talk with people each day, in Hearthvale and beyond it. Once a day you may give each one a gift of food or something to cook with: talk, and choose "I brought you something." A gift they like counts for more.
>
> Friendship grows in marks, five at the most; Friends in the menu shows them. At two or three marks a friend may teach you something, tell you something or ask a favour. At four each has a present for you.
>
> Those who live out of doors go in at 20:00.

## 3. Tips (nineteen; fifteen before)

A save remembers the tips it has shown by id, so the ids stay (`farm_lies_west` too).

| | Id | Words | |
|---|---|---|---|
| 1 | `farm_lies_west` | Your steading lies west, down the lane. / {pause} opens the menu: How to play is there. | reworded |
| 2 | `wrong_way` | Your steading is the other way: west of / Hearthvale, past the last cottage. | new |
| 3 | `in_the_farmhouse` | {interact} takes things and talks to people. / Use it on your bed to sleep and end the day. | reworded |
| 4 | `the_hoe` | Face the field's clear corner; {use_hand} tills. / {slot_next} or {slots} choose what is in hand. | kept |
| 5 | `seeds` | Sow seeds in tilled soil: face it, use {use_hand}. / Water them each day; two dry days kill them. | kept |
| 6 | `the_can` | Face tilled soil and use {use_hand} to water it. / Face the pond and use it to fill the can. | kept |
| 7 | `the_sword` | {attack}: slash, and press again for a heavy blow. / Hold it through a slash and let go for a spin. | kept |
| 8 | `tired` | You are tired, and slower. / Eat something ({item_menu}) or go to bed. | kept |
| 9 | `night` | Night falls: monsters are more, and bolder. / Be in bed by 02:00, or wake at home poorer. | reworded |
| 10 | `build_mode` | {build} opens build mode here, on your own land: / set down what you have made or bought. | kept |
| 11 | `the_quarry` | Rocks below want a pickaxe; Tilda sells one. / Each floor's ladder down is in sight. | kept |
| 12 | `the_flask` | {interact} at a well drinks and fills your flask. / {drink} drinks from it. Pond water wants boiling. | kept |
| 13 | `thirsty` | You are thirsty: all work costs more energy. / {drink} drinks from your flask; wells refill it. | kept |
| 14 | `searching` | A glint marks something the old world left. / Face it and use {interact} to search it. | kept |
| 15 | `the_shovel` | Face open ground in the wilds; {use_hand} digs. / Dug earth stays dug, and may hold something. | kept |
| 16 | `the_camp` | {build} builds out here too, on open ground: / walls, a door, a chest, a fire to boil water. | kept |
| 17 | `the_gleaners` | Gleaners camp in the old walls north of the / road. By night they walk in to Hearthvale. | new |
| 18 | `scrap_blade` | {use_hand} and {attack} both swing this blade. / It tires you more than a sword does. | new |
| 19 | `the_spring_bow` | This bow shoots Shard Arrows, and no others: / Lamp Glass and Wood at your workbench. | new |

**Is a new player pointed west?** The user's own first walk went east to Willowmere. Today the first
tip says so for eight seconds, the journal says so if the log is opened, and the box that is always
on the screen says only "Take the flask". Three changes: the box's line is **"Take the flask in your
farmhouse, west"**; the first tip says "steading"; and a new tip, `wrong_way`, speaks once if he
walks into any other land with nothing taken. No sign, arrow or marker is added.

## 4. The ten days

`tools/play_days.gd` presses real keys at life's speed, from the title's "New game", as in the
Homestead's report. It keeps its save slot (956) and looks at the game only to decide what to press.

| Day | Route | What it is for |
|---|---|---|
| 1 | West: flask, axe, hoe, can, seeds; five seeds sown and watered. The sword and the shield. The well. Wenna's shuttle. The South Field: tampers, everything that glints. Wood. Home: the Shovel if it can be made | how far the guide gets in a day; the first scrap |
| 2 | The South Field with the shovel until there is clay; stone, wood, fibre; the Watch Fire, made, set down out there with two walls; ditch water boiled and drunk | what a dig pays; the camp |
| 3 | The first harvest and Tilda. Oda's basket. The road east: Maud, Nell, the waystation's trunks, the nearer heaps, a gift each | the gleaners; what the Ploughlands pay |
| 4 | Bram. The pickaxe. The quarry from the top | the guide's end; the quarry in the new game |
| 5 | The quarry's middle floors; the furnace | iron and coal |
| 6 | The Ploughlands to their far end: the hulks, the four weapons that lie there; gifts; home after dark | thirst on a long day; the night; the camp's trust |
| 7 | The field: harvest, clearing, seed, the Well | coins |
| 8 | The three countryside maps searched again (the heaps are back), dug, fought over with each blade in turn; the evening of it after dark | each weapon beside the sword; nights |
| 9 | The quarry with the best pickaxe | as the older reports' late day |
| 10 | The field; everything sold; after dark one of the three roads | coins at the end; the lamps |

**What the script can't do** is written in its report as SETUP or SKIP: it does not solve the keep's
or the crypt's puzzles, so what they give (the Lantern; the lamps lit again) is handed over on the
day it is wanted, and said so.

## 5. What is measured

Each day: the hour he went to bed; energy spent, on what, and eaten; thirst's lowest, drinks, wells,
how long he was thirsty; chits in and out; each thing searched and dug and what it gave; what was
made; hearts lost, falls, and where; marks with each person; the main quest's step at dusk. Over the
ten: the day each guide step was done; the day the camp's trust opened; scrap, wire, glass and clay
found and used; blows and energy to fell each monster with each weapon.

**The numbers it can settle** (the lists N4 to N10 left): thirst's pace and the flask; the unfed
night; Tilda's daily limits; the four search tables and the heap's days; the dig table and its
energy; the camp's costs; the three weapons (the Pike's spin and the Blade's effort first), Shard
Arrows a making; the trust's two marks; the night's monsters; and **decision 7b, what a fall in a
fight costs.** The rule: a number is touched only where the report shows a fault, as little as
mends it, with its reason; a table gives before and after; the days it touches are played again.

## 6. Tests
Every page and tip measured in its box, and its keys; no page or tip with a word of the cosy game or
another game's; each new tip at its moment and not at others; `wrong_way` in each land and never
after the first step; the tracker's line inside its box; `"plays"` read, refused when wrong, and both
ways with the pack and without; each tune's length, seam, level and gaps read from the baked file;
each place's tune; whatever the numbers change. Then planted bugs, one at a time, in scratch copies.

## 7. Steps (a commit after each)
1. This plan. 2. The tunes. 3. Help, tips and the tracker's line. 4. The script taught. 5. The ten
days and the report. 6. The numbers and the days played again. 7. Stricter tests after planted bugs.
8. The pictures (from 423). 9. The documents and "As built", with **what is still open in the whole
pivot**.

## Not in this phase
New areas, people, quests, monsters, dungeons, items or recipes; new sounds; a tune for each floor or
house; a shop or a favour at the waystation; safer roads once the lamps are lit; a bed in the wilds;
voices; a sign or a marker to the steading; any art (none is needed; PixelLab is not used unless a
picture proves missing); anything on the pivot plan's "Not in the pivot" list; the parked loose ends
(the sword's steps 3 and 4). The save stays version 7.

# As built (2026-12-23 and 2026-12-24)

**Every choice is a working choice, not the user's approval, and theirs to change.** Nobody has heard
the tunes or played any of it by hand. No PixelLab generation was spent. The save is still version 7.

## What changed in play
- **Seven new tunes** (section 1), as planned. Title 50.5 s, Hearthvale 40.0, the steading 45.7 and by
  night 48.0, the countryside 35.6, the Ploughlands 43.6, the night 45.7. All are a little quieter than
  the baked tunes they stand in for. **The pack still plays** in the marsh, the quarry, the dungeons,
  both boss fights and the ending, and its credit stays.
- **How to play has ten pages and the tips are nineteen;** the tracker's first line ends in "west", and
  a player who walks another way with nothing taken is told so once.
- **The numbers settled** (`docs/progress/wasteland-balance-report.md` has the ten days and the reasons):

| What | Before | After |
|---|---|---|
| Thirst, an hour | 2.5 | 4 |
| Scrap at Tilda's | not bought | 1 chit |
| A fall in a fight (decision 7b) | nothing | a tenth of his chits, 30 at the most |

- **Three faults put right:** the title could freeze beside a save it couldn't read; a baked tune played
  only its first fifth where the pack was missing; and two cells on the quarry's floor 6 were traps with
  no way out.

## What differs from the plan
- **Two help pages' words:** "Fighting" ends "A fall wakes you at the entrance, a tenth of your chits
  gone. On the dark roads, monsters are more and bolder at night."; "Searching and digging" says that
  Tilda "buys spare Scrap".
- **The ten days were played four times at four times life's speed, and four times again with the new
  numbers,** not once at life's speed; two days and part of a third were played at life's.
- **Day 7's Well** was made in three of the eight games only, on day 7 or 10: it wants a copper bar, and
  the script buys the first building it has the makings of. The camp's Field Chest was not made. No game made a weapon or Shard Arrows at the workbench: the blades were measured apart.
- **`tools/play_days.gd` found its own faults on the way** and works round them; none changed the game.

## What fits badly
- **Thirst is still gentle.** Four an hour makes a long day ask for three drinks. A person may still not
  feel it; `per_hour` is the number to raise.
- **Wire, Lamp Glass and clay pile up** for a player who makes no weapons and builds little.
- **The first falls cost nothing,** since he has under ten chits then. After that a fall can cost more
  than a day's bread.
- **The help list is longer than its box** and scrolls: ten pages, five in sight.
- **A save from before N11** may be shown the four new tips late.
- **Floor 6's two archers** may shoot out over their shelves more. Not measured.

## Tests and planted bugs
2,079 tests pass headless. Fifty-seven bugs were planted one at a time in scratch copies: 53 caught at
the first pass, one hung the game (the very freeze it brings back; caught on the second pass), three got
through and the tests were made stricter; then all were caught.

## What is still open in the whole pivot
**For the user's ears and hands** (nobody has done these):
- The seven tunes, and the pack's tracks, have not been heard by anyone.
- Almost nothing of N2 to N11 has been played by hand: thirst, digging, building in the wilds, the
  Ploughlands, the weapons, the new story and its ending. The user has seen a first walk.
**The user's own words set aside by a working choice:** "Daylight only" and "the colours already there
never change" (N2). The look, "dust", was never picked by the user's eye (N1).
**Left as it is, and a choice to make one day:**
- Nothing on the screen shows where a zone ends; half the Ploughlands is not zone.
- A wall stops walkers only: blows, arrows and fliers pass, and a door is open to all.
- No bed or roof in the wilds; 02:00 takes him home. A fire anywhere makes water easy.
- Five hundred things to a map, and a full map takes 140 ms to load by night.
- The relit lamps are for show: the night's monsters are as they were.
- The gleaners stand still in a bare room, with no shop and no favour.
- The journal can lag behind the story when a player goes to Bram first.
**Looks that sit less well:** the Lampmoth and the Tamper are hard to see by day; the Spring Bow looks
much like the Bow; both scrap blades are brown on brown; every roof of a kind has its patch in one spot;
the Ploughlands have no furrows and borrow the marsh's huts and the ruin's stone; a few presents, likes and
drops are still the cosy game's.
**Parked by decision 20:** the sword plan's steps 3 and 4, and the approvals never recorded (the polish
plan's step C, the energy bar of 300, the pack's music, the sword's step 2, the Ember Hollow's step 1).
**Not in the pivot,** and not built: section 10 of `wasteland-pivot-plan.md`.
