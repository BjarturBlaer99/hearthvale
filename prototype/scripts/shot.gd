class_name Shot
extends Node2D
## An arrow in flight. It flies at the height of his paws over the ground it is above.

const SPEED := 340.0

var zone: Zone
var dir: Vector2 = Vector2.RIGHT
var damage: int = 2
var flown: float = 0.0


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
		zone.fx.burst(position + Vector2(0, -14), ["b98350", "e2ebe6"], 4, 40.0, 30.0)
		Sound.play("clink", 1.4)
		queue_free()


func _draw() -> void:
	draw_set_transform(Vector2(0, -16), dir.angle())
	draw_rect(Rect2(-9, -1, 16, 3), Color("08080e"))
	draw_rect(Rect2(-9, 0, 15, 1), Color("b98350"))
	draw_rect(Rect2(6, -1, 4, 3), Color("e2ebe6"))
	draw_rect(Rect2(-10, -2, 3, 1), Color("b3432f"))
	draw_rect(Rect2(-10, 2, 3, 1), Color("b3432f"))
	draw_set_transform(Vector2.ZERO)
	Art.shadow(self, 6.0, 0.0, 0.3)
