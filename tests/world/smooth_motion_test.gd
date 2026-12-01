extends GdUnitTestSuite
## Smooth motion on fast screens (the polish plan's step C, P8): physics interpolation is on, so
## what moves in the physics step is drawn between its last two places. Every teleport tells the
## engine (JumpWatch), so the hero, a monster, a light or the camera is drawn where it was put on
## the very next picture, never slid there: arriving, a respawn, a fall into a pit and the climb
## out, a monster sent home, a new room. Walking and a knock-back are steps, not jumps. What moves
## every frame rather than in the physics step (critters, animals, walking villagers, push blocks,
## the mist) is left out of the interpolation.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const WOOD: String = "res://world/areas/old_wood/old_wood.tscn"
const FRAME: float = 1.0 / 60.0

var _area: AreaController


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_physics_interpolation_is_on() -> void:
	assert_bool(ProjectSettings.get_setting("physics/common/physics_interpolation")).is_true()
	assert_bool(get_tree().physics_interpolation).is_true()
	# Godot's advice with interpolation: no jitter fix (it would move steps between pictures).
	assert_float(float(ProjectSettings.get_setting("physics/common/physics_jitter_fix"))).is_equal(0.0)
	var village: AreaController = _load(VILLAGE)
	assert_bool(village.player.is_physics_interpolated_and_enabled()).is_true()


func test_what_moves_every_frame_is_left_out() -> void:
	var village: AreaController = _load(VILLAGE)
	var walkers: Array[Villager] = village.villagers().filter(func(one: Villager) -> bool: return one.wanders())
	assert_bool(walkers.is_empty()).override_failure_message("the village has villagers who walk").is_false()
	for villager: Villager in walkers:
		assert_bool(villager.is_physics_interpolated()).override_failure_message(villager.name).is_false()
	var critters: Array = village.interactables.get_children().filter(func(one: Node) -> bool: return one is Critter)
	assert_bool(critters.is_empty()).override_failure_message("the village has critters").is_false()
	for critter: Critter in critters:
		assert_bool(critter.is_physics_interpolated()).override_failure_message(critter.name).is_false()
	for made: Node in [Animal.new(), Mist.new()]:
		assert_int(made.physics_interpolation_mode).override_failure_message(str(made.get_script().get_global_name())) \
			.is_equal(Node.PHYSICS_INTERPOLATION_MODE_OFF)
		made.free()
	# A push block says so as it is readied.
	var block: PushBlock = PushBlock.new()
	village.add_child(block)
	assert_bool(block.is_physics_interpolated()).override_failure_message("PushBlock").is_false()
	block.free()


func test_arriving_he_is_drawn_where_he_stands() -> void:
	var village: AreaController = _load(VILLAGE)
	assert_int(village.player.interpolation_resets()).is_greater_equal(1)
	var first: Transform2D = await _picture()
	assert_that(await _settled()).is_equal(first)


func test_a_respawn_draws_him_at_the_entrance_at_once() -> void:
	var village: AreaController = _load(VILLAGE)
	await _put(village, village._entrance_cell + Vector2i(0, -12))
	var away: Transform2D = await _settled()
	var before: int = village.player.interpolation_resets()
	village.respawn()
	assert_int(village.player.interpolation_resets()).is_greater(before)
	var first: Transform2D = await _picture()
	assert_that(first).override_failure_message("the camera moved back to the entrance").is_not_equal(away)
	assert_that(await _settled()).override_failure_message("the first picture is already where he stands").is_equal(first)


func test_a_pit_and_the_climb_out_are_jumps() -> void:
	var village: AreaController = _load(VILLAGE)
	var before: int = village.player.interpolation_resets()
	village.fall_into_pit()
	assert_int(village.player.interpolation_resets()).override_failure_message("into the pit's middle").is_equal(before + 1)
	village._safe_cell = village._entrance_cell + Vector2i(0, -12)
	village._climb_out()
	assert_int(village.player.interpolation_resets()).override_failure_message("out at the last safe cell").is_equal(before + 2)
	var first: Transform2D = await _picture()
	assert_that(await _settled()).is_equal(first)


func test_walking_and_a_knock_back_are_steps_not_jumps() -> void:
	var village: AreaController = _load(VILLAGE)
	var before: int = village.player.interpolation_resets()
	var from: Vector2 = village.player.motor.position
	for i: int in 30:
		village.player.motor.step(Vector2.DOWN, FRAME)
		village.player.sync_from_motor()
	assert_bool(village.player.motor.position != from).override_failure_message("he walked").is_true()
	assert_bool(village.player.motor.take_hit(Vector2.UP * 12.0)).is_true()
	for i: int in 20:
		village.player.motor.step(Vector2.ZERO, FRAME)
		village.player.sync_from_motor()
	assert_int(village.player.interpolation_resets()).is_equal(before)


func test_every_place_of_the_motor_is_a_jump() -> void:
	var village: AreaController = _load(VILLAGE)
	for i: int in 3:
		var before: int = village.player.interpolation_resets()
		village.player.motor.place(village._entrance_cell + Vector2i(i, -4 * (i + 1)))
		village.player.sync_from_motor()
		assert_int(village.player.interpolation_resets()).is_equal(before + 1)
		# Drawing him again where he already is tells nothing more.
		village.player.sync_from_motor()
		assert_int(village.player.interpolation_resets()).is_equal(before + 1)
		var first: Transform2D = await _picture()
		assert_that(await _settled()).is_equal(first)


func test_a_new_room_is_a_cut_for_the_camera() -> void:
	var village: AreaController = _load(VILLAGE)
	await _settled()
	var limits: Rect2i = village.player.camera_limits()
	# A room in the area's far corner from where he stands.
	village.player.set_camera_bounds(Rect2i(limits.end - Vector2i(640, 360), Vector2i(640, 360)))
	var first: Transform2D = await _picture()
	assert_that(await _settled()).is_equal(first)


func test_a_monster_sent_home_is_drawn_there_at_once() -> void:
	var wood: AreaController = _load(WOOD)
	var monsters: Array[Enemy] = wood.enemies().filter(func(one: Enemy) -> bool: return one.body != null)
	assert_bool(monsters.is_empty()).override_failure_message("the Old Wood has monsters").is_false()
	var monster: Enemy = monsters[0]
	monster.step(FRAME)
	var before: int = monster.jumps.resets
	monster.body.place(monster.body.cell + Vector2i(0, 3))
	monster.step(FRAME)
	assert_int(monster.jumps.resets).is_equal(before + 1)
	assert_that(monster.position).is_equal(monster.body.position)
	for i: int in 10:
		monster.step(FRAME)
	assert_int(monster.jumps.resets).override_failure_message("its steps after are steps").is_equal(before + 1)


func test_a_light_or_a_mirror_moved_far_is_drawn_there_at_once() -> void:
	var watch: JumpWatch = JumpWatch.new()
	var light: PointLight2D = auto_free(PointLight2D.new())
	add_child(light)
	assert_bool(watch.move(light, Vector2(2.0, 1.0))).override_failure_message("a step").is_false()
	assert_bool(watch.move(light, Vector2(200.0, 1.0))).override_failure_message("a jump").is_true()
	assert_that(light.position).is_equal(Vector2(200.0, 1.0))
	assert_int(watch.resets).is_equal(1)
	assert_bool(watch.move(light, Vector2(200.0 - JumpWatch.JUMP, 1.0))).override_failure_message("a cell is a step").is_false()


## The camera's picture of the world on the next frame (the viewport's canvas transform).
func _picture() -> Transform2D:
	await await_idle_frame()
	return get_tree().root.canvas_transform


## The camera's picture once a few physics steps have passed with him standing still.
func _settled() -> Transform2D:
	for i: int in 6:
		await get_tree().physics_frame
	return await _picture()


func _put(area: AreaController, cell: Vector2i) -> void:
	area.player.motor.place(cell)
	area.player.sync_from_motor()
	await _settled()


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
