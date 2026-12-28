extends GdUnitTestSuite
## Building in the zones (the wasteland pivot, N7), in the world: B opens build mode on the
## three countryside maps as on his own land; a thing is set down only on a cell of the map's
## zone, and off it the ghost is red and says "This ground is kept clear."; what stands blocks
## at once; the walls, the door, the chest and the fire; buildings stay on his own land; and
## nothing he builds can lock him in or out.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const SOUTH: String = "res://world/areas/south_field/south_field.tscn"
const NORTH: String = "res://world/areas/north_fields/north_fields.tscn"
const WOOD: String = "res://world/areas/old_wood/old_wood.tscn"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const MARSH: String = "res://world/areas/willowmere/willowmere.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const ZONE_MAPS: Dictionary = {&"south_field": SOUTH, &"north_fields": NORTH, &"old_wood": WOOD}
const AREA: StringName = &"south_field"
const TEST_SLOT: int = 949
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
## Open ground in the north-west block of the south field's zone (columns 1 to 5, rows 1 to 4),
## with zone cells on all four sides; rubble stands at (4, 1).
const START: Vector2i = Vector2i(3, 3)
const RUBBLE: Vector2i = Vector2i(4, 1)
## Twenty free cells of that block, one for each thing that can be set down.
const TWENTY: Array[Vector2i] = [
	Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1),
	Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2),
	Vector2i(1, 3), Vector2i(2, 3), Vector2i(4, 3), Vector2i(5, 3),
	Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4),
]
const CAMP: Array[StringName] = [&"clay_wall", &"plate_wall", &"plank_door", &"field_chest", &"watch_fire"]

var _area: Node
var _heard: Array[StringName] = []
var _changed: Array[StringName] = []
var _homestead_changes: int = 0


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 424242
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT
	_heard.clear()
	_changed.clear()
	_homestead_changes = 0
	EventBus.sound.connect(_on_sound)
	EventBus.land_changed.connect(_on_land_changed)
	EventBus.homestead_changed.connect(_on_homestead_changed)


func after_test() -> void:
	EventBus.sound.disconnect(_on_sound)
	EventBus.land_changed.disconnect(_on_land_changed)
	EventBus.homestead_changed.disconnect(_on_homestead_changed)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


# --- The five new things, as data --------------------------------------------------

func test_the_camps_five_are_data_made_at_the_bench_from_what_is_scavenged() -> void:
	var rows: Array = [
		# id, name, blocks, joins with, use, most in a stack
		[&"clay_wall", "Clay Wall", true, &"wall", &"", 198], [&"plate_wall", "Plate Wall", true, &"wall", &"", 198],
		[&"plank_door", "Plank Door", false, &"wall", &"", 40], [&"field_chest", "Field Chest", true, &"", &"store", 20],
		[&"watch_fire", "Watch Fire", true, &"", &"boil", 20],
	]
	for row: Array in rows:
		var item: Dictionary = DataRegistry.get_item(row[0])
		assert_str(str(item["name"])).is_equal(row[1])
		assert_bool(Placement.is_placeable(item)).is_true()
		assert_that(Placement.layer_of(item)).override_failure_message("%s stands" % row[0]).is_equal(Placement.STANDING)
		assert_bool(Placement.blocks(item)).override_failure_message("%s blocks" % row[0]).is_equal(row[2])
		assert_that(Placement.join_group(item)).override_failure_message("%s joins" % row[0]).is_equal(row[3])
		assert_that(Placement.use_of(item)).override_failure_message("%s is used" % row[0]).is_equal(row[4])
		assert_int(Inventory.capacity(item)).override_failure_message("%s in a stack" % row[0]).is_equal(row[5])
		assert_bool(Inventory.is_equippable(item)).override_failure_message("%s is never on the item bar" % row[0]).is_false()
		assert_bool(PlacedArt.has(Placement.frame_of(item))).override_failure_message("%s has its picture" % row[0]).is_true()
		assert_that(ItemIcons.name_for(row[0])).is_equal(Placement.frame_of(item))
		assert_bool(Store.can_hold(item)).override_failure_message("%s can be kept in a chest" % row[0]).is_true()
	assert_int(Placement.slots_of(DataRegistry.get_item(&"field_chest"))).override_failure_message("half the home chest's 24").is_equal(12)
	assert_dict(Placement.light_of(DataRegistry.get_item(&"watch_fire"))).is_equal(
		{"at": Vector2(8, 9), "radius": 30.0, "strength": 0.34, "always": true, "flickers": true, "fire": true})
	# Only the walls and the door are plain enough to be drawn a row at a time.
	for id: StringName in CAMP:
		assert_bool(Placement.is_plain(DataRegistry.get_item(id))).override_failure_message(String(id)).is_equal(id in [&"clay_wall", &"plate_wall", &"plank_door"])
	# The recipes: on the "Place" tab after the nine, in this order, for these makings.
	var made: Array = [
		# id, needs, makes, known once this is found
		[&"watch_fire", {"stone": 4, "wood": 3, "fibre": 2}, 1, ""], [&"clay_wall", {"clay": 2, "stone": 1}, 2, "clay"],
		[&"plank_door", {"wood": 3, "scrap": 1}, 1, "clay"], [&"plate_wall", {"scrap": 2, "wood": 1}, 2, "scrap"],
		[&"field_chest", {"wood": 6, "scrap": 2}, 1, "scrap"],
	]
	var place: Array[Dictionary] = Crafting.of_tab(Crafting.of_station(DataRegistry.entries(&"crafting"), Crafting.WORKBENCH), Crafting.TAB_PLACE)
	assert_int(place.size()).override_failure_message("the nine and the five").is_equal(14)
	for index: int in made.size():
		var recipe: Dictionary = place[9 + index]
		assert_str(str(recipe["id"])).is_equal(String(made[index][0]))
		var needs: Dictionary = {}
		for need: Dictionary in Crafting.needs_of(recipe):
			needs[need["item"]] = need["count"]
		assert_dict(needs).override_failure_message("%s needs" % made[index][0]).is_equal(made[index][1])
		assert_str(Crafting.item_made(recipe)).is_equal(String(made[index][0]))
		assert_int(Crafting.count_made(recipe)).override_failure_message("%s makes" % made[index][0]).is_equal(made[index][2])
		var unlock: Dictionary = recipe.get("unlock", {})
		assert_str(str(unlock.get("found", ""))).override_failure_message("%s is known once this is found" % made[index][0]).is_equal(made[index][3])
	assert_array(Array(DataRegistry.errors)).is_empty()


func test_the_walls_the_door_and_the_chest_are_learnt_by_finding_clay_and_scrap() -> void:
	var known: Callable = func() -> Array:
		return Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_PLACE).map(
			func(recipe: Dictionary) -> String: return str(recipe["id"])).slice(9)
	assert_array(known.call()).override_failure_message("a fire from the first day").is_equal(["watch_fire"])
	GameState.add_item(&"clay", 4)
	assert_array(known.call()).is_equal(["watch_fire", "clay_wall", "plank_door"])
	GameState.add_item(&"scrap", 2)
	assert_array(known.call()).is_equal(["watch_fire", "clay_wall", "plank_door", "plate_wall", "field_chest"])
	# Made: two clay and a stone are two walls.
	GameState.add_item(&"stone", 1)
	assert_str(GameState.craft(&"clay_wall")).is_equal("")
	assert_int(GameState.item_count(&"clay_wall")).is_equal(2)
	assert_int(GameState.item_count(&"clay")).is_equal(2)
	assert_int(GameState.item_count(&"stone")).is_equal(0)
	assert_str(GameState.craft(&"clay_wall")).override_failure_message("no stone left").is_not_equal("")


# --- Build mode opens in a zone ----------------------------------------------------

func test_b_opens_build_mode_on_the_three_zone_maps_and_nowhere_else() -> void:
	GameState.add_item(&"clay_wall", 4)
	for id: StringName in ZONE_MAPS:
		GameState.update_player(id, _zone_cell(id))
		var area: AreaController = _load(ZONE_MAPS[id])
		assert_object(area.build).override_failure_message("%s has build mode" % id).is_not_null()
		assert_object(area.placed).is_not_null()
		assert_object(area.buildings).override_failure_message("%s: buildings are his own land's" % id).is_null()
		assert_object(area.animals).is_null()
		area._unhandled_input(_key(&"build"))
		assert_bool(area.is_building()).override_failure_message("B opens it on %s" % id).is_true()
		assert_bool(area.is_in_menu()).is_true()
		assert_bool(area.player.controls_enabled).override_failure_message("he stands still").is_false()
		assert_bool(area.hud.is_building()).is_true()
		assert_str(area.hud.hint_text()).contains("Build mode")
		assert_that(area.build.chosen).override_failure_message("it opens on the first thing he carries").is_equal(&"clay_wall")
		assert_object(area.build.land()).is_same(GameState.land_of(id))
		area.build._unhandled_input(_key(&"build"))
		assert_bool(area.is_building()).override_failure_message("B leaves it").is_false()
		assert_bool(area.player.controls_enabled).is_true()
	# Everywhere else he is told why not, in the words as far as they became untrue.
	for path: String in [VILLAGE, MARSH, HOME]:
		var other: AreaController = _load(path)
		assert_object(other.build).override_failure_message(path).is_null()
		assert_object(other.placed).is_null()
		_heard.clear()
		other._unhandled_input(_key(&"build"))
		assert_bool(other.is_building()).is_false()
		assert_str(other.hud.message_text()).is_equal("You can only build on your own land or out in the wilds.")
		assert_array(_heard).contains_exactly([&"nope"])
	# On his own land it is as it always was.
	GameState.update_player(&"homestead", Vector2i(30, 13))
	var farm: AreaController = _load(FARM)
	assert_bool(farm.open_build()).is_true()
	assert_bool(farm.is_building()).is_true()
	assert_object(farm.buildings).is_not_null()


func test_the_ghost_is_green_on_the_zone_and_red_off_it_with_the_reason_in_words() -> void:
	GameState.add_item(&"clay_wall", 4)
	var field: AreaController = await _field()
	assert_bool(field.open_build()).is_true()
	var on_zone: Vector2i = Vector2i(2, 2)
	field.build.point_at(on_zone)
	assert_that(field.build.cell).is_equal(on_zone)
	assert_bool(field.zone.has(on_zone)).is_true()
	assert_str(field.build.why_not()).is_equal("")
	assert_bool(field.build.fits()).is_true()
	assert_that(field.build.ghost_colour()).is_equal(BuildMode.FITS)
	assert_str(field.hud.build_words()).is_equal("Clay Wall x4")
	assert_bool(field.hud.build_refused()).is_false()
	# Open ground the zone leaves out: red, and said.
	var kept: Vector2i = _kept_cell(field)
	field.build.point_at(kept)
	assert_that(field.build.cell).is_equal(kept)
	assert_str(field.build.why_not()).is_equal("This ground is kept clear.")
	assert_bool(field.build.fits()).is_false()
	assert_that(field.build.ghost_colour()).is_equal(BuildMode.REFUSED)
	assert_str(field.hud.build_words()).is_equal("This ground is kept clear.")
	assert_bool(field.hud.build_refused()).is_true()
	_heard.clear()
	assert_bool(field.build.set_down()).override_failure_message("nothing is set down off the zone").is_false()
	assert_array(_heard).contains_exactly([&"nope"])
	assert_int(GameState.item_count(&"clay_wall")).is_equal(4)
	assert_bool(GameState.land_of(AREA).is_untouched()).is_true()
	assert_bool(field.terrain.is_occupied(kept)).is_false()
	# A lying thing is refused there too: the zone is where he builds, whatever it is.
	GameState.add_item(&"dirt_path", 2)
	_choose(field, &"dirt_path")
	assert_str(field.build.why_not()).is_equal(Placement.KEPT_CLEAR_WORDS)
	# The road says it is the road, as on his land.
	var road: Vector2i = _road_cell(field)
	field.build.point_at(road)
	assert_str(field.build.why_not()).is_equal(Placement.ROAD_WORDS)
	# Rubble is cleared first.
	_choose(field, &"clay_wall")
	field.build.point_at(RUBBLE)
	assert_object(field.debris_at(RUBBLE)).is_not_null()
	assert_str(field.build.why_not()).is_equal(Placement.CLEAR_FIRST_WORDS)
	# Where he stands: nothing is stood on top of him, but a path may lie under him.
	field.build.point_at(START)
	assert_str(field.build.why_not()).is_equal(Placement.SOMEONE_WORDS)
	_choose(field, &"dirt_path")
	assert_str(field.build.why_not()).is_equal("")
	# A click sets down what fits, and the mouse points at the cell.
	_choose(field, &"clay_wall")
	field.build._unhandled_input(_point(field, on_zone))
	assert_that(field.build.cell).is_equal(on_zone)
	field.build._unhandled_input(_click(field, on_zone))
	assert_that(GameState.land_of(AREA).standing_at(on_zone)).is_equal(&"clay_wall")
	assert_array(_changed).is_equal([AREA])
	assert_int(_homestead_changes).override_failure_message("his own land hears nothing of it").is_equal(0)
	assert_str(field.hud.build_words()).override_failure_message("the cell is taken now").is_equal(Placement.TAKEN_WORDS)


func test_nothing_is_set_down_with_the_mouse_in_play() -> void:
	GameState.add_item(&"clay_wall", 4)
	var field: AreaController = await _field()
	field._unhandled_input(_click(field, Vector2i(2, 2)))
	field.use_hand()
	assert_bool(GameState.land_of(AREA).is_untouched()).is_true()
	assert_int(GameState.item_count(&"clay_wall")).is_equal(4)
	assert_bool(GameState.hand_entries().any(func(entry: Dictionary) -> bool: return str(entry.get("id", "")) == "clay_wall")).override_failure_message(
		"a wall is never on the item bar").is_false()


func test_every_thing_that_can_be_set_down_is_set_down_in_a_zone() -> void:
	var things: Array[StringName] = []
	for item: Dictionary in DataRegistry.entries(&"items"):
		if Placement.is_placeable(item):
			things.append(StringName(str(item["id"])))
	assert_int(things.size()).override_failure_message("the fifteen and the camp's five").is_equal(20)
	for id: StringName in things:
		GameState.add_item(id, 1)
	var field: AreaController = await _field()
	field.open_build()
	var land: Land = GameState.land_of(AREA)
	for index: int in things.size():
		var id: StringName = things[index]
		var at: Vector2i = TWENTY[index]
		var item: Dictionary = DataRegistry.get_item(id)
		assert_bool(field.zone.has(at)).override_failure_message("%s is a zone cell" % at).is_true()
		assert_bool(_put(field, id, at)).override_failure_message("%s at %s: %s" % [id, at, field.build.why_not()]).is_true()
		assert_that(land.thing_at(at, Placement.layer_of(item))).is_equal(id)
		assert_bool(field.terrain.is_occupied(at)).override_failure_message("%s fills its cell at once" % id).is_equal(Placement.blocks(item))
		assert_int(GameState.item_count(id)).is_equal(0)
		if Placement.layer_of(item) == Placement.STANDING:
			assert_that(field.placed.stands_at(at)).is_equal(id)
			assert_bool(field.placed.standing_node(at) == null).override_failure_message("%s: a node only for what isn't plain" % id).is_equal(Placement.is_plain(item))
		else:
			assert_that(field.placed.lies_at(at)).is_equal(id)
	assert_int(land.placed_count()).is_equal(20)
	assert_int(GameState.homestead().placed_count()).override_failure_message("kept by map: none of it is on his own land").is_equal(0)
	assert_int(GameState.land_of(&"north_fields").placed_count()).is_equal(0)
	# And every one is taken up again: lying things with a right click too.
	for index: int in things.size():
		field.build.point_at(TWENTY[index])
		assert_bool(field.build.take_up()).override_failure_message("%s is taken up" % things[index]).is_true()
		assert_int(GameState.item_count(things[index])).is_equal(1)
	assert_int(land.placed_count()).is_equal(0)
	assert_dict(GameState.to_dict()["land"]).override_failure_message("a zone with nothing done on it is not written").is_equal({"homestead": {"cleared": []}})


func test_buildings_and_their_kits_stay_on_his_own_land() -> void:
	GameState.add_item(&"well_kit", 1)
	GameState.add_item(&"coop_kit", 1)
	var field: AreaController = await _field()
	field.open_build()
	_choose(field, &"well_kit")
	field.build.point_at(Vector2i(2, 2))
	assert_str(field.build.why_not()).is_equal("A building wants your own land.")
	assert_bool(field.build.fits()).is_false()
	assert_str(field.hud.build_words()).is_equal(Buildings.OWN_LAND_WORDS)
	assert_bool(field.build.set_down()).is_false()
	assert_int(GameState.item_count(&"well_kit")).is_equal(1)
	assert_bool(GameState.set_down_kit(AREA, Vector2i(2, 2), &"well_kit")).override_failure_message("nor by the state's own call").is_false()
	assert_that(GameState.building_covering(AREA, Vector2i(2, 2))).is_equal(&"")
	assert_bool(GameState.land_of(AREA).is_untouched()).is_true()
	# No herd, no pasture: those read his own land only.
	assert_bool(GameState.has_pasture(&"coop")).is_false()
	assert_bool(GameState.homestead_rules().is_land(AREA)).is_false()


# --- What stands blocks at once ----------------------------------------------------

func test_a_wall_blocks_the_moment_it_is_set_and_frees_its_cell_the_moment_it_is_taken_up() -> void:
	GameState.add_item(&"clay_wall", 2)
	var field: AreaController = await _field()
	var beside: Vector2i = START + Vector2i.RIGHT
	assert_that(field.terrain.check_move(START, beside).kind).is_equal(MoveResult.Kind.WALK)
	field.open_build()
	assert_bool(_put(field, &"clay_wall", beside)).is_true()
	# At once: no frame has gone by.
	assert_bool(field.terrain.is_occupied(beside)).is_true()
	assert_that(field.terrain.check_move(START, beside).kind).is_equal(MoveResult.Kind.BLOCKED)
	assert_array(_heard).contains([&"set_down"])
	field.build.close()
	_walk(field, Vector2.RIGHT, 60)
	assert_that(field.player.motor.cell).override_failure_message("he walks into the wall and stops").is_equal(START)
	# It is a thing in the way, as a fence is, not a wall of the map: a blow reaches over it.
	assert_bool(field.terrain.stops_blow(beside, field.grid.height_at(START))).is_false()
	# And what flies passes over it (a bat, an arrow); what walks is stopped as he is.
	assert_that(field.terrain.check_flight(START, beside).kind).is_equal(MoveResult.Kind.WALK)
	assert_that(field.terrain.check_move(beside + Vector2i.RIGHT, beside).kind).override_failure_message("a slime from the other side").is_equal(MoveResult.Kind.BLOCKED)
	field.open_build()
	field.build.point_at(beside)
	assert_bool(field.build.take_up()).is_true()
	assert_bool(field.terrain.is_occupied(beside)).is_false()
	assert_str(field.hud.message_text()).is_equal("Taken up: Clay Wall.")
	field.build.close()
	_walk(field, Vector2.RIGHT, 60)
	assert_int(field.player.motor.cell.x).override_failure_message("he walks where the wall stood").is_greater(beside.x)


func test_walls_and_a_door_run_on_to_each_other_and_he_walks_through_the_door() -> void:
	for item: Array in [[&"clay_wall", 4], [&"plate_wall", 2], [&"plank_door", 1], [&"fence", 1], [&"gate", 1]]:
		GameState.add_item(item[0], item[1])
	var field: AreaController = await _field(Vector2i(3, 4))
	field.open_build()
	# A row north of him: clay, clay, a door, plate; and a fence and a gate past its ends.
	var row: Array = [[&"clay_wall", Vector2i(1, 3)], [&"clay_wall", Vector2i(2, 3)], [&"plank_door", Vector2i(3, 3)], [&"plate_wall", Vector2i(4, 3)],
		[&"fence", Vector2i(5, 3)], [&"plate_wall", Vector2i(4, 2)]]
	for thing: Array in row:
		assert_bool(_put(field, thing[0], thing[1])).override_failure_message(String(thing[0])).is_true()
	assert_int(field.placed.joined_at(Vector2i(1, 3))).is_equal(PlacedArt.EAST)
	assert_int(field.placed.joined_at(Vector2i(2, 3))).is_equal(PlacedArt.EAST | PlacedArt.WEST)
	assert_int(field.placed.joined_at(Vector2i(3, 3))).override_failure_message("the door joins the walls beside it").is_equal(PlacedArt.EAST | PlacedArt.WEST)
	assert_int(field.placed.joined_at(Vector2i(4, 3))).override_failure_message("a plate wall joins a door and a wall of its own, never a fence").is_equal(PlacedArt.WEST | PlacedArt.NORTH)
	assert_int(field.placed.joined_at(Vector2i(5, 3))).override_failure_message("a fence joins no wall").is_equal(0)
	assert_int(field.placed.joined_at(Vector2i(4, 2))).is_equal(PlacedArt.SOUTH)
	# What is drawn for each: a wall's block with its joins painted over it.
	assert_array(field.placed.pieces_at(Vector2i(1, 3))).is_equal([[&"clay_wall", false], [&"clay_wall_over_e", false]])
	assert_array(field.placed.pieces_at(Vector2i(2, 3))).is_equal([[&"clay_wall", false], [&"clay_wall_over_e", true], [&"clay_wall_over_e", false]])
	assert_array(field.placed.pieces_at(Vector2i(3, 3))).is_equal([[&"plank_door", false], [&"plank_door_over_e", true], [&"plank_door_over_e", false]])
	assert_array(field.placed.pieces_at(Vector2i(4, 3))).is_equal([[&"plate_wall", false], [&"plate_wall_over_e", true], [&"plate_wall_over_n", false]])
	assert_array(field.placed.pieces_at(Vector2i(4, 2))).is_equal([[&"plate_wall", false], [&"plate_wall_s", false]])
	assert_array(field.placed.pieces_at(Vector2i(5, 3))).is_equal([[&"fence", false]])
	# The door never blocks; the walls do.
	assert_bool(field.terrain.is_occupied(Vector2i(3, 3))).override_failure_message("a door lets him through").is_false()
	assert_bool(field.placed.blocks_at(Vector2i(3, 3))).is_false()
	for wall: Vector2i in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(4, 3), Vector2i(4, 2)]:
		assert_bool(field.terrain.is_occupied(wall)).is_true()
		assert_bool(field.placed.blocks_at(wall)).is_true()
	field.build.close()
	_walk(field, Vector2.UP, 60)
	assert_int(field.player.motor.cell.y).override_failure_message("through the door and on").is_less(3)
	assert_int(field.player.motor.cell.x).is_equal(3)
	# A door in a wall that runs north and south shows as that wall's gap.
	assert_array(PlacedArt.pieces(DataRegistry.get_item(&"plank_door"), 0, PlacedArt.NORTH | PlacedArt.SOUTH)).is_equal([[&"plank_door_ns", false]])
	assert_array(PlacedArt.pieces(DataRegistry.get_item(&"plank_door"), 0, 0)).is_equal([[&"plank_door", false]])
	assert_array(PlacedArt.pieces(DataRegistry.get_item(&"clay_wall"), 0, 0)).is_equal([[&"clay_wall", false]])
	assert_array(PlacedArt.pieces(DataRegistry.get_item(&"clay_wall"), 0, PlacedArt.NORTH | PlacedArt.EAST | PlacedArt.SOUTH | PlacedArt.WEST)).is_equal([
		[&"clay_wall", false], [&"clay_wall_over_e", true], [&"clay_wall_over_e", false], [&"clay_wall_over_n", false], [&"clay_wall_s", false]])


func test_dug_earth_is_built_on() -> void:
	GameState.add_item(&"clay_wall", 1)
	GameState.add_item(&"dirt_path", 1)
	var dug: Vector2i = Vector2i(2, 2)
	assert_bool(GameState.dig(AREA, dug)).is_true()
	assert_bool(GameState.dig(AREA, Vector2i(2, 3))).is_true()
	var field: AreaController = await _field()
	field.open_build()
	assert_bool(_put(field, &"clay_wall", dug)).override_failure_message("a wall on dug earth: %s" % field.build.why_not()).is_true()
	assert_bool(_put(field, &"dirt_path", Vector2i(2, 3))).override_failure_message("a path on dug earth").is_true()
	assert_bool(GameState.is_dug(AREA, dug)).override_failure_message("it stays dug under the wall").is_true()
	assert_bool(field.terrain.is_occupied(dug)).is_true()
	# What he sets down is drawn over the dug earth: lying things too.
	assert_int(field.placed.get_index()).override_failure_message("lying things over dug earth").is_greater(field.dug.get_index())
	# And a dug cell with something on it can't be dug again, nor the thing dug away.
	assert_bool(GameState.dig(AREA, dug)).is_false()
	assert_that(GameState.land_of(AREA).standing_at(dug)).is_equal(&"clay_wall")


func test_the_shovel_does_not_dig_under_what_he_has_set_down() -> void:
	GameState.add_item(&"clay_wall", 1)
	GameState.add_item(&"dirt_path", 1)
	GameState.add_item(&"shovel", 1)
	GameState.equip(&"shovel")
	var field: AreaController = await _field()
	var wall: Vector2i = START + Vector2i.UP
	var path: Vector2i = START + Vector2i.LEFT
	GameState.set_down(AREA, wall, &"clay_wall")
	GameState.set_down(AREA, path, &"dirt_path")
	var energy: float = GameState.energy
	field.player.face(Vector2.UP)
	field.use_item()
	assert_bool(GameState.is_dug(AREA, wall)).override_failure_message("a wall is not dug away").is_false()
	assert_str(field.hud.message_text()).is_equal(ToolUse.CLEAR_FIRST)
	_finish_stroke(field)
	field.player.face(Vector2.LEFT)
	field.use_item()
	assert_bool(GameState.is_dug(AREA, path)).override_failure_message("nor the ground under a path").is_false()
	assert_str(field.hud.message_text()).is_equal(ToolUse.CLEAR_FIRST)
	assert_float(GameState.energy).override_failure_message("a stroke refused costs nothing").is_equal(energy)
	# Taken up, the ground is dug like any other.
	assert_that(GameState.take_up(AREA, path, Placement.LYING)).is_equal(&"dirt_path")
	_finish_stroke(field)
	field.use_item()
	assert_bool(GameState.is_dug(AREA, path)).is_true()


func test_nothing_stands_on_a_pickup_a_drop_or_a_creature() -> void:
	GameState.add_item(&"clay_wall", 3)
	GameState.add_item(&"dirt_path", 1)
	GameState.add_item(&"stone", 5)
	# Something dropped from the pack lies on a zone cell.
	var dropped: Vector2i = Vector2i(2, 2)
	assert_int(GameState.drop_item(&"stone", AREA, dropped)).is_equal(5)
	var field: AreaController = await _field()
	field.open_build()
	_choose(field, &"clay_wall")
	field.build.point_at(dropped)
	assert_str(field.build.why_not()).override_failure_message("it would be shut in under the wall").is_equal(Placement.TAKEN_WORDS)
	_choose(field, &"dirt_path")
	assert_str(field.build.why_not()).override_failure_message("a path may lie under it").is_equal("")
	# A monster of the map, walked onto a zone cell: nothing is stood on it.
	var monster: Enemy = null
	for child: Node in field.interactables.get_children():
		if child is Enemy and (child as Enemy).visible:
			monster = child
			break
	assert_object(monster).override_failure_message("the south field has a monster by day").is_not_null()
	var at: Vector2i = Vector2i(4, 3)
	monster.position = GridBody.cell_center(at) - Vector2(8, 8)
	_choose(field, &"clay_wall")
	field.build.point_at(at)
	assert_bool(field.build.someone_at(at)).is_true()
	assert_str(field.build.why_not()).is_equal(Placement.SOMEONE_WORDS)
	assert_bool(field.build.set_down()).is_false()
	assert_int(GameState.item_count(&"clay_wall")).is_equal(3)
	# One that lies low by day is no one to see: the cell does not say "someone" with nobody
	# there. (Each lies outside every zone, so none is ever built over.)
	var hidden: Enemy = null
	for child: Node in field.interactables.get_children():
		if child is Enemy and (child as Enemy).lying_low:
			hidden = child
			break
	assert_object(hidden).override_failure_message("the south field has a monster that waits for night").is_not_null()
	assert_bool(hidden.visible).is_false()
	var empty: Vector2i = Vector2i(5, 3)
	assert_bool(field.build.someone_at(empty)).is_false()
	hidden.position = GridBody.cell_center(empty) - Vector2(8, 8)
	assert_bool(field.build.someone_at(empty)).override_failure_message("not seen, not someone").is_false()
	hidden.show()
	assert_bool(field.build.someone_at(empty)).override_failure_message("risen, it is").is_true()


func test_nothing_is_set_down_where_a_thing_of_the_map_stands() -> void:
	# A heap to search, a sign, a dead lamp post: each fills its cell and is not his to move.
	# The zone leaves them out already; build mode says why in the map's own words.
	GameState.add_item(&"clay_wall", 1)
	GameState.add_item(&"dirt_path", 1)
	var field: AreaController = await _field()
	var things: Array[Vector2i] = []
	for y: int in field.grid.size.y:
		for x: int in field.grid.size.x:
			var at: Vector2i = Vector2i(x, y)
			if field.terrain.is_occupied(at) and not field.grid.is_solid(at) and field.debris_at(at) == null and field.build.stands_at(at):
				things.append(at)
	assert_int(things.size()).override_failure_message("the south field has things standing that are the map's").is_greater(3)
	for at: Vector2i in things:
		assert_bool(field.zone.has(at)).override_failure_message("%s: the zone leaves it out" % at).is_false()
		for id: StringName in [&"clay_wall", &"dirt_path"]:
			assert_str(Placement.why_not(DataRegistry.get_item(id), field.build.site_at(at))).override_failure_message(
				"%s at %s" % [id, at]).is_equal(Placement.NO_GROUND_WORDS)
	# What he clears first is not such a thing: it says so.
	assert_bool(field.build.stands_at(RUBBLE)).is_false()
	assert_str(Placement.why_not(DataRegistry.get_item(&"clay_wall"), field.build.site_at(RUBBLE))).is_equal(ToolUse.CLEAR_FIRST)


# --- The chest ---------------------------------------------------------------------

func test_a_field_chest_keeps_its_things_where_it_stands() -> void:
	GameState.add_item(&"field_chest", 2)
	GameState.add_item(&"stone", 30)
	GameState.add_item(&"scrap", 4)
	GameState.add_item(&"coin", 50)
	var field: AreaController = await _field()
	var at: Vector2i = START + Vector2i.UP
	field.open_build()
	assert_bool(_put(field, &"field_chest", at)).is_true()
	assert_bool(_put(field, &"field_chest", START + Vector2i.LEFT)).is_true()
	field.build.close()
	assert_object(field.placed.standing_node(at)).override_failure_message("a chest has a node: he faces it and uses it").is_not_null()
	assert_that(field.placed.standing_node(at).use()).is_equal(Placement.USE_STORE)
	assert_bool(field.terrain.is_occupied(at)).is_true()
	# Facing it, the prompt says so, and a right click opens the two lists.
	field.player.face(Vector2.UP)
	field._process(FRAME)
	assert_str(field.hud.prompt_text()).contains("Open the chest")
	assert_that(field.placed_use_in_front()).is_equal(Placement.USE_STORE)
	assert_bool(field.interact()).is_true()
	var menu: StoreMenu = field.hud.store_menu
	assert_bool(menu.is_open()).is_true()
	var key: StringName = GameState.chest_key(AREA, at)
	assert_that(key).is_equal(&"land/south_field/3,2")
	assert_that(menu.key).is_equal(key)
	assert_str(menu.heading()).override_failure_message("headed by its own name").is_equal("Field Chest")
	assert_str(GameState.chest_name(&"")).is_equal("Storage Chest")
	assert_str(GameState.chest_name(&"shed_a")).is_equal("Storage Chest")
	assert_int(GameState.store(key).slots).override_failure_message("twelve stacks").is_equal(12)
	assert_bool(field.is_in_menu()).override_failure_message("the clock stands while it is open").is_true()
	# Put in through the menu: the stone goes in.
	var stone_line: int = menu.entries(StoreMenu.PACK).map(func(entry: Dictionary) -> String: return str(entry["id"])).find("stone")
	assert_int(stone_line).is_greater_equal(0)
	menu.move_cursor(stone_line - menu.selected)
	assert_bool(menu.confirm()).is_true()
	assert_int(GameState.store(key).count_of("stone")).is_equal(30)
	assert_int(GameState.item_count(&"stone")).is_equal(0)
	menu.close()
	# It never holds coins, keys, quest things or kits: the chest's own rule.
	assert_str(GameState.store_put(&"coin", key)).is_equal(Store.NOT_KEPT_WORDS)
	GameState.add_item(&"well_kit", 1)
	assert_str(GameState.store_put(&"well_kit", key)).is_equal(Store.NOT_KEPT_WORDS)
	GameState.add_item(&"small_key", 1)
	assert_str(GameState.store_put(&"small_key", key)).is_equal(Store.NOT_KEPT_WORDS)
	# The other chest is another chest.
	var other: StringName = GameState.chest_key(AREA, START + Vector2i.LEFT)
	assert_str(GameState.store_put(&"scrap", other)).is_equal("")
	assert_int(GameState.store(other).count_of("scrap")).is_equal(4)
	assert_int(GameState.store(key).count_of("scrap")).is_equal(0)
	assert_int(GameState.store().used_slots()).override_failure_message("and neither is the chest at home").is_equal(0)
	# Through a save: by map and cell.
	assert_dict(GameState.to_dict()["land"][String(AREA)]["chests"]).is_equal({
		"3,2": [{"id": "stone", "count": 30}], "2,3": [{"id": "scrap", "count": 4}]})
	assert_int(field.save_here()).is_equal(OK)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_int(GameState.SAVE_VERSION).is_equal(7)
	assert_int(GameState.store(key).count_of("stone")).is_equal(30)
	assert_int(GameState.store(key).slots).is_equal(12)
	assert_int(GameState.store(other).count_of("scrap")).is_equal(4)
	field = await _field()
	assert_that(field.placed.stands_at(at)).is_equal(&"field_chest")
	assert_bool(field.terrain.is_occupied(at)).is_true()


func test_a_chest_with_things_in_it_is_neither_taken_up_nor_moved() -> void:
	GameState.add_item(&"field_chest", 1)
	GameState.add_item(&"stone", 10)
	var field: AreaController = await _field()
	var at: Vector2i = START + Vector2i.UP
	var key: StringName = GameState.chest_key(AREA, at)
	field.open_build()
	assert_bool(_put(field, &"field_chest", at)).is_true()
	assert_str(GameState.store_put(&"stone", key)).is_equal("")
	assert_bool(GameState.chest_holds(AREA, at)).is_true()
	# A right click in build mode: refused, and said.
	field.build.point_at(at)
	_heard.clear()
	assert_bool(field.build.take_up()).is_false()
	assert_str(field.hud.message_text()).is_equal("The chest still holds things. Empty it first.")
	assert_array(_heard).contains([&"nope"])
	assert_that(GameState.land_of(AREA).standing_at(at)).is_equal(&"field_chest")
	assert_str(GameState.why_not_take_up(AREA, at, Placement.STANDING)).is_equal(Placement.CHEST_HOLDS_WORDS)
	assert_that(GameState.take_up(AREA, at, Placement.STANDING)).is_equal(&"")
	# The hand doesn't lift it either, and the state refuses the move.
	_choose(field, BuildBar.HAND)
	assert_bool(field.build.set_down()).is_false()
	assert_dict(field.build.lifted).is_empty()
	assert_str(field.hud.message_text()).is_equal(Placement.CHEST_HOLDS_WORDS)
	assert_bool(GameState.move_placed(AREA, at, at + Vector2i.LEFT, Placement.STANDING)).is_false()
	assert_int(GameState.store(key).count_of("stone")).override_failure_message("nothing was lost").is_equal(10)
	# Emptied, it is taken up like anything else, and the save forgets it.
	assert_str(GameState.store_take(0, key)).is_equal("")
	assert_int(GameState.item_count(&"stone")).is_equal(10)
	assert_bool(GameState.chest_holds(AREA, at)).is_false()
	assert_bool(field.build.set_down()).override_failure_message("empty, the hand lifts it").is_true()
	assert_bool(not field.build.lifted.is_empty()).is_true()
	field.build.point_at(at + Vector2i.LEFT)
	assert_bool(field.build.set_down()).is_true()
	assert_that(GameState.land_of(AREA).standing_at(at + Vector2i.LEFT)).is_equal(&"field_chest")
	field.build.point_at(at + Vector2i.LEFT)
	assert_bool(field.build.take_up()).is_true()
	assert_int(GameState.item_count(&"field_chest")).is_equal(1)
	assert_bool((GameState.to_dict()["land"] as Dictionary).has(String(AREA))).override_failure_message("nothing is left of it in the save").is_false()


# --- The fire ----------------------------------------------------------------------

func test_a_watch_fire_boils_ditch_water_and_cooks_no_dish() -> void:
	GameState.add_item(&"watch_fire", 1)
	GameState.add_item(GameState.FLASK, 1)
	GameState.add_item(GameState.DITCH_WATER, 1)
	GameState.add_item(&"egg", 2)
	var field: AreaController = await _field()
	var at: Vector2i = START + Vector2i.UP
	field.open_build()
	assert_bool(_put(field, &"watch_fire", at)).is_true()
	field.build.close()
	field.player.face(Vector2.UP)
	field._process(FRAME)
	assert_str(field.hud.prompt_text()).contains("Use the fire")
	var cooking: int = int(GameState.skill_points.get(Skills.COOKING, 0))
	assert_bool(field.interact()).is_true()
	assert_str(field.hud.dialogue.shown_text()).is_equal("The fire burns low and steady. What will you boil?")
	var options: Array = Array(field.hud.dialogue.shown_options())
	assert_array(options).override_failure_message("boiling, and leaving: no dish").is_equal(["Sweet Water (1 Ditch Water)", Cooking.LEAVE_WORDS])
	_say(field, "Sweet Water (1 Ditch Water)")
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(0)
	assert_int(GameState.item_count(&"egg")).override_failure_message("the eggs are for the hearth at home").is_equal(2)
	assert_int(int(GameState.skill_points.get(Skills.COOKING, 0))).override_failure_message("boiling water is no practice").is_equal(cooking)
	_say(field, Cooking.MORE_WORDS)
	_say(field, "Sweet Water (1 Ditch Water)")
	assert_str(field.hud.dialogue.shown_text()).is_equal(Cooking.LACKING_WORDS)


func test_a_watch_fire_burns_at_every_hour_and_a_lamp_post_from_dusk() -> void:
	GameState.add_item(&"watch_fire", 1)
	GameState.add_item(&"lamp_post", 1)
	var field: AreaController = await _field()
	var fire_at: Vector2i = START + Vector2i.UP
	var lamp_at: Vector2i = START + Vector2i.LEFT
	field.open_build()
	assert_bool(_put(field, &"watch_fire", fire_at)).is_true()
	assert_bool(_put(field, &"lamp_post", lamp_at)).is_true()
	field.build.close()
	var fire: PlacedThing = field.placed.standing_node(fire_at)
	var lamp: PlacedThing = field.placed.standing_node(lamp_at)
	for hour: String in ["12:00", "07:00", "22:00", "03:00"]:
		GameState.set_time(float(GameState.day_clock().in_day(hour)) if hour != "03:00" else float(GameState.day_clock().in_day("01:30")))
		var night: bool = GameState.day_clock().lamps_lit(GameState.minute)
		assert_bool(fire.is_lit()).override_failure_message("the fire at %s" % hour).is_true()
		assert_bool(_glows_at(field, fire_at)).is_true()
		assert_bool(lamp.is_lit()).override_failure_message("the lamp at %s" % hour).is_equal(night)
		assert_bool(_glows_at(field, lamp_at)).is_equal(night)
	# Its light is a flame's and breathes as a torch's does; a lamp post's is steady.
	var glow: Dictionary = fire.glow_now()
	assert_that(glow["color"]).is_equal(Ambience.FIRE)
	assert_bool(bool(glow["flickers"])).is_true()
	assert_float(float(glow["radius"])).is_equal(30.0)
	assert_that(glow["at"]).is_equal(Vector2(fire_at) * 16.0 + Vector2(8, 9))
	GameState.set_time(float(GameState.day_clock().in_day("22:00")))
	assert_bool(bool(lamp.glow_now()["flickers"])).is_false()
	# Its picture is one frame: nothing about it moves but its light.
	assert_array(PlacedArt.pieces(DataRegistry.get_item(&"watch_fire"), 0, 0, true)).is_equal([[&"watch_fire", false]])
	assert_bool(fire.is_processing()).override_failure_message("a fire has nothing to step").is_false()
	# Taken up, its light is gone.
	field.open_build()
	field.build.point_at(fire_at)
	assert_bool(field.build.take_up()).is_true()
	assert_bool(_glows_at(field, fire_at)).is_false()


func test_twenty_fires_shine_and_the_engine_lights_stay_within_their_budget() -> void:
	GameState.add_item(&"watch_fire", 20)
	GameState.set_time(float(GameState.day_clock().in_day("22:00")))
	for index: int in TWENTY.size():
		assert_bool(GameState.set_down(AREA, TWENTY[index], &"watch_fire")).is_true()
	var field: AreaController = await _field()
	field._process(FRAME)
	await await_idle_frame()
	assert_int(field.placed.standing_nodes().size()).is_equal(20)
	var glows: int = 0
	for at: Vector2i in TWENTY:
		assert_bool(field.placed.standing_node(at).is_lit()).override_failure_message("the fire at %s burns" % at).is_true()
		if _glows_at(field, at):
			glows += 1
	assert_int(glows).override_failure_message("every fire is a glow the area knows").is_equal(20)
	assert_int(field.scene_lights().size()).override_failure_message("a pool and a glow each: more than the engine draws").is_greater(AreaLighting.MAX_LIGHTS)
	assert_int(field.lighting.lit_nodes().size()).override_failure_message("the engine's lights stay within the budget").is_less_equal(AreaLighting.MAX_LIGHTS)
	assert_int(field.lighting.lit_nodes().size()).is_greater(0)


# --- Nothing locks him in or out ---------------------------------------------------

func test_walled_into_one_cell_he_takes_a_wall_up_and_walks_out() -> void:
	GameState.add_item(&"clay_wall", 4)
	var field: AreaController = await _field()
	field.open_build()
	for side: Vector2i in SIDES:
		assert_bool(_put(field, &"clay_wall", START + side)).override_failure_message("a wall %s of him" % side).is_true()
	field.build.close()
	for side: Vector2i in SIDES:
		_walk(field, Vector2(side), 30)
		assert_that(field.player.motor.cell).override_failure_message("walled in: no way %s" % side).is_equal(START)
	# Build mode opens where he stands, whatever stands round him.
	assert_bool(field.open_build()).is_true()
	assert_bool(field.is_building()).is_true()
	field.build.point_at(START + Vector2i.UP)
	assert_bool(field.build.take_up()).is_true()
	assert_int(GameState.item_count(&"clay_wall")).is_equal(1)
	field.build.close()
	_walk(field, Vector2.UP, 40)
	assert_that(field.player.motor.cell).override_failure_message("and he walks out").is_not_equal(START)
	assert_int(field.player.motor.cell.y).is_less(START.y)


func test_walled_in_with_a_full_pack_the_hand_moves_a_wall() -> void:
	GameState.add_item(&"clay_wall", 4)
	var field: AreaController = await _field()
	field.open_build()
	for side: Vector2i in SIDES:
		assert_bool(_put(field, &"clay_wall", START + side)).is_true()
	# The pack takes no more walls: a right click is refused, and says why.
	GameState.add_item(&"clay_wall", Inventory.capacity(DataRegistry.get_item(&"clay_wall")))
	assert_bool(GameState.has_room_for(&"clay_wall")).is_false()
	field.build.point_at(START + Vector2i.UP)
	assert_bool(field.build.take_up()).is_false()
	assert_str(field.hud.message_text()).is_equal(Placement.NO_ROOM_WORDS % "Clay Wall")
	# The hand lifts it and sets it down a cell further off: nothing goes through the pack.
	_choose(field, BuildBar.HAND)
	assert_bool(field.build.set_down()).override_failure_message("the hand lifts the wall").is_true()
	assert_that(StringName(str(field.build.lifted.get("item", field.build.lifted.get("id", ""))))).is_equal(&"clay_wall")
	field.build.point_at(START + Vector2i(0, -2))
	assert_bool(field.build.set_down()).override_failure_message("and sets it down: %s" % field.build.why_not()).is_true()
	assert_bool(field.terrain.is_occupied(START + Vector2i.UP)).is_false()
	field.build.close()
	_walk(field, Vector2.UP, 20)
	assert_that(field.player.motor.cell).is_equal(START + Vector2i.UP)


func test_no_way_in_and_no_waking_puts_him_on_ground_that_can_be_built_on() -> void:
	for id: StringName in ZONE_MAPS:
		GameState.update_player(id, _zone_cell(id))
		var area: AreaController = _load(ZONE_MAPS[id])
		var entries: Array[Node] = area.get_node(^"Entries").get_children()
		assert_int(entries.size()).override_failure_message("%s has ways in" % id).is_greater(0)
		for entry: Node in entries:
			var cell: Vector2i = GridBody.cell_of((entry as Node2D).position)
			assert_bool(area.zone.has(cell)).override_failure_message("%s: he arrives by %s at %s, which is no zone cell" % [id, entry.name, cell]).is_false()
			assert_str(Placement.why_not(DataRegistry.get_item(&"clay_wall"), area.build.site_at(cell))).override_failure_message(
				"%s: nothing is built where he arrives by %s" % [id, entry.name]).is_not_equal("")
		# Every way out, and the cell before it, is no zone cell either.
		for child: Node in area.interactables.get_children():
			if child is AreaExit:
				for dy: int in (child as AreaExit).size.y:
					for dx: int in (child as AreaExit).size.x:
						var out: Vector2i = (child as AreaExit).cell() + Vector2i(dx, dy)
						assert_bool(area.zone.has(out)).override_failure_message("%s: the way out at %s" % [id, out]).is_false()
	# A collapse, and 02:00, wake him by his bed: a room, where nothing is built.
	assert_bool(GameState.has_land(&"home")).is_false()
	var home: AreaController = _load(HOME)
	assert_object(home.build).is_null()


func test_a_save_that_stands_him_inside_something_built_steps_him_out() -> void:
	# No play can do this (build mode never stands a thing where he is): the land is written
	# by hand, as a save from elsewhere might be.
	var land: Land = GameState.land_of(AREA)
	land.set_down(START, Placement.STANDING, &"clay_wall")
	var field: AreaController = await _field()
	assert_that(field.player.motor.cell).override_failure_message("he is not left inside the wall").is_not_equal(START)
	var away: Vector2i = (field.player.motor.cell - START).abs()
	assert_int(away.x + away.y).override_failure_message("on the nearest cell he can stand on").is_equal(1)
	assert_bool(field.terrain.is_occupied(field.player.motor.cell)).is_false()
	assert_bool(field.terrain.is_occupied(START)).override_failure_message("the wall stands as it did").is_true()
	# Walled round too, he is put past the walls.
	for side: Vector2i in SIDES:
		land.set_down(START + side, Placement.STANDING, &"clay_wall")
	field = await _field()
	var here: Vector2i = field.player.motor.cell
	assert_bool(field.terrain.is_occupied(here) or field.grid.is_solid(here)).is_false()
	away = (here - START).abs()
	assert_int(away.x + away.y).is_equal(2)
	# Beside a wall of the map or water, he is never put into it: a cell whose south is solid,
	# built on (by hand again: no zone cell touches one).
	var edge: Vector2i = Vector2i(-1, -1)
	for y: int in range(1, field.grid.size.y - 1):
		for x: int in range(1, field.grid.size.x - 1):
			var at: Vector2i = Vector2i(x, y)
			if edge.x < 0 and not field.grid.is_solid(at) and field.grid.is_solid(at + Vector2i.DOWN) and not field.terrain.is_occupied(at) \
					and not field.grid.is_solid(at + Vector2i.LEFT) and not field.terrain.is_occupied(at + Vector2i.LEFT):
				edge = at
	assert_bool(edge.x >= 0).override_failure_message("the south field has ground with something solid south of it").is_true()
	land.load_saved({})
	land.set_down(edge, Placement.STANDING, &"clay_wall")
	field = await _field(edge)
	here = field.player.motor.cell
	assert_that(here).is_not_equal(edge)
	assert_bool(field.grid.is_solid(here)).override_failure_message("not into the map's wall or the water at %s" % here).is_false()
	assert_bool(field.terrain.is_occupied(here)).is_false()
	away = (here - edge).abs()
	assert_int(away.x + away.y).is_equal(1)
	# A door in his cell is no wall: he stays where he is.
	GameState.land_of(AREA).load_saved({})
	GameState.land_of(AREA).set_down(START, Placement.STANDING, &"plank_door")
	field = await _field()
	assert_that(field.player.motor.cell).is_equal(START)


func test_monsters_and_what_comes_back_stand_off_the_zones() -> void:
	# Night monsters lie low by day where they will rise: none of those cells is a zone cell,
	# so none can be walled in before it rises; and nothing that comes back (old timber, a
	# branch, a stump, grass) stands on a cell that could be built on.
	var monsters: int = 0
	for id: StringName in ZONE_MAPS:
		GameState.update_player(id, _zone_cell(id))
		var area: AreaController = _load(ZONE_MAPS[id])
		for child: Node in area.interactables.get_children():
			if child is Enemy:
				monsters += 1
				var cell: Vector2i = GridBody.cell_of((child as Enemy).position + Vector2(8, 8))
				assert_bool(area.zone.has(cell)).override_failure_message("%s: the monster %s at %s stands off the zone" % [id, child.name, cell]).is_false()
			elif child is Breakable and not (child as Breakable).is_for_good():
				var at: Vector2i = (child as Breakable).cell()
				assert_bool(area.zone.has(at)).override_failure_message("%s: %s at %s comes back, and stands off the zone" % [id, (child as Breakable).breakable_id, at]).is_false()
				assert_str(Placement.why_not(DataRegistry.get_item(&"clay_wall"), area.build.site_at(at))).is_not_equal("")
	assert_int(monsters).override_failure_message("the three maps have monsters").is_greater(8)


func test_what_comes_back_never_comes_back_onto_what_he_built() -> void:
	# Old timber (back after four mornings) and a branch (back each morning) stand outside the
	# zones, so play can't build where they return. As a second lock, with something lying or
	# standing in such a cell (laid here by hand) the thing is left out as the map loads, and is
	# there again on the first visit after the cell is free.
	var field: AreaController = await _field()
	var cells: Dictionary[StringName, Vector2i] = {}
	for child: Node in field.interactables.get_children():
		if child is Breakable and not (child as Breakable).is_for_good() and not cells.has((child as Breakable).breakable_id):
			cells[(child as Breakable).breakable_id] = (child as Breakable).cell()
	assert_bool(cells.has(&"timber")).override_failure_message("the south field has old timber").is_true()
	assert_int(cells.size()).override_failure_message("and something that is back each morning").is_greater(1)
	var land: Land = GameState.land_of(AREA)
	var layers: Array[StringName] = [Placement.LYING, Placement.STANDING]
	var things: Array[StringName] = [&"dirt_path", &"clay_wall"]
	var turn: int = 0
	for id: StringName in cells:
		land.set_down(cells[id], layers[turn % 2], things[turn % 2])
		turn += 1
	field = await _field()
	for id: StringName in cells:
		assert_object(_breakable_at(field, cells[id])).override_failure_message("%s is not on what he built" % id).is_null()
	assert_bool(field.terrain.is_occupied(cells[&"timber"])).override_failure_message("a path's cell is free to walk").is_equal(
		land.standing_at(cells[&"timber"]) != &"")
	# Freed, each is back on the next visit.
	land.load_saved({})
	field = await _field()
	for id: StringName in cells:
		assert_object(_breakable_at(field, cells[id])).override_failure_message("%s is back" % id).is_not_null()
		assert_bool(field.terrain.is_occupied(cells[id])).is_true()


func _breakable_at(area: AreaController, cell: Vector2i) -> Breakable:
	for child: Node in area.interactables.get_children():
		if child is Breakable and not child.is_queued_for_deletion() and (child as Breakable).cell() == cell:
			return child
	return null


func test_saplings_grow_in_a_zone_as_on_his_land() -> void:
	GameState.add_item(&"oak_sapling", 1)
	var at: Vector2i = Vector2i(2, 2)
	assert_bool(GameState.set_down(AREA, at, &"oak_sapling")).is_true()
	for morning: int in 3:
		GameState.start_next_day()
	assert_int(GameState.land_of(AREA).age_at(at)).is_equal(3)
	var field: AreaController = await _field()
	assert_bool(field.placed.has_tree(at)).override_failure_message("three mornings: a sapling still").is_false()
	GameState.start_next_day()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	field = await _field()
	assert_bool(field.placed.has_tree(at)).override_failure_message("the fourth morning: a tree").is_true()
	assert_bool(field.scenery.by_cell.has(at)).is_true()
	assert_bool(field.terrain.is_occupied(at)).is_true()


# --- The limit, the tip and the help -----------------------------------------------

func test_a_map_holds_only_so_many_things_and_says_so() -> void:
	var most: int = GameState.most_things(AREA)
	assert_int(most).is_equal(GameState.zone_rules().most_things(AREA))
	assert_int(GameState.most_things(&"homestead")).override_failure_message("his own land has no limit, as ever").is_equal(0)
	assert_int(GameState.most_things(&"village")).is_equal(0)
	assert_bool(GameState.is_land_full(&"homestead")).is_false()
	assert_bool(GameState.is_land_full(AREA)).is_false()
	if most <= 0:
		return
	# Filled by the land's own call (no play sets down so many in a test's time).
	var land: Land = GameState.land_of(AREA)
	for index: int in most:
		land.set_down(Vector2i(index % 40, 30 + index / 40), Placement.LYING, &"dirt_path")
	assert_bool(GameState.is_land_full(AREA)).is_true()
	assert_bool(GameState.is_land_full(&"north_fields")).override_failure_message("a map's own count").is_false()
	GameState.add_item(&"clay_wall", 2)
	assert_bool(GameState.set_down(AREA, Vector2i(2, 2), &"clay_wall")).is_false()
	var field: AreaController = await _field()
	field.open_build()
	_choose(field, &"clay_wall")
	field.build.point_at(Vector2i(2, 2))
	assert_str(field.build.why_not()).is_equal("This ground holds all it can. Take something up first.")
	assert_bool(field.build.set_down()).is_false()
	assert_int(GameState.item_count(&"clay_wall")).is_equal(2)
	# One taken up makes room for one.
	land.take_up(Vector2i(0, 30), Placement.LYING)
	assert_bool(GameState.is_land_full(AREA)).is_false()
	assert_str(field.build.why_not()).is_equal("")
	assert_bool(field.build.set_down()).is_true()
	assert_bool(GameState.is_land_full(AREA)).is_true()
	# The hand still moves a thing on a full map: nothing is added.
	_choose(field, BuildBar.HAND)
	assert_bool(field.build.set_down()).override_failure_message("lifted").is_true()
	field.build.point_at(Vector2i(2, 3))
	assert_str(field.build.why_not()).override_failure_message("a move adds nothing").is_equal("")
	assert_bool(field.build.set_down()).is_true()


func test_the_tip_and_the_help_speak_of_building_in_the_wilds() -> void:
	var tips: Array[Dictionary] = DataRegistry.entries(&"tips")
	var tip: Dictionary = {}
	for entry: Dictionary in tips:
		if str(entry["id"]) == "the_camp":
			tip = entry
	assert_int(tips.size()).is_equal(19)
	assert_int(int(tip.get("order", 0))).override_failure_message("after the shovel's").is_equal(16)
	GameState.add_item(&"clay_wall", 1)
	var field: AreaController = await _field()
	var context: Dictionary = field.tip_context()
	assert_bool(Tips.holds(tip, context)).override_failure_message("in a zone map, carrying a thing to set down").is_true()
	for zone_map: StringName in GameState.zone_rules().areas():
		context["area"] = zone_map
		assert_bool(Tips.holds(tip, context)).override_failure_message("on every map with a zone: %s" % zone_map).is_true()
	assert_int(GameState.zone_rules().areas().size()).override_failure_message("the three countryside maps and the Ploughlands (N8)").is_equal(4)
	for elsewhere: StringName in [&"village", &"homestead", &"willowmere"]:
		context["area"] = elsewhere
		assert_bool(Tips.holds(tip, context)).override_failure_message("not in %s" % elsewhere).is_false()
	context["area"] = AREA
	context["carrying"] = []
	assert_bool(Tips.holds(tip, context)).override_failure_message("with nothing to set down it says nothing").is_false()
	assert_str(str(tip["words"])).contains("builds out here too")
	assert_int(Tips.lines_of(tip, {"build": "B"}).size()).override_failure_message("two lines, as every tip").is_equal(2)
	assert_str(Tips.lines_of(tip, {"build": "B"})[0]).is_equal("B builds out here too, on open ground:")
	var help: Dictionary = {}
	for page: Dictionary in DataRegistry.entries(&"help"):
		if str(page["id"]) == "building":
			help = page
	assert_str(str(help["text"])).contains("on your steading and in the wilds")
	assert_str(str(help["text"])).contains("a Watch Fire, which boils water")
	assert_str(str(help["text"])).contains("for your steading alone")


# --- Helpers -----------------------------------------------------------------------

## The south field with the hero at `at` (START unless given), a frame gone by so the view is
## the camera's.
func _field(at: Vector2i = START) -> AreaController:
	GameState.update_player(AREA, at)
	var field: AreaController = _load(SOUTH)
	await await_idle_frame()
	return field


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


## A free cell of `id`'s zone to stand him on, read from the scene's own mask.
func _zone_cell(id: StringName) -> Vector2i:
	var area: AreaController = _load(ZONE_MAPS[id])
	for cell: Vector2i in area.zone.cells():
		if not area.terrain.is_occupied(cell) and not area.grid.is_solid(cell):
			return cell
	return Vector2i.ZERO


## Open ground in view that the zone leaves out and that is no road.
func _kept_cell(area: AreaController) -> Vector2i:
	var view: Rect2i = area.build.view_cells()
	for y: int in range(view.position.y, view.end.y):
		for x: int in range(view.position.x, view.end.x):
			var at: Vector2i = Vector2i(x, y)
			var site: Dictionary = area.build.site_at(at)
			if site["ground"] and not site["road"] and not site["zone"] and not site["debris"] and not site["someone"] and not site["left"]:
				return at
	assert_bool(false).override_failure_message("there is kept ground in view").is_true()
	return Vector2i(-1, -1)


## A cell of the road in view.
func _road_cell(area: AreaController) -> Vector2i:
	var view: Rect2i = area.build.view_cells()
	for y: int in range(view.position.y, view.end.y):
		for x: int in range(view.position.x, view.end.x):
			var site: Dictionary = area.build.site_at(Vector2i(x, y))
			if site["ground"] and site["road"]:
				return Vector2i(x, y)
	assert_bool(false).override_failure_message("there is road in view").is_true()
	return Vector2i(-1, -1)


func _put(area: AreaController, item_id: StringName, at: Vector2i) -> bool:
	_choose(area, item_id)
	area.build.point_at(at)
	assert_that(area.build.cell).override_failure_message("%s is on screen" % at).is_equal(at)
	return area.build.set_down()


## Chooses `id` on the build bar (BuildBar.HAND, or a thing he carries), whichever slot it is in.
func _choose(area: AreaController, id: StringName) -> void:
	for step: int in area.build.entries().size():
		if area.build.chosen == id:
			break
		area.build.step(1)
	assert_that(area.build.chosen).override_failure_message("%s is on the bar" % id).is_equal(id)


func _walk(area: AreaController, direction: Vector2, frames: int) -> void:
	for frame: int in frames:
		area.player.motor.step(direction, FRAME)
	area.player.sync_from_motor()


func _finish_stroke(area: AreaController) -> void:
	for frame: int in 40:
		area.player.motor.step(Vector2.ZERO, FRAME)
	area.player.sync_from_motor()


## Whether the area shows a light in `cell` now.
func _glows_at(area: AreaController, cell: Vector2i) -> bool:
	var around: Rect2 = Rect2(Vector2(cell) * 16.0, Vector2(16, 16))
	for glow: Dictionary in area.glows_now():
		if around.has_point(glow["at"]):
			return true
	return false


func _say(area: AreaController, text: String) -> void:
	var box: DialogueBox = area.hud.dialogue
	var options: PackedStringArray = box.shown_options()
	var at: int = options.find(text)
	assert_int(at).override_failure_message("'%s' is among %s" % [text, options]).is_greater_equal(0)
	box.move_cursor(at - box.selected)
	box.confirm()


func _key(action: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


## The mouse moved to the middle of `cell`.
func _point(area: AreaController, cell: Vector2i) -> InputEventMouseMotion:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = area.build.get_global_transform_with_canvas() * GridBody.cell_center(cell)
	event.global_position = event.position
	return event


## A left click in the middle of `cell`.
func _click(area: AreaController, cell: Vector2i) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = area.get_global_transform_with_canvas() * GridBody.cell_center(cell)
	event.global_position = event.position
	return event


func _on_sound(id: StringName) -> void:
	_heard.append(id)


func _on_land_changed(area: StringName) -> void:
	_changed.append(area)


func _on_homestead_changed() -> void:
	_homestead_changes += 1
