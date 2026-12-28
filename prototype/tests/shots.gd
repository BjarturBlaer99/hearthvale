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
	for p: Array in [["tilda", 1336, 280], ["bram", 446, 288]]:
		if wants(p[0]):
			to("street", Vector2(p[1], p[2]), "up")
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
