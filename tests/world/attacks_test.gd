extends GdUnitTestSuite
## The sword's three new attacks in play (attacks-shield-bow plan, step A; the user's "Heavy,
## spin, lunge", 2026-11-29), at the training yard's dummy, played frame by frame through the
## hero's own physics step (the button held or not, as a player would):
## - pressed again as a slash follows through: a heavy blow (narrow, slow, a point harder);
## - held through a slash, a charge, and let go once charged: a spin that hits behind him too;
## - pressed while sprinting: a lunge that carries him and reaches furthest.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const FRAME: float = 1.0 / 60.0
const KEYS: Array[StringName] = [&"attack", &"use_hand", &"sprint", &"move_left", &"move_right", &"move_up", &"move_down"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.add_item(&"wooden_sword")


func after_test() -> void:
	for key: StringName in KEYS:
		Input.action_release(key)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_pressed_again_as_the_slash_follows_through_is_a_heavy_blow() -> void:
	var village: AreaController = _village()
	var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
	var energy: float = GameState.energy
	assert_bool(village.player.swing()).is_true()
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SLASH))
	_tick(village, 0.2)
	assert_bool(village.player.swing()).override_failure_message("pressed as the slash follows through: it waits").is_true()
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SLASH))
	_tick(village, 0.12)
	assert_str(village.player.attack_kind()).override_failure_message("the heavy blow, as the slash ends").is_equal(String(AttackRules.HEAVY))
	assert_float(village.player.sword.arc_degrees).is_equal(60.0)
	assert_float(village.player.sword.radius).override_failure_message("the sword's length from his paw").is_equal(20.0)
	_tick(village, 0.45)
	assert_int(dummy.hits).override_failure_message("the slash and the heavy blow").is_equal(2)
	assert_int(dummy.last_hit.damage).override_failure_message("the Wooden Sword's 2, + 1").is_equal(3)
	assert_float(dummy.last_hit.push.length()).override_failure_message("x1.5 of its 40").is_equal_approx(60.0, 0.01)
	assert_float(energy - GameState.energy).override_failure_message("0.5 and 1.0").is_equal_approx(1.5, 0.001)
	assert_str(village.player.attack_kind()).is_equal("")


func test_a_press_just_after_a_slash_is_a_heavy_blow_and_later_a_slash() -> void:
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
	village.player.swing()
	_tick(village, 0.35)
	assert_bool(village.player.swing()).is_true()
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.HEAVY))
	_tick(village, 0.6)
	village.player.swing()
	_tick(village, 0.6)
	village.player.swing()
	assert_str(village.player.attack_kind()).override_failure_message("0.3 s after a slash: a slash again").is_equal(String(AttackRules.SLASH))


func test_held_through_a_slash_he_charges_and_letting_go_spins() -> void:
	var village: AreaController = _village()
	# The dummy behind him: a slash the way he faces misses it, the spin doesn't.
	var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.UP, Vector2.UP)
	var start: Vector2 = village.player.motor.position
	var energy: float = GameState.energy
	Input.action_press(&"attack")
	_tick(village, 0.36)
	assert_bool(village.player.is_charging()).override_failure_message("still held as the slash ends").is_true()
	assert_bool(village.player.is_charged()).is_false()
	assert_bool(village.player.sword.active).override_failure_message("a charge hits nothing").is_false()
	assert_int(dummy.hits).is_equal(0)
	_tick(village, 0.62)
	assert_bool(village.player.is_charged()).override_failure_message("0.6 s more: charged").is_true()
	assert_bool(village.player.sword.charged).override_failure_message("the glint shows").is_true()
	assert_that(village.player.motor.position).override_failure_message("he stands while he charges").is_equal(start)
	Input.action_release(&"attack")
	_tick(village, FRAME)
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SPIN))
	assert_float(village.player.sword.arc_degrees).is_equal(360.0)
	_tick(village, 0.55)
	assert_int(dummy.hits).override_failure_message("the spin finds the dummy behind him").is_equal(1)
	assert_float(dummy.last_hit.push.length()).is_equal_approx(48.0, 0.01)
	assert_float(energy - GameState.energy).override_failure_message("0.5 and 2.0").is_equal_approx(2.5, 0.001)


func test_the_left_click_held_charges_as_the_attack_key_does() -> void:
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.UP, Vector2.UP)
	Input.action_press(&"use_hand")
	assert_bool(village.use_hand()).is_true()
	_tick(village, 0.36)
	assert_bool(village.player.is_charging()).is_true()
	_tick(village, 0.62)
	Input.action_release(&"use_hand")
	_tick(village, FRAME)
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SPIN))


func test_let_go_too_soon_the_charge_comes_to_nothing() -> void:
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.UP, Vector2.UP)
	Input.action_press(&"attack")
	_tick(village, 0.5)
	assert_bool(village.player.is_charging()).is_true()
	Input.action_release(&"attack")
	_tick(village, FRAME * 2)
	assert_bool(village.player.is_charging()).is_false()
	assert_str(village.player.attack_kind()).is_equal("")
	assert_bool(village.player.sword.charging).is_false()


func test_a_charge_ends_when_he_is_stopped_from_acting() -> void:
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.UP, Vector2.UP)
	Input.action_press(&"attack")
	_tick(village, 0.5)
	assert_bool(village.player.is_charging()).is_true()
	village.player.controls_enabled = false
	_tick(village, FRAME)
	assert_bool(village.player.is_charging()).override_failure_message("a conversation, a door").is_false()
	village.player.controls_enabled = true
	_tick(village, 0.7)
	Input.action_release(&"attack")
	_tick(village, FRAME)
	assert_str(village.player.attack_kind()).override_failure_message("no spin comes of it").is_equal("")


func test_a_press_while_sprinting_is_a_lunge() -> void:
	var village: AreaController = _village()
	var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT * 3, Vector2.RIGHT)
	Input.action_press(&"sprint")
	Input.action_press(&"move_right")
	_tick(village, FRAME * 4)
	assert_bool(village.player.motor.sprinting).is_true()
	var from: float = village.player.motor.position.x
	var energy: float = GameState.energy
	assert_bool(village.player.swing()).is_true()
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.LUNGE))
	assert_float(energy - GameState.energy).override_failure_message("a lunge costs 1.5").is_equal_approx(1.5, 0.001)
	assert_float(village.player.sword.radius).is_equal(20.0)
	Input.action_release(&"move_right")
	Input.action_release(&"sprint")
	_tick(village, 0.4)
	assert_float(village.player.motor.position.x - from).override_failure_message("carried 14 px").is_equal_approx(14.0, 0.5)
	assert_int(dummy.hits).is_equal(1)
	assert_int(dummy.last_hit.damage).is_equal(3)


func test_tired_every_attack_lasts_longer() -> void:
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
	GameState.set_energy(20.0)
	village.player.swing()
	_tick(village, 0.4)
	assert_bool(village.player.swing()).is_true()
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.HEAVY))
	var state: PlayerAttackState = village.player.motor.state
	assert_float(state.duration).is_equal_approx(0.42 * GameState.energy_rules().low_cooldown, 0.001)


func test_no_sword_no_attack() -> void:
	GameState.add_item(&"wooden_sword", -1)
	var village: AreaController = _village()
	_before_the_dummy(village, Vector2i.UP, Vector2.UP)
	Input.action_press(&"attack")
	_tick(village, 0.5)
	assert_bool(village.player.is_charging()).is_false()
	assert_str(village.player.attack_kind()).is_equal("")


func _village() -> AreaController:
	_area = Steps.load_area(VILLAGE, _area)
	return _area


## Puts the hero `offset` from the training dummy, facing `facing`; returns the dummy.
func _before_the_dummy(village: AreaController, offset: Vector2i, facing: Vector2) -> TrainingDummy:
	var dummy: TrainingDummy = village.interactables.get_node(^"TrainingDummy")
	village.player.motor.place(dummy.cell() + offset)
	village.player.face(facing)
	return dummy


## Plays `seconds` through the hero's own physics step (it reads the buttons held), and the
## area's hits.
func _tick(area: AreaController, seconds: float) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		area.player._physics_process(FRAME)
		area.resolve_combat()
