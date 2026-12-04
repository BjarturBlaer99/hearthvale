class_name PlayerBlockState
extends PlayerState
## Holding the shield up (attacks-shield-bow plan, step C): the keys turn him, four ways, and
## walk him at walking pace, never sprinting (the user's word, 2026-12-03: "also be able to use
## the shield while walking"). A blow stopped on the shield shoves him back a little (shove()) at the
## knockback's speed, through the terrain rules, and the shield stays up.

var _direction: Vector2 = Vector2.ZERO
var _left: float = 0.0


func enter(_motor: PlayerMotor, _data: Dictionary) -> void:
	_direction = Vector2.ZERO
	_left = 0.0


## A blocked blow pushes him `push` (direction times px), the shield still up.
func shove(push: Vector2) -> void:
	_direction = push.normalized()
	_left = push.length()


func step(motor: PlayerMotor, direction: Vector2, delta: float) -> void:
	if direction != Vector2.ZERO:
		motor.facing = PlayerMotor.four_way(direction, motor.facing)
		motor.walk(direction, PlayerMotor.WALK_SPEED * motor.speed_scale * delta)
	var distance: float = minf(_left, PlayerMotor.KNOCKBACK_SPEED * delta)
	if distance > 0.0 and _direction != Vector2.ZERO:
		motor.walk(_direction, distance)
	_left -= distance
