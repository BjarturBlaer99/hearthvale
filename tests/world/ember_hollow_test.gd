extends GdUnitTestSuite
## The Ember Hollow (the lava cavern plan, step 1): floor 10 of the Old Quarry, below floor 9 by
## the day's ladder. Lava is a wall, as water is, with a rim of its own and a glow; the floor is
## dim and warm, not dark; a fall ends in the hall; the lift stops there once it is reached; and
## an older save finds floor 9's ladder down.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const HALL: String = "res://world/areas/quarry/quarry.tscn"
const TEN: StringName = &"quarry_10"
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## The cells the HUD's corner covers at a dungeon's size.
const UNDER_THE_HUD: Rect2i = Rect2i(0, 0, 5, 3)
const NUMBER: int = 20261201
const OLD_SAVES: String = "res://tests/fixtures/saves"
const TEST_SLOT: int = 958

var _area: Node
var _went: Array[String] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = NUMBER
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"iron_pickaxe")
	GameState.equip(&"iron_pickaxe")
	GameState.set_time(GameState.day_clock().in_day("12:00"))
	_went.clear()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


# --- The way down -------------------------------------------------------------------------

func test_floor_nine_has_a_ladder_down_to_the_ember_hollow() -> void:
	var rules: MineRules = GameState.mine_rules()
	assert_int(rules.floor_count()).is_equal(10)
	assert_that(rules.below(9)).is_equal(TEN)
	var nine: AreaController = _floor(9)
	var hidden: Vector2i = nine.ladder_cell()
	assert_bool(hidden == MineRolls.NO_CELL).override_failure_message("floor 9 is no longer the last").is_false()
	var rock: Rock = _rock_at(nine, hidden)
	assert_that(rock.kind).override_failure_message("never under ore").is_equal(MineRules.STONE)
	_face(nine, rock)
	# The Iron Pickaxe breaks a plain rock at a blow.
	assert_bool(nine.use_item()).is_true()
	_finish(nine)
	assert_bool(rock.broken).is_true()
	var ladder: LadderHole = nine.ladder()
	assert_object(ladder).is_not_null()
	assert_that(ladder.target_area).is_equal(TEN)
	assert_that(ladder.target_entry).is_equal(MineRules.ARRIVAL)
	var before: Vector2i = nine.player.motor.cell
	assert_str(Steps.walk_until_travel(nine, Vector2(hidden - before))).is_equal(WorldPaths.scene_for(TEN))
	assert_dict(GameState.player).is_equal({"area": "quarry_10", "entry": "ladder"})


func test_an_older_save_finds_floor_nines_ladder_down() -> void:
	for file: String in ["v6_a_yard_on_the_farm.json", "v6_buildings_before_animals.json"]:
		GameState.new_game()
		_write(TEST_SLOT, JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVES.path_join(file))))
		assert_int(SaveSystem.load_from_slot(TEST_SLOT)).override_failure_message(file).is_equal(OK)
		assert_int(GameState.SAVE_VERSION).override_failure_message("no new version").is_equal(6)
		var nine: AreaController = _floor(9)
		assert_bool(nine.ladder_cell() == MineRolls.NO_CELL).override_failure_message(file + ": a ladder down on floor 9").is_false()
		assert_that(_rock_at(nine, nine.ladder_cell()).kind).is_equal(MineRules.STONE)


# --- The place ----------------------------------------------------------------------------

func test_the_ember_hollow_is_a_floor_of_the_mine_lit_dim_and_warm() -> void:
	var ten: AreaController = _floor(10)
	var rules: MineRules = GameState.mine_rules()
	assert_that(ten.area_id).is_equal(TEN)
	assert_str(ten.area_name).is_equal("The Ember Hollow, Floor 10")
	assert_bool(ten.underground).is_true()
	assert_bool(ten.dark).override_failure_message("dim, not dark: no Lantern is needed").is_false()
	assert_that(ten.music).is_equal(&"mine")
	assert_that(ten.fall_area).is_equal(rules.hall)
	assert_that(ten.fall_entry).is_equal(MineRules.ARRIVAL)
	assert_that(ten.grid.size).override_failure_message("one screen").is_equal(Vector2i(20, 11))
	assert_bool(rules.is_last(10)).is_true()
	assert_that(ten.ladder_cell()).override_failure_message("the last floor: no ladder down").is_equal(MineRolls.NO_CELL)
	# Twelve rocks; today's ore is the floor's own: Ember Ore (step 2), gold and coal.
	assert_int(ten.rocks().size()).is_equal(12)
	var held: Dictionary = {}
	for rock: Rock in ten.rocks():
		if rock.kind != MineRules.STONE:
			held[rock.kind] = int(held.get(rock.kind, 0)) + 1
	assert_dict(held).is_equal(rules.ores_of(10))
	assert_dict(held).is_equal({&"ember_ore": 3, &"gold_ore": 2, &"coal": 1})
	# Two bats and two goblin archers, made stronger by the floor's own rules.
	var monsters: Dictionary = {}
	for enemy: Enemy in ten.enemies():
		monsters[enemy.enemy_id] = int(monsters.get(enemy.enemy_id, 0)) + 1
	assert_dict(monsters).is_equal({&"bat": 2, &"goblin_archer": 2})
	assert_bool(DungeonRules.new(DataRegistry.get_rules(DataRegistry.RULES_DUNGEON)).names(TEN)).override_failure_message("its monsters are a floor's").is_true()
	# Its light: the dungeon's dimness warmed toward red, and the lava's glow.
	assert_that(ten.lighting.ambient).is_equal(Ambience.OWN_AMBIENT[TEN])
	assert_bool(ten.lighting.is_dim()).is_true()
	assert_float(ten.lighting.ambient.r).override_failure_message("warmer than a dungeon").is_greater(AreaLighting.AMBIENT[Ambience.DUNGEON].r)


func test_he_arrives_by_the_ladder_up_in_a_basalt_wall() -> void:
	var ten: AreaController = _floor(10)
	var arrival: Vector2i = ten.player.motor.cell
	assert_that(arrival).is_equal(Vector2i(8, 1))
	assert_bool(UNDER_THE_HUD.has_point(arrival)).is_false()
	var up: AreaExit = ten.interactables.get_node(^"LadderUp")
	assert_that(up.cell()).is_equal(arrival + Vector2i.UP)
	assert_that(up.target_area).is_equal(&"quarry")
	assert_that(_tile(ten, up.cell())).is_equal(GreyboxTiles.coords("ladder_up_basalt"))
	assert_str(Steps.walk_until_travel(ten, Vector2.UP)).is_equal(HALL)
	assert_dict(GameState.player).is_equal({"area": "quarry", "entry": "ladder"})


func test_lava_is_a_wall_and_the_floor_and_crust_are_ground() -> void:
	var ten: AreaController = _floor(10)
	var lava: Array[Vector2i] = LavaGlow.lava_cells(ten.height_layer)
	assert_int(lava.size()).override_failure_message("two pools, a lake and a puddle").is_equal(45)
	for cell: Vector2i in lava:
		assert_bool(ten.grid.is_solid(cell)).override_failure_message("lava at %s is solid" % cell).is_true()
		assert_int(ten.grid.height_at(cell)).is_equal(0)
		assert_str(ten.ground_at(cell)).override_failure_message("lava is not water: no can is filled at it").is_equal("")
		assert_bool(ten.is_water_source(cell)).is_false()
	var floor_tile: Vector2i = GreyboxTiles.coords("basalt_floor")
	var crust_tile: Vector2i = GreyboxTiles.coords("crust")
	var crust: int = 0
	for cell: Vector2i in ten.height_layer.get_used_cells():
		var tile: Vector2i = _tile(ten, cell)
		if tile == floor_tile or tile == crust_tile:
			assert_bool(ten.grid.is_solid(cell)).override_failure_message("%s is ground" % cell).is_false()
		if tile == crust_tile:
			crust += 1
	assert_int(crust).is_equal(15)
	# A basalt wall shows its face wherever floor lies south of it, and only there.
	var wall: Vector2i = GreyboxTiles.coords("basalt_wall")
	var face: Vector2i = GreyboxTiles.coords("basalt_wall_face")
	for cell: Vector2i in ten.height_layer.get_used_cells():
		var tile: Vector2i = _tile(ten, cell)
		if tile != wall and tile != face:
			continue
		assert_bool(ten.grid.is_solid(cell)).is_true()
		var south: Vector2i = cell + Vector2i.DOWN
		var open_south: bool = ten.grid.in_bounds(south) and _tile(ten, south) != wall and _tile(ten, south) != face
		assert_that(tile).override_failure_message("%s: a face where floor lies south" % cell).is_equal(face if open_south else wall)


func test_every_rock_and_monster_can_be_reached_and_no_way_crosses_lava() -> void:
	var ten: AreaController = _floor(10)
	var lava: Array[Vector2i] = LavaGlow.lava_cells(ten.height_layer)
	var reach: Dictionary = _reach(ten, ten.player.motor.cell)
	for rock: Rock in ten.rocks():
		assert_bool(reach.has(rock.cell())).override_failure_message("the rock at %s can be reached" % rock.cell()).is_true()
		assert_bool(UNDER_THE_HUD.has_point(rock.cell())).is_false()
	for enemy: Enemy in ten.enemies():
		assert_bool(reach.has(GridBody.cell_of(enemy.position))).override_failure_message("%s can be reached" % enemy.name).is_true()
	for cell: Vector2i in lava:
		assert_bool(reach.has(cell)).override_failure_message("lava at %s is never walked" % cell).is_false()


func test_he_never_steps_onto_lava() -> void:
	var ten: AreaController = _floor(10)
	var lava: Array[Vector2i] = LavaGlow.lava_cells(ten.height_layer)
	# Beside each pool, walking into it, and sprinting into it.
	for start: Array in [[Vector2i(8, 4), Vector2.LEFT], [Vector2i(11, 7), Vector2.RIGHT], [Vector2i(17, 4), Vector2.UP], [Vector2i(3, 9), Vector2.LEFT], [Vector2i(13, 5), Vector2.DOWN]]:
		ten.player.motor.place(start[0])
		for i: int in 90:
			ten.player.motor.step(start[1], FRAME)
			assert_bool(lava.has(ten.player.motor.cell)).override_failure_message("from %s he stood on lava at %s" % [start[0], ten.player.motor.cell]).is_false()
		ten.player.motor.place(start[0])
		ten.player.motor.sprinting = true
		for i: int in 90:
			ten.player.motor.step(start[1], FRAME)
			assert_bool(lava.has(ten.player.motor.cell)).override_failure_message("sprinting from %s he stood on lava" % start[0]).is_false()
		ten.player.motor.sprinting = false


func test_lava_has_a_rim_and_no_water_surface() -> void:
	var ten: AreaController = _floor(10)
	var shading: HeightShading = ten.get_node(^"HeightShading")
	var rims: int = 0
	for edge: Array in shading.ground_edges():
		assert_that(edge[2]).override_failure_message("no bank, no fringe in the cavern").is_equal(HeightShading.RIM)
		assert_that(_tile(ten, edge[0])).is_equal(GreyboxTiles.coords(GreyboxTiles.LAVA))
		rims += 1
	assert_int(rims).override_failure_message("every edge of lava has its rim").is_greater(30)
	assert_bool(shading.ground_corners().size() > 0).is_true()
	assert_object(ten.water).override_failure_message("lava has no glints, foam or swell").is_null()
	assert_object(ten.reflections).is_null()


func test_the_lavas_glow_is_a_light_a_block_under_the_engines_cap() -> void:
	var ten: AreaController = _floor(10)
	var glows: Array = LavaGlow.glows(LavaGlow.lava_cells(ten.height_layer))
	assert_int(glows.size()).override_failure_message("one for each block of three by three that holds lava").is_equal(11)
	var lights: Array = ten.scene_lights()
	var lava_lights: int = 0
	for one: Dictionary in lights:
		if (one["color"] as Color).is_equal_approx(LavaGlow.COLOR):
			lava_lights += 1
			assert_that(one["kind"]).override_failure_message("a glow, no pool").is_equal(AreaLighting.GLOW)
			assert_bool(one["flickers"]).override_failure_message("steady").is_false()
	assert_int(lava_lights).is_equal(glows.size())
	assert_int(lights.size()).override_failure_message("the lava, and the hero's own pool").is_equal(glows.size() + 1)
	assert_int(lights.size()).is_less_equal(AreaLighting.MAX_LIGHTS)
	ten._process(FRAME)
	assert_int(ten.lighting.shown.size()).is_equal(lights.size())


# --- Leaving and coming back ----------------------------------------------------------------

func test_a_fall_in_the_ember_hollow_ends_in_the_hall() -> void:
	GameState.add_item(&"gold_ore", 3)
	var ten: AreaController = _floor(10)
	GameState.damage(GameState.health)
	for i: int in 70:
		ten._process(FRAME)
	assert_array(_went).is_equal([HALL])
	assert_dict(GameState.player).is_equal({"area": "quarry", "entry": "ladder"})
	assert_int(GameState.health).is_equal(GameState.max_health())
	assert_int(GameState.item_count(&"gold_ore")).is_equal(3)


func test_the_clock_runs_in_the_ember_hollow() -> void:
	var ten: AreaController = _floor(10)
	var before: float = GameState.minute
	for i: int in 600:
		ten._process(FRAME)
	assert_float(GameState.minute).is_greater(before)


func test_the_lift_stops_at_floor_ten_once_he_has_reached_it() -> void:
	GameState.set_flag(MineRules.lift_flag(4), true)
	GameState.set_flag(MineRules.lift_flag(7), true)
	assert_array(GameState.mine_rules().lift_floors()).is_equal([4, 7, 10])
	var hall: AreaController = _load(HALL)
	assert_bool(hall.talk_to(Steps.stand_before(hall, "Lift"))).is_true()
	assert_array(Array(hall.hud.dialogue.shown_options())).override_failure_message("not before he has been down").is_equal(["Floor 4", "Floor 7", MineRules.LIFT_STAY_WORDS])
	var ten: AreaController = _floor(10)
	assert_bool(GameState.get_flag(MineRules.lift_flag(10)) == true).is_true()
	assert_array(Array(ten.hud.notice_lines())).contains([AreaController.LIFT_OPEN_WORDS])
	hall = _load(HALL)
	assert_bool(hall.talk_to(Steps.stand_before(hall, "Lift"))).is_true()
	assert_array(Array(hall.hud.dialogue.shown_options())).is_equal(["Floor 4", "Floor 7", "Floor 10", MineRules.LIFT_STAY_WORDS])
	hall.hud.dialogue.move_cursor(2)
	hall.hud.dialogue.confirm()
	assert_array(_went).is_equal([WorldPaths.scene_for(TEN)])
	assert_dict(GameState.player).is_equal({"area": "quarry_10", "entry": "ladder"})


# --- Helpers ------------------------------------------------------------------------------

func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	(_area as AreaController).travel = func(to: String) -> void: _went.append(to)
	return _area


## Arrives on floor `number` by its ladder.
func _floor(number: int) -> AreaController:
	var area_id: StringName = GameState.mine_rules().area_of(number)
	GameState.go_to(area_id, MineRules.ARRIVAL)
	return _load(WorldPaths.scene_for(area_id))


func _tile(area: AreaController, cell: Vector2i) -> Vector2i:
	return area.height_layer.get_cell_atlas_coords(cell)


## The cells that can be walked to from `from`, by way of the rocks' cells (they can be broken).
func _reach(area: AreaController, from: Vector2i) -> Dictionary:
	var seen: Dictionary = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if seen.has(next) or not area.grid.in_bounds(next) or area.grid.is_solid(next):
				continue
			seen[next] = true
			queue.append(next)
	return seen


func _rock_at(area: AreaController, cell: Vector2i) -> Rock:
	for rock: Rock in area.rocks():
		if rock.cell() == cell:
			return rock
	fail("no rock at %s" % cell)
	return null


## Stands the hero beside `rock`, facing it, on open ground with nothing in it.
func _face(area: AreaController, rock: Rock) -> void:
	for side: Vector2i in SIDES:
		var at: Vector2i = rock.cell() + side
		if area.grid.in_bounds(at) and not area.grid.is_solid(at) and not area.terrain.is_occupied(at):
			area.player.motor.place(at)
			area.player.face(Vector2(-side))
			return
	fail("no open ground beside the rock at %s" % rock.cell())


## Lets a blow finish.
func _finish(area: AreaController) -> void:
	for i: int in 40:
		area.player.motor.step(Vector2.ZERO, FRAME)


func _write(slot: int, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.SAVE_DIR)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(slot), FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
