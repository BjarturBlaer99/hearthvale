extends GdUnitTestSuite
## SwordReach (the sword plan, step 2, 2026-12-01; the user's D4 to D6): the hit is the drawn
## blade. For each attack and facing, at every angle across its arc, the sword's point lies the
## hit's radius from its centre, a target just inside the point is hit and one just past it is
## missed; the side's grips mirror; the data's grips are the defaults, on his body, and as long
## as the picture.

const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const TARGET: float = 6.0

var _reach: SwordReach


func before_test() -> void:
	_reach = SwordReach.new()


func test_the_point_lies_the_radius_from_the_centre_at_every_angle() -> void:
	for attack: StringName in AttackRules.ATTACKS:
		for facing: Vector2 in FACINGS:
			var centre: Vector2 = _reach.centre(attack, facing)
			for angle: float in _angles(attack, facing):
				var tip: Vector2 = _reach.tip(attack, facing, angle)
				assert_float(tip.distance_to(centre)).override_failure_message("%s facing %s at %.0f deg" % [attack, facing, rad_to_deg(angle)]) \
						.is_equal_approx(_reach.radius(attack), 0.0001)


func test_a_target_just_inside_the_point_is_hit_and_just_past_it_missed() -> void:
	for attack: StringName in AttackRules.ATTACKS:
		for facing: Vector2 in FACINGS:
			for angle: float in _angles(attack, facing):
				var tip: Vector2 = _reach.tip(attack, facing, angle)
				var out: Vector2 = Vector2.RIGHT.rotated(angle)
				var what: String = "%s facing %s at %.0f deg" % [attack, facing, rad_to_deg(angle)]
				# The target's own circle reaches 0.5 px inside the point, or stops 0.5 px past it.
				assert_bool(_reach.hits(attack, facing, tip + out * (TARGET - 0.5), TARGET)).override_failure_message("%s: inside" % what).is_true()
				assert_bool(_reach.hits(attack, facing, tip + out * (TARGET + 0.5), TARGET)).override_failure_message("%s: past" % what).is_false()


func test_the_slice_is_centred_on_the_strikes_paw_and_the_spin_on_his_middle() -> void:
	for attack: StringName in [AttackRules.SLASH, AttackRules.HEAVY, AttackRules.LUNGE]:
		for facing: Vector2 in FACINGS:
			assert_that(_reach.centre(attack, facing)).override_failure_message("%s facing %s" % [attack, facing]) \
					.is_equal(_reach.grip(attack, facing, SwordReach.STRIKE))
		assert_float(_reach.radius(attack)).override_failure_message("as long as the sword").is_equal(SwordArt.LENGTH)
	assert_that(_reach.centre(AttackRules.SPIN, Vector2.LEFT)).is_equal(Vector2(0, -8))
	assert_float(_reach.radius(AttackRules.SPIN)).override_failure_message("the paw 8 out, and the sword").is_equal(28.0)
	assert_that(_reach.blade_grip(AttackRules.SPIN, Vector2.DOWN, 0, 0.0)).override_failure_message("the paw along the blade").is_equal(Vector2(8, -8))


func test_the_side_facing_right_mirrors_facing_left() -> void:
	for attack: StringName in [AttackRules.SLASH, AttackRules.HEAVY, AttackRules.LUNGE]:
		for step: int in 3:
			var left: Vector2 = _reach.grip(attack, Vector2.LEFT, step)
			assert_that(_reach.grip(attack, Vector2.RIGHT, step)).override_failure_message("%s, picture %d" % [attack, step]).is_equal(Vector2(-left.x, left.y))
	var held: Vector2 = _reach.charge_grip(Vector2.LEFT)
	assert_that(_reach.charge_grip(Vector2.RIGHT)).is_equal(Vector2(-held.x, held.y))


func test_the_games_grips_are_the_defaults_and_on_his_body() -> void:
	var from_data: SwordReach = SwordReach.new(AttackRules.new(DataRegistry.get_rules(DataRegistry.RULES_ATTACKS)))
	for attack: StringName in AttackRules.ATTACKS:
		assert_float(from_data.length(attack)).override_failure_message("one sword, one length (D6, D11)").is_equal(SwordArt.LENGTH)
		assert_float(from_data.arc(attack)).is_equal(_reach.arc(attack))
		for facing: Vector2 in FACINGS:
			for step: int in 3:
				var grip: Vector2 = from_data.grip(attack, facing, step)
				var what: String = "%s facing %s, picture %d" % [attack, facing, step]
				assert_that(grip).override_failure_message(what).is_equal(_reach.grip(attack, facing, step))
				# Inside his 32x32 frame, above his soles: a paw, not a point in the air.
				assert_float(grip.x).override_failure_message(what).is_between(-float(PlayerAnimator.FEET.x), float(PlayerAnimator.FRAME_SIZE.x - PlayerAnimator.FEET.x))
				assert_float(grip.y).override_failure_message(what).is_between(-float(PlayerAnimator.FEET.y), 0.0)
	for facing: Vector2 in FACINGS:
		assert_that(from_data.charge_grip(facing)).is_equal(_reach.charge_grip(facing))
	assert_that(from_data.spin_centre()).is_equal(_reach.spin_centre())
	assert_float(from_data.spin_out()).is_equal(_reach.spin_out())


func test_a_slash_reaches_a_cell_every_way_and_two_only_up() -> void:
	# A slime's hurt box (radius 6, 3 px above its feet) at the middle of a cell, from his feet.
	var foe: Vector2 = Vector2(0, -3)
	for facing: Vector2 in FACINGS:
		assert_bool(_reach.hits(AttackRules.SLASH, facing, facing * 16.0 + foe, TARGET)).override_failure_message("a cell %s" % facing).is_true()
	assert_bool(_reach.hits(AttackRules.SLASH, Vector2.LEFT, Vector2.LEFT * 32.0 + foe, TARGET)).override_failure_message("two cells left").is_false()
	assert_bool(_reach.hits(AttackRules.SLASH, Vector2.RIGHT, Vector2.RIGHT * 32.0 + foe, TARGET)).override_failure_message("two cells right").is_false()
	assert_bool(_reach.hits(AttackRules.SLASH, Vector2.DOWN, Vector2.DOWN * 32.0 + foe, TARGET)).override_failure_message("two cells down").is_false()
	assert_bool(_reach.hits(AttackRules.SLASH, Vector2.UP, Vector2.UP * 32.0 + foe, TARGET)).override_failure_message("two cells up: the paw is high").is_true()


func test_missing_grips_are_named() -> void:
	var data: Dictionary = (DataRegistry.get_rules(DataRegistry.RULES_ATTACKS) as Dictionary).duplicate(true)
	assert_array(Array(AttackRules.problems(data))).is_empty()
	data["attacks"]["slash"].erase("grip")
	data["attacks"]["lunge"]["grip"]["up"] = [[0, -14], [1]]
	data["attacks"]["spin"]["grip"] = {"out": 8}
	(data["charge"] as Dictionary).erase("grip")
	var problems: String = "\n".join(AttackRules.problems(data))
	assert_str(problems).contains("'slash' needs 'grip'")
	assert_str(problems).contains("'lunge' needs 'grip'")
	assert_str(problems).contains("'spin' needs 'grip'")
	assert_str(problems).contains("'charge' needs 'grip'")


## Every 5 degrees across the attack's arc facing `facing`, its edges just inside (radians).
func _angles(attack: StringName, facing: Vector2) -> Array[float]:
	var half: float = _reach.arc(attack) / 2.0
	var out: Array[float] = []
	var degrees: float = -half
	while degrees <= half + 0.001:
		out.append(facing.angle() + deg_to_rad(clampf(degrees, -half + 0.01, half - 0.01)))
		degrees += 5.0
	return out
