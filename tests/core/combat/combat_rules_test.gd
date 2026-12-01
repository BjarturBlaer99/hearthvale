extends GdUnitTestSuite
## CombatRules: the sword's arc reaches only in front of where it is centred, as far as the sword
## is long from its grip (the sword plan, step 2: where the grip is, is SwordReach's), and never
## through a wall; circles touch, knockback points away from the blow, and the strongest held
## sword is chosen from its data.

const REACH: float = CombatRules.SWORD_LENGTH
const ARC: float = deg_to_rad(CombatRules.SWORD_ARC_DEGREES)

const ITEMS: Array = [
	{"id": "wooden_sword", "type": "weapon_melee", "stats": {"damage": 2}},
	{"id": "iron_sword", "type": "weapon_melee", "stats": {"damage": 4, "knockback": 50, "cooldown": 0.25}},
	{"id": "bow", "type": "weapon_ranged", "stats": {"damage": 9}},
]


func test_the_sword_arc_reaches_only_in_front() -> void:
	assert_bool(_arc(Vector2(0, -16))).override_failure_message("straight ahead").is_true()
	assert_bool(_arc(Vector2(10, -14))).override_failure_message("ahead and a little aside").is_true()
	assert_bool(_arc(Vector2(0, 16))).override_failure_message("behind").is_false()
	assert_bool(_arc(Vector2(16, 0))).override_failure_message("beside").is_false()
	assert_bool(_arc(Vector2(0, -35))).override_failure_message("out of reach").is_false()


func test_the_sword_is_20_long_from_its_grip() -> void:
	assert_float(CombatRules.SWORD_LENGTH).override_failure_message("the picture's grip to point (the sword plan's D5)").is_equal(20.0)
	assert_float(CombatRules.SWORD_ARC_DEGREES).override_failure_message("the arc's width is as it was").is_equal(120.0)
	# A target of radius 6 (a monster, a weed, a crystal) a cell or two from the grip.
	assert_bool(_arc(Vector2(0, -16))).override_failure_message("the next cell").is_true()
	assert_bool(_arc(Vector2(16, -16))).override_failure_message("the next cell aslant").is_true()
	assert_bool(_arc(Vector2(0, -32))).override_failure_message("two cells from the grip: out (how high his paw is decides the rest)").is_false()
	assert_bool(_arc(Vector2(16, -32))).override_failure_message("two ahead and one aside: still out").is_false()
	assert_bool(_arc(Vector2(0, -48))).override_failure_message("three cells ahead").is_false()
	assert_bool(_arc(Vector2(32, -16))).override_failure_message("two aside").is_false()


func test_a_blow_stops_at_a_wall_between() -> void:
	var walls: Dictionary = {Vector2i(0, 1): true}
	var blocks: Callable = func(cell: Vector2i) -> bool: return walls.has(cell)
	# From the middle of cell (0, 2) up to the middle of (0, 0), with the wall at (0, 1) between.
	assert_bool(CombatRules.clear_between(Vector2(8, 40), Vector2(8, 8), blocks)).override_failure_message("through the wall").is_false()
	assert_bool(CombatRules.clear_between(Vector2(24, 40), Vector2(24, 8), blocks)).override_failure_message("beside the wall").is_true()
	assert_bool(CombatRules.clear_between(Vector2(8, 24), Vector2(8, 8), func(_c: Vector2i) -> bool: return true)) \
			.override_failure_message("next to each other: no cell between, whatever the ends are").is_true()


func test_a_blow_aslant_passes_a_corner_but_not_the_seam_of_two_walls() -> void:
	# Hero in (0, 1), target in (1, 0) a little off its middle; (0, 0) is a wall the line grazes.
	var corner: Callable = func(cell: Vector2i) -> bool: return cell == Vector2i(0, 0)
	assert_bool(CombatRules.clear_between(Vector2(8, 24), Vector2(24, 6), corner)).override_failure_message("a corner grazed").is_true()
	# Hero in (0, 0), target in (1, 2), the wall row 1 whole: the line crosses from (0, 1) to (1, 1)
	# at the edge they share, near it all the way, as a graze of either alone would be.
	var row: Callable = func(cell: Vector2i) -> bool: return cell.y == 1
	assert_bool(CombatRules.clear_between(Vector2(8, 8), Vector2(24, 40), row)).override_failure_message("the seam of two walls").is_false()


func test_circles_touch_when_closer_than_their_radii() -> void:
	assert_bool(CombatRules.circles_touch(Vector2.ZERO, 5.0, Vector2(10, 0), 6.0)).is_true()
	assert_bool(CombatRules.circles_touch(Vector2.ZERO, 5.0, Vector2(11, 0), 6.0)).is_false()


func test_knockback_points_away_from_the_blow() -> void:
	assert_that(CombatRules.push(Vector2.ZERO, Vector2(3, 4), 10.0)).is_equal(Vector2(6, 8))
	assert_that(CombatRules.push(Vector2(5, 5), Vector2(5, 5), 8.0, Vector2.LEFT)).override_failure_message("same spot: the fallback").is_equal(Vector2(-8, 0))


func test_the_strongest_held_sword_is_chosen() -> void:
	assert_dict(CombatRules.best_melee_weapon([], ITEMS)).is_empty()
	assert_str(_best([{"id": &"wooden_sword", "count": 1}])).is_equal("wooden_sword")
	assert_str(_best([{"id": &"wooden_sword", "count": 1}, {"id": &"iron_sword", "count": 1}])).is_equal("iron_sword")
	assert_str(_best([{"id": &"iron_sword", "count": 0}, {"id": &"wooden_sword", "count": 1}])).is_equal("wooden_sword")
	assert_dict(CombatRules.best_melee_weapon([{"id": &"bow", "count": 1}], ITEMS)).override_failure_message("a bow isn't a sword").is_empty()


func test_weapon_stats_fill_in_what_the_data_leaves_out() -> void:
	var stats: Dictionary = CombatRules.weapon_stats(ITEMS[0])
	assert_int(stats["damage"]).is_equal(2)
	assert_float(stats["knockback"]).is_equal(0.0)
	assert_float(stats["cooldown"]).is_equal(0.3)
	assert_float(CombatRules.weapon_stats(ITEMS[1])["cooldown"]).is_equal(0.25)


func test_a_circle_over_the_slices_edge_is_touched() -> void:
	# The sword plan, step 2: a narrow slice (the heavy blow's 60 degrees) pointing right; a
	# target whose middle is outside it but whose own circle reaches over its lower edge counts.
	var narrow: float = deg_to_rad(60.0)
	var edge: Vector2 = Vector2.RIGHT.rotated(narrow / 2.0)
	var across: Vector2 = edge.orthogonal()
	var touching: Vector2 = edge * 10.0 - across * 5.5
	var apart: Vector2 = edge * 10.0 - across * 6.5
	assert_float(rad_to_deg(absf(Vector2.RIGHT.angle_to(touching)))).override_failure_message("its middle outside the slice").is_greater(30.0)
	assert_bool(CombatRules.in_arc(Vector2.ZERO, Vector2.RIGHT, narrow, REACH, touching, 6.0)).override_failure_message("5.5 px off the edge, radius 6").is_true()
	assert_bool(CombatRules.in_arc(Vector2.ZERO, Vector2.RIGHT, narrow, REACH, apart, 6.0)).override_failure_message("6.5 px off the edge").is_false()
	# Past the edge's end it is the reach that counts, as at the point.
	assert_bool(CombatRules.in_arc(Vector2.ZERO, Vector2.RIGHT, narrow, REACH, edge * (REACH + 5.5), 6.0)).is_true()
	assert_bool(CombatRules.in_arc(Vector2.ZERO, Vector2.RIGHT, narrow, REACH, edge * (REACH + 6.5), 6.0)).is_false()
	# Over the middle of the slice: always.
	assert_bool(CombatRules.in_arc(Vector2.ZERO, Vector2.RIGHT, narrow, REACH, Vector2(-3, 2), 6.0)).is_true()


func _arc(target: Vector2) -> bool:
	return CombatRules.in_arc(Vector2.ZERO, Vector2.UP, ARC, REACH, target, 6.0)


func _best(stacks: Array) -> String:
	return str(CombatRules.best_melee_weapon(stacks, ITEMS).get("id", ""))
