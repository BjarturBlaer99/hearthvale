class_name ZoneBunker
extends Zone
## His home: the workshop, the bunk room, the room of the great door, and once the way is clear the closed room.

const DOOR := Vector2(778, 164)
const STAIRS := Vector2(440, 350)
const PLATE := Vector2(250, 300)
const POT := Vector2(62, 258)
const TABLE := Vector2(850, 310)
## The low table of the school, in the fourth room.
const DESK := Vector2(1198, 290)
## Each room, from its left wall to its right, and where its way out to the walkway is.
const ROOMS: Array = [[12, 310, 158], [310, 590, 440], [590, 930, 779], [930, 1284, 1116]]

var wheel: Sprite2D
var hatch: Polygon2D
var plate: Thing
var opening: float = -1.0
var crew_box: Thing
var pot: Thing
var beam: Sprite2D
## The light of the star forge, and of the lamp over the great door.
var glow: Sprite2D
var lamp_glow: Sprite2D
var time: float = 0.0


func tune() -> String:
	return "homestead"


func words() -> String:
	return "Home"


func build() -> void:
	extent = Vector2(1284 if st.is_built("room") else 960, 360)
	backdrop(Art.tex("bunker"))
	floor_rect(20, 226, 296, 318)
	floor_rect(328, 226, 560, 318)
	floor_rect(620, 226, 922, 318)
	floor_rect(118, 328, 838, 344)
	floor_rect(128, 312, 188, 334)
	floor_rect(428, 312, 453, 334)
	floor_rect(754, 312, 804, 334)
	floor_rect(424, 214, 456, 230)
	for r: Rect2 in [Rect2(326, 294, 26, 26), Rect2(518, 206, 46, 112), Rect2(618, 200, 50, 122), Rect2(876, 200, 48, 86)]:
		solids[r] = r
	var stove: Thing = _bench("stove", Vector2(56, 224), Rect2(-32, -12, 62, 14), "Cook", func() -> void: main.open_menu("cook"))
	stove.on_tool = func(_id: String) -> String: return "no"
	_bench("bench", Vector2(156, 224), Rect2(-36, -12, 72, 14), "Workbench", _use_bench)
	_bench("furnace", Vector2(252, 224), Rect2(-28, -12, 56, 14), "Star forge" if st.is_built("forge") else "Furnace", _use_furnace)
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
	# no gaps on Tilda's shelves, once there is somebody to carry things in
	thing("stores", Vector2(645, 323), "", true).picture(Art.tex("props/stores_full" if st.flags.has("met_soot") else "props/stores"), Art.prop_foot("stores"))
	crew_box = prop("crew_box", Vector2(398, 238), Rect2(-13, -9, 26, 10))
	crew_box.hidden_word = func() -> String: return "" if st.box.is_empty() else "Take what the crew made"
	crew_box.on_use = _empty_box
	_show_box()
	_build_pot()
	_build_table()
	for id: String in Art.info("works"):
		if not st.is_built("room") if id == "rubble" else st.is_built(id):
			_lay("works/" + id, Vector2(Art.info("works")[id][0], Art.info("works")[id][1]), -9)
	_build_room()
	if st.is_built("forge"):
		glow = _lay("props/forge_light", Vector2(192, 172), -8)
	if st.is_built("light"):
		lamp_glow = _lay("props/door_glow", Vector2(678, 22), -8)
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


func _lay(name: String, at: Vector2, z: int) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.texture = Art.tex(name)
	s.centered = false
	s.position = at
	s.z_index = z
	under.add_child(s)
	return s


## The fourth room: rubble at the end of the walkway, and later the way there, four beds and one for the hurt.
func _build_room() -> void:
	if not st.is_built("room"):
		var t: Thing = thing("rubble", Vector2(868, 338), "Look at the rubble", true)
		t.spot = Rect2(-22, -10, 40, 14)
		t.on_use = func() -> void: main.say_lines(["Stone and old iron, all the way to the ceiling. But there is a draught through it: there's a fourth room in there.", "It would take shock charges to shift it. The plan table will know how many."])
		return
	floor_rect(984, 226, 1262, 318)
	floor_rect(830, 328, 1146, 344)
	floor_rect(1092, 312, 1140, 334)
	for r: Rect2 in [Rect2(982, 200, 104, 90), Rect2(1090, 200, 58, 30)]:
		solids[r] = r
	if st.is_built("school"):
		var desk: Thing = prop("desk", DESK, Rect2(-26, -20, 52, 20), "Look at the drawings")
		desk.shadow_half = 26.0
		desk.on_use = func() -> void: main.say_lines(["A fish. A sun. A round door with two amber eyes, and nine cats in front of it, all of them the same size."])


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
	hero.hold_up("rusty_sword", "You took the Old Arc Blade.", func() -> void:
		st.add("axe")
		hero.hold_up("axe", "You took the Arc Axe."))


func _show_box() -> void:
	var n: String = "crew_box" if st.box.is_empty() else "crew_box_full"
	crew_box.picture(Art.tex("props/" + n), Art.prop_foot(n))


func _empty_box() -> void:
	st.empty_box()
	Sound.play("take_up")
	if not st.box.is_empty():
		main.say_why("You can't carry all of it.")
	_show_box()


## The pot they all eat from, in the middle of where they sit of an evening.
func _build_pot() -> void:
	pot = prop("pot_0", POT, Rect2(-13, -8, 26, 9))
	pot.id = "pot"
	pot.shadow_half = 14.0
	pot.hidden_word = func() -> String: return "The pot: %d portion%s" % [st.pot, "" if st.pot == 1 else "s"]
	pot.on_use = func() -> void: main.open_menu("pot")
	show_pot()


## Empty, enough for tonight at the most, or more than that.
func show_pot() -> void:
	var n: String = "pot_%d" % (0 if st.pot <= 0 else (1 if st.pot < st.mouths() * 2 else 2))
	pot.picture(Art.tex("props/" + n), Art.prop_foot(n))


## Dead it stands in the dark; mended, the whole bunker stands in the light over it.
func _build_table() -> void:
	var lit: bool = st.is_built("table")
	var n: String = "plan_table" if lit else "plan_table_dead"
	var t: Thing = prop(n, TABLE, Rect2(-34, -18, 68, 18), "The plan" if lit else "The plan table is dark")
	t.id = "plan"
	t.shadow_half = 40.0
	t.on_use = _use_table
	if not lit:
		return
	for k: int in 3:
		var pool: Polygon2D = Polygon2D.new()
		var pts: PackedVector2Array = []
		for a: int in 40:
			pts.append((Vector2(cos(a * TAU / 40.0) * 78.0, sin(a * TAU / 40.0) * 26.0) * [1.0, 0.72, 0.5][k]).round())
		pool.polygon = pts
		pool.position = TABLE + Vector2(0, -12)
		pool.color = Color(0.27, 0.85, 0.88, 0.07)
		pool.z_index = -8
		under.add_child(pool)
	t.high = 30.0
	beam = Sprite2D.new()
	beam.texture = Art.tex("props/plan_light")
	beam.centered = false
	beam.position = -Art.prop_foot("plan_light")
	t.add_child(beam)


func _use_table() -> void:
	if not st.is_built("table"):
		st.begin_quest("home")
		if st.plan == "":
			st.plan = "table"
	main.open_menu("plan")


func way_in() -> Vector2:
	return Vector2(440, 352)


func _room(p: Vector2) -> int:
	if p.y > 322.0:
		return -1
	for i: int in ROOMS.size():
		if p.x >= ROOMS[i][0] and p.x < ROOMS[i][1]:
			return i
	return -1


## Out by the opening of the one room, along the walkway, and in by the other's.
func way_for(from: Vector2, to: Vector2) -> Array[Vector2]:
	var a: int = _room(from)
	var b: int = _room(to)
	var out: Array[Vector2] = []
	if a != b:
		if a >= 0:
			out.append_array(_round_desk(from) + [Vector2(ROOMS[a][2], 304), Vector2(ROOMS[a][2], 336)])
		if b >= 0:
			out.append_array([Vector2(ROOMS[b][2], 336), Vector2(ROOMS[b][2], 304)] + _round_desk(to))
	if b == 0:
		out.append_array(_round_pot(from if out.is_empty() else out[-1], to))
	out.append(to)
	return out


## Between the way into the fourth room and a place behind the low table there, or at its far end.
func _round_desk(p: Vector2) -> Array[Vector2]:
	if p.x < DESK.x - 28.0 or p.x > 1284.0:
		return []
	return [Vector2(1156, 262)] if p.y < DESK.y - 20.0 else [Vector2(DESK.x, 306)]


## Nobody walks through the pot: if it is on their way they go round it, on the nearer side.
func _round_pot(from: Vector2, to: Vector2) -> Array[Vector2]:
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(POT + Vector2(0, -4), from, to)
	if near.distance_to(POT + Vector2(0, -4)) > 16.0 or near == from or near == to:
		return []
	return [Vector2(POT.x + 8.0, POT.y + 20.0)]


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
	c.position = PLATE if on else Vector2(120, 264)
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


func _open_door() -> void:
	if not st.flags.has("took_blade"):
		main.say_why("Not with empty paws. There is a blade on the workbench.")
		Sound.play("nope")
		return
	if not st.flags.has("met_bram") and not st.flags.has("outside"):
		main.say_why("Old Bram, in the workshop, wants a word with you first.")
		Sound.play("nope")
		return
	hero.begin(Hero.STILL, 99.0)
	opening = 0.0
	Sound.play("charger_paw", 0.6)


func entered(from: String) -> void:
	if from.begins_with("work "):
		var s: Array = State.work_data(from.trim_prefix("work "))["stand"]
		hero.position = Vector2(s[0], s[1])
		hero.face = s[2]
		return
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
	time += delta
	if beam != null:
		beam.modulate.a = 0.86 + 0.08 * sin(time * 2.1) - (0.22 if fmod(time, 5.3) < 0.07 else 0.0)
	if glow != null:
		glow.modulate.a = 0.8 + 0.13 * sin(time * 2.6) + 0.07 * sin(time * 7.3)
		if fmod(time, 0.9) < delta:
			fx.burst(Vector2(252, 206), ["fff0a8", "ffb43a"], 2, 22.0, 40.0)
	if lamp_glow != null:
		lamp_glow.modulate.a = 0.9 + 0.1 * sin(time * 1.3)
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
