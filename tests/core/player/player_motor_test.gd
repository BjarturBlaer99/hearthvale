extends GdUnitTestSuite
## PlayerMotor on tiny grids: 8-direction speed, walls, sliding, ledges and stairs.
## Grids use HeightGrid.from_rows(): a height digit, then `s` solid or `r` stairs.

const FRAME: float = 1.0 / 60.0


func test_walks_at_the_same_speed_in_all_eight_directions() -> void:
	var rows: Array = []
	for y: int in 12:
		rows.append(_row("0", 12))
	for direction: Vector2 in PlayerMotor.DIRECTIONS:
		var motor: PlayerMotor = _motor(rows, Vector2i(6, 6))
		var start: Vector2 = motor.position
		_hold(motor, direction, 0.5)
		var message: String = "direction %s" % direction
		assert_float(motor.position.distance_to(start)).override_failure_message(message).is_equal_approx(PlayerMotor.WALK_SPEED * 0.5, 0.6)


func test_analog_input_snaps_to_eight_directions() -> void:
	assert_that(PlayerMotor.snap_to_8(Vector2(0.9, 0.3))).is_equal(Vector2(1, 0))
	assert_that(PlayerMotor.snap_to_8(Vector2(0.6, 0.55))).is_equal(Vector2(0.70710678, 0.70710678))
	assert_that(PlayerMotor.snap_to_8(Vector2(-0.2, -0.95))).is_equal(Vector2(0, -1))
	assert_that(PlayerMotor.snap_to_8(Vector2(0.1, 0.1))).is_equal(Vector2.ZERO)


func test_solid_cells_stop_the_hero_short_of_the_edge() -> void:
	var motor: PlayerMotor = _motor(["0 0 0s 0"], Vector2i(0, 0))
	_hold(motor, Vector2.RIGHT, 1.0)
	assert_float(motor.position.x).is_equal_approx(2.0 * PlayerMotor.TILE - PlayerMotor.BODY_RADIUS, 0.01)
	assert_that(motor.cell).is_equal(Vector2i(1, 0))


func test_cliffs_without_stairs_stop_the_hero_too() -> void:
	var motor: PlayerMotor = _motor(["0 0 2"], Vector2i(0, 0))
	_hold(motor, Vector2.RIGHT, 1.0)
	assert_that(motor.cell).is_equal(Vector2i(1, 0))


func test_walking_diagonally_into_a_wall_slides_along_it() -> void:
	var motor: PlayerMotor = _motor(["0 0 0s", "0 0 0s", "0 0 0s", "0 0 0s"], Vector2i(1, 0))
	var start: Vector2 = motor.position
	_hold(motor, Vector2(1, 1), 0.5)
	assert_float(motor.position.x).is_equal_approx(2.0 * PlayerMotor.TILE - PlayerMotor.BODY_RADIUS, 0.01)
	assert_float(motor.position.y - start.y).is_greater(20.0)


func test_the_map_edge_is_a_wall() -> void:
	var motor: PlayerMotor = _motor(["0 0"], Vector2i(0, 0))
	_hold(motor, Vector2.LEFT, 1.0)
	assert_float(motor.position.x).is_equal_approx(PlayerMotor.BODY_RADIUS, 0.01)


func test_stairs_take_the_hero_up_and_ledges_back_down() -> void:
	var motor: PlayerMotor = _motor(["0 1r 2 2"], Vector2i(0, 0))
	var drops: Array = []
	motor.dropped.connect(func(levels: int) -> void: drops.append(levels))
	_hold(motor, Vector2.RIGHT, 1.0)
	assert_that(motor.cell).is_equal(Vector2i(3, 0))
	assert_int(motor.level).is_equal(2)
	assert_array(drops).override_failure_message("stairs aren't a drop").is_empty()


func test_hopping_down_a_ledge_is_reported() -> void:
	var motor: PlayerMotor = _motor(["3 0 0"], Vector2i(0, 0))
	var drops: Array = []
	motor.dropped.connect(func(levels: int) -> void: drops.append(levels))
	_hold(motor, Vector2.RIGHT, 0.5)
	assert_array(drops).is_equal([3])
	assert_int(motor.level).is_equal(0)
	# One way: the ledge can't be climbed back up.
	_hold(motor, Vector2.LEFT, 1.0)
	assert_that(motor.cell).is_equal(Vector2i(1, 0))


func test_input_sets_facing_and_standing_still_keeps_it() -> void:
	var motor: PlayerMotor = _motor([_row("0", 6)], Vector2i(2, 0))
	_hold(motor, Vector2.LEFT, 0.1)
	_hold(motor, Vector2.ZERO, 0.1)
	assert_that(motor.facing).is_equal(Vector2.LEFT)


func test_sprinting_walks_faster_in_every_direction() -> void:
	for direction: Vector2 in PlayerMotor.DIRECTIONS:
		var motor: PlayerMotor = _motor(_open_rows(30), Vector2i(15, 15))
		motor.sprinting = true
		var start: Vector2 = motor.position
		_hold(motor, direction, 0.5)
		assert_float(motor.position.distance_to(start)).override_failure_message("sprinting %s" % direction).is_equal_approx(PlayerMotor.SPRINT_SPEED * 0.5, 0.5)
	var walker: PlayerMotor = _motor(_open_rows(30), Vector2i(15, 15))
	var from: Vector2 = walker.position
	_hold(walker, Vector2.RIGHT, 0.5)
	assert_float(walker.position.distance_to(from)).override_failure_message("walking").is_equal_approx(PlayerMotor.WALK_SPEED * 0.5, 0.5)


func test_sprint_doesnt_move_a_hero_mid_swing() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	motor.sprinting = true
	var start: Vector2 = motor.position
	motor.attack(Vector2i.DOWN, 0.3)
	_hold(motor, Vector2.RIGHT, 0.2)
	assert_that(motor.position).is_equal(start)


## The sword's slash, heavy blow and spin let him walk on (the user's word, 2026-12-03: "the
## hero cant attack while moving"): at walking pace even when sprinting, facing the swing.
func test_he_walks_on_through_the_swords_attacks_at_walking_pace() -> void:
	for kind: StringName in [AttackRules.SLASH, AttackRules.HEAVY, AttackRules.SPIN]:
		var motor: PlayerMotor = _motor([_row("0", 12)], Vector2i(3, 0))
		motor.sprinting = true
		var start: Vector2 = motor.position
		assert_bool(motor.attack(Vector2i.DOWN, 0.5, -1.0, kind)).is_true()
		_hold(motor, Vector2.RIGHT, 0.2)
		assert_bool(motor.is_attacking()).override_failure_message("%s still under way" % kind).is_true()
		assert_float(motor.position.x - start.x).override_failure_message("%s: walked at walking pace" % kind).is_equal_approx(PlayerMotor.WALK_SPEED * 0.2, 1.0)
		assert_float(motor.position.y).is_equal(start.y)
		assert_that(motor.facing).override_failure_message("%s: facing the swing" % kind).is_equal(Vector2.DOWN)


func test_a_swing_with_no_keys_held_stays_put() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	var start: Vector2 = motor.position
	motor.attack(Vector2i.DOWN, 0.3, -1.0, AttackRules.SLASH)
	_hold(motor, Vector2.ZERO, 0.2)
	assert_that(motor.position).is_equal(start)


## A tool's stroke or a shot (no attack of the sword's) still roots him.
func test_a_swing_roots_the_hero_and_keeps_their_facing_until_it_ends() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	var start: Vector2 = motor.position
	assert_bool(motor.attack(Vector2i.DOWN, 0.3)).is_true()
	assert_bool(motor.attack(Vector2i.DOWN, 0.3)).override_failure_message("one swing at a time").is_false()
	_hold(motor, Vector2.RIGHT, 0.2)
	assert_that(motor.position).override_failure_message("no walking mid-swing").is_equal(start)
	assert_that(motor.facing).is_equal(Vector2.DOWN)
	assert_that(motor.state_name).is_equal(PlayerMotor.ATTACK)
	_hold(motor, Vector2.RIGHT, 0.15)
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)
	assert_float(motor.position.x).is_greater(start.x)


func test_a_hit_knocks_the_hero_back_and_makes_them_invincible_for_a_while() -> void:
	var motor: PlayerMotor = _motor([_row("0", 10)], Vector2i(2, 0))
	var start: Vector2 = motor.position
	assert_bool(motor.take_hit(Vector2(32, 0))).is_true()
	assert_that(motor.state_name).is_equal(PlayerMotor.HURT)
	# The push lasts 32 / KNOCKBACK_SPEED = 0.2 s; input does nothing meanwhile.
	_hold(motor, Vector2.LEFT, 0.15)
	assert_float(motor.position.x).override_failure_message("pushed, input ignored").is_equal_approx(start.x + 24.0, 0.01)
	_hold(motor, Vector2.ZERO, 0.1)
	assert_float(motor.position.x).override_failure_message("pushed 32 px in all").is_equal_approx(start.x + 32.0, 0.01)
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)
	assert_bool(motor.take_hit(Vector2(32, 0))).override_failure_message("still invincible").is_false()
	_hold(motor, Vector2.ZERO, PlayerMotor.INVINCIBLE_TIME)
	assert_bool(motor.is_invincible()).is_false()
	assert_bool(motor.take_hit(Vector2(-16, 0))).is_true()


func test_knockback_stops_at_a_wall() -> void:
	var motor: PlayerMotor = _motor(["0 0 0s"], Vector2i(1, 0))
	motor.take_hit(Vector2(40, 0))
	_hold(motor, Vector2.ZERO, 0.4)
	assert_that(motor.cell).is_equal(Vector2i(1, 0))
	assert_float(motor.position.x).is_equal_approx(2.0 * PlayerMotor.TILE - PlayerMotor.BODY_RADIUS, 0.01)


func test_a_fallen_hero_lies_still_until_placed() -> void:
	var motor: PlayerMotor = _motor([_row("0", 6)], Vector2i(2, 0))
	motor.die()
	var at: Vector2 = motor.position
	_hold(motor, Vector2.RIGHT, 0.3)
	assert_that(motor.position).is_equal(at)
	assert_bool(motor.take_hit(Vector2(16, 0))).is_false()
	assert_bool(motor.attack(Vector2i.DOWN, 0.3)).is_false()
	motor.place(Vector2i(4, 0))
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)


## The lunge (attacks-shield-bow plan, step A) carries him the way he faces in the first part
## of the stroke, through the terrain rules, and he is rooted for the rest of it.
func test_a_lunge_carries_him_forward_and_stops_at_a_wall() -> void:
	var motor: PlayerMotor = _motor([_row("0", 10)], Vector2i(2, 0))
	var start: Vector2 = motor.position
	assert_bool(motor.attack(Vector2i.RIGHT, 0.38, -1.0, AttackRules.LUNGE, 14.0, 0.4)).is_true()
	assert_str(motor.attack_kind()).is_equal(String(AttackRules.LUNGE))
	_hold(motor, Vector2.LEFT, 0.2)
	assert_float(motor.position.x - start.x).override_failure_message("carried 14 px, input ignored").is_equal_approx(14.0, 0.01)
	_hold(motor, Vector2.ZERO, 0.2)
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)
	assert_float(motor.position.x - start.x).is_equal_approx(14.0, 0.01)
	var walled: PlayerMotor = _motor(["0 0s"], Vector2i(0, 0))
	walled.attack(Vector2i.RIGHT, 0.38, -1.0, AttackRules.LUNGE, 14.0, 0.4)
	_hold(walled, Vector2.ZERO, 0.4)
	assert_that(walled.cell).override_failure_message("a wall stops the lunge").is_equal(Vector2i(0, 0))


func test_charging_stands_him_still_and_only_turns_him() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	var start: Vector2 = motor.position
	assert_bool(motor.charge()).is_true()
	assert_bool(motor.is_charging()).is_true()
	assert_bool(motor.charge()).override_failure_message("already charging").is_false()
	_hold(motor, Vector2.RIGHT, 0.3)
	assert_that(motor.position).override_failure_message("no walking while charging").is_equal(start)
	assert_that(motor.facing).override_failure_message("but he turns").is_equal(Vector2.RIGHT)
	assert_bool(motor.attack(Vector2i.RIGHT, 0.5, -1.0, AttackRules.SPIN)).override_failure_message("the spin ends the charge").is_true()
	assert_str(motor.attack_kind()).is_equal(String(AttackRules.SPIN))
	_hold(motor, Vector2.ZERO, 0.55)
	motor.charge()
	motor.end_charge()
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)
	motor.charge()
	assert_bool(motor.take_hit(Vector2(16, 0))).override_failure_message("a hit lands on a charging hero").is_true()
	assert_bool(motor.is_charging()).is_false()


## The shield (attacks-shield-bow plan, step C): blocking turns him four ways and (since
## 2026-12-03) walks him at walking pace; a blocked blow shoves him a little, the shield stays up,
## and for a moment no blow lands.
func test_blocking_walks_him_turns_him_and_takes_blows_on_the_shield() -> void:
	var motor: PlayerMotor = _motor([_row("0", 10)], Vector2i(4, 0))
	motor.sprinting = true
	var walked_from: Vector2 = motor.position
	assert_bool(motor.block()).is_true()
	assert_bool(motor.attack(Vector2i.DOWN, 0.3)).override_failure_message("no swing behind the shield").is_false()
	_hold(motor, Vector2.RIGHT, 0.2)
	assert_float(motor.position.x - walked_from.x).override_failure_message("walking with the shield up, never sprinting").is_equal_approx(PlayerMotor.WALK_SPEED * 0.2, 1.0)
	assert_that(motor.facing).is_equal(Vector2.RIGHT)
	_hold(motor, Vector2(0.7, 0.7).normalized(), 0.05)
	assert_that(motor.facing).override_failure_message("a diagonal that matches keeps his way").is_equal(Vector2.RIGHT)
	var start: Vector2 = motor.position
	assert_bool(motor.take_blocked(Vector2(-10, 0), 0.3)).is_true()
	assert_bool(motor.take_blocked(Vector2(-10, 0), 0.3)).override_failure_message("guarded a moment").is_false()
	assert_bool(motor.take_hit(Vector2(-10, 0))).override_failure_message("no blow lands while guarded").is_false()
	_hold(motor, Vector2.ZERO, 0.2)
	assert_float(motor.position.x - start.x).override_failure_message("shoved 10 px").is_equal_approx(-10.0, 0.01)
	assert_bool(motor.is_blocking()).override_failure_message("the shield stays up").is_true()
	assert_bool(motor.is_invincible()).override_failure_message("no blinking for a block").is_false()
	_hold(motor, Vector2.ZERO, 0.15)
	assert_bool(motor.take_hit(Vector2(16, 0))).override_failure_message("a blow from behind lands").is_true()
	assert_bool(motor.is_blocking()).is_false()


func test_the_shield_is_raised_only_on_foot_and_lowered_again() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	motor.attack(Vector2i.DOWN, 0.3)
	assert_bool(motor.block()).override_failure_message("not mid-swing").is_false()
	_hold(motor, Vector2.ZERO, 0.35)
	assert_bool(motor.block()).is_true()
	assert_bool(motor.take_blocked(Vector2.ZERO, 0.0)).is_true()
	motor.end_block()
	assert_that(motor.state_name).is_equal(PlayerMotor.GROUND)
	assert_bool(motor.take_blocked(Vector2.ZERO, 0.3)).override_failure_message("only with the shield up").is_false()


func test_a_tools_stroke_is_no_attack_of_the_swords() -> void:
	var motor: PlayerMotor = _motor([_row("0", 8)], Vector2i(3, 0))
	motor.attack(Vector2i.DOWN, 0.3, 0.35)
	assert_str(motor.attack_kind()).is_equal("")


func _motor(rows: Array, start: Vector2i) -> PlayerMotor:
	var motor: PlayerMotor = PlayerMotor.new(TerrainQuery.new(HeightGrid.from_rows(PackedStringArray(rows))))
	motor.place(start)
	return motor


func _hold(motor: PlayerMotor, input: Vector2, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		motor.step(input, FRAME)


func _open_rows(count: int) -> Array:
	var rows: Array = []
	for i: int in count:
		rows.append(_row("0", 30))
	return rows


func _row(token: String, width: int) -> String:
	return (token + " ").repeat(width).strip_edges()
