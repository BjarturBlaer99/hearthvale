class_name ZoneBunker
extends Zone
## His home: the workshop, the bunk room, and the room of the great door.

const DOOR := Vector2(778, 164)
const STAIRS := Vector2(440, 350)
const PLATE := Vector2(250, 300)

var wheel: Sprite2D
var hatch: Polygon2D
var plate: Thing
var opening: float = -1.0


func tune() -> String:
	return "homestead"


func words() -> String:
	return "Home"


func build() -> void:
	extent = Vector2(960, 360)
	backdrop(Art.tex("bunker"))
	floor_rect(20, 226, 296, 318)
	floor_rect(328, 226, 560, 318)
	floor_rect(620, 226, 922, 318)
	floor_rect(118, 328, 812, 344)
	floor_rect(128, 312, 188, 334)
	floor_rect(428, 312, 453, 334)
	floor_rect(754, 312, 804, 334)
	floor_rect(424, 214, 456, 230)
	for r: Rect2 in [Rect2(326, 294, 26, 26), Rect2(518, 206, 46, 112), Rect2(618, 200, 50, 122), Rect2(876, 200, 48, 86)]:
		solids[r] = r
	var stove: Thing = _bench("stove", Vector2(56, 224), Rect2(-32, -12, 62, 14), "Cook", func() -> void: main.open_menu("cook"))
	stove.on_tool = func(_id: String) -> String: return "no"
	_bench("bench", Vector2(156, 224), Rect2(-36, -12, 72, 14), "Workbench", _use_bench)
	_bench("furnace", Vector2(252, 224), Rect2(-28, -12, 56, 14), "Furnace", _use_furnace)
	var bunk: Thing = _bench("bunk", Vector2(440, 214), Rect2(-20, -8, 40, 6), "Sleep", func() -> void: main.ask_sleep())
	bunk.spot = Rect2(-18, -6, 36, 10)
	var barrel: Thing = _bench("barrel", Vector2(338, 318), Rect2(-14, -26, 28, 26), "Fill the flask", func() -> void: main.fill_flask("water"))
	barrel.on_tool = func(id: String) -> String:
		if Db.item(id).get("tool") != "can":
			return "no"
		main.fill_flask("water")
		return ""
	var box: Thing = thing("chest", Vector2(494, 240), "Open the chest")
	box.picture(Art.placed("chest"), Vector2(24, 68))
	fill(box, Rect2(-11, -10, 22, 11))
	box.on_use = func() -> void: main.open_store("home", box)
	wheel = Sprite2D.new()
	wheel.texture = Art.piece("wheel", Rect2(0, 0, 48, 48))
	wheel.position = DOOR
	under.add_child(wheel)
	var door: Thing = thing("door", Vector2(778, 222), "Open the door")
	door.spot = Rect2(-26, -6, 52, 8)
	door.on_use = _open_door
	_build_plate()
	if not st.flags.has("took_blade"):
		var t: Thing = thing("tools", Vector2(156, 226), "")
		t.picture(Art.icon("axe"), Vector2(40, 48))
		var b: Sprite2D = Sprite2D.new()
		b.texture = Art.icon("rusty_sword")
		b.position = Vector2(10, -36)
		t.add_child(b)
	hero.position = Vector2(440, 250)


func _bench(id: String, at: Vector2, ground: Rect2, word: String, use: Callable) -> Thing:
	var t: Thing = thing(id, at, word, true)
	fill(t, ground)
	t.on_use = use
	return t


func _use_bench() -> void:
	if st.flags.has("took_blade"):
		main.open_menu("craft")
		return
	st.flags["took_blade"] = true
	for t: Thing in things.duplicate():
		if t.id == "tools":
			remove_thing(t)
	st.add("rusty_sword")
	hero.hold_up("rusty_sword", "You took the Rusty Blade.", func() -> void:
		st.add("axe")
		hero.hold_up("axe", "You took the Axe."))


func _use_furnace() -> void:
	if st.empty_furnace():
		Sound.play("furnace")
		return
	main.open_menu("smelt")


## The plate by the workshop's far wall opens the shutter over the stairs, once something heavy lies on it.
func _build_plate() -> void:
	var on: bool = st.flags.has("plate")
	plate = thing("plate", PLATE, "", true)
	plate.picture(Art.placed("plate_down" if on else "plate"), Vector2(24, 58))
	var c: Crate = Crate.new()
	c.zone = self
	c.id = "crate"
	c.position = PLATE if on else Vector2(96, 262)
	c.target = PLATE
	c.set_fast = on
	c.shadow_half = 15.0
	c.picture(Art.placed("crate"), Vector2(24, 68))
	sorted.add_child(c)
	things.append(c)
	fill(c, Rect2(-13, -9, 26, 10))
	c.solved = func() -> void:
		st.flags["plate"] = true
		plate.picture(Art.placed("plate_down"), Vector2(24, 58))
		Sound.play("plate")
		Sound.play("secret")
		shake = 0.25
		_open_stairs()
	hatch = Polygon2D.new()
	hatch.polygon = PackedVector2Array([Vector2(416, 344), Vector2(464, 344), Vector2(464, 360), Vector2(416, 360)])
	hatch.color = Color("2a3338")
	under.add_child(hatch)
	for y: int in range(345, 360, 4):
		var l: Line2D = Line2D.new()
		l.points = PackedVector2Array([Vector2(417, y), Vector2(463, y)])
		l.width = 1.0
		l.default_color = Color("56666c") if (y - 345) % 8 == 0 else Color("11161a")
		hatch.add_child(l)
	if on:
		_open_stairs()


func _open_stairs() -> void:
	hatch.visible = false
	floor_rect(424, 336, 456, 362)
	extent = Vector2(960, 372)
	extent = Vector2(960, 360)


func _open_door() -> void:
	if not st.flags.has("took_blade"):
		main.say_why("Not with empty paws. There is a blade on the workbench.")
		Sound.play("nope")
		return
	hero.begin(Hero.STILL, 99.0)
	opening = 0.0
	Sound.play("charger_paw", 0.6)


func entered(from: String) -> void:
	match from:
		"street":
			hero.position = Vector2(778, 236)
			hero.face = "down"
		"garden":
			hero.position = Vector2(440, 336)
			hero.face = "up"
		_:
			hero.position = Vector2(440, 234)
			hero.face = "down"


func _process(delta: float) -> void:
	super(delta)
	if opening >= 0.0:
		opening += delta
		(wheel.texture as AtlasTexture).region.position.x = (int(opening * 14.0) % 6) * 48
		if opening > 0.55 and opening - delta <= 0.55:
			Sound.play("door", 0.7)
		if opening > 0.9:
			opening = -1.0
			main.go("street", "bunker")
	if hero.position.y > 352.0 and hero.doing == Hero.FREE:
		main.go("garden", "bunker")


func view(at: Vector2) -> Vector2:
	return Vector2(at.x - 320, 0)
