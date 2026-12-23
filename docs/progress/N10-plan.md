# N10: settlements and the new story (the wasteland pivot's tenth phase)

Written 2026-12-23, before anything is built. The pivot's plan (`wasteland-pivot-plan.md`, sections
4.3, 5 and 7) says the story is "proposed in full before N10 and written only then". The user's words
are "finish all milestones" and "finish the game", and they declined to be asked more, so the proposal
is this file's sections 2 to 7, committed first, and then built. **Every choice in it is a working
choice, not the user's approval, and theirs to change.**

The phase is words, three people and a little art. It changes no rule of play: no price, no monster,
no energy, thirst, weapon or drop number, no map's ground, no save version.

## 1. What still tells the cosy story (the audit)

| Where | How much | What is wrong with it |
|---|---|---|
| `data/quests/` (13 files) | 80 shown strings: 13 titles, 31 journals, 36 things to do | The main quest is "A Place of Your Own" and begins "Take the hoe": it never names the flask, thirst, searching, the shovel, a camp or the Ploughlands. The favours speak of market day, a farm left in a will and "Sir Aldric" |
| `data/dialogue/` the eight people (8 files) | 87 lines spoken, 148 answers | Every greeting and every lesson is the cosy village's: Tilda's "best in Hearthvale", Wenna's cloth for the chapel, Oda's "tall grass by the woods" (there are no woods), Bram's "lights over the old keep" with no reason behind them |
| `data/dialogue/` the two endings | 4 lines | "What Sir Aldric could only bind", "Hearthvale sleeps" |
| `data/dialogue/` the plaques (8: the chapel's, the keep's two, the crypt's five) | 8 | A knight, a watch of men and a tale with no engines in it. The puzzles' hints in them are right and stay |
| `data/dialogue/` the road signs (4) | 4 | Already the new game's (N3, N8). Kept |
| `data/dialogue/bed.json` | 1 line, 2 answers | Not cosy. Kept |
| `data/villagers/` (8 files) | 24 lines of thanks | "You know a farmer's heart", "A gift, for a shopkeeper?" |
| Scenes | 2 area names ("Your farm", "Your farmhouse"), the ending screen's line, the keep gate's shut words | "Your farm"; "The lights over the old keep are out, and Hearthvale sleeps." |
| Code | 2 lines ("The %s stands on your farm.", "A %s needs a %s on your farm.") | "your farm" |
| `data/rules/hours.json` | 2 | Fine as they are. Kept |
| Words built in code (the hearth, the lift, the furnace, the chests, the quest log's "No quests yet", every refusal) | about 170 | Read through: none tells a story. Kept |
| `data/help/` (8 pages), `data/tips/` (15 tips) | | **N11's.** They say "your farm" and "coins" in places; listed in "For the phases after" |

In all about 370 shown strings change or are written new, in 37 data files, 6 scenes and 3 scripts.

## 2. The story

### 2.1 What happened (what the valley's people say, and what is true)
- The valley was worked by **engines** that its **wrights** built: ploughs as long as a barn out east,
  digging wheels in the quarry, watch engines that stood by every road and turned their lamps on
  whoever passed, and a lamp line along every road. Nobody living built one. The last people who
  understood them were old when Elder Bram was a boy.
- **One autumn they stopped**, all in a day. The fields were too wide to work by hand; the harvests
  failed; most people walked out of the valley over two winters and did not come back. **Hearthvale is
  the one hearth that never went out.** People count from it: "since the engines stopped".
- **What nobody but the last wright knew:** the day they stopped, something came out of them, a black
  hanging soot that put out any lamp it touched. He called it **the Pall**. **Aldric the wright**
  (the cosy game's Sir Aldric: the same name, and now a maker, not a knight) drew it down under
  Hearthvale's chapel, the stillest place in the valley, bound it there with four flames, and set the
  one watch engine that would still answer him, **the Iron Vigil**, in the old keep. The Vigil wakes
  when the dark under the chapel stirs; while it stands, the crypt stays barred. Then he died, and
  was laid in the crypt beside his work. His own steading, west of the village, has stood empty since.
- **Where the Pall's soot lies no lamp holds a flame.** That is why the lamp posts on every road
  outside the holdout are dead (N5), and nobody in Hearthvale knows it is the reason.
- **Now:** the four flames have burned low. The Vigil has woken and walks the keep at night with its
  lamp lit; Hearthvale sees a lamp burning where no lamp should and is afraid of a walking engine.

Nothing here is a war, a weapon, a sickness or a thing from our own world. **The engines do not start
again, in the story or after it.** What the hero wins back is small and can be seen: lamps on the
roads near home, and one more hearth in the valley.

### 2.2 The shape (the same as the cosy story's, gate for gate)
| | Cosy | Now | Gate (unchanged) |
|---|---|---|---|
| He arrives | Left a farm | Elder Bram gives a newcomer the empty steading nobody has held since the engines stopped | the quest begins by itself |
| He settles | Hoe, can, seeds | The flask, the hoe, the can, the seeds; a first seed | `planted_first_crop` |
| **New: he learns to live out there** | | Sweet water, searching, a shovel and clay, a watch fire, the road east to the gleaners | none of it gates the story (below) |
| The holdout's trust | Bram speaks of the keep once a crop is in | The same: a seed in dead ground is what Bram trusts | `planted_first_crop`, then `keep_gate_open` |
| The first old work | The Old Keep, the Iron Warden | The Old Keep, where the watch engines were housed; the Iron Vigil, the last that wakes | `keep_warden_beaten` |
| A night | The bars lift at dawn | The same | `crypt_open` at the next dawn |
| The second, deeper | The Chapel Crypt, the Shade | The Chapel Crypt, Aldric's binding; the Crypt Pall | `crypt_shade_beaten` |
| The ending | "Hearthvale sleeps" | The lamps on the three roads near home burn again; play goes on | `game_finished` |

### 2.3 The main quest, stage by stage
Id `a_place_of_your_own` (kept). **Shown title: "One Hearth More"** (the title screen says "One hearth
still burns."; the story ends with two). It begins by itself and is the new player's guide. Twelve
stages; the seven old ones keep their ids and their gates, and five new ones stand between `plant` and
`bram`.

| Stage | Journal | To do | Moves on when |
|---|---|---|---|
| `settle` | Elder Bram has given you the empty steading west of Hearthvale: follow the lane past the last cottage. Nobody has held it since the engines stopped. Take what lies inside the farmhouse door. | Take the flask · Take the hoe and the watering can · Take the seeds | all four taken, or a seed planted |
| `plant` | Your field lies below the farmhouse, across the road: one corner of it is clear. Choose the hoe with the wheel or a number key, and left click to till. Plant a seed the same way. | Plant a seed | `planted_first_crop` |
| `water` *(new)* | Your seed wants water each morning: the can fills at the pond on your land. You want water too, and the pond's is foul. The well in the middle of Hearthvale is sweet: right click it. | Fill your flask with sweet water | he carries Sweet Water |
| `search` *(new)* | The old days left things lying. A trunk, a scrap heap or an engine husk glints until it is searched: right click one. The South Field, below Hearthvale, has some. Scrap is what you want. | Find some Scrap | he carries Scrap |
| `dig` *(new)* | Four Scrap and two Wood make a Shovel at the workbench in your farmhouse; your axe cuts wood. Out in the fields, left click with it on open ground. Dug earth stays dug, and may give up clay. | Make a Shovel · Dig up some Clay | he carries Clay |
| `camp` *(new)* | A night out in the fields wants a fire. Make a Watch Fire on the workbench's Place tab: stone, wood and fibre. Out there, set it down in build mode (B). It burns all night and boils ditch water. | Make a Watch Fire | he carries a Watch Fire |
| `road` *(new)* | Gleaners pick the dead ploughs apart, out in the Ploughlands. Take the south road out of Hearthvale and turn east at the sign. They camp in the old waystation, north of the road before it bends. | Find the gleaners' camp | he has spoken to Gleaner Maud (`met_gleaners`) |
| `bram` | You can keep yourself out there now, and Hearthvale has seen it. Elder Bram, in the slate-roofed house, wants a word. | Hear Elder Bram out | `keep_gate_open` |
| `keep` | Elder Bram has had the chain taken off the Old Keep's gate. Take the sword from the training yard, then go north through the fields and the Old Wood, and still the engine that has woken there. | Take the wooden sword · Quiet the Old Keep | `keep_warden_beaten` |
| `rest` | The Iron Vigil has fallen, and something stirs under the chapel. Its bars will lift at dawn. Go home and sleep. | Sleep until morning | the next dawn |
| `crypt` | The bars under the chapel are up. Elder Bram knows the old tale. It is dark below: find a light before you go deep. | End what lies in the crypt | `crypt_shade_beaten` |
| `done` | The Pall is gone. Lamps hold a flame on the roads again, and a second hearth burns in the valley: yours. | | |

**The guide never stands in the story's way.** Elder Bram's own gate is what it was: he speaks of the
keep as soon as a first seed is planted, whatever the journal says. A player who goes to him early
gets the keep's gate opened; the journal goes on teaching until it reaches `bram`, which then passes
at once. And each of the five new stages also moves straight to `rest` if the Vigil has fallen, so the
crypt's bars lift whatever was skipped. **A save made part-way through the old quest carries on:** at
`settle` or `plant` it goes through the new stages; at `bram`, `keep`, `rest`, `crypt` or `done` it is
where it was. No stage, flag or id is renamed.

What each new stage waits for is a thing he carries (the `has_item` check that exists) or a flag a
conversation sets: **no new kind of condition, no code.** The cost is that "Make a Watch Fire" is
done when the fire is made, not when it is set down; the journal says how to set it down.

### 2.4 The dungeons' reasons (rooms, puzzles, monsters and numbers untouched)
- **The Old Keep** (name kept): the wrights' house of watch engines, north of the Old Wood. Its
  round of four switches is the round the watch engines walked. Its keeper is the Iron Vigil.
- **The Chapel Crypt** (name kept): where Aldric bound the Pall and where he lies, with the
  lamplighters who kept the valley's lamp lines. Its keeper, and its prisoner, is the Crypt Pall.

| Plaque | Now reads |
|---|---|
| the chapel door (`sign_chapel`) | HERE ALDRIC THE WRIGHT BOUND THE PALL WITH LIGHT. / While the Vigil keeps its watch, let no one go below. |
| the keep's round (`sign_keep_rounds`) | THE WATCH ENGINES WALKED THEIR ROUND: north-east, south-west, north-west, south-east. / Who walks it otherwise must start again. |
| the keep's last door (`sign_keep_warden`) | THE VIGIL WAKES WHEN THE DARK UNDER THE CHAPEL STIRS. / While it stands, the crypt stays barred. So I have made it. - Aldric, wright |
| the crypt's first hall (`sign_crypt_narthex`) | IT CAME OUT OF THE ENGINES THE DAY THEY STOPPED. I COULD ONLY BIND IT. / Four flames hold it fast. No blade bites it in the dark. - Aldric |
| the trench (`sign_crypt_trench`) | THE FLOOR HAS FALLEN IN. / A good stone will mend it. *(kept)* |
| the ossuary (`sign_crypt_ossuary`) | HERE LIE THE LAMPLIGHTERS. Visit them in turn: / the south torch, the north torch, then the foot of the pillar. Out of turn, begin again. |
| the reliquary (`sign_crypt_reliquary`) | THE RELIQUARY IS LOCKED. / Its key lies with the bones, west of the first hall. Light the two torches in its far corners, in one run. *(kept)* |
| the tomb (`sign_crypt_epitaph`) | ALDRIC THE WRIGHT RESTS HERE. / My blade for the hand that ends it. Light all four before the first one dies. |

Every hint a puzzle needs (the round's order, the turn of the torches, "light all four", "a good
stone") is word for word what it was.

### 2.5 The two endings' words, and what the ending changes
- **The keep** (`ending_keep`): "You got a Heart Container! Your hearts grow, and fill. / The Iron
  Vigil's lamp goes dark, and the Old Keep falls quiet at last." then "Far off, under Hearthvale's
  chapel, iron bars shift. By dawn they will be up. Something else has woken. / Elder Bram will want
  to hear of this."
- **The crypt** (`ending_crypt`): "You got a Heart Container! Your hearts grow, and fill. / The Pall
  is gone, and the crypt under the chapel lies still." then "What Aldric the wright could only bind,
  you have ended. / The engines will not wake. But tonight the lamps on the roads will hold a flame."
- **The ending screen's line:** "The lamps on the roads burn again, and a second hearth is lit in
  the valley. / Thank you for playing!" The screen, its numbers and its two choices are kept; play
  goes on.
- **The lamps are lit.** Once the Pall is gone (`crypt_shade_beaten`), the two lamp posts on each of
  the South Field, the North Fields and the Old Wood burn from dusk to dawn, as Hearthvale's do. The
  Ploughlands' lamp line stays dead: it is further from the hearth, and the gleaners say so (it
  leaves something for another year). This is the phase's one piece of new logic: `lamps.json` gains
  `"relit": { "flag": ..., "areas": [...] }` and `LampRules` reads it. It is for show: nothing in play
  reads a lamp post's light.

### 2.6 The eight people of Hearthvale
Ids, names, where they stand, what they like, what friendship opens (a favour or a lesson at two or
three marks, a present at four) and what each gives are kept. Every line is rewritten.

| Who | What they are now | Their first words now |
|---|---|---|
| **Elder Bram** | Keeps the holdout's tally: the seed, the stores, who went out and did not come back. Kind, tired, and ashamed to send anyone north | "So you are the one who asked after the empty steading. Hearthvale has too few hands to turn a pair away." |
| **Tilda** | The trader. What she has is what the holdout can spare that day; she says so, which is why her shelves run out (N4's limits, never explained until now) | "Seed, bread, arrows and bombs: what Hearthvale can spare today, and not a crumb more. The shelves fill again each morning." |
| **Wenna** | The mender. Every coat in the village is hers by now | "Mind the loom! Every coat in Hearthvale is more patch than coat, and I am the patch." |
| **Pip** | Born long after; has never seen an engine move and half believes it. Fearless, hungry | "I climbed the dead watch engine by the road! Mum says they used to turn their heads. And you can smash pots, you know." |
| **Guard Rolf** | The watch. He watches this end of the north road; nobody watches the other | "The road runs north through the fields and the Old Wood, all the way to the keep. I watch this end of it. Nobody watches the other." |
| **Farmer Oda** | Works by hand a field that fed forty when the ploughs ran. Sells hens, sheep and cows, as before | "This field fed forty when the ploughs ran. Now it's me, a hoe and the hens, and the hens won't keep to it." |
| **Shepherd Edda** | Keeps the last flock in the valley, so she counts it twice | "It's the last flock in the valley, so I count it twice. Lost a lamb up on that plateau once." |
| **Old Henrik** | The marsh's hermit; the engines never came into the marsh and he is glad of it | "Forty years I fished this water. No engine ever came into the marsh, and it's none the worse. Keep to the boards after dark." |

The hints people give (pots hold chits, the hollow wall under the South Field's ruin, the thing in
the tall grass, the heart piece on the plateau, heart pieces in fours, the crypt door's three states,
straylights and lantern light) are all kept, in each one's new voice. Oda's "tall grass by the woods"
loses its woods, which were taken away on 2026-12-06.

### 2.7 A second settlement: the gleaners, and one man at the quarry
**Three new people** (the pivot allows "a few"; the brief suggested no more than four). Each is a file
in `data/villagers/`, a conversation, and a `Villager` node who stands still. They are befriended as
the eight are, and are on the Friends page (eleven names).

| Who | Where | What they are like | What friendship opens |
|---|---|---|---|
| **Gleaner Maud** (`gleaner_maud`) | The Ploughlands, in the old waystation, cell (17, 17) | Leads the gleaners: the few people who take the dead ploughs apart a plate at a time and walk the scrap in to Hearthvale to trade for food. Dry, fair, worn thin. Likes bread and a fried egg | Meeting her is the main quest's `road` step. She takes Oda's eggs (below). At four marks: 3 Engine Wire |
| **Nell** (`nell`) | The waystation, cell (20, 17) | Young; draws the insides of the engines on scraps and wants, not to make them walk, but to make one lamp light when she asks it. The story's hope, in a person. Likes berry jam and wild berries | At two marks she tells where a sprung bow lies (the Lookout, under the dead watch engine: N9's Spring Bow). At four: 2 Lamp Glass. After the ending she has walked in to see the lamps |
| **Liftkeeper Hod** (`liftkeeper_hod`) | The Old Quarry's hall, cell (11, 3), beside the lift | An old quarryman who oils and winds the one engine in the valley that still does as it is told. Likes mushroom soup and a roast turnip | At two marks he tells how a Ram Engine is beaten (let it run into a wall). At four: 3 Coal |

- **A settlement's trust is its people's friendship, added up** (the plan's 4.3), read with the
  `friendship` check that exists: when he has two marks with **both** Maud and Nell, Maud says he is
  one of the camp's own and tells him where the gleaners left a blade they could not carry home (the
  Great Plough's nose: N9's Plough Blade). No screen, no number shown, no side taken.
- **Nothing is sold at the waystation** (a shop is prices, and prices are N11's).
- **The weapons stay the lying ones:** nobody hands one over, so he never holds a spare.
- **They stand off the zone,** inside the waystation's walls, where nothing can be set down anyway.
  **The two Lampmoths that roosted in the waystation move** to the north bank of the Cut, cells
  (27, 1) and (39, 1) (still two Lampmoths, still off the zone, still far from the road): people
  cannot live under a roost.
- The two old trunks in the waystation stay to be searched; Maud says they came with the walls and
  the gleaners never got the lids up.
- Out of doors the gleaners keep the villagers' hours (away from 20:00 to 06:00, as Edda and Henrik
  are). Hod, underground, is always at his lift.
- **What sends him to the Ploughlands, three ways:** the main quest's `road` step; Oda's eggs; and
  the village's east road sign (N8's, kept).

### 2.8 The twelve favours
Each keeps its id, its giver, its steps, its flags, what it asks and what it gives. **One thing
changes:** Oda's basket of eggs goes to the gleaners, not to Tilda.

| Id | Shown title | Now | Asks → gives (unchanged unless said) |
|---|---|---|---|
| `eggs_for_tilda` | **Eggs for the Waystation** | Oda sends a basket of eggs out to the gleaners, who have had nothing fresh in a month and are too proud to ask. Carried to Gleaner Maud; then tell Oda | carry the basket → 5 bombs. **Changed: it is handed to Maud in the Ploughlands, not to Tilda in her shop** (it sends him east on the first day, and ties the two settlements) |
| `lost_shuttle` | The Lost Shuttle | Wenna lost her shuttle rinsing cloth at the stream in the North Fields; without it she cannot mend | find it → 30 chits |
| `slime_bounty` | Tampers in the South Field | Rolf: three tampers are at the seed ground again | beat all three → 40 chits, 10 arrows |
| `elders_supper` | The Elder's Supper | Bram has lived on turnip water since the carts stopped coming; for a stew he tells what he knows of Aldric the wright, whose steading the hero holds | a vegetable stew → the tale, 30 chits |
| `seed_stock` | Seed Stock | Oda is short of seed wheat; seed is the one thing the holdout cannot scavenge | 5 wheat → 3 pumpkin seeds |
| `rations_for_the_watch` | Rations for the Watch | The night watch is longer since the lamp in the keep was seen | 3 bread → 10 arrows, 20 chits |
| `pie_for_pip` | A Pie for Pip | Pip has never had a whole pie to himself; his secret is the crack in the old shrine's wall | a pumpkin pie → the secret, 15 chits |
| `lights_on_the_marsh` | Lights on the Marsh | Henrik's marsh lanterns are the one lamp line that was never an engine's | 3 stray embers → the lanterns lit, ember tea |
| `black_for_the_loom` | Black for the Loom | The chapel's cloth has been edged in black since the engines stopped; Wenna will weave it once more and then put the black away | 5 coal → 30 chits, 2 blossom teas |
| `new_shears` | New Shears | Edda's shears are the last pair in the valley | 2 iron bars → 50 chits, a shepherd's pie |
| `market_day` | **Trade Day** | The day the gleaners walk in with their scrap to trade for food, and ask for eggs | 6 eggs → 50 chits, 2 carrot cakes |
| `a_roof_for_the_flock` | A Roof for the Flock | Oda: a steading that keeps hens is a steading that means to stay | a coop standing → 60 chits, 5 hay |

No favour was moved onto scrap, wire, glass or clay: the people of a hungry holdout ask for food,
seed, coal and iron, which reads true, and the new materials are met through the main quest and the
gleaners. Thirteen quests, as before.

### 2.9 Names that change on the screen
| Was | Now | Why |
|---|---|---|
| "Your farm" (the homestead's name in the corner box) | **"Your steading"** | The valley's word for a farmstead, and what Bram gives him. Its id is still `homestead` |
| "Your farmhouse", "Your coop", "Your barn", "Your shed" | kept | A steading has a farmhouse |
| "The %s stands on your farm." / "A %s needs a %s on your farm." | "...on your steading." | to match |
| "A Place of Your Own" | "One Hearth More" | 2.3 |
| "Eggs for Tilda", "Market Day" | "Eggs for the Waystation", "Trade Day" | 2.8 |
| Sir Aldric | Aldric the wright | 2.1 |
| "the watchmen" who lie in the crypt | "the lamplighters" | 2.4 |

No area, item, quest, flag, person or monster id changes. No item's shown name changes ("Basket of
Eggs" and "Weaver's Shuttle" still say what they are).

## 3. Is each new thing the game's own?
Asked of each: would someone who knows Fallout, Terraria or Minecraft think it was taken from one?

| New | What it is | Verdict |
|---|---|---|
| the wrights; "Aldric the wright" | the engines' makers; an old English word for a maker | no. **Not "mechanic", "tinkerer" or "engineer":** two of those are townsfolk of one of the three games |
| the Pall, bound with four flames | what came out of the engines; N5's name for the crypt's keeper, now with a reason | no: soot in one crypt. It does not spread over the land, turn ground bad or make creatures; it is not a sickness, a fallout or a blight |
| "since the engines stopped" as how people count years | | no |
| the lamplighters | who kept the lamp lines; who lie in the crypt | no |
| gleaners; "Gleaner Maud" | people who pick over what is left: a harvest word | no: not scavengers, scrappers, raiders, settlers or any named band; they have no badge, leader's title, uniform or territory |
| the waystation, as a place people name | N8's roofless walls | no: a plain word |
| Nell | a young woman who studies the dead engines | no. She wears no goggles and carries no wrench; she mends nothing on the screen |
| Liftkeeper Hod | an old quarryman | no |
| "Your steading" | the homestead's shown name | no |
| "One Hearth More", "Eggs for the Waystation", "Trade Day" | quest titles | no |
| lamps that burn again on three roads | the ending's change | no |
| a settlement's trust read from friendship | one conversation's opening | no: no reputation screen, bar, number or name for it |

None of these in any form: an atomic war or its fallout, numbered shelters, a wrist computer, bottle
tops as money, walking armour, those games' creatures, groups, ores, bosses or places, cubes, a
crafting grid, slowed-time aiming. No firearms. No jokes at the ruin's expense: the people are tired
and kind, not wry.

## 4. Every changed need and reward (all working choices)
| What | Was | Now |
|---|---|---|
| `eggs_for_tilda`: who takes the basket | Tilda, in her shop | Gleaner Maud, at the waystation |
| Every other favour's need and reward | | unchanged |
| Every old present (four marks) and lesson | | unchanged |
| Gleaner Maud's present at four marks | | 3 Engine Wire |
| Nell's present at four marks | | 2 Lamp Glass |
| Liftkeeper Hod's present at four marks | | 3 Coal |
| What the three like (a liked gift is 3 points, as for everyone) | | Maud: bread, fried egg. Nell: berry jam, wild berries. Hod: mushroom soup, roast turnip |
| Lampmoths in the waystation | 2, at (16, 17) and (20, 17) | the same 2, on the north bank of the Cut |
| Lamp posts that burn after the ending | Hearthvale's 3 | and 2 each on the South Field, the North Fields and the Old Wood |

No price, limit, drop, monster's number, energy or thirst number, weapon, recipe or stack changes.

## 5. Art
Three new figures for `villager.png` (three frames each, as the eight have: resting, breathing,
blinking), added at the end of the sheet; the sheet's entry in `art/sheets.json` and
`Villager.FIGURES` grow by three. N5's 56 spare people are seven more of each of the same eight, so
they would be twins of people the player knows: **one PixelLab call** (the same tool and style
pictures as N5's V2, 64 candidates for 10 generations) for three new people, fitted with N5's
script the same way (lifted, dusted, snapped to the palette; no new colour unless a figure needs one,
and then a block named in `wasteland_palette_test.gd`). If the call fails, the spares are recoloured
by script instead and the plan's "As built" says so. Nobody new walks about, so `villager_walk.png`
is untouched. Budget: 10 generations, never more than 30.

The Friends page grows to hold eleven names (its panel is 36 px taller). Nothing else on the HUD
changes.

## 6. The save
Still version 7. Nothing a save holds changes shape: new flags (`met_gleaners`, `gleaners_trust`,
`present/<new person>`, three friends) are read with defaults as every flag and friend is.
**Before anything else is changed** the game as it stands writes
`tests/fixtures/saves/v7_before_the_new_story.json`: a wasteland game part-way through the old
story (the main quest at `bram`, the basket of eggs carried for Tilda, Wenna's shuttle being looked
for, the tampers' bounty beaten and not reported, one favour finished, two friends with marks, a
recipe taught, things in the pack, the day and the hour). Tests: it loads with all it had; the main
quest is still at `bram` and moves to `keep` on Bram's word; the eggs can be handed to Maud and the
favour finished; the bounty is reported; a save at `plant` walks the five new stages; a save with
the Vigil fallen in a guide stage still gets its crypt opened.

## 7. Steps (a commit after each)
1. This plan.
2. The fixture, written by the game as it stands, and its first test.
3. The art for the three new people.
4. The people and settlements: the eight conversations and thanks; the three new people (data,
   figures, nodes in the Ploughlands and the quarry hall); the two Lampmoths moved; the Friends page.
5. The main quest and the twelve favours.
6. The dungeons' plaques, the endings, the names, the lamps lit after the ending.
7. The tests moved with the words, and new ones; planted bugs.
8. Tools: capture shots from 394, playtest scenarios, `tools/play_days.gd` kept working.
9. Documents, the hand-over note, "As built".

## Not in this phase
A shop at the waystation; a favour from any of the three new people (thirteen quests stay thirteen);
new dishes, items or recipes; a "taught" crafting recipe; handing over a weapon; a reputation screen
or any shown number for a settlement; sides; companions; raids; people who walk about in the
Ploughlands; a fire, tents or props at the waystation (it is N8's walls as they are); relighting the
Ploughlands; restarting any engine; new rooms, monsters or puzzles; a number for balance; the help
pages, the tips, tunes and the scripted ten days (N11).


---

# As built (2026-12-23)

Built on the user's words "finish all milestones" and "finish the game". **Every choice here is a
working choice, not the user's approval, and theirs to change.** Nothing of N11: no help page, tip,
tune, price or other number for balance changed, and the ten scripted days were not played.

## What changed in play
- **A new main story, "One Hearth More"** (the quest's id is still `a_place_of_your_own`). It
  begins by itself and is the new player's guide, in twelve steps: take the flask, the hoe, the
  can and the seeds; plant a seed; fill the flask with sweet water at Hearthvale's well; search
  something for Scrap; make a Shovel and dig up Clay; make a Watch Fire; walk east to the
  gleaners' camp in the Ploughlands; hear Elder Bram out; quiet the Old Keep; sleep; end what
  lies in the crypt; done. The seven old steps keep their names and their gates; five new ones
  stand between the first seed and Bram.
- **The guide never stands in the story's way.** Bram speaks of the keep as soon as a first seed
  is in, as before; a player who goes straight to him has the gate unchained while the journal
  is still teaching. If the Iron Vigil falls while the journal is in one of the five new steps,
  it moves straight to "sleep" and the crypt's bars lift at dawn as they always did.
- **A step is done when he has ever held the thing,** not while he carries it: drinking the
  sweet water, spending the Scrap on the Shovel or setting the Watch Fire down takes no tick
  back, and a player who already did a step before it was asked passes it at once.
- **Three new people.** Gleaner Maud and Nell stand in the roofless waystation of the
  Ploughlands (cells (17, 17) and (20, 17)); Liftkeeper Hod stands by the lift in the Old
  Quarry's hall (cell (11, 3)). Each is talked to, given gifts and befriended as the eight are,
  and is on the Friends page (eleven names; its box is 36 px taller). The gleaners are away from
  20:00 to 06:00 like everyone out of doors; Hod is always at his lift.
- **What their friendship opens:** Nell at two marks tells where a sprung bow lies (the Lookout:
  N9's Spring Bow) and at four gives 2 Lamp Glass; Hod at two marks tells how a Ram Engine is
  beaten and at four gives 3 Coal; Maud at four gives 3 Engine Wire. **With two marks with both
  Maud and Nell** Maud says he is one of the camp's own and tells where the gleaners left a blade
  (the Great Plough's nose: N9's Plough Blade). That is the whole of a settlement's trust: one
  opening of one conversation. No screen, bar, number or side.
- **Oda's basket of eggs goes to Gleaner Maud** in the Ploughlands, not to Tilda in her shop
  (the favour is "Eggs for the Waystation" now). Tilda has no answer about the basket any more.
  The reward (5 bombs from Oda) is as it was.
- **The two Lampmoths that roosted in the waystation** sit on the north bank of the Cut now,
  at (27, 1) and (39, 1).
- **After the ending the lamps burn on three roads:** the two lamp posts on each of the South
  Field, the North Fields and the Old Wood are lit from dusk to dawn once the Pall is gone, as
  Hearthvale's are. The Ploughlands' eight stay dead, and the gleaners say why. For show only:
  the night's monsters still come to those three maps.
- **Every person's words are the new game's:** the eight people of Hearthvale (each greeting,
  hint, lesson, favour and present, in the same places with the same gates and gifts), the
  twelve favours' titles, journals and things to do, six of the eight plaques, the two endings
  and the ending screen's line. Five answers the player picks changed with them: "What lamp?",
  "I'll go.", "I'm going north, as I promised.", "Bram is sending me to the keep." and "Maud
  has her eggs."
- **Your farm is "Your steading"** in the corner box, on the title's "Continue" line and in two
  refusals ("The Coop stands on your steading.", "A hen needs a coop on your steading.").
- **Nothing else changed:** no price, reward, limit, drop, monster's number, energy or thirst
  number, weapon, recipe, stack, map's ground or collision. The save is version 7.

## The story, as it is told
The valley was worked by engines its wrights built: ploughs as long as a barn, digging wheels,
watch engines by every road and a lamp line along each. One autumn they all stopped in a day; the
harvests failed and most people walked out. Hearthvale is the one hearth that never went out. What
only the last wright knew is that something came out of the engines that day, a hanging black soot
that puts out any lamp it touches: the Pall. Aldric the wright drew it down under the chapel, bound
it with four flames, set the one watch engine that still answered him, the Iron Vigil, in the old
keep, and died. Now the flames burn low and the Vigil has woken: Hearthvale sees a lamp where no
lamp should be. The hero is a newcomer given Aldric's empty steading. He learns to live out there,
meets the gleaners who pick the dead ploughs apart, is trusted by Bram once a seed is in dead
ground, stills the Vigil, and ends the Pall. The engines do not start again. What he wins back is
small and can be seen: lamps that hold a flame on the roads near home, and a second hearth in the
valley, his own.

## Every new shown name and word, checked
Asked of each: would someone who knows Fallout, Terraria or Minecraft think it was taken from one?

| New | Verdict |
|---|---|
| "One Hearth More", "Eggs for the Waystation", "Trade Day" (quest titles) | no |
| the wrights; "Aldric the wright" | no. An old word for a maker; not "mechanic", "tinkerer" or "engineer" |
| the Pall, bound with four flames | no. Soot in one crypt: it does not spread, sicken or change creatures |
| "since the engines stopped" as how years are counted | no |
| the lamplighters (who lie in the crypt) | no |
| gleaners; "Gleaner Maud" | no. A harvest word; no badge, title, uniform or ground of their own |
| Nell | no. No goggles, no wrench; she mends nothing on the screen |
| "Liftkeeper Hod" | no |
| the waystation, as the place people name | no |
| "Your steading" | no |
| "chit" for money in the new words | N4's word, kept |
| lamps that burn again on three roads | no |
| a camp's trust read from two friendships | no. No reputation screen, bar, number or name for it |

A test reads every shown line of every quest, conversation and villager file for 45 words that
would be another game's ("vault", "raider", "creeper", "caps", "perk", "rifle" and the like, as
whole words) and finds none, and for nine words of the cosy story ("Sir Aldric", "watchmen",
"Market Day", "your farm", "shopkeeper" and the like) and finds none.

## Every working choice
| What | Was | Now |
|---|---|---|
| The main quest's shown title | A Place of Your Own | One Hearth More |
| The main quest's steps | 7 | 12: `water`, `search`, `dig`, `camp`, `road` are new, between `plant` and `bram` |
| What the first step asks | the hoe, the can, the seeds | and the flask (N4's pickup by the door) |
| `eggs_for_tilda`: its shown title | Eggs for Tilda | Eggs for the Waystation |
| `eggs_for_tilda`: who takes the basket | Tilda, in her shop | Gleaner Maud, at the waystation |
| `market_day`: its shown title | Market Day | Trade Day |
| Every other favour's need and reward | | unchanged (all twelve rewards and eleven needs) |
| Every old present, lesson and liked gift | | unchanged |
| The homestead's shown name | Your farm | Your steading |
| Sir Aldric | a knight | Aldric the wright, a maker |
| Who lies in the crypt | the watchmen | the lamplighters |
| New people | | Gleaner Maud, Nell, Liftkeeper Hod |
| What they like (3 points, as for everyone) | | Maud: bread, fried egg. Nell: berry jam, wild berries. Hod: mushroom soup, roast turnip |
| Their presents at four marks | | Maud 3 Engine Wire, Nell 2 Lamp Glass, Hod 3 Coal |
| What they tell at two marks | | Nell: where the Spring Bow lies. Hod: how a Ram Engine is beaten. Maud (with Nell's two as well): where the Plough Blade lies |
| The camp's trust | | two marks with both Maud and Nell |
| Lampmoths in the waystation | (16, 17), (20, 17) | (27, 1), (39, 1) |
| Lamp posts lit after the ending | Hearthvale's 3 | and 2 each on the South Field, the North Fields and the Old Wood |
| A guide step is done | | when he has ever held the thing (a new condition, `found`) |
| The ending screen's line | The lights over the old keep are out, and Hearthvale sleeps. | The lamps on the roads burn again, and a second hearth is lit in the valley. |

## In code
The phase is data but for two small things.
- **A new condition, `found`** (`{"type": "found", "item": "scrap"}`): whether he has ever held
  a thing. `ConditionEvaluator.has_found()` reads the snapshot's `"found"` (what
  `GameState.found` has marked since crafting was built) and also what he carries now;
  `GameState.condition_state()` hands it over; `DataRegistry` checks that it names an item; the
  schema and `docs/data/CONDITIONS_AND_EFFECTS.md` list it. The save's shape is unchanged
  (`found` has been in the save since crafting).
- **Lamps lit again:** `data/rules/lamps.json` gains `"relit": { "flag": "crypt_shade_beaten",
  "areas": ["north_fields", "south_field", "old_wood"] }`; `LampRules.burn_in(area, flag_set)`
  answers for those areas once the flag is set, and `LampRules.problems()` reports a `relit`
  with no flag, an unknown area, an area named twice or one already in `"lit"`.
  `AreaController.lamps_burn_here()` asks the flag, once as the area loads.
- Two refusals' words (`Buildings.STANDS_WORDS`, `Herd.NO_HOME_WORDS`).
- `Villager.FIGURES` has eleven names (the art's commit).
- `tools/playtest.gd` scenarios may set quest stages (`"quests": { id: stage }`).

New flags, each read with a default: `met_gleaners`, `gleaners_trust`, `told/nell`,
`told/liftkeeper_hod`, `present/gleaner_maud`, `present/nell`, `present/liftkeeper_hod`.

## What differs from the plan
- **The guide's steps wait on a new condition, `found`,** where the plan said "no new kind of
  condition, no code" and `has_item`. With `has_item` a step came undone in the log when the
  thing was used (the sweet water drunk, the four Scrap spent on the very Shovel the next step
  asks for), and a player who had already made a Watch Fire and set it down could never pass
  "Make a Watch Fire". `found` is what the workbench's unlocks have read since crafting.
- **The first journal page is shorter** than the plan's: with three things to do under it the
  plan's words were a line too long for the quest log's box. It reads "Elder Bram has given you
  the steading west of Hearthvale, empty since the engines stopped: follow the lane past the
  last cottage. Take what lies inside the farmhouse door."
- **Two favours' journals are a few words shorter** than first written (`lights_on_the_marsh`
  and `new_shears`), to keep the 150 letters the favours' tests hold them to.
- **Two more flags** than the plan lists: `told/nell` and `told/liftkeeper_hod`, so each tells
  their piece once and has an answer to hear it again.
- **Six plaques changed, two kept:** the trench's and the reliquary's say nothing of the story.
- **Only Tilda's thanks changed** among the eight ("A gift, for a trader?"): the other
  twenty-one lines read as true in the new game as in the old.
- **The capture shots** are 394 to 422 (twenty-nine), more than the brief's list.

## What fits badly
- **The journal can lag behind the story.** A player who goes to Bram on the first day has the
  keep open while the log still says "Fill your flask with sweet water"; the tracker shows the
  guide's step, not "Quiet the Old Keep", until the five steps are done or the Vigil falls.
- **A save older than version 4** (from before the story's gates) is past the gates, but its
  journal lands at `water` if it has not held sweet water, not at `keep`.
- **"Make a Watch Fire" is done when it is made,** not when it is set down; and "Find some
  Scrap" passes for a player who bought nothing and found scrap long ago. The journal says how
  to set the fire down.
- **The lamps on the three roads are for show.** Night's monsters still come to those maps and
  are as strong as before; a player may expect the lit roads to be safer.
- **The gleaners stand still** in an empty, roofless room: no fire, tent, bedroll or prop
  (N8's walls as they are), and they vanish at 20:00 as every outdoor villager does, with no
  word of where they sleep but Maud's "we walk in to Hearthvale before dark".
- **Nothing is sold or asked at the waystation:** no shop, no favour. Three people with gifts
  to give and nothing to ask is thin for a "settlement".
- **Hod stands beside the lift,** whose own conversation is the lift's, not his: he says he
  winds it, and the lift works with or without him.
- **Nell's and Maud's lines after the ending** speak of the lamps near Hearthvale; nothing else
  in the Ploughlands changes.
- **The eight people's presents and likes are the cosy game's** (blossom tea, pumpkin pie): kept
  on purpose, since farming and cooking stay, but a pie is rich fare for a hungry holdout.
- **The help pages and tips still say "your farm"** in one tip and speak of the old first day
  (N11's).
- **The user played its start by hand on 2026-12-23** (about seven minutes, a new game: the
  village, Willowmere, then the farmhouse, as far as the step "plant"): "looks good and feels
  good". The well, the search, the gleaners, Hod, the dungeons' new words and the ending have
  not been played by hand. The working choices above are still working choices.

## What still reads as it did, and why
- The four road signs: already the new game's (N3, N8).
- The trench's and the reliquary's plaques: plain hints, no story in them.
- `bed.json`, the hours' words, the cottage's "stands empty", and every line built in code (the
  hearth, the lift, the furnace, the chests, refusals): read through, none tells a story.
- Item names and descriptions: N4's and N5's work; "Basket of Eggs" and "Weaver's Shuttle" still
  say what they are.
- "Your farmhouse", "Your coop", "Your barn", "Your shed": a steading has a farmhouse.
- `data/help/` and `data/tips/`: N11's (below).

## Tests
**2,058 pass headless** (2,010 before; 48 new).
- `tests/world/new_story_test.gd` (31): the main quest's shape; a new game walked through the
  guide with real pickups, the well, a search, the workbench and the dig; a step already done
  before it is asked; each guide step waits; the Vigil fallen in any guide step leads to the
  crypt; Bram opens the keep while the guide still runs; every journal fits the log; the three
  new people in data and on the sheet; where they stand, off the zone, on open floor; the moths'
  new cells; the gleaners away at night and Hod always there; meeting Maud; Oda's basket to Maud
  and none to Tilda; the camp's trust wants both; each telling and present, once; gifts; the
  Friends page's room; an old save carried on through the real areas; the lamps dead before and
  lit after on each of the three maps, and still dead on the Ploughlands; the gleaners' words
  about the lamps; "Your steading"; the plaques and endings; no cosy word; no other game's word;
  no line longer than the box.
- `tests/core/quests/found_condition_test.gd` (6) and `tests/core/time/lamp_relit_test.gd` (5).
- `tests/autoload/new_story_save_test.gd` (6): the fixture
  `tests/fixtures/saves/v7_before_the_new_story.json`, written by the game as it stood before
  this phase, loads with all it had; every old stage is still a stage and the quests' ids are
  the thirteen; the save waits on Bram and runs to the end; a save at `plant` goes through the
  guide; the favours half done go on under their new names.
- Older tests in twenty-eight files were moved with the words (titles, answers, journals, eleven people,
  "Your steading", the eggs' road, the moths' cells), and `Steps.past_the_guide()` was added to
  the tests' helpers.
- **Planted bugs: 132, one at a time, each put back, in scratch copies of the project** (in the
  `found` condition, the lamps' rules and data, the main quest's every step, the gleaners' and
  Hod's conversations and files, the three scenes, the favours and the words). **In the first
  pass of 131 the tests caught 118. Ten got through; in one a test file could not be read; two
  ran past the time limit.** Eight of the ten were gaps in the tests, all about Maud and Nell
  (the marks to the point, the present before the telling, the basket on a later visit, the
  eggs with no basket or no errand): five tests were added. The other two, as written, changed
  nothing the player sees, and were replaced by bugs that do; one more was added. **Planted
  again, the thirteen and the new one are all caught.** One of the new tests was itself found
  to check nothing in its second half (a second basket at his feet was picked up in place of
  the talk) and was put right.

## PixelLab
One call, 10 generations (the three new figures; `art/pixellab/prompts.md`, call P1). 315 of the
pivot's 500 spent; 1,044 of 2,000 left. No colour joined the palette (278);
`art/sheets.json` still lists 39 PNGs (`villager.png` is 528 by 64 now, 33 frames).

## For the phases after (N11)
- **The help pages** (`data/help/`, eight files) are the cosy game's first day. To reword:
  `your_day` and `water` (the flask and thirst first, the well, searching, the shovel, a
  camp), `farming` ("your field lies south of your farmhouse" is right; say "steading" where
  a page says farm), `fighting` (N9's blades), `friends` (eleven people, three of them out of
  Hearthvale), and a line that the quest log's first quest is the guide.
- **The tips** (`data/tips/tips.json`): "Your farm lies west, down the lane." should say "Your
  steading"; a tip the first time he meets a gleaner or the first dead lamp is worth one line;
  N9's tip for a blade in hand.
- **Words to measure against the story:** "coins" where a help page or a tip still says it
  (the new words all say "chit"); "village" where a page means Hearthvale the holdout.
- **`tools/play_days.gd`** plays the old first day (tools, seed, shop). For the ten days it
  should follow the guide: take the flask, fill it at the well, search the South Field for
  Scrap, make the Shovel, dig for Clay, make and set down a Watch Fire, walk to the waystation
  and talk to Maud, then Bram. It should carry Oda's basket to Maud, give a liked gift a day
  to Maud and Nell and write down the day the camp's trust opens, and after the ending walk
  one of the three roads at night and write down that its lamps burn. It still runs:
  a quick trial (`days=2 speed=4`) went through both days with the new words, on the old route
  (no water step, no search, no gleaners). The ten days were not played.
- **Numbers to look at:** how long the guide takes in days (Scrap wants a search, Clay a dig,
  the fire 4 stone, 3 wood and 2 fibre: all can be done on day one or two); whether two marks
  with both gleaners (two days of a talk and a liked gift each, or eight days of talk alone)
  is the right price for the Plough Blade's place; the three presents (3 Wire, 2 Glass, 3 Coal); whether the gleaners
  should sell or buy anything (a shop is prices); whether the relit roads should be safer at
  night (`night.json`), which would be a rule and not a word.
- **Tunes:** the Ploughlands plays its own; nothing here asked for one. The ending's tune and
  credit are as they were.
- **A favour from a gleaner or from Hod** is data only (a quest file and openings in their
  conversations); thirteen quests were kept thirteen here.
- **A fourth person** is a file in `data/villagers/`, a conversation, three frames at the end
  of `villager.png` and a name in `Villager.FIGURES`; P1's other candidates are spares
  (`art/pixellab/wasteland-n10/P1/`).
