extends GdUnitTestSuite
## PlayerAnimator: which way the sprite faces, the six-frame walk and run cycles, the blink and
## the breath while standing, the poses (a three-frame swing, an item held up, fallen) and the
## sheet region. Also that its columns are the ones art/sheets.json lists for the hero's sheet,
## and that every frame of the sheet is painted and stands on his feet's row (farm-look plan,
## phase E: the art pack's 32x32 frame, the short hero's soles on row 23).

const DIAGONAL: float = 0.70710678
const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")
const SHEET: String = "res://gameplay/player/player_sheet.png"
const W: int = 32
const H: int = 32

var _anim: PlayerAnimator


func before_test() -> void:
	_anim = PlayerAnimator.new()


func test_faces_the_way_the_hero_moves() -> void:
	_anim.update(Vector2.UP, 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.UP)
	_anim.update(Vector2.LEFT, 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.SIDE)
	assert_bool(_anim.shows_flipped()).is_false()
	_anim.update(Vector2.RIGHT, 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.SIDE)
	assert_bool(_anim.shows_flipped()).is_true()
	_anim.update(Vector2.DOWN, 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.DOWN)
	assert_bool(_anim.shows_flipped()).is_false()


func test_a_diagonal_keeps_a_facing_that_matches_it() -> void:
	_anim.update(Vector2.RIGHT, 1.0)
	_anim.update(Vector2(DIAGONAL, DIAGONAL), 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.SIDE)
	assert_bool(_anim.flip_h).is_true()
	_anim.update(Vector2.UP, 1.0)
	_anim.update(Vector2(DIAGONAL, -DIAGONAL), 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.UP)


func test_a_diagonal_that_matches_nothing_faces_up_or_down() -> void:
	_anim.update(Vector2.LEFT, 1.0)
	_anim.update(Vector2(DIAGONAL, DIAGONAL), 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.DOWN)
	_anim.update(Vector2(-DIAGONAL, -DIAGONAL), 1.0)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.UP)


func test_standing_still_shows_the_idle_frame_and_keeps_facing() -> void:
	_anim.update(Vector2.LEFT, PlayerAnimator.STRIDE)
	assert_int(_anim.frame()).is_equal(PlayerAnimator.WALK_1)
	_anim.update(Vector2.LEFT, 0.0)
	assert_int(_anim.frame()).is_equal(PlayerAnimator.IDLE)
	assert_that(_anim.facing).is_equal(PlayerAnimator.Facing.SIDE)


func test_the_walk_cycle_has_six_frames_and_advances_with_distance_travelled() -> void:
	_anim.update(Vector2.DOWN, 0.5)
	assert_int(_anim.frame()).override_failure_message("setting off: legs passing, not a jump to a full step").is_equal(PlayerAnimator.WALK_6)
	_anim = PlayerAnimator.new()
	var frames: Array = []
	var bobs: Array = []
	for i: int in 7:
		_anim.update(Vector2.DOWN, PlayerAnimator.STRIDE)
		frames.append(_anim.frame())
		bobs.append(_anim.bob())
	assert_array(frames).is_equal([
		PlayerAnimator.WALK_1, PlayerAnimator.WALK_2, PlayerAnimator.WALK_3,
		PlayerAnimator.WALK_4, PlayerAnimator.WALK_5, PlayerAnimator.WALK_6, PlayerAnimator.WALK_1,
	])
	assert_array(bobs).override_failure_message("a dip as the weight comes onto each foot").is_equal([0, 1, 0, 0, 1, 0, 0])
	assert_int(PlayerAnimator.CYCLE.size()).is_equal(6)
	assert_float(PlayerAnimator.STRIDE * PlayerAnimator.CYCLE.size()).override_failure_message("a cycle covers the ground it did with four frames").is_equal_approx(28.0, 0.01)
	var slow: PlayerAnimator = PlayerAnimator.new()
	slow.update(Vector2.DOWN, PlayerAnimator.STRIDE * 0.5)
	assert_int(slow.frame()).is_equal(PlayerAnimator.WALK_6)
	slow.update(Vector2.DOWN, PlayerAnimator.STRIDE * 0.5)
	assert_int(slow.frame()).is_equal(PlayerAnimator.WALK_1)


func test_standing_the_hero_blinks_now_and_then() -> void:
	var blinks: int = 0
	var blinking: bool = false
	var longest: float = 0.0
	var run: float = 0.0
	var step: float = 1.0 / 60.0
	for i: int in roundi(PlayerAnimator.BLINK_EVERY * 3.0 / step):
		_anim.tick(step)
		var now: bool = _anim.frame() == PlayerAnimator.BLINK
		if now and not blinking:
			blinks += 1
		run = run + step if now else 0.0
		longest = maxf(longest, run)
		blinking = now
	assert_int(blinks).is_equal(3)
	assert_float(longest).override_failure_message("a blink is brief").is_less(0.25)
	_anim.update(Vector2.DOWN, 1.0)
	for i: int in roundi(PlayerAnimator.BLINK_EVERY / step):
		_anim.tick(step)
		assert_bool(_anim.frame() == PlayerAnimator.BLINK).override_failure_message("no blinking mid-stride").is_false()


func test_standing_the_hero_breathes() -> void:
	var out: float = 0.0
	var step: float = 1.0 / 60.0
	var changes: int = 0
	var last: int = PlayerAnimator.IDLE
	for i: int in roundi(PlayerAnimator.BREATH_EVERY * 2.0 / step):
		_anim.tick(step)
		var now: int = _anim.frame()
		assert_bool(now in [PlayerAnimator.IDLE, PlayerAnimator.BREATHE, PlayerAnimator.BLINK]).is_true()
		if now == PlayerAnimator.BREATHE:
			out += step
		if now != last and now != PlayerAnimator.BLINK and last != PlayerAnimator.BLINK:
			changes += 1
		last = now
	assert_float(out).override_failure_message("out for part of each breath").is_between(PlayerAnimator.BREATH_OUT, PlayerAnimator.BREATH_OUT * 2.0 + 0.1)
	assert_int(changes).override_failure_message("slow, not a twitch").is_less_equal(4)
	assert_float(PlayerAnimator.BREATH_OUT).is_less(PlayerAnimator.BREATH_EVERY / 2.0)


func test_sprinting_uses_the_run_cycle_with_a_longer_stride() -> void:
	_anim.sprinting = true
	_anim.update(Vector2.LEFT, 0.5)
	var seen: Array[int] = [_anim.frame()]
	for i: int in 6:
		_anim.update(Vector2.LEFT, PlayerAnimator.RUN_STRIDE)
		seen.append(_anim.frame())
	assert_array(seen).is_equal([
		PlayerAnimator.RUN_6, PlayerAnimator.RUN_1, PlayerAnimator.RUN_2, PlayerAnimator.RUN_3,
		PlayerAnimator.RUN_4, PlayerAnimator.RUN_5, PlayerAnimator.RUN_6,
	])
	assert_int(PlayerAnimator.RUN_CYCLE.size()).is_equal(PlayerAnimator.CYCLE.size())
	assert_float(PlayerAnimator.RUN_STRIDE).override_failure_message("a running step covers more ground").is_greater(PlayerAnimator.STRIDE)
	_anim.update(Vector2.LEFT, PlayerAnimator.RUN_STRIDE)
	assert_int(_anim.bob()).override_failure_message("no dip on the step itself").is_equal(0)
	_anim.update(Vector2.LEFT, PlayerAnimator.RUN_STRIDE)
	assert_int(_anim.bob()).override_failure_message("the run dips as the weight comes down too").is_equal(1)
	_anim.sprinting = false
	assert_int(_anim.frame()).override_failure_message("slowing to a walk keeps the same step").is_equal(PlayerAnimator.WALK_2)


func test_a_swing_has_a_wind_up_a_slash_and_a_follow_through() -> void:
	_anim.pose = PlayerAnimator.Pose.ATTACK
	var by_progress: Dictionary = {
		0.0: PlayerAnimator.WINDUP, 0.1: PlayerAnimator.WINDUP,
		0.2: PlayerAnimator.ATTACK, 0.5: PlayerAnimator.ATTACK,
		0.6: PlayerAnimator.FOLLOW, 0.9: PlayerAnimator.FOLLOW, 1.0: PlayerAnimator.FOLLOW,
	}
	for progress: float in by_progress:
		_anim.attack_progress = progress
		assert_int(_anim.frame()).override_failure_message("at %.1f" % progress).is_equal(int(by_progress[progress]))
	assert_float(PlayerAnimator.WINDUP_UNTIL).override_failure_message("the wind-up is short").is_less(0.25)
	assert_float(PlayerAnimator.FOLLOW_FROM - PlayerAnimator.WINDUP_UNTIL).override_failure_message("the slash is the longest of the three").is_greater(1.0 - PlayerAnimator.FOLLOW_FROM)


func test_hurt_and_landing_have_poses_of_their_own() -> void:
	_anim.update(Vector2.UP, PlayerAnimator.STRIDE)
	_anim.pose = PlayerAnimator.Pose.HURT
	assert_that(_anim.region()).override_failure_message("flinching, in the facing's own row").is_equal(Rect2(PlayerAnimator.HURT * W, H, W, H))
	_anim.pose = PlayerAnimator.Pose.LAND
	assert_int(_anim.frame()).override_failure_message("knees bent").is_equal(PlayerAnimator.BREATHE)
	assert_int(_anim.bob()).is_equal(0)


func test_poses_override_walking_and_standing() -> void:
	_anim.update(Vector2.LEFT, PlayerAnimator.STRIDE)
	_anim.pose = PlayerAnimator.Pose.ATTACK
	assert_int(_anim.frame()).is_equal(PlayerAnimator.ATTACK)
	assert_int(_anim.bob()).override_failure_message("no bob in a pose").is_equal(0)
	assert_that(_anim.region()).override_failure_message("attacking shows the facing's own row").is_equal(Rect2(PlayerAnimator.ATTACK * W, 2 * H, W, H))
	_anim.pose = PlayerAnimator.Pose.FALLEN
	assert_int(_anim.frame()).is_equal(PlayerAnimator.FALLEN)
	_anim.pose = PlayerAnimator.Pose.NONE
	assert_int(_anim.frame()).is_equal(PlayerAnimator.WALK_1)


func test_an_item_is_always_held_up_facing_front() -> void:
	_anim.update(Vector2.RIGHT, 0.0)
	assert_bool(_anim.shows_flipped()).is_true()
	_anim.pose = PlayerAnimator.Pose.HOLD
	assert_that(_anim.region()).is_equal(Rect2(PlayerAnimator.HOLD * W, 0, W, H))
	assert_bool(_anim.shows_flipped()).override_failure_message("the front view isn't mirrored").is_false()
	_anim.pose = PlayerAnimator.Pose.NONE
	assert_that(_anim.facing).override_failure_message("and the hero faces as before afterwards").is_equal(PlayerAnimator.Facing.SIDE)
	assert_bool(_anim.shows_flipped()).is_true()


func test_region_picks_the_frame_and_row() -> void:
	assert_that(PlayerAnimator.FRAME_SIZE).override_failure_message("the art pack's frame, two cells square").is_equal(Vector2i(W, H))
	assert_that(PlayerAnimator.FEET).override_failure_message("his feet in its middle, room below them").is_equal(Vector2i(16, 24))
	_anim.update(Vector2.UP, PlayerAnimator.STRIDE)
	assert_that(_anim.region()).is_equal(Rect2(PlayerAnimator.WALK_1 * W, H, W, H))
	_anim.update(Vector2.LEFT, 0.0)
	assert_that(_anim.region()).is_equal(Rect2(0, 2 * H, W, H))


func test_the_columns_are_the_ones_the_sheet_list_names() -> void:
	var tool: Dictionary = ArtSheets.sheet("player_sheet")
	var columns: Array = tool["frames"]
	var named: Dictionary = {
		"idle": PlayerAnimator.IDLE, "blink": PlayerAnimator.BLINK,
		"walk_1": PlayerAnimator.WALK_1, "walk_2": PlayerAnimator.WALK_2, "walk_3": PlayerAnimator.WALK_3,
		"walk_4": PlayerAnimator.WALK_4, "walk_5": PlayerAnimator.WALK_5, "walk_6": PlayerAnimator.WALK_6,
		"windup": PlayerAnimator.WINDUP, "slash": PlayerAnimator.ATTACK, "follow": PlayerAnimator.FOLLOW,
		"hold": PlayerAnimator.HOLD, "fallen": PlayerAnimator.FALLEN,
	}
	assert_int(columns.size()).is_equal(PlayerAnimator.COLUMNS)
	for column: String in named:
		assert_int(columns.find(column)).override_failure_message(column).is_equal(int(named[column]))
	assert_array(tool["rows"]).override_failure_message("rows in Facing order").is_equal(["down", "up", "side"])
	var sheet: Texture2D = load(SHEET)
	assert_that(Vector2i(sheet.get_size())).is_equal(Vector2i(PlayerAnimator.COLUMNS * W, 3 * H))
	var image: Image = sheet.get_image()
	for row: int in 3:
		for column: int in PlayerAnimator.COLUMNS:
			var painted: int = 0
			var lowest: int = -1
			for y: int in H:
				for x: int in W:
					if image.get_pixel(column * W + x, row * H + y).a > 0.0:
						painted += 1
						lowest = y
			assert_int(painted).override_failure_message("row %d column %d is painted" % [row, column]).is_greater(40)
			# Nobody floats: his soles are on the row above his feet, or a lunge or a fall reaches lower.
			assert_int(lowest).override_failure_message("row %d column %d stands on his feet" % [row, column]).is_between(PlayerAnimator.FEET.y - 1, PlayerAnimator.FEET.y + 3)


func test_the_work_poses_are_the_four_columns_before_the_attacks() -> void:
	var columns: Array = ArtSheets.frames("player_sheet")
	for pose: StringName in PlayerAnimator.WORK_COLUMNS:
		assert_int(columns.find(String(pose))).override_failure_message(String(pose)).is_equal(int(PlayerAnimator.WORK_COLUMNS[pose]))
	assert_int(PlayerAnimator.REACH).override_failure_message("the last of the first 25 columns").is_equal(24)
	assert_int(PlayerAnimator.HEAVY_RAISE).override_failure_message("the attacks after it").is_equal(PlayerAnimator.REACH + 1)
	_anim.update(Vector2.LEFT, 0.0)
	_anim.pose = PlayerAnimator.Pose.WORK
	_anim.work_pose = &"strike"
	assert_that(_anim.region()).is_equal(Rect2(PlayerAnimator.STRIKE * W, 2 * H, W, H))
	_anim.work_pose = &"reach"
	assert_int(_anim.frame()).is_equal(PlayerAnimator.REACH)
	assert_int(_anim.bob()).is_equal(0)


## The sword's other attacks (attacks-shield-bow plan, step B): their own columns at the end of
## each row, named in art/sheets.json in the order they stand.
func test_the_swords_other_attacks_have_columns_of_their_own() -> void:
	var columns: Array = ArtSheets.frames("player_sheet")
	var named: Dictionary = {
		"heavy_raise": PlayerAnimator.HEAVY_RAISE, "heavy_blow": PlayerAnimator.HEAVY_BLOW, "heavy_follow": PlayerAnimator.HEAVY_FOLLOW,
		"charge": PlayerAnimator.CHARGE, "spin_1": PlayerAnimator.SPIN_1, "spin_4": PlayerAnimator.SPIN_4,
		"lunge_back": PlayerAnimator.LUNGE_BACK, "lunge": PlayerAnimator.LUNGE, "lunge_recover": PlayerAnimator.LUNGE_RECOVER,
	}
	for column: String in named:
		assert_int(columns.find(column)).override_failure_message(column).is_equal(int(named[column]))
	assert_int(PlayerAnimator.BOW_LOOSE).override_failure_message("the last column").is_equal(PlayerAnimator.COLUMNS - 1)
	for pose: StringName in PlayerAnimator.BOW_COLUMNS:
		assert_int(columns.find("bow_" + String(pose))).is_equal(int(PlayerAnimator.BOW_COLUMNS[pose]))
	assert_int(columns.find("block")).is_equal(PlayerAnimator.BLOCK)
	assert_int(columns.find("block_hit")).is_equal(PlayerAnimator.BLOCK_HIT)
	assert_int(PlayerAnimator.SPIN_4 - PlayerAnimator.SPIN_1 + 1).is_equal(PlayerAnimator.SPIN_FRAMES)
	_anim.pose = PlayerAnimator.Pose.ATTACK
	_anim.attack_kind = AttackRules.HEAVY
	var heavy: Dictionary = {0.0: PlayerAnimator.HEAVY_RAISE, 0.3: PlayerAnimator.HEAVY_RAISE, 0.4: PlayerAnimator.HEAVY_BLOW,
		0.7: PlayerAnimator.HEAVY_BLOW, 0.8: PlayerAnimator.HEAVY_FOLLOW, 1.0: PlayerAnimator.HEAVY_FOLLOW}
	for progress: float in heavy:
		_anim.attack_progress = progress
		assert_int(_anim.frame()).override_failure_message("heavy at %.1f" % progress).is_equal(int(heavy[progress]))
	_anim.attack_kind = AttackRules.LUNGE
	var lunge: Dictionary = {0.1: PlayerAnimator.LUNGE_BACK, 0.3: PlayerAnimator.LUNGE, 0.8: PlayerAnimator.LUNGE_RECOVER}
	for progress: float in lunge:
		_anim.attack_progress = progress
		assert_int(_anim.frame()).override_failure_message("lunge at %.1f" % progress).is_equal(int(lunge[progress]))
	_anim.attack_kind = AttackRules.SLASH
	_anim.attack_progress = 0.1
	assert_int(_anim.frame()).override_failure_message("the slash as it was").is_equal(PlayerAnimator.WINDUP)
	_anim.pose = PlayerAnimator.Pose.CHARGE
	_anim.update(Vector2.LEFT, 0.0)
	assert_int(_anim.frame()).is_equal(PlayerAnimator.CHARGE)
	_anim.pose = PlayerAnimator.Pose.BLOCK
	assert_int(_anim.frame()).override_failure_message("the shield held up").is_equal(PlayerAnimator.BLOCK)
	_anim.pose = PlayerAnimator.Pose.BLOCK_HIT
	assert_int(_anim.frame()).override_failure_message("and jolted").is_equal(PlayerAnimator.BLOCK_HIT)
	assert_int(_anim.bob()).is_equal(0)
	assert_int(_anim.row()).override_failure_message("the charge in each facing").is_equal(int(PlayerAnimator.Facing.SIDE))


func test_the_spin_turns_once_from_the_frame_that_faces_his_way() -> void:
	_anim.pose = PlayerAnimator.Pose.ATTACK
	_anim.attack_kind = AttackRules.SPIN
	# [his facing, mirrored, the spin's first frame]: front, then turned left, back, turned right.
	for start: Array in [[Vector2.DOWN, 0], [Vector2.LEFT, 1], [Vector2.UP, 2], [Vector2.RIGHT, 3]]:
		_anim.update(start[0], 0.0)
		for quarter: int in 4:
			_anim.attack_progress = (quarter + 0.5) / 4.0
			var expected: int = PlayerAnimator.SPIN_1 + (int(start[1]) + quarter) % PlayerAnimator.SPIN_FRAMES
			assert_int(_anim.frame()).override_failure_message("facing %s, quarter %d" % [start[0], quarter]).is_equal(expected)
			assert_int(_anim.row()).override_failure_message("the front row's frames").is_equal(int(PlayerAnimator.Facing.DOWN))
			assert_bool(_anim.shows_flipped()).is_false()
	_anim.attack_progress = 1.0
	assert_int(_anim.frame()).override_failure_message("the turn's end").is_equal(PlayerAnimator.SPIN_1 + (3 + 3) % 4)
	_anim.update(Vector2.UP, 0.0)
	assert_int(int(_anim.facing)).override_failure_message("his facing is his own after").is_equal(int(PlayerAnimator.Facing.UP))


## The bow drawn and loosed (attacks-shield-bow plan, step D): the draw, the full draw until the
## arrow leaves (the motor's blow), then the loose, in each facing.
func test_a_shot_of_the_bow_draws_holds_and_looses() -> void:
	_anim.pose = PlayerAnimator.Pose.ATTACK
	_anim.attack_kind = BowShot.KIND
	_anim.attack_blow = 1.0 / 3.0
	var shot: Dictionary = {0.0: PlayerAnimator.BOW_DRAW, 0.1: PlayerAnimator.BOW_DRAW, 0.2: PlayerAnimator.BOW_FULL,
		0.34: PlayerAnimator.BOW_LOOSE, 1.0: PlayerAnimator.BOW_LOOSE}
	for progress: float in shot:
		_anim.attack_progress = progress
		assert_int(_anim.frame()).override_failure_message("the bow at %.2f" % progress).is_equal(int(shot[progress]))
	_anim.update(Vector2.UP, 0.0)
	assert_int(_anim.row()).override_failure_message("in his facing").is_equal(int(PlayerAnimator.Facing.UP))
