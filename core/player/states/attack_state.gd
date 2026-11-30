class_name PlayerAttackState
extends PlayerState
## Swinging the sword: the hero stands still, facing the swing, for the weapon's cooldown, then
## is back on their feet. Data: { "direction": Vector2i, "time": seconds, "blow": 0 to 1 or -1,
## "attack": which of the sword's attacks (AttackRules; "" for a tool's stroke or a shot),
## "lunge": px he is carried the way he faces, "lunge_share": the share of the stroke it takes }.
## A lunge carries him through the terrain rules, as walking does: it stops at a wall.
## A stroke with a blow has the motor emit `struck` once: when it is that far through, or when
## it ends before (a hit, a fall), so whatever waits on the blow is never left waiting.

var direction: Vector2i = Vector2i.DOWN
var duration: float = 0.3

var blow: float = -1.0
## Which of the sword's attacks this is (AttackRules), or "" for a tool or a shot.
var attack: StringName = &""

var _lunge_left: float = 0.0
var _lunge_speed: float = 0.0

var _left: float = 0.0
var _struck: bool = false


func enter(_motor: PlayerMotor, data: Dictionary) -> void:
	direction = data.get("direction", Vector2i.DOWN)
	duration = maxf(float(data.get("time", 0.3)), 0.01)
	blow = float(data.get("blow", -1.0))
	attack = data.get("attack", &"")
	_left = duration
	_struck = false
	_lunge_left = maxf(float(data.get("lunge", 0.0)), 0.0)
	var share: float = clampf(float(data.get("lunge_share", 1.0)), 0.01, 1.0)
	_lunge_speed = _lunge_left / (duration * share)


func exit(motor: PlayerMotor) -> void:
	_strike(motor)


func step(motor: PlayerMotor, _direction: Vector2, delta: float) -> void:
	if _lunge_left > 0.0:
		var distance: float = minf(_lunge_left, _lunge_speed * delta)
		motor.walk(Vector2(direction), distance)
		_lunge_left -= distance
	_left -= delta
	if blow >= 0.0 and progress() >= blow:
		_strike(motor)
	if _left <= 0.0:
		motor.change_state(PlayerMotor.GROUND)


func _strike(motor: PlayerMotor) -> void:
	if blow < 0.0 or _struck:
		return
	_struck = true
	motor.struck.emit()


## How far through the swing the hero is, 0 to 1.
func progress() -> float:
	return clampf(1.0 - _left / duration, 0.0, 1.0)
