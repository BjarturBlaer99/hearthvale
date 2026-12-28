class_name ZoneGarden
extends Zone
## The garden under the city: four stone beds, a cherry tree and a painted sun.

const SPOTS: Array[Vector2] = [
	Vector2(216, 231), Vector2(236, 231), Vector2(256, 231), Vector2(384, 231), Vector2(404, 231), Vector2(424, 231),
	Vector2(160, 344), Vector2(182, 344), Vector2(204, 344), Vector2(226, 344), Vector2(414, 344), Vector2(436, 344), Vector2(458, 344), Vector2(480, 344)]

var plants: Array[Sprite2D] = []
var soil: Array[Polygon2D] = []
var night: Sprite2D
var nest: Thing
var sun: Sprite2D


func tune() -> String:
	return "homestead"


func words() -> String:
	return "The Garden"


func build() -> void:
	extent = Vector2(640, 360)
	backdrop(Art.tex("garden"))
	night = Sprite2D.new()
	night.texture = Art.tex("garden_night")
	night.centered = false
	night.z_index = -9
	under.add_child(night)
	walk.append(PackedVector2Array([Vector2(184, 212), Vector2(456, 212), Vector2(604, 358), Vector2(36, 358)]))
	for r: Rect2 in [Rect2(200, 224, 72, 20), Rect2(368, 224, 72, 20), Rect2(136, 320, 110, 40), Rect2(120, 336, 20, 24), Rect2(394, 320, 110, 40), Rect2(500, 336, 20, 24), Rect2(304, 258, 28, 9)]:
		solids[r] = r
	var tree: Thing = thing("tree", Vector2(316, 264))
	tree.picture(Art.tex("props/tree"), Vector2(76, 134))
	for i: int in SPOTS.size():
		_bed(i)
	var way: Thing = thing("way", Vector2(209, 212), "Go in", true)
	way.spot = Rect2(-15, -8, 30, 8)
	way.on_use = func() -> void: main.go("bunker", "garden")
	var paint: Thing = thing("sun", Vector2(320, 212), "", true)
	paint.spot = Rect2(-36, -10, 72, 8)
	paint.hidden_word = func() -> String: return "Set the mainspring" if st.count("spring") > 0 else ("Look at the sun" if st.flags.has("sun_wound") else "Look at the painting")
	paint.on_use = _use_sun
	if st.flags.has("sun_wound"):
		_wake_sun()
	_pickup("hoe", Vector2(166, 262), "took_hoe", "You took the Hoe.")
	_pickup("watering_can", Vector2(470, 262), "took_can", "You took the Watering Can.")
	for i: int in 2:
		if not st.is_gone("petal%d" % i):
			var p: Thing = thing("petal%d" % i, [Vector2(268, 286), Vector2(366, 268)][i], "Pick up")
			p.picture(Art.tex("petal"), Vector2(6, 10))
			p.on_use = func() -> void:
				if st.room("blossom") > 0:
					st.give("blossom")
					st.clear_place(p.id, 1)
					Sound.play("take_up")
					remove_thing(p)
	if st.flags.has("hens"):
		_bring_hens()
	refresh()


func _pickup(id: String, at: Vector2, flag: String, text: String) -> void:
	if st.flags.has(flag):
		return
	var t: Thing = thing(id, at, "Take")
	t.picture(Art.icon(id), Vector2(13, 20))
	t.shadow_half = 8.0
	t.on_use = func() -> void:
		st.flags[flag] = true
		st.add(id)
		if id == "watering_can":
			st.can_water = 10
		remove_thing(t)
		hero.hold_up(id, text)


func _bed(i: int) -> void:
	var dark: Polygon2D = Polygon2D.new()
	var w: float = 9.0 if i < 6 else 10.0
	var h: float = 7.0 if i < 6 else 14.0
	dark.polygon = PackedVector2Array([Vector2(-w, -h), Vector2(w, -h), Vector2(w, 0), Vector2(-w, 0)])
	dark.position = SPOTS[i] + Vector2(0, 1 if i < 6 else 4)
	dark.z_index = -8
	under.add_child(dark)
	for k: int in 3:
		var l: Line2D = Line2D.new()
		var y: float = -h + (k + 0.7) * h / 3.0
		l.points = PackedVector2Array([Vector2(-w + 1, y), Vector2(w - 1, y)])
		l.width = 1.0
		dark.add_child(l)
	soil.append(dark)
	var t: Thing = thing("bed%d" % i, SPOTS[i] + Vector2(0, 0.0 if i < 6 else -4.0))
	t.spot = Rect2(-7, -8, 14, 10) if i < 6 else Rect2(-9, -22, 18, 20)
	var s: Sprite2D = Sprite2D.new()
	s.centered = false
	t.add_child(s)
	plants.append(s)
	t.hidden_word = func() -> String: return "Harvest" if st.is_ripe(i) else ""
	t.on_use = func() -> void:
		if st.harvest(i):
			Sound.play("harvest")
			fx.burst(t.position + Vector2(0, -8), ["8cc152", "4f8a3c"], 8, 50.0, 60.0)
			refresh()
	t.on_tool = func(id: String) -> String:
		var why: String = st.work_bed(i, id)
		if why == "":
			var kind: String = Db.item(id).get("tool", "seed")
			Sound.play({"hoe": "hoe", "can": "pour", "seed": "plant"}[kind])
			fx.burst(t.position + Vector2(0, -4), {"hoe": ["6f4a39", "482c2f", "8cc152"], "can": ["b8ecf6", "4a9ac4"], "seed": ["d9c08a", "a88f60"]}[kind], 9, 46.0, 60.0)
			refresh()
		return why


## Shows every bed as it is.
func refresh() -> void:
	for i: int in SPOTS.size():
		var b: Dictionary = st.beds[i]
		var s: Sprite2D = plants[i]
		s.visible = b["soil"] == "wild" or b["crop"] != ""
		if b["soil"] == "wild":
			s.texture = Art.piece("wild", Rect2(int(b["kind"]) * 28, 0, 28, 32))
			s.position = Vector2(-14, -28)
		elif b["crop"] != "":
			var row: int = (Art.info("items")["crops"] as Array).find(b["crop"])
			s.texture = Art.piece("crops", Rect2(st.crop_stage(i) * 24, row * 32, 24, 32))
			s.position = Vector2(-12, -28)
		soil[i].visible = b["soil"] == "tilled"
		soil[i].color = Color("2a1a20") if b["wet"] else Color("5a3a30")
		for l: Line2D in soil[i].get_children():
			l.default_color = Color("452c30") if b["wet"] else Color("7a5240")


func _bring_hens() -> void:
	if nest != null:
		return
	st.check_quests()
	nest = thing("nest", Vector2(496, 292), "")
	nest.picture(Art.piece("nest", Rect2(0, 0, 48, 72)), Vector2(24, 68))
	fill(nest, Rect2(-12, -9, 24, 9))
	nest.hidden_word = func() -> String: return "Take the egg" if st.hens.any(func(h: Dictionary) -> bool: return h["egg"]) else ""
	nest.on_use = func() -> void:
		for h: Dictionary in st.hens:
			if h["egg"] and st.room("egg") > 0:
				h["egg"] = false
				st.give("egg")
				Sound.play("take_up")
				break
		_show_nest()
	_show_nest()
	for i: int in st.hens.size():
		Hen.make(self, i, Vector2(300 + i * 60, 300 - i * 14))


func _show_nest() -> void:
	var full: bool = st.hens.any(func(h: Dictionary) -> bool: return h["egg"])
	(nest.sprite.texture as AtlasTexture).region.position.x = 48 if full else 0


func _use_sun() -> void:
	if st.count("spring") > 0:
		st.take("spring")
		hero.hold_up("spring", "", func() -> void:
			st.flags["sun_wound"] = true
			_wake_sun()
			Sound.play("solved")
			shake = 0.3
			fx.burst(Vector2(320, 117), ["fff8d0", "ffe28a", "f2b236"], 60, 130.0, 130.0)
			main.ending())
	elif st.flags.has("sun_wound"):
		main.say_lines(["It turns, very slowly, and it is warm."])
	else:
		main.say_lines(["Somebody painted a sun for the people who would never see it again.", "Behind the paint, a clockwork. The place for its mainspring is empty."])


## The painted sun, wound: it shines.
func _wake_sun() -> void:
	if sun != null:
		return
	sun = Sprite2D.new()
	sun.texture = Art.tex("ui/glow")
	sun.position = Vector2(320, 117)
	sun.scale = Vector2(0.72, 0.72)
	sun.modulate = Color(1.0, 0.86, 0.42, 0.42)
	sun.z_index = -7
	under.add_child(sun)


func entered(_from: String) -> void:
	st.flags["in_garden"] = true
	hero.position = Vector2(192, 220)
	hero.face = "down"


func _process(delta: float) -> void:
	super(delta)
	night.modulate.a = snappedf(st.darkness(), 0.2)
	if st.flags.has("hens") and nest == null:
		_bring_hens()


func view(_at: Vector2) -> Vector2:
	return Vector2.ZERO
