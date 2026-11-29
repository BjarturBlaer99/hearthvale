class_name PlayerMotor
extends GridBody
## The hero's movement and states (docs/TECH_DESIGN.md §3, §4). Pure: on top of GridBody's
## grid-checked walking (the hero may hop down ledges), it owns the facing and a small state
## machine, one script per state: ground, attack, hurt, dead. After a hit the hero is
## invincible for INVINCIBLE_TIME. PlayerController feeds it input every physics frame and
## draws it. Call place() before the first step().

signal state_changed(state_name: StringName)
## A stroke given a blow (attack()'s `blow`) has come to it, or ended before it: once a stroke.
## For show only (tool polish): what the stroke does was done when it began.
signal struck

const WALK_SPEED: float = 72.0
## Holding sprint. (Whether he may, and what it costs, are the energy rules': the controller
## sets `sprinting` and `speed_scale`.)
const SPRINT_SPEED: float = 120.0
## How fast a hit pushes the hero back (px/s), and how long they can't be hurt again after.
const KNOCKBACK_SPEED: float = 160.0
const INVINCIBLE_TIME: float = 1.0

const GROUND: StringName = &"ground"
const ATTACK: StringName = &"attack"
const HURT: StringName = &"hurt"
const DEAD: StringName = &"dead"
## Charging a spin: standing, turning only (attacks-shield-bow plan, step A).
const CHARGE: StringName = &"charge"
## Holding the shield up: standing, turning only (attacks-shield-bow plan, step C).
const BLOCK: StringName = &"block"

## Last non-zero movement direction.
var facing: Vector2 = Vector2.DOWN
## Whether the hero is sprinting (the controller sets it every frame: sprint held, and the
## energy for it). Only walking goes faster.
var sprinting: bool = false
## The share of his speed he walks and runs at: 1, or less when he is tired (EnergyRules).
var speed_scale: float = 1.0
## The direction input held on the last step (snapped to 8 ways; zero when none).
var held: Vector2 = Vector2.ZERO
var state: PlayerState
var state_name: StringName = &""
## Seconds of invincibility left after a hit.
var invincible_left: float = 0.0
## Seconds left after a blow stopped on the shield in which no blow lands (he doesn't blink).
var guard_left: float = 0.0

var _states: Dictionary[StringName, PlayerState] = {}


func _init(terrain_query: TerrainQuery = null) -> void:
	super(terrain_query)
	allow_drops = true
	_states = {
		GROUND: PlayerGroundState.new(),
		ATTACK: PlayerAttackState.new(),
		HURT: PlayerHurtState.new(),
		DEAD: PlayerDeadState.new(),
		CHARGE: PlayerChargeState.new(),
		BLOCK: PlayerBlockState.new(),
	}


## How fast the hero walks right now (px/s).
func walk_speed() -> float:
	return (SPRINT_SPEED if sprinting else WALK_SPEED) * speed_scale


## Puts the hero in the middle of `at_cell`, standing.
func place(at_cell: Vector2i) -> void:
	super(at_cell)
	invincible_left = 0.0
	guard_left = 0.0
	state_name = &""
	change_state(GROUND)


func step(input: Vector2, delta: float) -> void:
	invincible_left = maxf(0.0, invincible_left - delta)
	guard_left = maxf(0.0, guard_left - delta)
	var direction: Vector2 = snap_to_8(input)
	held = direction
	# Only on foot does input turn the hero; a swing or a knockback keeps their facing.
	if direction != Vector2.ZERO and state_name == GROUND:
		facing = direction
	state.step(self, direction, delta)


## Starts a sword swing toward `direction` lasting `duration` s. Only on foot (or charging, for
## the spin that ends a charge); returns whether the swing started.
## `blow` (0 to 1, or -1 for none) is how far through the stroke `struck` is emitted; it doesn't
## change how long the stroke lasts. `kind` is which of the sword's attacks it is (AttackRules;
## "" for a tool or a shot); a lunge carries him `lunge` px the way he faces in the first
## `lunge_share` of the stroke.
func attack(direction: Vector2i, duration: float, blow: float = -1.0, kind: StringName = &"", lunge: float = 0.0, lunge_share: float = 1.0) -> bool:
	if state_name != GROUND and state_name != CHARGE:
		return false
	change_state(ATTACK, {"direction": direction, "time": duration, "blow": blow, "attack": kind, "lunge": lunge, "lunge_share": lunge_share})
	return true


func is_attacking() -> bool:
	return state_name == ATTACK


## Which of the sword's attacks is under way (AttackRules), or "" (none, a tool or a shot).
func attack_kind() -> StringName:
	return (state as PlayerAttackState).attack if state_name == ATTACK else &""


## Begins charging a spin: only on foot. Returns whether he is charging.
func charge() -> bool:
	if state_name != GROUND:
		return false
	change_state(CHARGE)
	return true


func is_charging() -> bool:
	return state_name == CHARGE


## Ends a charge with nothing to show for it: back on his feet.
func end_charge() -> void:
	if state_name == CHARGE:
		change_state(GROUND)


## Raises the shield: only on foot. Returns whether he is blocking.
func block() -> bool:
	if state_name != GROUND:
		return false
	change_state(BLOCK)
	return true


func is_blocking() -> bool:
	return state_name == BLOCK


## Lowers the shield: back on his feet.
func end_block() -> void:
	if state_name == BLOCK:
		change_state(GROUND)


## A blow lands on the shield: the shield stays up, he is shoved `push` (direction times px),
## and for `guard` seconds no blow lands. Ignored unless he is blocking, or while a blow is
## still being guarded against. Returns whether it was taken on the shield.
func take_blocked(push: Vector2, guard: float) -> bool:
	if state_name != BLOCK or guard_left > 0.0:
		return false
	guard_left = guard
	(state as PlayerBlockState).shove(push)
	return true


## The nearest of the four ways to `direction`, keeping `current` when a diagonal matches it
## (as the hero's picture faces).
static func four_way(direction: Vector2, current: Vector2) -> Vector2:
	var horizontal: Vector2 = Vector2(signf(direction.x), 0.0)
	var vertical: Vector2 = Vector2(0.0, signf(direction.y))
	if horizontal != Vector2.ZERO and vertical != Vector2.ZERO:
		if current == horizontal or current == vertical:
			return current
		return vertical
	return horizontal if horizontal != Vector2.ZERO else vertical


func is_invincible() -> bool:
	return invincible_left > 0.0


## A hit lands: knocked back by `push` (direction times px) and invincible for a while.
## Ignored while invincible or down. Returns whether the hit landed.
func take_hit(push: Vector2) -> bool:
	if is_invincible() or guard_left > 0.0 or state_name == DEAD:
		return false
	invincible_left = INVINCIBLE_TIME
	change_state(HURT, {"push": push})
	return true


## Out of hearts: lies still until place() brings the hero back.
func die() -> void:
	change_state(DEAD)


func change_state(next: StringName, data: Dictionary = {}) -> void:
	if next == state_name and data.is_empty():
		return
	if state != null:
		state.exit(self)
	state_name = next
	state = _states[next]
	state.enter(self, data)
	state_changed.emit(next)
