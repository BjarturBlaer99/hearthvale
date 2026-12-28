class_name Crate
extends Thing
## The battery crate. He pushes it by walking against it; it slides along the floor.

var zone: Zone
var target: Vector2
var solved: Callable
var set_fast: bool = false


func _process(delta: float) -> void:
	super(delta)
	if set_fast or zone.hero == null or zone.hero.pushing < 0.18 or not zone.hero.moving:
		return
	var h: Hero = zone.hero
	var g: Rect2 = ground().grow(9.0)
	if not g.has_point(h.position + h.ahead() * 4.0) or h.ahead().dot((position + Vector2(0, -5) - h.position).normalized()) < 0.55:
		return
	var by: Vector2 = h.ahead() * 34.0 * delta
	var next: Vector2 = zone.slide(position, by, Vector2(13, 5), self)
	if next == position:
		return
	if fmod(position.x + position.y, 16.0) < 0.6:
		Sound.play("push")
	position = next
	zone.solids[self] = Rect2(position + solid.position, solid.size)
	h.position = zone.slide(h.position, by)
	if position.distance_to(target) < 9.0:
		position = target
		zone.solids[self] = Rect2(position + solid.position, solid.size)
		set_fast = true
		solved.call()
