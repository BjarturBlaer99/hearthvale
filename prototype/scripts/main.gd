class_name Main
extends Node2D
## The running game: which zone he is in, what is open over it, and how the day goes.

var _zones: Dictionary = {"bunker": ZoneBunker, "garden": ZoneGarden, "street": ZoneStreet}

var st: State
var zone: Zone
var hud: Hud
var talk: Talk
var menu: Menu
var title: Title
var fade: ColorRect
var fading: bool = false
var frozen: float = 0.0
## The feast is on, and how long its last page has been up (less than nothing: it is not).
var feasting: bool = false
var end_card: float = -1.0
var last_page: LastPage
var store_thing: Thing
var checked: float = 0.0


func _ready() -> void:
	get_tree().auto_accept_quit = false
	# the project keeps its first name, since his saves lie in a folder called after it
	get_window().title = "Tabbyhollow"
	var low: CanvasLayer = CanvasLayer.new()
	low.layer = 1
	add_child(low)
	hud = Hud.new()
	hud.main = self
	low.add_child(hud)
	var high: CanvasLayer = CanvasLayer.new()
	high.layer = 2
	add_child(high)
	title = Title.new()
	title.main = self
	high.add_child(title)
	talk = Talk.new()
	talk.main = self
	high.add_child(talk)
	menu = Menu.new()
	menu.main = self
	high.add_child(menu)
	last_page = LastPage.new()
	last_page.main = self
	high.add_child(last_page)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	high.add_child(fade)
	title.show_it()


## Whether he is free to move about.
func playing() -> bool:
	return zone != null and not title.open and not menu.is_open() and not talk.open and not fading and not feasting and not (zone is ZoneStreet and (zone as ZoneStreet).building)


func _process(delta: float) -> void:
	if zone == null or title.open:
		return
	frozen = maxf(0.0, frozen - delta)
	zone.process_mode = PROCESS_MODE_DISABLED if frozen > 0.0 or menu.is_open() or ((talk.open or fading) and not feasting) else PROCESS_MODE_INHERIT
	hud.visible = not feasting
	if playing():
		if st.tick(delta):
			zone.hero.fall()
		checked -= delta
		if checked <= 0.0:
			checked = 0.2
			st.check_quests()
			Sound.music(zone.tune())
	if end_card >= 0.0:
		end_card += delta


# ------------------------------------------------------------ keys and buttons

func _unhandled_input(e: InputEvent) -> void:
	if fading:
		return
	if menu.is_open():
		menu.handle(e)
	elif title.open:
		title.handle(e)
	elif talk.open:
		talk.handle(e)
	elif feasting:
		if end_card >= 0.0 and last_page.read() and ((e is InputEventMouseButton and e.pressed) or ["yes", "use", "attack", "pause", "pack"].any(func(a: String) -> bool: return e.is_action_pressed(a))):
			_wake(false)
	elif zone != null and zone is ZoneStreet and (zone as ZoneStreet).building:
		_build_input(e, zone as ZoneStreet)
	elif zone != null:
		_play_input(e)


func _play_input(e: InputEvent) -> void:
	var h: Hero = zone.hero
	if e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				if e.pressed:
					h.press_hand()
				else:
					h.release_hand()
			MOUSE_BUTTON_RIGHT:
				if e.pressed:
					h.use()
			MOUSE_BUTTON_WHEEL_UP:
				if e.pressed:
					st.step_hand(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				if e.pressed:
					st.step_hand(1)
	elif e.is_action_pressed("attack"):
		h.press_attack()
	elif e.is_action_released("attack"):
		h.release_hand()
	elif e.is_action_pressed("use"):
		h.use()
	elif e.is_action_pressed("drink"):
		drink()
	elif e.is_action_pressed("pack") and h.doing == Hero.FREE:
		Sound.play("pause")
		menu.open("pack")
	elif e.is_action_pressed("pause") and h.doing == Hero.FREE:
		Sound.play("pause")
		menu.open("pause")
	elif e.is_action_pressed("build") and h.doing == Hero.FREE:
		if zone is ZoneStreet:
			(zone as ZoneStreet).start_building()
		else:
			say_why("You can only build on the bare lot, out in the street.")
			Sound.play("nope")
	elif e.is_action_pressed("drop") and h.doing == Hero.FREE:
		if st.in_hand() != "":
			open_menu("drop", st.in_hand())
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_0 and e.physical_keycode <= KEY_9:
		st.choose_hand(posmod(e.physical_keycode - KEY_1, 10))


func _build_input(e: InputEvent, z: ZoneStreet) -> void:
	if e is InputEventMouseMotion:
		z.ghost_cell = z.cell_at(e.position + z.cam.round())
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				z.ghost_cell = z.cell_at(e.position + z.cam.round())
				z.set_down()
			MOUSE_BUTTON_RIGHT:
				z.ghost_cell = z.cell_at(e.position + z.cam.round())
				z.lift()
			MOUSE_BUTTON_WHEEL_UP: z.chosen -= 1
			MOUSE_BUTTON_WHEEL_DOWN: z.chosen += 1
	elif e.is_action_pressed("attack") or e.is_action_pressed("yes"):
		z.set_down()
	elif e.is_action_pressed("use"):
		z.lift()
	elif e.is_action_pressed("build") or e.is_action_pressed("pause") or e.is_action_pressed("pack"):
		z.stop_building()
	else:
		for k: String in Hero.SIDES:
			if e.is_action_pressed(k, true):
				z.ghost_cell += Vector2i(Hero.SIDES[k])
	z.ghost_cell.x = clampi(z.ghost_cell.x, maxi(1, floori(z.cam.x / 24.0)), mini(78, floori((z.cam.x + 639.0) / 24.0)))
	z.ghost_cell.y = clampi(z.ghost_cell.y, 0, 3)


func placeables() -> Array:
	return Db.table("items").keys().filter(func(i: String) -> bool: return Db.item(i)["type"] == "placeable" and st.count(i) > 0)


func gifts() -> Array:
	return Db.table("items").keys().filter(func(i: String) -> bool: return Db.item(i)["type"] in ["food", "gift"] and st.count(i) > 0)


# ------------------------------------------------------------ what zones and people ask for

func say_why(text: String) -> void:
	if text != "":
		hud.why = text
		hud.why_left = 2.4


func say_lines(words: Array, then: Callable = Callable()) -> void:
	talk.tell(words, then)


func talk_to(p: Person) -> void:
	zone.hero.idle = 0.0
	talk.start(p)


func open_menu(what: String, with: String = "") -> void:
	Sound.play("menu_select")
	menu.open(what, with)


func open_store(which: String, t: Thing) -> void:
	store_thing = t
	t.picture(Art.placed("chest_open"), Vector2(24, 68))
	Sound.play("door", 1.5)
	menu.open("store", which)


func close_store() -> void:
	if store_thing != null and is_instance_valid(store_thing):
		store_thing.picture(Art.placed("chest"), Vector2(24, 68))
	store_thing = null


func fill_flask(id: String) -> void:
	var had: int = st.can_water
	var n: int = st.fill(id)
	if n == 0 and st.can_water == had:
		say_why("Your flask is full.")
		return
	Sound.play("fill")
	st.news.emit("You filled the flask." if n > 0 else "You filled the can.", id if n > 0 else "watering_can")


func drink() -> void:
	match st.drink():
		"": say_why("Your flask is empty. There is a barrel in the bunk room.")
		"full": say_why("You are not thirsty.")
		"ditch_water":
			Sound.play("drink")
			say_why("It tastes of tram.")
		_: Sound.play("drink")


func freeze(t: float) -> void:
	frozen = maxf(frozen, t)


func _screen(id: String) -> void:
	match id:
		"buy": open_menu("shop")
		"sell": open_menu("shop", "sell")


# ------------------------------------------------------------ going about

func _begin(s: State) -> void:
	st = s
	st.news.connect(hud.tell)
	st.sound.connect(func(id: String) -> void: Sound.play(id))
	st.screen.connect(_screen)
	st.dropped.connect(func(id: String, n: int) -> void: zone.drop(id, n, zone.hero.position + Vector2(0, 8)))
	hud.news.clear()
	hud.tip_left = 2.0
	hud.tip = ""


func new_game() -> void:
	menu.kind = ""
	Game.new_game()
	_begin(Game.state)
	await _enter("bunker", "")
	say_lines(["You were a kitten when the Bright War burned the world above. The round door of Tabbyhollow closed behind you and a few others, and it held.", "Now the stores are nearly empty, and the machine sun down in the garden has gone out. Somebody has to go out there. You woke this morning, and knew that it was you."])


func continue_game() -> void:
	if not Game.load_game():
		menu._say("That game can't be read.")
		return
	_begin(Game.state)
	_enter(st.zone if _zones.has(st.zone) else "bunker", "bunker" if st.zone != "bunker" else "")


func go(to: String, from: String) -> void:
	if not fading:
		_enter(to, from)


func _enter(to: String, from: String) -> void:
	fading = true
	await _fade_to(1.0, 0.22)
	title.open = false
	_build(to, from)
	if from != "":
		Game.save_game()
	await get_tree().process_frame
	await _fade_to(0.0, 0.28)
	fading = false


func _build(to: String, from: String) -> void:
	if zone != null:
		zone.keep_lying()
		remove_child(zone)
		zone.queue_free()
	st.zone = to
	zone = _zones[to].new()
	zone.key = to
	add_child(zone)
	move_child(zone, 0)
	zone.setup(self, st)
	zone.entered(from)
	zone.bring_crew()
	if to == "street" and from == "bunker" and st.mate != "":
		st.count_deed("along")
	zone.hero._show()
	zone.look()
	hud.place = zone.words()
	hud.place_left = 2.2
	st.check_quests()
	Sound.music(zone.tune())


func _fade_to(a: float, t: float) -> void:
	var w: Tween = create_tween()
	w.tween_property(fade, "color:a", a, t)
	await w.finished


## Builds a work of the plan: a little dark and the sound of it, and he stands before it.
func build_work(id: String) -> void:
	if fading or st.build_work(id) != "":
		return
	menu.kind = ""
	menu.back_to = ""
	if State.work_data(id).has("scene"):
		_hold_feast(State.work_data(id)["scene"])
		return
	fading = true
	await _fade_to(1.0, 0.4)
	for i: int in 3:
		Sound.play("craft", 0.8 + i * 0.12)
		await get_tree().create_timer(0.24).timeout
	_build("bunker", "work " + id)
	Game.save_game()
	Sound.play("solved")
	await _fade_to(0.0, 0.5)
	fading = false
	hud.place = State.work_data(id)["name"]
	hud.place_left = 2.4
	say_lines(State.work_data(id)["done"])


## The last thing on the plan: all nine at one table under the tree, a word from each, and the last page. Then he
## sleeps, and goes on in the morning.
func _hold_feast(words: Array) -> void:
	fading = true
	await _fade_to(1.0, 0.7)
	feasting = true
	# in the last of the machine sun's day, however late it was
	st.minute = 1080.0
	_build("garden", "feast")
	Sound.play("solved")
	await _fade_to(0.0, 1.0)
	fading = false
	await get_tree().create_timer(1.6).timeout
	talk.scene(words, func() -> void:
		end_card = 0.0
		Sound.play("heart_get"))


func ask_sleep() -> void:
	open_menu("sleep")


func sleep() -> void:
	menu.kind = ""
	_wake(false)


func collapse() -> void:
	if zone is ZoneStreet:
		(zone as ZoneStreet).stop_building()
	await get_tree().create_timer(1.3).timeout
	_wake(true)


func _wake(collapsed: bool) -> void:
	if fading:
		return
	fading = true
	await _fade_to(1.0, 0.7)
	feasting = false
	end_card = -1.0
	var lines: Array[String] = st.sleep(collapsed)
	_build("bunker", "")
	Game.save_game()
	Sound.play("morning")
	await get_tree().create_timer(0.5).timeout
	await _fade_to(0.0, 0.6)
	fading = false
	hud.place = "Day %d" % st.day
	hud.place_left = 2.4
	if not lines.is_empty():
		say_lines(lines)


func ending() -> void:
	say_lines(["The sun has come up. Under forty feet of stone it has come up, gold and warm, and every bud on the cherry tree opened at once.", "In the street above, the strays lift their heads. There is light under the city, and a round door with amber eyes, and somebody has left it open."], func() -> void:
		say_lines(["Tabbyhollow has its sun again, and whatever grows under it will be ripe a day sooner.", "There is more on the plan than a sun. But sit down under the tree a while first."]))


func save() -> bool:
	if zone != null:
		zone.keep_lying()
	return Game.save_game()


func to_title() -> void:
	save()
	menu.kind = ""
	menu.back_to = ""
	fading = true
	await _fade_to(1.0, 0.3)
	remove_child(zone)
	zone.queue_free()
	zone = null
	title.show_it()
	await _fade_to(0.0, 0.3)
	fading = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if st != null and zone != null and not title.open:
			save()
		get_tree().quit()
