extends SceneTree
## Plays the small game from the title to its ending and past it, by pressing its keys, and checks each
## thing that can be done on the way.
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd              (the whole game)
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/play.gd -- part=2    (one part of four, begun
##       from what the part before it would have left; the four can run side by side)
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
	var parts: Array[Callable] = [_day_one, _day_two, _the_clock, _after]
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
	if done == 3:
		for f: String in ["clock_beaten", "sun_wound"]:
			st.flags[f] = true
		st.quests["main"] = 10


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
	await bot.use("door")
	await bot.wait(0.5)
	await snap("door_turning")
	await bot.wait(1.6)
	bot.check(st.zone == "street", "the great door opens on the street")
	await snap("street")
	await bot.speak("bram")
	bot.check(st.count("shield") == 1, "Old Bram gives him the shield")
	await bot.speak("bram", ["I brought you something."])
	if main.menu.is_open():
		await bot.pick("Cherry Blossom")
		await bot.talk()
	bot.check(int(st.friends["bram"]["points"]) >= 26, "a blossom given to Old Bram")
	for i: int in 3:
		await _stop_an_engine()
	bot.check(int(st.tally.get("engine", 0)) >= 3, "three engines stopped")
	await bot.speak("pip")
	bot.check(st.quests.has("pip"), "Pip asks for a nest")
	await bot.speak("tilda", ["Do you need anything?"])
	bot.check(st.quests.has("tilda"), "Tilda asks for something green")
	for i: int in 9:
		await _search_one()
	bot.check(int(st.tally.get("search", 0)) >= 9, "nine places searched")
	for i: int in 4:
		await _work_one("beam", "axe", 3)
	bot.check(st.count("wood") >= 12, "wood cut from four beams")
	await _weeds(6)
	bot.check(st.count("fibre") >= 6, "fibre cut from the lot's weeds")
	await bot.speak("pip")
	bot.check(st.flags.has("hens"), "Pip builds the nest and brings the hens")
	await bot.speak("bram")
	bot.check(st.flags.has("clock_told") and st.count("bomb") >= 3, "Old Bram tells of the Night Clock and gives bombs")
	await bot.speak("tilda", ["I have things to sell."])
	if main.menu.is_open():
		var had: int = st.count("coin")
		await snap("sell")
		await bot.pick("Engine Part", 2)
		await bot.tab(0)
		await bot.pick("Carrot Seeds")
		bot.check(st.count("coin") != had and st.count("carrot_seeds") >= 1, "he sells and buys at Tilda's")
		await bot.leave()
	else:
		bot.fault("Tilda's counter did not open")
	await _home()
	await bot.use("bench")
	await bot.frames(3)
	await snap("workbench")
	for what: String in ["Shovel", "Pickaxe", "Spring Bow", "Arrows"]:
		await bot.pick(what)
	await bot.tab(1)
	for what: String in ["Bench", "Fence", "Lamp Post", "Watch Fire", "Field Chest"]:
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
	bot.check(st.day == 2, "he sleeps, and it is the second day")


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
	await bot.pick("Stone")
	bot.check(int(st.stores["home"].get("stone", 0)) > 0, "stone put in the chest")
	await bot.tab(1)
	await bot.pick("Stone")
	bot.check(st.count("stone") > 0 and st.stores["home"].is_empty(), "and taken out again")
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
	await _out()
	if st.count("turnip") >= 3:
		await bot.speak("tilda")
		bot.check(st.flags.has("tilda_fed"), "Tilda has her turnips")
	for i: int in 3:
		if st.count("key") == 0:
			await _get_up()
			await _out()
			await _stop_an_engine(["ram"])
	await _get_up()
	await _out()
	bot.check(int(st.tally.get("ram", 0)) >= 1, "a ram stopped")
	if st.count("key") == 0:
		bot.say("no key from the ram yet")
	else:
		await bot.use("strongbox")
		await bot.wait(1.5)
		bot.check(st.flags.has("plans"), "the strongbox opened with the ram's key")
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
		bot.check(main.zone.clock_foe != null, "after eight the Night Clock is out")
		await bot.go(Vector2(1500, 330), 14.0, true)
		await snap("clock_far")
		await _fight_the_clock()
	bot.check(st.flags.has("clock_beaten"), "the Night Clock is stopped")
	await bot.wait(2.5)
	await bot.gather()
	bot.check(st.count("spring") == 1, "its mainspring is his")
	await _down()
	await bot.use("sun")
	await bot.wait(1.5)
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
		if not is_instance_valid(f) or f.mode == "dead" or st.day != day:
			break
		if st.hp <= 0:
			break
		if st.hp <= 4 and st.count("roast_turnip") > 0 and bot.hero().doing == 0:
			await _eat_turnip()
		await bot.fight(f, 1.0)
		if is_instance_valid(f):
			bot.say("the Clock: %s, %d left" % [f.mode, f.hp])
		if is_instance_valid(f) and not pictures.has(f.mode):
			pictures[f.mode] = true
			await snap("clock_" + f.mode)
	bot.say("the Clock has %s left, he has %d" % [str(f.hp) if is_instance_valid(f) else "none", st.hp])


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
