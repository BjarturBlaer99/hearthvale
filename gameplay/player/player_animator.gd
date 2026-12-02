class_name PlayerAnimator
extends RefCounted
## Chooses the frame of the hero's sheet to show (gameplay/player/player_sheet.png, its
## columns listed in art/sheets.json). Pure, so it is unit-tested: tell it how the hero
## moved each frame (update), let time pass (tick) and set a pose, then read region(),
## shows_flipped() and bob().
##
## Facing follows movement, four ways. A diagonal keeps the current facing when it matches
## one of its two directions (as in classic top-down Zeldas), otherwise faces up or down.
## - Walking: a six-frame cycle (legs passing, a step, the weight coming down, then the same on
##   the other foot) that advances by distance travelled, so it keeps pace with walking and
##   sprinting alike. Sprinting uses the leaning run frames and a longer stride.
## - Standing: idle, breathing out every BREATH_EVERY seconds, with a blink every BLINK_EVERY.
## - A pose overrides both: ATTACK (a wind-up, the slash, then the follow-through, by
##   `attack_progress`; the sword's other attacks by `attack_kind`), CHARGE (a spin being
##   charged), BLOCK and BLOCK_HIT (the shield held up, and jolted by a blow), HURT (flinching), HOLD (an item held overhead, always seen from the
##   front), LAND (knees bent after a hop), FALLEN (out of hearts) or WORK (a tool at work: its
##   `work_pose`, one of raise, strike, pour or reach, which ToolStroke chooses).
## It only picks pictures: how fast the hero moves, when a swing hits and how long anything
## lasts are the motor's business.

## Rows of the sheet.
enum Facing { DOWN, UP, SIDE }
enum Pose { NONE, ATTACK, HOLD, FALLEN, HURT, LAND, WORK, CHARGE, BLOCK, BLOCK_HIT }

## A frame of the sheet: the art pack's own (farm-look plan, phase E), the short hero standing
## in the middle of it with room round him for a swing, a lunge or lying down.
const FRAME_SIZE: Vector2i = Vector2i(32, 32)
## Where his feet are in a frame: his soles are on the row above, and a lunge or a fall may
## reach a row or three below.
const FEET: Vector2i = Vector2i(16, 24)
## Pixels travelled per animation step; six steps make one walk cycle (28 px, as it was when
## the cycle had four).
const STRIDE: float = 28.0 / 6.0
## Sprinting, each step covers more ground, so the feet don't slide.
const RUN_STRIDE: float = 6.0
## Sheet columns, in the order the tool paints them (a test checks).
const IDLE: int = 0
const BLINK: int = 1
## The walk: a step, the weight coming down, the legs passing; then the same on the other foot.
const WALK_1: int = 2
const WALK_2: int = 3
const WALK_3: int = 4
const WALK_4: int = 5
const WALK_5: int = 6
const WALK_6: int = 7
## The swing: gathering, the slash (ATTACK), following through.
const WINDUP: int = 8
const ATTACK: int = 9
const FOLLOW: int = 10
const HOLD: int = 11
const FALLEN: int = 12
const BREATHE: int = 13
const HURT: int = 14
const RUN_1: int = 15
const RUN_2: int = 16
const RUN_3: int = 17
const RUN_4: int = 18
const RUN_5: int = 19
const RUN_6: int = 20
## The work poses (tool polish): a tool raised, the blow, the can held out, a reach down.
const RAISE: int = 21
const STRIKE: int = 22
const POUR: int = 23
const REACH: int = 24
## The sword's other attacks (attacks-shield-bow plan, step B), at the end of each row: the heavy
## blow raised, struck and followed through; the charge; the spin's 4 frames, the same in every
## row, in the order of the turn (front, his left side, back, his right side, clockwise on the
## screen as the blade turns); the lunge drawn back, thrust and recovered.
const HEAVY_RAISE: int = 25
const HEAVY_BLOW: int = 26
const HEAVY_FOLLOW: int = 27
const CHARGE: int = 28
const SPIN_1: int = 29
const SPIN_2: int = 30
const SPIN_3: int = 31
const SPIN_4: int = 32
const LUNGE_BACK: int = 33
const LUNGE: int = 34
const LUNGE_RECOVER: int = 35
## The shield held up, and jolted by a blow stopped on it (attacks-shield-bow plan, step C).
const BLOCK: int = 36
const BLOCK_HIT: int = 37
## The bow drawn, at full draw, and loosed (attacks-shield-bow plan, step D; BowShot.pose()).
const BOW_DRAW: int = 38
const BOW_FULL: int = 39
const BOW_LOOSE: int = 40
const COLUMNS: int = 41
## The bow's pictures by name (BowShot's poses).
const BOW_COLUMNS: Dictionary = {&"draw": BOW_DRAW, &"full": BOW_FULL, &"loose": BOW_LOOSE}
## The spin's frames, in the order of the turn from facing down.
const SPIN_FRAMES: int = 4
## The work poses by name (ToolStroke.hero_pose()).
const WORK_COLUMNS: Dictionary = {&"raise": RAISE, &"strike": STRIKE, &"pour": POUR, &"reach": REACH}
## Walk order from standing: legs passing first, then a step, so setting off doesn't jump.
const CYCLE: Array[int] = [WALK_6, WALK_1, WALK_2, WALK_3, WALK_4, WALK_5]
const RUN_CYCLE: Array[int] = [RUN_6, RUN_1, RUN_2, RUN_3, RUN_4, RUN_5]
## The frames in which the weight comes down: the body dips a pixel (bob()).
const LOW: Array[int] = [WALK_2, WALK_5, RUN_2, RUN_5]
## Standing, the shoulders drop for BREATH_OUT at the end of every BREATH_EVERY seconds.
const BREATH_EVERY: float = 2.6
const BREATH_OUT: float = 0.9
## A swing's pictures by how far through it is (0-1): the wind-up, the slash, then the
## follow-through.
const WINDUP_UNTIL: float = 0.18
const FOLLOW_FROM: float = 0.6
## The sword's other attacks (attacks-shield-bow plan, steps A and B), by how far through they
## are: the heavy blow is raised until HEAVY_RAISED_UNTIL (the Sword brings the blade down then),
## struck, then followed through from HEAVY_FOLLOW_FROM; the lunge drawn back until
## LUNGE_BACK_UNTIL, thrust, then recovered from LUNGE_RECOVER_FROM; the spin turns once, its
## frames started at the one that faces his way.
const HEAVY_RAISED_UNTIL: float = 0.35
const HEAVY_FOLLOW_FROM: float = 0.75
const LUNGE_BACK_UNTIL: float = 0.15
const LUNGE_RECOVER_FROM: float = 0.7
## Standing, the eyes close for BLINK_TIME every BLINK_EVERY seconds.
const BLINK_EVERY: float = 3.4
const BLINK_TIME: float = 0.14

var facing: Facing = Facing.DOWN
## True when facing right; the sheet's side row faces left.
var flip_h: bool = false
var pose: Pose = Pose.NONE
## Whether the hero is sprinting (the run frames) and how far through a swing they are (0-1).
var sprinting: bool = false
var attack_progress: float = 0.5
## Which of the sword's attacks ATTACK shows (AttackRules; "" or SLASH for the slash), or the
## bow's shot (BowShot.KIND).
var attack_kind: StringName = &""
## How far through a shot of the bow the arrow leaves (the motor's blow; BowShot.loose_at()).
var attack_blow: float = 1.0 / 3.0
## Which work pose WORK shows (a key of WORK_COLUMNS).
var work_pose: StringName = &"raise"

var _step: int = 0
var _travel: float = 0.0
var _moving: bool = false
var _clock: float = 0.0


## `direction` is where the hero is trying to go (or last went) and `distance` the pixels
## actually moved this frame. Standing still ends the walk cycle.
func update(direction: Vector2, distance: float) -> void:
	_face(direction)
	if distance <= 0.0:
		_step = 0
		_travel = 0.0
		_moving = false
		return
	_moving = true
	_travel += distance
	var stride: float = RUN_STRIDE if sprinting else STRIDE
	while _travel >= stride:
		_travel -= stride
		_step = (_step + 1) % CYCLE.size()


## Lets `delta` seconds pass (the blink's clock).
func tick(delta: float) -> void:
	_clock += delta


## Sheet column of the current frame.
func frame() -> int:
	match pose:
		Pose.ATTACK:
			return _attack_frame()
		Pose.CHARGE:
			return CHARGE
		Pose.BLOCK:
			return BLOCK
		Pose.BLOCK_HIT:
			return BLOCK_HIT
		Pose.HURT:
			return HURT
		Pose.LAND:
			return BREATHE
		Pose.HOLD:
			return HOLD
		Pose.FALLEN:
			return FALLEN
		Pose.WORK:
			return int(WORK_COLUMNS.get(work_pose, RAISE))
	if _moving:
		return RUN_CYCLE[_step] if sprinting else CYCLE[_step]
	if fmod(_clock, BLINK_EVERY) >= BLINK_EVERY - BLINK_TIME:
		return BLINK
	return BREATHE if fmod(_clock, BREATH_EVERY) >= BREATH_EVERY - BREATH_OUT else IDLE


## The column of the sword's attack under way, by `attack_kind` and how far through it is.
func _attack_frame() -> int:
	match attack_kind:
		&"heavy":
			return [HEAVY_RAISE, HEAVY_BLOW, HEAVY_FOLLOW][attack_step(attack_kind, attack_progress)]
		&"spin":
			return SPIN_1 + spin_step()
		&"lunge":
			return [LUNGE_BACK, LUNGE, LUNGE_RECOVER][attack_step(attack_kind, attack_progress)]
		&"bow":
			return int(BOW_COLUMNS[BowShot.pose(attack_progress, attack_blow)])
	return [WINDUP, ATTACK, FOLLOW][attack_step(attack_kind, attack_progress)]


## Which of a sword attack's three pictures shows `progress` (0 to 1) through it: 0 the wind-up
## (the heavy blow's raise, the lunge drawn back), 1 the strike, 2 the follow-through. The spin
## has its own four (spin_step()); this gives 0 for it. SwordReach's grips are in this order.
static func attack_step(kind: StringName, progress: float) -> int:
	match kind:
		&"heavy":
			if progress < HEAVY_RAISED_UNTIL:
				return 0
			return 2 if progress >= HEAVY_FOLLOW_FROM else 1
		&"spin":
			return 0
		&"lunge":
			if progress < LUNGE_BACK_UNTIL:
				return 0
			return 2 if progress >= LUNGE_RECOVER_FROM else 1
	if progress < WINDUP_UNTIL:
		return 0
	return 2 if progress >= FOLLOW_FROM else 1


## Sheet row of the current frame: the facing, but an item is always held up facing front, and
## the spin's frames are the front row's (every row has the same).
func row() -> int:
	if pose == Pose.HOLD or _spinning():
		return int(Facing.DOWN)
	return int(facing)


func _spinning() -> bool:
	return pose == Pose.ATTACK and attack_kind == &"spin"


## Which of the spin's frames shows now: the turn started at the frame that faces his way (down
## 0, left a quarter on, up half, right three quarters), a frame each 1 / SPIN_FRAMES of the turn.
func spin_step() -> int:
	var quarter: int = 0
	match facing:
		Facing.SIDE:
			quarter = 3 if flip_h else 1
		Facing.UP:
			quarter = 2
	@warning_ignore("integer_division")
	var start: int = quarter * SPIN_FRAMES / 4
	var step: int = mini(floori(attack_progress * SPIN_FRAMES), SPIN_FRAMES - 1)
	return (start + step) % SPIN_FRAMES


## Texture region of the current frame.
func region() -> Rect2:
	return Rect2(frame() * FRAME_SIZE.x, row() * FRAME_SIZE.y, FRAME_SIZE.x, FRAME_SIZE.y)


## Whether to mirror the frame: facing right, on the side row.
func shows_flipped() -> bool:
	return flip_h and row() == int(Facing.SIDE)


## The walking bob: 1 px down as the weight comes onto each foot.
func bob() -> int:
	return 1 if pose == Pose.NONE and _moving and frame() in LOW else 0


func _face(direction: Vector2) -> void:
	var horizontal: bool = absf(direction.x) > 0.01
	var vertical: bool = absf(direction.y) > 0.01
	if horizontal and vertical:
		var keeps_side: bool = facing == Facing.SIDE and flip_h == (direction.x > 0.0)
		var keeps_down: bool = facing == Facing.DOWN and direction.y > 0.0
		var keeps_up: bool = facing == Facing.UP and direction.y < 0.0
		if keeps_side or keeps_down or keeps_up:
			return
		facing = Facing.DOWN if direction.y > 0.0 else Facing.UP
		flip_h = false
	elif horizontal:
		facing = Facing.SIDE
		flip_h = direction.x > 0.0
	elif vertical:
		facing = Facing.DOWN if direction.y > 0.0 else Facing.UP
		flip_h = false
