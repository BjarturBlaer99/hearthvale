class_name ZoneStreet
extends Zone
## The city outside his door: one old street, what the war left of the late days in it, the dead towers behind,
## and the bare lot over the road.

const DOOR := Vector2(304, 246)
const LOT := Rect2(24, 460, 1872, 96)
const NIGHT := Color(0.34, 0.38, 0.62)
const CLOCK_AT := Vector2(1660, 366)
## The lamp over his door, and how far it holds what walks by night: as far as the fallen tram.
const LAMP := Vector2(304, 152)
const LIGHT_END := 946.0
## The signs and the burned places that give light of their own, and its colour (art_src/street.py draws them).
const SHINING: Array = [[52, 186, 62, "9d6bf0"], [304, 176, 66, "ffc060"], [454, 186, 62, "ff7ab0"], [531, 186, 60, "6fe8f0"], [753, 186, 62, "ffb060"], [891, 186, 60, "80f0a0"], [1337, 190, 74, "6fe8f0"], [1462, 187, 62, "ffb060"], [1846, 186, 60, "9d6bf0"],
	[127, 112, 48, "ff7ab0"], [829, 110, 48, "6fe8f0"], [1167, 108, 48, "9d6bf0"], [1414, 106, 48, "ff7ab0"], [742, 398, 52, "a0f070"], [212, 388, 46, "a0f070"], [1290, 410, 56, "a0f070"], [1690, 330, 50, "a0f070"]]

var lamps: Array[Vector2] = []
var fires: Array[Vector2] = []
var blocks: Dictionary = {}
var fire_frames: Array[Sprite2D] = []
var was_night: bool = false
var clock_foe: Foe
var building: bool = false
var ghost: Sprite2D
var frame: Line2D
var ghost_cell: Vector2i
var chosen: int = 0
var time: float = 0.0
var sky: Node2D
var night_sky: Sprite2D
var glow: Sprite2D
## What the lamp over his door throws up past the roofs, by night.
var beam: Sprite2D


func clock_awake() -> bool:
	return clock_foe != null and is_instance_valid(clock_foe) and clock_foe.alarmed and clock_foe.mode != "dead"


func tune() -> String:
	if clock_awake():
		return "boss"
	return "night" if st.is_night() else "village"


func words() -> String:
	return "Tabby Street"


func build() -> void:
	extent = Vector2(1920, 560)
	top = -30.0
	_sky()
	backdrop(Art.tex("street"))
	floor_rect(14, 250, 1906, 555)
	_props()
	_finds()
	_door()
	if st.is_built("light"):
		_build_light()
	_land()
	# the sun core waits where the Tall One fell, whatever became of him that night
	if st.flags.has("clock_beaten") and not st.flags.has("sun_wound") and st.count("spring") == 0 and not st.lying.get(key, []).any(func(l: Array) -> bool: return l[0] == "spring"):
		drop("spring", 1, CLOCK_AT)
	was_night = st.is_night()
	_spawn()
	for l: Array in SHINING:
		light(Vector2(l[0], l[1]), l[2], Color(l[3]) * 1.06)


## The sky and the dead towers, far off: they move half as fast as the street. By night another sky comes
## over the first, and what gives light of its own lies bright on the dark street.
func _sky() -> void:
	sky = Node2D.new()
	sky.z_index = -12
	under.add_child(sky)
	for n: String in ["sky", "sky_night"]:
		var s: Sprite2D = Sprite2D.new()
		s.texture = Art.tex(n)
		s.centered = false
		s.position.y = top
		sky.add_child(s)
		night_sky = s
	night_sky.material = Art.bright_material()
	glow = Sprite2D.new()
	glow.texture = Art.tex("street_glow")
	glow.centered = false
	glow.z_index = -9
	glow.material = Art.bright_material()
	under.add_child(glow)


func look() -> void:
	super()
	sky.position.x = roundf(cam.x * 0.5)


# ------------------------------------------------------------ what stands there

func _lamp(kind: String, at: Vector2) -> void:
	prop(kind, at, Rect2(-6, -6, 12, 8))
	lamps.append(at)
	light(at + Vector2(0, -12), 92.0, Color(1.34, 1.06, 0.68))


func _props() -> void:
	for l: Array in [["lamp_a", 812, 271], ["lamp_b", 1041, 272], ["lamp_c", 1168, 272], ["lamp_d", 663, 352], ["lamp_a", 96, 272], ["lamp_b", 402, 272], ["lamp_c", 1452, 272], ["lamp_a", 1700, 352], ["lamp_b", 250, 352]]:
		_lamp(l[0], Vector2(l[1], l[2]))
	prop("tram", Vector2(946, 345), Rect2(-104, -26, 208, 28))
	for b: Array in [[1265, 253], [470, 254], [1786, 254]]:
		var t: Thing = prop("bin", Vector2(b[0], b[1]), Rect2(-10, -6, 20, 8))
		_searchable(t, "bin", "Search the bin", 2)
	prop("boards", Vector2(1147, 252), Rect2(-10, -5, 20, 7))
	prop("planks", Vector2(1187, 290), Rect2(-18, -6, 36, 8))
	prop("boards", Vector2(60, 252), Rect2(-10, -5, 20, 7))
	light(Vector2(1336, 236), 74.0, Color(1.3, 1.08, 0.74))
	light(Vector2(304, 226), 60.0, Color(0.92, 1.12, 0.84))
	var pump: Thing = prop("pump", Vector2(520, 262), Rect2(-10, -8, 20, 10), "Fill the flask")
	pump.on_use = func() -> void: main.fill_flask("ditch_water")
	pump.on_tool = func(id: String) -> String:
		if Db.item(id).get("tool") != "can":
			return "no"
		main.fill_flask("ditch_water")
		return ""


func _searchable(t: Thing, table: String, word: String, days: int) -> void:
	var pid: String = "%s@%d,%d" % [table, t.position.x, t.position.y]
	var full: Callable = func() -> bool: return not st.is_gone(pid)
	var show: Callable = func() -> void:
		if table != "bin":
			var n: String = table if full.call() else table + "_done"
			t.picture(Art.tex("props/" + n), Art.prop_foot(n))
	show.call()
	t.hidden_word = func() -> String: return word if full.call() else ""
	t.on_use = func() -> void:
		Sound.play("search")
		t.jolt()
		fx.burst(t.position + Vector2(0, -12), ["8b969c", "8a4a32", "b9b6ae"], 8, 60.0, 80.0)
		for l: Array in st.roll(table, pid, 1 if table == "bin" else 2 + (1 if st.level("scav") >= 2 else 0)):
			drop(l[0], l[1], t.position + Vector2(randf_range(-22, 22), randf_range(7, 14)))
		st.clear_place(pid, days)
		st.count_deed("search")
		st.practise("scav")
		show.call()


func _finds() -> void:
	for h: Array in [[150, 300], [560, 420], [1240, 424], [1500, 300], [1846, 330], [60, 420]]:
		_searchable(prop("heap", Vector2(h[0], h[1]), Rect2(-20, -10, 40, 11)), "heap", "Search the heap", 2)
	for h: Array in [[36, 264], [1410, 262], [1560, 432]]:
		_searchable(prop("trunk", Vector2(h[0], h[1]), Rect2(-12, -7, 24, 8)), "trunk", "Open the pod", 4)
	for b: Array in [[370, 420], [180, 402], [1380, 330], [1600, 300], [1760, 420], [760, 420]]:
		_workable("beam", Vector2(b[0], b[1]), Rect2(-20, -7, 40, 8), "axe", 3, "wood", 3, ["b98350", "8a5a38"], "cut", 3)
	for r: Array in [["stone", 1552, 262], ["coal", 1586, 270], ["iron", 1622, 262], ["copper", 1664, 268], ["stone", 1700, 264], ["iron", 1736, 270], ["copper", 1770, 262], ["coal", 1640, 292], ["stone", 1580, 300]]:
		var what: String = {"stone": "stone", "coal": "coal", "iron": "iron_ore", "copper": "copper_ore"}[r[0]]
		_workable("rock_" + r[0], Vector2(r[1], r[2]), Rect2(-11, -8, 22, 9), "pick", 2, what, 3 if r[0] == "stone" else 2, ["b9b6ae", "8d8b86", "615f60"], "rock_break", 1)
	for i: int in 26:
		var at: Vector2 = Vector2(50 + i * 71 + (i * 37) % 40, [474, 498, 536, 520, 482, 548][i % 6])
		if i % 7 != 3:
			_weed(at, i % 2)
	for m: Array in [["berries", 90, 520], ["mushroom", 1896, 262], ["berries", 1480, 540], ["mushroom", 340, 546], ["mushroom", 1090, 530]]:
		_forage(m[0], Vector2(m[1], m[2]))
	_great_heap()


## Something worked with a tool: so many strokes, and what it was made of lies there.
func _workable(name: String, at: Vector2, ground: Rect2, tool: String, blows: int, gives: String, n: int, chips: Array, noise: String, days: int) -> void:
	var pid: String = "%s@%d,%d" % [name, at.x, at.y]
	if st.is_gone(pid):
		return
	var t: Thing = prop(name, at, ground)
	t.set_meta("left", blows)
	t.on_tool = func(id: String) -> String:
		if Db.item(id).get("tool") != tool:
			return "no" if Db.item(id).get("tool") in ["can", ""] else ("It wants an axe." if tool == "axe" else "It wants a pick.")
		t.set_meta("left", int(t.get_meta("left")) - 1)
		t.jolt()
		Sound.play("pick" if tool == "pick" else "cut")
		fx.burst(at + Vector2(0, -8), chips, 8, 70.0, 80.0)
		if int(t.get_meta("left")) <= 0:
			Sound.play(noise)
			fx.burst(at + Vector2(0, -6), chips, 16, 90.0, 110.0)
			drop(gives, n + (1 if st.level("scav") >= 3 else 0), at + Vector2(randf_range(-6, 6), 2))
			st.clear_place(pid, days)
			st.count_deed(tool)
			st.practise("scav")
			remove_thing(t)
		return ""


func _weed(at: Vector2, k: int) -> void:
	var pid: String = "weed@%d,%d" % [at.x, at.y]
	if st.is_gone(pid) or st.built.has(State.cell_key(cell_at(at))):
		return
	var t: Thing = prop("weeds_%d" % k, at)
	t.on_blow = func(_dir: Vector2) -> bool:
		Sound.play("cut")
		fx.burst(at + Vector2(0, -6), ["a8b458", "8cc152", "4f8a3c"], 9, 60.0, 80.0)
		drop("fibre", 1 + randi() % 2, at)
		if randf() < 0.18:
			drop(["carrot_seeds", "turnip_seeds"][randi() % 2], 1, at + Vector2(8, 2))
		st.clear_place(pid, 2)
		remove_thing(t)
		return true


func _forage(id: String, at: Vector2) -> void:
	var pid: String = "forage@%d,%d" % [at.x, at.y]
	if st.is_gone(pid):
		return
	var t: Thing = thing(pid, at, "Pick")
	t.picture(Art.icon(id), Vector2(13, 22))
	t.shadow_half = 6.0
	t.on_use = func() -> void:
		if st.room(id) < 1:
			return
		st.give(id, 2)
		Sound.play("harvest")
		st.clear_place(pid, 2)
		remove_thing(t)


func _great_heap() -> void:
	var at: Vector2 = Vector2(1868, 276)
	if not st.flags.has("heap_blown"):
		var h: Thing = thing("great_heap", at)
		h.picture(Art.placed("bigrubble"), Vector2(24, 68))
		fill(h, Rect2(-22, -14, 44, 15))
		h.on_tool = func(id: String) -> String: return "It doesn't shift. A shock charge might do it." if Db.item(id).get("tool") == "pick" else "no"
		h.set_meta("bomb", func() -> void:
			st.flags["heap_blown"] = true
			fx.burst(at + Vector2(0, -14), ["8d8b86", "8a4636", "bcb8ae", "77747a"], 40, 150.0, 170.0)
			Sound.play("rock_break")
			Sound.play("secret")
			remove_thing(h)
			_strongbox(at))
	else:
		_strongbox(at)


func _strongbox(at: Vector2) -> void:
	var open: bool = st.flags.has("plans")
	var b: Thing = thing("strongbox", at)
	b.picture(Art.placed("strongbox_open" if open else "strongbox"), Vector2(24, 68))
	fill(b, Rect2(-15, -12, 30, 13))
	b.hidden_word = func() -> String: return "" if st.flags.has("plans") else "Open the strongbox"
	b.on_use = func() -> void:
		if not st.take("key"):
			Sound.play("nope")
			main.say_why("It is locked. It wants a key plate.")
			return
		st.flags["plans"] = true
		b.picture(Art.placed("strongbox_open"), Vector2(24, 68))
		Sound.play("door")
		drop("heart_piece", 1, at + Vector2(0, 14))
		hero.hold_up("iron_sword", "Plans for a Nova Blade! The workbench can make it now.")


func _door() -> void:
	var t: Thing = thing("door", DOOR + Vector2(0, 2), "Go home", true)
	t.spot = Rect2(-22, -8, 44, 10)
	t.on_use = func() -> void:
		Sound.play("door", 0.8)
		main.go("bunker", "street")


func _build_light() -> void:
	for n: String in ["door_beam", "door_lamp"]:
		var s: Sprite2D = Sprite2D.new()
		s.texture = Art.tex("props/" + n)
		s.centered = false
		s.position = LAMP - Art.prop_foot(n)
		s.z_index = -8
		s.material = Art.bright_material()
		under.add_child(s)
		if n == "door_beam":
			beam = s
	light(LAMP + Vector2(0, 90), 430.0, Color(0.98, 0.84, 0.62))


func entered(_from: String) -> void:
	st.flags["outside"] = true
	hero.position = DOOR + Vector2(0, 12)
	hero.face = "down"


# ------------------------------------------------------------ what walks there

func _spawn() -> void:
	if held_off():
		for f: Foe in foes.duplicate():
			if f.kind != "clock" and f.position.x < LIGHT_END:
				f.turn_back(LIGHT_END)
	var list: Array = [["s1", "sweeper", 170, 360], ["s2", "sweeper", 1210, 380], ["s3", "sweeper", 1540, 380], ["r1", "ram", 1740, 400]]
	if st.is_night():
		list.append_array([["m1", "moth", 640, 330], ["m2", "moth", 1120, 350], ["m3", "moth", 1580, 330], ["s4", "sweeper", 720, 410], ["s5", "sweeper", 90, 480], ["r2", "ram", 1330, 500]])
	# the east end is the Tall One's own once it walks: the others keep out of its way
	var clocks: bool = st.is_night() and st.step_of("main") == "clock"
	if clocks:
		for f: Foe in foes.duplicate():
			if f.position.x > 1250.0 and f.kind != "clock":
				foes.erase(f)
				f.queue_free()
	for l: Array in list:
		if (clocks and float(l[2]) > 1250.0) or (held_off() and float(l[2]) < LIGHT_END):
			continue
		if st.is_gone("foe:" + l[0]) or foes.any(func(f: Foe) -> bool: return f.id == l[0]):
			continue
		var at: Vector2 = Vector2(l[2], l[3])
		for i: int in 12:
			if (can_stand(at, Vector2(24, 6)) and at.distance_to(hero.position) > 150.0) or i == 11:
				break
			at = Vector2(l[2] + randf_range(-90, 90), clampf(l[3] + randf_range(-60, 60), 300, 540))
		Foe.make(self, l[1], at, l[0])
	if st.is_night() and st.step_of("main") == "clock" and clock_foe == null:
		clock_foe = Foe.make(self, "clock", CLOCK_AT)


func foe_gone(f: Foe) -> void:
	super(f)
	if f.kind == "ram" and st.quests.has("box") and st.count("key") == 0 and not st.flags.has("plans"):
		drop("key", 1, f.position + Vector2(0, 8))
	elif f.kind == "ram" and not st.flags.has("plans") and st.count("key") == 0 and randf() < 0.5:
		drop("key", 1, f.position + Vector2(0, 8))


## With a lamp over his door nothing wild comes nearer than the fallen tram by night, but for the Tall One.
func held_off() -> bool:
	return st.is_built("light") and st.is_night()


## How far something may have come that was at one place along the street and would be at another.
func hold_back(was: float, now: float) -> float:
	return now if now >= LIGHT_END or not held_off() else maxf(now, minf(was, LIGHT_END))


## Ward beacons hold all but the Tall One off after dark, and so does his own door.
func fire_push(p: Vector2) -> Vector2:
	var away: Vector2 = Vector2(3, 0) if held_off() and p.x < LIGHT_END else Vector2.ZERO
	for f: Vector2 in (fires if st.lamps_lit() else []) + [DOOR]:
		var d: float = p.distance_to(f)
		var r: float = 112.0 if f != DOOR else 70.0
		if d < r and d > 0.1:
			away += (p - f) / d * (1.0 - d / r) * 3.0
	return away


# ------------------------------------------------------------ the lot: digging and building

func cell_at(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / 24.0), floori((p.y - LOT.position.y) / 24.0))


func foot_of(c: Vector2i) -> Vector2:
	return Vector2(c.x * 24 + 12, LOT.position.y + (c.y + 1) * 24)


func on_lot(c: Vector2i) -> bool:
	return c.x >= 1 and c.x < 79 and c.y >= 0 and c.y < 4


func _land() -> void:
	for key: String in st.dug:
		_show_hole(_cell(key))
	for key: String in st.built:
		_show_built(_cell(key))


static func _cell(key: String) -> Vector2i:
	var w: PackedStringArray = key.split(",")
	return Vector2i(int(w[0]), int(w[1]))


func _show_hole(c: Vector2i) -> void:
	var t: Thing = thing("hole", foot_of(c), "", true)
	t.picture(Art.placed("hole"), Vector2(24, 68))
	blocks[State.cell_key(c) + "h"] = t


func _show_built(c: Vector2i) -> void:
	var key: String = State.cell_key(c)
	var b: Dictionary = st.built[key]
	var id: String = b["id"]
	var it: Dictionary = Db.item(id)
	if blocks.has(key + "h"):
		remove_thing(blocks[key + "h"])
		blocks.erase(key + "h")
	var t: Thing = thing("built_" + id, foot_of(c), "", id == "path")
	if id == "watch_fire":
		t.picture(Art.piece("fire", Rect2(0, 0, 48, 72)), Vector2(24, 68))
		fire_frames.append(t.sprite)
		fires.append(t.position)
	elif id == "sapling":
		var stage: int = 0
		for need: float in it["grows"]:
			stage += 1 if int(b["age"]) >= need else 0
		t.picture(Art.placed("sapling%d" % stage), Vector2(24, 68))
	else:
		t.picture(Art.placed(id), Vector2(24, 68))
	if it["solid"]:
		fill(t, Rect2(-12, -13, 24, 13) if id in ["fence", "plate_wall"] else Rect2(-10, -11, 20, 11))
	if it.has("light"):
		light(t.position + Vector2(0, -10), float(it["light"]), Color(1.4, 1.04, 0.62))
	match id:
		"chest":
			t.word = "Open the chest"
			t.on_use = func() -> void: main.open_store("yard", t)
		"bench":
			t.word = "Rest"
			t.on_use = func() -> void:
				if int(st.flags.get("rested", 0)) == st.day:
					main.say_why("You have had your rest today.")
					return
				st.flags["rested"] = st.day
				st.energy = minf(300.0, st.energy + 40.0)
				st.heal(2)
				Sound.play("heart")
				st.news.emit("You sat a while. It helped.", "")
	blocks[key] = t


func work(id: String) -> String:
	var why: String = super(id)
	if why != "no" or Db.item(id).get("tool") != "shovel":
		return why
	var c: Vector2i = cell_at(hero.position + hero.ahead() * 20.0 + Vector2(0, -4))
	if not on_lot(c):
		return "no"
	if st.built.has(State.cell_key(c)):
		return "Something stands there."
	if st.dug.has(State.cell_key(c)):
		return "You have dug there already."
	if not _clear(c):
		return "Something is in the way."
	Sound.play("hoe", 0.8)
	var at: Vector2 = foot_of(c)
	fx.burst(at + Vector2(0, -10), ["6b4a3a", "4a3530", "8a6248"], 14, 70.0, 90.0)
	for l: Array in st.dig(c):
		drop(l[0], l[1], at + Vector2(0, -4))
	_show_hole(c)
	return ""


## Whether nothing of the street's own fills any of a cell.
func _clear(c: Vector2i) -> bool:
	var r: Rect2 = Rect2(c.x * 24, LOT.position.y + c.y * 24, 24, 24)
	for k: Variant in solids:
		if (solids[k] as Rect2).intersects(r):
			return false
	for t: Thing in things:
		if t.id.begins_with("weeds") or t.id.begins_with("forage"):
			if r.has_point(t.position + Vector2(0, -2)):
				return false
	return true


func start_building() -> void:
	if hero.position.y < 430.0:
		main.say_why("You can only build on the bare lot over the road.")
		Sound.play("nope")
		return
	if main.placeables().is_empty() and st.built.is_empty():
		main.say_why("You have nothing to set down. Make something at the workbench.")
		Sound.play("nope")
		return
	building = true
	chosen = 0
	ghost = Sprite2D.new()
	ghost.centered = false
	ghost.z_index = 5
	over.add_child(ghost)
	frame = Line2D.new()
	frame.points = PackedVector2Array([Vector2(0, 0), Vector2(23, 0), Vector2(23, 23), Vector2(0, 23)])
	frame.closed = true
	frame.width = 1.0
	frame.z_index = 4
	over.add_child(frame)
	ghost_cell = cell_at(hero.position + hero.ahead() * 24.0)
	ghost_cell.x = clampi(ghost_cell.x, 1, 78)
	ghost_cell.y = clampi(ghost_cell.y, 0, 3)
	Sound.play("menu_select")


func stop_building() -> void:
	building = false
	if ghost != null:
		ghost.queue_free()
		frame.queue_free()
		ghost = null


func why_not() -> String:
	var list: Array = main.placeables()
	if list.is_empty():
		return "You have nothing left to set down."
	if not on_lot(ghost_cell):
		return "Only on the bare lot."
	var id: String = list[posmod(chosen, list.size())]
	var why: String = st.why_not_place(ghost_cell, id, not _clear(ghost_cell) and not st.built.has(State.cell_key(ghost_cell)))
	if why == "" and Db.item(id)["solid"]:
		var r: Rect2 = Rect2(ghost_cell.x * 24, LOT.position.y + ghost_cell.y * 24, 24, 24).grow_individual(6, 0, 6, 4)
		if r.has_point(hero.position):
			return "You are standing there."
		for f: Foe in foes:
			if r.has_point(f.position):
				return "Something is standing there."
	return why


func set_down() -> void:
	var why: String = why_not()
	if why != "":
		Sound.play("nope")
		return
	var list: Array = main.placeables()
	st.place(ghost_cell, list[posmod(chosen, list.size())])
	_show_built(ghost_cell)
	Sound.play("set_down")
	fx.burst(foot_of(ghost_cell), ["6b4a3a", "8a6248"], 8, 50.0, 30.0)


func lift() -> void:
	var key: String = State.cell_key(ghost_cell)
	var at: Vector2 = foot_of(ghost_cell)
	var id: String = st.take_up(ghost_cell)
	match id:
		"":
			return
		"full":
			main.say_why("Empty the chest first.")
			Sound.play("nope")
			return
		"room":
			main.say_why("You can carry no more of those.")
			Sound.play("nope")
			return
	var t: Thing = blocks[key]
	if id == "watch_fire":
		fires.erase(at)
		fire_frames.erase(t.sprite)
	for l: Dictionary in lights.duplicate():
		if (l["node"] as PointLight2D).position == at + Vector2(0, -10):
			lights.erase(l)
			(l["node"] as PointLight2D).queue_free()
	remove_thing(t)
	blocks.erase(key)
	Sound.play("take_up")


func _process(delta: float) -> void:
	super(delta)
	time += delta
	for s: Sprite2D in fire_frames:
		(s.texture as AtlasTexture).region.position.x = (int(time * 7.0) % 4) * 48
	var dark: float = snappedf(st.darkness(), 0.05)
	set_dark(dark, NIGHT)
	night_sky.modulate.a = dark
	glow.modulate.a = dark * (0.93 + 0.07 * sin(time * 5.0))
	if beam != null:
		beam.modulate.a = dark * (0.92 + 0.08 * sin(time * 1.3))
	if hero.lamp == null and st.count("lantern") > 0:
		hero.lamp = light(Vector2(0, -16), 84.0, Color(1.16, 1.02, 0.8), false, hero)
	if st.is_night() != was_night:
		was_night = st.is_night()
		_spawn()
		if was_night:
			st.news.emit("Night. More wild things are walking." if not held_off() else "Night. Your lamp is lit: nothing wild comes past the tram.", "")
			Sound.play("boss_die", 1.8)
	if building and ghost != null:
		var list: Array = main.placeables()
		ghost.visible = not list.is_empty()
		if not list.is_empty():
			var id: String = list[posmod(chosen, list.size())]
			ghost.texture = Art.piece("fire", Rect2(0, 0, 48, 72)) if id == "watch_fire" else Art.placed("sapling0" if id == "sapling" else id)
		ghost.position = foot_of(ghost_cell) - Vector2(24, 68)
		ghost.modulate = Color(0.6, 1.0, 0.6, 0.75) if why_not() == "" else Color(1.0, 0.45, 0.4, 0.75)
		frame.position = Vector2(ghost_cell.x * 24, LOT.position.y + ghost_cell.y * 24) + Vector2(0.5, 0.5)
		frame.default_color = Color("f2c458") if list.is_empty() else (Color("a8d070") if why_not() == "" else Color("e0705a"))


func view(at: Vector2) -> Vector2:
	return Vector2(at.x - 320, (at.y - 318.0) * 0.86)
