extends SceneTree
## Plays the small game from the title to its ending and past it, by pressing its keys, and checks each
## thing that can be done on the way.
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd              (the whole game)
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd -- part=2    (one part of seven, begun
##       from what the part before it would have left; the seven can run side by side)
##   ... -- seed=3     (other luck: what heaps hold, how engines wander)
##   godot --path prototype --fixed-fps 60 -s res://tests/play.gd -- pictures=<folder>     (with pictures)

var main: Node
var bot: RefCounted
var game: Node
var out: String = ""
var shots: int = 0
var part: int = 0
var luck: int = 5


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("part="):
			part = int(a.trim_prefix("part="))
		elif a.begins_with("seed="):
			luck = int(a.trim_prefix("seed="))
		elif a.begins_with("pictures=") and DisplayServer.get_name() != "headless":
			out = a.trim_prefix("pictures=")
			DirAccess.make_dir_recursive_absolute(out)
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_run.call_deferred()


func snap(name: String) -> void:
	if out == "":
		return
	await RenderingServer.frame_post_draw
	shots += 1
	root.get_texture().get_image().save_png("%s/%02d_%s.png" % [out, shots, name])


func _run() -> void:
	seed(luck)
	game = root.get_node("Game")
	game.folder = "user://test_play%d_%d" % [part, luck]
	for f: String in ["", ".backup", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.folder + "/slot_1.json" + f))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	bot = load("res://tests/bot.gd").new(self, main)
	await bot.wait(0.5)
	await bot.click(main.title._rect(main.title.lines.find("New game")).get_center())
	await bot.wait(1.2)
	main.st.seed_number = luck
	var parts: Array[Callable] = [_day_one, _day_two, _the_clock, _after, _works, _light_and_fire, _a_home]
	if part > 1:
		await bot.talk()
		_as_after(part - 1)
		main._build("bunker", "")
	for i: int in parts.size():
		if part in [0, i + 1] and bot.faults.size() < 6:
			await parts[i].call()
	print("\n%d faults" % bot.faults.size())
	for f: String in bot.faults:
		print("  - ", f)
	quit(mini(1, bot.faults.size()))


## What the parts before would have left him with.
func _as_after(done: int) -> void:
	var st: RefCounted = main.st
	for f: String in ["took_blade", "plate", "in_garden", "took_hoe", "took_can", "outside", "met_bram", "met_pip", "met_tilda", "clock_told", "hens", "first_seeds"]:
		st.flags[f] = true
	st.day = 1 + done
	st.quests = {"main": 8, "pip": 1, "tilda": 0}
	st.tally = {"engine": 4, "sow": 4, "water": 4}
	st.check_quests()
	var kit: Dictionary = {"rusty_sword": 1, "axe": 1, "hoe": 1, "watering_can": 1, "shield": 1, "shovel": 1, "pickaxe": 1, "bow": 1, "arrow": 12, "bomb": 3, "water": 2, "tin": 6, "coal": 6, "stone": 4, "carrot_seeds": 2, "coin": 30}
	for id: String in kit:
		st.add(id, kit[id])
	st.can_water = 10
	for i: int in 4:
		st.beds[i].merge({"soil": "tilled", "crop": "turnip", "age": done}, true)
	if done == 1:
		for id: String in ["bench", "fence", "lamp_post", "watch_fire", "chest"]:
			st.add(id, 2)
	else:
		st.hens[0]["egg"] = true
		st.furnace = {"makes": "copper_bar", "n": 1, "ready": true}
		st.flags["heap_blown"] = true
		st.quests["box"] = 0
	st.quests["home"] = 0
	st.plan = "table"
	if done >= 3:
		for f: String in ["clock_beaten", "sun_wound"]:
			st.flags[f] = true
		st.quests["main"] = 10
	if done >= 5:
		for f: String in ["built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"]:
			st.flags[f] = true
		st.plan = ""
		st.pot = 12
		st.check_quests()
	if done >= 6:
		for f: String in ["built_forge", "built_room", "came_soot", "met_soot", "soot_bed", "came_fern", "met_fern", "learn_bread", "nest_built"]:
			st.flags[f] = true
		st.hp_max += 2
		st.hp = st.hp_max
		st.day = 14
		st.pot = 16
		st.work = {"pip": "garden", "bram": "darts"}
		st.friends = {"pip": {"points": 44, "talked": 0, "gift": 0}, "tilda": {"points": 52, "talked": 0, "gift": 0}}
		for id: String in {"coin": 60, "glass": 4, "wood": 10, "fibre": 12, "scrap": 14, "carrot": 1, "egg": 1, "turnip": 2}:
			st.add(id, {"coin": 60, "glass": 4, "wood": 10, "fibre": 12, "scrap": 14, "carrot": 1, "egg": 1, "turnip": 2}[id])
		st.check_quests()


func _thing_state(id: String, n: int) -> bool:
	return main.st.count(id) >= n


func _day_one() -> void:
	var st: RefCounted = main.st
	bot.check(main.talk.open, "a new game opens with a few words")
	await bot.talk()
	await bot.settled()
	await snap("wake")
	await bot.use("bench")
	await bot.wait(0.4)
	await snap("blade")
	await bot.wait(2.6)
	bot.check(st.count("rusty_sword") == 1 and st.count("axe") == 1, "the blade and the axe are his")
	await bot.use("door")
	await bot.wait(1.6)
	bot.check(st.zone == "bunker", "the great door waits until he has spoken to Old Bram")
	await bot.speak("bram")
	bot.check(st.count("shield") == 1 and st.quests.has("crew"), "Old Bram gives him the shield, and tells him not to go alone")
	# the crate: along, then up onto the plate or down to it
	var c: Node2D = bot.find("crate")
	await bot.go(Vector2(c.position.x - 26.0, c.position.y - 4.0), 3.0)
	await push("right", func() -> bool: return c.position.x >= c.target.x - 1.0)
	await snap("crate")
	var above: bool = c.position.y < c.target.y
	await bot.go(Vector2(c.position.x, c.position.y + (-24.0 if above else 14.0)), 3.0)
	await push("down" if above else "up", func() -> bool: return st.flags.has("plate"))
	bot.check(st.flags.has("plate"), "the crate lies on the plate and the stairs are open")
	bot.check(main.zone.can_stand(Vector2(440, 350)), "the green stairs can be walked down")
	await bot.go(Vector2(440, 356), 3.0)
	await bot.wait(1.0)
	bot.check(st.zone == "garden", "he comes down into the garden")
	await bot.use("hoe")
	await bot.wait(1.4)
	await bot.use("watering_can")
	await bot.wait(1.4)
	bot.check(_thing_state("hoe", 1) and _thing_state("watering_can", 1), "the hoe and the can are his")
	for i: int in 4:
		await bot.work(bot.find("bed%d" % i), "hoe", 2)
	bot.check(st.beds[0]["soil"] == "tilled" and st.beds[3]["soil"] == "tilled", "four beds cleared and tilled")
	for i: int in 4:
		await bot.work(bot.find("bed%d" % i), "turnip_seeds", 1)
		await bot.work(bot.find("bed%d" % i), "watering_can", 1)
	bot.check(int(st.tally.get("sow", 0)) == 4 and int(st.tally.get("water", 0)) == 4, "four turnips sown and watered")
	await snap("garden_sown")
	for id: String in ["petal0", "petal1"]:
		await bot.use(id)
	bot.check(st.count("blossom") == 2, "two blossoms picked up")
	await bot.use("way")
	await bot.wait(1.0)
	bot.check(st.zone == "bunker", "he goes back in")
	st.thirst = 50.0
	await bot.tap("drink")
	bot.check(st.thirst > 90.0, "R drinks from the flask")
	await bot.use("barrel")
	bot.check(st.count("water") == 4 and st.can_water == 10, "the barrel fills the flask and the can")
	await bot.speak("pip")
	bot.check(st.quests.has("pip"), "Pip asks for a nest")
	await bot.speak("tilda", ["Do you need anything?"])
	bot.check(st.quests.has("tilda"), "Tilda asks for something green")
	await bot.speak("bram", ["I brought you something."])
	if main.menu.is_open():
		await bot.pick("Cherry Blossom")
		await bot.talk()
	bot.check(int(st.friends["bram"]["points"]) >= 26, "a blossom given to Old Bram")
	await _ask_along(0)
	await bot.use("door")
	await bot.wait(0.5)
	await snap("door_turning")
	await bot.wait(1.6)
	bot.check(st.zone == "street" and main.zone.mate != null and int(st.tally.get("along", 0)) == 1, "the great door opens on the street, for two")
	await snap("street")
	for i: int in 3:
		await _stop_an_engine()
	bot.check(int(st.tally.get("engine", 0)) >= 3, "three of the wild things driven off")
	for i: int in 9:
		await _search_one()
	bot.check(int(st.tally.get("search", 0)) >= 9, "nine places searched")
	for i: int in 4:
		await _work_one("beam", "axe", 3)
	bot.check(st.count("wood") >= 12, "wood cut from four beams")
	await _weeds(6)
	bot.check(st.count("fibre") >= 6, "fibre cut from the lot's weeds")
	await _home()
	await snap("home_again")
	await bot.speak("pip")
	bot.check(st.flags.has("hens"), "Pip builds the nest and brings the hens")
	await bot.speak("bram")
	bot.check(st.flags.has("clock_told") and st.count("bomb") >= 3, "Old Bram tells of the Tall One and gives charges")
	bot.check(st.quests.has("home") and st.plan == "table", "and of the plan table, and what this place was made for")
	await bot.speak("tilda", ["I have things to sell."])
	if main.menu.is_open():
		var had: int = st.count("coin")
		await snap("sell")
		await bot.pick("Logic Chip", 2)
		await bot.tab(0)
		await bot.pick("Carrot Seeds")
		bot.check(st.count("coin") != had and st.count("carrot_seeds") >= 1, "he sells and buys at Tilda's")
		await bot.leave()
	else:
		bot.fault("Tilda's counter did not open")
	await bot.use("bench")
	await bot.frames(3)
	await snap("workbench")
	for what: String in ["Light Spade", "Pulse Pick", "Pulse Caster", "Pulse Darts"]:
		await bot.pick(what)
	await bot.tab(1)
	for what: String in ["Bench", "Light Fence", "Glow Post", "Ward Beacon", "Field Chest"]:
		await bot.pick(what)
	bot.say("made: " + str(st.pack))
	await bot.leave()
	bot.check(st.count("pickaxe") == 1 and st.count("shovel") == 1, "the shovel and the pickaxe made")
	var tins: int = st.count("tin")
	st.energy = minf(st.energy, 200.0)
	await bot.tap("pack")
	await bot.pick("Old Tin")
	bot.check(st.count("tin") == tins - 1 and st.energy > 200.0, "he eats a tin from the pack")
	await bot.leave()
	await _sleep()
	bot.check(st.day == 2 and st.mate == "" and not st.box.is_empty(), "he sleeps, and it is the second day; there is something in the box: %s" % st.box)
	await bot.use("crew_box")
	await bot.wait(0.4)
	bot.check(st.box.is_empty() and st.is_done("crew"), "he takes what the crew made")


## Whose turn it is to come along: another each day, and another first with other luck.
func _ask_along(turn: int) -> void:
	var who: String = ["tilda", "bram", "pip"][(luck + turn) % 3]
	if main.st.spot_of(who) in ["bed", "mate"]:
		return
	if main.st.place_of(who)[0] == "garden":
		await _down()
	else:
		await _home()
	for i: int in 3:
		# they may have something of their own to say first
		if main.st.mate != who:
			await bot.speak(who, ["Come with me."])
			await bot.wait(0.3)
	bot.check(main.st.mate == who and main.zone.mate != null, "%s comes along" % who)


func push(side: String, till: Callable) -> void:
	Input.action_press(side)
	var t: float = 0.0
	while t < 14.0 and not till.call():
		await bot.frames(1)
		t += root.get_process_delta_time()
	Input.action_release(side)
	await bot.frames(1)
	bot.say("pushed %s: he is at %s, the crate at %s" % [side, bot.hero().position, bot.find("crate").position])


func _home() -> void:
	if main.st.zone == "street":
		await bot.use("door")
		await bot.wait(1.2)
	if main.st.zone == "garden":
		await bot.use("way")
		await bot.wait(1.0)
	bot.check(main.st.zone == "bunker", "he is home")


func _out() -> void:
	if main.st.zone == "garden":
		await _home()
	if main.st.zone == "bunker":
		await bot.use("door")
		await bot.wait(2.2)


func _down() -> void:
	if main.st.zone == "street":
		await _home()
	if main.st.zone == "bunker":
		await bot.go(Vector2(440, 356), 3.0)
		await bot.wait(1.0)


func _sleep() -> void:
	if main.st.zone != "bunker":
		await _home()
	var day: int = main.st.day
	await bot.use("bunk")
	await bot.pick("Sleep until morning")
	await bot.wait(3.0)
	await bot.talk()
	if main.st.day != day + 1:
		bot.fault("sleeping did not bring a new day")


func _nearest(what: String, ok: Callable = func(_t: Node) -> bool: return true) -> Node:
	var best: Node = null
	for t: Node in main.zone.things:
		if t.id.begins_with(what) and ok.call(t) and (best == null or t.position.distance_to(bot.hero().position) < best.position.distance_to(bot.hero().position)):
			best = t
	return best


func _stop_an_engine(kinds: Array = ["sweeper", "moth"]) -> bool:
	var best: Node2D = null
	for f: Node2D in main.zone.foes:
		if f.kind in kinds and (best == null or f.position.distance_to(bot.hero().position) < best.position.distance_to(bot.hero().position)):
			best = f
	if best == null:
		bot.say("no engine of %s is about" % [kinds])
		return false
	if best.kind == "ram":
		# the small ones round it first, as anyone would
		for f: Node2D in main.zone.foes.duplicate():
			if is_instance_valid(f) and f.kind == "sweeper" and f.position.distance_to(best.position) < 420.0:
				await bot.fight(f)
				await bot.gather()
		if main.st.hp <= 4 and main.st.count("roast_turnip") > 0:
			await _eat_turnip()
		if not is_instance_valid(best) or main.st.hp <= 0:
			return false
	var hp: int = main.st.hp
	var kind: String = best.kind
	var before: int = int(main.st.tally.get(kind, 0))
	await bot.fight(best)
	var won: bool = int(main.st.tally.get(kind, 0)) > before
	bot.say("%s %s, hearts %d to %d" % [kind, "stopped" if won else "not stopped", hp, main.st.hp])
	if won:
		await bot.gather()
	return won


func _eat_turnip() -> void:
	bot.let_go()
	await bot.tap("pack")
	await bot.pick("Roast Turnip")
	await bot.leave()


## If he has fallen, waits for the morning and has a good night after it.
func _get_up() -> bool:
	if main.st.hp > 0 and bot.hero().doing != 7 and not main.fading:
		# he may have fallen and woken at home already, with words still to be read
		await bot.talk()
		return false
	bot.say("he fell; he goes on the next day")
	bot.let_go()
	await bot.wait(4.5)
	await bot.talk()
	await _sleep()
	return true


func _clear_near() -> void:
	for i: int in 3:
		var near: Array = main.zone.foes.filter(func(f: Node2D) -> bool: return f.position.distance_to(bot.hero().position) < 150.0 and f.kind != "clock")
		if near.is_empty():
			return
		await bot.fight(near[0])
		await bot.gather()


func _search_one() -> void:
	await _clear_near()
	var t: Node = _nearest("", func(x: Node) -> bool: return x.id in ["heap", "trunk", "bin"] and x.says() != "")
	if t != null and await bot.use_it(t):
		await bot.wait(0.3)
		await bot.gather()


func _work_one(what: String, tool: String, blows: int) -> void:
	await _clear_near()
	var t: Node = _nearest(what)
	if t == null:
		bot.say("no %s left" % what)
		return
	for i: int in 3:
		if await bot.work(t, tool, blows + 1):
			break
		await _clear_near()
	if is_instance_valid(t) and t in main.zone.things:
		bot.fault("could not work %s at %s; he is at %s with %s" % [what, t.position, bot.hero().position, main.st.in_hand()])
	await bot.gather()


func _weeds(n: int) -> void:
	for i: int in n:
		await _clear_near()
		var t: Node = _nearest("weeds")
		if t == null:
			return
		var side: float = 1.0 if t.position.x < bot.hero().position.x else -1.0
		await bot.go(t.position + Vector2(26.0 * side, 2.0), 5.0)
		await bot.face("left" if side > 0.0 else "right")
		await bot.tap("attack")
		await bot.wait(0.4)
		await bot.gather()


func _day_two() -> void:
	var st: RefCounted = main.st
	for i: int in 2:
		if st.job_of("pip") != "garden":
			await bot.speak("pip", ["About your work.", "Mind the garden."])
		if st.job_of("bram") != "darts":
			await bot.speak("bram", ["About your work.", "Wind some darts."])
	bot.check(st.job_of("pip") == "garden" and st.job_of("bram") == "darts", "Pip and Old Bram are asked to do something else")
	await _down()
	for i: int in 4:
		await bot.work(bot.find("bed%d" % i), "watering_can", 1)
	for id: String in ["hen0", "hen1"]:
		await bot.use(id)
	bot.check(st.hens.size() == 2 and st.hens[0]["petted"], "a hen stroked")
	if st.count("carrot_seeds") > 0:
		await bot.work(bot.find("bed4"), "hoe", 2)
		await bot.work(bot.find("bed4"), "carrot_seeds", 1)
		await bot.work(bot.find("bed4"), "watering_can", 1)
	await snap("garden_day_two")
	await _ask_along(1)
	await _out()
	for what: String in ["rock_coal", "rock_iron", "rock_copper", "rock_iron", "rock_copper", "rock_coal", "rock_stone"]:
		await _work_one(what, "pickaxe", 2)
	bot.check(st.count("iron_ore") + st.count("copper_ore") >= 6, "ore broken out of the fallen house")
	await bot.go(Vector2(1868, 306), 6.0)
	await bot.face("up")
	await bot.hold("bomb")
	await bot.click(Vector2(320, 180))
	await bot.go(Vector2(1790, 330), 8.0, true)
	await bot.wait(1.6)
	await snap("bomb")
	bot.check(st.flags.has("heap_blown"), "a bomb shifts the great heap")
	await _to_the_lot()
	await _build()
	await _home()
	await bot.use("furnace")
	await bot.pick("Copper Bar")
	bot.check(not st.furnace.is_empty(), "the furnace is lit")
	await bot.leave()
	await bot.use("chest")
	var put: Array = ["stone", "Stone"] if st.count("stone") > 0 else ["scrap", "Scrap"]
	await bot.pick(put[1])
	bot.check(int(st.stores["home"].get(put[0], 0)) > 0, "%s put in the chest" % put[0])
	await bot.tab(1)
	await bot.pick(put[1])
	bot.check(st.count(put[0]) > 0 and st.stores["home"].is_empty(), "and taken out again")
	await bot.leave()
	await _sleep()


func _to_the_lot() -> void:
	await _clear_near()
	await bot.go(Vector2(1000, 500), 20.0, true)
	await _clear_near()
	await bot.go(Vector2(1000, 500), 20.0)


func _build() -> void:
	var st: RefCounted = main.st
	var z: Node = main.zone
	await bot.face("right")
	await bot.hold("shovel")
	var dug: int = st.dug.size()
	for i: int in 3:
		await bot.go(Vector2(1000 + i * 30, 500), 4.0)
		await bot.face("right")
		await bot.click(Vector2(320, 180))
		await bot.wait(0.5)
	await bot.gather()
	bot.check(st.dug.size() > dug, "%d cells dug on the lot" % (st.dug.size() - dug))
	await _clear_near()
	if main.placeables().is_empty():
		bot.say("he had not the makings of anything to set down")
		return
	var before: int = st.built.size()
	await bot.go(Vector2(1000, 510), 16.0)
	await bot.settled()
	await bot.tap("build")
	bot.check(z.building, "B opens building on the lot")
	if not z.building:
		return
	var list: Array = main.placeables()
	bot.say("to set down: %s" % [list])
	var cell: Vector2i = z.cell_at(bot.hero().position) + Vector2i(2, 0)
	for id: String in list:
		z.chosen = main.placeables().find(id)
		for i: int in 24:
			var at: Vector2i = Vector2i(cell.x + i % 8, i / 8)
			await bot.point(z.foot_of(at) - Vector2(0, 12) - z.cam)
			if z.why_not() == "":
				await bot.click(z.foot_of(at) - Vector2(0, 12) - z.cam)
				break
	await snap("building")
	bot.check(st.built.size() >= before + list.size(), "%d things set down" % (st.built.size() - before))
	var key: String = st.built.keys()[0]
	var id: String = st.built[key]["id"]
	var had: int = st.count(id)
	await bot.click(z.foot_of(z._cell(key)) - Vector2(0, 12) - z.cam, MOUSE_BUTTON_RIGHT)
	bot.check(st.count(id) == had + 1, "one of them taken up again")
	if z.building:
		await bot.click(z.foot_of(z._cell(key)) - Vector2(0, 12) - z.cam)
	if z.building:
		await bot.tap("build")
	bot.check(not z.building, "B closes it")
	if bot.find("built_bench") != null:
		st.energy = minf(st.energy, 200.0)
		await bot.use("built_bench")
		bot.check(int(st.flags.get("rested", 0)) == st.day, "he rests on the bench")


func _the_clock() -> void:
	var st: RefCounted = main.st
	await _down()
	for i: int in 4:
		if st.is_ripe(i):
			await bot.use("bed%d" % i)
	bot.check(st.count("turnip") >= 6, "the turnips are picked: %d" % st.count("turnip"))
	await bot.use("nest")
	bot.check(st.count("egg") >= 1, "an egg taken from the nest")
	await bot.work(bot.find("bed4"), "watering_can", 1)
	await _home()
	await bot.use("furnace")
	await bot.frames(2)
	bot.check(st.count("copper_bar") >= 1, "a copper bar taken from the furnace")
	await bot.leave()
	await bot.use("stove")
	await bot.pick("Roast Turnip", 2)
	bot.check(st.count("roast_turnip") == 2, "two turnips roasted")
	await snap("stove")
	await bot.leave()
	if st.count("turnip") >= 3:
		await bot.speak("tilda")
		bot.check(st.flags.has("tilda_fed"), "Tilda has her turnips")
	await _ask_along(2)
	await _out()
	for i: int in 3:
		if st.count("key") == 0:
			await _get_up()
			await _out()
			await _stop_an_engine(["ram"])
	await _get_up()
	await _out()
	bot.check(int(st.tally.get("ram", 0)) >= 1, "a shardback stopped")
	if st.count("key") == 0:
		bot.say("no key plate from the shardback yet")
	else:
		await bot.use("strongbox")
		await bot.wait(1.5)
		bot.check(st.flags.has("plans"), "the strongbox opened with the shardback's key plate")
		await bot.gather()
		bot.check(st.hp_max == 10, "a heart from under the strongbox")
	if st.count("bow") > 0 and st.count("arrow") > 0:
		var a: int = st.count("arrow")
		await bot.hold("bow")
		await bot.click(Vector2(320, 180))
		await bot.wait(0.5)
		bot.check(st.count("arrow") == a - 1, "an arrow shot")
		await bot.hold("rusty_sword")
	for night: int in 4:
		if st.flags.has("clock_beaten"):
			break
		await _get_up()
		await _out()
		st.minute = maxf(st.minute, 1195.0)
		await bot.wait(6.0)
		await snap("night")
		bot.check(main.zone.clock_foe != null, "after eight the Tall One is out")
		await bot.go(Vector2(1500, 330), 14.0, true)
		await snap("clock_far")
		await _fight_the_clock()
	bot.check(st.flags.has("clock_beaten"), "the Tall One is stopped")
	await bot.wait(2.5)
	for i: int in 3:
		# the strays it called are still about: first them, then what it dropped
		for f: Node2D in main.zone.foes.duplicate():
			if is_instance_valid(f) and f.kind == "sweeper" and f.position.distance_to(bot.hero().position) < 260.0:
				if st.hp <= 6 and st.count("roast_turnip") > 0 and bot.hero().doing == 0:
					await _eat_turnip()
				await bot.fight(f, 12.0)
		# he may stand a long way from where it fell
		for n: Node in main.zone.sorted.get_children():
			if "told" in n and n.id == "spring":
				await bot.go(n.position, 6.0)
				break
		await bot.gather()
		if st.count("spring") == 1:
			break
	if st.count("spring") == 0:
		bot.say("no sun core: he is at %s in the %s, the foes %s, on the ground %s" % [bot.hero().position, st.zone, main.zone.foes.map(func(f: Node2D) -> Array: return [f.kind, f.mode, f.position]), main.zone.sorted.get_children().filter(func(n: Node) -> bool: return "told" in n).map(func(n: Node2D) -> Array: return [n.id, n.position])])
	bot.check(st.count("spring") == 1, "the sun core is his")
	for i: int in 3:
		if st.hp <= 6 and st.count("roast_turnip") > 0:
			await _eat_turnip()
	await _down()
	if st.zone != "garden":
		# he fell on the way home, and woke there: the core is still his
		await bot.wait(2.0)
		await bot.talk()
		await _down()
	var cradle: Dictionary = st.work_data("sun")["needs"]
	if not st.has_all(cradle):
		await bot.use("sun")
		await bot.wait(0.3)
		bot.check(main.talk.open and st.count("spring") == 1, "the core wants a cradle: %s" % st.shortage(cradle))
		await bot.talk()
		await _bring("sun")
		await _down()
	await bot.use("sun")
	await bot.wait(1.5)
	await bot.talk()
	await bot.wait(3.8)
	bot.check(main.talk.open, "the sun has come up, and there is something to say of it")
	await snap("sun")
	await bot.talk()
	await bot.wait(0.5)
	bot.check(st.flags.has("sun_wound") and st.is_done("main"), "the sun is wound and the story done")
	await bot.wait(0.5)
	await snap("sun_after")


func _fight_the_clock() -> void:
	var st: RefCounted = main.st
	var f: Node2D = main.zone.clock_foe
	var day: int = st.day
	var pictures: Dictionary = {}
	for i: int in 150:
		if not is_instance_valid(f) or f.mode in ["dead", "flee"] or st.day != day:
			break
		if st.hp <= 0:
			break
		if st.hp <= 4 and st.count("roast_turnip") > 0 and bot.hero().doing == 0:
			await _eat_turnip()
		await bot.fight(f, 1.0)
		if is_instance_valid(f):
			bot.say("the Tall One: %s, %d left" % [f.mode, f.hp])
		if is_instance_valid(f) and not pictures.has(f.mode):
			pictures[f.mode] = true
			await snap("clock_" + f.mode)
	bot.say("the Tall One has %s left, he has %d" % [str(f.hp) if is_instance_valid(f) else "none", st.hp])


func _after() -> void:
	var st: RefCounted = main.st
	await _sleep()
	var day: int = st.day
	var had: Dictionary = st.pack.duplicate()
	await bot.tap("pause")
	bot.check(main.menu.kind == "pause", "Esc pauses")
	await bot.pick("Save and quit")
	await bot.wait(1.0)
	bot.check(main.title.open and "Continue" in main.title.lines, "saved, and back at the title")
	await snap("title")
	await bot.click(main.title._rect(0).get_center())
	await bot.wait(1.2)
	st = main.st
	bot.check(st.day == day and st.pack == had, "Continue brings back the same day and pack")
	bot.check(st.zone == "bunker", "and he stands at home")
	await _down()
	bot.check(main.zone.sun != null, "the sun still shines")
	st.energy = 1.0
	Input.action_press("run")
	st.spend("spin", 5)
	await bot.wait(5.0)
	bot.let_go()
	await bot.talk()
	bot.check(st.day == day + 1 and st.zone == "bunker" and st.energy > 100.0, "worn out, he drops and wakes at home the next day")


## The first part of the plan: he goes out for what each work needs, for as many days as it takes, and keeps the pot
## filled with what he has.
func _works() -> void:
	var st: RefCounted = main.st
	for id: String in ["table", "water", "kitchen"]:
		await _bring_and_build(id)
		if not st.is_built(id):
			return
	bot.say("the first part of the plan stands on day %d" % st.day)
	await snap("kitchen")
	await _feed()
	await _sleep()
	bot.check(st.flags.has("came_hazel") and st.spot_of("hazel") == "door", "somebody smelled the kitchen, and waits by the door")
	await snap("hazel")
	await bot.speak("hazel")
	bot.check(st.flags.has("met_hazel") and st.count("hotpot") == 1, "Hazel moves in, and gives him something hot")
	await bot.wait(0.5)
	bot.check(st.is_done("home"), "a roof that holds: the first part is done")
	await _feed()
	bot.check(not st.hungry, "nobody is hungry with five to feed: %d in the pot" % st.pot)
	await _sleep()
	bot.check(st.box.get("hotpot", 0) == 1 or st.hungry, "a hot dish in the box in the morning")
	await snap("home_of_five")


## The second part: the star forge and the closed room, and who comes for them. The sun shines already.
func _light_and_fire() -> void:
	var st: RefCounted = main.st
	bot.check(st.quests.has("fire") and st.why_not_work("forge") == "" and st.why_not_work("room") == "", "the second part of the plan is open")
	for l: Array in [["forge", "soot"], ["room", "fern"]]:
		await _bring_and_build(l[0])
		if not st.is_built(l[0]):
			return
		await snap(l[0])
		await _feed()
		await _sleep()
		bot.check(st.flags.has("came_" + l[1]) and st.spot_of(l[1]) == "door", "%s is at the great door" % l[1])
		await snap(l[1])
		if l[1] == "fern":
			st.hp = 3
		await bot.speak(l[1])
		bot.check(st.flags.has("met_" + l[1]), "%s moves in" % l[1])
		if l[0] == "forge":
			st.add("copper_ore", 3)
			st.add("coal", 1)
			var had: int = st.count("copper_bar")
			await bot.use("furnace")
			await bot.pick("Copper Bar")
			bot.check(st.count("copper_bar") == had + 1, "a bar at once out of the star forge")
			await bot.leave()
	bot.say("the second part of the plan stands on day %d" % st.day)
	bot.check(st.hp == st.hp_max, "Fern has mended him")
	await bot.wait(0.5)
	bot.check(st.is_done("fire"), "light and fire: the second part is done")
	await _feed()
	bot.check(not st.hungry and st.mouths() == 7, "nobody is hungry with seven to feed: %d in the pot" % st.pot)
	await _sleep()
	await bot.go(Vector2(1120, 290), 4.0)
	await snap("home_of_seven")


## The last part: the lamp and who comes to it, the school, and everything it takes to have nine at one table.
func _a_home() -> void:
	var st: RefCounted = main.st
	bot.check(st.quests.has("nine") and st.why_not_work("light") == "" and st.why_not_work("school") == "", "the last part of the plan is open")
	await _bring_and_build("light")
	if not st.is_built("light"):
		return
	await snap("light")
	await _feed()
	await _sleep()
	for who: String in ["dot", "button"]:
		bot.check(st.flags.has("came_" + who) and st.spot_of(who) == "door", "%s is at the great door" % who)
	await snap("two_at_the_door")
	for who: String in ["dot", "button"]:
		await bot.speak(who)
		bot.check(st.flags.has("met_" + who), "%s moves in" % who)
	bot.check(st.mouths() == 9 and not st.why_not_work("feast").contains("of you"), "that makes nine")
	# the street by night, with the lamp lit
	st.minute = maxf(st.minute, 1230.0)
	await _out()
	await bot.go(Vector2(700, 440), 8.0)
	await bot.wait(4.0)
	bot.check(main.zone.foes.all(func(f: Node2D) -> bool: return f.position.x >= 945.0), "at night nothing wild comes past the tram")
	await snap("lamplight")
	await _home()
	await _feed()
	await _sleep()
	await _bring_and_build("school")
	if not st.is_built("school"):
		return
	await snap("school")
	await _cook_for_nine()
	bot.check(st.step_of("nine") == "feast" and st.why_not_work("feast") == "", "nothing is left but the feast: %s" % st.why_not_work("feast"))
	if not st.has_all(st.work_data("feast")["needs"]):
		return
	var day: int = st.day
	await _at_the_table("feast")
	await bot.wait(2.6)
	bot.check(main.feasting and st.is_built("feast") and st.zone == "garden", "nine cats at one table, on day %d" % day)
	await snap("feast")
	for i: int in 90:
		if main.end_card >= 0.0:
			break
		await bot.tap("yes")
		await bot.frames(6)
	await bot.wait(2.4)
	bot.check(main.end_card >= 0.0, "the last page")
	await snap("last_page")
	await bot.tap("yes")
	await bot.wait(3.0)
	await bot.talk()
	bot.check(st.day == day + 1 and st.zone == "bunker" and main.playing() and st.is_done("nine"), "and the next morning he goes on")
	await bot.speak("hazel")
	bot.check(st.flags.has("after_hazel"), "Hazel has a word to say about it")
	await _down()
	bot.check(main.zone.things.any(func(t: Node) -> bool: return t.id.begins_with("bed")), "the garden is a garden again")
	await _home()
	await _feed()
	await _sleep()
	bot.say("the third part of the plan stands on day %d" % day)


## Grows, gathers and cooks what the feast takes, for as many days as it takes, and feeds nine meanwhile.
func _cook_for_nine() -> void:
	var st: RefCounted = main.st
	var needs: Dictionary = st.work_data("feast")["needs"]
	var keep: Array = ["Pie", "Stew", "Soup", "Bread", "Egg", "Carrot", "Pumpkin"]
	for day: int in 12:
		await _home()
		await _befriend("pip", "blossom" if st.count("blossom") > 0 else "egg")
		if not st.flags.has("learn_pie"):
			await _befriend("tilda", "")
		await _home()
		await _buy_for_nine()
		await _down()
		for id: String in ["petal0", "petal1", "nest"]:
			if bot.find(id) != null:
				await bot.use(id)
				await bot.wait(0.3)
		for id: String in ["hen0", "hen1"]:
			if bot.find(id) != null:
				await bot.use(id)
		var want: Array = ["pumpkin_seeds", "pumpkin_seeds", "carrot_seeds", "turnip_seeds", "turnip_seeds", "turnip_seeds"]
		for i: int in want.size():
			var bed: Node = bot.find("bed%d" % i)
			if st.is_ripe(i):
				await bot.use("bed%d" % i)
			if st.beds[i]["age"] < 0 or st.beds[i]["soil"] != "tilled":
				await bot.work(bed, "hoe", 2)
			var seed_id: String = want[i] if st.count(want[i]) > 0 else "turnip_seeds"
			if st.beds[i]["crop"] == "" and st.count(seed_id) > 0:
				await bot.work(bed, seed_id, 1)
			if st.beds[i]["crop"] != "" and not st.beds[i]["wet"] and st.can_water > 0:
				await bot.work(bed, "watering_can", 1)
		if st.count("soup") < 2 and st.count("mushroom") < 4 or st.count("fibre") < 8 or st.pot < 9:
			await _ask_along(st.day)
			await _out()
			for i: int in 2:
				await _clear_near()
				var cap: Node = _nearest("forage", func(t: Node) -> bool: return t.id != "forage@90,520" and t.id != "forage@1480,540" and t.position.x < 1200.0)
				if st.hp > 0 and st.count("soup") * 2 + st.count("mushroom") < 4 and cap != null:
					await bot.use_it(cap)
					await bot.wait(0.3)
			for i: int in 8:
				if st.hp > 3 and st.count("tin") < 9:
					await _search_one()
			if st.hp > 0 and st.count("fibre") < 8:
				await _weeds(8)
			await _get_up()
		await _home()
		await _cook_what_he_can(needs)
		await _feed(keep)
		if st.has_all(needs):
			break
		bot.say("for the feast he has %s; %s" % [needs.keys().map(func(i: String) -> int: return st.count(i)), ["pumpkin", "egg", "carrot", "turnip", "mushroom", "fibre", "water", "coin"].map(func(i: String) -> String: return "%s %d" % [i, st.count(i)])])
		await _sleep()
		if not st.box.is_empty():
			await bot.use("crew_box")
			await bot.wait(0.2)
	bot.check(st.has_all(needs), "everything for the feast, on day %d: %s" % [st.day, st.shortage(needs)])


func _befriend(who: String, with: String) -> void:
	var st: RefCounted = main.st
	if st.spot_of(who) in ["bed", "mate"]:
		return
	if st.place_of(who)[0] == "garden":
		await _down()
	else:
		await _home()
	for i: int in 2:
		await bot.speak(who)
	if with != "" and st.count(with) > 0 and not st.flags.has("learn_pie") and st.can_gift(who):
		await bot.speak(who, ["I brought you something."])
		if main.menu.kind == "gift":
			await bot.pick("Cherry Blossom" if with == "blossom" else "Egg")
			await bot.talk()


func _buy_for_nine() -> void:
	var st: RefCounted = main.st
	if st.spot_of("tilda") not in ["work", "stove"]:
		return
	var buy: Array = []
	for l: Array in [["pumpkin_seeds", "Pumpkin Seeds", 2 - st.count("pumpkin") - st.count("pie"), 12], ["carrot_seeds", "Carrot Seeds", 1 if st.count("carrot") + st.count("stew") < 2 else 0, 7], ["turnip_seeds", "Turnip Seeds", 4, 4], ["bread", "Bread", 2 if st.count("coin") > 90 else 0, 16]]:
		var n: int = mini(l[2] - st.count(l[0]), st.count("coin") / l[3])
		if n > 0:
			buy.append([l[1], n])
	if buy.is_empty():
		return
	await bot.speak("tilda", ["I have things to sell."])
	if main.menu.is_open():
		await bot.tab(0)
		for b: Array in buy:
			await bot.pick(b[0], b[1])
		await bot.leave()


func _cook_what_he_can(needs: Dictionary) -> void:
	var st: RefCounted = main.st
	await bot.use("stove")
	for l: Array in [["pie", "Pumpkin Pie"], ["stew", "Vegetable Stew"], ["soup", "Mushroom Soup"], ["bread", "Bread"]]:
		for i: int in 2:
			var r: Dictionary = {}
			for x: Dictionary in st.recipe_list("cook"):
				if x["makes"] == l[0]:
					r = x
			if st.count(l[0]) < int(needs[l[0]]) and not r.is_empty() and st.has_all(r["needs"]):
				await bot.pick(l[1])
	await bot.leave()


func _bring_and_build(id: String) -> void:
	var st: RefCounted = main.st
	if st.is_built(id):
		return
	await _bring(id)
	if not st.has_all(st.work_data(id)["needs"]):
		return
	await _at_the_table(id)
	await bot.wait(2.4)
	bot.check(st.is_built(id) and main.talk.open, "%s built" % id)
	await bot.talk()


## A round of the garden before he goes out: what is ripe comes in, and turnips go down again.
func _tend() -> void:
	var st: RefCounted = main.st
	if st.zone == "street" or st.minute >= 1300.0:
		return
	if st.count("turnip_seeds") < 4 and st.count("coin") >= 16 and st.spot_of("tilda") in ["work", "stove"]:
		await _home()
		await bot.speak("tilda", ["I have things to sell."])
		if main.menu.is_open():
			await bot.tab(0)
			await bot.pick("Turnip Seeds", 4)
			await bot.leave()
	if not st.is_built("water"):
		await _home()
		await bot.use("barrel")
	await _down()
	for i: int in 5:
		if st.is_ripe(i):
			await bot.use("bed%d" % i)
		if st.beds[i]["age"] < 0 or st.beds[i]["soil"] != "tilled":
			await bot.work(bot.find("bed%d" % i), "hoe", 2)
		if st.beds[i]["crop"] == "" and st.count("turnip_seeds") > 0:
			await bot.work(bot.find("bed%d" % i), "turnip_seeds", 1)
		if st.beds[i]["crop"] != "" and not st.beds[i]["wet"] and st.can_water > 0:
			await bot.work(bot.find("bed%d" % i), "watering_can", 1)
	bot.say("round the garden: %d turnips, %d seeds" % [st.count("turnip"), st.count("turnip_seeds")])


## Looks for what a work needs, for as many days as it takes.
func _bring(id: String) -> void:
	var st: RefCounted = main.st
	var needs: Dictionary = st.work_data(id)["needs"]
	if not st.has_all(needs) and st.plan != id and (id == "table" or st.is_built("table")):
		await _at_the_table(id)
		await bot.leave()
		bot.check(st.plan == id, "he chooses: %s" % id)
	for day: int in 7:
		if st.has_all(needs):
			break
		await _tend()
		await _make_for(needs)
		if not st.has_all(needs) and (day > 0 or st.minute < 1000.0):
			await _gather_for(needs)
			await _get_up()
			await _make_for(needs)
		await _home()
		await _feed()
		if not st.has_all(needs):
			await _sleep()
			if not st.box.is_empty():
				await bot.use("crew_box")
				await bot.wait(0.2)
	bot.check(st.has_all(needs), "he has what %s needs, on day %d: %s" % [id, st.day, st.shortage(needs)])


## Bars and charges, out of what he has.
func _make_for(needs: Dictionary) -> void:
	var st: RefCounted = main.st
	if not st.furnace.is_empty() and st.furnace["ready"]:
		await _home()
		await bot.use("furnace")
		await bot.wait(0.2)
	for l: Array in [["copper_bar", "copper_ore", "Copper Bar"], ["iron_bar", "iron_ore", "Nova Bar"]]:
		var n: int = mini(int(needs.get(l[0], 0)) - st.count(l[0]), mini(st.count(l[1]) / 3, st.count("coal")))
		if n > 0 and (st.is_built("forge") or st.furnace.is_empty()):
			await _home()
			await bot.use("furnace")
			await bot.pick(l[2], n)
			await bot.leave()
	if int(needs.get("bomb", 0)) > st.count("bomb") and st.count("coal") >= 2 and st.count("scrap") >= 2 and st.count("fibre") >= 1:
		await _home()
		await bot.use("bench")
		await bot.pick("Shock Charges", ceili((int(needs["bomb"]) - st.count("bomb")) / 2.0))
		await bot.leave()


## Opens the plan and clicks the button for a work.
func _at_the_table(id: String) -> void:
	await _home()
	await bot.use("plan")
	bot.check(main.menu.kind == "plan", "the plan opens")
	var page: Script = load("res://scripts/plan_page.gd")
	await bot.click(page.row_rect(main.st.all_works().find(id)).get_center())
	await bot.click(page.BUTTON.get_center())


## A day's looking for what is still short.
func _gather_for(needs: Dictionary) -> void:
	var st: RefCounted = main.st
	var short: Callable = func(id: String) -> bool: return st.count(id) < int(needs.get(id, 0))
	await _ask_along(st.day)
	await _out()
	if short.call("copper_bar") or short.call("iron_bar") or short.call("bomb"):
		# the ore lies where the shardback walks
		await _stop_an_engine(["ram"])
		if st.hp <= 3:
			return
		for i: int in 2:
			if short.call("copper_bar"):
				await _work_one("rock_copper", "pickaxe", 2)
			if short.call("iron_bar"):
				await _work_one("rock_iron", "pickaxe", 2)
			if st.count("coal") < 4:
				await _work_one("rock_coal", "pickaxe", 2)
	elif short.call("coal"):
		for i: int in 3:
			if short.call("coal"):
				await _work_one("rock_coal", "pickaxe", 2)
	if short.call("stone"):
		for i: int in 3:
			await _work_one("rock_stone", "pickaxe", 2)
	for i: int in 10:
		if st.hp > 0 and (short.call("scrap") or short.call("wire") or short.call("glass") or short.call("coal")):
			await _search_one()
	for i: int in 3:
		if st.hp > 0 and (short.call("part") or short.call("wire")):
			await _stop_an_engine()
	for i: int in 4:
		if st.hp > 0 and short.call("wood"):
			await _work_one("beam", "axe", 3)
	if st.hp > 0 and short.call("fibre"):
		await _weeds(12)
	if short.call("clay") and st.hp > 0:
		await _dig_till(func() -> bool: return not short.call("clay"))


func _dig_till(enough: Callable) -> void:
	await _to_the_lot()
	var z: Node = main.zone
	var dug: int = main.st.dug.size()
	for i: int in 26:
		if enough.call() or main.st.hp <= 0 or main.st.energy < 40.0 or main.st.zone != "street":
			break
		await _clear_near()
		var best: Vector2i = Vector2i(-1, -1)
		var me: Vector2i = z.cell_at(bot.hero().position)
		for x: int in range(maxi(3, me.x - 9), mini(76, me.x + 9)):
			for y: int in range(1, 3):
				var c: Vector2i = Vector2i(x, y)
				var from: Vector2 = z.foot_of(c) + Vector2(-24, -8)
				if z._clear(c) and not main.st.dug.has("%d,%d" % [x, y]) and not main.st.built.has("%d,%d" % [x, y]) and z.can_stand(from) and (best.x < 0 or Vector2(c - me).length() < Vector2(best - me).length()):
					best = c
		if best.x < 0:
			break
		await bot.go(z.foot_of(best) + Vector2(-20, -8), 3.0)
		await bot.face("right")
		await bot.hold("shovel")
		await bot.click(Vector2(320, 180))
		await bot.wait(0.5)
		await bot.gather()
	bot.say("%d dug; clay: %d" % [main.st.dug.size() - dug, main.st.count("clay")])


## Food in the pot, the least of it first, until there is enough for two nights; but not what he means to keep.
func _feed(keep: Array = []) -> void:
	var st: RefCounted = main.st
	await _home()
	if st.pot >= st.mouths() * 2:
		return
	await bot.use("pot")
	if main.menu.kind != "pot":
		bot.fault("the pot did not open")
		return
	for i: int in 30:
		if st.pot >= st.mouths() * 2 or main.menu.lines.is_empty():
			break
		var free: Array = main.menu.lines.filter(func(l: Dictionary) -> bool: return not keep.any(func(k: String) -> bool: return str(l["text"]).contains(k)))
		if free.is_empty():
			break
		await bot.pick(free[0]["text"])
	await snap("pot")
	await bot.leave()
	bot.say("%d in the pot" % st.pot)
