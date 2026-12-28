class_name GreyboxTiles
extends RefCounted
## Layout of the greybox tile atlas (world/tiles/greybox_tiles.png, the source since 2026-11-19). Shared by the build
## tools and the area scripts so atlas coordinates live in one place.
##
## Atlas rows (16 px tiles, 8 columns):
##   0 ground by height 0-7: dry earth that turns to rock as it rises (it was grass until the
##     wasteland pivot's N2, 2026-12-16; the code and the data still call this ground "grass")
##   1 stairs by height 0-7: stone steps (a ramp: walk up or down one level)
##   2 the old road by height 0-7 (a dirt path until N2): packed grey-brown earth and flat stones
##   3 solid things outdoors: tree, rock, wall, red roof, blue roof, water, fence, stone
##   4 walkable floors at height 0: door (in a house wall), wooden floor, rug, doormat, dungeon
##     floor, stairway (down into a dungeon, or up out of it), and a pit (plain, and with the
##     far wall showing along its top edge); the area makes pits something to fall into
##   5 solid things indoors: inner wall, table, bed, shelf, barrel, hearth, dungeon wall, pillar
##   6 decorations (the Decor layer only, see-through, no effect on movement): flowers (red,
##     yellow, blue), a grass tuft, pebbles, mushrooms, a vegetable patch, lily pads
##   7 details of solid things, chosen by build_maps.gd: roof ridge and eaves (red and blue),
##     a wall with a window
##   8 solid ground by height 0-7: looks like row 0, can't be entered; trees, rocks, fences and
##     the well stand on it
##   9 props for the Decor layer (see-through): tree, rock, fence, and the well's four quarters
##  10 raised dungeon floor ("ledge") by height 0-7: flagstones for platforms and walkways
##  11 water, animated: WATER_FRAMES frames side by side, the first being the tile maps use
##  12 spawn markers for the hidden Spawns layer: grass, pot, chicken, butterfly, firefly, and
##     since 2026-11-17 a rock of the quarry, a fallen branch and an old stump (the area turns
##     each into its node on load; never seen in the game)
##  13 more props for the Decor layer: crate, keg, hay, logs, stump, lamp post, standing stone,
##     and a well bucket (decoration, walkable)
##  14 the market stall's six quarters, a washing line (decoration) and its post
##  15 more furniture, on a wooden floor: chair, cupboard, loom, plant, candle stand, shop counter,
##     stool, bookcase
##  16-19 house fronts (HOUSE_KINDS): roofs with a gable's barge board on their left or right edge,
##     thatch, the half-timbered upper floor, and the stone chapel
##  20 overlays for the Decor layer on houses: chimney, the chapel's cross (two halves), shop sign
##  21 chimney smoke: SMOKE_FRAMES frames side by side, of which the game shows the first (it
##     stands still since 2026-11-13)
##  22 more trees for the Decor layer: a pine, a broad oak, a closed canopy for thick woods, and
##     a cherry in blossom. Scenery stands every tree but the canopy up as a tall picture (P1c),
##     so these tiles only mark where they grow; and a weeping willow (Willowmere)
##  23 the marsh (Willowmere, 2026-11-17), all on the Height layer: mossy ground to walk on, the
##     same ground solid (the marsh's trees, stones and lanterns stand on it), a boardwalk whose
##     planks lie north to south (for a walk running east to west) and one whose planks lie east
##     to west, deep reeds (two pictures, solid), and the ruined hut's front wall and fallen roof
##  24 the marsh's decorations and props, for the Decor layer: cattails and a patch of moss
##     (walkable looks), planks laid on the ground (the way to the marsh across Hearthvale's
##     east meadow, at any height), a mossy stone and a marsh lantern post (props), and a hole
##     through the ruined hut's roof (a decoration over it), and the lantern post burning
##  25 the Old Quarry (2026-11-17), all on the Height layer: packed earth to walk on, the same
##     earth solid (the quarry's props stand on it), a rock wall seen from above, the same wall
##     showing its face (the baker picks it where floor lies south of a wall), the outcrop in
##     the North Fields, the mine's mouth cut through it, and a ladder up a wall (a way out,
##     walked onto as a stairway is)
##  26 the quarry's looks, for the Decor layer: old rails, rubble and a vein of crystal
##     (walkable looks), and a timber prop
##  27 more spawn markers (the Homestead, 2026-11-18): what stands on the hero's land to be
##     cleared: weeds, a bush, a fallen log, an old stump, a boulder and a great boulder (a
##     plain rock of the land grows from row 12's rock marker), and (phase 3) the meadow's tall
##     grass, which leaves hay and is back each morning
##  28 the buildings the hero sets down on his land (the Homestead, phase 3), never on a map's
##     Height layer: drawn by BuildingArt over the ground, as the farmhouse's tiles are laid.
##     A building site (dug ground, and its stack of timber), and the barn's plank wall, its
##     loft door and its door
##  29 the silo, a 2 by 2 picture in quarters (north-west, north-east, south-west, south-east)
##  30-32 two more roofs for the buildings of the hero's land (ROOF_B_KINDS, laid as HOUSE_KINDS
##     are, eight to a row: the coop's wooden shingles, then the big barn's green boards), drawn by
##     BuildingArt as the coop's and the barn's looks name them
##  33 more furniture, on a wooden floor: a rack of tools on the wall, and sacks stacked on a
##     crate (the shed's room); since the polish plan's step E (2026-12-01) the coop's: three
##     nest boxes, a roost, a feeder and a sack of grain
##  34 the barn's furniture (polish step E): a hay rack over a trough, a stall's half-door, a
##     milk churn, a grain bin, a bale of hay and a milk pail; and straw strewn on the floor
##     (walkable, as a rug is)
##  35 chimneys by roof (polish step E): stone (on thatch, slate and the farm's roofs) and brick
##     (on clay); and the closed canopy in four tiles, laid by CANOPY_KINDS' fixed rule
##  36-37 the maps' fences (polish step E): the placed fence's look, one tile for each way a cell
##     joins its neighbours (FENCE_KINDS, by bits north 1, east 2, south 4, west 8)
##  38 the Ember Hollow (the lava cavern plan, step 1, 2026-12-01), on the Height layer: lava,
##     animated (LAVA_FRAMES frames side by side, the first the tile maps use; solid, as water
##     is), then the basalt floor, the same floor solid (what props stand on), a basalt wall
##     seen from above and the same wall showing its face (EMBER_KINDS)
##  39 more of the Ember Hollow (EMBER_B_KINDS): cooled crust (walkable ground) and a ladder up
##     a basalt wall (a way out) on the Height layer; ash and an ember seam in a wall, for the
##     Decor layer (walkable looks)
##  40-43 the farm's own (the old city, step 1, 2026-12-28), never on a map: when Hearthvale's
##     houses were repainted as an old city's in their places, what the hero sets down on his land
##     kept its looks in copies of the tiles as they were: the house wall, its window and door, a
##     stone chimney and the well's four quarters (FARM_KINDS), then the clay and slate roofs
##     (FARM_ROOF_KINDS, laid as ROOF_B_KINDS are)

const TEXTURE_PATH: String = "res://world/tiles/greybox_tiles.png"
const TILESET_PATH: String = "res://world/tiles/greybox_tiles.tres"
const SOURCE_ID: int = 0
const TILE_SIZE: int = 16
const COLUMNS: int = 8
const ROWS: int = 44

const ROW_GROUND: int = 0
const ROW_STAIRS: int = 1
const ROW_PATH: int = 2
const ROW_SOLID: int = 3
const ROW_FLOOR: int = 4
const ROW_FURNITURE: int = 5
const ROW_DECOR: int = 6
const ROW_DETAIL: int = 7
const ROW_SOLID_GROUND: int = 8
const ROW_PROPS: int = 9
const ROW_LEDGE: int = 10
const ROW_WATER: int = 11
const ROW_MARKERS: int = 12
const ROW_PROPS_B: int = 13
const ROW_PROPS_C: int = 14
const ROW_FURNITURE_B: int = 15
const ROW_HOUSE: int = 16
const ROW_HOUSE_DECOR: int = 20
const ROW_SMOKE: int = 21
const ROW_TREES: int = 22
const ROW_MARSH: int = 23
const ROW_MARSH_DECOR: int = 24
const ROW_QUARRY: int = 25
const ROW_QUARRY_DECOR: int = 26
const ROW_LAND_MARKERS: int = 27
const ROW_BUILDINGS: int = 28
const ROW_SILO: int = 29
const ROW_ROOFS_B: int = 30
const ROW_FURNITURE_C: int = 33
const ROW_FURNITURE_D: int = 34
const ROW_HOUSE_DECOR_B: int = 35
const ROW_FENCES: int = 36
const ROW_LAVA: int = 38
const ROW_LAVA_DECOR: int = 39
const ROW_FARM: int = 40
const ROW_FARM_ROOFS: int = 41
## The buildings' own tiles (rows 28 and 29), in atlas order. Never on a Height layer.
const BUILDING_KINDS: Array[String] = ["site", "site_timber", "barn_wall", "barn_loft", "barn_door"]
const SILO_KINDS: Array[String] = ["silo_nw", "silo_ne", "silo_sw", "silo_se"]
## Two more roof styles (the Homestead, phase 3, at the user's word): "roof_shingle" (the coop's
## wooden shingles) and "roof_green" (the big barn's green boards), each named as HOUSE_KINDS'
## roofs are, from ROW_ROOFS_B eight to a row. Never on a Height layer.
const ROOF_B_STYLES: Array[String] = ["roof_shingle", "roof_green"]
const ROOF_B_KINDS: Array[String] = [
	"roof_shingle", "roof_shingle_l", "roof_shingle_r", "roof_shingle_top", "roof_shingle_top_l", "roof_shingle_top_r",
	"roof_shingle_eave", "roof_shingle_eave_l", "roof_shingle_eave_r",
	"roof_green", "roof_green_l", "roof_green_r", "roof_green_top", "roof_green_top_l", "roof_green_top_r",
	"roof_green_eave", "roof_green_eave_l", "roof_green_eave_r",
]
## The farm's own copies of the house tiles as they were before the old city (rows 40 to 43): the
## coop's, the barn's, the shed's and the well's looks. Never on a Height layer.
const FARM_KINDS: Array[String] = ["farm_wall", "farm_wall_window", "farm_door", "farm_chimney", "farm_well_nw", "farm_well_ne", "farm_well_sw", "farm_well_se"]
const FARM_ROOF_STYLES: Array[String] = ["roof_clay", "roof_slate"]
const FARM_ROOF_KINDS: Array[String] = [
	"roof_clay", "roof_clay_l", "roof_clay_r", "roof_clay_top", "roof_clay_top_l", "roof_clay_top_r",
	"roof_clay_eave", "roof_clay_eave_l", "roof_clay_eave_r",
	"roof_slate", "roof_slate_l", "roof_slate_r", "roof_slate_top", "roof_slate_top_l", "roof_slate_top_r",
	"roof_slate_eave", "roof_slate_eave_l", "roof_slate_eave_r",
]
const FARM_CHIMNEY: String = "farm_chimney"
## More solid indoor furniture (the shed's), with shading heights like FURNITURE_HEIGHTS: a
## rack of tools on the wall and sacks on a crate, as tall as the shelves they replaced. Then
## the coop's (polish step E), each as tall as the shelf or barrel whose cell it took.
const FURNITURE_C_KINDS: Array[String] = ["tool_rack", "sacks", "nest_egg", "nest_straw", "nest_eggs", "roost", "feeder", "grain_sack"]
const FURNITURE_C_HEIGHTS: Array[int] = [2, 2, 2, 2, 2, 2, 1, 1]
## The barn's furniture (polish step E), as tall as the table, barrel or stool whose cell it took.
const FURNITURE_D_KINDS: Array[String] = ["hay_rack", "stall_door", "milk_churn", "grain_bin", "hay_bale", "milk_pail"]
const FURNITURE_D_HEIGHTS: Array[int] = [1, 1, 1, 1, 1, 1]
## Straw strewn on a floor (polish step E): walked on, as a rug is. It lies after the barn's
## furniture on ROW_FURNITURE_D.
const STRAW: String = "straw"
const STRAW_COLUMN: int = 6
## Chimneys by the roof they stand on (polish step E, G8): a map or a building says "chimney",
## and chimney_on() picks one of these.
const HOUSE_DECOR_B_KINDS: Array[String] = ["chimney_stone", "chimney_brick"]
## The closed canopy in four tiles (polish step E, G9), on ROW_HOUSE_DECOR_B after the chimneys:
## cut from one picture of overlapping oak crowns that repeats along (64, 0) and (32, 16) pixels,
## so a cell (x, y) shows the tile (x + 2y) mod 4 and every edge meets its neighbour's.
const CANOPY_KINDS: Array[String] = ["prop_canopy_a", "prop_canopy_b", "prop_canopy_c", "prop_canopy_d"]
const CANOPY_COLUMN: int = 2
## The maps' fences (polish step E, G2): "prop_fence_<bits>" for the neighbours a cell joins
## (north 1, east 2, south 4, west 8), as PlacedArt puts the placed fence together.
const FENCE_KINDS: Array[String] = [
	"prop_fence_0", "prop_fence_1", "prop_fence_2", "prop_fence_3", "prop_fence_4", "prop_fence_5", "prop_fence_6", "prop_fence_7",
	"prop_fence_8", "prop_fence_9", "prop_fence_10", "prop_fence_11", "prop_fence_12", "prop_fence_13", "prop_fence_14", "prop_fence_15",
]
## More trees, all props like "prop_tree". The baker mixes the first three kinds by cell and
## uses the canopy where trees stand on all four sides; a "cherry" block is always a cherry.
const TREE_KINDS: Array[String] = ["prop_tree_b", "prop_tree_c", "prop_canopy", "prop_cherry", "prop_willow"]
## The marsh's ground kinds (Willowmere), in atlas order, with whether each is solid and the
## height it counts as for shading. "marsh" is its ground and "marsh_solid" the same ground under
## a prop; a "boardwalk" block picks its planks by which way it runs, and a "reeds" block mixes
## its two pictures by cell; a "ruin" block is fallen roof with the front wall along its bottom.
const MARSH_KINDS: Array[String] = ["marsh", "marsh_solid", "boardwalk", "boardwalk_ns", "reeds", "reeds_b", "ruin_wall", "ruin_top"]
const MARSH_SOLID: Array[bool] = [false, true, false, false, true, true, true, true]
const MARSH_HEIGHTS: Array[int] = [0, 0, 0, 0, 1, 1, 2, 2]
## The marsh's decorations (walkable looks) and its props, in atlas order.
const MARSH_DECOR_KINDS: Array[String] = ["cattail", "moss", "planks", "prop_mossy_rock", "prop_marsh_lantern", "ruin_hole", "prop_marsh_lantern_lit"]
const MARSH_PROP_KINDS: Array[String] = ["prop_mossy_rock", "prop_marsh_lantern", "prop_marsh_lantern_lit"]
## A marsh lantern post dark, and the same post burning: the area puts the second in the place
## of the first once the flag it names is set (AreaController.lanterns_flag).
const LANTERN_DARK: String = "prop_marsh_lantern"
const LANTERN_LIT: String = "prop_marsh_lantern_lit"
## Block kinds that stand for one of several marsh tiles (build_maps.gd picks): never tiles.
const MARSH_BLOCKS: Array[String] = ["ruin"]
## The Old Quarry's kinds for the Height layer, in atlas order, with whether each is solid and
## the height it counts as for shading. A map says "cave_wall" (or leaves its base to it): the
## baker shows the wall's face wherever floor lies south of it.
const QUARRY_KINDS: Array[String] = ["cave_floor", "cave_solid", "cave_wall", "cave_wall_face", "quarry_rock", "mine_mouth", "ladder_up"]
const QUARRY_SOLID: Array[bool] = [false, true, true, true, true, false, false]
const QUARRY_HEIGHTS: Array[int] = [0, 0, 3, 3, 2, 0, 0]
## A cave wall, and the same wall where it shows its face.
const CAVE_WALL: String = "cave_wall"
const CAVE_WALL_FACE: String = "cave_wall_face"
## The quarry's decorations (walkable looks) and its prop, in atlas order.
const QUARRY_DECOR_KINDS: Array[String] = ["rails", "rubble", "crystal_vein", "prop_timber"]
const QUARRY_PROP_KINDS: Array[String] = ["prop_timber"]
## House fronts, in atlas order from ROW_HOUSE (eight to a row), all solid at height 3 but for
## HOUSE_DOOR_KINDS.
## A roof kind is its style ("roof" clay tiles, "roof_blue" slate, "roof_thatch"), then "_top"
## (ridge) or "_eave" for its first and last rows, then "_l" or "_r" for a gable end; the baker
## builds the name for each cell of a roof block.
const HOUSE_KINDS: Array[String] = [
	"roof_l", "roof_r", "roof_top_l", "roof_top_r", "roof_eave_l", "roof_eave_r",
	"roof_blue_l", "roof_blue_r", "roof_blue_top_l", "roof_blue_top_r", "roof_blue_eave_l", "roof_blue_eave_r",
	"roof_thatch", "roof_thatch_l", "roof_thatch_r", "roof_thatch_top", "roof_thatch_top_l", "roof_thatch_top_r",
	"roof_thatch_eave", "roof_thatch_eave_l", "roof_thatch_eave_r",
	"wall_upper", "wall_upper_b", "wall_upper_window",
	"chapel_wall", "chapel_window", "chapel_door_l", "chapel_door_r",
]
## House fronts that are a way in: the chapel's doors (down to the crypt). Not solid, and level
## with the rise the chapel stands on.
const HOUSE_DOOR_KINDS: Array[String] = ["chapel_door_l", "chapel_door_r"]
const HOUSE_DOOR_HEIGHT: int = 2
## Overlays that sit on house tiles, on the Decor layer.
const HOUSE_DECOR_KINDS: Array[String] = ["chimney", "cross_l", "cross_r", "shop_sign"]
## How many frames of chimney smoke the tile texture has. The game shows the first: the smoke
## stands still.
const SMOKE_FRAMES: int = 4
const PROPS_B_KINDS: Array[String] = ["prop_crate", "prop_keg", "prop_hay", "prop_logs", "prop_stump", "prop_lamp", "prop_stone", "bucket"]
const PROPS_C_KINDS: Array[String] = ["stall_nw", "stall_n", "stall_ne", "stall_sw", "stall_s", "stall_se", "laundry", "prop_post"]
## More solid indoor furniture, with shading heights like FURNITURE_HEIGHTS.
const FURNITURE_B_KINDS: Array[String] = ["chair", "cupboard", "loom", "plant", "candle", "counter", "stool", "bookcase"]
const FURNITURE_B_HEIGHTS: Array[int] = [1, 2, 2, 1, 1, 1, 1, 2]
## Decorations among the H12 props: see-through and walkable, like DECOR_KINDS.
const PROP_DECOR_KINDS: Array[String] = ["bucket", "laundry"]
## What the Spawns layer's markers stand for, in atlas order.
const MARKER_KINDS: Array[String] = ["grass", "pot", "chicken", "butterfly", "firefly", "rock", "branch", "stump"]
## The markers of what stands on the hero's land to be cleared (the Homestead), in atlas order
## on a row of their own: the first row of markers is full.
## The row's last cell is the old timber of the maps with a zone (the wasteland pivot, N6).
const LAND_MARKER_KINDS: Array[String] = ["weeds", "bush", "log", "farm_stump", "boulder", "great_boulder", "meadow_grass", "timber"]
## The marker a rock of the quarry grows from (the area makes a Rock of it), and a plain rock
## of the hero's land.
const ROCK_MARKER: String = "rock"
## Every marker the area makes a Rock of: the land's boulders say their kind by their marker.
const ROCK_MARKERS: Array[String] = ["rock", "boulder", "great_boulder"]
## Markers that become breakables (the rest become critters).
const BREAKABLE_MARKERS: Array[String] = ["grass", "pot", "branch", "stump", "weeds", "bush", "log", "farm_stump", "meadow_grass", "timber"]
## Water's animation: frames, and how long each shows (seconds).
const WATER_FRAMES: int = 4
const WATER_FRAME_TIME: float = 0.4
## Lava (the Ember Hollow): solid at height 0, as water is, and animated as water is, more
## slowly (the plan's L6: four frames of a slow churn, its glow steady). Its frames lie to its
## right on ROW_LAVA.
const LAVA: String = "lava"
const LAVA_FRAMES: int = 4
const LAVA_FRAME_TIME: float = 0.6
## The Ember Hollow's basalt for the Height layer, after lava's frames on ROW_LAVA, with whether
## each is solid and the height it counts as for shading (as QUARRY_KINDS' earth and walls).
const EMBER_KINDS: Array[String] = ["basalt_floor", "basalt_solid", "basalt_wall", "basalt_wall_face"]
const EMBER_SOLID: Array[bool] = [false, true, true, true]
const EMBER_HEIGHTS: Array[int] = [0, 0, 3, 3]
const EMBER_COLUMN: int = 4
## A basalt wall, and the same wall where it shows its face (a map names them as its "wall" and
## "face": the baker shows the face wherever floor lies south of a wall).
const BASALT_WALL: String = "basalt_wall"
const BASALT_WALL_FACE: String = "basalt_wall_face"
## ROW_LAVA_DECOR in atlas order: cooled crust and the ladder up (the Height layer, walked on),
## then ash and an ember seam (the Decor layer).
const EMBER_B_KINDS: Array[String] = ["crust", "ladder_up_basalt", "ash", "ember_seam"]
const EMBER_DECOR_KINDS: Array[String] = ["ash", "ember_seam"]

## Kinds painted at any height 0-7 (their column is the height).
const LAYERED_KINDS: Dictionary = {"ground": ROW_GROUND, "stairs": ROW_STAIRS, "path": ROW_PATH, "solid_ground": ROW_SOLID_GROUND, "ledge": ROW_LEDGE}

## Solid kinds in atlas order, and the height each one counts as for edge shading
## (a tree on the grass gets a shadow like a two-level block). Solids are never entered.
const SOLID_KINDS: Array[String] = ["tree", "rock", "wall", "roof", "roof_blue", "water", "fence", "stone"]
const SOLID_HEIGHTS: Array[int] = [2, 1, 3, 3, 3, 0, 1, 2]

## Walkable kinds at height 0, in atlas order. A door sits in a house's front wall.
const FLOOR_KINDS: Array[String] = ["door", "floor", "rug", "doormat", "dungeon_floor", "stairway", "pit", "pit_top"]
## Pits: walkable as far as the tiles go; TerrainQuery makes them a drop (maps say "pit", and
## the baker shows the far wall in the top row of each).
const PIT_KINDS: Array[String] = ["pit", "pit_top"]

## Solid indoor kinds in atlas order, with their shading heights like SOLID_HEIGHTS.
const FURNITURE_KINDS: Array[String] = ["inner_wall", "table", "bed", "shelf", "barrel", "hearth", "dungeon_wall", "pillar"]
const FURNITURE_HEIGHTS: Array[int] = [3, 1, 1, 2, 1, 3, 3, 2]

## Decorations for the Decor layer, in atlas order: pure looks, never read for movement.
## Lily pads go on water; everything else on open ground.
const DECOR_KINDS: Array[String] = ["flowers_red", "flowers_yellow", "flowers_blue", "tuft", "pebbles", "mushroom", "crops", "lily"]

## Solid details in atlas order (same height and solidity as the thing they decorate):
## build_maps.gd puts ridges on a roof's top row, eaves on its bottom row, and windows in walls.
const DETAIL_KINDS: Array[String] = ["roof_top", "roof_eave", "roof_blue_top", "roof_blue_eave", "wall_window"]
const DETAIL_HEIGHTS: Array[int] = [3, 3, 3, 3, 3]

## Props drawn on the Decor layer over solid ground (so they sit on grass of any height).
## The last is a lamp post that no longer burns (N5): the area puts it in the place of a map's
## "prop_lamp" wherever the lamps are dead (LampRules, Ambience.darken_lamps).
const PROP_KINDS: Array[String] = ["prop_tree", "prop_rock", "prop_fence", "well_nw", "well_ne", "well_sw", "well_se", "prop_lamp_dead"]
const LAMP_LIT: String = "prop_lamp"
const LAMP_DEAD: String = "prop_lamp_dead"
## Map kinds that become solid ground plus a prop: block kind -> prop (or the "well" 2x2).
const PROP_BLOCKS: Dictionary = {
	"tree": "prop_tree", "cherry": "prop_cherry", "rock": "prop_rock", "fence": "prop_fence", "well": "well",
	"crate": "prop_crate", "keg": "prop_keg", "hay": "prop_hay", "logs": "prop_logs", "stump": "prop_stump",
	"lamp": "prop_lamp", "standing_stone": "prop_stone", "post": "prop_post", "stall": "stall",
	"willow": "prop_willow", "mossy_rock": "prop_mossy_rock", "marsh_lantern": "prop_marsh_lantern",
	"timber": "prop_timber",
}

## Custom data layers on the TileSet (TECH_DESIGN §3).
const DATA_HEIGHT: String = "height"
const DATA_RAMP: String = "ramp"
const DATA_SOLID: String = "solid"

## The ground's colour at each height: the plain colour of its tile, which is most of it (the
## PixelLab art plan, phase D: a quiet grain, the tufts left to the ground details). Since the
## wasteland pivot's N2 (2026-12-16) it is dry earth: sandy in the valley, a little paler on each
## rise; above them, where no map goes, it turns to sand and pale stone. Each height's tile is the meadow's with every colour brought
## by the same ratio, which GroundDetail.tint_of() gives the details on a rise.
const GROUND_COLORS: Array[Color] = [
	Color("dbae76"),
	Color("e4b77f"),
	Color("eec087"),
	Color("ebc69a"),
	Color("dec58f"),
	Color("e8cea1"),
	Color("f2d9b5"),
	Color("f9e6c7"),
]
const STAIRS_COLOR: Color = Color("a9937a")
const PATH_COLOR: Color = Color("9c8468")


## Atlas coordinates for a kind of tile: "ground", "stairs" or "path" at `height`, or a
## fixed-height kind (SOLID_KINDS, FLOOR_KINDS, FURNITURE_KINDS; height is then ignored).
## Unknown kinds give the meadow grass.
## Whether the tile at atlas `at` is a pit.
static func is_pit(at: Vector2i) -> bool:
	return at.y == ROW_FLOOR and at.x >= FLOOR_KINDS.find("pit") and at.x < FLOOR_KINDS.size()


static func coords(kind: String, height: int = 0) -> Vector2i:
	if LAYERED_KINDS.has(kind):
		return Vector2i(clampi(height, 0, COLUMNS - 1), LAYERED_KINDS[kind])
	if kind == "water":
		return Vector2i(0, ROW_WATER)
	if SOLID_KINDS.has(kind):
		return Vector2i(SOLID_KINDS.find(kind), ROW_SOLID)
	if FLOOR_KINDS.has(kind):
		return Vector2i(FLOOR_KINDS.find(kind), ROW_FLOOR)
	if FURNITURE_KINDS.has(kind):
		return Vector2i(FURNITURE_KINDS.find(kind), ROW_FURNITURE)
	if DECOR_KINDS.has(kind):
		return Vector2i(DECOR_KINDS.find(kind), ROW_DECOR)
	if DETAIL_KINDS.has(kind):
		return Vector2i(DETAIL_KINDS.find(kind), ROW_DETAIL)
	if PROP_KINDS.has(kind):
		return Vector2i(PROP_KINDS.find(kind), ROW_PROPS)
	if PROPS_B_KINDS.has(kind):
		return Vector2i(PROPS_B_KINDS.find(kind), ROW_PROPS_B)
	if PROPS_C_KINDS.has(kind):
		return Vector2i(PROPS_C_KINDS.find(kind), ROW_PROPS_C)
	if FURNITURE_B_KINDS.has(kind):
		return Vector2i(FURNITURE_B_KINDS.find(kind), ROW_FURNITURE_B)
	if HOUSE_KINDS.has(kind):
		var index: int = HOUSE_KINDS.find(kind)
		@warning_ignore("integer_division")
		return Vector2i(index % COLUMNS, ROW_HOUSE + index / COLUMNS)
	if HOUSE_DECOR_KINDS.has(kind):
		return Vector2i(HOUSE_DECOR_KINDS.find(kind), ROW_HOUSE_DECOR)
	if kind == "smoke":
		return Vector2i(0, ROW_SMOKE)
	if TREE_KINDS.has(kind):
		return Vector2i(TREE_KINDS.find(kind), ROW_TREES)
	if MARSH_KINDS.has(kind):
		return Vector2i(MARSH_KINDS.find(kind), ROW_MARSH)
	if MARSH_DECOR_KINDS.has(kind):
		return Vector2i(MARSH_DECOR_KINDS.find(kind), ROW_MARSH_DECOR)
	if QUARRY_KINDS.has(kind):
		return Vector2i(QUARRY_KINDS.find(kind), ROW_QUARRY)
	if BUILDING_KINDS.has(kind):
		return Vector2i(BUILDING_KINDS.find(kind), ROW_BUILDINGS)
	if SILO_KINDS.has(kind):
		return Vector2i(SILO_KINDS.find(kind), ROW_SILO)
	if ROOF_B_KINDS.has(kind):
		var at: int = ROOF_B_KINDS.find(kind)
		@warning_ignore("integer_division")
		return Vector2i(at % COLUMNS, ROW_ROOFS_B + at / COLUMNS)
	if FURNITURE_C_KINDS.has(kind):
		return Vector2i(FURNITURE_C_KINDS.find(kind), ROW_FURNITURE_C)
	if FURNITURE_D_KINDS.has(kind):
		return Vector2i(FURNITURE_D_KINDS.find(kind), ROW_FURNITURE_D)
	if kind == STRAW:
		return Vector2i(STRAW_COLUMN, ROW_FURNITURE_D)
	if HOUSE_DECOR_B_KINDS.has(kind):
		return Vector2i(HOUSE_DECOR_B_KINDS.find(kind), ROW_HOUSE_DECOR_B)
	if CANOPY_KINDS.has(kind):
		return Vector2i(CANOPY_COLUMN + CANOPY_KINDS.find(kind), ROW_HOUSE_DECOR_B)
	if FENCE_KINDS.has(kind):
		var bits: int = FENCE_KINDS.find(kind)
		@warning_ignore("integer_division")
		return Vector2i(bits % COLUMNS, ROW_FENCES + bits / COLUMNS)
	if QUARRY_DECOR_KINDS.has(kind):
		return Vector2i(QUARRY_DECOR_KINDS.find(kind), ROW_QUARRY_DECOR)
	if kind == LAVA:
		return Vector2i(0, ROW_LAVA)
	if EMBER_KINDS.has(kind):
		return Vector2i(EMBER_COLUMN + EMBER_KINDS.find(kind), ROW_LAVA)
	if EMBER_B_KINDS.has(kind):
		return Vector2i(EMBER_B_KINDS.find(kind), ROW_LAVA_DECOR)
	if FARM_KINDS.has(kind):
		return Vector2i(FARM_KINDS.find(kind), ROW_FARM)
	if FARM_ROOF_KINDS.has(kind):
		var slot: int = FARM_ROOF_KINDS.find(kind)
		@warning_ignore("integer_division")
		return Vector2i(slot % COLUMNS, ROW_FARM_ROOFS + slot / COLUMNS)
	return Vector2i(0, ROW_GROUND)


## Whether `kind` is a spawn marker (MARKER_KINDS, LAND_MARKER_KINDS).
static func is_marker(kind: String) -> bool:
	return MARKER_KINDS.has(kind) or LAND_MARKER_KINDS.has(kind)


## Atlas coordinates for spawn marker `kind` (MARKER_KINDS, LAND_MARKER_KINDS).
static func marker_coords(kind: String) -> Vector2i:
	if LAND_MARKER_KINDS.has(kind):
		return Vector2i(LAND_MARKER_KINDS.find(kind), ROW_LAND_MARKERS)
	return Vector2i(MARKER_KINDS.find(kind), ROW_MARKERS)


## What the marker at atlas `coords` stands for, or empty if it isn't one.
static func marker_kind(coords: Vector2i) -> String:
	if coords.y == ROW_LAND_MARKERS and coords.x >= 0 and coords.x < LAND_MARKER_KINDS.size():
		return LAND_MARKER_KINDS[coords.x]
	if coords.y != ROW_MARKERS or coords.x < 0 or coords.x >= MARKER_KINDS.size():
		return ""
	return MARKER_KINDS[coords.x]


static func is_known_kind(kind: String) -> bool:
	return LAYERED_KINDS.has(kind) or SOLID_KINDS.has(kind) or FLOOR_KINDS.has(kind) or FURNITURE_KINDS.has(kind) \
		or DECOR_KINDS.has(kind) or DETAIL_KINDS.has(kind) or PROP_KINDS.has(kind) or PROP_BLOCKS.has(kind) \
		or PROPS_B_KINDS.has(kind) or PROPS_C_KINDS.has(kind) or FURNITURE_B_KINDS.has(kind) \
		or HOUSE_KINDS.has(kind) or HOUSE_DECOR_KINDS.has(kind) or kind == "smoke" or TREE_KINDS.has(kind) \
		or MARSH_KINDS.has(kind) or MARSH_DECOR_KINDS.has(kind) or MARSH_BLOCKS.has(kind) \
		or QUARRY_KINDS.has(kind) or QUARRY_DECOR_KINDS.has(kind) or BUILDING_KINDS.has(kind) or SILO_KINDS.has(kind) \
		or ROOF_B_KINDS.has(kind) or FURNITURE_C_KINDS.has(kind) or FURNITURE_D_KINDS.has(kind) or kind == STRAW \
		or HOUSE_DECOR_B_KINDS.has(kind) or CANOPY_KINDS.has(kind) or FENCE_KINDS.has(kind) \
		or kind == LAVA or EMBER_KINDS.has(kind) or EMBER_B_KINDS.has(kind) or FARM_KINDS.has(kind) or FARM_ROOF_KINDS.has(kind)


static func is_decor(kind: String) -> bool:
	return DECOR_KINDS.has(kind) or PROP_DECOR_KINDS.has(kind) or HOUSE_DECOR_KINDS.has(kind) or kind == "smoke" \
		or HOUSE_DECOR_B_KINDS.has(kind) or EMBER_DECOR_KINDS.has(kind) or kind == FARM_CHIMNEY \
		or (MARSH_DECOR_KINDS.has(kind) and not MARSH_PROP_KINDS.has(kind)) \
		or (QUARRY_DECOR_KINDS.has(kind) and not QUARRY_PROP_KINDS.has(kind))


static func is_prop(kind: String) -> bool:
	return PROP_KINDS.has(kind) or TREE_KINDS.has(kind) or MARSH_PROP_KINDS.has(kind) or QUARRY_PROP_KINDS.has(kind) \
		or CANOPY_KINDS.has(kind) or FENCE_KINDS.has(kind) \
		or (PROPS_B_KINDS.has(kind) or PROPS_C_KINDS.has(kind)) and not PROP_DECOR_KINDS.has(kind)


## The chimney that stands on a roof of `roof_kind` (any tile of it: "roof_thatch_top_l", ...):
## brick on clay tiles ("roof"), stone on thatch, slate and the farm's roofs (polish step E, G8).
## Since the old city (2026-12-28) both are brick stacks with their pots, and the farm's own clay
## and slate carry the stone chimney as it was.
static func chimney_on(roof_kind: String) -> String:
	var style: String = roof_kind.trim_suffix("_l").trim_suffix("_r").trim_suffix("_top").trim_suffix("_eave")
	if FARM_ROOF_STYLES.has(style):
		return FARM_CHIMNEY
	return "chimney_brick" if style == "roof" else "chimney_stone"


## The tile of the closed canopy at `cell` (polish step E, G9): (x + 2y) mod 4 of CANOPY_KINDS,
## the rule its picture was cut for, so the four tiles join wherever they lie.
static func canopy_kind(cell: Vector2i) -> String:
	return CANOPY_KINDS[posmod(cell.x + 2 * cell.y, CANOPY_KINDS.size())]


## The tile of a map's fence that joins the neighbours in `bits` (north 1, east 2, south 4,
## west 8: PlacedArt's bits).
static func fence_kind(bits: int) -> String:
	return FENCE_KINDS[clampi(bits, 0, FENCE_KINDS.size() - 1)]
