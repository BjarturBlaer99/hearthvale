class_name Drop
extends Node2D
## Something lying on the ground: he walks over it and has it.

var zone: Zone
var id: String
var n: int = 1
var wait: float = 0.35
var hop: float = 0.0
var told: bool = false
## Put down by him, so nobody brings it back to him.
var left_by_him: bool = false
var sprite: Sprite2D


static func make(z: Zone, item: String, count: int, at: Vector2) -> Drop:
	var d: Drop = Drop.new()
	d.zone = z
	d.id = item
	d.n = count
	d.position = at
	d.sprite = Sprite2D.new()
	d.sprite.texture = Art.icon(item)
	d.add_child(d.sprite)
	return d


func _process(delta: float) -> void:
	hop += delta
	wait -= delta
	sprite.position.y = -9.0 - absf(sin(minf(hop, 0.5) * TAU)) * 8.0 * maxf(0.0, 1.0 - hop * 2.0) - (1.0 if fmod(hop, 1.2) > 0.6 else 0.0)
	if wait > 0.0 or zone.hero == null or not zone.hero.awake():
		return
	var d: float = position.distance_to(zone.hero.position)
	if d > 40.0:
		told = false
	if d < 30.0 and zone.st.room(id) >= 1:
		position = position.move_toward(zone.hero.position, 150.0 * delta)
	if d < 13.0:
		picked_up()


func picked_up() -> void:
	var left: int = zone.st.add(id, n)
	if left < n:
		if id != "heart_piece":
			zone.st.news.emit("+%d %s" % [n - left, Db.item_name(id)], id)
		Sound.play("coin" if id == "coin" else "item_get" if Db.item(id)["type"] in ["key", "sword", "bow", "shield", "tool"] else "take_up")
	n = left
	if n <= 0:
		queue_free()
	elif not told:
		told = true
		zone.st.news.emit("You can carry no more of those.", "")
		Sound.play("nope")


func _draw() -> void:
	Art.shadow(self, 6.0, 0.0, 0.35)
