extends GdUnitTestSuite
## The reach is the drawn blade, in play (the sword plan, step 2, 2026-12-01): on open ground in
## the village's north-east, a slime a cell ahead is hit by a slash in every facing, one two cells off only facing up
## (his paw is high, so the sword reaches further up the screen than down it), and the lunge
## reaches as far as its paw and its carry take it. Through every stroke of every attack, in
## every facing, the picture's grip is SwordReach's for the picture of him shown, and in the
## strike's picture it is where the hit is centred, its point on the hit's edge.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const ENEMY: String = "res://gameplay/enemies/enemy.tscn"
const FRAME: float = 1.0 / 60.0
const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const MOVES: Dictionary = {Vector2.DOWN: &"move_down", Vector2.UP: &"move_up", Vector2.LEFT: &"move_left", Vector2.RIGHT: &"move_right"}
## Where the hero stands: a cell of the village with open ground four cells every way, nothing
## between that stops a blow or his lunge.
const STAND: Vector2i = Vector2i(40, 6)

var _area: Node
var _hits: int = 0


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.add_item(&"wooden_sword")


func after_test() -> void:
	for key: StringName in [&"attack", &"sprint", &"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(key)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_a_slash_hits_a_slime_a_cell_ahead_in_every_facing() -> void:
	var village: AreaController = _village()
	for facing: Vector2 in FACINGS:
		_stand(village, facing)
		assert_int(_strike_at(village, facing * 16.0)).override_failure_message("a cell %s" % facing).is_equal(1)


func test_two_cells_off_a_slash_reaches_only_up() -> void:
	var village: AreaController = _village()
	var reaches: Dictionary = {Vector2.DOWN: 0, Vector2.LEFT: 0, Vector2.RIGHT: 0, Vector2.UP: 1}
	for facing: Vector2 in FACINGS:
		_stand(village, facing)
		assert_int(_strike_at(village, facing * 32.0)).override_failure_message("two cells %s" % facing).is_equal(int(reaches[facing]))


func test_the_lunge_reaches_its_distance() -> void:
	var village: AreaController = _village()
	# Its paw stretched out, and 14 px carried: three cells to the side and up, two down.
	var furthest: Dictionary = {Vector2.DOWN: 2, Vector2.UP: 3, Vector2.LEFT: 3, Vector2.RIGHT: 3}
	for facing: Vector2 in FACINGS:
		for cells: int in [int(furthest[facing]), int(furthest[facing]) + 1]:
			_stand(village, facing)
			var key: StringName = MOVES[facing]
			Input.action_press(&"sprint")
			Input.action_press(key)
			_tick(village, FRAME * 4)
			var slime: Enemy = _slime(village, village.player.motor.position + facing * 16.0 * cells)
			assert_bool(village.player.swing()).is_true()
			assert_str(village.player.attack_kind()).is_equal(String(AttackRules.LUNGE))
			Input.action_release(key)
			Input.action_release(&"sprint")
			_tick(village, 0.45)
			var expected: int = 1 if cells == int(furthest[facing]) else 0
			assert_int(_hits).override_failure_message("lunge %s at %d cells" % [facing, cells]).is_equal(expected)
			slime.free()


func test_the_picture_and_the_hit_are_one_in_every_pose() -> void:
	var village: AreaController = _village()
	for facing: Vector2 in FACINGS:
		_stand(village, facing)
		village.player.swing()
		_follow(village, AttackRules.SLASH, facing)
		_tick(village, 0.5)
		# The heavy blow: pressed again as the slash follows through.
		_stand(village, facing)
		village.player.swing()
		_tick(village, 0.2)
		village.player.swing()
		_tick(village, 0.12)
		_follow(village, AttackRules.HEAVY, facing)
		_tick(village, 0.6)
		# The spin: held, charged, let go; the charge's grip on the way.
		_stand(village, facing)
		Input.action_press(&"attack")
		_tick(village, 0.36)
		_tick(village, 0.62)
		var reach: SwordReach = village.player.sword.reach_rules
		assert_that(village.player.sword_sprite().position).override_failure_message("charged facing %s" % facing).is_equal(reach.charge_grip(facing))
		Input.action_release(&"attack")
		_tick(village, FRAME)
		_follow(village, AttackRules.SPIN, facing)
		_tick(village, 0.6)
		# The lunge.
		_stand(village, facing)
		var key: StringName = MOVES[facing]
		Input.action_press(&"sprint")
		Input.action_press(key)
		_tick(village, FRAME * 4)
		village.player.swing()
		Input.action_release(key)
		Input.action_release(&"sprint")
		_follow(village, AttackRules.LUNGE, facing)
		_tick(village, 0.6)


## Steps the stroke of `attack` under way to its end: at every tick the sprite's grip is
## SwordReach's for the picture of him shown, the frame the blade's angle; in the strike's picture
## the grip is the hit's centre and the point lies on its edge. Every picture of the stroke is seen.
func _follow(village: AreaController, attack: StringName, facing: Vector2) -> void:
	var player: PlayerController = village.player
	var sword: Sword = player.sword
	var reach: SwordReach = sword.reach_rules
	assert_str(player.attack_kind()).is_equal(String(attack))
	assert_that(sword.centre).override_failure_message("%s facing %s: the hit's centre" % [attack, facing]).is_equal(reach.centre(attack, facing))
	assert_float(sword.radius).is_equal(reach.radius(attack))
	var steps: Dictionary = {}
	var ticks: int = 0
	while player.motor.is_attacking() and ticks < 60:
		_tick(village, FRAME)
		ticks += 1
		if not player.motor.is_attacking():
			break
		var what: String = "%s facing %s, tick %d" % [attack, facing, ticks]
		var step: int = PlayerAnimator.attack_step(attack, sword.progress)
		var angle: float = (sword.blade_pose()["along"] as Vector2).angle()
		var grip: Vector2 = reach.blade_grip(attack, facing, step, angle)
		var sprite: SwordSprite = player.sword_sprite()
		assert_that(sprite.position).override_failure_message("%s: the grip is the paw's" % what).is_equal(grip.round())
		assert_int(sprite.frame_index).override_failure_message("%s: the blade's angle" % what).is_equal(SwordArt.frame_of(&"sword", angle))
		var tip: Vector2 = grip + Vector2.RIGHT.rotated(angle) * SwordArt.LENGTH
		if attack == AttackRules.SPIN or step == SwordReach.STRIKE:
			assert_float(tip.distance_to(sword.centre)).override_failure_message("%s: the point on the hit's edge" % what).is_equal_approx(sword.radius, 0.001)
		if attack != AttackRules.SPIN and step == SwordReach.STRIKE:
			assert_that(sprite.position).override_failure_message("%s: drawn where the hit is centred" % what).is_equal(sword.centre)
		steps[step] = true
	if attack != AttackRules.SPIN:
		assert_int(steps.size()).override_failure_message("%s facing %s: each of its pictures" % [attack, facing]).is_equal(3)


## Sets a slime down `offset` from the hero, slashes, and lets the stroke run: the hits it took.
func _strike_at(village: AreaController, offset: Vector2) -> int:
	var slime: Enemy = _slime(village, village.player.motor.position + offset)
	assert_bool(village.player.swing()).is_true()
	_tick(village, 0.4)
	slime.free()
	_tick(village, 0.2)
	return _hits


## A slime at `at` that stands still and hurts nothing; its hits are counted in _hits.
func _slime(village: AreaController, at: Vector2) -> Enemy:
	_hits = 0
	var slime: Enemy = (load(ENEMY) as PackedScene).instantiate()
	slime.enemy_id = &"slime"
	slime.position = at
	village.interactables.add_child(slime)
	slime.hit_box.active = false
	slime.hurt_box.hit_taken.connect(func(_hit: Hit) -> void: _hits += 1)
	return slime


func _village() -> AreaController:
	_area = Steps.load_area(VILLAGE, _area)
	return _area


## On the open ground, facing `facing`, rested.
func _stand(village: AreaController, facing: Vector2) -> void:
	village.player.motor.place(STAND)
	village.player.face(facing)
	village.player.sync_from_motor()
	GameState.energy = GameState.max_energy()


func _tick(area: AreaController, seconds: float) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		area.player._physics_process(FRAME)
		area.resolve_combat()
