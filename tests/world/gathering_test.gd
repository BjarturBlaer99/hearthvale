extends GdUnitTestSuite
## Gathering on the zone maps (the wasteland pivot, N6): dead scrub and thorn fall to the sword
## and rubble to the pickaxe, each cleared for good and kept in that map's own land; old timber
## falls to the axe and is back four mornings on; each leaves what it gives lying in its cell.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const SOUTH: String = "res://world/areas/south_field/south_field.tscn"
const NORTH: String = "res://world/areas/north_fields/north_fields.tscn"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const AREA: StringName = &"south_field"
const TEST_SLOT: int = 995
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]
const TIMBER: Vector2i = Vector2i(13, 3)

var _area: Node
var _changed: Array[StringName] = []
var _homestead_changes: int = 0


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.add_item(&"wooden_sword")
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT
	_changed.clear()
	_homestead_changes = 0
	EventBus.land_changed.connect(_on_land_changed)
	EventBus.homestead_changed.connect(_on_homestead_changed)


func after_test() -> void:
	EventBus.land_changed.disconnect(_on_land_changed)
	EventBus.homestead_changed.disconnect(_on_homestead_changed)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_old_timber_is_data_and_waits_four_days() -> void:
	var timber: Dictionary = DataRegistry.get_breakable(&"timber")
	assert_str(str(timber["name"])).is_equal("Old timber")
	assert_array(timber["breaks_on"]).contains_exactly_in_any_order(["axe", "bomb"])
	assert_int(int(timber["hits"])).is_equal(3)
	assert_int(BreakableReturns.days(timber)).override_failure_message("back four mornings on").is_equal(4)
	assert_bool(Breakable.FRAMES.has(StringName(str(timber["frames"]["whole"])))).is_true()
	for roll: float in [0.0, 0.5, 0.999]:
		var drop: Dictionary = DropTable.roll(timber["drops"], roll)
		assert_str(str(drop.get("item", ""))).is_equal("wood")
		assert_int(int(drop.get("count", 1))).is_equal(3)
	assert_bool(GreyboxTiles.BREAKABLE_MARKERS.has("timber")).is_true()
	assert_bool(GreyboxTiles.LAND_MARKER_KINDS.has("timber")).is_true()
	assert_int(GreyboxTiles.LAND_MARKER_KINDS.find("timber")).override_failure_message("a new marker goes at the end of its row").is_equal(GreyboxTiles.LAND_MARKER_KINDS.size() - 1)
	# The kinds the homestead's overgrowth is made of are as they were.
	for old: StringName in [&"weeds", &"bush", &"log", &"farm_stump"]:
		assert_str(str(DataRegistry.get_breakable(old)["returns"])).is_equal("never")
	for old: StringName in [&"branch", &"stump"]:
		assert_str(str(DataRegistry.get_breakable(old)["returns"])).is_equal("daily")
	assert_array(Array(DataRegistry.errors)).is_empty()


func test_the_sword_clears_dead_scrub_and_thorn_for_good() -> void:
	var field: AreaController = _load(SOUTH)
	var scrub: Breakable = _first(field, &"weeds")
	var thorn: Breakable = _first(field, &"bush")
	assert_bool(field.zone.has(scrub.cell()) and field.zone.has(thorn.cell())).is_true()
	assert_bool(field.terrain.is_occupied(scrub.cell())).override_failure_message("it fills its cell").is_true()
	_swing_at(field, scrub)
	assert_bool(scrub.broken).override_failure_message("dead scrub falls to one blow").is_true()
	assert_bool(field.terrain.is_occupied(scrub.cell())).is_false()
	assert_bool(GameState.is_debris_cleared(AREA, scrub.cell())).is_true()
	assert_array(_changed).override_failure_message("told once, as this map's").is_equal([AREA])
	assert_int(_homestead_changes).is_equal(0)
	assert_bool(GameState.homestead().is_cleared(scrub.cell())).override_failure_message("not kept on his own land").is_false()
	var drop: ItemDrop = scrub.dropped as ItemDrop
	assert_that(drop.item_id).is_equal(&"fibre")
	assert_int(drop.count).is_equal(1)
	_swing_at(field, thorn)
	assert_bool(thorn.broken).override_failure_message("thorn takes two").is_false()
	assert_bool(GameState.is_debris_cleared(AREA, thorn.cell())).is_false()
	_swing_at(field, thorn)
	assert_bool(thorn.broken).is_true()
	assert_int((thorn.dropped as ItemDrop).count).is_equal(2)
	assert_int(GameState.land_of(AREA).cleared_count()).is_equal(2)
	assert_int(field.debris().size()).is_equal(11)
	# Gone on the next visit, after five mornings, and through a save.
	var cells: Array[Vector2i] = [scrub.cell(), thorn.cell()]
	field = _load(SOUTH)
	_are_gone(field, cells, "on the next visit")
	for morning: int in 5:
		GameState.start_next_day()
	field = _load(SOUTH)
	_are_gone(field, cells, "five mornings on")
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	field = _load(SOUTH)
	_are_gone(field, cells, "through a save")
	assert_int(field.debris().size()).is_equal(11)
	# Another zone map has all of its own.
	var north: AreaController = _load(NORTH)
	assert_int(north.debris().size()).is_equal(13)
	# And a new game has them all back.
	GameState.new_game()
	field = _load(SOUTH)
	assert_int(field.debris().size()).is_equal(13)


func test_the_pickaxe_breaks_rubble_in_two_blows_for_two_stone() -> void:
	GameState.add_item(&"pickaxe")
	GameState.equip(&"pickaxe")
	var field: AreaController = _load(SOUTH)
	var rubble: Rock = null
	for thing: Node2D in field.debris():
		if thing is Rock:
			rubble = thing
			break
	assert_object(rubble).is_not_null()
	assert_that(rubble.kind).is_equal(&"rock")
	assert_int(rubble.blows_left).is_equal(2)
	assert_bool(field.zone.has(rubble.cell())).is_true()
	_face(field, rubble.cell())
	assert_object(field.rock_in_front()).is_same(rubble)
	assert_bool(field.use_item()).is_true()
	assert_bool(rubble.broken).is_false()
	_finish(field)
	assert_bool(field.use_hand()).override_failure_message("the left click is the pickaxe's at a rock").is_true()
	assert_bool(rubble.broken).is_true()
	_finish(field)
	assert_float(GameState.energy).is_equal(GameState.max_energy() - 4.0)
	assert_bool(field.terrain.is_occupied(rubble.cell())).is_false()
	assert_bool(GameState.is_debris_cleared(AREA, rubble.cell())).override_failure_message("gone for good").is_true()
	assert_bool(GameState.is_rock_broken(AREA, rubble.cell())).override_failure_message("not one of the mine's rocks, back tomorrow").is_false()
	assert_array(_changed).is_equal([AREA])
	var drop: ItemDrop = _drop_at(field, rubble.cell())
	assert_that(drop.item_id).is_equal(&"stone")
	assert_int(drop.count).override_failure_message("rubble gives two stone").is_equal(2)
	assert_int(GameState.item_count(&"stone")).override_failure_message("not in the pack until he walks onto it").is_equal(0)
	_put(field, rubble.cell())
	assert_int(field.collect_pickups()).is_equal(1)
	assert_int(GameState.item_count(&"stone")).is_equal(2)
	assert_int(int(GameState.skill_points.get(Skills.MINING, 0))).override_failure_message("rubble is no practice at mining").is_equal(0)
	# The next morning it is still gone.
	var cell: Vector2i = rubble.cell()
	GameState.start_next_day()
	field = _load(SOUTH)
	assert_object(field.debris_at(cell)).is_null()
	assert_bool(field.terrain.is_occupied(cell)).is_false()
	# His own land's rock still gives one stone: the zones' rubble is its own rule.
	assert_int(GameState.homestead_rules().count(&"rock")).is_equal(1)
	assert_int(GameState.zone_rules().rocks.count(&"rock")).is_equal(2)


func test_old_timber_falls_to_the_axe_and_is_back_four_mornings_on() -> void:
	GameState.add_item(&"axe")
	GameState.equip(&"axe")
	var field: AreaController = _load(SOUTH)
	var timber: Breakable = _timber_at(field, TIMBER)
	assert_object(timber).is_not_null()
	assert_bool(field.zone.has(TIMBER)).override_failure_message("what comes back stands outside the zone").is_false()
	assert_bool(timber.is_for_good()).is_false()
	assert_bool(field.debris().has(timber)).override_failure_message("it is not the land's to keep").is_false()
	assert_int(timber.hits_left).is_equal(3)
	assert_bool(field.terrain.is_occupied(TIMBER)).is_true()
	_face(field, TIMBER)
	for blow: int in 3:
		assert_bool(timber.broken).override_failure_message("blow %d" % blow).is_false()
		assert_bool(field.use_item()).is_true()
		_finish(field)
	assert_bool(timber.broken).override_failure_message("three strokes of the axe").is_true()
	assert_float(GameState.energy).is_equal(GameState.max_energy() - 1.5)
	assert_bool(field.terrain.is_occupied(TIMBER)).is_false()
	var drop: ItemDrop = timber.dropped as ItemDrop
	assert_that(drop.item_id).is_equal(&"wood")
	assert_int(drop.count).is_equal(3)
	assert_int(int(GameState.flags.get(&"cut/south_field/13,3", 0))).override_failure_message("the day it was cut is kept").is_equal(1)
	assert_bool(GameState.is_debris_cleared(AREA, TIMBER)).override_failure_message("it is not cleared for good").is_false()
	assert_array(_changed).is_empty()
	# Cut on day 1: gone that day and the three after, back on day 5.
	for day: int in [1, 2, 3, 4]:
		assert_int(GameState.day).is_equal(day)
		field = _load(SOUTH)
		assert_object(_timber_at(field, TIMBER)).override_failure_message("still gone on day %d" % day).is_null()
		assert_bool(field.terrain.is_occupied(TIMBER)).is_false()
		if day == 2:
			# A save in between keeps the day.
			assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
			GameState.clear()
			assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
		GameState.start_next_day()
	assert_int(GameState.day).is_equal(5)
	field = _load(SOUTH)
	var back: Breakable = _timber_at(field, TIMBER)
	assert_object(back).override_failure_message("back on day 5").is_not_null()
	assert_int(back.hits_left).is_equal(3)
	assert_bool(field.terrain.is_occupied(TIMBER)).is_true()


func test_the_sword_only_knocks_on_old_timber() -> void:
	var field: AreaController = _load(SOUTH)
	var timber: Breakable = _timber_at(field, TIMBER)
	for swing: int in 4:
		_swing_at(field, timber)
	assert_bool(timber.broken).is_false()
	assert_int(timber.hits_left).is_equal(3)


func test_the_homesteads_overgrowth_is_kept_as_it_was() -> void:
	# The homestead's own rules: a rock there gives one stone, and tells his land's signal.
	GameState.add_item(&"pickaxe")
	GameState.equip(&"pickaxe")
	var farm: AreaController = _load(FARM)
	assert_int(farm.debris().size()).is_equal(145)
	var rock: Rock = farm.debris_at(Vector2i(3, 4)) as Rock
	_face(farm, rock.cell())
	for blow: int in 2:
		assert_bool(farm.use_item()).is_true()
		_finish(farm)
	assert_bool(rock.broken).is_true()
	assert_int(_drop_at(farm, rock.cell()).count).is_equal(1)
	assert_int(_homestead_changes).is_equal(1)
	assert_array(_changed).is_empty()
	assert_bool(GameState.homestead().is_cleared(Vector2i(3, 4))).is_true()


func _are_gone(field: AreaController, cells: Array[Vector2i], when: String) -> void:
	for cell: Vector2i in cells:
		assert_object(field.debris_at(cell)).override_failure_message("%s is clear %s" % [cell, when]).is_null()
		assert_bool(field.terrain.is_occupied(cell)).override_failure_message("%s is free %s" % [cell, when]).is_false()
		assert_bool(GameState.is_debris_cleared(AREA, cell)).is_true()


func _first(field: AreaController, kind: StringName) -> Breakable:
	for thing: Node2D in field.debris():
		if thing is Breakable and (thing as Breakable).breakable_id == kind:
			return thing
	return null


func _timber_at(field: AreaController, cell: Vector2i) -> Breakable:
	for child: Node in field.interactables.get_children():
		if child is Breakable and (child as Breakable).breakable_id == &"timber" and (child as Breakable).cell() == cell and not (child as Breakable).broken:
			return child
	return null


## Stands the hero on a free cell beside `cell`, facing it.
func _face(field: AreaController, cell: Vector2i) -> void:
	for side: Vector2i in SIDES:
		var from: Vector2i = cell + side
		if field.grid.in_bounds(from) and not field.grid.is_solid(from) and not field.terrain.is_occupied(from) and field.grid.height_at(from) == field.grid.height_at(cell):
			field.player.motor.place(from)
			field.player.face(Vector2(-side))
			field.player.sync_from_motor()
			return
	fail("no free cell beside %s" % cell)


func _swing_at(field: AreaController, what: Node2D) -> void:
	_face(field, what.call(&"cell"))
	assert_bool(field.player.swing()).is_true()
	for i: int in 40:
		field.player.motor.step(Vector2.ZERO, FRAME)
		field.player.sync_from_motor()
		field.resolve_combat()


func _finish(field: AreaController) -> void:
	for i: int in 40:
		field.player.motor.step(Vector2.ZERO, FRAME)


func _put(field: AreaController, cell: Vector2i) -> void:
	field.player.motor.place(cell)
	field.player.sync_from_motor()


func _drop_at(field: AreaController, cell: Vector2i) -> ItemDrop:
	for child: Node in field.interactables.get_children():
		if child is ItemDrop and not (child as ItemDrop).taken and GridBody.cell_of(child.position + Vector2(8, 8)) == cell:
			return child
	return null


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _on_land_changed(area: StringName) -> void:
	_changed.append(area)


func _on_homestead_changed() -> void:
	_homestead_changes += 1
