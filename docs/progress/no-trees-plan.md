# No trees on the maps: the plan (2026-12-06)

**Status: built (605d9f7) and approved (2026-12-06, "Approve", shown the summary and the pictures). Not played by hand.**

## The user's answers (2026-12-06)

Both stops answered as recommended ("As recommended"):

1. **The North Fields' hidden meadow: "Let it open".** The thicket goes; the chest stays where it is
   with its five bombs, now in plain sight.
2. **Willowmere's nook: "Water and reeds".** Under the two rows of willows the water and reeds they
   stood on are put back (both solid), so the nook is still reached only by the one cell of ground
   at (37, 5..8). The seven lone willows become marsh ground.

The user's request (2026-12-06): "remove all trees". Narrowed with them:

- **Every tree, the Old Wood too:** no tree stands on any map. Where one stood, the ground is open
  ground he can walk on, like what lies round it (grass, or the marsh's ground).
- **Keep the saplings:** oak and cherry saplings set down on the homestead still grow into trees
  (`Placement`, `PlacedThings`, `Scenery.stand()`), and everything that draws or fades a grown tree's
  crown stays.

## What a "map tree" is

A block of kind `tree`, `cherry` or `willow` in `tools/greybox/build_maps.gd` (and the homestead
sketch's `t`). The baker lays solid ground at the block's height on the Height layer and a tree tile
(`prop_tree`, `_b`, `_c`, the canopy's four, `prop_cherry`, `prop_willow`) on the Decor layer;
`Scenery.build()` stands a tall picture in each. Nothing else in any scene is a tree: the quarry's
`T` is a timber prop, and no other area has a tree block. Removing a block (or the sketch's `t`)
and re-baking leaves the cell as what lies under it.

## What each map loses

| Area | Tree cells | Where |
|---|---|---|
| Hearthvale | 24 | two oaks on the east meadow (2x2), two cherries (2x2) west and south-east, eight lone cherries by the chapel, the pond and the main path |
| North Fields | 72 | the thicket round the hidden meadow (52), an oak on the plateau, two oaks and two cherries about the fields |
| Old Wood | 652 | everything but the keep's front, the forecourt, the road, the two clearings, the shrine and its nook |
| Willowmere | 33 | the two rows of willows in the north-east (26) and seven lone willows |
| South Field | 12 | an oak on the plateau and two in the west meadow |
| Homestead | 11 | the old trees (`t`) left standing about the land |

## What opens up

### Stops: two secrets that trees keep

1. **The North Fields' hidden meadow (the first secret).** The thicket (2..12, 2..8) closes a
   meadow (3..7, 3..6) whose only way in is a path one tree wide from beside the road (8..12, 5).
   In it stands `MeadowChest`, a chest of five bombs (`countryside_test.gd`, "a gap in the tree line
   hides a meadow with bombs"). With the thicket gone the meadow is open on every side: the chest
   stands in plain sight in the field, and there is no secret.
   - **Recommendation: let it open.** The chest stays where it is and still gives its five bombs;
     only the hiding goes. It is the literal reading of "every tree" and needs no new art. The test
     keeps "the meadow can be reached" and "the chest gives five bombs" and drops "a path one tree
     wide".
   - Other ways: (b) ring the meadow with something that is not a tree, from the map's own pieces
     (a fence or rocks, with the same one-cell gap), which keeps the secret but puts a strange ring
     in the field; (c) keep the thicket as the one exception.
2. **Willowmere's nook (the heart piece).** The two rows of willows (30..36, 5..8) stand between
   the east bank and a nook (31..37, 2..4) where `MarshHeartPiece` lies; the only way in is one
   cell of ground east of them (37, 5..8), under their crowns (`willowmere_test.gd`, "the heart
   piece is reached only by the way behind the willows"). As written ("open ground like what lies
   round it, the marsh's ground"), those 26 cells would become marsh land and join the east bank to
   the nook: the heart piece in the open.
   - **Recommendation: put back what lies under the willows, not land.** The willow block was laid
     over the reed bed (rows 7 and 8) and open water (rows 5 and 6); without it those cells are
     reeds and water again, both solid. The nook is still reached only by the one cell of ground
     at (37, 5..8): the way round stays, only the crowns that hid it go, so it is in sight. The
     seven lone willows stand on land and become marsh ground as asked. The test keeps "every way
     passes through the way round" and drops "a crown hangs over the way" and "the woods to its
     east" (that side is open water since the vibrant plan's V2).
   - Other ways: (b) marsh ground as written, and the nook is open from the east bank; (c) keep
     the two rows of willows as the one exception.

### Not stops, but worth knowing

- **The Old Wood becomes an open field** before the keep. The keep's stone front, its gate
  (`KeepChain`) and the walled shrine (its cracked wall still the only way to its heart piece) stay
  closed. The winding road stays as a path, but nothing keeps him on it: the two clearings
  (bats in the west; slimes and an archer in the south-east) are no longer rooms, and its monsters
  can walk the whole map. The map's edge keeps him in and the only way out is still the road's
  end, as everywhere since V2. The mist does not need the trees (it is laid over the whole area by
  the camera, `Mist`) and the fireflies are spawn markers in the clearings: both stay. Its scatter
  (tufts, mushrooms, pebbles) falls on the new open ground too.
- **The homestead:** the eleven old trees' cells become grass. A pasture fenced round where one
  stood gains that cell of grass (a cell of grazing); none of the land's overgrowth or its counts
  change.
- **Hearthvale, the North Fields' other trees, the South Field:** grass (at the tree's height on a
  plateau or the north rise). Nothing they closed mattered to play.
- **Saplings:** untouched. `Scenery`, `SceneryAtlas`, the tree tiles in the atlas and the crown's
  fading all stay, since a grown sapling uses them.

## How it is built (after the user's answers)

1. Take the tree blocks and the sketch's `t` out of `build_maps.gd` (and the willow rows as the
   user decides), and re-bake the six areas with `build_maps.gd -- village north_fields old_wood
   willowmere south_field homestead`.
2. Tests: every test that holds a tree, a cherry, a crown, a solid tree cell, or counts reachable
   cells changes with it; a new test holds "no map tree in any outdoor area" (no tree tile on any
   Decor layer, `scenery.by_cell` empty on load) while a sapling set down on the homestead still
   grows into a tree that `Scenery` stands.
3. Docs: `GDD.md`, `TECH_DESIGN.md`, a line in `DECISIONS.md`, the log; pictures before and after
   in `docs/progress/no-trees/`.

## As built (2026-12-06)

- `build_maps.gd`: the `tree`, `cherry` and `willow` blocks are out of the six maps, and the
  homestead's `t` (with its legend entry); the ground blocks that only cut clearings out of trees
  (the North Fields' meadow and path, the Old Wood's forecourt, clearings and shrine nook) went with
  them, since the base is the same ground. The maps re-baked: only their tile data changed
  (Willowmere's scene also had one property line moved by the engine's save).
- Kept for the saplings: `Scenery`, `SceneryAtlas`, `Petals`, `Reflections`' trees, the atlas's tree
  tiles and the baker's tree kinds. No map uses them now.
- What lies where the trees stood: grass at the tree's height (the village's north rise and east
  meadow, the plateaus), the marsh's ground for the seven lone willows, water and reeds for the two
  rows. Every one of Hearthvale's 24 tree cells can be walked to (1,505 cells from the square).
- Not changed: the village's three spots of fallen blossom (`BlossomA` to `C`) lie where they were,
  under no tree now; the Old Wood's mist and fireflies; the title picture's trees (the title is not
  a map). No number changed.
- Tests: `tests/world/no_trees_test.gd` (new: no area's Decor layer has a tree tile, the six areas
  that had trees stand none, and an oak sapling set down on the homestead still grows into the one
  tree there); `nature_test.gd` (its trees are an oak and a cherry grown on the homestead; the
  village's cherries gone and their cells walkable; no petals round a planted cherry; no tree
  mirrored in the pond); `countryside_test.gd` (the meadow lies open, the chest still gives five
  bombs); `willowmere_test.gd` (the way round is still the only way; water and reeds where the rows
  stood; the lone willow at (3, 11) open); `homestead_test.gd` (grass where the old trees stood);
  `build_mode_test.gd` (an old tree's cell can be built on); `placeables_test.gd`, `home_test.gd`
  (24 more cells), `south_field_test.gd` (the arrow stops in the plateau's rock), `decor_test.gd`
  (the woods' kinds and canopy test taken out).
- Pictures: `docs/progress/no-trees/`, a before and after of the whole map of Hearthvale, the North
  Fields, the Old Wood, Willowmere, the homestead and the South Field at noon (taken with a scratch
  script that stitches screen-sized views; `tools/capture.gd` is unchanged).
- Not played by hand.
