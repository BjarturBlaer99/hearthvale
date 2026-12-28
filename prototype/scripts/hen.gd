class_name Hen
extends Thing
## A hen of the garden. She wanders, pecks, and lays when she has been stroked.

var zone: Zone
var index: int = 0
var clock: float = 0.0
var goal: Vector2
var walking: bool = false
var love: float = 0.0


static func make(z: Zone, i: int, at: Vector2) -> Hen:
	var h: Hen = Hen.new()
	h.zone = z
	h.index = i
	h.id = "hen%d" % i
	h.position = at
	h.goal = at
	h.word = "Stroke"
	h.shadow_half = 7.0
	h.spot = Rect2(-9, -6, 18, 8)
	h.picture(Art.piece("hen", Rect2(0, 0, 20, 18)), Vector2(10, 16))
	z.sorted.add_child(h)
	z.things.append(h)
	h.on_use = h._stroked
	return h


func _stroked() -> void:
	var h: Dictionary = zone.st.hens[index]
	Sound.play("cluck")
	love = 0.9
	if not h["petted"]:
		h["petted"] = true
		zone.st.practise("farm")
	walking = false
	clock = 0.0


func _process(delta: float) -> void:
	super(delta)
	clock += delta
	love = maxf(0.0, love - delta)
	var k: int = 0
	if walking:
		var before: Vector2 = position
		position = zone.slide(position, (goal - position).normalized() * 26.0 * delta, Vector2(6, 3))
		sprite.flip_h = goal.x > position.x
		k = 1 + int(clock * 8.0) % 2
		if position.distance_to(goal) < 3.0 or position.distance_to(before) < 0.05:
			walking = false
			clock = randf() * 0.5
	else:
		k = 3 if fmod(clock, 1.1) > 0.75 else 0
		if clock > 2.4:
			clock = 0.0
			walking = true
			goal = position + Vector2(randf_range(-60, 60), randf_range(-26, 26))
			if randf() < 0.2:
				Sound.play("cluck", 1.1)
	(sprite.texture as AtlasTexture).region.position.x = k * 20
	queue_redraw()


func _draw() -> void:
	super()
	if love > 0.0:
		var y: float = -24.0 - (0.9 - love) * 12.0
		for p: Vector2 in [Vector2(-3, 0), Vector2(-2, 0), Vector2(1, 0), Vector2(2, 0), Vector2(-3, 1), Vector2(-2, 1), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(2, 1), Vector2(-2, 2), Vector2(-1, 2), Vector2(0, 2), Vector2(1, 2), Vector2(-1, 3), Vector2(0, 3)]:
			draw_rect(Rect2(p + Vector2(0, y), Vector2.ONE), Color("d9444a"))
