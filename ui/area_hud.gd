class_name AreaHud
extends CanvasLayer
## The HUD: hearts, energy, the day and the hour, where you are, the bar of what can be in hand
## (since the polish plan's D4 the corner no longer says what he carries or holds: the bar and
## the Tab menu's Pack show both), the prompt for whatever the hero can use, short messages, the dialogue box, the food and pause
## menus, and a screen flash for scene changes. The controls hint shows or hides with the player's setting.
## Since the UI plan's step 1 (2026-12-04) the words that lie over the world (the news, the prompt,
## the message line, build mode's words) each have a dark band behind them (WordBand), the
## controls hint's box fits its words, and the name of what is in hand shows beside the bar for a
## moment when the hand changes.
## Since its step 2 a box under the corner's shows one quest and what it asks (QuestTracker): the
## quest the player chose in the quest log, else the main quest (QuestTracking). The area tells it
## when a quest changes; the setting "Quest tracker" hides it.
## Since its step 4 a small box at the bottom left shows a tip the first time its moment comes
## (TipBox; the area chooses it with Tips.next()); the setting "Tips" turns them off.

const MESSAGE_TIME: float = 3.0
## How long a notice (quest news) stays at the top of the screen.
const NOTICE_TIME: float = 3.5
const FLASH_TIME: float = 0.35

## The corner's box is as wide as its longest line, but never wider than this (px): a longer
## line ends in an ellipsis.
const BOX_MAX: float = 192.0

## Build mode (the Homestead): the colour of its line of words where the thing fits and where
## it doesn't, and what the controls hint says while it is open.
const BUILD_FITS: Color = Color(0.62, 1.0, 0.66)
const BUILD_REFUSED: Color = Color(1.0, 0.52, 0.45)
const BUILD_HINT: String = "Build mode   Mouse or WASD: point   B or Tab: leave\nLeft click: set down   Right click: take up\nWheel or 1-9: choose what to set down"
## What the controls hint says in play (the UI plan's U2): two lines, and true ones.
const PLAY_HINT: String = "WASD: move   Shift: sprint   Tab: food and pack   R: drink\nLeft click: use   Right click: talk / take   Esc: menu"
## The controls hint's box reaches this far past its words on the left and the right (px), and
## this far above and below them.
const HINT_PAD: float = 5.0
const HINT_PAD_Y: float = 2.0

## The name of what is in hand (the UI plan's U3): how long it shows whole after the hand
## changes, how long it then takes to fade (s), and how far right of the item bar its band
## begins (px: clear of the bar's arrow).
const HAND_NAME_TIME: float = 2.0
const HAND_NAME_FADE: float = 0.5
const HAND_NAME_GAP: float = 8.0

## The corners of the screen: how dark they get, and how far from the middle it starts (0-1).
const VIGNETTE_COLOR: Color = Color(0.06, 0.03, 0.12, 0.36)
const VIGNETTE_START: float = 0.58

## The shading of the screen's corners.
var vignette: TextureRect
## The clock's dial (new art, step 4), beside the corner's box. Made in _ready.
var dial: ClockDial
## How far right of the corner's box the dial stands (px).
const DIAL_GAP: float = 5.0
## How far under the corner's box the quest tracker hangs (px).
const TRACKER_GAP: float = 5.0
## The quest on the screen, under the corner's box (the UI plan's T1). Made in _ready.
var tracker: QuestTracker
## The tip at the bottom left (the UI plan's step 4). Made in _ready.
var tip: TipBox

var _message_left: float = 0.0
var _notice_left: float = 0.0
var _flash_left: float = 0.0
var _flash_time: float = FLASH_TIME
var _hand_left: float = 0.0
## The name of what is in hand, right of the item bar on its band. Made in _ready.
var _hand_name: Label

@onready var hearts: HeartsBar = $Panel/Box/Hearts
## The hero's energy, under the hearts. Hidden until the energy rules exist (P2).
@onready var energy: EnergyBar = $Panel/Box/Energy
## The hero's thirst, a shorter bar under the energy (the wasteland pivot, N4).
@onready var thirst: ThirstBar = $Panel/Box/Thirst
@onready var _panel: ColorRect = $Panel
@onready var _box: VBoxContainer = $Panel/Box
@onready var dialogue: DialogueBox = $DialogueBox
@onready var item_menu: ItemMenu = $ItemMenu
@onready var shop_menu: ShopMenu = $ShopMenu
@onready var gift_menu: GiftMenu = $GiftMenu
@onready var craft_menu: CraftMenu = $CraftMenu
@onready var store_menu: StoreMenu = $StoreMenu
@onready var pause_menu: PauseMenu = $PauseMenu
## What can be in the hero's hand, along the bottom of the screen.
@onready var item_bar: ItemBar = $ItemBar
## Build mode's bar, in the item bar's place while that mode is open, and its line of words.
@onready var build_bar: BuildBarView = $BuildBar
@onready var _build_words: Label = $BuildWords
@onready var _hint: Label = $Hint
@onready var _hint_panel: ColorRect = $HintPanel
@onready var _clock: Label = $Panel/Box/Clock
@onready var _area: Label = $Panel/Box/Area
@onready var _prompt: Label = $Prompt
@onready var _message: Label = $Message
@onready var _notice: Label = $Notice
@onready var _fade: ColorRect = $Fade


func _ready() -> void:
	_add_vignette()
	MenuInput.let_clicks_through(self)
	_prompt.text = ""
	_message.text = ""
	_notice.text = ""
	_hint.text = PLAY_HINT
	_add_hand_name()
	for words: Label in [_prompt, _message, _notice, _build_words, _hand_name]:
		WordBand.behind(words)
	_fit_hint()
	_show_settings()
	EventBus.settings_changed.connect(_show_settings)
	dial = ClockDial.new()
	dial.name = "Dial"
	add_child(dial)
	move_child(dial, _panel.get_index() + 1)
	tracker = QuestTracker.new()
	add_child(tracker)
	move_child(tracker, dial.get_index() + 1)
	tracker.set_enabled(Settings.data.show_tracker)
	tip = TipBox.new()
	add_child(tip)
	move_child(tip, tracker.get_index() + 1)
	_box.minimum_size_changed.connect(_fit_panel)
	_fit_panel()


## Darkens the corners of the screen a little, under everything else on the HUD, to draw the
## eye to the middle (art pass 4). Made in code.
func _add_vignette() -> void:
	var fade: Gradient = Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, VIGNETTE_START, 1.0])
	fade.colors = PackedColorArray([Color(VIGNETTE_COLOR, 0.0), Color(VIGNETTE_COLOR, 0.0), VIGNETTE_COLOR])
	var round: GradientTexture2D = GradientTexture2D.new()
	round.gradient = fade
	round.width = 240
	round.height = 135
	round.fill = GradientTexture2D.FILL_RADIAL
	round.fill_from = Vector2(0.5, 0.5)
	round.fill_to = Vector2(1.08, 1.08)
	vignette = TextureRect.new()
	vignette.name = "Vignette"
	vignette.texture = round
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)
	move_child(vignette, 0)


## The label for the name of what is in hand, beside the item bar (in the item bar's colours of
## words), out of sight until the hand changes.
func _add_hand_name() -> void:
	_hand_name = Label.new()
	_hand_name.name = "HandName"
	_hand_name.add_theme_font_size_override(&"font_size", 8)
	_hand_name.add_theme_color_override(&"font_color", Color(0.95, 0.95, 0.9))
	_hand_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_name.visible = false
	add_child(_hand_name)
	move_child(_hand_name, item_bar.get_index() + 1)


## The controls hint's box is as big as its words (the UI plan's U2), as the corner's box is: it
## hangs from the right edge where it always did, as wide as the longest line and as tall as the
## lines, in play and in build mode.
func _fit_hint() -> void:
	var lines: PackedStringArray = _hint.text.split("\n", false)
	var widest: float = 0.0
	for line: String in lines:
		widest = maxf(widest, WordBand.words_width(_hint, line))
	var high: float = float(_hint.get_line_height() + _hint.get_theme_constant(&"line_spacing"))
	_hint_panel.offset_right = _hint.offset_right + HINT_PAD
	_hint_panel.offset_left = _hint.offset_right - widest - HINT_PAD
	_hint_panel.offset_top = _hint.offset_top - HINT_PAD_Y
	_hint_panel.offset_bottom = _hint.offset_top + high * lines.size() + HINT_PAD_Y


## The controls hint's box on the screen (for tests).
func hint_rect() -> Rect2:
	return _hint_panel.get_global_rect()


## The corner's box is as big as what it holds: as wide as its longest line (or its hearts),
## taller with a second row of hearts, the energy bar or another line showing.
func _fit_panel() -> void:
	var wide: float = 0.0
	for line: Label in _lines():
		if line.visible:
			wide = maxf(wide, line_width(line))
	_box.custom_minimum_size.x = minf(wide, BOX_MAX)
	_box.size = _box.get_combined_minimum_size()
	_panel.size = _box.position * 2.0 + _box.size
	if dial != null:
		dial.position = Vector2(_panel.position.x + _panel.size.x + DIAL_GAP, _panel.position.y)
	if tracker != null:
		tracker.position = Vector2(_panel.position.x, _panel.position.y + _panel.size.y + TRACKER_GAP)


## How wide `line`'s words are in its own face (px), with room for the shadow under them.
static func line_width(line: Label) -> float:
	var face: Font = line.get_theme_font(&"font")
	return ceilf(face.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, line.get_theme_font_size(&"font_size")).x) + 1.0


## The size of the corner's box (for tests).
func panel_size() -> Vector2:
	return _panel.size


## Shows or hides the energy bar; the box fits itself.
func show_energy(shown: bool) -> void:
	energy.visible = shown
	_fit_panel()


func set_energy(current: float, maximum: float, low: float = -1.0) -> void:
	energy.set_energy(current, maximum, low)


## Shows or hides the thirst bar (N4); the box fits itself.
func show_thirst(shown: bool) -> void:
	thirst.visible = shown
	_fit_panel()


func set_thirst(current: float, maximum: float, low: float = -1.0) -> void:
	thirst.set_thirst(current, maximum, low)


func message_text() -> String:
	return _message.text


func hint_shown() -> bool:
	return _hint.visible


func _show_settings() -> void:
	_hint.visible = Settings.data.show_controls
	_hint_panel.visible = _hint.visible
	if tracker != null:
		tracker.set_enabled(Settings.data.show_tracker)
	if tip != null and not Settings.data.show_tips:
		tip.dismiss()


## The quest on the screen is now `quest` (a QuestRunner.started_quests() entry, {} for none),
## as it stands.
func show_tracker(quest: Dictionary) -> void:
	tracker.show_quest(quest)


## Whether the quest tracker shows (for tests).
func tracker_shown() -> bool:
	return tracker.is_showing()


func set_health(current: int, maximum: int) -> void:
	hearts.set_health(current, maximum)


## Pieces of heart toward the next heart, shown after the hearts.
func set_pieces(pieces: int) -> void:
	hearts.set_pieces(pieces)


## The day and the hour ("Day 3  14:20"), under the hearts.
func set_clock(text: String) -> void:
	_set_line(_clock, text)


## The time on the dial (GameState.minute).
func set_time(minute: float) -> void:
	dial.set_minute(minute)


func set_area(text: String) -> void:
	_set_line(_area, text)


## Shows `text` on `line` (hidden when there is nothing to say), and fits the box again if it
## changed.
func _set_line(line: Label, text: String) -> void:
	if line.text == text and line.visible == (not text.is_empty()):
		return
	line.text = text
	line.visible = not text.is_empty()
	_fit_panel()


## The lines of the corner's box that are showing, top to bottom (for tests).
func shown_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for line: Label in _lines():
		if line.visible:
			lines.append(line.text)
	return lines


## The corner's lines of words, top to bottom.
func _lines() -> Array[Label]:
	return [_clock, _area]


func set_prompt(text: String) -> void:
	if _prompt.text == text:
		return
	_prompt.text = text
	_band_of(_prompt).fit()


## The dark band behind `words` (one of the HUD's labels that lie over the world).
func _band_of(words: Label) -> WordBand:
	return words.get_node(^"Band") as WordBand


## Where the band behind the news, the prompt, the message line, build mode's words or the name
## of what is in hand lies on the screen (`which`: &"notice", &"prompt", &"message", &"build",
## &"hand"), or an empty rectangle while it is out of sight (for tests).
func band_rect(which: StringName) -> Rect2:
	var words: Label = {&"notice": _notice, &"prompt": _prompt, &"message": _message, &"build": _build_words, &"hand": _hand_name}[which]
	return _band_of(words).screen_rect()


## The name of what is in hand has changed (the UI plan's U3): `words` show right of the item bar
## for HAND_NAME_TIME, then fade. No words (an empty hand) take it away at once.
func show_hand_name(words: String) -> void:
	_hand_left = HAND_NAME_TIME + HAND_NAME_FADE if not words.is_empty() else 0.0
	_set_hand_name(words)


## The hand is as it was but its count may have changed: the name showing says so; one that has
## gone stays gone.
func update_hand_name(words: String) -> void:
	if _hand_left <= 0.0:
		return
	if words.is_empty():
		_hand_left = 0.0
	_set_hand_name(words)


func _set_hand_name(words: String) -> void:
	_hand_name.text = words
	_hand_name.size = Vector2.ZERO
	var high: float = float(_hand_name.get_line_height())
	_hand_name.position = Vector2(item_bar.position.x + item_bar.size.x + HAND_NAME_GAP + TextBand.PAD,
			item_bar.position.y + floorf((ItemBar.SLOT - high) / 2.0))
	_band_of(_hand_name).fit()
	_show_hand_name_now()


## The name shows while its time lasts and the bar shows, as faint as the bar is.
func _show_hand_name_now() -> void:
	_hand_name.visible = _hand_left > 0.0 and item_bar.visible and not _hand_name.text.is_empty()
	_hand_name.modulate.a = clampf(_hand_left / HAND_NAME_FADE, 0.0, 1.0) * item_bar.modulate.a


## The name of what is in hand while it shows ("Carrot Seeds x3"), else "".
func hand_name_text() -> String:
	return _hand_name.text if _hand_left > 0.0 else ""


## Build mode is open: its bar shows `held` (BuildBar.entries) with entry `chosen` lit, in the
## item bar's place; `words` stand over it, in the colour of a thing that `fits` or doesn't;
## and the controls hint says what the buttons do there.
func show_build(held: Array[Dictionary], chosen: int, words: String, fits: bool) -> void:
	item_bar.visible = false
	build_bar.visible = true
	build_bar.show_hand(held, chosen)
	_build_words.visible = true
	_build_words.text = words
	_build_words.add_theme_color_override(&"font_color", BUILD_FITS if fits else BUILD_REFUSED)
	_band_of(_build_words).fit()
	if _hint.text != BUILD_HINT:
		_hint.text = BUILD_HINT
		_fit_hint()


## Build mode has closed: its bar and words go, and the hint says what it said.
func hide_build() -> void:
	build_bar.visible = false
	_build_words.visible = false
	_build_words.text = ""
	_hint.text = PLAY_HINT
	_fit_hint()


## Whether build mode's bar is showing.
func is_building() -> bool:
	return build_bar.visible


## Build mode's line of words ("" when it isn't open), and whether they are a refusal's.
func build_words() -> String:
	return _build_words.text if _build_words.visible else ""


func build_refused() -> bool:
	return _build_words.visible and _build_words.get_theme_color(&"font_color") == BUILD_REFUSED


func hint_text() -> String:
	return _hint.text


## What the prompt says now ("[Right click] Pick the Turnip"), or "" when there is nothing to do
## here.
func prompt_text() -> String:
	return _prompt.text


func show_message(text: String) -> void:
	_message.text = text
	_message_left = MESSAGE_TIME
	_band_of(_message).fit()


## News at the top of the screen (a quest started, moved on or finished, a skill risen, a mark
## gained, a recipe learned): it stays clear of the dialogue box, which covers the message
## line. News that comes while other news is still up joins it on a line of its own
## (NoticeLines), so neither takes the other's place, and all of it has its full time again.
func show_notice(text: String) -> void:
	_notice.text = "\n".join(NoticeLines.joined(notice_lines(), text))
	_notice_left = NOTICE_TIME
	_band_of(_notice).fit()


func notice_text() -> String:
	return _notice.text if _notice_left > 0.0 else ""


## The news showing now, a line each, the oldest first; none once its time is up.
func notice_lines() -> PackedStringArray:
	return _notice.text.split("\n", false) if _notice_left > 0.0 else PackedStringArray()


## Briefly darkens the screen so a scene change (or a new room) doesn't pop.
func flash(duration: float = FLASH_TIME) -> void:
	_flash_time = maxf(duration, 0.01)
	_flash_left = _flash_time


func _process(delta: float) -> void:
	if _message_left > 0.0:
		_message_left -= delta
		_message.modulate.a = clampf(_message_left, 0.0, 1.0)
	if _notice_left > 0.0:
		_notice_left -= delta
		_notice.modulate.a = clampf(_notice_left, 0.0, 1.0)
	if _hand_left > 0.0:
		_hand_left = maxf(0.0, _hand_left - delta)
		_show_hand_name_now()
	_flash_left = maxf(0.0, _flash_left - delta)
	_fade.color.a = (_flash_left / _flash_time) * 0.85
