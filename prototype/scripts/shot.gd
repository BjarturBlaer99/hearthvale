class_name Shot
extends Node2D
## A bolt of the pulse caster in flight, at the height of his paws over the ground it is above.

const SPEED := 340.0

var zone: Zone
var dir: Vector2 = Vector2.RIGHT
var damage: int = 2
var flown: float = 0.0


func _ready() -> void:
	material = Art.bright_material()


func _process(delta: float) -> void:
	position += dir * SPEED * delta
	flown += SPEED * delta
	for f: Foe in zone.foes:
		if f.can_be_hit() and f.body().grow(3.0).has_point(position + Vector2(0, -14 if absf(dir.x) > 0.5 else -8)):
			f.struck(damage, dir, 70.0)
			queue_free()
			return
	for t: Thing in zone.things:
		if t.has_meta("arrow") and t.distance_to(position) < 12.0:
			(t.get_meta("arrow") as Callable).call()
			queue_free()
			return
	if flown > 380.0 or not zone.can_stand(position, Vector2(1, 1)):
		zone.fx.burst(position + Vector2(0, -14), ["3fd8e0", "c8fff8", "ffffff"], 6, 50.0, 40.0)
		Sound.play("clink", 1.4)
		queue_free()


func _draw() -> void:
	draw_set_transform(Vector2(0, -16), dir.angle())
	draw_rect(Rect2(-8, -2, 16, 5), Color("3fd8e0"))
	draw_rect(Rect2(-6, -1, 14, 3), Color("c8fff8"))
	draw_rect(Rect2(-3, 0, 11, 1), Color.WHITE)
	for i: int in mini(4, int(flown / 12.0)):
		draw_rect(Rect2(-13 - i * 6, i % 3 - 1, 3, 1), Color("3fd8e0", 0.9 - i * 0.2))
	draw_set_transform(Vector2.ZERO)
	Art.shadow(self, 6.0, 0.0, 0.3)
