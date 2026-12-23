extends SceneTree
## Fills the Height layer of each greybox area with its layout below, after build_tileset.gd
## (the tile atlas is a PNG since 2026-11-19). Bakes every area, or just the ones named:
##   godot --headless --path . -s res://tools/greybox/build_maps.gd [-- village ...]
## It OVERWRITES each Height layer, including anything painted in the editor since. The rest
## of each scene is hand-written and kept as it is.
##
## Layout rules the tests check (tests/world/village_test.gd):
## - the north rise is reached by its stairs; the east meadow by the stairs at its south end,
##   and its long west edge is a one-way ledge down to the road;
## - houses, the chapel, the well and the pond are solid (no map has trees since 2026-12-06:
##   docs/progress/no-trees-plan.md; only a sapling grown on the homestead is a tree);
## - the south road leaves the map at its edge (no woods round the edges since the vibrant
##   plan's V2, 2026-11-29: the map's edge itself keeps the hero in);
## - the houses have a door in their front wall (tests/world/doors_test.gd): the weaver's, the
##   elder's, the shop's and (P2b) the hero's own cottage, west of the weaver's.
## House interiors are 11x9 rooms: log walls, the way out a doormat in the middle of the
## bottom wall at (5, 8).
## The South Field (H3's enemy ground, tests/world/south_field_test.gd): the road from the
## village comes in at the top; slimes in the western meadow; a goblin archer on the eastern
## plateau, reached by its stairs, with a one-way ledge all round; bats in the stone ruin,
## where a stairway leads down to the Ruin Cellar.
## The Ruin Cellar (H5's test dungeon, tests/world/dungeon_test.gd): three 15x11 rooms stacked
## north to south inside thick walls, joined by doorways at x = 7 that its doors close; a
## stairway in the inner room leads down to the Cistern.
## The Cistern (H6's puzzle rooms, tests/world/puzzle_test.gd): five 15x11 rooms on a 2x3 grid,
## (0,2) push block -> (0,1) pressure plate -> (1,1) switch -> (1,0) cracked wall -> (0,0)
## the combined room; the sixth room, (1,2), is a secret behind a cracked wall (H12).
## The Old Keep (H7's dungeon, tests/world/keep_test.gd): ten 15x11 rooms on a 3x4 grid; the
## gate is in the south wall, the way out behind the boss in the north wall of (1,1).
## The Chapel Crypt (H14's dungeon, tests/world/crypt_test.gd): ten 15x11 rooms on a 3x4 grid,
## the keep's shape mirrored; the stairs up to the chapel are in the south wall. Its pits are
## "pit" blocks (the top row of each shows the far wall).
## The countryside (H8, tests/world/countryside_test.gd): the village's north road leads to the
## North Fields (a stream and its bridge, a plateau, a farm plot, the meadow with its chest of
## bombs, hidden by a thicket until the trees went), then the Old Wood (open ground since the
## trees went: a road from the fields to the keep's front and gate, and a walled shrine with a
## cracked wall and a heart piece).
## Willowmere (2026-11-17, tests/world/willowmere_test.gd): a marsh reached from the village's
## east meadow; water and reeds block, boardwalks are the paths, a nook reached by one cell of
## ground round its pools (the willows that hid it went with every map tree, 2026-12-06).
## The Homestead (2026-11-17, tests/world/homestead_test.gd): the hero's farm west of the village,
## at the end of the lane: the road in, the farmhouse and the path to its door, a pond, and the
## land's overgrowth as markers.
## The Ploughlands (the wasteland pivot's N8, 2026-12-22, tests/world/ploughlands_test.gd): one
## wide map east of the village (80 by 45), its road in from Hearthvale's south-east corner.

## Each area: scene, size in cells, blocks, and optionally the base kind (default grass).
## Block = [x, y, width, height, terrain height, kind]; kind is "ground", "stairs", "path" (at
## that height) or a fixed-height kind from GreyboxTiles (solid, floor or furniture; the
## height is then ignored). Everything else is the base at height 0. Later blocks win.
## Details come by themselves: a roof block's top row gets a ridge and its bottom row eaves,
## and walls get a window every third cell (doors, laid later, replace them). Rocks,
## fences and the 2x2 "well" become solid ground at the block's height (so they sit on grass of
## any height) with their picture on the Decor layer.
## Grass, pots and critters: "spawns" blocks [x, y, width, height, kind] paint markers on a hidden
## Spawns layer, and the area turns each into its node on load (GreyboxTiles.MARKER_KINDS).
## A map may name its "prop_ground": the solid ground its props stand on (default the grass's
## "solid_ground"; the marsh's is "marsh_solid").
## A map may be drawn as a "sketch" (the Old Quarry's are): rows of characters, a cell each,
## laid before its blocks. "#" is the map's base (cave wall), "~" water, "^" raised floor (a
## ledge at height 1), "G" the same with an archer's place on it, "S" stairs up to it, "T" a
## timber prop, "o" floor with a rock marker on it, "=" floor with rails on it, and anything
## else floor: the letters only mark where the scene's own nodes stand (the way in, monsters,
## the lift). A cave wall with floor to its south shows its face.
## A sketch may have a "legend" of its own (the Homestead's has): each character it names lays
## [kind, height] in its cell, and every other character leaves the map's base showing. Its
## "marks" then say which characters are spawn markers (character -> marker kind).
## A map may have a "zone" (the wasteland pivot, N6: the three countryside maps): the characters
## of its sketch that are cells of its zone, where the ground can be changed. The baker writes
## them into the scene as the area's `zone_rows` (Zone reads them); such a sketch has an empty
## "legend", so it lays no tile and only marks cells. Nothing is scattered on a marked cell.
## A map may name its "wall" and "face" (the Ember Hollow's basalt): the wall kind that shows
## its face where floor lies south of it, and that face (default the quarry's cave wall).
## Optional looks, on the Decor layer (never read for movement):
## - "decor": blocks [x, y, width, height, kind] of GreyboxTiles.DECOR_KINDS;
## - "scatter": { "seed", "kinds": [[kind, percent], ...] } sprinkled over open ground,
##   never on paths, solids, doors, exits, people, items or arrival spots.
const MAPS: Dictionary = {
	"village": {
		"scene": "res://world/areas/village/village.tscn",
		"size": Vector2i(48, 36),
		"blocks": [
			# The north rise, with the old chapel on it. Its woods along the top were taken away at
			# the user's word (the vibrant plan, V2, 2026-11-29), as were the woods round the edges.
			[0, 0, 48, 8, 2, "ground"],
			# The chapel: slate over stone, with lancet windows and an arched double door.
			[18, 2, 12, 2, 3, "roof_blue"],
			[18, 4, 12, 1, 3, "chapel_window"],
			[18, 5, 12, 1, 3, "chapel_wall"],
			[23, 5, 2, 1, 3, "chapel_door_l"],
			[22, 8, 4, 1, 1, "stairs"],
			# The road north to the fields: along the chapel front, then up through a gap in the woods.
			[22, 6, 16, 2, 2, "path"],
			[36, 0, 2, 6, 2, "path"],
			# The east meadow: a long ledge down to the road, stairs at its south end. It runs to the
			# map's edge (where the woods stood until the vibrant plan's V2).
			[38, 12, 10, 18, 1, "ground"],
			[40, 30, 3, 1, 1, "stairs"],
			[40, 25, 1, 1, 1, "rock"],
			# Houses: a roof over a half-timbered upper floor and a ground floor. Two thatched
			# cottages, Elder Bram's under blue slate, and the shop under red tiles.
			[6, 11, 6, 2, 3, "roof_thatch"],
			[6, 13, 6, 1, 3, "wall_upper"],
			[6, 14, 6, 1, 3, "wall"],
			[14, 11, 6, 2, 3, "roof_thatch"],
			[14, 13, 6, 1, 3, "wall_upper"],
			[14, 14, 6, 1, 3, "wall"],
			[28, 11, 6, 2, 3, "roof_blue"],
			[28, 13, 6, 1, 3, "wall_upper"],
			[28, 14, 6, 1, 3, "wall"],
			[6, 21, 6, 2, 3, "roof"],
			[6, 23, 6, 1, 3, "wall_upper"],
			[6, 24, 6, 1, 3, "wall"],
			# Doors: the hero's own (P2b), the weaver's, the elder's and the shop's.
			[8, 14, 1, 1, 0, "door"],
			[16, 14, 1, 1, 0, "door"],
			[30, 14, 1, 1, 0, "door"],
			[8, 24, 1, 1, 0, "door"],
			# Roads: north-south from the stairs out through the woods; east-west across.
			[22, 9, 4, 27, 0, "path"],
			[3, 16, 35, 2, 0, "path"],
			# The well.
			[18, 19, 2, 2, 0, "well"],
			# A fenced field with a gate.
			[4, 27, 10, 1, 0, "fence"],
			[4, 33, 10, 1, 0, "fence"],
			[4, 27, 1, 7, 0, "fence"],
			[13, 27, 1, 7, 0, "fence"],
			[8, 27, 2, 1, 0, "ground"],
			# The pond.
			[28, 26, 6, 4, 0, "water"],
			# Rocks about the village. (Its oaks and cherry trees were taken away at the user's word,
			# 2026-12-06: docs/progress/no-trees-plan.md.)
			[33, 20, 1, 1, 0, "rock"],
			[16, 26, 1, 1, 0, "rock"],
			# H12: a market stall in the square with a keg and a crate, lamp posts along the road.
			[29, 19, 3, 2, 0, "stall"],
			[32, 19, 1, 1, 0, "keg"],
			[32, 20, 1, 1, 0, "crate"],
			[21, 12, 1, 1, 0, "lamp"],
			[26, 12, 1, 1, 0, "lamp"],
			[21, 21, 1, 1, 0, "lamp"],
			# Crates by the shop, hay and logs by the field, a washing line west of the square.
			[12, 23, 1, 1, 0, "crate"],
			[12, 24, 1, 1, 0, "keg"],
			[15, 28, 1, 2, 0, "hay"],
			[16, 32, 1, 1, 0, "logs"],
			[2, 19, 1, 1, 0, "post"],
			[5, 19, 1, 1, 0, "post"],
			# A standing stone and a stump on the north rise.
			[12, 4, 1, 1, 2, "standing_stone"],
			[33, 3, 1, 1, 2, "stump"],
			# The way west to the Homestead (2026-11-17): the lane run on to the edge, approved by
			# the user (the Homestead's plan, D1; tests/world/homestead_test.gd).
			[0, 16, 3, 2, 0, "path"],
			# Farmer Oda's stall (the Homestead, phase 4): beside her by her field, where she
			# sells hens, sheep and cows. The plan's one more small re-bake of the village
			# (tests/world/homestead_test.gd holds its six cells).
			[16, 30, 3, 2, 0, "stall"],
			# The road east to the Ploughlands (the wasteland pivot, N8): off the south road and
			# along rows 32 and 33 to the map's edge, over open ground south of the pond and of
			# the east meadow's stairs (tests/world/ploughlands_test.gd holds its cells).
			[26, 32, 22, 2, 0, "path"],
		],
		"spawns": [
			# Tall grass (three tufts round the heart piece in the west edge's corner hide it: with the
			# woods gone, the vibrant plan's V2), pots, chickens in and by the field, butterflies over flowers.
			[1, 30, 1, 1, "grass"],
			[0, 29, 1, 1, "grass"],
			[0, 31, 1, 1, "grass"],
			[2, 12, 2, 1, "grass"],
			[44, 13, 2, 1, "grass"],
			[34, 30, 2, 1, "grass"],
			[27, 30, 1, 1, "grass"],
			[13, 21, 1, 1, "pot"],
			[34, 14, 1, 2, "pot"],
			[6, 29, 1, 1, "chicken"],
			[10, 31, 1, 1, "chicken"],
			[14, 26, 1, 1, "chicken"],
			[11, 15, 1, 1, "butterfly"],
			[30, 15, 1, 1, "butterfly"],
			[44, 26, 1, 1, "butterfly"],
			[7, 15, 1, 1, "butterfly"],
		],
		"decor": [
			# Flower beds along the house fronts, leaving the doorsteps clear.
			[6, 15, 2, 1, "flowers_red"],
			[10, 15, 2, 1, "flowers_yellow"],
			[14, 15, 2, 1, "flowers_blue"],
			[18, 15, 2, 1, "flowers_red"],
			[28, 15, 2, 1, "flowers_yellow"],
			[32, 15, 2, 1, "flowers_blue"],
			[6, 25, 1, 1, "flowers_red"],
			[10, 25, 2, 1, "flowers_yellow"],
			# Lily pads on the pond.
			[29, 27, 1, 1, "lily"],
			[32, 28, 1, 1, "lily"],
			[30, 29, 1, 1, "lily"],
			# A vegetable patch on the east meadow.
			[43, 26, 3, 3, "crops"],
			# Chimneys with their smoke, the shop's sign and the chapel's cross.
			[10, 11, 1, 1, "chimney"], [10, 10, 1, 1, "smoke"],
			[18, 11, 1, 1, "chimney"], [18, 10, 1, 1, "smoke"],
			[32, 11, 1, 1, "chimney"], [32, 10, 1, 1, "smoke"],
			[10, 21, 1, 1, "chimney"], [10, 20, 1, 1, "smoke"],
			[9, 23, 1, 1, "shop_sign"],
			[23, 2, 1, 1, "cross_l"], [24, 2, 1, 1, "cross_r"],
			[20, 20, 1, 1, "bucket"],
			[3, 19, 2, 1, "laundry"],
			# Planks across the east meadow to its edge: the walk to the marsh.
			[44, 17, 4, 2, "planks"],
		],
		"scatter": {"seed": 7, "kinds": [["tuft", 6], ["flowers_red", 1], ["flowers_yellow", 1], ["flowers_blue", 1], ["pebbles", 1]]},
	},
	"elder_house": {
		"scene": "res://world/areas/elder_house/elder_house.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			[5, 1, 1, 1, 0, "hearth"],
			[1, 2, 3, 1, 0, "shelf"],
			[8, 2, 1, 1, 0, "bed"],
			[4, 4, 3, 2, 0, "rug"],
			[1, 5, 2, 1, 0, "table"],
			[1, 7, 1, 1, 0, "barrel"],
			[9, 7, 1, 1, 0, "barrel"],
			# H12: a chair at the table, a cupboard, a candle stand, a bookcase.
			[3, 5, 1, 1, 0, "chair"],
			[6, 2, 1, 1, 0, "cupboard"],
			[7, 2, 1, 1, 0, "candle"],
			[9, 4, 1, 1, 0, "bookcase"],
		],
		"spawns": [
			[8, 7, 1, 1, "pot"],
		],
	},
	# The hero's home (P2b): one room, with his bed, a hearth to cook at, and a candle. The bed
	# is against the west wall, so he stands beside it and it is never hidden behind him.
	"home": {
		"scene": "res://world/areas/home/home.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			[5, 1, 1, 1, 0, "hearth"],
			[1, 2, 1, 1, 0, "cupboard"],
			[3, 2, 1, 1, 0, "candle"],
			[1, 3, 1, 1, 0, "bed"],
			[7, 2, 2, 1, 0, "shelf"],
			[9, 2, 1, 1, 0, "barrel"],
			[4, 4, 3, 2, 0, "rug"],
			[8, 5, 1, 1, 0, "table"],
			[7, 5, 1, 1, 0, "chair"],
			[1, 7, 1, 1, 0, "plant"],
			[9, 7, 1, 1, 0, "stool"],
		],
	},
	# The insides of the Homestead's buildings (phase 3): 11 by 9 like every house's, the way out
	# a doormat in the middle of the bottom wall, which leads out before the building's door
	# wherever it stands. They stand empty of animals (phase 4's). The coop has perches and
	# nesting boxes along its back wall, the barn its troughs and feed, the shed a rack of
	# tools and sacks on a crate (bookshelves until the user's review of phase 3) and the
	# places of its two chests and its furnace (2, 2), (8, 2) and (5, 2), left clear.
	"coop": {
		"scene": "res://world/areas/coop/coop.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			# Furnished for hens since the polish plan's step E (it had the house's shelves,
			# barrels and rug), each in the cell of what it replaced: nest boxes, a roost, a
			# feeder, a sack of grain, and straw where the rug lay.
			[1, 2, 1, 1, 0, "nest_egg"],
			[2, 2, 1, 1, 0, "nest_straw"],
			[3, 2, 1, 1, 0, "nest_eggs"],
			[7, 2, 3, 1, 0, "roost"],
			[1, 7, 1, 1, 0, "feeder"],
			[9, 7, 1, 1, 0, "grain_sack"],
			[4, 4, 3, 2, 0, "straw"],
		],
	},
	"barn": {
		"scene": "res://world/areas/barn/barn.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			# Furnished for sheep and cows since the polish plan's step E (it had tables,
			# barrels and a stool), each in the cell of what it replaced: hay racks, stall
			# doors, a milk churn, a grain bin, two bales, a pail, and straw on the floor.
			[2, 2, 3, 1, 0, "hay_rack"],
			[6, 2, 3, 1, 0, "stall_door"],
			[1, 2, 1, 1, 0, "milk_churn"],
			[9, 2, 1, 1, 0, "grain_bin"],
			[1, 6, 1, 2, 0, "hay_bale"],
			[9, 7, 1, 1, 0, "milk_pail"],
			[4, 5, 3, 2, 0, "straw"],
		],
	},
	"shed": {
		"scene": "res://world/areas/shed/shed.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			[3, 2, 1, 1, 0, "tool_rack"],
			[7, 2, 1, 1, 0, "sacks"],
			[9, 2, 1, 1, 0, "barrel"],
			[1, 7, 1, 1, 0, "barrel"],
			[9, 7, 1, 1, 0, "stool"],
			[4, 5, 3, 1, 0, "rug"],
		],
	},
	"weaver_house": {
		"scene": "res://world/areas/weaver_house/weaver_house.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			[1, 2, 2, 1, 0, "shelf"],
			[6, 2, 3, 1, 0, "table"],
			[9, 2, 1, 1, 0, "barrel"],
			[1, 5, 1, 1, 0, "bed"],
			[3, 4, 3, 2, 0, "rug"],
			[8, 5, 1, 2, 0, "barrel"],
			# H12: the weaver's loom, a cupboard, a stool and a plant.
			[3, 2, 1, 1, 0, "loom"],
			[5, 2, 1, 1, 0, "cupboard"],
			[2, 7, 1, 1, 0, "stool"],
			[9, 7, 1, 1, 0, "plant"],
		],
		"spawns": [
			[1, 7, 1, 1, "pot"],
		],
	},
	"shop": {
		"scene": "res://world/areas/shop/shop.tscn",
		"size": Vector2i(11, 9),
		"base": "floor",
		"blocks": [
			[0, 0, 11, 2, 0, "inner_wall"],
			[0, 0, 1, 9, 0, "inner_wall"],
			[10, 0, 1, 9, 0, "inner_wall"],
			[0, 8, 11, 1, 0, "inner_wall"],
			[5, 8, 1, 1, 0, "doormat"],
			# Shelves of wares along the back wall; the counter, open in the middle.
			[1, 2, 9, 1, 0, "shelf"],
			[2, 4, 3, 1, 0, "table"],
			[6, 4, 3, 1, 0, "table"],
			[1, 6, 1, 2, 0, "barrel"],
			[9, 6, 1, 2, 0, "barrel"],
			[4, 6, 3, 1, 0, "rug"],
			# H12: proper counters with wares, a plant and a stool.
			[2, 4, 3, 1, 0, "counter"],
			[6, 4, 3, 1, 0, "counter"],
			[2, 6, 1, 1, 0, "plant"],
			[8, 6, 1, 1, 0, "stool"],
		],
		"spawns": [
			[2, 7, 1, 1, "pot"],
			[8, 7, 1, 1, "pot"],
		],
	},
	"ruin_cellar": {
		"scene": "res://world/areas/ruin_cellar/ruin_cellar.tscn",
		"size": Vector2i(15, 33),
		"base": "dungeon_wall",
		"blocks": [
			# Floors: the inner room (north), the hall, the entry hall (south).
			[1, 1, 13, 9, 0, "dungeon_floor"],
			[1, 12, 13, 9, 0, "dungeon_floor"],
			[1, 23, 13, 9, 0, "dungeon_floor"],
			# Doorways through the walls between rooms: entry hall to hall, hall to inner room.
			[7, 21, 1, 2, 0, "dungeon_floor"],
			[7, 10, 1, 2, 0, "dungeon_floor"],
			# The hall's side alcove, behind a shutter.
			[4, 12, 1, 9, 0, "dungeon_wall"],
			[4, 16, 1, 1, 0, "dungeon_floor"],
			# Pillars.
			[3, 25, 1, 1, 0, "pillar"],
			[11, 25, 1, 1, 0, "pillar"],
			[3, 29, 1, 1, 0, "pillar"],
			[11, 29, 1, 1, 0, "pillar"],
			[10, 14, 1, 1, 0, "pillar"],
			[10, 18, 1, 1, 0, "pillar"],
			[4, 3, 1, 1, 0, "pillar"],
			[10, 3, 1, 1, 0, "pillar"],
			# The way back up, in the entry hall's south wall; the way down, in the inner room's north wall.
			[7, 32, 1, 1, 0, "stairway"],
			[12, 0, 1, 1, 0, "stairway"],
		],
		"spawns": [
			[1, 30, 1, 1, "pot"],
			[13, 30, 1, 1, "pot"],
		],
	},
	"cistern": {
		"scene": "res://world/areas/cistern/cistern.tscn",
		"size": Vector2i(30, 33),
		"base": "dungeon_wall",
		"blocks": [
			# Floors of the five rooms.
			[1, 1, 13, 9, 0, "dungeon_floor"],
			[16, 1, 13, 9, 0, "dungeon_floor"],
			[1, 12, 13, 9, 0, "dungeon_floor"],
			[16, 12, 13, 9, 0, "dungeon_floor"],
			[1, 23, 13, 9, 0, "dungeon_floor"],
			# Doorways: push room to plate room, plate room to switch room, switch room to the
			# cracked wall's room, and the cracked wall itself into the combined room.
			[7, 21, 1, 2, 0, "dungeon_floor"],
			[14, 16, 2, 1, 0, "dungeon_floor"],
			[22, 10, 1, 2, 0, "dungeon_floor"],
			[14, 5, 2, 1, 0, "dungeon_floor"],
			# Push room: a row of pillars across it; a block fills the only gap, away from the
			# doorway, so pushing it north can't park it in front of the way out.
			[1, 26, 3, 1, 0, "pillar"],
			[5, 26, 9, 1, 0, "pillar"],
			# Plate room and switch room: a few pillars; the switch sits in a nook open to the south.
			[4, 18, 1, 1, 0, "pillar"],
			[10, 14, 1, 1, 0, "pillar"],
			[21, 14, 3, 1, 0, "pillar"],
			[21, 15, 1, 1, 0, "pillar"],
			[23, 15, 1, 1, 0, "pillar"],
			# Combined room: the treasure alcove behind a shutter, and a raised platform (no
			# stairs) with a crystal out of sword reach.
			[4, 1, 1, 4, 0, "dungeon_wall"],
			[1, 4, 4, 1, 0, "dungeon_wall"],
			[2, 4, 1, 1, 0, "dungeon_floor"],
			[9, 1, 4, 4, 1, "ledge"],
			# The way back up.
			[7, 32, 1, 1, 0, "stairway"],
			# H12: the sixth room is no longer rock: a secret room behind a cracked wall in the push
			# room's east wall (its door is in the scene), with a heart piece and pots.
			[16, 23, 13, 9, 0, "dungeon_floor"],
			[14, 27, 2, 1, 0, "dungeon_floor"],
			[18, 25, 1, 1, 0, "pillar"],
			[26, 25, 1, 1, 0, "pillar"],
			[18, 29, 1, 1, 0, "pillar"],
			[26, 29, 1, 1, 0, "pillar"],
		],
		"spawns": [
			[17, 24, 1, 1, "pot"],
			[27, 24, 1, 1, "pot"],
			[17, 30, 1, 1, "pot"],
			[27, 30, 1, 1, "pot"],
		],
	},
	"keep": {
		"scene": "res://world/areas/keep/keep.tscn",
		"size": Vector2i(45, 44),
		"base": "dungeon_wall",
		"blocks": [
			# Floors of the ten rooms (the top middle and top right are solid rock).
			[16, 34, 13, 9, 0, "dungeon_floor"],
			[1, 34, 13, 9, 0, "dungeon_floor"],
			[31, 34, 13, 9, 0, "dungeon_floor"],
			[16, 23, 13, 9, 0, "dungeon_floor"],
			[1, 23, 13, 9, 0, "dungeon_floor"],
			[31, 23, 13, 9, 0, "dungeon_floor"],
			[1, 12, 13, 9, 0, "dungeon_floor"],
			[16, 12, 13, 9, 0, "dungeon_floor"],
			[31, 12, 13, 9, 0, "dungeon_floor"],
			[1, 1, 13, 9, 0, "dungeon_floor"],
			# Doorways through the walls between rooms (their doors are in the scene).
			[14, 38, 2, 1, 0, "dungeon_floor"],
			[29, 38, 2, 1, 0, "dungeon_floor"],
			[22, 32, 1, 2, 0, "dungeon_floor"],
			[14, 27, 2, 1, 0, "dungeon_floor"],
			[29, 27, 2, 1, 0, "dungeon_floor"],
			[22, 21, 1, 2, 0, "dungeon_floor"],
			[7, 21, 1, 2, 0, "dungeon_floor"],
			[7, 10, 1, 2, 0, "dungeon_floor"],
			[37, 21, 1, 2, 0, "dungeon_floor"],
			# Entrance and great hall: pillars.
			[18, 36, 1, 1, 0, "pillar"],
			[26, 36, 1, 1, 0, "pillar"],
			[18, 40, 1, 1, 0, "pillar"],
			[26, 40, 1, 1, 0, "pillar"],
			[18, 25, 1, 1, 0, "pillar"],
			[26, 25, 1, 1, 0, "pillar"],
			[18, 29, 1, 1, 0, "pillar"],
			[26, 29, 1, 1, 0, "pillar"],
			[33, 35, 1, 1, 0, "pillar"],
			[41, 35, 1, 1, 0, "pillar"],
			# Guard room: the small key's alcove, behind a shutter.
			[4, 34, 1, 4, 0, "dungeon_wall"],
			[1, 37, 4, 1, 0, "dungeon_wall"],
			[2, 37, 1, 1, 0, "dungeon_floor"],
			# Plate room (harder dungeons, 2026-11-23): two pillars in the blocks' way.
			[6, 27, 1, 1, 0, "pillar"],
			[8, 24, 1, 1, 0, "pillar"],
			# Armoury: a ledge (no stairs) with a crystal on it, out of sword reach; two pillars.
			[9, 12, 4, 3, 1, "ledge"],
			[3, 18, 1, 1, 0, "pillar"],
			[11, 18, 1, 1, 0, "pillar"],
			# Gallery: a walkway along the north wall for the archers (no stairs), and the second
			# small key's alcove behind a shutter.
			[1, 1, 13, 3, 1, "ledge"],
			[10, 6, 1, 4, 0, "dungeon_wall"],
			[10, 6, 4, 1, 0, "dungeon_wall"],
			[10, 8, 1, 1, 0, "dungeon_floor"],
			# Twin crystals: a ledge in the north-east corner for the high one, and (harder
			# dungeons, 2026-11-23) one in the north-west corner for the third.
			[39, 23, 5, 3, 1, "ledge"],
			[31, 23, 3, 2, 1, "ledge"],
			# Big key room: the big key's alcove, behind a shutter.
			[35, 12, 1, 3, 0, "dungeon_wall"],
			[39, 12, 1, 3, 0, "dungeon_wall"],
			[35, 15, 5, 1, 0, "dungeon_wall"],
			[37, 15, 1, 1, 0, "dungeon_floor"],
			# The gate (south) and the way out behind the Warden's hall (north).
			[22, 43, 1, 1, 0, "stairway"],
			[22, 11, 1, 1, 0, "stairway"],
		],
		"spawns": [
			[17, 35, 1, 1, "pot"],
			[27, 35, 1, 1, "pot"],
			[17, 23, 1, 1, "pot"],
			[27, 23, 1, 1, "pot"],
			[17, 13, 1, 1, "pot"],
			[27, 13, 1, 1, "pot"],
		],
	},
	"crypt": {
		"scene": "res://world/areas/crypt/crypt.tscn",
		"size": Vector2i(45, 44),
		"base": "dungeon_wall",
		"blocks": [
			# Floors of the ten rooms (the top left and top middle are solid rock).
			[16, 34, 13, 9, 0, "dungeon_floor"],
			[31, 34, 13, 9, 0, "dungeon_floor"],
			[1, 34, 13, 9, 0, "dungeon_floor"],
			[16, 23, 13, 9, 0, "dungeon_floor"],
			[31, 23, 13, 9, 0, "dungeon_floor"],
			[1, 23, 13, 9, 0, "dungeon_floor"],
			[31, 12, 13, 9, 0, "dungeon_floor"],
			[16, 12, 13, 9, 0, "dungeon_floor"],
			[1, 12, 13, 9, 0, "dungeon_floor"],
			[31, 1, 13, 9, 0, "dungeon_floor"],
			# Doorways through the walls between rooms (their doors are in the scene).
			[29, 38, 2, 1, 0, "dungeon_floor"],
			[14, 38, 2, 1, 0, "dungeon_floor"],
			[22, 32, 1, 2, 0, "dungeon_floor"],
			[29, 27, 2, 1, 0, "dungeon_floor"],
			[14, 27, 2, 1, 0, "dungeon_floor"],
			[22, 21, 1, 2, 0, "dungeon_floor"],
			[37, 21, 1, 2, 0, "dungeon_floor"],
			[37, 10, 1, 2, 0, "dungeon_floor"],
			[7, 21, 1, 2, 0, "dungeon_floor"],
			# The Trench: a pit right across the room.
			[37, 34, 1, 9, 0, "pit"],
			# The Dark Path: two walls of pit, each with a gap at one end.
			[34, 17, 10, 1, 0, "pit"],
			[31, 14, 10, 1, 0, "pit"],
			# The Knight's Tomb: the Iron Sword's alcove, behind bars.
			[39, 1, 1, 3, 0, "dungeon_wall"],
			[35, 1, 1, 3, 0, "dungeon_wall"],
			[35, 4, 5, 1, 0, "dungeon_wall"],
			[37, 4, 1, 1, 0, "dungeon_floor"],
			# The Ossuary: the small key's alcove, behind bars.
			[4, 34, 1, 4, 0, "dungeon_wall"],
			[1, 37, 4, 1, 0, "dungeon_wall"],
			[2, 37, 1, 1, 0, "dungeon_floor"],
			[8, 38, 1, 1, 0, "pillar"],
			# The Broken Floor: a trench between the way in and the way on, and (harder dungeons,
			# 2026-11-23) a pit before the Reliquary's door, for a second block.
			[1, 26, 13, 1, 0, "pit"],
			[7, 23, 1, 1, 0, "pit"],
			# The Lantern's Tomb (2026-11-23): a wall across it with two gaps, each barred, one open
			# while its crystal is red and one while it is blue; the north half is cut in two.
			[31, 26, 13, 1, 0, "dungeon_wall"],
			[33, 26, 1, 1, 0, "dungeon_floor"],
			[42, 26, 1, 1, 0, "dungeon_floor"],
			[38, 23, 1, 3, 0, "dungeon_wall"],
			# The Reliquary: a pit between the hero and the far wall, and the big key's alcove.
			[1, 14, 13, 2, 0, "pit"],
			[1, 17, 4, 1, 0, "dungeon_wall"],
			[4, 17, 1, 4, 0, "dungeon_wall"],
			[4, 19, 1, 1, 0, "dungeon_floor"],
			# The stairs up to the chapel.
			[22, 43, 1, 1, 0, "stairway"],
		],
		"spawns": [
			[28, 34, 1, 1, "pot"],
			[16, 34, 1, 1, "pot"],
			[28, 42, 1, 1, "pot"],
			[16, 42, 1, 1, "pot"],
			[28, 23, 1, 1, "pot"],
			[16, 23, 1, 1, "pot"],
			[11, 31, 1, 1, "pot"],
			[9, 31, 1, 1, "pot"],
			[13, 20, 1, 1, "pot"],
			[11, 20, 1, 1, "pot"],
			[1, 42, 1, 1, "pot"],
		],
	},
	"north_fields": {
		"scene": "res://world/areas/north_fields/north_fields.tscn",
		"size": Vector2i(40, 30),
		"blocks": [
			# The road comes in at the bottom and leaves at the top. (The woods round the edges were
			# taken away at the user's word: the vibrant plan, V2, 2026-11-29.)
			# The meadow in the north-west with its chest of bombs: hidden by a thicket until every
			# map tree was taken away at the user's word (2026-12-06, docs/progress/no-trees-plan.md,
			# "let it open"). It lies open beside the road now, its flowers where they were.
			# The stream across the fields; the road crosses it (laid later, so a bridge).
			[2, 10, 36, 2, 0, "water"],
			# The road, winding north.
			[20, 16, 2, 14, 0, "path"],
			[14, 14, 8, 2, 0, "path"],
			[14, 4, 2, 12, 0, "path"],
			[14, 4, 6, 2, 0, "path"],
			[18, 0, 2, 6, 0, "path"],
			# The plateau in the east: stairs on its west side, a ledge all round, an archer.
			[27, 14, 10, 8, 1, "ground"],
			[26, 17, 1, 2, 1, "stairs"],
			[29, 19, 1, 1, 1, "rock"],
			# A fenced farm plot with a gate.
			[4, 18, 9, 1, 0, "fence"],
			[4, 25, 9, 1, 0, "fence"],
			[4, 18, 1, 8, 0, "fence"],
			[12, 18, 1, 8, 0, "fence"],
			[8, 18, 1, 1, 0, "ground"],
			# Rocks about the fields (their trees were taken away, 2026-12-06).
			[8, 13, 1, 1, 0, "rock"],
			[32, 25, 1, 1, 0, "rock"],
			# H12: hay by the farm, logs, a standing stone by the stream, a stump below the plateau.
			[13, 19, 1, 2, 0, "hay"],
			[3, 26, 1, 1, 0, "logs"],
			[24, 9, 1, 1, 0, "standing_stone"],
			[30, 23, 1, 1, 0, "stump"],
			# N5: two lamp posts of the old road. The valley's lamps are dead out here (LampRules):
			# the area shows them dark and gives them no light.
			[19, 23, 1, 1, 0, "lamp"],
			[13, 8, 1, 1, 0, "lamp"],
			# The Old Quarry (2026-11-17): an outcrop of rock on the east edge (it stood in the tree
			# line until the vibrant plan's V2), with the mine's mouth cut through it.
			[38, 5, 2, 3, 0, "quarry_rock"],
			[38, 6, 2, 1, 0, "mine_mouth"],
		],
		"spawns": [
			# Wood (2026-11-17): four fallen branches and two old stumps, off the road. They are back
			# each morning.
			[23, 15, 1, 1, "branch"],
			[36, 3, 1, 1, "branch"],
			[14, 25, 1, 1, "branch"],
			[17, 7, 1, 1, "branch"],
			[3, 17, 1, 1, "stump"],
			[31, 24, 1, 1, "stump"],
			# Tall grass round the plateau's far corner hides a heart piece.
			[35, 21, 1, 1, "grass"],
			[36, 20, 1, 1, "grass"],
			[3, 13, 2, 1, "grass"],
			[10, 9, 1, 1, "grass"],
			[22, 24, 1, 1, "grass"],
			[8, 21, 1, 1, "butterfly"],
			[30, 7, 1, 1, "butterfly"],
		],
		"decor": [
			[5, 19, 7, 6, "crops"],
			[6, 10, 1, 1, "lily"],
			[25, 11, 1, 1, "lily"],
			[33, 10, 1, 1, "lily"],
			[3, 3, 1, 1, "flowers_red"],
			[7, 3, 1, 1, "flowers_yellow"],
			[3, 6, 2, 1, "flowers_blue"],
			[6, 6, 2, 1, "flowers_red"],
			[37, 5, 1, 1, "rubble"],
			[36, 7, 1, 1, "rubble"],
			[34, 6, 4, 1, "rails"],
		],
		"scatter": {"seed": 13, "kinds": [["tuft", 8], ["flowers_red", 1], ["flowers_yellow", 2], ["flowers_blue", 1], ["pebbles", 1]]},
		# N6, the zone (docs/progress/N6-plan.md): a sketch that lays no tile ("legend" is empty).
		# "#" is a cell of the zone, where the ground can be dug; "w" dead scrub, "b" thorn and "r"
		# rubble stand on zone cells and are cleared for good; "t" is old timber, outside the zone,
		# back after its days. "." is kept clear: roads and their verges, the ways in, everything
		# that stands and the cells round it, and the ways between them (tests/world/zones_test.gd
		# holds that the zone, walled up, cuts off nothing).
		"legend": {},
		"marks": {"w": "weeds", "b": "bush", "r": "rock", "t": "timber"},
		"zone": "#wbr",
		"sketch": [
			"........................................",
			".###.####...####......####...#####b.....",
			".###.#r##.t.####......##w#...######.....",
			".###...##...#........#####...######.....",
			".###...#####r........#####...######.....",
			".###...######........########w#####.....",
			".#######w##..........###...######b......",
			".w#########........#####...###..........",
			".########..........####.................",
			"........................................",
			"........................................",
			"........................................",
			"................................t.......",
			"...........##...........................",
			"...........##...........................",
			"...........##...........................",
			"...........##...........................",
			"........................................",
			"........................................",
			"........................................",
			"........................................",
			".##............#w.......................",
			".##...........###.......................",
			".##...........###...................###.",
			".##.............##..................###.",
			".#..............#r..................###.",
			".#......................#######.........",
			".#...#####r###..........###w###b###.t...",
			".#############..........###########.....",
			"........................................",
		],
	},
	"old_wood": {
		"scene": "res://world/areas/old_wood/old_wood.tscn",
		"size": Vector2i(40, 30),
		"blocks": [
			# The wood's trees were all taken away at the user's word (2026-12-06,
			# docs/progress/no-trees-plan.md): open ground before the keep, the road still winding
			# down it from the gate to the fields, past where the clearings were.
			# The keep's stone front along the top, its gate in the middle.
			[10, 0, 20, 4, 0, "stone"],
			[18, 3, 2, 1, 0, "stairway"],
			# Rocks on the forecourt before the keep.
			[14, 6, 1, 1, 0, "rock"],
			[26, 7, 1, 1, 0, "rock"],
			# Corner towers standing out from the keep's front.
			[10, 0, 3, 5, 0, "stone"],
			[27, 0, 3, 5, 0, "stone"],
			# The road, winding south from the gate to the fields.
			[18, 4, 2, 10, 0, "path"],
			[10, 12, 10, 2, 0, "path"],
			[10, 14, 2, 10, 0, "path"],
			[10, 22, 10, 2, 0, "path"],
			[18, 24, 2, 6, 0, "path"],
			# The old shrine east of the forecourt (the second secret): stone walls round a
			# heart piece, one stretch cracked (its door is in the scene).
			[30, 10, 8, 7, 0, "stone"],
			[31, 11, 6, 5, 0, "ground"],
			[30, 13, 1, 1, 0, "ground"],
			# H12: logs and stumps where the clearings were, a standing stone by the shrine.
			[3, 15, 1, 1, 0, "logs"],
			[8, 20, 1, 1, 0, "stump"],
			[22, 24, 1, 1, 0, "stump"],
			[30, 24, 1, 1, 0, "logs"],
			[26, 11, 1, 1, 0, "standing_stone"],
			# N5: two dead lamp posts on the road to the keep (LampRules).
			[17, 9, 1, 1, 0, "lamp"],
			[12, 18, 1, 1, 0, "lamp"],
		],
		"spawns": [
			# Wood (2026-11-17): three fallen branches and an old stump on the forecourt.
			[22, 7, 1, 1, "branch"],
			[15, 7, 1, 1, "branch"],
			[26, 9, 1, 1, "branch"],
			[30, 5, 1, 1, "stump"],
			[4, 16, 1, 1, "firefly"],
			[7, 19, 1, 1, "firefly"],
			[23, 21, 1, 1, "firefly"],
			[28, 20, 1, 1, "firefly"],
			[12, 8, 1, 1, "firefly"],
			[21, 19, 2, 1, "grass"],
			[9, 15, 1, 1, "grass"],
			[16, 4, 1, 1, "pot"],
			[21, 4, 1, 1, "pot"],
		],
		"decor": [
			[32, 11, 1, 1, "flowers_blue"],
			[35, 11, 1, 1, "flowers_red"],
			[32, 15, 1, 1, "flowers_yellow"],
			[35, 15, 1, 1, "flowers_blue"],
		],
		"scatter": {"seed": 17, "kinds": [["tuft", 10], ["mushroom", 4], ["pebbles", 2], ["flowers_blue", 1]]},
		# N6, the zone (docs/progress/N6-plan.md): a sketch that lays no tile ("legend" is empty).
		# "#" is a cell of the zone, where the ground can be dug; "w" dead scrub, "b" thorn and "r"
		# rubble stand on zone cells and are cleared for good; "t" is old timber, outside the zone,
		# back after its days. "." is kept clear: roads and their verges, the ways in, everything
		# that stands and the cells round it, and the ways between them (tests/world/zones_test.gd
		# holds that the zone, walled up, cuts off nothing).
		"legend": {},
		"marks": {"w": "weeds", "b": "bush", "r": "rock", "t": "timber"},
		"zone": "#wbr",
		"sketch": [
			"........................................",
			".w###.###......................########.",
			".####.###......................######b#.",
			".##...###......................########.",
			".##.t.###.......................#######.",
			".##...###.......................#w#####.",
			".#########......................##...##.",
			".#########..................######.t.##.",
			".#########..................######...##.",
			".#b##...#######.........................",
			".####...#######.........................",
			".####...................................",
			".########...............................",
			".########............###................",
			".#...###.............###...##...........",
			".#...........##r#############...........",
			".#...........##############r#...........",
			".##...........#######w#######...........",
			".#w............#####....####...##...###.",
			".##............#####....####...##...###.",
			".##............#####......##...##...###.",
			".######...................#######...###.",
			".########.....................#########.",
			".######w#.......................#######.",
			".##b#####.......................#######.",
			".##...##########........#####...#######.",
			".##...##########......###...###########.",
			".##...##########......##r.t.###########.",
			".##...##w#######......###...#######r###.",
			"........................................",
		],
	},
	# Willowmere (2026-11-17, tests/world/willowmere_test.gd): a marsh east of Hearthvale, the
	# size of the North Fields. Water is the base and blocks, and so do the deep reeds; the
	# boardwalks are the paths between four patches of land: the west bank where the walk from
	# Hearthvale comes in, the island with the ruined fisher's hut, an islet to its north
	# (cattails) and one to its south (bog mushrooms), and the east bank (marsh berries). In the
	# north-east one cell of ground east of the pools leads to a nook with a heart piece (two
	# rows of willows hid it until every map tree was taken away, 2026-12-06: the reeds and the
	# water they stood on are back, so the way round is still the only way). Props stand on the
	# marsh's own ground.
	"willowmere": {
		"scene": "res://world/areas/willowmere/willowmere.tscn",
		"size": Vector2i(40, 30),
		"base": "water",
		"prop_ground": "marsh_solid",
		"blocks": [
			# Reed beds, laid first: land and boards go over them and leave a ring of reeds.
			[15, 2, 11, 5, 0, "reeds"],
			[14, 9, 13, 11, 0, "reeds"],
			[13, 22, 15, 6, 0, "reeds"],
			[29, 7, 9, 15, 0, "reeds"],
			[2, 9, 6, 12, 0, "reeds"],
			[2, 3, 5, 3, 0, "reeds"],
			[8, 23, 4, 3, 0, "reeds"],
			[30, 23, 6, 3, 0, "reeds"],
			# Land: the west bank, the hut's island, the north islet, the south islet, the east bank.
			[2, 10, 5, 10, 0, "marsh"],
			[16, 10, 9, 8, 0, "marsh"],
			[17, 3, 7, 3, 0, "marsh"],
			[15, 23, 11, 4, 0, "marsh"],
			[31, 9, 7, 12, 0, "marsh"],
			# The nook, and the one cell of ground that leads round the pools and reeds to it.
			[31, 2, 7, 3, 0, "marsh"],
			[37, 5, 1, 4, 0, "marsh"],
			# Boardwalks: west bank to the island, island to the east bank, and north and south.
			[7, 14, 9, 2, 0, "boardwalk"],
			[25, 14, 6, 2, 0, "boardwalk"],
			[20, 6, 2, 4, 0, "boardwalk"],
			[20, 18, 2, 5, 0, "boardwalk"],
			# The walk from Hearthvale comes in on a strip of land in the west. (The woods round the
			# edges were taken away at the user's word, the vibrant plan's V2, 2026-11-29: open
			# water lies there now, the marsh's base, so the marsh stays closed by its pools.)
			[0, 14, 2, 2, 0, "marsh"],
			# The ruined fisher's hut, in the island's north-west corner (clear of where the north
			# walk lands): a fallen roof over its front wall.
			[16, 10, 4, 3, 0, "ruin"],
			# Marsh lantern posts where the boards meet land (dark until Henrik's favour).
			[6, 13, 1, 1, 0, "marsh_lantern"],
			[16, 13, 1, 1, 0, "marsh_lantern"],
			[24, 13, 1, 1, 0, "marsh_lantern"],
			[31, 13, 1, 1, 0, "marsh_lantern"],
			[22, 10, 1, 1, 0, "marsh_lantern"],
			[19, 17, 1, 1, 0, "marsh_lantern"],
			# Mossy stones about the land (its lone willows were taken away, 2026-12-06).
			[5, 16, 1, 1, 0, "mossy_rock"],
			[17, 16, 1, 1, 0, "mossy_rock"],
			[35, 17, 1, 1, 0, "mossy_rock"],
			[20, 26, 1, 1, 0, "mossy_rock"],
			[36, 3, 1, 1, 0, "mossy_rock"],
		],
		"spawns": [
			# Fireflies over the land and the water (out from dusk).
			[4, 13, 1, 1, "firefly"],
			[18, 15, 1, 1, "firefly"],
			[23, 12, 1, 1, "firefly"],
			[33, 12, 1, 1, "firefly"],
			[20, 24, 1, 1, "firefly"],
			[34, 4, 1, 1, "firefly"],
			[11, 13, 1, 1, "firefly"],
			[27, 16, 1, 1, "firefly"],
		],
		"decor": [
			# Cattails at the water's edge, lily pads on the open pools.
			[2, 10, 1, 1, "cattail"],
			[6, 19, 1, 1, "cattail"],
			[16, 17, 1, 1, "cattail"],
			[24, 10, 1, 1, "cattail"],
			[31, 20, 1, 1, "cattail"],
			[17, 5, 1, 1, "cattail"],
			[23, 3, 1, 1, "cattail"],
			[15, 26, 1, 1, "cattail"],
			[25, 23, 1, 1, "cattail"],
			[37, 20, 1, 1, "cattail"],
			[10, 7, 1, 1, "lily"],
			[12, 19, 1, 1, "lily"],
			[27, 5, 1, 1, "lily"],
			[9, 22, 1, 1, "lily"],
			[34, 26, 1, 1, "lily"],
			[5, 7, 1, 1, "lily"],
			[28, 18, 1, 1, "lily"],
			# Two holes through the hut's fallen roof.
			[17, 10, 1, 1, "ruin_hole"],
			[19, 11, 1, 1, "ruin_hole"],
		],
		"scatter": {"seed": 23, "kinds": [["moss", 9], ["tuft", 4], ["pebbles", 2], ["mushroom", 1], ["flowers_blue", 1]]},
	},
	# The Homestead (2026-11-17, tests/world/homestead_test.gd): the old farmstead west of
	# Hearthvale, the size of the North Fields, drawn as the plan drew it
	# (docs/progress/homestead-plan.md). The lane from the village comes in through the east
	# woods (">", rows 14 and 15) and runs west as the road ("="), with a path up to the
	# farmhouse's door. The farmhouse (H, its door D) is laid by the blocks below, with the
	# village's own house tiles. "F" is the field's clear corner; the whole field is the
	# FarmPlot node in the scene, (22..33, 17..22). "~" is the pond. (The woods round the edge
	# were taken away at the user's word, the vibrant plan, V2, 2026-11-29, and the old trees
	# left standing on 2026-12-06, docs/progress/no-trees-plan.md: the land runs to the map's
	# edge, and only saplings he plants grow into trees.) The other letters are the land's overgrowth,
	# spawn markers named by "marks": "w" weeds, "b" a bush, "l" a fallen log, "s" an old
	# stump, "o" a rock, "O" a boulder, "@" a great boulder. The quote marks are the meadow's
	# tall grass (phase 3): cut, each leaves a hay and is back the next morning.
	"homestead": {
		"scene": "res://world/areas/homestead/homestead.tscn",
		"size": Vector2i(40, 30),
		"sketch": [
			"........................................",
			"........................................",
			"...........ww...........s...............",
			"....\".\"..\".\".\"..................o.......",
			"...o.\".l\".\".\".b...............o.........",
			"....\"..\".\".\".\"..s.............o...l.w...",
			".................oww.......l............",
			"..............O.w..............ww...w...",
			".....w....w........w......HHHHHH....l...",
			".....O..oOs..........w....HHHHHH...ow...",
			"...s...b....O...O......wsbHHHHHH........",
			"...w............o.b....o..HHDHHH........",
			"..........w...l..o.s........=...........",
			"...O.....w.....w............=...........",
			"...s...O..w.l.......==================>>",
			".................w..==================>>",
			"........................................",
			".......b......o....b..FFFFFFwwwwww......",
			"......................FFFFFFwwwsww......",
			"...ow.......o.O.b.....FFFFFFwbwbww..o...",
			"...b.w....wl....o...s.wowwblowwbww......",
			"....~~~~~~w@.@........wwwwwlwwooww..b...",
			"....~~~~~~.....b...l..wsbwwwwwwwwo......",
			"....~~~~~~..wo..........................",
			"....~~~~~~....s........b................",
			"...s..@.s.w...wo....o..sw.......ow......",
			"........................................",
			"........................................",
			"........................................",
			"........................................",
		],
		"legend": {
			"~": ["water", 0], "=": ["path", 0], ">": ["path", 0],
		},
		"marks": {
			"w": "weeds", "b": "bush", "l": "log", "s": "farm_stump",
			"o": "rock", "O": "boulder", "@": "great_boulder", "\"": "meadow_grass",
		},
		"blocks": [
			# The farmhouse: thatch over a half-timbered upper floor and a ground floor, as the
			# village's cottages are, with its door where theirs is.
			[26, 8, 6, 2, 3, "roof_thatch"],
			[26, 10, 6, 1, 3, "wall_upper"],
			[26, 11, 6, 1, 3, "wall"],
			[28, 11, 1, 1, 0, "door"],
		],
		"decor": [
			# Its chimney (as the cottages': on the roof, with its smoke), flowers gone wild
			# along its front, and lily pads on the pond.
			[30, 8, 1, 1, "chimney"], [30, 7, 1, 1, "smoke"],
			[26, 12, 2, 1, "flowers_yellow"],
			[30, 12, 2, 1, "flowers_red"],
			[5, 22, 1, 1, "lily"],
			[8, 23, 1, 1, "lily"],
			[6, 24, 1, 1, "lily"],
		],
		"scatter": {"seed": 31, "kinds": [["tuft", 12], ["flowers_yellow", 2], ["flowers_red", 1], ["flowers_blue", 1], ["pebbles", 2], ["mushroom", 1]]},
	},
	"south_field": {
		"scene": "res://world/areas/south_field/south_field.tscn",
		"size": Vector2i(40, 28),
		"blocks": [
			# The road down from the village, then east toward the ruin.
			[18, 0, 4, 16, 0, "path"],
			[18, 14, 14, 2, 0, "path"],
			# The plateau: a raised meadow with a ledge all round, stairs on its west side.
			[26, 3, 12, 9, 2, "ground"],
			[25, 6, 1, 2, 1, "stairs"],
			[28, 9, 1, 1, 2, "rock"],
			# The meadow in the west, with a pond.
			[5, 17, 6, 4, 0, "water"],
			[10, 11, 1, 1, 0, "rock"],
			[14, 21, 1, 1, 0, "rock"],
			# The old ruin, open to the south, with a stairway down to the cellar.
			[31, 19, 1, 1, 0, "stairway"],
			[27, 18, 9, 1, 0, "stone"],
			[27, 18, 1, 6, 0, "stone"],
			[35, 18, 1, 6, 0, "stone"],
			# The road comes in from the north. (The woods round the edges were taken away at the
			# user's word: the vibrant plan, V2, 2026-11-29.)
			# H12: logs, a stump and a pair of standing stones.
			[4, 22, 1, 1, 0, "logs"],
			[36, 24, 1, 1, 0, "stump"],
			[16, 8, 1, 1, 0, "standing_stone"],
			[12, 13, 1, 1, 0, "standing_stone"],
			# N5: two dead lamp posts by the road to the ruin (LampRules).
			[22, 10, 1, 1, 0, "lamp"],
			[25, 16, 1, 1, 0, "lamp"],
		],
		"spawns": [
			# Wood (2026-11-17): three fallen branches and two old stumps about the field.
			[24, 10, 1, 1, "branch"],
			[7, 3, 1, 1, "branch"],
			[17, 19, 1, 1, "branch"],
			[3, 21, 1, 1, "stump"],
			[36, 17, 1, 1, "stump"],
			[2, 10, 2, 1, "grass"],
			[3, 14, 1, 1, "grass"],
			[13, 23, 2, 1, "grass"],
			[24, 24, 2, 1, "grass"],
			[28, 22, 1, 1, "pot"],
			[34, 22, 1, 1, "pot"],
			[8, 13, 1, 1, "butterfly"],
			[14, 20, 1, 1, "butterfly"],
		],
		"decor": [
			[6, 18, 1, 1, "lily"],
			[9, 19, 1, 1, "lily"],
		],
		"scatter": {"seed": 11, "kinds": [["tuft", 9], ["flowers_red", 1], ["flowers_yellow", 1], ["flowers_blue", 1], ["mushroom", 1], ["pebbles", 2]]},
		# N6, the zone (docs/progress/N6-plan.md): a sketch that lays no tile ("legend" is empty).
		# "#" is a cell of the zone, where the ground can be dug; "w" dead scrub, "b" thorn and "r"
		# rubble stand on zone cells and are cleared for good; "t" is old timber, outside the zone,
		# back after its days. "." is kept clear: roads and their verges, the ways in, everything
		# that stands and the cells round it, and the ways between them (tests/world/zones_test.gd
		# holds that the zone, walled up, cuts off nothing).
		"legend": {},
		"marks": {"w": "weeds", "b": "bush", "r": "rock", "t": "timber"},
		"zone": "#wbr",
		"sketch": [
			"........................................",
			".###w#######............................",
			".#####...###............................",
			".#####...###.t.##.......................",
			".#####...###...##.......................",
			".##......##w#####.......................",
			".##.......#######.......................",
			".##.......#####.........................",
			".######...#####.........................",
			".....##...#####.........................",
			".....##.....#####.......................",
			".....####......##.......................",
			".######w#......##.......................",
			".r...###.......##................###....",
			".#...######....##................#r#....",
			".#...######....##................###....",
			".###...........##................##.....",
			".###........###########.................",
			".##b........####...####.................",
			".###........b###...w######...........##.",
			".#.................#######...........w#.",
			".#..............###...##w#...........##.",
			".#..............###...####...........##.",
			".#r.............###...........###.....#.",
			".######.........######.......#####....#.",
			".##########.t.###b####.....###...##...#.",
			".##########...########.....#r#.t.######.",
			"........................................",
		],
	},
	# The Ploughlands (the wasteland pivot, N8; docs/progress/N8-plan.md, tests/world/ploughlands_test.gd):
	# one wide map east of the village, where the great ploughing engines stopped. Its road comes in
	# from Hearthvale on the west edge and ends before the Great Plough; tracks leave it for the far
	# steading, the Sump, the Lookout, the breaking yard and the dry tower. Half of it is zone.
	"ploughlands": {
		"scene": "res://world/areas/ploughlands/ploughlands.tscn",
		"size": Vector2i(80, 45),
		"blocks": [
			# The old road, two cells wide: in from the west, south, east along the low ground, north
			# again and east to its end before the Great Plough.
			[0, 21, 30, 2, 0, "path"],
			[28, 21, 2, 8, 0, "path"],
			[28, 27, 26, 2, 0, "path"],
			[52, 21, 2, 8, 0, "path"],
			[52, 21, 10, 2, 0, "path"],
			# Tracks, one cell wide: to the far steading, the Lookout, the Sump, the breaking yard and
			# the dry tower.
			[8, 8, 1, 13, 0, "path"],
			[43, 15, 1, 12, 0, "path"],
			[16, 23, 1, 13, 0, "path"],
			[14, 35, 3, 1, 0, "path"],
			[40, 29, 1, 5, 0, "path"],
			[60, 23, 1, 14, 0, "path"],
			[60, 36, 7, 1, 0, "path"],
			# The Cut, a long ditch in two reaches, and the Sump, a pond.
			[24, 2, 20, 2, 0, "water"],
			[42, 3, 18, 2, 0, "water"],
			[6, 33, 8, 6, 0, "water"],
			[8, 32, 4, 1, 0, "water"],
			[7, 39, 5, 1, 0, "water"],
			# The Lookout: one step up, stairs on its south side.
			[39, 8, 9, 6, 1, "ground"],
			[43, 14, 2, 1, 1, "stairs"],
			# The waystation (roofless stone, open to the south, a stub of an inner wall) and the far
			# steading (two fallen huts and what is left of its fence).
			[14, 13, 9, 1, 0, "stone"],
			[14, 13, 1, 7, 0, "stone"],
			[22, 13, 1, 7, 0, "stone"],
			[18, 14, 1, 2, 0, "stone"],
			[3, 3, 4, 3, 0, "ruin"],
			[10, 2, 4, 3, 0, "ruin"],
			[10, 7, 4, 1, 0, "fence"],
			[14, 5, 1, 3, 0, "fence"],
			[2, 8, 4, 1, 0, "fence"],
			# Dead lamp posts along the road (LampRules: only the village's burn); the Watch Line, five
			# dead watch engines down the east edge, and one on the Lookout; crates, casks and timber.
			[4, 20, 1, 1, 0, "lamp"],
			[12, 20, 1, 1, 0, "lamp"],
			[25, 20, 1, 1, 0, "lamp"],
			[30, 25, 1, 1, 0, "lamp"],
			[38, 26, 1, 1, 0, "lamp"],
			[48, 26, 1, 1, 0, "lamp"],
			[51, 24, 1, 1, 0, "lamp"],
			[58, 20, 1, 1, 0, "lamp"],
			[77, 5, 1, 1, 0, "standing_stone"],
			[77, 14, 1, 1, 0, "standing_stone"],
			[77, 23, 1, 1, 0, "standing_stone"],
			[77, 32, 1, 1, 0, "standing_stone"],
			[77, 41, 1, 1, 0, "standing_stone"],
			[41, 9, 1, 1, 1, "standing_stone"],
			[7, 4, 1, 1, 0, "crate"],
			[14, 4, 1, 1, 0, "keg"],
			[3, 7, 1, 1, 0, "logs"],
			[46, 41, 1, 1, 0, "crate"],
			[34, 34, 1, 1, 0, "keg"],
			[72, 35, 1, 1, 0, "crate"],
			# The ground under the great hulks (HulkArt.FOOTPRINT; the scene's Hulk nodes draw them): the
			# Great Plough, the digging wheel, the great gear, the split boiler, the crane, the water
			# tower, the tank and the boiler by the steading track.
			[63, 21, 8, 2, 0, "solid_ground"],
			[36, 37, 3, 1, 0, "solid_ground"],
			[43, 36, 2, 1, 0, "solid_ground"],
			[41, 40, 2, 1, 0, "solid_ground"],
			[35, 40, 2, 1, 0, "solid_ground"],
			[68, 36, 2, 1, 0, "solid_ground"],
			[71, 38, 2, 1, 0, "solid_ground"],
			[10, 15, 2, 1, 0, "solid_ground"],
		],
		"spawns": [
			# Two cracked pots in the waystation.
			[15, 18, 1, 1, "pot"],
			[21, 18, 1, 1, "pot"],
		],
		"decor": [
			# Holes in the fallen huts' roofs.
			[5, 3, 1, 1, "ruin_hole"],
			[12, 2, 1, 1, "ruin_hole"],
		],
		"scatter": {"seed": 53, "kinds": [["tuft", 5], ["pebbles", 2], ["mushroom", 1]]},
		# The zone, as N6's maps have it: "#" a cell of the zone; "w" dead scrub, "b" thorn and "r"
		# rubble stand on zone cells and are cleared for good; "t" is old timber, outside the zone,
		# back after its days. "." is kept clear: the road, the tracks and their verges, the way in,
		# the yards, the water's banks, the Lookout, everything that stands and the cells round it.
		# The sketch was laid out with a one-off script that checks N6's rules and the promise
		# (the zone walled up cuts off nothing); it is fixed text now, changed by hand like any map.
		"legend": {},
		"marks": {"w": "weeds", "b": "bush", "r": "rock", "t": "timber"},
		"zone": "#wbr",
		"sketch": [
			"................................................................................",
			"................#######..........t...........................####.t.###########.",
			"................#b#####......................................####...###########.",
			"................#######......................................#################w.",
			"................#######........................................########b####....",
			"................#########################......................#############....",
			"................############b############........####b######...#############....",
			"................######################...........##############################.",
			"................######################...........###############r##############.",
			"................#####w################...........############################...",
			"...####....###########################...........############################.t.",
			"...####....###########################...........##########b#################...",
			".t.####....##...........##############...........############################...",
			"...####....#r...........##############...........###########################....",
			".######.................b#############...........###########################....",
			".######.................##################....##############################....",
			".######.................##################...#w################################.",
			".######.................##########r#######...####################r#############.",
			".######.................##################...####...###...###...........r######.",
			"...........................###############...####...###.................#######.",
			"...............................###########...####.......................#######.",
			"...............................###########...#####w.....................#######.",
			"...............................###########...######.....................####....",
			"...............................####r######...#####......................####....",
			"....##########r...###...........##########...#####............##############....",
			"....###########...#######.......#####...##...##........####...######r##########.",
			"....###########...#########............................####....##############w#.",
			"....###########...#########............................#w##....##############...",
			".########b#####...#########............................####....##############...",
			".##############...w########............................####...##########w####...",
			"...############...######b##############........#####w######...###############...",
			".t.####......##...###############w#####....################...##############....",
			"...#b.............#####################....################...######r#######....",
			".####.............###############...###.......#############...##############....",
			".####.............###############..............############...###.........#####.",
			".####.............###############..............############...............#####.",
			".####.............#########r######.............############...............##w...",
			".####............#################.............############...............###.t.",
			".####............#################.............#r################.........###...",
			".##w#..........###################.............##################.........###...",
			".#####.......#####################..............################w.........##....",
			".##########..#####################..............######w##############...####....",
			".##########...###############...#############...######...###################....",
			".##########.t.####r######w###.t.##w#######w##...######.t.###########w#######....",
			"................................................................................",
		],
	},
	# The Old Quarry's entrance hall: the way out, the lift, the first ladder down, two rocks to try a pickaxe on.
	"quarry": {
		"scene": "res://world/areas/quarry/quarry.tscn",
		"size": Vector2i(15, 9),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"###############",
			"#.....T...T...#",
			"#..=======L...#",
			">.............#",
			"#.............#",
			"#.............#",
			"#....o...o..v.#",
			"#..T.........##",
			"###############",
		],
		"blocks": [
			[0, 3, 1, 1, 0, "mine_mouth"],
		],
	},
	# Floor 1, The Cut.
	"quarry_1": {
		"scene": "res://world/areas/quarry_1/quarry_1.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#......o.<...o....##",
			"#......o...........#",
			"#..oo........##..o.#",
			"#..o....s....##..o.#",
			"#...........oo.....#",
			"#.o......o.......s.#",
			"#.oo.....o....o....#",
			"#..................#",
			"##................##",
			"####################",
		],
		"blocks": [
			[9, 0, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 2, The Galleries.
	"quarry_2": {
		"scene": "res://world/areas/quarry_2/quarry_2.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#......<.###...o...#",
			"#.....o..o....s..o.#",
			"#.oo.....###.......#",
			"#.o...s..###..oo...#",
			"#........###..o....#",
			"#....o...###.....o.#",
			"#...oo...###.......#",
			"#.s...........o....#",
			"#........###..o....#",
			"####################",
		],
		"blocks": [
			[7, 0, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 3, The Old Face.
	"quarry_3": {
		"scene": "res://world/areas/quarry_3/quarry_3.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#......o<.o...s....#",
			"#.............o....#",
			"#...###########.oo.#",
			"#.o.###########....#",
			"#ooo###########..s.#",
			"#...###########o...#",
			"#.o.###########o...#",
			"#......s...o.......#",
			"#...o......o....s.o#",
			"####################",
		],
		"blocks": [
			[8, 0, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 4, The Coal Seam.
	"quarry_4": {
		"scene": "res://world/areas/quarry_4/quarry_4.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#....oo.<....##....#",
			"#....oo......##..b.#",
			"#.....oo...........#",
			"#......oo..........#",
			"#..b....oo.....o...#",
			"#........oo........#",
			"#.........oo....##.#",
			"#..........o....##.#",
			"#.......b..........#",
			"####################",
		],
		"blocks": [
			[8, 0, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 5, The Crossing.
	"quarry_5": {
		"scene": "res://world/areas/quarry_5/quarry_5.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#######....o.#######",
			"#######.b.o..#######",
			"#######.o....#######",
			"#<...o...oo....o..g#",
			"#....o...oo....o...#",
			"#........o.........#",
			"#######o.....#######",
			"#######...b..#######",
			"#######.oo.o.#######",
			"####################",
		],
		"blocks": [
			[1, 3, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 6, The Ledges.
	"quarry_6": {
		"scene": "res://world/areas/quarry_6/quarry_6.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#^^^^^G^^^####^^G^^#",
			"#^^^^^^^^^####^^^^^#",
			"##--S-----####--S--#",
			"#<....o........o...#",
			"#..oo......b.......#",
			"#..o....oo.....oo..#",
			"#.......o......o...#",
			"#.o...........b....#",
			"#.oo....o..o.......#",
			"####################",
		],
		"blocks": [
			[1, 3, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 7, The Dark Drift.
	"quarry_7": {
		"scene": "res://world/areas/quarry_7/quarry_7.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#.....o.<..#########",
			"#..........#########",
			"#######.o..#########",
			"#######....o...oo..#",
			"#######..w....o....#",
			"#######o...#####.o.#",
			"#..o.......#####...#",
			"#.o..o.....#####.w.#",
			"#.o........#####o.o#",
			"####################",
		],
		"blocks": [
			[8, 0, 1, 1, 0, "ladder_up"],
		],
	},
	# Floor 8, The Flooded Gallery.
	"quarry_8": {
		"scene": "res://world/areas/quarry_8/quarry_8.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#....~~~~~.<..o...##",
			"#....~~~~~..o......#",
			"#..o...........~~~.#",
			"#..o..w..~~~...~~~o#",
			"#.o......~~~..o~~~.#",
			"#~~~..o..~~~.......#",
			"#~~~..o.......w..o.#",
			"#~~~.....o.....o...#",
			"##......oo...~~~.w.#",
			"####################",
		],
		"blocks": [
			[11, 0, 1, 1, 0, "ladder_up"],
		],
		"decor": [
			[13, 0, 1, 1, "crystal_vein"],
			[16, 0, 1, 1, "crystal_vein"],
		],
	},
	# Floor 9, The Heart of the Quarry.
	"quarry_9": {
		"scene": "res://world/areas/quarry_9/quarry_9.tscn",
		"size": Vector2i(20, 11),
		"base": "cave_wall",
		"prop_ground": "cave_solid",
		"sketch": [
			"####################",
			"#......<.o....#..H.#",
			"#.............#....#",
			"#...oo........#ooo##",
			"#...o.....w........#",
			"#.........##....o..#",
			"#.w.......##....oo.#",
			"#......o...........#",
			"#..o...o....w...o..#",
			"#..oo......o....w..#",
			"####################",
		],
		"blocks": [
			[7, 0, 1, 1, 0, "ladder_up"],
		],
		"decor": [
			[4, 0, 1, 1, "crystal_vein"],
			[12, 0, 1, 1, "crystal_vein"],
			[17, 0, 1, 1, "crystal_vein"],
		],
	},
	# Floor 10, The Ember Hollow (the lava cavern plan, step 1, 2026-12-01): basalt round two
	# pools of lava and a lake of it in the north-east, with cooled crust beside them. Lava is
	# solid, as water is. "#" the basalt wall (its face where floor lies south of it), "." the
	# basalt floor, "," crust, "~" lava, "o" a rock of the mine on the floor (the day's roll
	# says which hold ore), "<" the floor below the ladder up. The ladder, the monsters and the
	# way in are the scene's own nodes. (The plan's rock at (2, 2) is at (2, 3): the HUD's corner
	# covers the cells above row 3 of a dungeon's screen, and nothing he must see lies under it.)
	"quarry_10": {
		"scene": "res://world/areas/quarry_10/quarry_10.tscn",
		"size": Vector2i(20, 11),
		"base": "basalt_wall",
		"wall": "basalt_wall",
		"face": "basalt_wall_face",
		"prop_ground": "basalt_solid",
		"sketch": [
			"####################",
			"#.....o.<.....#~~~~#",
			"#............,,~~~~#",
			"#.o~~~~..o....,,~~o#",
			"#.~~~~~~,....o..,..#",
			"#.~~~~~~,,.......o.#",
			"#..~~~~..,..~~~~...#",
			"#o..,,......~~~~~..#",
			"#.o.....o...~~~~,o.#",
			"#~~..o....,,,..o..##",
			"####################",
		],
		"legend": {
			".": ["basalt_floor", 0], "<": ["basalt_floor", 0], "o": ["basalt_floor", 0],
			",": ["crust", 0], "~": ["lava", 0],
		},
		"marks": {"o": "rock"},
		"blocks": [
			[8, 0, 1, 1, 0, "ladder_up_basalt"],
		],
		"decor": [
			[3, 0, 1, 1, "ember_seam"],
			[11, 0, 1, 1, "ember_seam"],
			[4, 1, 1, 1, "ash"],
			[11, 3, 1, 1, "ash"],
			[5, 8, 1, 1, "ash"],
			[13, 9, 1, 1, "ash"],
			[17, 6, 1, 1, "ash"],
		],
	},
}


func _initialize() -> void:
	var names: PackedStringArray = OS.get_cmdline_user_args()
	if names.is_empty():
		names = PackedStringArray(MAPS.keys())
	for map_name: String in names:
		if not MAPS.has(map_name):
			push_error("tools/greybox: no area '%s'. Areas: %s" % [map_name, ", ".join(MAPS.keys())])
			quit(1)
			return
		if _bake(MAPS[map_name]) != OK:
			quit(1)
			return
	quit(0)


func _bake(map: Dictionary) -> Error:
	var path: String = map["scene"]
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("tools/greybox: cannot load %s" % path)
		return ERR_CANT_OPEN
	# Edit state MAIN (as the editor opens scenes) keeps instanced children (Player, HUD) as
	# clean instances; without it pack() pins every inherited property.
	var root: Node = packed.instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var layer: TileMapLayer = root.get_node("Height")
	var size: Vector2i = map["size"]
	var base: Vector2i = GreyboxTiles.coords(str(map.get("base", "ground")), 0)
	var props: Dictionary = {}
	layer.clear()
	for y: int in size.y:
		for x: int in size.x:
			layer.set_cell(Vector2i(x, y), GreyboxTiles.SOURCE_ID, base)
	var blocks: Array = _sketch_blocks(map) + (map.get("blocks", []) as Array)
	for block: Array in blocks:
		var kind: String = block[5]
		if not GreyboxTiles.is_known_kind(kind):
			push_error("tools/greybox: unknown tile kind '%s' in %s" % [kind, block])
			root.free()
			return ERR_INVALID_DATA
		for y: int in range(block[1], block[1] + block[3]):
			for x: int in range(block[0], block[0] + block[2]):
				var cell: Vector2i = Vector2i(x, y)
				props.erase(cell)
				if GreyboxTiles.PROP_BLOCKS.has(kind):
					layer.set_cell(cell, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(str(map.get("prop_ground", "solid_ground")), block[4]))
					props[cell] = _prop(kind, x - int(block[0]), y - int(block[1]))
					continue
				var detail: String = _detail(kind, x - int(block[0]), y - int(block[1]), block[2], block[3])
				layer.set_cell(cell, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(detail, block[4]))
	_cave_faces(layer, size, str(map.get("wall", GreyboxTiles.CAVE_WALL)), str(map.get("face", GreyboxTiles.CAVE_WALL_FACE)))
	var decor_error: Error = _decorate(root, layer, map, props)
	if decor_error == OK:
		decor_error = _spawns(root, map)
	if decor_error != OK:
		root.free()
		return decor_error
	if map.has("zone"):
		root.set(&"zone_rows", _zone_rows(map))
	var out: PackedScene = PackedScene.new()
	var error: Error = out.pack(root)
	if error == OK:
		error = ResourceSaver.save(out, path)
	root.free()
	print("tools/greybox: baked %d blocks into %s (%s)" % [blocks.size(), path, error_string(error)])
	return error


## What a sketch's characters lay on the Height layer: [kind, height]. Anything else is floor.
const SKETCH_KINDS: Dictionary = {"~": ["water", 0], "^": ["ledge", 1], "G": ["ledge", 1], "S": ["stairs", 1], "T": ["timber", 0]}
const SKETCH_BASE: String = "#"
const SKETCH_FLOOR: String = "cave_floor"
const SKETCH_ROCK: String = "o"
const SKETCH_RAILS: String = "="


## The blocks a map's "sketch" stands for, a cell each: nothing where the base shows. A map
## with a "legend" of its own lays only what the legend names; without one, the Old Quarry's
## characters are read.
func _sketch_blocks(map: Dictionary) -> Array:
	var out: Array = []
	var rows: Array = map.get("sketch", [])
	var legend: Dictionary = map.get("legend", {})
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			if map.has("legend"):
				if legend.has(row[x]):
					var named: Array = legend[row[x]]
					out.append([x, y, 1, 1, named[1], named[0]])
				continue
			if row[x] == SKETCH_BASE:
				continue
			var laid: Array = SKETCH_KINDS.get(row[x], [SKETCH_FLOOR, 0])
			out.append([x, y, 1, 1, laid[1], laid[0]])
	return out


## The rows a map's "zone" stands for (N6): a row of text for each row of its sketch, Zone.IN
## for each character its "zone" names and Zone.OUT for any other (Zone.from_rows reads them).
func _zone_rows(map: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var zone: String = str(map.get("zone", ""))
	for row: String in (map.get("sketch", []) as Array):
		var line: String = ""
		for x: int in row.length():
			line += Zone.IN if zone.contains(row[x]) else Zone.OUT
		out.append(line)
	return out


## The cells of a map's "sketch" that hold `mark`, as blocks of `kind` for the Spawns or the
## Decor layer.
func _sketch_marks(map: Dictionary, mark: String, kind: String) -> Array:
	var out: Array = []
	var rows: Array = map.get("sketch", [])
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			if row[x] == mark:
				out.append([x, y, 1, 1, kind])
	return out


## The spawn markers a map's sketch stands for: what its "marks" name (character -> marker
## kind), or, for a sketch with no legend of its own, a rock of the quarry at every "o".
func _sketch_spawns(map: Dictionary) -> Array:
	if not map.has("legend"):
		return _sketch_marks(map, SKETCH_ROCK, GreyboxTiles.ROCK_MARKER)
	var out: Array = []
	var marks: Dictionary = map.get("marks", {})
	for mark: String in marks:
		out.append_array(_sketch_marks(map, mark, str(marks[mark])))
	return out


## A cave wall with anything but wall to its south shows its face. A map may name its own
## "wall" and "face" kinds (the Ember Hollow's basalt); else the quarry's.
func _cave_faces(layer: TileMapLayer, size: Vector2i, wall_kind: String = GreyboxTiles.CAVE_WALL, face_kind: String = GreyboxTiles.CAVE_WALL_FACE) -> void:
	var wall: Vector2i = GreyboxTiles.coords(wall_kind)
	var face: Vector2i = GreyboxTiles.coords(face_kind)
	for y: int in size.y - 1:
		for x: int in size.x:
			var cell: Vector2i = Vector2i(x, y)
			var south: Vector2i = layer.get_cell_atlas_coords(cell + Vector2i.DOWN)
			if layer.get_cell_atlas_coords(cell) == wall and south != wall and south != face:
				layer.set_cell(cell, GreyboxTiles.SOURCE_ID, face)


## The prop for cell (dx, dy) of a prop block: the tree, rock, fence, crate and so on, a well
## quarter (2x2), or a part of the market stall (3x2: awning above, counter below).
func _prop(kind: String, dx: int, dy: int) -> String:
	if kind == "well":
		return "well_%s%s" % ["n" if dy % 2 == 0 else "s", "w" if dx % 2 == 0 else "e"]
	if kind == "stall":
		return "stall_%s%s" % ["n" if dy % 2 == 0 else "s", ["w", "", "e"][dx % 3]]
	return GreyboxTiles.PROP_BLOCKS[kind]


## The tile for cell (dx, dy) of a block of `kind`, `width` x `height`:
## - a roof ("roof", "roof_blue", "roof_thatch"): its top row gets the ridge, its bottom row the
##   eaves, and its first and last columns a gable's barge board
## - walls get a window every third cell; an upper floor's other cells alternate their braces
## - "chapel_window" alternates stone and lancet windows; "chapel_door_l" is a pair of leaves
## - a "pit" shows its far wall along its top row
## - a "boardwalk" lays its planks across the way it runs; "reeds" mix their two pictures; a
##   "ruin" is fallen roof with the front wall along its bottom row (Willowmere)
func _detail(kind: String, dx: int, dy: int, width: int, height: int) -> String:
	match kind:
		"roof", "roof_blue", "roof_thatch":
			var part: String = ""
			if height >= 2 and dy == 0:
				part = "_top"
			elif height >= 2 and dy == height - 1:
				part = "_eave"
			var edge: String = ""
			if width >= 2 and dx == 0:
				edge = "_l"
			elif width >= 2 and dx == width - 1:
				edge = "_r"
			return kind + part + edge
		"wall":
			if width >= 4 and dx % 3 == 1 and dx < width - 1:
				return "wall_window"
		"wall_upper":
			if width >= 4 and dx % 3 == 1 and dx < width - 1:
				return "wall_upper_window"
			return "wall_upper" if dx % 2 == 0 else "wall_upper_b"
		"chapel_window":
			return "chapel_window" if dx % 2 == 1 else "chapel_wall"
		"chapel_door_l":
			return "chapel_door_l" if dx % 2 == 0 else "chapel_door_r"
		"pit":
			return "pit_top" if dy == 0 else "pit"
		"boardwalk":
			# Planks lie across the way it runs.
			return "boardwalk" if width >= height else "boardwalk_ns"
		"reeds":
			return "reeds" if _cell_hash(Vector2i(dx, dy), 31) % 3 != 0 else "reeds_b"
		"ruin":
			return "ruin_wall" if dy == height - 1 else "ruin_top"
	return kind


## Fills the Decor layer (adding it after Height if the scene has none): the map's decor
## blocks, then its scatter over open ground away from anything the hero uses or arrives at.
func _decorate(root: Node, height_layer: TileMapLayer, map: Dictionary, props: Dictionary) -> Error:
	var decor: TileMapLayer = root.get_node_or_null(^"Decor")
	if decor == null:
		decor = TileMapLayer.new()
		decor.name = "Decor"
		root.add_child(decor)
		root.move_child(decor, height_layer.get_index() + 1)
		decor.owner = root
	decor.tile_set = height_layer.tile_set
	decor.clear()
	for cell: Vector2i in props:
		var prop: String = str(props[cell])
		if prop == "prop_tree":
			prop = _tree_kind(cell, props, map["size"])
		elif prop == "prop_fence":
			prop = _fence_kind(cell, props)
		decor.set_cell(cell, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(prop))
	# The Old Quarry's sketches draw their rails; a sketch with a legend of its own has none.
	var rails: Array = [] if map.has("legend") else _sketch_marks(map, SKETCH_RAILS, "rails")
	for block: Array in rails + (map.get("decor", []) as Array):
		var kind: String = block[4]
		if not GreyboxTiles.is_decor(kind):
			push_error("tools/greybox: '%s' is not a decoration (%s)" % [kind, block])
			return ERR_INVALID_DATA
		for y: int in range(block[1], block[1] + block[3]):
			for x: int in range(block[0], block[0] + block[2]):
				var laid: String = _chimney_kind(Vector2i(x, y), map) if kind == "chimney" else kind
				decor.set_cell(Vector2i(x, y), GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(laid))
	var scatter: Dictionary = map.get("scatter", {})
	if scatter.is_empty():
		return OK
	var avoid: Dictionary = _busy_cells(root)
	# Nothing is scattered where a sketch's mark will stand (N6: scrub, thorn, rubble, timber).
	for block: Array in _sketch_spawns(map):
		avoid[Vector2i(block[0], block[1])] = true
	var seed_value: int = int(scatter.get("seed", 1))
	for cell: Vector2i in height_layer.get_used_cells():
		var under: Vector2i = height_layer.get_cell_atlas_coords(cell)
		if (under.y != GreyboxTiles.ROW_GROUND and under != GreyboxTiles.coords("marsh")) or avoid.has(cell):
			continue
		if decor.get_cell_source_id(cell) != -1:
			continue
		var roll: int = _cell_hash(cell, seed_value) % 100
		for entry: Array in scatter["kinds"]:
			if roll < int(entry[1]):
				decor.set_cell(cell, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(str(entry[0])))
				break
			roll -= int(entry[1])
	return OK


## Paints the hidden Spawns layer (adding it after Decor if the scene has none): grass, pots and
## critters, from the map's "spawns" blocks [x, y, width, height, kind]. The area turns each
## marker into its node on load.
func _spawns(root: Node, map: Dictionary) -> Error:
	var layer: TileMapLayer = root.get_node_or_null(^"Spawns")
	var blocks: Array = _sketch_spawns(map) + (map.get("spawns", []) as Array)
	if layer == null and blocks.is_empty():
		return OK
	if layer == null:
		layer = TileMapLayer.new()
		layer.name = "Spawns"
		root.add_child(layer)
		root.move_child(layer, root.get_node(^"Decor").get_index() + 1)
		layer.owner = root
	layer.tile_set = (root.get_node(^"Height") as TileMapLayer).tile_set
	layer.clear()
	for block: Array in blocks:
		var kind: String = block[4]
		if not GreyboxTiles.is_marker(kind):
			push_error("tools/greybox: '%s' is not a spawn marker (%s)" % [kind, block])
			return ERR_INVALID_DATA
		for y: int in range(block[1], block[1] + block[3]):
			for x: int in range(block[0], block[0] + block[2]):
				layer.set_cell(Vector2i(x, y), GreyboxTiles.SOURCE_ID, GreyboxTiles.marker_coords(kind))
	return OK


## How many cells across a grove is: the trees of a wood's edge come in stretches of one kind
## this long (the user found one kind to a cell too random, 2026-11-20).
const GROVE: int = 6


## Which tree stands at `cell`: a closed canopy where trees (or the map's edge) stand on all
## four sides of it, else one of three kinds, picked by the grove the cell is in, so a wood's
## edge runs in stretches of broadleaf, pine or oak and never in a grid of one tree.
func _tree_kind(cell: Vector2i, props: Dictionary, size: Vector2i) -> String:
	var hemmed_in: bool = true
	for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var neighbour: Vector2i = cell + side
		if Rect2i(Vector2i.ZERO, size).has_point(neighbour) and str(props.get(neighbour, "")) != "prop_tree":
			hemmed_in = false
	if hemmed_in:
		return GreyboxTiles.canopy_kind(cell)
	var grove: Vector2i = Vector2i(floori(float(cell.x) / GROVE), floori(float(cell.y) / GROVE))
	var roll: int = _cell_hash(grove, 29) % 6
	return "prop_tree" if roll < 3 else ("prop_tree_b" if roll < 5 else "prop_tree_c")


## The fence at `cell`, joined to the fences beside it (polish step E): the tile for its bits,
## north 1, east 2, south 4, west 8, as the placed fence is put together.
func _fence_kind(cell: Vector2i, props: Dictionary) -> String:
	var bits: int = 0
	for way: Array in [[Vector2i.UP, 1], [Vector2i.RIGHT, 2], [Vector2i.DOWN, 4], [Vector2i.LEFT, 8]]:
		if str(props.get(cell + (way[0] as Vector2i), "")) == "prop_fence":
			bits |= int(way[1])
	return GreyboxTiles.fence_kind(bits)


## The chimney at `cell` (polish step E): stone or brick by the roof block it stands on.
func _chimney_kind(cell: Vector2i, map: Dictionary) -> String:
	var roof: String = ""
	for block: Array in map.get("blocks", []):
		var kind: String = str(block[5])
		if kind.begins_with("roof") and Rect2i(block[0], block[1], block[2], block[3]).has_point(cell):
			roof = kind
	return GreyboxTiles.chimney_on(roof) if roof != "" else "chimney"


## Cells the hero uses or arrives at: every Interactables child (with its size, if it has
## one), every entry point and the spawn. Scatter keeps off them.
func _busy_cells(root: Node) -> Dictionary:
	var cells: Dictionary = {}
	var interactables: Node = root.get_node_or_null(^"Interactables")
	if interactables != null:
		for child: Node in interactables.get_children():
			var at: Vector2i = _cell_at((child as Node2D).position)
			var size: Variant = child.get(&"size")
			var span: Vector2i = size if typeof(size) == TYPE_VECTOR2I else Vector2i.ONE
			for y: int in span.y:
				for x: int in span.x:
					cells[at + Vector2i(x, y)] = true
	var entries: Node = root.get_node_or_null(^"Entries")
	if entries != null:
		for marker: Node in entries.get_children():
			cells[_cell_at((marker as Node2D).position)] = true
	var spawn: Node2D = root.get_node_or_null(^"PlayerSpawn")
	if spawn != null:
		cells[_cell_at(spawn.position)] = true
	return cells


func _cell_at(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / GreyboxTiles.TILE_SIZE), floori(point.y / GreyboxTiles.TILE_SIZE))


## The same number for the same cell and seed, every bake.
func _cell_hash(cell: Vector2i, seed_value: int) -> int:
	var h: int = (cell.x * 73856093) ^ (cell.y * 19349663) ^ (seed_value * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))
