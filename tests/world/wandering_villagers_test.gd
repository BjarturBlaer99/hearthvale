extends GdUnitTestSuite
## Villagers who walk about (docs/progress/wandering-villagers-plan.md, W1): the five who stand
## out of doors walk about a patch round where they stand, a cell at a time, never onto a way
## out, a door or the cell before one, water or another height, and the cells they hold are the
## terrain's occupied ones; the three indoors stand still; one the hero stands by holds still,
## is talked to and turns to him; at 20:00 every cell they hold is freed, and in the morning they
## stand where the scene puts them.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const NORTH_FIELDS: String = "res://world/areas/north_fields/north_fields.tscn"
const WILLOWMERE: String = "res://world/areas/willowmere/willowmere.tscn"
const FRAME: float = 1.0 / 60.0
## Who walks, where the scene stands them, and how far.
const WALKERS: Dictionary = {
	VILLAGE: {"FarmerOda": [Vector2i(15, 31), 2], "Pip": [Vector2i(27, 24), 3], "GuardRolf": [Vector2i(35, 5), 3]},
	NORTH_FIELDS: {"ShepherdEdda": [Vector2i(25, 21), 3]},
	WILLOWMERE: {"OldHenrik": [Vector2i(18, 13), 2]},
}
const INDOORS: Dictionary = {
	"res://world/areas/elder_house/elder_house.tscn": "Bram",
	"res://world/areas/shop/shop.tscn": "Tilda",
	"res://world/areas/weaver_house/weaver_house.tscn": "Wenna",
}
const TEST_SLOT: int = 984

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	SaveSystem.current_slot = TEST_SLOT
	_at("10:00")


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	Audio.play_music(&"")
	GameState.clear()


func test_the_five_out_of_doors_walk_about_their_patch_and_never_onto_a_door_or_water() -> void:
	for path: String in WALKERS:
		var area: AreaController = _load(path)
		_hero_far_away(area)
		var moved: Dictionary = {}
		for node_name: String in WALKERS[path]:
			var villager: Villager = area.interactables.get_node(node_name) as Villager
			var home: Vector2i = WALKERS[path][node_name][0]
			var reach: int = WALKERS[path][node_name][1]
			assert_int(villager.reach).is_equal(reach)
			assert_bool(villager.wanders()).override_failure_message("%s walks about" % node_name).is_true()
			assert_that(villager.cell()).override_failure_message("%s starts where the scene stands them" % node_name).is_equal(home)
			var patch: Array[Vector2i] = villager.wander.cells()
			assert_int(patch.size()).override_failure_message("%s has somewhere to walk" % node_name).is_greater(3)
			for cell: Vector2i in patch:
				assert_bool(absi(cell.x - home.x) <= reach and absi(cell.y - home.y) <= reach).is_true()
				assert_bool(area.grid.is_solid(cell)).override_failure_message("%s's patch is solid at %s" % [node_name, cell]).is_false()
				assert_int(area.grid.height_at(cell)).is_equal(area.grid.height_at(home))
				for way: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					assert_object(area.exit_at(cell + way)).override_failure_message("%s's patch is by a way out at %s" % [node_name, cell]).is_null()
			moved[node_name] = {}
		for i: int in roundi(90.0 / FRAME):
			area.walk_villagers(FRAME)
			for node_name: String in WALKERS[path]:
				var villager: Villager = area.interactables.get_node(node_name) as Villager
				for held: Vector2i in villager.held_cells():
					assert_bool(villager.wander.cells().has(held)).is_true()
					assert_bool(area.terrain.is_occupied(held)).override_failure_message("%s's cell %s is held" % [node_name, held]).is_true()
				(moved[node_name] as Dictionary)[villager.cell()] = true
		for node_name: String in WALKERS[path]:
			assert_int((moved[node_name] as Dictionary).size()).override_failure_message("%s got about" % node_name).is_greater(1)
			var villager: Villager = area.interactables.get_node(node_name) as Villager
			var home: Vector2i = WALKERS[path][node_name][0]
			if not villager.held_cells().has(home):
				assert_bool(area.terrain.is_occupied(home)).override_failure_message("%s's first cell is freed" % node_name).is_false()


func test_the_three_indoors_stand_still() -> void:
	for path: String in INDOORS:
		var area: AreaController = _load(path)
		var villager: Villager = area.interactables.get_node(INDOORS[path]) as Villager
		var cell: Vector2i = villager.cell()
		assert_bool(villager.wanders()).is_false()
		for i: int in roundi(30.0 / FRAME):
			area.walk_villagers(FRAME)
		assert_that(villager.cell()).is_equal(cell)
		assert_that(villager.position).is_equal(Vector2(cell * 16))


func test_by_the_hero_they_hold_still_are_talked_to_and_turn_to_him() -> void:
	var village: AreaController = _load(VILLAGE)
	var pip: Villager = village.interactables.get_node("Pip") as Villager
	village.player.motor.place(pip.cell() + Vector2i.LEFT)
	village.player.face(Vector2.RIGHT)
	for i: int in roundi(30.0 / FRAME):
		village.walk_villagers(FRAME)
	assert_that(pip.cell()).override_failure_message("Pip waits by the hero").is_equal(Vector2i(27, 24))
	assert_object(village.talkable_in_front()).is_same(pip)
	assert_bool(village.interact()).is_true()
	assert_bool(village.is_talking()).is_true()
	assert_that(pip.wander.facing).override_failure_message("Pip turns to the hero").is_equal(Vector2i.LEFT)


func test_stepping_they_are_found_in_both_cells_and_go_home_from_either_at_eight() -> void:
	var village: AreaController = _load(VILLAGE)
	_hero_far_away(village)
	var pip: Villager = village.interactables.get_node("Pip") as Villager
	var frames: int = 0
	while not pip.wander.is_walking() and frames < roundi(60.0 / FRAME):
		village.walk_villagers(FRAME)
		frames += 1
	village.walk_villagers(FRAME)
	assert_bool(pip.wander.is_walking()).is_true()
	var held: Array[Vector2i] = pip.held_cells()
	assert_int(held.size()).is_equal(2)
	for cell: Vector2i in held:
		assert_bool(pip.covers(cell)).is_true()
		assert_bool(village.terrain.is_occupied(cell)).is_true()
	_at("20:00")
	assert_bool(pip.present).is_false()
	for cell: Vector2i in held:
		assert_bool(village.terrain.is_occupied(cell)).override_failure_message("%s is freed" % cell).is_false()
	GameState.start_next_day()
	_at("06:01")
	assert_bool(pip.present).is_true()
	assert_that(pip.cell()).override_failure_message("back where the scene stands him").is_equal(Vector2i(27, 24))
	assert_bool(village.terrain.is_occupied(pip.cell())).is_true()
	for cell: Vector2i in held:
		if cell != pip.cell():
			assert_bool(village.terrain.is_occupied(cell)).is_false()


func test_they_hold_still_in_a_conversation() -> void:
	var village: AreaController = _load(VILLAGE)
	_hero_far_away(village)
	var rolf: Villager = village.interactables.get_node("GuardRolf") as Villager
	Steps.stand_before(village, "Pip")
	assert_bool(village.interact()).is_true()
	var cell: Vector2i = rolf.cell()
	for i: int in roundi(30.0 / FRAME):
		village.walk_villagers(FRAME)
	assert_that(rolf.cell()).override_failure_message("Rolf stands while the hero talks").is_equal(cell)
	assert_bool(rolf.wander.is_walking()).is_false()


func test_walking_they_show_their_walk_and_standing_they_face_the_way_they_turned() -> void:
	# Facing the viewer and standing: the front picture, breathing and blinking as before.
	assert_that(Villager.walk_frame_of(&"pip", Vector2i.DOWN, false, 0.0)).is_equal(Vector2i(-1, 0))
	# Walking down, a frame of the walk each sixth of two cells, round and round.
	var first: int = Villager.WALK_FRAMES[&"pip_down_1"]
	assert_that(Villager.walk_frame_of(&"pip", Vector2i.DOWN, true, 0.0)).is_equal(Vector2i(first, 0))
	assert_that(Villager.walk_frame_of(&"pip", Vector2i.DOWN, true, Villager.STRIDE * 2.5)).is_equal(Vector2i(first + 2, 0))
	assert_that(Villager.walk_frame_of(&"pip", Vector2i.DOWN, true, 32.0)).is_equal(Vector2i(first, 0))
	# Up, and to either side (facing right is facing left mirrored).
	assert_that(Villager.walk_frame_of(&"oda", Vector2i.UP, true, 0.0)).is_equal(Vector2i(Villager.WALK_FRAMES[&"oda_up_1"], 0))
	assert_that(Villager.walk_frame_of(&"rolf", Vector2i.LEFT, true, 0.0)).is_equal(Vector2i(Villager.WALK_FRAMES[&"rolf_side_1"], 0))
	assert_that(Villager.walk_frame_of(&"rolf", Vector2i.RIGHT, true, 0.0)).is_equal(Vector2i(Villager.WALK_FRAMES[&"rolf_side_1"], 1))
	assert_that(Villager.walk_frame_of(&"edda", Vector2i.UP, false, 50.0)).is_equal(Vector2i(Villager.WALK_FRAMES[&"edda_up"], 0))
	assert_that(Villager.walk_frame_of(&"henrik", Vector2i.RIGHT, false, 0.0)).is_equal(Vector2i(Villager.WALK_FRAMES[&"henrik_side"], 1))
	# The indoor three have no walking pictures (and never walk).
	assert_that(Villager.walk_frame_of(&"bram", Vector2i.LEFT, true, 0.0)).is_equal(Vector2i(-1, 0))
	# In the village: Pip turned to the hero beside him stands facing him.
	var village: AreaController = _load(VILLAGE)
	var pip: Villager = village.interactables.get_node("Pip") as Villager
	village.player.motor.place(pip.cell() + Vector2i.RIGHT)
	village.player.face(Vector2.LEFT)
	assert_bool(village.interact()).is_true()
	assert_that(pip.walk_frame()).is_equal(Vector2i(Villager.WALK_FRAMES[&"pip_side"], 1))


## Puts the hero on open ground far from every villager, so none of them holds still for him.
func _hero_far_away(area: AreaController) -> void:
	for y: int in area.grid.size.y:
		for x: int in area.grid.size.x:
			var cell: Vector2i = Vector2i(x, y)
			if area.grid.is_solid(cell) or area.terrain.is_occupied(cell) or area.exit_at(cell) != null:
				continue
			var far: bool = true
			for villager: Villager in area.villagers():
				if absi(villager.cell().x - x) <= 8 and absi(villager.cell().y - y) <= 8:
					far = false
			if far:
				area.player.motor.place(cell)
				return
	fail("no open ground far from the villagers")


func _at(time: String) -> void:
	GameState.set_time(float(GameState.day_clock().in_day(time)))


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
