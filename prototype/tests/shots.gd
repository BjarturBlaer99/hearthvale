extends SceneTree
## Pictures of the running game, for looking at.  godot --path prototype -s res://tests/shots.gd -- <folder> [names]
## It needs a window. Its saves go to a folder of its own.

var main: Node
var out: String = ""
var only: PackedStringArray = []


func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	out = a[0]
	only = a.slice(1)
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func wants(name: String) -> bool:
	return only.is_empty() or name in only


func snap(name: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/" + name + ".png")
	print("shot ", name)


func wait(t: float) -> void:
	await create_timer(t).timeout


func to(zone: String, at: Vector2, face: String = "down", from: String = "x") -> void:
	main._build(zone, from)
	main.title.open = false
	main.talk.open = false
	main.menu.kind = ""
	main.zone.hero.position = at
	main.zone.hero.face = face
	main.hud.place_left = 0.0
	main.hud.news.clear()
	main.hud.tip_left = 99.0
	main.hud.tip = ""


func _run() -> void:
	var game: Node = root.get_node("Game")
	game.folder = "user://test_saves"
	seed(7)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await wait(0.5)
	if wants("title"):
		await snap("title")
	game.new_game()
	main._begin(game.state)
	var st: RefCounted = game.state
	for f: String in ["plate"]:
		st.flags[f] = true
	if wants("bunker_start"):
		st.flags.erase("plate")
		to("bunker", Vector2(300, 260))
		await wait(0.2)
		main.zone.hero.position = Vector2(200, 280)
		await snap("bunker_start")
		st.flags["plate"] = true
	st.flags["took_blade"] = true
	st.minute = 600.0
	if wants("bunker"):
		to("bunker", Vector2(690, 300), "right")
		await snap("bunker")
	if wants("garden"):
		to("garden", Vector2(396, 303), "left")
		await wait(0.2)
		await snap("garden")
	if wants("garden_night"):
		st.minute = 1290.0
		to("garden", Vector2(396, 303), "left")
		await wait(0.2)
		await snap("garden_night")
		st.minute = 600.0
	if wants("garden_sun"):
		st.flags["sun_wound"] = true
		to("garden", Vector2(396, 303), "left")
		await wait(0.2)
		await snap("garden_sun")
		st.minute = 1290.0
		to("garden", Vector2(396, 303), "left")
		await wait(0.2)
		await snap("garden_sun_night")
		st.minute = 600.0
		st.flags.erase("sun_wound")
	if wants("foes"):
		await _foes(st, false)
	if wants("foes_night"):
		await _foes(st, true)
	if wants("tall_one"):
		await _tall_one(st)
	if wants("street"):
		to("street", Vector2(1000, 300), "right")
		await wait(0.2)
		Input.action_press("right")
		Input.action_press("run")
		await wait(0.3)
		main.zone.hero.position = Vector2(985, 392)
		await process_frame
		await snap("street")
		Input.action_release("right")
		Input.action_release("run")
	if wants("street_west"):
		to("street", Vector2(420, 320), "right")
		await wait(0.3)
		await snap("street_west")
	if wants("street_night"):
		st.minute = 1290.0
		st.add("lantern")
		to("street", Vector2(985, 392), "right")
		await wait(0.5)
		await snap("street_night")
		st.minute = 600.0
	if wants("street_east"):
		to("street", Vector2(1640, 340), "right")
		await wait(0.3)
		await snap("street_east")
	if wants("lot"):
		for i: int in 6:
			st.built["%d,1" % (38 + i)] = {"id": "fence", "age": 0}
		st.built["38,2"] = {"id": "lamp_post", "age": 0}
		st.built["40,2"] = {"id": "watch_fire", "age": 0}
		st.built["42,2"] = {"id": "chest", "age": 0}
		st.built["43,2"] = {"id": "bench", "age": 0}
		st.built["44,1"] = {"id": "plate_wall", "age": 0}
		st.built["45,1"] = {"id": "sapling", "age": 5}
		for i: int in 5:
			st.built["%d,3" % (39 + i)] = {"id": "path", "age": 0}
		st.dug["46,2"] = 1
		st.minute = 1250.0
		to("street", Vector2(980, 536), "right")
		await wait(0.4)
		await snap("lot")
		st.minute = 600.0
	if wants("build"):
		st.add("fence", 6)
		st.add("lamp_post", 2)
		st.add("bench", 1)
		to("street", Vector2(980, 536), "down")
		await wait(0.3)
		main.zone.start_building()
		await wait(0.4)
		await snap("build")
		main.zone.stop_building()
	if wants("poses"):
		await _poses(st)
	await _crew(st)
	await _new_home(st)
	await _light_and_fire(st)
	await _a_home(st)
	st.minute = 600.0
	for p: Array in [["tilda", 706, 276], ["bram", 224, 250], ["pip", 402, 276]]:
		if wants(p[0]):
			to("bunker", Vector2(p[1], p[2]), "left")
			await wait(0.2)
			for t: Node in main.zone.things:
				if t.id == p[0]:
					main.talk_to(t)
			await wait(1.0)
			main.talk.say_yes()
			await wait(2.6)
			await snap(p[0])
	for k: Dictionary in [{"coin": 60, "scrap": 12, "wood": 9, "stone": 5, "coal": 6, "wire": 2, "turnip": 3, "carrot": 1, "berries": 4, "egg": 2, "hoe": 1, "watering_can": 1, "turnip_seeds": 5, "bow": 1, "arrow": 20, "bomb": 3, "shield": 1, "axe": 1, "rusty_sword": 1, "copper_ore": 6}]:
		for id: String in k:
			st.add(id, k[id])
	for m: Array in [["pack", ""], ["craft", ""], ["shop", ""], ["pause", ""], ["quests", ""], ["help", ""], ["settings", ""], ["bar", ""]]:
		if wants("menu_" + m[0]):
			to("bunker", Vector2(156, 250), "up")
			main.menu.open(m[0], m[1])
			await wait(0.1)
			await snap("menu_" + m[0])
			main.menu.kind = ""
	quit()


## The crew at home at their work, by the stove, under the tree and asleep; and out with him, each in turn.
func _crew(st: RefCounted) -> void:
	st.flags["met_bram"] = true
	for l: Array in [["home_work", "bunker", 600.0, Vector2(330, 246), "down"], ["home_doors", "bunker", 600.0, Vector2(740, 270), "left"], ["home_other", "bunker", 600.0, Vector2(300, 246), "left"],
			["home_stove", "bunker", 1200.0, Vector2(130, 276), "left"], ["home_bed", "bunker", 1400.0, Vector2(470, 280), "up"], ["home_tree", "garden", 1200.0, Vector2(400, 290), "left"], ["home_garden", "garden", 600.0, Vector2(330, 300), "left"]]:
		if not wants(l[0]):
			continue
		st.minute = l[2]
		st.work = {"tilda": "bake", "bram": "darts", "pip": "garden"} if l[0] in ["home_other", "home_garden"] else {}
		st.box = {"scrap": 1} if l[0] == "home_work" else {}
		if l[0] == "home_tree":
			st.flags["sun_wound"] = true
		to(l[1], l[3], l[4])
		await wait(1.1)
		await snap(l[0])
		st.flags.erase("sun_wound")
	st.work = {}
	st.minute = 600.0
	for who: String in ["tilda", "bram", "pip"]:
		if not wants("with_" + who):
			continue
		st.take_along(who)
		to("street", Vector2(700, 400), "right")
		for f: Node in main.zone.foes.duplicate():
			f.queue_free()
		main.zone.foes.clear()
		main.zone.mate.position = Vector2(672, 402)
		await wait(0.2)
		var i: int = 0
		var foe: Script = load("res://scripts/foe.gd")
		foe.make(main.zone, "sweeper", Vector2(820, 390))
		foe.make(main.zone, "sweeper", Vector2(840, 430))
		var had: int = -1
		for k: int in 900:
			await process_frame
			var m: Node2D = main.zone.mate
			if m.act != had:
				had = m.act
				await wait(0.05 if m.act == 1 else 0.02)
				if m.act == 1 and i < 3:
					await snap("with_%s_%d_wind" % [who, i])
					while m.act == 1 and not m.hit:
						await process_frame
					await wait(0.03)
					await snap("with_%s_%d_hit" % [who, i])
					i += 1
			if i >= 2:
				break
		main.zone.mate.safe = 0.0
		main.zone.mate.struck(30, main.zone.mate.position + Vector2(5, 0), 0.0)
		await wait(0.6)
		await snap("with_%s_down" % who)
		st.send_home()


## The plan table, the pot, the kitchen and Hazel.
func _new_home(st: RefCounted) -> void:
	st.flags["met_bram"] = true
	st.flags["took_blade"] = true
	st.minute = 600.0
	st.hungry = false
	var kit: Dictionary = {"scrap": 21, "wire": 2, "part": 1, "stone": 14, "clay": 5, "glass": 1, "turnip": 4, "tin": 3, "stew": 1}
	for l: Array in [["table_dark", [], 0, 600.0, Vector2(802, 306), "right", "", 12], ["plan_dark", [], 0, 600.0, Vector2(802, 306), "right", "plan", 12],
			["table", ["built_table"], 0, 600.0, Vector2(802, 306), "right", "", 12], ["plan", ["built_table"], 2, 600.0, Vector2(802, 306), "right", "plan", 12],
			["plan_later", ["built_table", "built_water"], 3, 600.0, Vector2(802, 306), "right", "plan", 12], ["pot_empty", [], 0, 600.0, Vector2(110, 292), "left", "", 0],
			["pot", [], 0, 600.0, Vector2(110, 292), "left", "pot", 9], ["hazel_door", ["built_table", "built_water", "built_kitchen", "came_hazel"], 0, 480.0, Vector2(770, 268), "right", "", 12],
			["kitchen", ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"], 0, 600.0, Vector2(130, 280), "left", "", 12],
			["water", ["built_table", "built_water"], 0, 600.0, Vector2(376, 300), "left", "", 12],
			["kitchen_supper", ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"], 0, 1200.0, Vector2(140, 286), "left", "", 12],
			["kitchen_night", ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"], 0, 1400.0, Vector2(470, 290), "up", "", 12],
			["hungry", ["built_kitchen", "came_hazel", "met_hazel"], 0, 700.0, Vector2(140, 286), "left", "", 0]]:
		if not wants(l[0]):
			continue
		for f: String in ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"]:
			st.flags.erase(f)
		for f: String in l[1]:
			st.flags[f] = true
		for id: String in kit:
			st.pack[id] = kit[id]
		st.plan = "" if l[1].is_empty() or "built_kitchen" in l[1] else "kitchen"
		st.minute = l[3]
		st.pot = l[7]
		st.hungry = l[0] == "hungry"
		to("bunker", l[4], l[5])
		await wait(0.9)
		if l[6] != "":
			main.open_menu(l[6])
			main.menu.cursor = l[2]
			main.menu.fill()
			await wait(0.2)
		await snap(l[0])
	if wants("chosen"):
		st.flags["built_table"] = true
		st.plan = "kitchen"
		to("street", Vector2(620, 330), "right")
		main.hud.plan_left = 9.0
		main.hud.step_left = 9.0
		await wait(0.4)
		await snap("chosen")
	if wants("hazel_talk"):
		for f: String in ["built_table", "built_water", "built_kitchen", "came_hazel"]:
			st.flags[f] = true
		st.flags.erase("met_hazel")
		st.minute = 480.0
		st.plan = ""
		to("bunker", Vector2(776, 266), "right")
		await wait(0.4)
		for t: Node in main.zone.things:
			if t.id == "hazel":
				main.talk_to(t)
		await wait(1.6)
		await snap("hazel_talk")
		main.talk.open = false
	st.hungry = false


## The star forge, the closed room, and Soot and Fern in them.
func _light_and_fire(st: RefCounted) -> void:
	var first: Array = ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel", "met_bram", "took_blade"]
	var both: Array = first + ["built_forge", "built_room", "came_soot", "met_soot", "came_fern", "met_fern"]
	var old: Dictionary = st.pack.duplicate()
	st.day = 11
	st.hp_max = 10
	st.hp = 10
	st.quests = {"main": 8, "crew": 2, "home": 3, "fire": 0}
	st.tracked = "fire"
	st.pack = {"coin": 84, "water": 3, "iron_bar": 2, "part": 6, "stone": 9, "bomb": 3, "wood": 12, "fibre": 40, "scrap": 15, "copper_bar": 2, "wire": 1, "spring": 1, "coal": 4, "iron_ore": 7}
	for l: Array in [["rubble", first, "bunker", 600.0, Vector2(820, 338), "right", "", 0], ["plan_forge", first, "bunker", 600.0, Vector2(802, 306), "right", "plan", 3],
			["plan_room", first, "bunker", 600.0, Vector2(802, 306), "right", "plan", 4], ["plan_sun", first, "bunker", 600.0, Vector2(802, 306), "right", "plan", 5],
			["plan_shut", ["built_table"], "bunker", 600.0, Vector2(802, 306), "right", "plan", 3], ["plan_feast", both, "bunker", 600.0, Vector2(802, 306), "right", "plan", 8],
			["forge", both, "bunker", 600.0, Vector2(146, 290), "right", "", 0], ["forge_menu", both, "bunker", 600.0, Vector2(252, 246), "up", "smelt", 1],
			["forge_night", first + ["built_forge", "came_soot", "met_soot"], "bunker", 1400.0, Vector2(222, 262), "right", "", 0],
			["soot_door", first + ["built_forge", "came_soot"], "bunker", 480.0, Vector2(772, 266), "left", "", 0], ["both_door", first + ["built_forge", "built_room", "came_soot", "came_fern"], "bunker", 480.0, Vector2(790, 284), "down", "", 0],
			["room", both, "bunker", 600.0, Vector2(1118, 284), "up", "", 0], ["room_night", both, "bunker", 1400.0, Vector2(1140, 270), "left", "", 0],
			["supper_seven", both, "bunker", 1200.0, Vector2(174, 296), "left", "", 0], ["tree_seven", both + ["sun_wound"], "garden", 1200.0, Vector2(372, 312), "left", "", 0]]:
		if not wants(l[0]):
			continue
		for f: String in both + ["sun_wound"]:
			st.flags.erase(f)
		for f: String in l[1]:
			st.flags[f] = true
		st.minute = l[3]
		st.pot = 20
		st.hungry = false
		st.plan = ""
		st.work = {}
		# a heart more with the room, and nothing left of the errand once both are in
		st.hp_max = 12 if "built_room" in l[1] else 10
		st.hp = st.hp_max
		st.quests["fire"] = 2 if "met_fern" in l[1] else 0
		st.quests["main"] = 10 if "sun_wound" in l[1] else 8
		st.tracked = "main" if "met_fern" in l[1] else "fire"
		to(l[2], l[4], l[5])
		if l[0] == "forge":
			for t: Node in main.zone.things:
				if t.id == "soot":
					t.position = Vector2(160, 330)
					t.far = true
					t.settled = false
					main.zone.solids.erase(t)
					t.route.assign([Vector2(286, 266)])
		await wait(1.0)
		if l[6] != "":
			main.open_menu(l[6])
			main.menu.cursor = l[7]
			main.menu.fill()
			await wait(0.2)
		await snap(l[0])
	for who: String in ["soot", "fern"]:
		if not wants(who + "_talk"):
			continue
		for f: String in both:
			st.flags[f] = true
		st.flags.erase("met_" + who)
		st.minute = 480.0
		to("bunker", Vector2(774, 264) if who == "soot" else Vector2(806, 256), "left" if who == "soot" else "right")
		await wait(0.4)
		for t: Node in main.zone.things:
			if t.id == who:
				main.talk_to(t)
		await wait(1.8)
		await snap(who + "_talk")
		main.talk.open = false
	st.pack = old
	st.day = 1
	st.hp_max = 8
	st.hp = 8
	for f: String in both + ["sun_wound"]:
		st.flags.erase(f)
	for f: String in ["met_bram", "took_blade"]:
		st.flags[f] = true


## The last part of the plan: the lamp over the door from both sides of it, the school, all nine, and the feast.
func _a_home(st: RefCounted) -> void:
	var seven: Array = ["built_table", "built_water", "built_kitchen", "built_forge", "built_room", "sun_wound", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "met_bram", "met_pip", "met_tilda", "took_blade", "hens", "clock_beaten"]
	var lit: Array = seven + ["built_light", "came_dot", "met_dot", "came_button", "met_button"]
	var all: Array = lit + ["built_school"]
	var old: Dictionary = st.to_dict()
	st.day = 19
	st.hp_max = 12
	st.hp = 12
	st.quests = {"main": 10, "crew": 2, "home": 3, "fire": 2, "nine": 1}
	st.hens = [{"petted": false, "egg": false}, {"petted": false, "egg": false}]
	for i: int in 14:
		st.beds[i].merge({"soil": "tilled", "crop": ["turnip", "carrot", "pumpkin"][i % 3], "age": i % 3, "wet": true}, true)
	st.pack = {"coin": 212, "water": 3, "glass": 5, "copper_bar": 2, "part": 8, "coal": 11, "wood": 24, "iron_bar": 1, "fibre": 41, "scrap": 30, "pie": 2, "stew": 2, "soup": 2, "bread": 2, "blossom": 5, "iron_sword": 1, "axe": 1}
	for l: Array in [["plan_light", seven, "bunker", 600.0, Vector2(802, 306), "right", "plan", 6], ["plan_school", seven, "bunker", 600.0, Vector2(802, 306), "right", "plan", 7], ["plan_seven", seven, "bunker", 600.0, Vector2(802, 306), "right", "plan", 8],
			["plan_nine", all, "bunker", 600.0, Vector2(802, 306), "right", "plan", 8], ["lamp_in", lit, "bunker", 600.0, Vector2(748, 284), "right", "", 0],
			["lamp_day", lit, "street", 700.0, Vector2(330, 300), "down", "", 0], ["lamp_night", lit, "street", 1320.0, Vector2(330, 300), "down", "", 0], ["lamp_tram", lit, "street", 1320.0, Vector2(860, 420), "right", "", 0],
			["two_door", seven + ["built_light", "came_dot", "came_button"], "bunker", 480.0, Vector2(746, 294), "right", "", 0], ["play", lit, "garden", 700.0, Vector2(372, 312), "right", "", 0],
			["school", all, "bunker", 900.0, Vector2(1140, 300), "right", "", 0], ["nine_beds", all, "bunker", 1400.0, Vector2(1140, 290), "left", "", 0], ["tree_nine", all, "garden", 1200.0, Vector2(372, 312), "left", "", 0],
			["stove_nine", all, "bunker", 1200.0, Vector2(174, 296), "left", "", 0], ["garden_after", all + ["built_feast"], "garden", 700.0, Vector2(372, 312), "right", "", 0], ["garden_after_night", all + ["built_feast"], "garden", 1260.0, Vector2(372, 312), "right", "", 0]]:
		if not wants(l[0]):
			continue
		for f: String in all + ["built_feast"]:
			st.flags.erase(f)
		for f: String in l[1]:
			st.flags[f] = true
		st.minute = l[3]
		st.pot = 30
		st.hungry = l[0] == "stove_nine"
		st.plan = "light" if l[0] == "lamp_tram" else ""
		st.work = {}
		st.quests["nine"] = 3 if "built_school" in l[1] else (2 if "built_light" in l[1] else 1)
		if "built_feast" in l[1]:
			st.quests["nine"] = 4
		st.tracked = "nine" if not "built_feast" in l[1] else "main"
		to(l[2], l[4], l[5])
		await wait(2.4 if l[2] == "street" else 1.2)
		if l[6] != "":
			main.open_menu(l[6])
			main.menu.cursor = l[7]
			main.menu.fill()
			await wait(0.2)
		await snap(l[0])
	for who: String in ["dot", "button"]:
		if not wants(who + "_talk"):
			continue
		for f: String in lit:
			st.flags[f] = true
		st.flags.erase("met_" + who)
		st.minute = 480.0
		to("bunker", Vector2(752, 268), "right")
		await wait(0.4)
		for t: Node in main.zone.things:
			if t.id == who:
				main.talk_to(t)
		await wait(0.5)
		main.talk.say_yes()
		main.talk.say_yes()
		await wait(1.2)
		await snap(who + "_talk")
		main.talk.open = false
	if wants("feast"):
		for f: String in all:
			st.flags[f] = true
		st.flags.erase("built_feast")
		st.quests["nine"] = 3
		st.minute = 900.0
		st.tally["engine"] = 61
		st.tally["cook"] = 38
		to("bunker", Vector2(802, 306), "right")
		main.build_work("feast")
		await wait(3.2)
		await snap("feast")
		for i: int in 10:
			await wait(0.2)
			main.talk.say_yes()
			if main.talk.open and i in [1, 4, 6]:
				await wait(0.55)
				await snap("feast_%s" % main.talk.who)
			main.talk.say_yes()
		await wait(3.4)
		await snap("last_page")
		main._wake(false)
		await wait(2.6)
		await snap("morning_after")
		main.talk.open = false
	var was: RefCounted = st.get_script().from_dict(old)
	for f: String in st.FIELDS:
		st.set(f, was.get(f))


## Each of them as it goes about its business, laid out before him.
func _foes(st: RefCounted, dark: bool) -> void:
	st.minute = 1290.0 if dark else 600.0
	to("street", Vector2(1480, 360), "right")
	await wait(0.1)
	for f: Node in main.zone.foes.duplicate():
		f.queue_free()
	main.zone.foes.clear()
	var modes: Array = [["sweeper", 1540, 320, "walk"], ["sweeper", 1560, 372, "wind"], ["sweeper", 1530, 420, "bite"], ["ram", 1660, 340, "walk"], ["ram", 1680, 410, "daze"], ["sweeper", 1370, 350, "flee"], ["moth", 1400, 420, "walk"], ["moth", 1610, 440, "dive"]]
	for l: Array in modes:
		var f: Node2D = main.zone.foes[0].make(main.zone, l[0], Vector2(l[1], l[2])) if not main.zone.foes.is_empty() else load("res://scripts/foe.gd").make(main.zone, l[0], Vector2(l[1], l[2]))
		f.set_process(false)
		f.mode = l[3]
		f.time = 0.3
		f.frame_time = 0.2 * modes.find(l)
		f.look_right = l[1] < 1480
		f.height = 26.0 if l[3] == "walk" and l[0] == "moth" else (8.0 if l[0] == "moth" else 0.0)
		f._show()
	Input.action_press("block")
	st.add("shield")
	if dark:
		st.add("lantern")
	await wait(0.25)
	await snap("foes_night" if dark else "foes")
	Input.action_release("block")
	st.minute = 600.0


## The Tall One: walking, looking, worn out.
func _tall_one(st: RefCounted) -> void:
	st.minute = 1290.0
	st.add("lantern")
	st.add("shield")
	var i: int = st.quests["main"]
	st.quests["main"] = 8
	to("street", Vector2(1560, 420), "right")
	await wait(0.2)
	var c: Node2D = main.zone.clock_foe
	for m: Array in [["walk", 0.3], ["stomp_up", 0.4], ["gaze", 1.1], ["wound", 0.5], ["dead", 0.5]]:
		c.set_process(false)
		c.alarmed = true
		c.mode = m[0]
		c.time = m[1]
		c.beam = main.zone.hero.position
		c._show()
		await wait(0.15)
		await snap("tall_one_" + m[0])
	st.quests["main"] = i
	st.minute = 600.0


## Him at work, close by: each stroke, each way, cut out and laid side by side.
func _poses(st: RefCounted) -> void:
	for id: String in ["iron_sword", "axe", "pickaxe", "hoe", "watering_can", "shovel", "bow", "bomb", "shield"]:
		st.add(id)
	st.add("arrow", 20)
	st.can_water = 10
	to("street", Vector2(700, 420), "down")
	for f: Node in main.zone.foes.duplicate():
		f.queue_free()
	main.zone.foes.clear()
	await wait(0.2)
	var h: Node2D = main.zone.hero
	var out_im: Image = Image.create(14 * 84, 4 * 84, false, Image.FORMAT_RGB8)
	var row: int = 0
	for side: String in ["down", "up", "right", "left"]:
		var col: int = 0
		for a: Array in [["slash", 0.03], ["slash", 0.09], ["slash", 0.17], ["heavy", 0.12], ["spin", 0.2], ["lunge", 0.12], ["axe", 0.1], ["pickaxe", 0.24], ["hoe", 0.24], ["watering_can", 0.24], ["bow", 0.1], ["bow", 0.2], ["block", 0.0], ["hold", 0.3]]:
			h.face = side
			h.position = Vector2(700, 420)
			h.begin(0, 0.0)
			main.zone.fx.bits.clear()
			main.zone.fx.trails.clear()
			match a[0]:
				"slash", "heavy", "spin", "lunge": h._swing(a[0])
				"bow":
					h.tool_id = "bow"
					h.begin(4, 0.42)
				"block": Input.action_press("block")
				"hold": h.hold_up("spring")
				_:
					h.tool_id = a[0]
					h.begin(3, 0.4)
			var t: float = 0.0
			while t < a[1]:
				await process_frame
				t += root.get_process_delta_time()
			await RenderingServer.frame_post_draw
			var im: Image = root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var c: Vector2 = h.position - main.zone.cam.round()
			out_im.blit_rect(im, Rect2i(int(c.x) - 42, int(c.y) - 62, 84, 84), Vector2i(col * 84, row * 84))
			Input.action_release("block")
			col += 1
		row += 1
	out_im.save_png(out + "/poses.png")
	print("shot poses")
