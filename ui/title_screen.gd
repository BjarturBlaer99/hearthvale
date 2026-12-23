class_name TitleScreen
extends Control
## The title screen, the game's first scene (docs/TECH_DESIGN.md §12): Continue (when there's
## a save, saying where and how long), New game, Settings and Quit. Up and down (or the wheel)
## pick, and so does pointing with the mouse; a click or Enter chooses: the line the click is
## on, or the highlighted one if it is on none. Its picture follows the save: the keep's window
## is dark once the game is finished.
##
## A save that can't be read is never passed over in silence (the fix round of 2026-11-16):
## Continue says so under the menu and offers the save before it, which SaveSystem keeps as a
## backup ("Load the earlier save", "Back"). If that can't be read either, or there is none, it
## says that, and the title stays.

const CONTINUE: StringName = &"continue"
const NEW_GAME: StringName = &"new_game"
const SETTINGS: StringName = &"settings"
const QUIT: StringName = &"quit"
## The two lines offered in the menu's place when the save can't be read and its backup can.
const BACKUP: StringName = &"backup"
const BACK: StringName = &"back"
## Starting over when a game is saved: asked first, since the new game saves over it.
const START_OVER: StringName = &"start_over"
const START_OVER_WORDS: String = "Start a new game? Your saved game (%s) will be lost once the new one is saved."
## What is said under the menu: the save can't be read and the backup is offered (with where and
## how long it was), there is no backup, or the backup can't be read either.
const OFFER_WORDS: String = "Your save can't be read. An earlier save was kept: %s."
const NO_BACKUP_WORDS: String = "Your save can't be read, and no earlier save was kept."
const BOTH_WORDS: String = "Your save can't be read, and neither can the earlier save that was kept."

var cursor: MenuCursor = MenuCursor.new()
## The area scenes read already, by path, kept so that going into one is not a second read (the
## polish plan's A2): the one "Continue" names is read to name it, and the first area of a new
## game is read on a thread of its own while the menu waits (read_ahead()).
var _kept: Dictionary[String, PackedScene] = {}
## The path asked of ResourceLoader.load_threaded_request(), or "" (scene_at() takes it).
var _reading: String = ""
## Changes the scene (gets its path). Tests replace it.
var travel: Callable
## Quits the game. Tests replace it.
var quit: Callable

@onready var backdrop: TitleBackdrop = $Backdrop
@onready var settings_menu: SettingsMenu = $SettingsMenu
@onready var _list: Label = $Menu/List
@onready var _notice: Control = $Notice
@onready var _words: Label = $Notice/Words


func _init() -> void:
	travel = func(path: String) -> void: get_tree().change_scene_to_packed(scene_at(path))
	quit = func() -> void: get_tree().quit()


func _ready() -> void:
	get_tree().paused = false
	MenuInput.let_clicks_through(self)
	EventBus.music_requested.emit(&"title")
	refresh()
	read_ahead()


## Starts reading the first area of a new game on a thread while the menu waits (the scene of
## the area "Continue" names was read already, to name it): reading an area's scene the first
## time compiles the whole game's scripts, about a second. Does nothing if it is read already.
func read_ahead() -> void:
	var path: String = WorldPaths.scene_for(WorldPaths.START_AREA)
	if _kept.has(path) or not _reading.is_empty():
		return
	if ResourceLoader.load_threaded_request(path) == OK:
		_reading = path


## Leaving the title without going in (Quit, or a test freeing it): what is being read on a
## thread is taken, so the read doesn't outlive the title.
func _exit_tree() -> void:
	if not _reading.is_empty():
		ResourceLoader.load_threaded_get(_reading)
		_reading = ""


## The path being read on a thread, or "" (for tests).
func reading() -> String:
	return _reading


## The scene at `path`, to go into: kept, or the one read on a thread (waiting for it if it is
## not read yet), or read now.
func scene_at(path: String) -> PackedScene:
	if _kept.has(path):
		return _kept[path]
	if path == _reading:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS or status == ResourceLoader.THREAD_LOAD_LOADED:
			var read: PackedScene = ResourceLoader.load_threaded_get(path) as PackedScene
			_reading = ""
			if read != null:
				_kept[path] = read
				return read
	_finish_reading()
	return load(path) as PackedScene


## Waits for the scene being read on a thread, if one is, and keeps it: a plain read of any
## other scene meanwhile can wait for ever, since the two share scripts and pictures (a save
## that couldn't be read froze the title so, as it looked up where its backup was made).
func _finish_reading() -> void:
	if _reading.is_empty():
		return
	var path: String = _reading
	var read: PackedScene = ResourceLoader.load_threaded_get(path) as PackedScene
	_reading = ""
	if read != null:
		_kept[path] = read


## Keeps the scene of the area a save (its `summary`) was made in, read now: naming it on the
## "Continue" line reads it, and kept, going into it needs no second read. Through scene_at():
## if that scene is the one being read on a thread, the thread's read is taken, since a plain
## read of a scene a thread is still reading can wait for ever.
func _keep_area_of(summary: Dictionary) -> void:
	var path: String = WorldPaths.scene_for(StringName(str(summary.get("area", ""))))
	if summary.has("area") and not _kept.has(path) and ResourceLoader.exists(path):
		_kept[path] = scene_at(path)


## Rebuilds the menu: Continue can be chosen when there's a save, or the backup of one (a save
## that can't be read is found out when it is chosen). The keep's window is lit until the save
## says the game was finished.
func refresh() -> void:
	var summary: Dictionary = SaveSystem.summary()
	_keep_area_of(summary)
	backdrop.keep_lit = not bool(summary.get("finished", false))
	cursor.set_options([
		MenuCursor.option(CONTINUE, continue_text(summary), SaveSystem.has_save() or SaveSystem.has_backup()),
		MenuCursor.option(NEW_GAME, "New game"),
		MenuCursor.option(SETTINGS, "Settings"),
		MenuCursor.option(QUIT, "Quit"),
	])
	_list.text = "\n".join(cursor.lines())


## "Continue   The Old Wood, 12:04" for a save; plain "Continue" without one that can be read.
static func continue_text(summary: Dictionary) -> String:
	if summary.is_empty():
		return "Continue"
	return "Continue   %s" % where_and_when(summary)


## "The Old Wood, 12:04": where a save (its summary) was made and how long had been played.
static func where_and_when(summary: Dictionary) -> String:
	return "%s, %s" % [WorldPaths.area_name(StringName(str(summary.get("area", "")))),
		GameState.format_play_time(float(summary.get("play_time", 0.0)))]


## Says `words` under the menu; nothing takes the box away.
func say(words: String) -> void:
	_words.text = words
	_notice.visible = not words.is_empty()


## What is said under the menu now ("" when nothing is).
func notice() -> String:
	return _words.text if _notice.visible else ""


## Whether the menu is offering the backup in place of its four lines.
func is_offering_backup() -> bool:
	return cursor.selected_id() == BACKUP or cursor.selected_id() == BACK


## Whether the title is asking before a new game takes the place of the saved one.
func is_asking_to_start_over() -> bool:
	for option: Dictionary in cursor.options:
		if option["id"] == START_OVER:
			return true
	return false


func shown_lines() -> PackedStringArray:
	return cursor.lines()


func move_cursor(step: int) -> void:
	EventBus.sound.emit(&"menu_move")
	cursor.move(step)
	_list.text = "\n".join(cursor.lines())


## Does what option `id` says (the highlighted one by default).
func choose(id: StringName = &"") -> void:
	if id == &"":
		id = cursor.selected_id()
	EventBus.sound.emit(&"menu_select")
	match id:
		CONTINUE:
			if SaveSystem.load_game() == OK:
				_enter_the_game()
			else:
				_offer_the_backup()
		BACKUP:
			if SaveSystem.load_backup() == OK:
				_enter_the_game()
			else:
				EventBus.sound.emit(&"nope")
				refresh()
				say(BOTH_WORDS)
		BACK:
			refresh()
			say("")
		NEW_GAME:
			# A game is saved: the new one would save over it, so he is asked first.
			if SaveSystem.has_save() or SaveSystem.has_backup():
				_ask_to_start_over()
			else:
				_start_new_game()
		START_OVER:
			_start_new_game()
		SETTINGS:
			settings_menu.open()
		QUIT:
			quit.call()


## Goes to the area the game just loaded says the hero is in.
func _start_new_game() -> void:
	GameState.new_game()
	travel.call(WorldPaths.scene_for(WorldPaths.START_AREA))


func _ask_to_start_over() -> void:
	var saved: Dictionary = SaveSystem.summary()
	if saved.is_empty():
		saved = SaveSystem.backup_summary()
		_finish_reading()
	cursor.set_options([
		MenuCursor.option(BACK, "Back"),
		MenuCursor.option(START_OVER, "Start a new game"),
	])
	_list.text = "
".join(cursor.lines())
	say(START_OVER_WORDS % (where_and_when(saved) if not saved.is_empty() else "it can't be read"))


func _enter_the_game() -> void:
	var area: StringName = StringName(str(GameState.player.get("area", WorldPaths.START_AREA)))
	travel.call(WorldPaths.scene_for(area if ResourceLoader.exists(WorldPaths.scene_for(area)) else WorldPaths.START_AREA))


## The save couldn't be loaded: he is told, and the save before it is offered if it can be
## read. Without one the title stays as it is.
func _offer_the_backup() -> void:
	var earlier: Dictionary = SaveSystem.backup_summary()
	if earlier.is_empty():
		EventBus.sound.emit(&"nope")
		say(BOTH_WORDS if SaveSystem.has_backup() else NO_BACKUP_WORDS)
		return
	cursor.set_options([
		MenuCursor.option(BACKUP, "Load the earlier save"),
		MenuCursor.option(BACK, "Back"),
	])
	_list.text = "\n".join(cursor.lines())
	# Naming where it was made reads that area.
	_finish_reading()
	say(OFFER_WORDS % where_and_when(earlier))


## Puts the cursor on the line the mouse is on in `event`, if that line can be chosen.
func point_at(event: InputEvent) -> void:
	if cursor.select(MenuInput.line_under(_list, event, cursor.options.size())):
		EventBus.sound.emit(&"menu_move")
		_list.text = "\n".join(cursor.lines())


func _unhandled_input(event: InputEvent) -> void:
	# Take the viewport now: a choice can change the scene, which takes this menu out of the tree.
	var viewport: Viewport = get_viewport()
	if settings_menu.is_open():
		return
	if MenuInput.is_pointing(event):
		point_at(event)
		return
	if MenuInput.is_up(event):
		move_cursor(-1)
	elif MenuInput.is_down(event):
		move_cursor(1)
	elif MenuInput.is_confirm(event):
		# A click on a line chooses that line; on one that can't be chosen, nothing.
		if cursor.take_click(MenuInput.line_under(_list, event, cursor.options.size())):
			_list.text = "\n".join(cursor.lines())
			choose()
	elif MenuInput.is_back(event) and (is_offering_backup() or is_asking_to_start_over()):
		choose(BACK)
	else:
		return
	viewport.set_input_as_handled()
