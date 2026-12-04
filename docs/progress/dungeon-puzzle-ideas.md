# Dungeon puzzle ideas (research, 2026-12-04)

The user's words: "look for inspo from other games for the puzzles in the dungeons".

This is research only. Nothing here is built, planned or approved. Every idea takes a *mechanic* from
other games and puts it in Tabbyhollow's own words. It copies no level, art, name or character.

## 1. What we have now

### The dungeons
- **The Ruin Cellar** (`ruin_cellar`, 3 rooms). This is the first dungeon: small keys, a locked door,
  a shutter that opens when its slimes are beaten, the big key and a boss door. It has no puzzle
  pieces of its own.
- **The Cistern** (`cistern`, 5 rooms and a secret one). Here each piece is taught alone, then they are
  combined. The rooms go push block → pressure plate → crystal switch → cracked wall → a room that
  combines them (a block on a plate *and* an arrow at a crystal on a ledge). The secret room is
  behind a second cracked wall. **The cistern holds no water**: its floor is dry stone.
- **The Old Keep** (`keep`, 10 rooms, the bow). It has a plate room (three plates held at once by the
  hero and two blocks; 20 pushes), crystals that turn back after 4–5 s and must be blue together
  (one reached by an arrow on a ledge), plates walked in an order a plaque gives ("the watch's
  rounds"), and shutters that open when every monster is beaten. The **Iron Warden** is beaten when
  an arrow hits its open eye, which stuns it so the sword can hurt it.
- **The Chapel Crypt** (`crypt`, 10 rooms, the Lantern). It is dark: you see only what light reaches.
  Torches burn for 5.5–8 s, so several must be lit in one run. In the Lantern's Tomb one toggling
  crystal opens one barred gap and shuts the other. Three plates are walked in an order an inscription
  gives. Blocks are pushed into pits to fill them, and the Reliquary has two timed crystals across a
  pit. The **Crypt Shade** is bound when all four braziers in its hall are lit, and then the sword
  hurts it.
- **The Old Quarry** (`quarry`, `quarry_1`–`quarry_10`). It has no puzzles. Rocks and ore are rolled
  anew each day, the ladder down is in sight, there is a lift, and the clock runs. Floor 10 is the
  Ember Hollow, whose lava is solid at height 0, like water.

### The pieces, and where they live
| Piece | Code | What a room sets |
|---|---|---|
| Push block | `gameplay/puzzles/push_block.gd`, `PuzzleRules.can_push()` | `block_id` (stays sunk in a pit), `sunk_if_past`, `sinks_at` |
| Pressure plate | `pressure_plate.gd`, `PuzzleRules.plate_pressed()` | `flag`, `latches`, `order` |
| Plates in an order | `core/puzzles/plate_sequence.gd`, `plate_orders.gd` | `order` 1.., sharing a `flag` |
| Crystal switch | `crystal_switch.gd`, `PuzzleRules.crystal_holding()` | `flag`, `toggles`, `hold_time` |
| Torch / brazier | `torch.gd`, `PuzzleRules.torch_burning()` | `flag`, `always_lit`, `burn_time`, `light_radius` |
| Doors | `DungeonDoor`: `open`, `locked`, `boss`, `shutter`, `cracked`, `chained` | `open_flags`, `needs_all`, `stays_open`, `opens_when_off`, `open_if_past`, `clear_flag` |
| Pits | `AreaController.fall_into_pit`, `PuzzleRules.can_sink()` | the map's `pit` blocks |
| The dark | `LightRules` (pure), `AreaLighting`, `dark` areas | the torches and the Lantern's `radius` |
| Keys, chests | `DungeonState` flags `dungeon/<id>/...`, `Chest` | which chest holds what |
| Inscriptions | `Sign` with `stone = true`, `data/dialogue/sign_*.json` | the words |

### How a puzzle is put together
- **The rules are pure and tested** (`PuzzleRules`, 81 lines; `PlateSequence`, 60). The nodes in
  `gameplay/puzzles/` are thin, 60–155 lines each.
- **Puzzles are wired in the scene, not in JSON.** Each piece is a node in the area's `.tscn`. Its
  exported fields name flags (`flag = &"keep_twin_low"`), and a shutter lists the flags it waits on.
  The room's shape (pillars, ledges, pits) is a block in the area's sketch in
  `tools/greybox/build_maps.gd`, re-baked with `build_maps.gd -- <area>`. The words of a clue are data
  (`data/dialogue/sign_*.json`).
- **So a new room built from the existing pieces needs no new code**: a sketch, some nodes and a
  sign. **A new kind of piece** needs a pure rule with tests, a node, a frame of art, and often a new
  `DungeonDoor` condition or a new kind of hit.
- **A solved puzzle stays solved** through flags (`stays_open`, `latches`, `block_id`). A block that
  is stuck is put back when the hero leaves the room (`reset_blocks`). Plate orders start over on a
  wrong step and on leaving.
- **What the hero can bring to a puzzle:** the sword (four attacks), the bow, bombs, the Lantern, the
  shield (since 2026-11-29; no puzzle uses it yet), and the land's tools: the pickaxe, the axe, the
  hoe, the watering can, seeds and the sprinkler. No dungeon puzzle uses the land's tools.

## 2. What good games do (the research)

**Teach first, then change it.** Nintendo's levels are often described as four steps: introduce a
mechanic where it is safe, develop it, twist it, then a last test that combines it with something
else ([MCV/Develop on GMTK's video][kisho]; [Nintendo Life][kisho2]). Zelda dungeons are praised
for doing this without a companion explaining: an earlier room teaches the move the later one
needs ([Zelda Dungeon on Dragon Roost][dragon]; [Zelda Universe on Wind Waker's puzzles][ww]).
Tabbyhollow already does this in the Cistern, one room per piece and then a room that combines them.
The GDD says it too: "Each mechanic is introduced on its own, then combined."

**One dungeon, one big idea.** The dungeons people remember change the whole place with a single
lever: water raised and lowered ([Zelda Dungeon on the Water Temple][water]; Mario 64's water level
was also set by touching markers, [TV Tropes][tide]), or a temple turned upside down so the same
rooms are used twice ([Zelda Dungeon on Stone Tower][stone]). The Water Temple is also the warning:
too many states to track and too much menu work make players stuck. The 3DS remake added coloured
lights that point to where the water can be changed ([Wikipedia][wt-wiki]).

**Tools are puzzle tools.** Ittle Dew's weapons are also its puzzle keys (fire, ice, a wand that
makes blocks), and rooms open when their puzzle is solved ([Gamezebo][ittle]; [Siliconera][ittle2]).
Golden Sun's field powers (move a statue, freeze water into a pillar, grow a vine into a ladder)
are what its puzzles are made from ([Golden Sun Wiki: Growth][gs-growth]; [Twin Critics][gs]). Its
critics note two problems: field use costs the same points as battle, and solved rooms reset when
you leave.

**Time of day as a switch.** Sea of Stars lets the player turn day to night to change puzzles (light
falls differently, mushrooms become platforms at night). Reviewers liked it at first but found many
of these puzzles too alike by the end ([Shacknews][sos1]; [VideoGamer][sos2]; [Medium][sos3]).

**Toggle blocks.** A Link to the Past's crystal switch raises one colour of short pillars and lowers
the other, turning a room into a different maze with every hit ([Zelda Wiki: Crystal Switch][cs];
[Zelda Wiki: Switch Block][sb]).

**Ice and sliding.** On an ice floor you slide until something stops you, so the puzzle is choosing
where to stop ([Bulbapedia: Ice][ice]). One variation asks you to cover every tile once.

**Light and mirrors.** Beams turned by mirrors to reach a receiver are a staple of dungeons
([TV Tropes][mirror]). The common trouble is controls: turning one mirror when two are close
([Beam Reflector, jam notes][beam]).

**No dead ends.** In block puzzles a block pushed into a corner or against a wall can no longer be
used, which is a deadlock ([Sokoban deadlocks][dead]). Good games give a way back: Lufia II gives
the player a tool that resets any puzzle on the spot ([Kotaku][lufia]; [TV Tropes: Puzzle Reset][reset]),
and many games reset the room when you leave it.

**Clues in the world, not a tutorial.** Tunic hides its rules in pages of an in-game manual. A player
learns by reading and looking, not by being told ([PlayStation Blog][tunic]; [80.lv][tunic2]).
Link's Awakening's stone statues that give hints are praised too ([Zelda Dungeon on Eagle's Tower][eagle]).

**Cosy farming games keep their dungeons light.** Stardew Valley's mines have no puzzles: they are
mining and fighting ([Stardew forums][sdv]). Moonstone Island's dungeons are "a handful of small rooms
with some basic puzzles" ([Cozy Game Reviews][moon]; [Twinfinite][moon2]). **Tabbyhollow sits between
the two**: proper Zelda-style dungeons, in a game where the day, the energy and the farm matter. No
game we found ties the farm into dungeon puzzles. That is a place where Tabbyhollow could be its own.

## 3. The ideas

Sizes: **small** is a node or a few fields over code we have, about a day. **Medium** is a new
pure rule, a node, art and tests. **Large** touches the terrain, the save or several systems.

Each idea respects the still world. Nothing in it sways, drifts or swirls. Where something changes,
it changes in one step, as a door or a sapling does. Only water and lava keep moving.

### A. Pieces that grow the puzzle kit (no new item)

**1. Standing posts that a crystal raises and lowers** (*small*)
- *From:* A Link to the Past's crystal switches and their two colours of pillars.
- *What:* a room has knee-high stone posts of two kinds, "red" and "blue". Each hit of a toggling
  crystal raises one kind and lowers the other, so the room's paths change with every hit. A raised
  post blocks the hero, monsters and push blocks. A lowered one is floor.
- *Fits:* a post is a one-cell `DungeonDoor` shutter with `opens_when_off`. We already have this in
  the Lantern's Tomb, two barred gaps on one crystal. This only makes it a field of small posts.
  The change is one step, no animation.
- *Reuses:* `crystal_switch.gd` (`toggles`), `DungeonDoor` (`opens_when_off`), `PuzzleRules.weighed()`.
- *New:* a post kind of door (two frames: up and down, in two colours) from PixelLab, and a test that
  a block can't be pushed onto a raised post.

**2. A reset bell in every block room** (*small*)
- *From:* Lufia II's tool that resets a puzzle; Golden Sun's rooms that reset when you leave.
- *What:* a bell on a block room's wall. Struck with the sword, it puts every block in the room back
  where it started, so a block lost against a wall never means walking out and back.
- *Fits:* `reset_blocks` already exists; this calls it from a strike. It is the cheapest fix for dead
  ends in the Keep's plate room ("a block pushed against a wall is lost to it until he leaves").
- *Reuses:* `reset_blocks`, the crystal's hit handling, the sound baker.
- *New:* a small node, one picture, one baked sound.

**3. A polished floor: blocks that slide until they hit something** (*small to medium*)
- *From:* ice floors (Pokémon's ice gyms, Zelda's ice dungeon, Ittle Dew's ice blocks).
- *What:* cells of smooth, worn stone. A block pushed onto them keeps going until it hits a wall,
  a post, another block or the edge of the smooth stone. The puzzle is placing stoppers so the block
  ends on a plate.
- *Fits:* only the block moves. The hero walks normally on it, so his motor and timing don't change,
  and no hero-sliding is added. It mixes well with idea 1: the raised posts become the stoppers.
- *Reuses:* `PuzzleRules.can_push()` called in a loop, `push_block.gd`'s drawn slide, plates.
- *New:* `PuzzleRules.slide_end()` (pure, tested), a floor tile in the atlas (a new tile at the end),
  and a map block kind.
- *Later, only if wanted:* the hero sliding as well. That touches his motor, so it is medium.

**4. Bells struck in an order** (*small*)
- *From:* sequence and melody puzzles (Zelda's songs; our own "watch's rounds").
- *What:* three or four bells, each with its own note. A stone tablet, or a tune heard once in the
  room, gives the order. A wrong bell starts the set over. A later room asks for the order backwards.
- *Fits:* it is `PlateSequence` again, fed by hits instead of steps. It teaches by sound, which no
  puzzle does yet. Bells don't swing (still world); the note is the feedback.
- *Reuses:* `PlateSequence`, `PlateOrders`, the crystal's hit handling, a sign.
- *New:* a bell node, one picture, notes baked by `make_audio.gd`.

### B. Puzzles that use what the hero already carries

**5. Fire carried by an arrow** (*small to medium*)
- *From:* Zelda (lighting a stick or an arrow at a fire to burn something far off; Wind Waker's
  Dragon Roost teaches it room by room).
- *What:* an arrow shot through a burning brazier catches fire and lights the first unlit torch it
  hits. It also burns a web or a dry bramble over a doorway. This lets a room hold its timed torches
  far apart, out of reach on a ledge or across a pit.
- *Fits:* it is the bow (the keep's item) working with the dark and torches (the crypt's), so it
  joins the two dungeons. The arrow's flame is drawn in code like the sword's trail.
- *Reuses:* `torch.gd`'s flag and `burn_time`, `Hit` kinds, the arrow's flight.
- *New:* a "lit" state on the arrow, a check where the arrow crosses a torch, a burnable `Breakable`
  (data: `breaks_on: ["fire"]`).

**6. The shield turns a bolt** (*medium*)
- *From:* Zelda's mirror shield and returned shots.
- *What:* a stone face in the wall spits a slow bolt along a row. Held up at the right moment, the
  Wooden Shield sends it straight back. A turned bolt hits a crystal that nothing else can reach,
  because the crystal faces only the bolt's line.
- *Fits:* it gives the new shield a use outside fights. A bolt is a creature-like projectile, not
  scenery, so the still world is untouched.
- *Reuses:* `BlockRules` (the 120° front), the projectile code, crystals.
- *New:* a turret node (no monster), a "returned" state on a projectile, art for the face and the bolt.

**7. The can cools lava; water fills a basin** (*small to medium*)
- *From:* Golden Sun's power that freezes water into a pillar; our own block-in-a-pit.
- *What:* in the Ember Hollow, a full watering can poured on a lava cell cools it to dark stone you
  can stand on, which makes a stepping path. A second form: a dry stone basin in a dungeon is filled
  from the can, and a full basin weighs down its plate.
- *Fits:* it brings a farm tool into the dungeon, and the can's water (`water`, ten pours) becomes a
  resource to plan. Cooled lava stops moving, which the still world allows. **Decide:** whether
  cooled lava stays cool for good or until morning (the quarry's rocks come back each morning).
- *Reuses:* `ToolUse.decide()`, the can's ammo, lava tiles (atlas rows 38–39), `can_sink()`'s
  pit-filling as the model.
- *New:* a cooled-lava tile (new atlas tile at the end), a kept cell list (like broken rocks), a
  basin node.

**8. Rooms that want the land's tools** (*small*)
- *From:* Ittle Dew and Zelda: earlier tools open the way in later places.
- *What:* thick roots across a dungeon doorway that only the axe cuts. A boulder in a side room
  that wants the Copper or Iron Pickaxe. A heart piece or a chest of ore behind them.
- *Fits:* these are "curiosity pays" side rooms, and a reason to bring the farm's tools below.
- *Reuses:* everything: `Breakable` with the axe, `Rock` with `wants`, `ToolUse.PICK_WEAK`.
- *New:* a sketch change and nodes; perhaps a root picture. Almost all data.

### C. Puzzles that use the farm, the clock and energy (Tabbyhollow's own)

**9. A seed that grows into a way up** (*medium*)
- *From:* Golden Sun's growing vines; Sea of Stars' things that change by day and night.
- *What:* a patch of damp earth under a high ledge in a dungeon. Sow a climbing bean there and water
  it. At the next dawn it has grown into a ladder of vines that leads up. Gathered beans can be sown
  on the farm.
- *Fits:* it is the farm reaching into the dungeon, and it costs a day: "a day is a budget". It grows
  in one step at dawn, as saplings do, with no sway. **It only works where the clock runs:** the
  quarry and outdoor ruins (the North Fields, the Old Wood's shrine). The keep's and crypt's clocks
  stand still.
- *Reuses:* `Crops` (a crop file in `data/crops/`), `Farm`'s morning, the can, ledges and stairs.
- *New:* a dungeon soil patch that keeps its own crop (a small `Farm` of one cell, or a flag), a
  vine ladder that works like stairs, a seed and its art.

**10. A shaft of daylight by the hour** (*medium*)
- *From:* Sea of Stars' sunlight and moonlight puzzles.
- *What:* a crack in a cavern's roof sends a shaft of daylight onto the floor. It falls on a different
  cell each hour of the day, and a sigil there wakes only while the light is on it. Mid-morning it
  lights one plate, mid-afternoon another. A second form: a moon-door that opens only at night.
- *Fits:* the hour already lights the world (`DayClock`, `Ambience`), and the quarry's clock runs.
  The shaft changes cell on the hour, in one step, so it never drifts. **The risk:** waiting for the
  right hour is dull. Make it a side treasure, never the only way on, and let a clue say the hour.
- *Reuses:* `DayClock`, `AreaLighting` (one more light), `PuzzleRules`-style flags.
- *New:* a shaft light node that reads the hour, a sigil plate that wants "lit" as well as weight.

**11. A windlass that costs energy** (*small*)
- *From:* winches and cranks in many adventure games; Golden Sun's warning about field costs.
- *What:* a winch raises a heavy portcullis or lowers a bridge across a pit. Each turn is held for a
  moment and costs a little energy, like a stroke of the hoe. A tired hero can still do it, just
  slower. It never costs hearts.
- *Fits:* energy becomes part of the dungeon, which pillar 1 asks for, and the Farming or Mining skill
  makes it cheaper (`GameState.energy_cost()`). **The user's rule:** no new energy cost without their
  word, so the cost is a question below.
- *Reuses:* `EnergyRules`, `energy_cost()`, the tool stroke's pose, shutters.
- *New:* a winch node and picture; one cost in `energy.json` (the user's word first).

### D. Bigger ideas

**12. Things seen only in light** (*medium*)
- *From:* the "see the hidden floor" lenses of the genre; our own Bogwisp, which has a body only
  in light.
- *What:* in the crypt's dark, some planks over a pit, or a hidden doorway, are there only while a
  light reaches them, the Lantern or a burning torch. A torch that gutters out takes the bridge with
  it. Wall writing shows only in light, too.
- *Fits:* `WispBrain.lit` and `LightRules` already answer "is this cell lit?". The crypt is about
  light, so this deepens its idea. Nothing moves: the thing is there or not.
- *Reuses:* `LightRules`, `AreaController.holds_at()`, timed torches, pits.
- *New:* a "lit floor" node that tells the terrain when its cell is solid ground, plus art.

**13. Mirrors and a beam of light** (*large*)
- *From:* light-and-mirror rooms (Zelda, Sea of Stars and many puzzle games).
- *What:* a steady beam from a lit brazier or a sun-crack. Mirrors on stands are turned a quarter
  with a right click (four ways only), and the beam must reach a crystal eye. Later, mirrors on push
  blocks.
- *Fits:* a beam is light drawn in code and doesn't flicker or move, which the still world allows. It
  would suit the crypt or a deep quarry floor. To avoid the jam-game trouble, the mirror turned is
  always the one in front of him.
- *Reuses:* the grid, `push_block.gd`, crystals, `AreaLighting` for the glow.
- *New:* `BeamRules` (pure: trace across cells, reflect, stop at walls), a beam drawer, mirror art
  in four facings, tests.

**14. The cistern's water, raised and lowered** (*large*)
- *From:* the Water Temple and Mario 64's water levels: one lever that changes the whole place.
- *What:* the Cistern gets its water. Two sluice wheels set it high or low. Low, the channels are
  floor you can walk through. High, they are water (solid), and blocks on rafts float up to a
  ledge's height. Only two states, with a gauge on the wall, to avoid the Water Temple's confusion.
- *Fits:* water is the one thing allowed to move, and the level changes in one step with the dim
  that comes with crossing a room. **This changes a dungeon already built and played,** so old saves
  need care (`open_if_past`, `sunk_if_past` show how).
- *Reuses:* the height grid, water tiles and `WaterSurface`, flags, shutters.
- *New:* terrain that switches cells between water and floor at run time (the area builds its
  terrain once today), reflections and banks redrawn, a new save flag, many tests.

**15. A puzzle nook on some quarry floors** (*medium to large*)
- *From:* Stardew's mines (which have none: the gap) and Moonstone Island's small dungeon puzzles.
- *What:* on some floors, rolled like the ore, one corner is a small sealed nook with a chest. It opens
  to a short puzzle drawn from a handful of hand-made templates: a plate and a block, two timed
  crystals, a bell order, a torch pair. The puzzles are never generated, only chosen.
- *Fits:* it gives the daily quarry a reason to look around, with the same seed as `mine_roll()`.
  It must never block the ladder: the ladder is in sight and is never part of the puzzle.
- *Reuses:* `MineRolls`, every piece above, `LeftItems`-style day keeping.
- *New:* templates (small scenes or data) placed on the map's free cells, a roll for which floors
  have a nook and which template it uses, tests that every template can be solved.

## 4. How we would teach and pace them

- **Keep the Cistern's way:** each new piece first alone in a room where nothing can go wrong, then
  combined, then twisted (introduce, develop, twist, conclude).
- **A clue in the room, never a helper.** We already use stone inscriptions. Keep them short and in
  the world's voice, and show the rule in the room (a bell's note heard once; a lit sigil before the
  dark one).
- **No dead ends.** Each block room has a reset bell (idea 2), or no wall a block can be lost to. Timed
  pieces start over on their own. Nothing that costs a day is the only way forward.
- **Few states.** Two water levels, not three. Four mirror facings, not free turning.
- **Don't repeat the trick.** Sea of Stars' reviewers grew tired of the same day-and-night puzzle. Use
  each piece in a handful of rooms, each one a different take on it.

## 5. Shortlist (ranked)

1. **The reset bell (2)** — small. It fixes the one dead end we know of, the Keep's plate room, and
   makes every later block room safe. Do it first, with whatever else is chosen.
2. **Standing posts on a crystal (1) and the polished floor (3)** — small. Together they make a new
   kind of room from pieces we almost have, and could fill a side wing of an existing dungeon or a
   new one.
3. **Fire carried by an arrow (5)** — small to medium. It ties the keep's bow to the crypt's torches
   and gives the timed-torch rooms new shapes.
4. **The can cools lava (7) and the land's tools below (8)** — small. These are the cheapest
   "Tabbyhollow's own" puzzles: farm tools used in the deep, mostly data.
5. **A seed that grows a way up (9)** — medium. This is the idea no other game we found has, a
   farming puzzle in a dungeon. It fits where the clock runs.
6. **Things seen in light (12)** — medium. It deepens the crypt's idea.

Kept for later: the mirrors (13) and the cistern's water (14) are large, and each is worth a
dungeon of its own. The daylight shaft (10) and the quarry nooks (15) are good, but they need care
so they are never tedious. The windlass (11) waits on the user's word about energy.

**Recommendation:** a small first step of ideas 2, 1 and 3, tried in one new room of an existing
dungeon (or the quarry, with no new area). Then ask whether to go on to 5, 7 and 9.

## 6. Questions for the user

1. **Where should new puzzles go?** Into the dungeons we have (a new wing or a changed room in the
   Cistern, the Keep or the Crypt), into the quarry, or into a **new dungeon**? A new dungeon is a new
   area, which CLAUDE.md says to ask about. The GDD's pillar 4 also wants a new item for it.
2. **Should the farm, the clock and energy reach into the dungeons** (ideas 7, 9, 10, 11), or should
   dungeons stay apart from the farm's day?
3. **May a puzzle cost energy** (the windlass, 11)? Today only work, sprinting and fighting do.
4. **Old rooms:** may rooms you have already played change (the Cistern's water, a reset bell in the
   Keep), or should new puzzles only go in new rooms?
5. **How hard?** Like the Cistern (gentle) or the Keep's harder rooms, and should side treasures be
   harder than the way on?
6. **Which ideas, if any, should become a plan?** (Recommended: 2, 1 and 3 first.)

## Sources
[kisho]: https://www.mcvuk.com/development/video-nintendos-level-design-secrets-in-four-steps
[kisho2]: https://www.nintendolife.com/news/2015/03/video_nintendos_four_step_stage_design_is_why_you_love_super_mario_games_so_much
[dragon]: https://www.zeldadungeon.net/?p=10933
[ww]: https://zeldauniverse.net/features/an-analysis-of-wind-wakers-puzzles-excerpt-from-the-symbolism-of-zelda/
[water]: https://www.zeldadungeon.net/?p=11084
[wt-wiki]: https://www.wikipedia.org/wiki/Water_Temple_(Ocarina_of_Time)
[tide]: https://tvtropes.org/pmwiki/pmwiki.php/Main/TideLevel
[stone]: https://www.zeldadungeon.net/dungeon-week-the-inverted-symmetry-of-stone-tower-temple/
[ittle]: https://www.gamezebo.com/reviews/ittle-dew-review/
[ittle2]: https://www.siliconera.com/ittle-dew-2-developer-talks-complex-dungeon-system/
[gs-growth]: https://goldensunwiki.net/wiki/Growth_Psynergy_series
[gs]: https://twincritics.blogspot.com/2008/06/golden-sun-psynergy-and-puzzles.html
[sos1]: https://shacknews.com/article/136801/sea-of-stars-review-score
[sos2]: https://www.videogamer.com/reviews/sea-of-stars-review
[sos3]: https://medium.com/@OrganicTaste/review-sea-of-stars-exceeds-expectations-63f63b7f6482
[cs]: https://zeldawiki.wiki/wiki/Crystal_Switch
[sb]: https://zelda.fandom.com/wiki/Switch_Block
[ice]: https://bulbapedia.bulbagarden.net/wiki/Ice_(tile)
[mirror]: https://tvtropes.org/pmwiki/pmwiki.php/Main/LightAndMirrorsPuzzle
[beam]: https://rawg.io/games/beam-reflector
[dead]: https://jsokoapplet.sourceforge.io/sokoban/deadlocks.html
[lufia]: https://kotaku.com/more-rpgs-should-have-puzzles-like-lufia-iis-1593846243
[reset]: https://tvtropes.org/pmwiki/pmwiki.php/Main/PuzzleReset
[tunic]: https://blog.playstation.com/2022/09/21/the-creation-of-tunics-invaluable-in-game-manual/
[tunic2]: https://80.lv/articles/tunic-s-developer-on-creating-the-in-game-manual-full-of-mysteries
[eagle]: https://www.zeldadungeon.net/?p=11020
[sdv]: https://forums.stardewvalley.net/threads/a-dungeon-with-puzzles.1174
[moon]: https://cozygamereviews.com/cozy-rpgs/moonstone-island-review/
[moon2]: https://twinfinite.net/reviews/moonstone-island-review/

- [Nintendo's four steps (MCV/Develop)][kisho] · [Nintendo Life][kisho2]
- [Dragon Roost (Zelda Dungeon)][dragon] · [Wind Waker's puzzles (Zelda Universe)][ww]
- [The Water Temple (Zelda Dungeon)][water] · [Water Temple (Wikipedia)][wt-wiki] · [Tide Level (TV Tropes)][tide]
- [Stone Tower's inverted symmetry (Zelda Dungeon)][stone]
- [Ittle Dew review (Gamezebo)][ittle] · [Ittle Dew 2's dungeons (Siliconera)][ittle2]
- [Growth (Golden Sun Wiki)][gs-growth] · [Golden Sun's psynergy and puzzles (Twin Critics)][gs]
- [Sea of Stars (Shacknews)][sos1] · [VideoGamer][sos2] · [Medium][sos3]
- [Crystal Switch (Zelda Wiki)][cs] · [Switch Block (Zelda Fandom)][sb]
- [Ice tile (Bulbapedia)][ice]
- [Light and Mirrors Puzzle (TV Tropes)][mirror] · [Beam Reflector (RAWG)][beam]
- [Sokoban deadlocks][dead] · [Lufia II's puzzles (Kotaku)][lufia] · [Puzzle Reset (TV Tropes)][reset]
- [Tunic's manual (PlayStation Blog)][tunic] · [80.lv][tunic2]
- [Eagle's Tower (Zelda Dungeon)][eagle]
- [A dungeon with puzzles (Stardew Valley forums)][sdv]
- [Moonstone Island (Cozy Game Reviews)][moon] · [Twinfinite][moon2]
