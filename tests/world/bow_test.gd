extends GdUnitTestSuite
## The bow drawn and loosed (attacks-shield-bow plan, step D; the user's "At the loose",
## 2026-11-29), in the North Fields: a press draws, the arrow leaves 0.15 s on, the shot lasts
## 0.45 s as before, and a hit during the draw spoils the shot and spends nothing.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const FIELD: String = "res://world/areas/north_fields/north_fields.tscn"
const FRAME: float = 1.0 / 60.0

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.add_item(&"bow")
	GameState.add_item(&"arrow", 5)
	GameState.equip(&"bow")


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_the_arrow_leaves_at_the_loose_not_the_press() -> void:
	var field: AreaController = _field()
	var energy: float = GameState.energy
	assert_bool(field.use_item()).is_true()
	assert_str(String(field.player.motor.attack_kind())).is_equal(String(BowShot.KIND))
	assert_object(field.last_projectile).override_failure_message("drawing: no arrow yet").is_null()
	assert_int(GameState.item_count(&"arrow")).is_equal(5)
	assert_float(GameState.energy).is_equal(energy)
	_step(field, 0.1)
	assert_object(field.last_projectile).override_failure_message("0.1 s: still drawing").is_null()
	_step(field, 0.07)
	assert_object(field.last_projectile).override_failure_message("0.17 s: loosed").is_instanceof(Arrow)
	assert_int(GameState.item_count(&"arrow")).is_equal(4)
	assert_float(energy - GameState.energy).is_equal_approx(GameState.energy_cost(EnergyRules.SHOT), 0.0001)
	assert_bool(field.player.motor.is_attacking()).override_failure_message("lowering the bow").is_true()
	_step(field, 0.3)
	assert_bool(field.player.motor.is_attacking()).override_failure_message("0.47 s: the shot is over").is_false()


func test_a_hit_during_the_draw_spoils_the_shot() -> void:
	var field: AreaController = _field()
	var energy: float = GameState.energy
	assert_bool(field.use_item()).is_true()
	_step(field, 0.05)
	assert_bool(field.player.motor.take_hit(Vector2(0, 16))).is_true()
	_step(field, 0.5)
	assert_object(field.last_projectile).override_failure_message("no arrow").is_null()
	assert_int(GameState.item_count(&"arrow")).override_failure_message("none spent").is_equal(5)
	assert_float(GameState.energy).is_equal(energy)


func test_the_arrow_flies_the_way_he_faced_as_he_drew() -> void:
	var field: AreaController = _field()
	field.player.face(Vector2.LEFT)
	field.use_item()
	Steps.to_the_loose(field)
	var arrow: Arrow = field.last_projectile
	assert_that(arrow.direction).is_equal(Vector2.LEFT)
	assert_that(arrow.hit_box.team).is_equal(&"hero")


func _field() -> AreaController:
	_area = Steps.load_area(FIELD, _area)
	var field: AreaController = _area
	field.player.motor.place(Vector2i(24, 19))
	field.player.face(Vector2.UP)
	return field


func _step(area: AreaController, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		area.player.motor.step(Vector2.ZERO, FRAME)
	area.player.sync_from_motor()
