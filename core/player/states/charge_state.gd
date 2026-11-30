class_name PlayerChargeState
extends PlayerState
## Charging a spin (attacks-shield-bow plan, step A): the sword's button kept held after a slash.
## He stands still; the keys only turn him. PlayerController ends it (AttackInput decides when),
## and a hit ends it as any state is ended.


func step(motor: PlayerMotor, direction: Vector2, _delta: float) -> void:
	if direction != Vector2.ZERO:
		motor.facing = direction
