extends GdUnitTestSuite
## The Cragboar on floor 5 of the Old Quarry (the quarry charger plan). Since step 3 one stands on
## each of floors 4 to 6 in the slime's place; the test takes the floor's monsters out (its own
## Cragboar too) and puts one where it wants it.
## A rush into a rock dazes it and the rock stands whole; a sword blow clinks off its hide
## outside a daze and lands inside one; its touch takes a heart while it rushes and nothing
## while it is dazed; a rush taken on the raised Wooden Shield dazes it and costs no hearts;
## beaten, it leaves its drop in its cell and Combat gains a point. Its three sounds are heard.

const FLOOR: String = "res://world/areas/quarry_5/quarry_5.tscn"
const FRAME: float = 1.0 / 60.0
## Floor 5's own monsters, taken out so only the Cragboar acts.
const FLOOR_MONSTERS: Array[String] = ["BatA", "BatB", "ArcherA", "Cragboar"]
## A rock on the middle row, and the open row either side of it.
const ROCK_CELL: Vector2i = Vector2i(9, 6)
const KEYS: Array[StringName] = [&"block", &"attack", &"move_left", &"move_right", &"move_up", &"move_down"]

var _area: Node
var _heard: Array[StringName] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 1
	GameState.add_item(&"wooden_sword")
	GameState.set_flag(&"took_wooden_sword", true)
	_heard.clear()
	EventBus.sound.connect(_on_sound)


func after_test() -> void:
	for key: StringName in KEYS:
		Input.action_release(key)
	EventBus.sound.disconnect(_on_sound)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_the_cragboar_is_data_and_stands_on_floors_4_to_6() -> void:
	var data: Dictionary = DataRegistry.get_enemy(&"cragboar")
	assert_str(str(data["name"])).is_equal("Ram Engine")
	assert_str(str(data["behaviour"])).is_equal("charger")
	assert_int(int(data["health"])).is_equal(6)
	assert_float(float(data["speed"])).is_equal(26.0)
	assert_float(float(data["sight"])).is_equal(96.0)
	assert_int(int(data["contact_damage"])).override_failure_message("one heart").is_equal(2)
	assert_float(float(data["knockback"])).is_equal(40.0)
	# Its drops are things that exist: iron ore, stone, a heart, or nothing.
	assert_str(str(DropTable.roll(data["drops"], 0.0).get("item", ""))).is_equal("iron_ore")
	assert_int(int(DropTable.roll(data["drops"], 0.4).get("count", 0))).is_equal(3)
	assert_str(str(DropTable.roll(data["drops"], 0.4).get("item", ""))).is_equal("stone")
	assert_str(str(DropTable.roll(data["drops"], 0.75).get("type", ""))).is_equal("heart")
	assert_str(str(DropTable.roll(data["drops"], 0.95).get("type", ""))).is_equal("nothing")
	assert_array(Array(DataRegistry.errors)).override_failure_message("the data loads clean").is_empty()
	# Step 3: one on each of floors 4 to 6, in the slime's place, on a long open row; no other
	# floor has one, and no slime is left on those three.
	var cells: Dictionary = {4: Vector2i(16, 4), 5: Vector2i(16, 6), 6: Vector2i(17, 8)}
	for floor_number: int in range(1, 10):
		var path: String = "res://world/areas/quarry_%d/quarry_%d.tscn" % [floor_number, floor_number]
		var scene: Node = (load(path) as PackedScene).instantiate()
		var boars: Array[Vector2i] = []
		var slimes: int = 0
		for node: Node in scene.get_node(^"Interactables").get_children():
			if node is Enemy and (node as Enemy).enemy_id == &"cragboar":
				boars.append(GridBody.cell_of((node as Enemy).position))
			elif node is Enemy and (node as Enemy).enemy_id == &"slime":
				slimes += 1
		scene.free()
		if cells.has(floor_number):
			assert_array(boars).override_failure_message(path).is_equal([cells[floor_number]])
			assert_int(slimes).override_failure_message(path + ": no slime").is_equal(0)
		else:
			assert_array(boars).override_failure_message(path).is_empty()


## Step 3: each floor's Cragboar stands on a long open row (Q9): from its cell it can run eight
## cells or more along it, west and east together, before a wall or a rock (today's rocks).
func test_each_floors_cragboar_stands_on_a_long_open_row() -> void:
	for floor_number: int in [4, 5, 6]:
		var place: StringName = StringName("quarry_%d" % floor_number)
		GameState.go_to(place, MineRules.ARRIVAL)
		var area: AreaController = (load(WorldPaths.scene_for(place)) as PackedScene).instantiate()
		get_tree().root.add_child(area)
		area.travel = func(_path: String) -> void: pass
		var boar: Enemy = area.interactables.get_node(^"Cragboar") as Enemy
		assert_object(boar).override_failure_message("floor %d has its Cragboar" % floor_number).is_not_null()
		var run: int = 0
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
			var walker: GridBody = GridBody.new(area.terrain)
			walker.allow_drops = false
			walker.place(boar.body.cell)
			while walker.can_enter(walker.cell + way):
				walker.place(walker.cell + way)
				run += 1
		assert_int(run).override_failure_message("floor %d: its row runs %d cells" % [floor_number, run]).is_greater_equal(8)
		area.free()


func test_on_floor_5_it_is_tougher_by_the_floors_numbers() -> void:
	var quarry: AreaController = _floor(Vector2i(3, 6), Vector2i(16, 6))
	var boar: Enemy = _boar(quarry)
	assert_object(boar.brain).is_not_null()
	assert_bool(boar.brain is ChargerBrain).is_true()
	assert_that(boar.place).is_equal(&"quarry_5")
	assert_int(boar.brain.max_health).override_failure_message("6, half again").is_equal(9)
	assert_float(boar.brain.speed).override_failure_message("its walk, a tenth faster").is_equal_approx(28.6, 0.001)
	assert_float((boar.brain as ChargerBrain).rush_speed).override_failure_message("not its rush").is_equal(150.0)
	assert_int(boar.hit_box.damage).is_equal(2)


func test_a_rush_into_a_rock_dazes_it_and_the_rock_stands_whole() -> void:
	# He stands west of the rock; it winds up east of it and rushes into it.
	var quarry: AreaController = _floor(ROCK_CELL + Vector2i(-2, 0), ROCK_CELL + Vector2i(3, 0))
	var boar: Enemy = _boar(quarry)
	var rock: Rock = _rock_at(quarry, ROCK_CELL)
	assert_object(rock).override_failure_message("a rock on the middle row").is_not_null()
	var charger: ChargerBrain = boar.brain
	_play_until(quarry, boar, func() -> bool: return charger.is_dazed(), 3.0)
	assert_bool(charger.is_dazed()).override_failure_message("stopped short by the rock").is_true()
	assert_int(boar.body.cell.x).is_equal(ROCK_CELL.x + 1)
	assert_bool(rock.broken).override_failure_message("only the pickaxe breaks a rock").is_false()
	assert_int(rock.blows_left).is_greater(0)
	assert_bool(quarry.terrain.is_occupied(ROCK_CELL)).is_true()
	assert_int(GameState.health).override_failure_message("it never reached him").is_equal(GameState.max_health())
	assert_array(_heard).contains([&"charger_paw", &"charger_rush", &"charger_crash", &"stun"])
	assert_bool(boar.hit_box.active).override_failure_message("its touch rests while dazed").is_false()
	# A stone burst at the crash, and the daze passes.
	assert_int(quarry.interactables.get_children().filter(func(node: Node) -> bool: return node is Burst).size()).is_greater(0)
	_play_until(quarry, boar, func() -> bool: return not charger.is_dazed(), 3.0)
	assert_that(charger.state).is_equal(ChargerBrain.REST)
	assert_bool(boar.hit_box.active).is_true()


func test_a_sword_blow_clinks_off_it_but_lands_while_it_is_dazed() -> void:
	var quarry: AreaController = _floor(Vector2i(12, 6), Vector2i(13, 6))
	quarry.player.face(Vector2.RIGHT)
	var boar: Enemy = _boar(quarry)
	boar.brain.change_state(ChargerBrain.REST)
	assert_bool(quarry.player.swing()).is_true()
	_swing_out(quarry, boar)
	assert_int(boar.brain.health).override_failure_message("no damage through its hide").is_equal(9)
	assert_array(_heard).contains([&"clink"])
	assert_array(_heard).not_contains([&"hit"])
	_heard.clear()
	boar.brain.change_state(ChargerBrain.DAZED)
	boar.step(0.0)
	assert_bool(quarry.player.swing()).is_true()
	_swing_out(quarry, boar)
	assert_int(boar.brain.health).override_failure_message("the wooden sword's 2").is_equal(7)
	assert_array(_heard).contains([&"hit"])
	assert_array(_heard).not_contains([&"clink"])
	assert_bool((boar.brain as ChargerBrain).is_dazed()).override_failure_message("a blow keeps it dazed").is_true()


func test_its_touch_takes_a_heart_while_it_rushes_and_nothing_while_it_is_dazed() -> void:
	var quarry: AreaController = _floor(Vector2i(12, 6), Vector2i(16, 6))
	var boar: Enemy = _boar(quarry)
	var charger: ChargerBrain = boar.brain
	# Dazed against him: nothing.
	charger.change_state(ChargerBrain.DAZED)
	_put(boar, quarry.player.motor.position + Vector2(6, 0))
	boar.step(0.0)
	for i: int in 10:
		quarry.resolve_combat()
	assert_int(GameState.health).is_equal(GameState.max_health())
	# A rush that reaches him: one heart, and it skids.
	charger.change_state(EnemyBrain.CHASE)
	_put(boar, GridBody.cell_center(Vector2i(16, 6)))
	_play_until(quarry, boar, func() -> bool: return charger.is_skidding(), 3.0)
	_play(quarry, boar, FRAME)
	assert_int(GameState.health).override_failure_message("one heart").is_equal(GameState.max_health() - 2)
	assert_bool(charger.reached).is_true()
	_play(quarry, boar, 0.2)
	assert_bool(boar.hit_box.active).override_failure_message("its touch rests through the skid").is_false()


func test_a_rush_taken_on_the_raised_shield_dazes_it_and_costs_no_hearts() -> void:
	GameState.add_item(&"wooden_shield")
	var quarry: AreaController = _floor(Vector2i(12, 6), Vector2i(16, 6))
	quarry.player.face(Vector2.RIGHT)
	var boar: Enemy = _boar(quarry)
	var charger: ChargerBrain = boar.brain
	Input.action_press(&"block")
	quarry.player._physics_process(FRAME)
	quarry.player._physics_process(FRAME)
	assert_bool(quarry.player.is_blocking()).is_true()
	var energy: float = GameState.energy
	_play_until(quarry, boar, func() -> bool: return charger.is_dazed() or charger.is_skidding(), 3.0, true)
	assert_bool(charger.is_dazed()).override_failure_message("the shield is a wall to it").is_true()
	assert_int(GameState.health).override_failure_message("no hearts lost").is_equal(GameState.max_health())
	assert_float(energy - GameState.energy).override_failure_message("the block's 2 energy").is_equal_approx(GameState.energy_cost(EnergyRules.BLOCK), 0.001)
	assert_array(_heard).contains([&"clink", &"charger_crash", &"stun"])
	# From behind, the shield does nothing for him: the rush lands.
	_heard.clear()
	_area.free()
	quarry = _floor(Vector2i(12, 6), Vector2i(16, 6))
	quarry.player.face(Vector2.LEFT)
	boar = _boar(quarry)
	charger = boar.brain
	quarry.player._physics_process(FRAME)
	quarry.player._physics_process(FRAME)
	assert_bool(quarry.player.is_blocking()).is_true()
	_play_until(quarry, boar, func() -> bool: return charger.is_dazed() or charger.is_skidding(), 3.0, true)
	_play(quarry, boar, FRAME, true)
	assert_bool(charger.is_skidding()).is_true()
	assert_int(GameState.health).is_less(GameState.max_health())


func test_beaten_it_leaves_its_drop_in_its_cell_and_combat_gains_a_point() -> void:
	GameState.add_item(&"iron_sword")
	var quarry: AreaController = _floor(Vector2i(12, 6), Vector2i(13, 6))
	quarry.player.face(Vector2.RIGHT)
	var boar: Enemy = _boar(quarry)
	boar.roll_drop = func() -> float: return 0.0
	var points: int = int(GameState.skill_points.get(Skills.COMBAT, 0))
	boar.brain.change_state(ChargerBrain.DAZED)
	boar.step(0.0)
	var blows: int = 0
	while not boar.is_dead() and blows < 5:
		assert_bool(quarry.player.swing()).is_true()
		_swing_out(quarry, boar)
		blows += 1
	assert_bool(boar.is_dead()).is_true()
	assert_int(blows).override_failure_message("three blows of the iron sword, in one daze").is_equal(3)
	assert_array(_heard).contains([&"enemy_die"])
	var ore: ItemDrop = boar.dropped as ItemDrop
	assert_object(ore).is_not_null()
	assert_that(ore.item_id).is_equal(&"iron_ore")
	assert_that(GridBody.cell_of(ore.position + Vector2(8, 8))).is_equal(Vector2i(13, 6))
	assert_int(int(GameState.skill_points.get(Skills.COMBAT, 0))).is_equal(points + 1)


## Step 2: its pictures. Standing it shows the way it faces; winding up, rushing and dazed show
## theirs; a rush swaps its rush and step pictures; it walks with its step picture; a skid slumps
## as a daze does.
func test_it_shows_the_picture_of_what_it_does() -> void:
	var quarry: AreaController = _floor(Vector2i(3, 2), Vector2i(16, 6))
	var boar: Enemy = _boar(quarry)
	var charger: ChargerBrain = boar.brain
	for case: Array in [[Vector2.DOWN, "front"], [Vector2.UP, "back"], [Vector2.LEFT, "side"], [Vector2.RIGHT, "side"]]:
		charger.facing = case[0]
		charger.change_state(EnemyBrain.IDLE)
		assert_str(String(boar.cragboar_frame())).is_equal(case[1])
		charger.change_state(ChargerBrain.WINDUP)
		assert_str(String(boar.cragboar_frame())).is_equal(case[1] + "_windup")
		charger.change_state(ChargerBrain.RUSH)
		var seen: Dictionary = {}
		for i: int in 8:
			boar._clock = i * Enemy.CRAGBOAR_GALLOP / 2.0
			seen[String(boar.cragboar_frame())] = true
		assert_array(seen.keys()).contains_exactly_in_any_order([case[1] + "_rush", case[1] + "_step"])
		charger.change_state(ChargerBrain.DAZED)
		assert_str(String(boar.cragboar_frame())).is_equal("dazed")
		charger.change_state(ChargerBrain.SKID)
		assert_str(String(boar.cragboar_frame())).is_equal("dazed")
	# Walking (it wanders off, the hero far away), its step picture comes and goes.
	charger.change_state(EnemyBrain.WANDER)
	var walked: Dictionary = {}
	for i: int in 240:
		boar._clock += FRAME
		boar.step(FRAME)
		walked[String(boar.cragboar_frame())] = true
	assert_bool(walked.keys().any(func(name: String) -> bool: return name.ends_with("_step"))).override_failure_message(str(walked.keys())).is_true()
	# Every picture it can show is a frame of its strip.
	for name: StringName in Enemy.CRAGBOAR_FRAMES:
		assert_int(int(Enemy.CRAGBOAR_FRAMES[name])).is_less(13)


## Floor 5 with the floor's monsters taken out and a Cragboar at `boar_cell`; the hero at
## `hero_cell`. Nothing moves until the test steps it.
func _floor(hero_cell: Vector2i, boar_cell: Vector2i) -> AreaController:
	GameState.go_to(&"quarry_5", MineRules.ARRIVAL)
	if is_instance_valid(_area):
		_area.free()
	var area: AreaController = (load(FLOOR) as PackedScene).instantiate()
	for monster: String in FLOOR_MONSTERS:
		var node: Node = area.get_node(^"Interactables").get_node(NodePath(monster))
		node.get_parent().remove_child(node)
		node.free()
	var boar: Enemy = (load("res://gameplay/enemies/enemy.tscn") as PackedScene).instantiate()
	boar.enemy_id = &"cragboar"
	boar.name = "Cragboar"
	boar.position = GridBody.cell_center(boar_cell)
	area.get_node(^"Interactables").add_child(boar)
	get_tree().root.add_child(area)
	_area = area
	area.travel = func(_path: String) -> void: pass
	area.player.motor.place(hero_cell)
	area.player.sync_from_motor()
	return area


func _boar(area: AreaController) -> Enemy:
	return area.interactables.get_node(^"Cragboar") as Enemy


func _rock_at(area: AreaController, cell: Vector2i) -> Rock:
	for rock: Rock in area.rocks():
		if rock.cell() == cell:
			return rock
	return null


func _put(boar: Enemy, point: Vector2) -> void:
	boar.body.position = point
	boar.body.cell = GridBody.cell_of(point)
	boar.position = point


## Plays `seconds`: the boar thinks and moves, touches land; the hero stands (or, `held`, runs
## his own physics step, which reads the keys held: the shield).
func _play(area: AreaController, boar: Enemy, seconds: float, held: bool = false) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		_frame(area, boar, held)


func _play_until(area: AreaController, boar: Enemy, done: Callable, longest: float, held: bool = false) -> void:
	var frames: int = 0
	while not bool(done.call()) and frames * FRAME < longest:
		_frame(area, boar, held)
		frames += 1


func _frame(area: AreaController, boar: Enemy, held: bool) -> void:
	if held:
		area.player._physics_process(FRAME)
	else:
		area.player.motor.step(Vector2.ZERO, FRAME)
		area.player.sync_from_motor()
	boar.step(FRAME)
	area.resolve_combat()


## A slash, played out to the half second that keeps the next press a slash of its own. The
## boar stays where it is (its daze and flinch go on), its blows resolved each frame.
func _swing_out(area: AreaController, boar: Enemy) -> void:
	var at: Vector2 = boar.body.position
	for i: int in roundi(0.5 / FRAME):
		area.player.motor.step(Vector2.ZERO, FRAME)
		area.player.sync_from_motor()
		if not boar.is_dead():
			boar.brain.step(area.player.position, FRAME)
			_put(boar, at)
		area.resolve_combat()


func _on_sound(id: StringName) -> void:
	_heard.append(id)
