extends GdUnitTestSuite
## The shield in play (attacks-shield-bow plan, step C; the user's "Training yard", "Hold F" and
## "Stand, stop it", 2026-11-29), in the training yard: the Wooden Shield lies by the sword; held
## up on F, a blow from the front (an arrow, a touch, a Bogwisp's drain) costs no hearts and no
## drained energy, only the block's 2 energy and a quarter of its push; from behind it lands.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const FRAME: float = 1.0 / 60.0
## Open ground in the yard, south of the dummy's row.
const AT: Vector2i = Vector2i(8, 31)
const KEYS: Array[StringName] = [&"block", &"attack", &"move_left", &"move_right", &"move_up", &"move_down"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()


func after_test() -> void:
	for key: StringName in KEYS:
		Input.action_release(key)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_the_shield_lies_in_the_yard_beside_the_sword_and_says_its_key() -> void:
	var village: AreaController = _village()
	var shield: ItemPickup = village.interactables.get_node(^"WoodenShield")
	var sword: ItemPickup = village.interactables.get_node(^"WoodenSword")
	assert_that(shield.cell()).is_equal(sword.cell() + Vector2i.LEFT)
	assert_bool(village.terrain.grid.is_solid(shield.cell())).is_false()
	village.player.motor.place(shield.cell())
	assert_bool(village.interact()).is_true()
	assert_int(GameState.item_count(&"wooden_shield")).is_equal(1)
	assert_bool(GameState.has_shield()).is_true()
	assert_bool(GameState.get_flag(&"took_wooden_shield") == true).is_true()
	assert_str(village.hud.message_text()).contains("Hold F")
	assert_bool(Inventory.is_equippable(DataRegistry.get_item(&"wooden_shield"))).override_failure_message("never on the item bar").is_false()


func test_held_up_an_arrow_from_the_front_costs_no_hearts() -> void:
	var village: AreaController = _armed(Vector2.RIGHT)
	Input.action_press(&"block")
	_tick(village, FRAME * 2)
	assert_bool(village.player.is_blocking()).is_true()
	var energy: float = GameState.energy
	var arrow: Arrow = _arrow(village, Vector2.LEFT)
	_tick(village, 0.6, arrow)
	assert_bool(arrow.stopped).override_failure_message("the arrow stops on the shield").is_true()
	assert_int(GameState.health).override_failure_message("no hearts lost").is_equal(GameState.max_health())
	assert_float(energy - GameState.energy).override_failure_message("the block's 2 energy").is_equal_approx(2.0, 0.001)
	assert_bool(village.player.is_blocking()).override_failure_message("the shield stays up").is_true()


func test_an_arrow_from_behind_lands_shield_or_no_shield() -> void:
	var village: AreaController = _armed(Vector2.LEFT)
	Input.action_press(&"block")
	_tick(village, FRAME * 2)
	var arrow: Arrow = _arrow(village, Vector2.LEFT)
	_tick(village, 0.6, arrow)
	assert_int(GameState.health).override_failure_message("hit in the back").is_less(GameState.max_health())


func test_a_touch_from_the_front_pushes_a_quarter_as_far_and_drains_nothing() -> void:
	var village: AreaController = _armed(Vector2.RIGHT)
	Input.action_press(&"block")
	_tick(village, FRAME * 2)
	var start: float = village.player.motor.position.x
	var energy: float = GameState.energy
	# A Bogwisp's touch: half a heart and 15 energy, 32 px of push, right before him.
	var touch: HitBox = _touch(village, Vector2(9, 0))
	_tick(village, FRAME)
	touch.deactivate()
	_tick(village, 0.3)
	assert_int(GameState.health).is_equal(GameState.max_health())
	assert_float(energy - GameState.energy).override_failure_message("2 for the block, none drained").is_equal_approx(2.0, 0.001)
	assert_float(start - village.player.motor.position.x).override_failure_message("8 px of its 32").is_equal_approx(8.0, 0.5)
	assert_bool(village.player.is_block_jolted() or village.player.is_blocking()).is_true()


func test_unguarded_the_same_touch_costs_hearts_and_energy() -> void:
	var village: AreaController = _armed(Vector2.RIGHT)
	var energy: float = GameState.energy
	_touch(village, Vector2(9, 0))
	_tick(village, FRAME)
	assert_int(GameState.health).is_less(GameState.max_health())
	assert_float(energy - GameState.energy).override_failure_message("the wisp's 15").is_equal_approx(15.0, 0.001)


## Since 2026-12-03 (the user's word: "also be able to use the shield while walking") he walks
## with the shield up, turning to face the way he goes; still no swing and no item.
func test_with_the_shield_up_he_walks_but_neither_swings_nor_uses_an_item() -> void:
	var village: AreaController = _armed(Vector2.RIGHT)
	GameState.add_item(&"bomb", 3)
	GameState.equip(&"bomb")
	Input.action_press(&"block")
	_tick(village, FRAME * 2)
	var start: Vector2 = village.player.motor.position
	Input.action_press(&"move_up")
	_tick(village, 0.3)
	assert_bool(village.player.is_blocking()).override_failure_message("the shield stays up").is_true()
	assert_float(village.player.motor.position.y).override_failure_message("he walks with it up").is_less(start.y)
	assert_that(village.player.facing_direction()).override_failure_message("and turns").is_equal(Vector2i.UP)
	assert_bool(village.player.swing()).is_false()
	assert_bool(village.use_item()).is_false()
	assert_int(GameState.item_count(&"bomb")).is_equal(3)
	var shielded: Vector2 = village.player.motor.position
	Input.action_release(&"block")
	_tick(village, FRAME * 2)
	assert_bool(village.player.is_blocking()).override_failure_message("let go, lowered").is_false()
	assert_float(village.player.motor.position.y).override_failure_message("and he walks on").is_less(shielded.y)


func test_without_a_shield_the_key_does_nothing() -> void:
	var village: AreaController = _village()
	village.player.motor.place(AT)
	Input.action_press(&"block")
	_tick(village, FRAME * 2)
	assert_bool(village.player.is_blocking()).is_false()


func _village() -> AreaController:
	_area = Steps.load_area(VILLAGE, _area)
	return _area


## The village with the hero at AT, facing `facing`, with the sword and the shield.
func _armed(facing: Vector2) -> AreaController:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"wooden_shield")
	var village: AreaController = _village()
	village.player.motor.place(AT)
	village.player.face(facing)
	return village


## An enemy's arrow three cells east of him, flying `flight`.
func _arrow(area: AreaController, flight: Vector2) -> Arrow:
	var arrow: Arrow = Arrow.new()
	arrow.setup(area.terrain, flight, 1, 120.0)
	arrow.position = area.player.motor.position + Vector2(48, 0)
	area.interactables.add_child(arrow)
	return arrow


## A Bogwisp's touch `offset` from the middle of his hurt box.
func _touch(area: AreaController, offset: Vector2) -> HitBox:
	var touch: HitBox = HitBox.new()
	touch.team = &"enemy"
	touch.radius = 6.0
	touch.damage = 1
	touch.knockback = 32.0
	touch.energy = 15.0
	touch.position = area.player.motor.position + area.player.hurt_box.position + offset
	area.interactables.add_child(touch)
	return touch


## Plays `seconds` through the hero's own physics step (it reads the keys held), an arrow's
## flight if there is one, and the area's hits.
func _tick(area: AreaController, seconds: float, arrow: Arrow = null) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		area.player._physics_process(FRAME)
		if is_instance_valid(arrow) and not arrow.stopped:
			arrow.fly(FRAME)
		area.resolve_combat()
