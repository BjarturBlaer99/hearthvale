class_name AreaController
extends Node2D
## Runs one area scene: the village, house interiors, later the countryside and dungeon rooms
## (docs/TECH_DESIGN.md §3). Builds the HeightGrid from the `Height` layer, places the hero,
## shows hearts and prompts on the HUD, and handles interacting: picking up what's underfoot,
## talking to whoever the hero faces, using the equipped item (bow shots, bombs), opening the
## item menu, and leaving through exits. Every physics frame it lets
## HitBoxes hit HurtBoxes and the hero collect hearts; at zero hearts the hero falls and comes
## back at the area's entrance (where they arrived) with full hearts. A hero who steps into a
## pit loses half a heart and is put back on the last safe cell. A `dark` area shows only what
## its lights reach: the hero's own glow (wider with a lantern) and burning torches.
##
## Expects children: Height, HeightShading, Interactables, PlayerSpawn, Player, HUD, and
## optionally Entries. Puzzle pieces (push blocks, pressure plates, crystal switches) live in
## Interactables too: the area pushes blocks and presses plates. In a dungeon (`dungeon_id` set) the map is cut into rooms of
## `room_size` cells and the camera shows the hero's room. Interactables holds ItemPickups,
## Talkables (villagers, signs), dungeon doors and chests (E uses whatever has use()),
## AreaExits, combat pieces (training dummy, brambles, hearts) and Enemies, which the area
## sets up with its terrain, the hero and its random numbers. Any child whose occupies() is
## true stands in its cell; any with touches() and collect() (hearts, coins) is picked up by
## touch. Entries holds a Marker2D per entry point, named by id, at a cell's centre and
## rotated the way the hero should face on arrival (0 = right, 90 = down). PlayerSpawn is
## where a new game (or a first visit with no entry) puts the hero.

## Seconds the hero lies still after falling, before coming back at the entrance.
const RESPAWN_DELAY: float = 1.0
## How long the screen dims when the hero walks into another room.
const ROOM_FLASH: float = 0.2
## How long the screen stays dark as one day ends and the next begins.
const DAY_FLASH: float = 1.4
## What is said on waking: after a night in bed, after staying up until the day ran out, and
## after collapsing; and what is added when coins were lost on the way.
const SLEPT_WORDS: String = "You wake rested. The game is saved."
## What a night on an empty stomach is told with (the wasteland pivot, N4).
const SLEPT_HUNGRY_WORDS: String = "You went to bed hungry, and wake less than rested. The game is saved."
## What he is asked at water (N4).
const WELL_PROMPT: String = "Drink"
const WELL_FLASK_PROMPT: String = "Drink and fill the flask"
const DITCH_PROMPT: String = "Fill the flask"
## How many cells off a thing may be and still be "near" for a tip.
const NEAR_CELLS: int = 3
const WOKE_LATE_WORDS: String = "You stayed up too late, and woke in your own bed."
const COLLAPSED_WORDS: String = "You collapsed, and woke in your own bed."
const COINS_LOST_WORDS: String = " You lost %d chits on the way."
## The bar's number keys, in the order of its slots.
const SLOT_ACTIONS: Array[StringName] = [&"slot_1", &"slot_2", &"slot_3", &"slot_4", &"slot_5", &"slot_6", &"slot_7", &"slot_8", &"slot_9"]
## The prompts for a crop the hero faces, and what is said when he has picked one, cleared a
## withered one, or has no room for another.
const PICK_PROMPT: String = "Pick the %s"
const CLEAR_PROMPT: String = "Clear the withered %s"
const PICKED_WORDS: String = "Picked: %s."
const CLEARED_WORDS: String = "You clear away the withered %s."
const NO_ROOM_WORDS: String = "Your pack holds no more %s."
## What is said when something lying in the world can't be carried (its name).
const NO_ROOM_FOR_WORDS: String = "You have no room for the %s."
## The sprinkler as an item, and what facing one on the plot offers.
const SPRINKLER_ITEM: StringName = &"sprinkler"
const SPRINKLER_PROMPT: String = "Take up the sprinkler"
## What he is asked at a thing he has set down that has a use (N7), by its use.
const PLACED_PROMPTS: Dictionary = {Placement.USE_STORE: "Open the chest", Placement.USE_BOIL: "Use the fire"}
## Said the first time the lift can reach the floor he has come to.
const LIFT_OPEN_WORDS: String = "The lift can reach this floor now."
## What a fall says: here, and when it carries him to another area (the mine's hall).
const FELL_WORDS: String = "You wake up back at the entrance."
## What is said when the watering can has been filled.
const CAN_FILLED_WORDS: String = "The watering can is full."
## A sword's blow on wood (icons-axe-bar plan, Q6): said once a visit.
const WANTS_AXE_WORDS: String = "It wants an axe."
## The well's four tiles (GreyboxTiles kinds, on the Decor layer): the can fills at any of them.
const WELL_KINDS: Array[String] = ["well_nw", "well_ne", "well_sw", "well_se"]
## The tune that plays outdoors at night in place of the area's own.
const NIGHT_TUNE: StringName = &"night"
## What is said when he eats (the food's name, then what it gave), and when he needn't.
const ATE_WORDS: String = "%s: %s."
const NOT_HUNGRY_WORDS: String = "You aren't hungry."
## What is said as the hero tires, and as he drops.
const TIRED_WORDS: String = "You are getting tired."
const WORN_OUT_WORDS: String = "You are too tired to run."
const SPENT_WORDS: String = "You are spent. Everything goes dark."
## How long the hero lies where he fell, out of energy, before he wakes at home.
const COLLAPSE_TIME: float = 1.3
## How long the hero must push against a block before it slides.
const PUSH_TIME: float = 0.35
## Where "Quit to title" goes.
const TITLE_SCENE: String = "res://ui/title_screen.tscn"
## The flag the game's last conversation sets, and the screen that follows once it closes.
const ENDING_FLAG: StringName = EndingSummary.FINISHED_FLAG
const ENDING_SCENE: String = "res://ui/ending_screen.tscn"
## How slow the game runs during a hit-stop.
const HIT_STOP_SCALE: float = 0.05
## Falling into a pit: the half hearts it costs, and how long the hero is gone.
const PIT_DAMAGE: int = 1
const PIT_TIME: float = 0.5
## How far the hero's own glow reaches in the dark without a lantern (px).
const DIM_RADIUS: float = 20.0
## The hero's figure from his feet (px): 16 wide, 22 tall with his ears (PlayerAnimator.FEET).
const HERO_FIGURE: Rect2 = Rect2(-8.0, -22.0, 16.0, 23.0)
## The colour of a rule's light in the dark: all but white, so things show in their own colours.
const RULE_TINT: Color = Color(1.0, 0.97, 0.90)
## How much of a glow's colour its pool takes (the rest is white).
const POOL_TINT: float = 0.22
## Under the night sky a lamp's pool is warmer and doesn't quite bring back the day: how far
## its colour leans to the lamp's, and how strong it is.
const NIGHT_POOL_TINT: float = 0.55
const NIGHT_POOL: float = 0.78

@export var area_id: StringName = &"village"
@export var area_name: String = "Hearthvale"
## Set for dungeons: names its flags (DungeonState) for doors, chests and keys.
@export var dungeon_id: StringName
## Room size in cells for dungeons (the camera shows one room); zero: the whole area at once.
@export var room_size: Vector2i = Vector2i.ZERO
## The tune this area plays (audio/music); empty: whatever is playing carries on.
@export var music: StringName = &""
## The tune it plays out of doors at night in place of the game's night tune (the Homestead's
## own quiet one); empty: the night tune every other place has.
@export var night_music: StringName = &""
## A dark area (the crypt): only what lights reach is seen (LightRules, drawn by AreaLighting).
@export var dark: bool = false
## The flag that lights this area's marsh lantern posts (Willowmere's: Old Henrik's favour sets
## it). Lit, they glow from dusk to dawn like the village lamps, and their light gives a
## Bogwisp a body as the hero's Lantern does. Empty: the area has none to light.
@export var lanterns_flag: StringName
## Underground (the Old Quarry, 2026-11-17): lit and shown like a dungeon, with no daylight,
## but the day's clock runs, and what only comes out at night (a Bogwisp) is always out.
@export var underground: bool = false
## Where a hero who runs out of hearts here wakes: the entry point `fall_entry` of this other
## area (the mine's floors: its entrance hall). Empty: at this area's own entrance.
@export var fall_area: StringName
@export var fall_entry: StringName
## The map's zone (the wasteland pivot, N6): a row of text for each row of cells, Zone.IN for a
## cell where the ground can be changed. Written by the map baker from the map's sketch
## (tools/greybox/build_maps.gd, "zone"); empty on a map with no zone.
@export var zone_rows: PackedStringArray = []

var grid: HeightGrid
var terrain: TerrainQuery
## Changes the scene when the hero takes an exit (gets the scene path). Tests replace it.
var travel: Callable
## Random numbers for enemies (wandering, drops). Randomised on load; tests can seed it.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The last arrow or bomb the hero let loose (for tests), or null.
var last_projectile: Node2D
## Gives the roll (0 to 1) that decides whether a rock of ore leaves one more. Tests replace it.
var roll_extra_ore: Callable = func() -> float: return rng.randf()
## The room the camera shows (RoomGrid coordinates).
var current_room: Vector2i = Vector2i.ZERO
## Shades everything outside the current room (dungeons only), or null.
var room_mask: RoomMask
## What kind of place this is for light and air (Ambience): outdoors, a house, a dungeon.
var ambience: StringName = Ambience.OUTDOOR
## The area's ambient colour and its real lights (P1b).
var lighting: AreaLighting
## The look over the screen (the shaders plan): the vignette and the grade, on a canvas layer of
## its own between the world and the HUD. For show only.
var screen_effects: ScreenEffects
## The glows of the tiles that give light (lamp posts, hearths, candles): they never move.
var tile_glows: Array = []
## How many lamp posts of this area stand dead (N5: Ambience.darken_lamps).
var dead_lamps: int = 0
## The trees, standing up from the ground and sorted by depth with everyone else (P1c).
var scenery: Scenery
## Walls with a front face and a top (P1d), or null in an area with no such walls.
var relief: WallRelief
## Small still details on the ground (the warm-ground plan, step 3), or null in a house.
var ground_detail: GroundDetail
## The houses' lit windows (P2e), if the area has any.
var windows: WindowGlow
## The hero's plot (P3), if it lies in this area.
var plot: FarmPlot
## On the hero's land (the Homestead, phase 2): what he has set down there, as it lies and
## stands, and the mode he sets it down in. Null anywhere else.
var placed: PlacedThings
var build: BuildMode
## The cells of this map where the ground can be changed (N6): empty on a map with no zone.
var zone: Zone = Zone.new()
## The earth he has dug here, drawn over the ground (N6). Null on a map with no zone.
var dug: DugEarth
## The buildings of the hero's land (the Homestead, phase 3): null anywhere else.
var buildings: PlacedBuildings
## The animals here (the Homestead, phase 4): on his land those out in their pastures, in a
## building's room those at home in it. Null anywhere else.
var animals: PlacedAnimals
## The plates here that are pressed in an order (a set to each flag), and how far each set has
## got this visit.
var plate_orders: PlateOrders = PlateOrders.new()
## Nature that is only for show (P1c): petals lying round the cherry trees; the water's surface
## and what it mirrors; mist. The water is the one thing in the scenery that moves (the user's
## request, 2026-11-13): grass, trees, petals, mist and smoke are still.
var petals: Petals
## The shadows of the still things that stand in Interactables, drawn together (B2).
var shadow_batch: ShadowBatch
var water: WaterSurface
var reflections: Reflections
var mist: Mist

var _travelling: bool = false
## Whether it was night out of doors here at the last look: when that turns, those that are
## only there by night rise or fade.
var _night_was: bool = false
## Where this area's burning marsh lanterns hang (area px): none until their flag is set.
var _lantern_points: Array[Vector2] = []
## The game is saved and leaving (save_and_leave), and whether he has been told once that it
## couldn't be saved: asked again, it leaves all the same.
var _leaving: bool = false
var _told_unsaved: bool = false
## The ending flag was just set: the ending screen comes when the conversation closes.
var _ending_due: bool = false
## When the current hit-stop ends (real milliseconds; 0: none).
var _hit_stop_until: int = 0
## Whether each door was open, to hear shutters lift.
var _door_open: Dictionary = {}
var _push_time: float = 0.0
var _dying: bool = false
var _respawn_left: float = 0.0
## Out of energy: the hero lies where he fell for this long, then wakes at home.
var _collapsing: bool = false
var _collapse_left: float = 0.0
## The hero's energy at the last change, to tell when he crosses into being tired.
var _energy_was: float = 0.0
## The thirst bar as it last was, to tell him when he crosses a line (N4).
var _thirst_was: float = 0.0
var _hours: Hours
## The shop a conversation asked for ({ "shop": id, "mode": Shop.BUY or Shop.SELL }): its list
## opens when the conversation closes.
var _shop_due: Dictionary = {}
## The villager whose gift list a conversation asked for, until the conversation closes.
var _gift_due: StringName = &""
## Where a conversation asked to be taken ({ "area", "entry" }: the lift), until it closes.
var _travel_due: Dictionary = {}
## Where today's ladder down is on this floor of the mine (MineRolls.NO_CELL: nowhere), and
## the ladder, there from the moment the floor loads (no rock stands over it since 2026-12-03).
var _ladder_cell: Vector2i = MineRolls.NO_CELL
var _ladder: LadderHole
## What waits for the blow of the stroke under way (tool polish, D3): its sound, its effects and
## the new look of what it worked. Run by `_on_struck()` when the motor says the blow has come.
var _at_blow: Array[Callable] = []
var _blow_waits: bool = false
## Whether he has been told on this visit that wood wants an axe.
var _told_wants_axe: bool = false
## The tune this area last asked for.
var _tune: StringName = &""
## What the HUD showed at the last look (_follow_hud): the minute (with the day), and a hash
## of the pack, the hand, the bar and whether he talks or is in a menu.
var _hud_minute: int = -1
var _hud_pack: int = 0
## Whether the quest on the screen (the HUD's tracker) is to be worked out again at the next look:
## set when a quest, a flag, the pack, the day or the player's choice changes (the UI plan's step 2).
var _tracker_due: bool = true
## Whether a tip is to be looked for at the next look (the UI plan's step 4): set when the area,
## the hand, the pack, a flag, a quest, the hour, the energy or the setting changes, and kept
## while one can't show yet (he is busy, a tip shows, or the rest after one lasts). The energy
## at the last look, in whole points.
var _tips_due: bool = true
var _tips_energy: int = -1
## What was in hand at the last look (its id, "" for nothing), and whether there has been a look
## yet: the name beside the bar shows when it changes (the UI plan's U3).
var _hud_hand: StringName = &""
var _hand_known: bool = false
## Where the hero arrived in this area, facing which way: where they come back after falling.
var _entrance_cell: Vector2i = Vector2i.ZERO
var _entrance_facing: Vector2 = Vector2.DOWN
## Seconds left of a fall into a pit (0: not falling).
var _pit_left: float = 0.0
## The last cell the hero stood on that wasn't a pit: where a fall puts them back.
var _safe_cell: Vector2i = Vector2i.ZERO

@onready var height_layer: TileMapLayer = $Height
@onready var player: PlayerController = $Player
@onready var interactables: Node2D = $Interactables
@onready var hud: AreaHud = $HUD
@onready var _shading: HeightShading = $HeightShading


func _init() -> void:
	travel = _change_scene


func _ready() -> void:
	if not GameState.is_started():
		GameState.new_game()
	# Draw whoever is lower on screen in front: the hero, villagers and things in Interactables
	# sort together by y (the tile layers sit at y 0, under everything).
	y_sort_enabled = true
	interactables.y_sort_enabled = true
	grid = HeightGridBuilder.from_layer(height_layer)
	terrain = TerrainQuery.new(grid)
	for pit: Vector2i in HeightGridBuilder.pit_cells(height_layer):
		terrain.set_pit(pit)
	zone = Zone.from_rows(zone_rows)
	spawn_markers()
	roll_rocks()
	for child: Node in interactables.get_children():
		if child.has_method(&"set_dungeon"):
			child.call(&"set_dungeon", flag_scope())
		# A thing to search keeps what it gave by its place: the area and its cell (N4).
		if child.has_method(&"set_area"):
			child.call(&"set_area", area_id)
		if child.has_method(&"set_terrain"):
			child.call(&"set_terrain", terrain, rng)
		if child is Breakable:
			(child as Breakable).knocked.connect(_on_knocked)
		if child.has_method(&"occupies") and child.call(&"occupies"):
			terrain.set_occupied(child.call(&"cell"))
		# A block that sank for good: its pit is floor.
		if child is PushBlock and (child as PushBlock).sunk:
			terrain.set_pit((child as PushBlock).cell(), false)
	_refresh_doors()
	_set_up_villagers()
	_shading.stone_faces = dungeon_id != &""
	_shading.show_grid(grid, height_layer)
	# The doors of his buildings are where they stand today (the Homestead): coming out of one,
	# he arrives before its door.
	PlacedBuildings.mark_doors(self)
	var arrival: Dictionary = _arrival()
	_entrance_cell = arrival["cell"]
	_entrance_facing = arrival["facing"]
	player.setup(terrain, _entrance_cell, Rect2i(Vector2i.ZERO, grid.size * GreyboxTiles.TILE_SIZE))
	player.face(_entrance_facing)
	# A key held from the other side of the door must not walk him back through it.
	player.held_back = -_entrance_facing if arrival["through_entry"] else Vector2.ZERO
	_safe_cell = _entrance_cell
	player.motor.cell_changed.connect(_on_cell_changed)
	player.motor.struck.connect(_on_struck)
	rng.randomize()
	ambience = Ambience.kind_of(height_layer, dungeon_id, underground)
	for enemy: Enemy in enemies():
		# Met outdoors at night, a monster is tougher (P2e). It is decided here, as the area loads.
		enemy.night = is_night_outdoors()
		# In a dungeon it is tougher, by the place's numbers (data/rules/dungeon.json).
		enemy.place = flag_scope()
		enemy.is_lit_at = holds_at
		enemy.died.connect(_on_enemy_died)
		# One that is only there by night (a Bogwisp) lies low by day, and rises if night falls
		# while he is here.
		# Underground there is no day: it is always out there.
		if enemy.waits_for_night() and not (enemy.night or underground):
			enemy.lie_low()
			continue
		enemy.setup(terrain, player, rng)
	_night_was = is_night_outdoors()
	player.set_camera_zoom(Ambience.ZOOM[ambience])
	update_room(true)
	_add_ambience()
	_add_building()
	_add_dug_earth()
	_add_ground_detail()
	_add_animals()
	_add_shadow_batch()
	_update_light()
	hud.dialogue.closed.connect(_on_dialogue_closed)
	hud.item_menu.chosen.connect(_on_item_chosen)
	hud.item_menu.dropped.connect(drop_from_pack)
	hud.item_menu.closed.connect(_on_item_menu_closed)
	hud.shop_menu.closed.connect(_on_item_menu_closed)
	EventBus.shop_requested.connect(_on_shop_requested)
	hud.gift_menu.closed.connect(_on_item_menu_closed)
	hud.craft_menu.closed.connect(_on_item_menu_closed)
	hud.store_menu.closed.connect(_on_item_menu_closed)
	hud.gift_menu.given.connect(_on_gift_given)
	EventBus.gift_requested.connect(_on_gift_requested)
	EventBus.travel_requested.connect(_on_travel_requested)
	EventBus.items_owed.connect(_lay_down_owed)
	EventBus.friend_mark_gained.connect(_on_friend_mark_gained)
	hud.pause_menu.quit_to_title.connect(_on_quit_to_title)
	hud.pause_menu.saving.connect(keep_what_lies)
	EventBus.hit_stop.connect(hit_stop)
	EventBus.quest_announced.connect(_on_quest_announced)
	EventBus.skill_rose.connect(_on_skill_rose)
	EventBus.recipe_learned.connect(_on_recipe_learned)
	for boss: Enemy in enemies():
		if boss is ArenaBoss:
			(boss as ArenaBoss).calm_music = music
	_play_tune()
	_keep_hours()
	EventBus.time_changed.connect(_on_time_changed)
	EventBus.health_changed.connect(_on_health_changed)
	EventBus.flag_set.connect(_on_flag_set)
	# What the tracker shows changes with a quest's stage and with whatever its objectives ask
	# about: it is worked out again at the next look, once however much changed.
	EventBus.quest_updated.connect(_tracker_changed.unbind(1))
	EventBus.quest_announced.connect(_tracker_changed.unbind(2))
	EventBus.quest_tracked.connect(_tracker_changed.unbind(1))
	EventBus.flag_set.connect(_tracker_changed.unbind(2))
	EventBus.item_added.connect(_tracker_changed.unbind(2))
	EventBus.day_started.connect(_tracker_changed.unbind(1))
	# A tip's moment may come with any of these (the UI plan's step 4).
	EventBus.flag_set.connect(_tips_changed.unbind(2))
	EventBus.quest_updated.connect(_tips_changed.unbind(1))
	EventBus.day_started.connect(_tips_changed.unbind(1))
	EventBus.settings_changed.connect(_tips_changed)
	EventBus.settings_changed.connect(_screen_effects_changed)
	EventBus.energy_changed.connect(_tips_on_energy)
	EventBus.slept.connect(_on_slept)
	EventBus.energy_changed.connect(_on_energy_changed)
	hud.show_energy(true)
	hud.set_energy(GameState.energy, GameState.max_energy(), GameState.energy_rules().low_below)
	_energy_was = GameState.energy
	# Thirst (N4): the short bar under the energy, told when it moves a whole point.
	EventBus.thirst_changed.connect(_on_thirst_changed)
	hud.show_thirst(true)
	hud.set_thirst(GameState.thirst, GameState.max_thirst(), GameState.thirst_rules().thirsty_below)
	_thirst_was = GameState.thirst
	# Arriving with something to be told (he woke here after the day ran out): say it once.
	if not GameState.arrival_notice.is_empty():
		EventBus.sound.emit(&"morning")
		hud.flash(DAY_FLASH)
		hud.show_message(GameState.arrival_notice)
		GameState.arrival_notice = ""
	hud.set_area(area_name)
	hud.set_health(GameState.health, GameState.max_health())
	hud.set_pieces(GameState.heart_pieces)
	EventBus.heart_piece_found.connect(hud.set_pieces)
	if arrival["through_entry"]:
		hud.flash()
	_open_the_lift()
	GameState.update_player(area_id, player.motor.cell)
	# What a full pack couldn't take of something he was given lies where it was laid, and
	# anything owed from outside an area is laid where he arrives.
	_show_left_items()
	_lay_down_owed()
	_update_hud()
	# A loaded game, or anything changed outside an area: let the quests catch up.
	Quests.refresh()
	# What the morning finished on his land (a building), if he has not been told.
	EventBus.day_started.connect(_on_day_started_news)
	_tell_morning_news()


func _process(delta: float) -> void:
	if _hit_stop_until > 0 and Time.get_ticks_msec() >= _hit_stop_until:
		_end_hit_stop()
	if _travelling:
		return
	# Runs only while the game isn't paused, so the clock stops behind the pause menu.
	GameState.add_play_time(delta)
	if clock_runs():
		GameState.advance_time(delta)
		if GameState.is_day_over():
			# He is on his way home: nothing more of this area this frame (the rest of it
			# would write where he stood over where he is going).
			end_the_day()
			return
	walk_villagers(delta)
	if _dying:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			respawn()
			# A fall that ends in another area (the mine's hall): he is on his way there, and
			# the rest of this frame would write where he lay over where he is going.
			if _travelling:
				return
	if _collapsing:
		_collapse_left -= delta
		if _collapse_left <= 0.0:
			_wake_at_home(COLLAPSED_WORDS)
			return
	elif GameState.is_exhausted() and not (_dying or is_in_pit() or is_talking()):
		collapse()
	if _pit_left > 0.0:
		_pit_left -= delta
		if _pit_left <= 0.0:
			_climb_out()
	if is_night_outdoors() != _night_was:
		_night_was = not _night_was
		_on_night_turned(_night_was)
	if mist != null:
		mist.thicken_toward(Ambience.mist_thickness(area_id, _night_was), delta)
	_update_light()
	scenery.fade_for(standing_points(), delta)
	hud.item_bar.fade_for(hero_on_screen(), delta)
	hud.tracker.fade_for(hero_on_screen(), delta)
	hud.tip.fade_for(hero_on_screen(), delta)
	if reflections != null:
		reflections.follow(player)
	GameState.update_player(area_id, player.motor.cell)
	_follow_hud()


func _physics_process(delta: float) -> void:
	if _travelling:
		return
	update_pushing(delta)
	update_plates()
	resolve_combat()
	collect_pickups()


## Turns the markers the map baker painted on the hidden Spawns layer into their nodes: grass
## and pots (Breakable), chickens, butterflies and fireflies (Critter). Returns how many.
func spawn_markers() -> int:
	var layer: TileMapLayer = get_node_or_null(^"Spawns") as TileMapLayer
	if layer == null:
		return 0
	layer.visible = false
	var made: int = 0
	for cell: Vector2i in layer.get_used_cells():
		var kind: String = GreyboxTiles.marker_kind(layer.get_cell_atlas_coords(cell))
		var node: Node2D = _spawned(kind)
		if node == null:
			push_warning("%s: no spawn marker '%s' at %s." % [area_id, kind, cell])
			continue
		node.name = "%s_%d_%d" % [kind.capitalize(), cell.x, cell.y]
		node.position = Vector2(cell * GreyboxTiles.TILE_SIZE)
		interactables.add_child(node)
		made += 1
	layer.clear()
	return made


func _spawned(kind: String) -> Node2D:
	if GreyboxTiles.ROCK_MARKERS.has(kind):
		var rock: Rock = Rock.new()
		# A boulder of the hero's land says what it is by its marker.
		if kind != GreyboxTiles.ROCK_MARKER:
			rock.kind = StringName(kind)
		return rock
	if GreyboxTiles.BREAKABLE_MARKERS.has(kind):
		var breakable: Breakable = Breakable.new()
		breakable.breakable_id = StringName(kind)
		breakable.area_id = area_id
		return breakable
	if Critter.KINDS.has(StringName(kind)):
		var critter: Critter = Critter.new()
		critter.kind = StringName(kind)
		critter.from_dusk = kind == "firefly" and Ambience.fireflies_wait_for_dusk(area_id)
		return critter
	return null


## The rocks of this area (the Old Quarry's), whole or broken.
func rocks() -> Array[Rock]:
	var out: Array[Rock] = []
	for child: Node in interactables.get_children():
		if child is Rock:
			out.append(child as Rock)
	return out


## Tells every rock what it holds today (GameState.mine_roll: the day's shuffle for this
## floor), takes away the ones broken earlier today, and puts the ladder down in its place: no
## rock stands there, and it is in sight from the start, where he can walk to it with no rock
## broken (the user's word of 2026-12-03). Returns how many rocks stand whole.
func roll_rocks() -> int:
	var standing: Array[Rock] = rocks()
	if standing.is_empty():
		return 0
	if GameState.rock_rules(area_id) != null:
		return _stand_land_rocks(standing)
	var cells: Array[Vector2i] = []
	for rock: Rock in standing:
		cells.append(rock.cell())
	var rules: MineRules = GameState.mine_rules()
	var today: Dictionary = GameState.mine_roll(area_id, cells, _open_rock_cells(cells))
	var kinds: Dictionary = today["kinds"]
	_ladder_cell = today["ladder"]
	var whole: int = 0
	for rock: Rock in standing:
		if rock.cell() == _ladder_cell:
			# The ladder's place: no rock stands there today.
			interactables.remove_child(rock)
			rock.queue_free()
			continue
		var kind: StringName = kinds.get(rock.cell(), MineRules.STONE)
		rock.hold(kind, rules.blows(kind))
		if GameState.is_rock_broken(area_id, rock.cell()):
			rock.be_gone()
		else:
			whole += 1
	_show_ladder()
	return whole


## Which of a floor's rock places (`cells`) he can walk up to from where the ladder and the
## lift set him down, with no rock broken (MineRolls.open_cells). Empty with no such place.
func _open_rock_cells(cells: Array[Vector2i]) -> Array[Vector2i]:
	var marker: Marker2D = entry_marker(MineRules.ARRIVAL)
	if marker == null:
		return []
	return MineRolls.open_cells(grid, cells, PlayerMotor.cell_of(marker.position))


## The rocks of the hero's land (the Homestead) and of a map with a zone (N6: rubble): each is
## the kind its marker said, with that kind's blows, and one cleared on any day before is gone
## for good. Returns how many stand.
func _stand_land_rocks(standing: Array[Rock]) -> int:
	var rules: HomesteadRules = GameState.rock_rules(area_id)
	var whole: int = 0
	for rock: Rock in standing:
		var kind: StringName = rules.rock_kind(rock.kind)
		rock.hold(kind, rules.blows(kind))
		if GameState.is_debris_cleared(area_id, rock.cell()):
			rock.be_gone()
		else:
			whole += 1
	return whole


## What stands on the hero's land to be cleared for good (the Homestead): its whole weeds,
## bushes, logs, stumps, rocks and boulders; and on a map with a zone (N6) its dead scrub, thorn
## and rubble. Nothing, anywhere else.
func debris() -> Array[Node2D]:
	var out: Array[Node2D] = []
	if not GameState.has_land(area_id):
		return out
	for child: Node in interactables.get_children():
		if child is Rock and not (child as Rock).broken:
			out.append(child as Node2D)
		elif child is Breakable and (child as Breakable).is_for_good() and not (child as Breakable).broken:
			out.append(child as Node2D)
	return out


## What stands in `cell` of the hero's land to be cleared, or null.
func debris_at(cell: Vector2i) -> Node2D:
	for thing: Node2D in debris():
		if thing.call(&"cell") == cell:
			return thing
	return null


## Whether `rock` wants a better pickaxe than `pick`: a boulder of the hero's land, or a rock
## of the mine that wants one (Ember Ore, the lava cavern plan's L9).
func _is_too_hard(rock: Rock, pick: Dictionary) -> bool:
	var rules: HomesteadRules = GameState.rock_rules(area_id)
	if rules != null:
		return rules.is_too_hard(rock.kind, pick, DataRegistry.get_item(rules.wants(rock.kind)))
	var mine: MineRules = GameState.mine_rules()
	return mine.is_too_hard(rock.kind, pick, DataRegistry.get_item(mine.wants(rock.kind)))


## The whole rock in the cell the hero faces, or null.
func rock_in_front() -> Rock:
	return _find(Rock, player.front_cell()) as Rock


## Where today's ladder down is (MineRolls.NO_CELL if this floor has none).
func ladder_cell() -> Vector2i:
	return _ladder_cell


## The ladder down, there as the floor loads; null on a floor with none.
func ladder() -> LadderHole:
	return _ladder


## Swings the pickaxe on the item button at the rock the hero faces: a blow costs energy and
## takes one off what the rock still stands, and a better pickaxe breaks it with fewer. Says
## so and costs nothing with no rock there, or at a rock that wants a better pickaxe (a
## boulder of his land, Ember Ore in the mine). Returns whether a blow fell.
func _swing_pick(item: Dictionary) -> bool:
	var rock: Rock = rock_in_front()
	var use: Dictionary = ToolUse.decide_pick(rock != null, rock != null and _is_too_hard(rock, item))
	if use["does"] == ToolUse.NOTHING:
		EventBus.sound.emit(&"nope")
		hud.show_message(str(use["says"]))
		return false
	if not player.motor.attack(player.facing_direction(), ToolUse.time_of(item), ToolStroke.BLOW):
		return false
	_blow_waits = true
	GameState.spend_energy(GameState.energy_cost(EnergyRules.MINE))
	_show_stroke(item, ToolStroke.PICK, rock.position)
	# Struck now, shown at the blow (with its sound): the chips, or the rock giving way.
	var broke: bool = rock.strike(ToolUse.fewer_blows(item), false)
	at_the_blow(rock.show_blow)
	if broke:
		_on_rock_broken(rock)
	else:
		at_the_blow(func() -> void: EventBus.sound.emit(&"pick"))
	player.sync_from_motor()
	return true


## The whole branch, stump or log in the cell the hero faces (what the axe cuts), or null.
func wood_in_front() -> Breakable:
	var front: Vector2i = player.front_cell()
	for child: Node in interactables.get_children():
		if child is Breakable and not (child as Breakable).broken and (child as Breakable).cell() == front 				and (child as Breakable).breaks_on(Breakable.AXE):
			return child as Breakable
	return null


## Swings the axe on the item button at the wood the hero faces (icons-axe-bar plan, step A2):
## a blow costs energy and counts for one of its hits, or more with a better axe. Cut, it
## frees its cell and leaves its wood; on his land it is gone for good (Breakable gives way
## through GameState.clear_debris()). Says so and costs nothing with no wood there. No skill
## rises (Q8). Returns whether a blow fell.
func _swing_axe(item: Dictionary) -> bool:
	var wood: Breakable = wood_in_front()
	var use: Dictionary = ToolUse.decide_chop(wood != null)
	if use["does"] == ToolUse.NOTHING:
		EventBus.sound.emit(&"nope")
		hud.show_message(str(use["says"]))
		return false
	if not player.motor.attack(player.facing_direction(), ToolUse.time_of(item), ToolStroke.BLOW):
		return false
	_blow_waits = true
	GameState.spend_energy(GameState.energy_cost(EnergyRules.CHOP))
	_show_stroke(item, ToolStroke.CHOP, wood.position)
	# Struck now, shown at the blow (with its sound and its splinters or leaves).
	var cut: bool = wood.strike(Breakable.AXE, ToolUse.hits_of_blow(item), false)
	at_the_blow(wood.show_blow)
	if cut and wood.dropped != null:
		_hide_until_the_blow(wood.dropped)
	player.sync_from_motor()
	return true


## A sword's blow knocked on wood: he is told, once a visit, that it wants an axe.
func _on_knocked() -> void:
	if _told_wants_axe:
		return
	_told_wants_axe = true
	hud.show_message(WANTS_AXE_WORDS)


## A rock gave way: it stays broken until tomorrow, and breaking it is practice at mining.
## It leaves what it held lying in its cell, and a rock of ore may leave one more (the chance
## his Mining gives, rolled by `roll_extra_ore`).
func _on_rock_broken(rock: Rock) -> void:
	if GameState.rock_rules(area_id) != null:
		_on_land_rock_broken(rock)
		return
	var rules: MineRules = GameState.mine_rules()
	# Rolled at the skill he broke it with: the blow that raises his Mining pays the old odds.
	var extra: bool = rules.is_ore(rock.kind) and float(roll_extra_ore.call()) < GameState.extra_ore_chance()
	GameState.break_rock(area_id, rock.cell())
	GameState.practise(Skills.MINING, Skills.ORE if rules.is_ore(rock.kind) else Skills.ROCK)
	at_the_blow(func() -> void: EventBus.sound.emit(&"rock_break"))
	_leave_lying(rules.gives(rock.kind), 2 if extra else 1, rock.position)


## A rock of the hero's land gave way (the Homestead), or rubble on a map with a zone (N6): it is
## gone for good, and what its kind leaves lies in its cell. Plain stone is no more practice at
## mining here than in the quarry.
func _on_land_rock_broken(rock: Rock) -> void:
	var rules: HomesteadRules = GameState.rock_rules(area_id)
	GameState.clear_debris(area_id, rock.cell())
	GameState.practise(Skills.MINING, Skills.ROCK)
	at_the_blow(func() -> void: EventBus.sound.emit(&"rock_break"))
	_leave_lying(rules.gives(rock.kind), rules.count(rock.kind), rock.position)


## Leaves `count` of `item_id` lying at `at` (a cell's top-left corner), to be walked onto.
func _leave_lying(item_id: StringName, count: int, at: Vector2) -> void:
	if item_id == &"":
		return
	var drop: ItemDrop = ItemDrop.new()
	drop.item_id = item_id
	drop.count = count
	drop.position = at
	interactables.add_child(drop)
	_hide_until_the_blow(drop)


## Puts the ladder down in its place: a way to the floor below, in sight from the start.
func _show_ladder() -> void:
	var rules: MineRules = GameState.mine_rules()
	var below: StringName = rules.below(rules.floor_of(area_id))
	if _ladder != null or below == &"" or _ladder_cell == MineRolls.NO_CELL:
		return
	_ladder = LadderHole.new()
	_ladder.name = "LadderDown"
	_ladder.target_area = below
	_ladder.target_entry = MineRules.ARRIVAL
	_ladder.position = Vector2(_ladder_cell * GreyboxTiles.TILE_SIZE)
	interactables.add_child(_ladder)


## Coming to one of the lift's floors opens the lift to it, for good, and says so once.
func _open_the_lift() -> void:
	var rules: MineRules = GameState.mine_rules()
	var floor: int = rules.floor_of(area_id)
	if not rules.is_lift_stop(floor) or GameState.get_flag(MineRules.lift_flag(floor)) == true:
		return
	GameState.set_flag(MineRules.lift_flag(floor), true)
	hud.show_notice(LIFT_OPEN_WORDS)


## Pushing a block: holding straight against one for PUSH_TIME slides it a cell. Returns
## whether a block moved this time.
func update_pushing(delta: float) -> bool:
	var direction: Vector2i = player.pushing_toward() if player.controls_enabled else Vector2i.ZERO
	var block: PushBlock = _find(PushBlock, player.motor.cell + direction) as PushBlock if direction != Vector2i.ZERO else null
	if block == null:
		_push_time = 0.0
		return false
	_push_time += delta
	if _push_time < PUSH_TIME:
		return false
	_push_time = 0.0
	return block.try_push(direction, terrain, room_size)


## Presses or releases every plate for whether the hero or a block stands on it.
func update_plates() -> void:
	var block_cells: Array = []
	var plates: Array = []
	for child: Node in interactables.get_children():
		if child is PushBlock:
			block_cells.append((child as PushBlock).cell())
		elif child is PressurePlate:
			plates.append(child)
	for plate: PressurePlate in plates:
		if plate.order == 0:
			plate.set_pressed(not _dying and PuzzleRules.plate_pressed(plate.cell(), player.motor.cell, block_cells))
	# Plates pressed in an order (one set to each flag) are counted by PlateOrders.
	plate_orders.update(plates, player.motor.cell, block_cells, _dying)


func _unhandled_input(event: InputEvent) -> void:
	var used: bool = false
	if event.is_action_pressed(&"interact"):
		used = interact()
	elif event.is_action_pressed(&"use_hand"):
		used = use_hand()
	elif event.is_action_pressed(&"use_item"):
		used = use_item()
	elif event.is_action_pressed(&"item_menu"):
		used = open_item_menu()
	elif event.is_action_pressed(&"pause"):
		used = open_pause_menu()
	elif event.is_action_pressed(&"build"):
		used = open_build()
	elif event.is_action_pressed(&"drink"):
		used = drink()
	elif event.is_action_pressed(&"slot_next"):
		used = step_hand(1)
	elif event.is_action_pressed(&"slot_previous"):
		used = step_hand(-1)
	else:
		for slot: int in SLOT_ACTIONS.size():
			if event.is_action_pressed(SLOT_ACTIONS[slot]):
				used = choose_slot(slot)
				break
	if used:
		get_viewport().set_input_as_handled()


## The mouse wheel (the user's request, 2026-11-15): puts the next thing of the bar in hand
## (`step` 1) or the one before (-1), round and round. Not while talking, in a menu or down.
## Returns whether what is in hand changed.
func step_hand(step: int) -> bool:
	return not _busy() and _took_in_hand(GameState.step_hand(step))


## A number key: puts the thing in slot `slot` of the bar in hand (0 is the leftmost slot
## showing). Returns whether what is in hand changed: an empty slot does nothing.
func choose_slot(slot: int) -> bool:
	return not _busy() and slot < hud.item_bar.shown_count() and _took_in_hand(GameState.take_in_hand(hud.item_bar.top + slot))


## What is in hand has changed (or not): it is heard, and the bar shows it at once.
func _took_in_hand(changed: bool) -> bool:
	if changed:
		EventBus.sound.emit(&"menu_move")
		_show_bar()
	return changed


## The bar at the bottom: what can be in hand and which of it is. Out of sight while he
## talks and behind the lists.
func _show_bar() -> void:
	hud.item_bar.visible = not (is_talking() or is_in_menu())
	# The entries once (GameState.hand_index() would put them together again).
	var entries: Array[Dictionary] = GameState.hand_entries()
	var in_hand: int = HandBar.index_of(entries, GameState.equipped)
	hud.item_bar.show_hand(entries, in_hand)
	_follow_hand_name(entries[in_hand] if in_hand >= 0 and in_hand < entries.size() else {})


## The name of what is in hand beside the bar (the UI plan's U3): shown when the hand changes
## (the wheel, 1 to 9, a new thing put in hand, the last seed used), its count kept true while it
## shows. Not as the area loads: what he arrives holding is no change.
func _follow_hand_name(entry: Dictionary) -> void:
	var hand: StringName = StringName(str(entry.get("id", "")))
	var names: Dictionary = {}
	var ammo: String = Inventory.ammo_for(entry)
	if not ammo.is_empty():
		names[ammo] = str(DataRegistry.get_item(StringName(ammo)).get("name", ammo))
	var words: String = HandName.words(entry, GameState.item_count, names)
	if not _hand_known:
		_hand_known = true
		_hud_hand = hand
	elif hand != _hud_hand:
		_hud_hand = hand
		hud.show_hand_name(words)
	else:
		hud.update_hand_name(words)


## Picks up what's underfoot, else talks to whoever the hero faces. Returns true if
## something happened.
func interact() -> bool:
	if _busy():
		return false
	var pickup: ItemPickup = pickup_to_take()
	if pickup != null:
		return pick_up(pickup)
	var talkable: Talkable = talkable_in_front()
	if talkable != null:
		return talk_to(talkable)
	var animal: Animal = animal_in_front()
	if animal != null:
		_pet(animal)
		return true
	if use_placed():
		return true
	var usable: Node2D = usable_in_front()
	if usable != null:
		var hay: int = GameState.item_count(&"hay")
		var message: String = usable.call(&"use")
		# Hay put in the silo (the Homestead): he reaches to its door, and a little chaff falls.
		if usable is BuildingSpot and GameState.item_count(&"hay") < hay:
			player.reach()
			Burst.spawn(interactables, GridBody.cell_center(player.front_cell()), &"chaff")
		if not message.is_empty():
			hud.show_message(message)
			# A chest that opened (not one too full to empty): what was in it is held up.
			if usable is Chest and (usable as Chest).opened():
				player.hold_up(ItemIcons.name_for((usable as Chest).item_id))
			# A search that found something (N4): the first of it is held up.
			if usable is Searchable and not (usable as Searchable).last_found.is_empty():
				player.hold_up(ItemIcons.name_for(StringName(str((usable as Searchable).last_found[0]["item"]))))
				(usable as Searchable).last_found = []
			return true
	if _take_up_sprinkler():
		return true
	if _tend_crop():
		return true
	if use_water():
		return true
	if shut_door_in_front() != null:
		_say_shut(shut_door_in_front())
		return true
	return false


## The water the hero faces (N4): ThirstRules.CLEAN at a well (the village's, or his own once
## built), FOUL at any other water (a pond, a stream, the marsh), &"" at none. Lava is no water.
func water_in_front() -> StringName:
	var front: Vector2i = player.front_cell()
	if not is_water_source(front):
		return &""
	return ThirstRules.FOUL if ground_at(front) == "water" else ThirstRules.CLEAN


## What he is asked at the water he faces: nothing where a right click would do nothing new.
func water_prompt() -> String:
	var kind: StringName = water_in_front()
	if kind == ThirstRules.CLEAN:
		return WELL_FLASK_PROMPT if GameState.has_flask() else WELL_PROMPT
	if kind == ThirstRules.FOUL and GameState.has_flask() \
			and GameState.thirst_rules().room(GameState.item_count(GameState.SWEET_WATER), GameState.item_count(GameState.DITCH_WATER)) > 0:
		return DITCH_PROMPT
	return ""


## Interact at water (N4): at a well he drinks his fill and fills the flask; at other water the
## flask takes Ditch Water, to boil at the hearth. Returns whether he faced water.
func use_water() -> bool:
	var kind: StringName = water_in_front()
	if kind == &"":
		return false
	var done: Dictionary = GameState.use_water(kind)
	hud.show_message(str(done["words"]))
	if bool(done["done"]):
		EventBus.sound.emit(&"drink" if kind == ThirstRules.CLEAN else &"fill")
		player.reach()
		Burst.spawn(interactables, GridBody.cell_center(player.front_cell()), &"drops")
	else:
		EventBus.sound.emit(&"nope")
	return true


## The drink key (N4): one Sweet Water from the flask. Not while talking, in a menu or down.
## Returns whether he drank.
func drink() -> bool:
	if _busy():
		return false
	var words: String = GameState.drink()
	var drank: bool = words == ThirstRules.DRANK_WORDS
	EventBus.sound.emit(&"drink" if drank else &"nope")
	hud.show_message(words)
	return drank


## Pets `animal` (the Homestead, phase 4) and shows it (tool polish, D7 and D8): what it had
## ready, taken, is held up over his head; petted with nothing to take, a heart rises over it.
func _pet(animal: Animal) -> void:
	var had: bool = bool(GameState.homestead().animal(animal.index).get("ready", false))
	hud.show_message(GameState.pet_animal(animal.index))
	if had and not bool(GameState.homestead().animal(animal.index).get("ready", false)):
		player.hand_up(ItemIcons.name_for(Herd.gives(animal.kind())))
		return
	player.reach()
	if not had:
		HeartPop.spawn(animal, Vector2(0, float(Animal.HEAD_TOP.get(animal.kind_id, -14)) - 2.0))


## What a right click does with the thing he has set down in the cell he faces (N7):
## Placement.USE_STORE at a chest, USE_BOIL at a fire, &"" at anything else or nothing.
func placed_use_in_front() -> StringName:
	var land: Land = GameState.land_of(area_id) if placed != null else null
	if land == null:
		return &""
	return Placement.use_of(DataRegistry.get_item(land.standing_at(player.front_cell())))


## Uses the thing he has set down in the cell he faces (N7): a chest opens its two lists, kept
## by this map and that cell; a fire opens the hearth's conversation with the plain recipes
## only (it boils water, and cooks no dish). Returns whether there was such a thing.
func use_placed() -> bool:
	match placed_use_in_front():
		Placement.USE_STORE:
			return open_store(GameState.chest_key(area_id, player.front_cell()))
		Placement.USE_BOIL:
			var items: Dictionary = {}
			for item: Dictionary in DataRegistry.entries(&"items"):
				items[str(item["id"])] = item
			return _open_conversation(Cooking.dialogue(Cooking.plain(GameState.known_recipes()), items,
				Cooking.FIRE_ASK_WORDS, Cooking.FIRE_NOTHING_WORDS), "the fire's")
	return false


## The animal the hero faces (the Homestead, phase 4), or null.
func animal_in_front() -> Animal:
	return animals.animal_at(player.front_cell()) if animals != null else null


## The kinds of thing within NEAR_CELLS of the hero that a tip may speak of (Tips' `near`):
## "searchable" while something not yet searched is close by.
func things_near() -> Array[String]:
	var out: Array[String] = []
	var here: Vector2i = player.motor.cell
	for child: Node in interactables.get_children():
		if child is Searchable and not (child as Searchable).is_searched():
			var away: Vector2i = ((child as Searchable).cell() - here).abs()
			if maxi(away.x, away.y) <= NEAR_CELLS:
				out.append("searchable")
				break
	return out


## The door or chest in the cell the hero faces (anything with use() and prompt()), or null.
func usable_in_front() -> Node2D:
	var front: Vector2i = player.front_cell()
	for child: Node in interactables.get_children():
		if child.has_method(&"use") and child.has_method(&"prompt") and child.call(&"covers", front):
			return child as Node2D
	return null


func doors() -> Array[DungeonDoor]:
	var out: Array[DungeonDoor] = []
	for child: Node in interactables.get_children():
		if child is DungeonDoor:
			out.append(child as DungeonDoor)
	return out


## Points the camera at the hero's room (dungeons) and dims the screen briefly when it changed.
func update_room(first: bool = false) -> void:
	var room: Vector2i = RoomGrid.room_of(player.motor.cell, room_size)
	if room == current_room and not first:
		return
	current_room = room
	var rect: Rect2i = RoomGrid.camera_rect(player.motor.cell, room_size, grid.size, GreyboxTiles.TILE_SIZE)
	player.set_camera_bounds(rect)
	if room_size != Vector2i.ZERO:
		if room_mask == null:
			room_mask = RoomMask.new()
			add_child(room_mask)
		room_mask.show_room(Rect2(rect))
	if not first:
		hud.flash(ROOM_FLASH)
		reset_blocks()
		# A set of plates pressed in an order, not yet solved, starts over.
		plate_orders.reset(interactables.get_children().filter(func(child: Node) -> bool: return child is PressurePlate))


## Puts back every push block outside the hero's room (one jammed in a corner is back in place
## on the way back in). Returns how many moved.
func reset_blocks() -> int:
	var going: Array[PushBlock] = []
	for child: Node in interactables.get_children():
		if child is PushBlock and RoomGrid.room_of((child as PushBlock).cell(), room_size) != current_room:
			going.append(child as PushBlock)
	# Every block going back lets go of its cell first, so one standing on another's start (or
	# two on each other's) is no hindrance to it (the review of 2026-11-23).
	for block: PushBlock in going:
		if not block.sunk:
			terrain.set_occupied(block.cell(), false)
	var moved: int = 0
	for block: PushBlock in going:
		if block.reset(terrain):
			moved += 1
		elif not block.sunk:
			terrain.set_occupied(block.cell(), true)
	return moved


## What doors and chests name their flags by: the dungeon, or outside dungeons the area (a
## cracked wall in the countryside).
func flag_scope() -> StringName:
	return dungeon_id if dungeon_id != &"" else area_id


## "Ruin Cellar   Keys: 1   Big key" in a dungeon; just the name elsewhere.
func area_text() -> String:
	if dungeon_id == &"":
		return area_name
	var keys: int = int(GameState.get_flag(DungeonState.keys_flag(dungeon_id), 0))
	var big_key: bool = GameState.get_flag(DungeonState.big_key_flag(dungeon_id)) == true
	return "%s   Keys: %d%s" % [area_name, keys, "   Big key" if big_key else ""]


func pickup_under_player() -> ItemPickup:
	return _find(ItemPickup, player.motor.cell) as ItemPickup


## The villager or sign in the cell the hero faces, or null.
func talkable_in_front() -> Talkable:
	return _find(Talkable, player.front_cell()) as Talkable


func exit_at(cell: Vector2i) -> AreaExit:
	return _find(AreaExit, cell) as AreaExit


func talkables() -> Array[Talkable]:
	var out: Array[Talkable] = []
	for child: Node in interactables.get_children():
		if child is Talkable:
			out.append(child as Talkable)
	return out


## The pickup interact acts on: the one underfoot, unless he has no room for it and someone or
## something is before him. What lies at his feet because his pack was full must not come
## between him and whoever gave it.
func pickup_to_take() -> ItemPickup:
	var pickup: ItemPickup = pickup_under_player()
	if pickup != null and not pickup.has_room() and (talkable_in_front() != null or usable_in_front() != null):
		return null
	return pickup


## Lays what the hero is owed (something given that didn't fit: LeftItems) where he stands, and
## tells him. On his way through a door it waits for where he arrives.
func _lay_down_owed() -> void:
	if _travelling or LeftItems.owed(GameState.flags).is_empty():
		return
	for laid: Dictionary in GameState.lay_down_owed(area_id, _safe_cell if is_in_pit() else player.motor.cell):
		hud.show_notice(LeftItems.words(str(DataRegistry.get_item(laid["item"]).get("name", laid["item"])), int(laid["count"])))
	_show_left_items()


## What lies on the ground here and is kept nowhere yet (an ItemDrop: a rock's ore, what debris
## or a monster left) is kept in the flags as a LeftItem in its cell, so that leaving the area or
## saving never loses it (the review of 2026-11-23: a full pack used to lose it on leaving, and
## on the homestead the rock or debris that left it never comes back). Called on every way out
## and before every save. Returns how many were kept.
func keep_what_lies() -> int:
	var kept: int = 0
	for child: Node in interactables.get_children():
		var drop: ItemDrop = child as ItemDrop
		if drop == null or drop.taken or drop.count <= 0 or drop.is_queued_for_deletion():
			continue
		var cell: Vector2i = PlayerMotor.cell_of(drop.position + Vector2(0.5, 0.5))
		var flag: StringName = LeftItems.lying_flag(area_id, cell, drop.item_id)
		GameState.set_flag(flag, LeftItems.count_of(GameState.get_flag(flag, 0)) + drop.count)
		drop.taken = true
		drop.queue_free()
		kept += 1
	if kept > 0 and not _travelling:
		_show_left_items()
	return kept


## A LeftItem for everything that lies in this area by the flags: made if there is none yet,
## and told how many it is now.
func _show_left_items() -> void:
	for lying: Dictionary in LeftItems.lying_in(GameState.flags, area_id):
		var item: LeftItem = interactables.get_node_or_null(NodePath(_left_item_name(lying["flag"]))) as LeftItem
		if item == null:
			item = LeftItem.new()
			item.name = _left_item_name(lying["flag"])
			item.item_id = lying["item"]
			item.taken_flag = lying["flag"]
			item.position = Vector2(lying["cell"] as Vector2i) * GreyboxTiles.TILE_SIZE
			interactables.add_child(item)
		item.count = int(lying["count"])
		item.queue_redraw()


## A node name for the LeftItem of `flag` (a flag's name has slashes and commas; a node's can't).
static func _left_item_name(flag: StringName) -> String:
	return "Left_" + String(flag).validate_node_name().replace(",", "_")


func pick_up(pickup: ItemPickup) -> bool:
	# A full pack: it is left where it lies, and he is told why.
	if not pickup.taken() and not pickup.has_room():
		EventBus.sound.emit(&"nope")
		hud.show_message(NO_ROOM_FOR_WORDS % pickup.item_name())
		return true
	if not pickup.take():
		return false
	var words: String = str(DataRegistry.get_item(pickup.item_id).get("taken_words", ""))
	hud.show_message(words if not words.is_empty() else "You pick up the %s." % pickup.item_name())
	player.hold_up(ItemIcons.name_for(pickup.item_id))
	return true


## Opens `talkable`'s conversation in the dialogue box; the hero stands still until it ends.
## A villager is greeted (the first talk of a day is worth a little friendship), and where the
## conversation begins it gains the answer that gives them a gift, if there is one to give
## and none was given today (P4c).
func talk_to(talkable: Talkable) -> bool:
	# The workbench and the chest have lists of their own, not words.
	if talkable is Furnishing and (talkable as Furnishing).opens() == Furnishing.CRAFT:
		return open_craft()
	if talkable is Furnishing and (talkable as Furnishing).opens() == Furnishing.STORE:
		return open_store((talkable as Furnishing).keeps)
	var data: Dictionary = talkable.dialogue()
	if talkable is Villager:
		(talkable as Villager).face_toward(player.motor.cell)
	var villager: Dictionary = villager_of(talkable)
	if not villager.is_empty() and not data.is_empty():
		var who: StringName = StringName(str(villager["id"]))
		GameState.greet(who)
		if GameState.can_give(who) and not GameState.gifts_held().is_empty():
			data = Friendship.with_gift_answer(data, str(DialogueRunner.new(data, GameState).opening()), String(who))
	return _open_conversation(data, "%s's" % talkable.name)


## The villager `talkable` is (a data entry: the one whose conversation it has), or {} for a
## sign, the bed, the hearth, or anyone the data doesn't name.
func villager_of(talkable: Talkable) -> Dictionary:
	if not (talkable is Villager):
		return {}
	return Friendship.villager_of(DataRegistry.entries(&"villagers"), String(talkable.dialogue_id))


## Opens conversation `dialogue_id` (data/dialogue) in the dialogue box; the hero stands still
## until it ends. Returns false if there's no such conversation.
func open_dialogue(dialogue_id: StringName) -> bool:
	return _open_conversation(DataRegistry.get_dialogue(dialogue_id), "'%s' in data/dialogue" % dialogue_id)


## Opens the conversation `data` (in the shape of data/dialogue: a villager's from a file, the
## hearth's built from the recipes). `what` names it if it is empty.
func _open_conversation(data: Dictionary, what: String) -> bool:
	if data.is_empty():
		push_warning("%s: no dialogue: %s." % [area_id, what])
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.dialogue.open(DialogueRunner.new(data, GameState))
	return true


## Pauses the game behind the pause menu (Esc / Start). Returns whether it opened.
func open_pause_menu() -> bool:
	if _busy():
		return false
	hud.set_prompt("")
	hud.pause_menu.open(pause_status())
	return true


func is_paused() -> bool:
	return hud.pause_menu.is_open()


## The pause menu's summary: hearts and heart pieces, his skills' levels, keys in a dungeon,
## and the play time.
func pause_status() -> String:
	var lines: PackedStringArray = ["Hearts %d   Heart pieces %d of %d" % [GameState.hearts_max, GameState.heart_pieces, GameState.PIECES_PER_HEART]]
	lines.append_array(GameState.skills().lines(GameState.skill_points))
	if dungeon_id != &"":
		var keys: int = int(GameState.get_flag(DungeonState.keys_flag(dungeon_id), 0))
		var big_key: bool = GameState.get_flag(DungeonState.big_key_flag(dungeon_id)) == true
		lines.append("%s   Small keys %d%s" % [area_name, keys, "   Big key" if big_key else ""])
	else:
		lines.append(area_name)
	lines.append("Time played %s" % GameState.format_play_time(GameState.play_time))
	return "\n".join(lines)


func is_talking() -> bool:
	return hud.dialogue.is_open()


## Uses the item on the item button: the bow shoots an arrow the way the hero faces (one ammo,
## and the hero stands still for its cooldown); bombs are set down at the hero's feet. Says so
## and does nothing with nothing equipped or no ammo left. Returns whether it was used.
func use_item() -> bool:
	if _busy() or not player.controls_enabled or player.is_blocking():
		return false
	var item: Dictionary = DataRegistry.get_item(GameState.equipped)
	if item.is_empty():
		EventBus.sound.emit(&"nope")
		hud.show_message("Nothing on the item button yet.")
		return false
	if not ToolUse.kind_of(item).is_empty():
		return _use_tool(item)
	var ammo: String = Inventory.ammo_for(item)
	if not ammo.is_empty() and GameState.item_count(StringName(ammo)) <= 0:
		EventBus.sound.emit(&"nope")
		hud.show_message("Out of %s." % str(DataRegistry.get_item(StringName(ammo)).get("name", ammo)).to_lower())
		return false
	match str(item.get("type", "")):
		"weapon_ranged":
			return _shoot(item, StringName(ammo))
		"bomb":
			return _set_bomb(item)
		Inventory.MELEE_TYPE:
			# A scavenged blade on the item button (N9) is swung, as the sword is.
			return player.swing()
	return false


## Uses what the hero has in hand (the left mouse button; GDD §5): the lit slot of the bar at
## the bottom of the screen. That is his sword, unless something on the item button comes first. A weapon there (the bow, bombs) is used, until it has
## nothing left to shoot or set down: then the click is the sword's again, so running out is
## no dead end. A farm tool or a seed is used when he faces what it is for (his plot, or
## water), and anywhere else he swings his sword, so a hoe in hand doesn't leave him unarmed.
## With no sword, what is on the button says why it does nothing. The sword and the item keep
## their own buttons too. Returns whether anything was done.
func use_hand() -> bool:
	if _busy() or not player.controls_enabled:
		return false
	var item: Dictionary = DataRegistry.get_item(GameState.equipped)
	if item.is_empty():
		return player.swing()
	var armed: bool = not PlayerController.blade().is_empty()
	if ToolUse.kind_of(item).is_empty():
		return player.swing() if armed and GameState.is_out_of_ammo(GameState.equipped) else use_item()
	if faces_work(item) or not armed:
		return use_item()
	return player.swing()


## Whether the hero faces what the tool or seed `item` is for: a rock for the pickaxe, wood
## for the axe, ground that can be dug for the shovel, his plot or water for the rest.
func faces_work(item: Dictionary) -> bool:
	if ToolUse.kind_of(item) == ToolUse.PICK:
		return rock_in_front() != null
	if ToolUse.kind_of(item) == ToolUse.CHOP:
		return wood_in_front() != null
	if ToolUse.kind_of(item) == ToolUse.DIG:
		return dig_use(player.front_cell())["does"] == Digging.DIG
	return faces_farm_work()


## Whether the hero faces something a farm tool or a seed is for: a cell of his plot, or water.
func faces_farm_work() -> bool:
	var front: Vector2i = player.front_cell()
	return (plot != null and plot.covers(front)) or is_water_source(front)


## Opens the Tab menu: on Food (what he carries that can be eaten, with what each gives), or on
## Pack (everything he carries, where a stack can be dropped) when he has no food, so it always opens. What
## goes in hand is chosen on the bar (the wheel, the keys 1 to 9), not here. Returns whether
## it opened.
func open_item_menu() -> bool:
	if _busy() or not player.controls_enabled:
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.item_menu.open(ItemMenu.first_list())
	_show_bar()
	return true


func is_in_menu() -> bool:
	return hud.item_menu.is_open() or hud.shop_menu.is_open() or hud.gift_menu.is_open() or hud.craft_menu.is_open() \
		or hud.store_menu.is_open() or is_building()


## Whether build mode is open (the Homestead): a screen like the lists above.
func is_building() -> bool:
	return build != null and build.is_open()


## Opens build mode (B; the Homestead, phase 2): on his own land and, since N7, on a map with a
## zone, and only when he is free to act. He stands still while it is open, and the clock with
## him. Anywhere else he is told why not. Returns whether anything came of the key.
func open_build() -> bool:
	if _busy() or not player.controls_enabled:
		return false
	if build == null:
		EventBus.sound.emit(&"nope")
		hud.show_message(Placement.NOT_LAND_WORDS)
		return true
	player.controls_enabled = false
	hud.set_prompt("")
	build.open()
	return true


## On the hero's land, and since N7 on a map with a zone: what he has set down there is shown,
## lying and standing, and build mode is ready; on his own land his buildings too. (Any other
## area has none of them.)
func _add_building() -> void:
	if not GameState.has_land(area_id) or (zone.is_empty() and not GameState.homestead_rules().is_land(area_id)):
		return
	_clear_grass_under_things()
	placed = PlacedThings.new()
	add_child(placed)
	# Just over the ground and its shading, under everyone who walks on it.
	move_child(placed, _shading.get_index() + 1)
	placed.setup(self)
	if GameState.homestead_rules().is_land(area_id):
		buildings = PlacedBuildings.new()
		add_child(buildings)
		# Over what lies on the ground (a path under a building is covered), under everyone.
		move_child(buildings, placed.get_index() + 1)
		buildings.setup(self)
	_step_out_of_what_is_built()
	build = BuildMode.new()
	add_child(build)
	# Before the HUD, so the ghost is drawn under it.
	move_child(build, hud.get_index())
	build.setup(self)
	build.closed.connect(_on_item_menu_closed)


## On a map with a zone (N6): the earth he has dug there is drawn, just over the ground and its
## shading, under everyone who walks on it. (Any other area has none.)
func _add_dug_earth() -> void:
	if zone.is_empty() or not GameState.zone_rules().has_zone(area_id):
		return
	dug = DugEarth.new()
	dug.name = "DugEarth"
	add_child(dug)
	move_child(dug, _shading.get_index() + 1)
	dug.setup(self)


## The shadows of the grass, the pots, the overgrowth and the rocks, drawn together by one node
## (ShadowBatch, the polish plan's B2). It is the last of the area's children, at y 0: after all
## that lies on the ground, before all that stands below the first row.
func _add_shadow_batch() -> void:
	shadow_batch = ShadowBatch.new()
	add_child(shadow_batch)
	var things: Array[Node2D] = []
	for child: Node in interactables.get_children():
		if child is Breakable or child is Rock:
			things.append(child as Node2D)
	shadow_batch.carry(things)


## The animals of his land (the Homestead, phase 4): on the land, those out in their pastures; in
## the room of a building that has animals, those at home there. (Anywhere else, none.)
func _add_animals() -> void:
	var building: StringName = &""
	if not GameState.homestead_rules().is_land(area_id):
		for id: StringName in DataRegistry.ids(&"buildings"):
			if Buildings.room_of(DataRegistry.get_building(id)) == area_id and Buildings.animals_of(DataRegistry.get_building(id), true) > 0:
				building = id
		if building == &"":
			return
	animals = PlacedAnimals.new()
	add_child(animals)
	animals.setup(self, building)


## The meadow's tall grass doesn't grow where something is set down or a building stands (the
## Homestead, phase 3; a save from phase 2 may have something on a tuft's cell): such a tuft is
## taken away as the land loads, its cell left to what stands there. Taken up again, the tuft
## is back on the next visit. Since N7 the same holds on a map with a zone for everything that
## comes back (a branch, a stump, old timber, grass, a pot): it never comes back onto what he
## built, and is there again on the first visit after the cell is free.
func _clear_grass_under_things() -> void:
	var home: Land = GameState.land_of(area_id)
	for child: Node in interactables.get_children():
		if not (child is Breakable and not (child as Breakable).is_for_good()):
			continue
		var cell: Vector2i = (child as Breakable).cell()
		if home.lying_at(cell) != &"" or home.standing_at(cell) != &"" or GameState.building_covering(area_id, cell) != &"":
			terrain.set_occupied(cell, false)
			child.free()


## A last lock (N7): build mode never stands a thing where he is, but should the area load with
## something built in his cell (a save from elsewhere), he is put on the nearest cell he can
## stand on. Returns whether he was moved.
func _step_out_of_what_is_built() -> bool:
	var here: Vector2i = player.motor.cell
	if not terrain.is_occupied(here) or placed == null or not placed.blocks_at(here):
		return false
	var seen: Dictionary[Vector2i, bool] = {here: true}
	var queue: Array[Vector2i] = [here]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if at != here and not grid.is_solid(at) and not terrain.is_occupied(at) and not terrain.is_pit(at) and not grid.is_ramp(at):
			player.motor.place(at)
			player.sync_from_motor()
			_entrance_cell = at
			_safe_cell = at
			return true
		for way: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
			var next: Vector2i = at + way
			if grid.in_bounds(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return false


## A morning came while he is here: what it finished on his land is said.
func _on_day_started_news(_day: int) -> void:
	_tell_morning_news()


## Says what the morning finished on his land (GameState.morning_news), once, with the
## building's sound: here, or in the next area if he is on his way.
func _tell_morning_news() -> void:
	if _travelling or GameState.morning_news.is_empty():
		return
	EventBus.sound.emit(&"built")
	for line: String in GameState.morning_news:
		hud.show_notice(line)
	GameState.morning_news.clear()


## Opens the storage chest's two lists (crafting, GDD §14). The hero stands still while they
## are open, and the clock with him. Returns whether they opened.
func open_store(chest: StringName = &"") -> bool:
	if _busy():
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.store_menu.open(chest)
	return true


## Opens the workbench's list (crafting, GDD §14). The hero stands still while it is open, and
## the clock with him. Returns whether it opened.
func open_craft() -> bool:
	if _busy():
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.craft_menu.open()
	return true


## Opens a shop's buy-and-sell list on `mode` (Shop.BUY or Shop.SELL; GDD §9). The hero stands
## still while it is open, and the clock with him. Returns whether it opened.
func open_shop(shop_id: StringName, mode: StringName) -> bool:
	var shop: Dictionary = DataRegistry.get_shop(shop_id)
	if shop.is_empty() or _busy():
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.shop_menu.open(shop, mode)
	return true


func _on_shop_requested(shop_id: StringName, mode: StringName) -> void:
	_shop_due = {"shop": shop_id, "mode": mode}


## Opens the list of what the hero can give `villager_id` (P4c, GDD §10). He stands still while
## it is open, and the clock with him. Returns whether it opened.
func open_gifts(villager_id: StringName) -> bool:
	var villager: Dictionary = DataRegistry.get_villager(villager_id)
	if villager.is_empty() or _busy():
		return false
	player.controls_enabled = false
	hud.set_prompt("")
	hud.gift_menu.open(villager)
	return true


func _on_gift_requested(villager_id: StringName) -> void:
	_gift_due = villager_id


## A gift was given: the villager says their words, and their own for one given when the
## friendship was `full` already.
func _on_gift_given(villager_id: StringName, _item_id: StringName, liked: bool, full: bool) -> void:
	EventBus.sound.emit(&"item_get" if liked else &"menu_select")
	hud.show_message(Friendship.thanks(DataRegistry.get_villager(villager_id), liked, full))


## A friendship reached another mark: it is said at the top of the screen, with a chime.
func _on_friend_mark_gained(villager_id: StringName, marks: int) -> void:
	EventBus.sound.emit(&"friend")
	hud.show_notice(GameState.friendship().mark_words(str(DataRegistry.get_villager(villager_id).get("name", villager_id)), marks))


## Draws the bow the way the hero faces (attacks-shield-bow plan, step D): he stands still for
## the bow's cooldown, and the arrow leaves at the loose, its draw into the shot (BowShot). The
## arrow and the energy are spent at the loose; a hit before it spoils the shot.
func _shoot(bow: Dictionary, ammo: StringName) -> bool:
	var stats: Dictionary = bow.get("stats", {})
	var direction: Vector2i = player.facing_direction()
	if not player.motor.attack(direction, BowShot.time_of(stats), BowShot.loose_at(stats), BowShot.KIND):
		return false
	_blow_waits = true
	# Which bow is in his paws, for its picture over him (BowOverlay: N9).
	player.shot_with = StringName(str(bow.get("id", "")))
	at_the_blow(func() -> void: _loose(stats, ammo, direction))
	player.sync_from_motor()
	return true


## The bow is loosed: an arrow, the way he faced as he drew, unless the shot was cut short
## before it (the stroke ended early: a hit) or there is no arrow left.
func _loose(stats: Dictionary, ammo: StringName, direction: Vector2i) -> void:
	var shot: PlayerAttackState = player.motor.state as PlayerAttackState
	if not player.motor.is_attacking() or shot == null or shot.progress() < shot.blow:
		return
	if GameState.item_count(ammo) <= 0:
		return
	GameState.spend_energy(GameState.energy_cost(EnergyRules.SHOT))
	GameState.add_item(ammo, -1)
	EventBus.sound.emit(&"arrow")
	var arrow: Arrow = Arrow.new()
	arrow.setup(terrain, Vector2(direction), int(stats.get("damage", 2)), float(stats.get("speed", 180.0)),
		&"hero", float(stats.get("knockback", 20.0)))
	arrow.ammo = ammo
	arrow.position = player.motor.position + Vector2(direction) * 8.0
	interactables.add_child(arrow)
	last_projectile = arrow


## Works the cell the hero faces with what is on the item button (P3, GDD §7): the hoe tills,
## the can waters (or fills at the well or the pond), a seed is planted. ToolUse decides what
## happens; a use that does nothing says why and costs nothing. The hero stands still for the
## tool's time, as for the bow.
func _use_tool(item: Dictionary) -> bool:
	if ToolUse.kind_of(item) == ToolUse.PICK:
		return _swing_pick(item)
	if ToolUse.kind_of(item) == ToolUse.CHOP:
		return _swing_axe(item)
	if ToolUse.kind_of(item) == ToolUse.DIG:
		return _dig(item)
	var front: Vector2i = player.front_cell()
	var holds: Dictionary = DataRegistry.get_item(StringName(Inventory.ammo_for(item)))
	var held: StringName = StringName(str(holds.get("id", "")))
	var growing: bool = plot != null and plot.covers(front) and GameState.farm().has_crop(plot.plot_cell(front))
	var sprinkler: bool = plot != null and plot.covers(front) and GameState.farm().has_sprinkler(plot.plot_cell(front))
	# A cell of the field with something standing on it (the Homestead's overgrowth) is cleared first.
	var blocked: bool = plot != null and plot.covers(front) and debris_at(front) != null
	var use: Dictionary = ToolUse.decide(ToolUse.kind_of(item), plot.soil_at(front) if plot != null else &"",
		is_water_source(front), GameState.item_count(held), Inventory.capacity(holds) if not holds.is_empty() else 0, growing, sprinkler, blocked)
	if use["does"] == ToolUse.NOTHING:
		EventBus.sound.emit(&"nope")
		hud.show_message(str(use["says"]))
		return false
	if not player.motor.attack(player.facing_direction(), ToolUse.time_of(item), ToolStroke.BLOW):
		return false
	_blow_waits = true
	match use["does"]:
		ToolUse.TILL:
			# Paid before the cell is tilled: the stroke that raises his farming costs the old price.
			GameState.spend_energy(GameState.energy_cost(EnergyRules.HOE))
			# A better hoe tills the cells beyond it in the same stroke, for the same energy. The
			# soil shows tilled when the hoe comes down (D4).
			var tilled: Array[Vector2i] = _cells_worked(item, front, ToolUse.TILL)
			plot.hold(tilled)
			for cell: Vector2i in tilled:
				GameState.till_soil(plot.plot_cell(cell))
			at_the_blow(func() -> void:
				plot.let_go()
				for cell: Vector2i in tilled:
					Burst.spawn(interactables, GridBody.cell_center(cell), &"clods")
				EventBus.sound.emit(&"hoe"))
		ToolUse.WATER:
			# A better can waters the cells beyond it with the same pour, for the same energy.
			var watered: Array[Vector2i] = _cells_worked(item, front, ToolUse.WATER)
			plot.hold(watered)
			for cell: Vector2i in watered:
				GameState.water_soil(plot.plot_cell(cell))
			GameState.add_item(held, -1)
			GameState.spend_energy(GameState.energy_cost(EnergyRules.WATER))
			at_the_blow(func() -> void:
				plot.let_go()
				_pour_onto(watered[0])
				for cell: Vector2i in watered:
					Burst.spawn(interactables, GridBody.cell_center(cell), &"splash")
				EventBus.sound.emit(&"pour"))
		ToolUse.FILL:
			GameState.add_item(held, Inventory.room_for(GameState.item_count(held), holds))
			hud.show_message(CAN_FILLED_WORDS)
			at_the_blow(func() -> void:
				Ripple.spawn(interactables, GridBody.cell_center(front))
				Burst.spawn(interactables, GridBody.cell_center(front), &"splash", 0.8)
				EventBus.sound.emit(&"fill"))
		ToolUse.PLANT:
			plot.hold([front])
			GameState.plant_crop(plot.plot_cell(front), StringName(Crops.crop_of_seed(item)))
			GameState.add_item(held, -1)
			at_the_blow(func() -> void:
				plot.let_go()
				Burst.spawn(interactables, GridBody.cell_center(front) + Vector2(0, -10), &"seeds")
				EventBus.sound.emit(&"plant"))
		ToolUse.PLACE:
			plot.hold([front])
			GameState.place_sprinkler(plot.plot_cell(front))
			GameState.add_item(held, -1)
			at_the_blow(func() -> void:
				plot.let_go()
				Burst.spawn(interactables, GridBody.cell_center(front), &"dust", 0.6)
				EventBus.sound.emit(&"plant"))
	_show_stroke(item, ToolStroke.of_use(use["does"]), Vector2(front) * GridBody.TILE)
	player.sync_from_motor()
	return true


## What `cell` is to the shovel (N6): Digging.SOLID for what is no ground to stand on (water, a
## wall, a ledge, stairs, off the map) and for a cell something fills that can't be cleared (a
## sign, a chest, a heap, a person); Digging.ROAD for a road or a path; else Digging.GROUND.
func dig_ground(cell: Vector2i) -> StringName:
	if not grid.in_bounds(cell) or grid.is_solid(cell) or grid.is_ramp(cell) or terrain.is_pit(cell):
		return Digging.SOLID
	if terrain.is_occupied(cell) and not _clearable_at(cell):
		return Digging.SOLID
	if height_layer.get_cell_atlas_coords(cell).y == GreyboxTiles.ROW_PATH:
		return Digging.ROAD
	return Digging.GROUND


## What a use of the shovel on `cell` would do (Digging.decide): { "does", "says" }.
func dig_use(cell: Vector2i) -> Dictionary:
	return Digging.decide(_clearable_at(cell) or _built_at(cell), not zone.is_empty(), dig_ground(cell), zone.has(cell), GameState.is_dug(area_id, cell))


## Whether something he has set down lies or stands in `cell` (N7): the ground under it isn't
## dug until it is taken up.
func _built_at(cell: Vector2i) -> bool:
	var land: Land = GameState.land_of(area_id)
	return land != null and (land.lying_at(cell) != &"" or land.standing_at(cell) != &"")


## Whether something that a blow clears stands whole in `cell`: a breakable or a rock.
func _clearable_at(cell: Vector2i) -> bool:
	for child: Node in interactables.get_children():
		if child is Rock and not (child as Rock).broken and (child as Rock).cell() == cell:
			return true
		if child is Breakable and (child as Breakable).occupies() and (child as Breakable).cell() == cell:
			return true
	return false


## Digs with the shovel on the item button (the wasteland pivot, N6): the top comes off the cell
## the hero faces, if it is a cell of this map's zone with nothing on it. It is dug for good
## (GameState.dig), stays flat ground, and can't be dug again. A use costs energy; what the
## cell gives (GameState.dig_find: the same in this save whenever it is dug) lies there as an
## ItemDrop, to be walked onto, so a full pack loses nothing. Says why and costs nothing where
## it can't be done. No skill rises. Returns whether he dug.
func _dig(item: Dictionary) -> bool:
	var front: Vector2i = player.front_cell()
	var use: Dictionary = dig_use(front)
	if use["does"] == Digging.NOTHING:
		EventBus.sound.emit(&"nope")
		hud.show_message(str(use["says"]))
		return false
	if not player.motor.attack(player.facing_direction(), ToolUse.time_of(item), ToolStroke.BLOW):
		return false
	_blow_waits = true
	GameState.spend_energy(GameState.energy_cost(EnergyRules.DIG))
	# Dug now, shown when the shovel comes down.
	if dug != null:
		dug.hold(front)
	GameState.dig(area_id, front)
	var found: Dictionary = GameState.dig_find(area_id, front)
	if not found.is_empty():
		_leave_lying(StringName(str(found["item"])), int(found["count"]), Vector2(front) * GridBody.TILE)
		hud.show_message(Digging.FOUND_WORDS % GameState.found_words([found]))
	at_the_blow(func() -> void:
		if dug != null:
			dug.let_go()
		Burst.spawn(interactables, GridBody.cell_center(front), &"clods")
		EventBus.sound.emit(&"hoe"))
	_show_stroke(item, ToolStroke.HOE, Vector2(front) * GridBody.TILE)
	player.sync_from_motor()
	return true


## Runs `then` at the blow of the stroke under way (tool polish, D3), or now if no stroke waits
## for one: a sound, an effect, the new look of what was worked. For show only.
func at_the_blow(then: Callable) -> void:
	if _blow_waits:
		_at_blow.append(then)
	else:
		then.call()


## The blow has come (or the stroke ended before it): what waited for it, in order.
func _on_struck() -> void:
	_blow_waits = false
	var waiting: Array[Callable] = _at_blow
	_at_blow = []
	for then: Callable in waiting:
		then.call()


## Keeps `node` out of sight until the blow (what a rock or wood left).
func _hide_until_the_blow(node: Node2D) -> void:
	if not _blow_waits:
		return
	node.visible = false
	_at_blow.append(func() -> void:
		if is_instance_valid(node):
			node.visible = true)


## Water from the spout onto `cell` (the first one worked), as the hero holds the can: from the
## side and the front. From behind it is hidden by him, and only the splash shows.
func _pour_onto(cell: Vector2i) -> void:
	var facing: Vector2i = player.facing_direction()
	if facing == Vector2i.UP:
		return
	var spout: Vector2 = player.position + (Vector2(0, -4) if facing == Vector2i.DOWN else Vector2(17 * facing.x, -12))
	Pour.spawn(interactables, spout, GridBody.cell_center(cell))


## Shows the stroke of `item` that has just begun (for show only): the hero works it with the
## tool in his hands, in the stroke's poses. A tool with no picture in his hands floats over the
## cell (`at`, its corner) as before; a seed is sown by hand.
func _show_stroke(item: Dictionary, kind: StringName, at: Vector2) -> void:
	var item_id: StringName = StringName(str(item.get("id", "")))
	player.work(item_id, kind)
	if not HeldTools.has_item(item_id) and kind != ToolStroke.SOW:
		ToolFlash.spawn(interactables, at, ItemIcons.name_for(item_id), ToolUse.time_of(item))


## The cells one use of the hoe or the can `item` works for `what` (ToolUse.TILL or WATER):
## the cell he faces, which ToolUse has already said yes to, and of the cells beyond it within
## the tool's reach, those of the plot that it can be done to as well.
func _cells_worked(item: Dictionary, front: Vector2i, what: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = [front]
	var cells: Array[Vector2i] = ToolUse.line(front, player.facing_direction(), ToolUse.reach(item))
	for index: int in range(1, cells.size()):
		var cell: Vector2i = cells[index]
		# What stands on a cell beyond (the Homestead's overgrowth) is passed over, not worked.
		if plot == null or not plot.covers(cell) or debris_at(cell) != null:
			continue
		var growing: bool = GameState.farm().has_crop(plot.plot_cell(cell))
		if ToolUse.decide(ToolUse.kind_of(item), plot.soil_at(cell), false, 1, 1, growing)["does"] == what:
			out.append(cell)
	return out


## The plot's own cell of the sprinkler the hero faces, or Vector2i(-1, -1) if he faces none.
func sprinkler_in_front() -> Vector2i:
	var front: Vector2i = player.front_cell()
	if plot == null or not plot.covers(front) or not GameState.farm().has_sprinkler(plot.plot_cell(front)):
		return Vector2i(-1, -1)
	return plot.plot_cell(front)


## Takes up the sprinkler the hero faces and puts it in his pack (if there is room for it).
## Returns whether he faced one.
func _take_up_sprinkler() -> bool:
	var cell: Vector2i = sprinkler_in_front()
	if cell == Vector2i(-1, -1):
		return false
	if not GameState.has_room_for(SPRINKLER_ITEM):
		EventBus.sound.emit(&"nope")
		hud.show_message(NO_ROOM_WORDS % "sprinklers")
		return true
	GameState.take_sprinkler(cell)
	GameState.add_item(SPRINKLER_ITEM, 1)
	EventBus.sound.emit(&"item_get")
	return true


## The crop in the plot cell the hero faces that his hands can do something with: a ripe one
## to pick, a withered one to clear. { "cell": the plot's own cell, "name": the crop's name,
## "phase": Farm.RIPE or Farm.WITHERED }, or {} if there is none.
func crop_in_front() -> Dictionary:
	var front: Vector2i = player.front_cell()
	if plot == null or not plot.covers(front):
		return {}
	var cell: Vector2i = plot.plot_cell(front)
	var phase: StringName = GameState.crop_phase(cell)
	if phase != Farm.RIPE and phase != Farm.WITHERED:
		return {}
	var crop: Dictionary = DataRegistry.get_crop(StringName(GameState.farm().crop_at(cell)))
	return {"cell": cell, "name": str(crop.get("name", GameState.farm().crop_at(cell))), "phase": phase}


## "Pick the Turnip" or "Clear the withered Turnip" for the crop the hero faces, or "".
func crop_prompt() -> String:
	var crop: Dictionary = crop_in_front()
	if crop.is_empty():
		return ""
	return (PICK_PROMPT if crop["phase"] == Farm.RIPE else CLEAR_PROMPT) % crop["name"]


## Picks the ripe crop the hero faces into his pack, or clears a withered one away (GDD §7).
## Neither costs energy. Returns whether there was a crop to tend.
func _tend_crop() -> bool:
	var crop: Dictionary = crop_in_front()
	if crop.is_empty():
		return false
	var front: Vector2i = player.front_cell()
	if crop["phase"] == Farm.WITHERED:
		player.reach()
		GameState.clear_crop(crop["cell"])
		EventBus.sound.emit(&"plant")
		Burst.spawn(interactables, GridBody.cell_center(front), &"dust", 0.6)
		hud.show_message(CLEARED_WORDS % str(crop["name"]).to_lower())
		return true
	var given: Dictionary = GameState.harvest(crop["cell"])
	if given.is_empty():
		EventBus.sound.emit(&"nope")
		hud.show_message(NO_ROOM_WORDS % str(crop["name"]).to_lower())
		return true
	EventBus.sound.emit(&"harvest")
	Burst.spawn(interactables, GridBody.cell_center(front), &"leaves")
	# He pulls it up and holds it up (tool polish, D7).
	player.hand_up(ItemIcons.name_for(StringName(str(given["item"]))))
	var item_name: String = str(DataRegistry.get_item(StringName(str(given["item"]))).get("name", given["item"]))
	hud.show_message(PICKED_WORDS % (item_name if int(given["count"]) == 1 else "%s x%d" % [item_name, int(given["count"])]))
	return true


## Whether the watering can fills at `cell`: open water (the pond, a stream), the well, or (the
## Homestead) a Well he has built.
func is_water_source(cell: Vector2i) -> bool:
	if ground_at(cell) == "water":
		return true
	if buildings != null and buildings.fills_can_at(cell):
		return true
	var decor: TileMapLayer = get_node_or_null(^"Decor") as TileMapLayer
	if decor == null or decor.get_cell_source_id(cell) == -1:
		return false
	for kind: String in WELL_KINDS:
		if decor.get_cell_atlas_coords(cell) == GreyboxTiles.coords(kind):
			return true
	return false


func _set_bomb(item: Dictionary) -> bool:
	if player.motor.state_name != PlayerMotor.GROUND:
		return false
	GameState.add_item(StringName(str(item["id"])), -1)
	EventBus.sound.emit(&"bomb_set")
	var bomb: Bomb = Bomb.new()
	bomb.setup(item.get("stats", {}))
	bomb.position = player.motor.position
	interactables.add_child(bomb)
	last_projectile = bomb
	return true


## Talking, in the item menu, going through a door or down: no interacting or items.
func _busy() -> bool:
	return _travelling or _dying or _collapsing or is_in_pit() or is_talking() or is_in_menu() or is_paused()


## The lights in this area (LightRules lights): the hero's own, and every torch burning in the
## room on screen (light doesn't pass a dungeon's walls).
func lights() -> Array:
	var out: Array = [LightRules.light(player.position + Vector2(0, -8), hero_light_radius())]
	var room: Vector2i = RoomGrid.room_of(player.motor.cell, room_size)
	for child: Node in interactables.get_children():
		if child is Torch and (child as Torch).is_lit() and RoomGrid.room_of((child as Torch).cell(), room_size) == room:
			out.append((child as Torch).light_source())
	return out


## How far the hero's light reaches: the widest lantern carried, else a dim glow.
func hero_light_radius() -> float:
	return Inventory.light_radius(GameState.inventory, held_items(), DIM_RADIUS)


## The data of each thing he carries, in the pack's order: only those, not every item there is
## (asked many times a frame in the dark, 2026-11-25).
static func held_items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for stack: Dictionary in GameState.inventory:
		var item: Dictionary = DataRegistry.get_item(StringName(str(stack.get("id", ""))))
		if not item.is_empty():
			out.append(item)
	return out


## How lit `cell` is right now, 0 to 1 (always 1 in an area that isn't dark).
func brightness_at(cell: Vector2i) -> float:
	return LightRules.brightness(GridBody.cell_center(cell), lights()) if dark else 1.0


## Whether the day's clock runs here and now (GDD §6): not in a dungeon, where there is no
## day (but it does run underground, in the mine: a day's work there is a day gone); not in a
## conversation or the item menu; not while the hero is down or in a pit. (Behind the pause
## menu nothing runs at all.)
func clock_runs() -> bool:
	return (ambience != Ambience.DUNGEON or underground) and not (is_talking() or is_in_menu() or _dying or _collapsing or is_in_pit())


## The day ran out (02:00): he passes out, which costs what collapsing costs (GDD §6), and
## wakes by his bed.
func end_the_day() -> void:
	_wake_at_home(WOKE_LATE_WORDS)


## Out of energy (GDD §5): the hero drops where he stands, can't be hurt, and after
## COLLAPSE_TIME wakes at home. It can happen anywhere, a dungeon too.
func collapse() -> void:
	if _collapsing or _travelling:
		return
	_collapsing = true
	_collapse_left = COLLAPSE_TIME
	EventBus.sound.emit(&"collapse")
	player.controls_enabled = false
	player.hurt_box.enabled = false
	player.lie_down()
	hud.set_prompt("")
	hud.show_message(SPENT_WORDS)


func is_collapsing() -> bool:
	return _collapsing


## The next day begins with the hero by his bed: half his energy, some of his coins gone
## (GameState.collapse), his hearts as they were, and the game saved. The home area says
## `words` as it loads.
func _wake_at_home(words: String) -> void:
	if _travelling:
		return
	keep_what_lies()
	_travelling = true
	player.controls_enabled = false
	var lost: int = GameState.collapse()
	GameState.arrival_notice = words + (COINS_LOST_WORDS % lost if lost > 0 else "")
	GameState.go_to(WorldPaths.HOME_AREA, WorldPaths.HOME_BED)
	SaveSystem.save_game()
	travel.call(WorldPaths.scene_for(WorldPaths.HOME_AREA))


## The bar follows the hero's energy, and a line says so as he tires.
func _on_energy_changed(current: float, maximum: float) -> void:
	hud.set_energy(current, maximum, GameState.energy_rules().low_below)
	var rules: EnergyRules = GameState.energy_rules()
	if rules.can_sprint(_energy_was) and not rules.can_sprint(current) and not rules.is_spent(current):
		hud.show_message(WORN_OUT_WORDS)
	elif not rules.is_low(_energy_was) and rules.is_low(current) and not rules.is_spent(current):
		hud.show_message(TIRED_WORDS)
	_energy_was = current


## The thirst bar moved (N4): the HUD shows it, and he is told as he crosses a line.
func _on_thirst_changed(current: float, maximum: float) -> void:
	var rules: ThirstRules = GameState.thirst_rules()
	hud.set_thirst(current, maximum, rules.thirsty_below)
	if not rules.is_parched(_thirst_was) and rules.is_parched(current):
		hud.show_message(ThirstRules.PARCHED_WORDS)
	elif not rules.is_thirsty(_thirst_was) and rules.is_thirsty(current) and not rules.is_parched(current):
		hud.show_message(ThirstRules.THIRSTY_WORDS)
	if floori(current) != floori(_thirst_was):
		_tips_due = true
	_thirst_was = current


## The hero slept in his bed (GameState.sleep, from the bed's conversation): the morning comes
## up out of the dark, and the game is saved. One who ate nothing the day before is told why he
## is only part rested (N4).
func _on_slept(_day: int) -> void:
	keep_what_lies()
	GameState.update_player(area_id, player.motor.cell)
	SaveSystem.save_game()
	EventBus.sound.emit(&"morning")
	hud.flash(DAY_FLASH)
	hud.show_message(SLEPT_HUNGRY_WORDS if GameState.slept_hungry else SLEPT_WORDS)


## Whether it is night out of doors here and now: monsters are tougher, and the night tune
## plays.
func is_night_outdoors() -> bool:
	return has_daylight() and GameState.day_clock().is_night(GameState.minute)


## Night fell, or ended, while the hero was here: those that are only there by night rise where
## they lie, or fade where they hang (the Bogwisps of Willowmere).
func _on_night_turned(night: bool) -> void:
	for enemy: Enemy in enemies():
		if not enemy.waits_for_night():
			continue
		if night:
			enemy.night = true
			enemy.rise(terrain, player, rng)
		else:
			enemy.fade()


## The lights that give a Bogwisp a body (LightRules lights, the rule the crypt's dark uses):
## the Lantern the hero carries, at its own radius, and every marsh lantern that burns (once
## Henrik's favour is done, from dusk to dawn). The dim glow he has without a Lantern is no
## light to speak of.
func holding_lights() -> Array:
	var out: Array = []
	var radius: float = hero_light_radius()
	if radius > DIM_RADIUS:
		out.append(LightRules.light(player.position + Vector2(0, -8), radius))
	if lanterns_burn():
		for point: Vector2 in _lantern_points:
			out.append(LightRules.light(point, Ambience.LANTERN_HOLD))
	return out


## Whether this area's lamp posts still burn from dusk to dawn (LampRules, data/rules/lamps.json:
## the wasteland pivot's N5). Where they don't, each is shown dead and gives no light. Some burn
## again once a flag of the story is set (N10: the roads near Hearthvale, after the ending).
func lamps_burn_here() -> bool:
	var rules: LampRules = LampRules.new(DataRegistry.get_rules(DataRegistry.RULES_LAMPS))
	return rules.burn_in(area_id, rules.relit_flag != &"" and GameState.get_flag(rules.relit_flag) == true)


## Whether this area's marsh lanterns have been lit (its `lanterns_flag` is set).
func lanterns_are_lit() -> bool:
	return lanterns_flag != &"" and GameState.get_flag(lanterns_flag) == true


## Whether they are burning right now: lit, and it is between dusk and dawn.
func lanterns_burn() -> bool:
	return lanterns_are_lit() and GameState.day_clock().lamps_lit(GameState.minute)


## The flag came true while the hero stood here: every post takes its burning picture, and
## the area's lights are worked out again.
func _light_the_lanterns() -> void:
	var decor: TileMapLayer = get_node_or_null(^"Decor") as TileMapLayer
	if Ambience.light_lanterns(decor) == 0:
		return
	_lantern_points = Ambience.lantern_points(decor)
	tile_glows = _glowing_tiles(decor)
	_update_light()


## Whether this area is the inside of a building of the hero's land (the coop, the barn, the shed):
## its back wall is the farm's plaster, where a house's is papered (the old city). For show only.
func _is_a_buildings_room() -> bool:
	for id: StringName in DataRegistry.ids(&"buildings"):
		if Buildings.room_of(DataRegistry.get_building(id)) == area_id:
			return true
	return false


## The glows of every light-giving tile (Ambience.tile_glows), and the lava's (the Ember Hollow:
## one light for each block of three by three cells that holds lava, LavaGlow).
func _glowing_tiles(decor: TileMapLayer) -> Array:
	var out: Array = Ambience.tile_glows([height_layer, decor])
	out.append_array(LavaGlow.glows(LavaGlow.lava_cells(height_layer)))
	return out


## Whether one of those lights reaches `point` (area px): there a Bogwisp can be struck.
func holds_at(point: Vector2) -> bool:
	return LightRules.is_lit(point, holding_lights())


## Who keeps what hours (data/rules/hours.json).
func hours() -> Hours:
	if _hours == null:
		_hours = Hours.new(DataRegistry.get_rules(DataRegistry.RULES_HOURS))
	return _hours


## The tune for here and now: the area's own, or out of doors after nightfall the night's (the
## area's own night tune, if it names one).
func tune_now() -> StringName:
	if music == &"" or not is_night_outdoors():
		return music
	return night_music if night_music != &"" else NIGHT_TUNE


## Asks for the tune for here and now, when it is another than the one last asked for (so a
## tune something else has asked for meanwhile, a boss's, is left to play).
func _play_tune() -> void:
	var tune: StringName = tune_now()
	if tune == &"" or tune == _tune:
		return
	_tune = tune
	EventBus.music_requested.emit(tune)


## The doors that keep hours (AreaExit.hours).
func doors_with_hours() -> Array[AreaExit]:
	var out: Array[AreaExit] = []
	for child: Node in interactables.get_children():
		if child is AreaExit and (child as AreaExit).hours != &"":
			out.append(child as AreaExit)
	return out


## Whether `door` is shut at this hour.
func is_shut(door: AreaExit) -> bool:
	return door.hours != &"" and not hours().is_open(door.hours, GameState.minute)


## The shut door in the cell the hero faces, or null.
func shut_door_in_front() -> AreaExit:
	for door: AreaExit in doors_with_hours():
		if door.covers(player.front_cell()) and is_shut(door):
			return door
	return null


## What the chained gate in the cell the hero faces says, or "" if there is none (or it is open).
func chained_words_in_front() -> String:
	var gate: DungeonDoor = usable_in_front() as DungeonDoor
	return gate.words() if gate != null else ""


## The villagers here, in the scene's order.
func villagers() -> Array[Villager]:
	var out: Array[Villager] = []
	for child: Node in interactables.get_children():
		if child is Villager:
			out.append(child as Villager)
	return out


## Sets up the walk of each villager who walks about (`Villager.reach`; the wandering
## villagers' plan): their patch is worked out once, as the area loads, from where the scene
## stands them.
func _set_up_villagers() -> void:
	for villager: Villager in villagers():
		if villager.reach > 0:
			villager.set_up_wander(Wander.patch(villager.cell(), villager.reach, may_wander_onto), rng)


## Whether a villager who walks about may have the step from `from` to `to` in their patch: open
## ground at the same height (no stairs, ledges, water or pits), where nothing stands as the
## area loads, not a way out or a door or the cell before one, and not where the hero arrives.
func may_wander_onto(from: Vector2i, to: Vector2i) -> bool:
	if not grid.in_bounds(to) or grid.is_solid(to) or terrain.is_occupied(to) or terrain.is_pit(to):
		return false
	if grid.is_ramp(from) or grid.is_ramp(to) or grid.height_at(to) != grid.height_at(from):
		return false
	for child: Node in interactables.get_children():
		if child is Villager or not child.has_method(&"covers"):
			continue
		if child.call(&"covers", to):
			return false
		if child is AreaExit:
			for way: Vector2i in Wander.STEPS:
				if (child as AreaExit).covers(to + way):
					return false
	var entries: Node = get_node_or_null(^"Entries")
	if entries != null:
		for marker: Node in entries.get_children():
			if marker is Node2D and PlayerMotor.cell_of((marker as Node2D).position) == to:
				return false
	return true


## Moves on every villager who walks about, and keeps the cells they hold in the terrain. They
## hold still while the hero is within a cell of them, and while he talks, is in a menu or the
## clock stands.
func walk_villagers(delta: float) -> void:
	var still: bool = _busy() or not clock_runs()
	for villager: Villager in villagers():
		if not villager.wanders() or not villager.present:
			continue
		var before: Array[Vector2i] = villager.held_cells()
		var hold: bool = still or _hero_beside(before)
		if not villager.walk(delta, villager_blocked, hold):
			continue
		for cell: Vector2i in before:
			terrain.set_occupied(cell, false)
		for cell: Vector2i in villager.held_cells():
			terrain.set_occupied(cell, true)


## Whether the hero stands within a cell of any of `cells`.
func _hero_beside(cells: Array[Vector2i]) -> bool:
	var at: Vector2i = player.motor.cell
	for cell: Vector2i in cells:
		if absi(cell.x - at.x) <= 1 and absi(cell.y - at.y) <= 1:
			return true
	return false


## Whether a villager may not step into `cell` now: something stands or lies there, or the hero
## is there or about to be.
func villager_blocked(cell: Vector2i) -> bool:
	if grid.is_solid(cell) or terrain.is_occupied(cell) or cell == player.motor.cell or cell == player.front_cell():
		return true
	for child: Node in interactables.get_children():
		if child is ItemPickup and (child as ItemPickup).covers(cell):
			return true
		if child is ItemDrop and not (child as ItemDrop).taken and PlayerMotor.cell_of((child as ItemDrop).position + Vector2(0.5, 0.5)) == cell:
			return true
	return false


## Tells the hero that `door` is shut.
func _say_shut(door: AreaExit) -> void:
	EventBus.sound.emit(&"nope")
	hud.show_message(hours().shut_words(door.hours))


## Keeps everyone's hours (GDD §6). A door that keeps hours is solid while it is shut. Villagers
## who stand outdoors go home for the night and are back in the morning: gone, they can't be
## seen or talked to, and their cell is free. Nobody leaves in the middle of a conversation,
## and nobody comes back onto the hero.
func _keep_hours() -> void:
	for door: AreaExit in doors_with_hours():
		for x: int in door.size.x:
			for y: int in door.size.y:
				terrain.set_occupied(door.cell() + Vector2i(x, y), is_shut(door))
	if not has_daylight() or is_talking():
		return
	var out: bool = hours().villagers_out(GameState.minute)
	for child: Node in interactables.get_children():
		var villager: Villager = child as Villager
		if villager == null or villager.present == out or (out and player.motor.cell == villager.cell()):
			continue
		# Going, they free every cell they hold (one who walks about, both while stepping);
		# coming back, they stand where the scene puts them.
		for held: Vector2i in villager.held_cells():
			terrain.set_occupied(held, false)
		villager.set_present(out)
		if out:
			for held: Vector2i in villager.held_cells():
				terrain.set_occupied(held, true)


## A new minute of the day: the hours kept, and the tune.
func _on_time_changed(_day: int, _minute: int) -> void:
	_keep_hours()
	_play_tune()


## Whether the day's light falls here: outdoors, and not in a place that is dark by rule.
func has_daylight() -> bool:
	return ambience == Ambience.OUTDOOR and not dark


## Hands the lights of this moment to the area's lighting: those that reach what the camera
## shows. Outdoors the ambient colour is the hour's.
func _update_light() -> void:
	if lighting == null:
		return
	if has_daylight():
		lighting.set_ambient(GameState.daylight())
	# The look's grade follows the hour outdoors (the shaders plan, step 2); none elsewhere.
	if screen_effects != null:
		screen_effects.set_grade(GameState.screen_look().grade_at(GameState.minute, has_daylight(), dark))
	if windows != null:
		windows.set_lit(GameState.day_clock().lamps_lit(GameState.minute))
	# The windows of the buildings on his land (tool polish, D11), with the same lamps.
	if buildings != null and buildings.glow != null:
		buildings.glow.set_lit(GameState.day_clock().lamps_lit(GameState.minute))
	var room: Rect2i = RoomGrid.camera_rect(player.motor.cell, room_size, grid.size, GreyboxTiles.TILE_SIZE)
	lighting.show_lights(scene_lights(), Rect2(room))
	# The glow over the screen blooms round the glowing lights shown (the shaders plan, step 3).
	if screen_effects != null:
		screen_effects.set_lights(lighting.shown)


## Small still details on the ground (the warm-ground plan, step 3), for show only: just above
## the Height layer, under its relief, water, shading and everything else. None in a house.
func _add_ground_detail() -> void:
	ground_detail = GroundDetail.make(self)
	if ground_detail == null:
		return
	add_child(ground_detail)
	move_child(ground_detail, height_layer.get_index() + 1)
	ground_detail.setup()


## The area's light and air, for show only: its ambient colour and real lights (P1b), and
## specks in the air.
func _add_ambience() -> void:
	lighting = AreaLighting.new()
	lighting.setup(ambience, dark)
	# The Ember Hollow's warm dimness (the lava cavern plan, L5).
	if not dark and Ambience.has_own_ambient(area_id):
		lighting.set_ambient(Ambience.own_ambient(area_id, lighting.ambient))
	add_child(lighting)
	var look_layer: CanvasLayer = ScreenEffects.make(GameState.screen_look(), dark, Settings.data.screen_effects)
	add_child(look_layer)
	screen_effects = ScreenEffects.of(look_layer)
	var decor: TileMapLayer = get_node_or_null(^"Decor") as TileMapLayer
	# The plot (P3) is a bed of soil: the flowers that grew on its cells are taken off.
	for child: Node in get_children():
		if child is FarmPlot:
			plot = child as FarmPlot
			plot.clear_ground(decor)
	# Lamp posts are dead wherever the lamps' rule doesn't name the area (N5): their dark picture,
	# and no light. For show only.
	if not lamps_burn_here():
		dead_lamps = Ambience.darken_lamps(decor)
	# Lantern posts whose flag is set burn (Willowmere, once Henrik has his embers).
	if lanterns_are_lit():
		Ambience.light_lanterns(decor)
	_lantern_points = Ambience.lantern_points(decor)
	tile_glows = _glowing_tiles(decor)
	# Nature (P1c): tall trees the hero walks behind, water, petals and mist.
	scenery = Scenery.new()
	add_child(scenery)
	scenery.build(decor)
	# Buildings (P1d): walls with a face and a top, pillars that stand, roofs with a ridge.
	scenery.build_stone(height_layer)
	relief = WallRelief.make(height_layer, grid.size, room_size, _is_a_buildings_room())
	if relief != null:
		add_child(relief)
		move_child(relief, height_layer.get_index() + 1)
	water = WaterSurface.make(height_layer, grid.size)
	if water != null:
		add_child(water)
		move_child(water, height_layer.get_index() + 1)
		reflections = Reflections.new()
		reflections.setup(water, scenery)
		add_child(reflections)
		move_child(reflections, water.get_index() + 1)
	# Houses' windows, lit with the lamps (P2e): over the walls and whatever is painted on them,
	# under everything that stands in front of a wall.
	windows = WindowGlow.make(height_layer)
	if windows != null:
		add_child(windows)
		var under: Node = height_layer
		for layer: Node in [water, reflections, relief]:
			if layer != null and layer.get_index() > under.get_index():
				under = layer
		move_child(windows, under.get_index() + 1)
	petals = Petals.new()
	add_child(petals)
	move_child(petals, _shading.get_index() + 1)
	petals.setup(scenery.cherry_feet(), ground_at)
	if Ambience.has_mist(area_id):
		mist = Mist.new()
		add_child(mist)
		mist.set_thickness(Ambience.mist_thickness(area_id, is_night_outdoors()))


## What `cell` is to something light landing on it: "open" ground, "water", or "" (a wall, a
## tree, off the map).
func ground_at(cell: Vector2i) -> String:
	if not grid.in_bounds(cell):
		return ""
	if height_layer.get_cell_atlas_coords(cell) == GreyboxTiles.coords("water"):
		return "water"
	return "" if grid.is_solid(cell) else "open"


## Where the hero is drawn on the screen (the HUD's pixels): his figure, from his feet up to his
## ears. The item bar grows faint while it touches it.
func hero_on_screen() -> Rect2:
	var body: Rect2 = Rect2(player.position + HERO_FIGURE.position, HERO_FIGURE.size)
	var to_screen: Transform2D = player.get_viewport().get_canvas_transform() if player.is_inside_tree() else Transform2D.IDENTITY
	var corner: Vector2 = to_screen * body.position
	return Rect2(corner, to_screen * body.end - corner)


## Where the hero, every enemy and everything that can be picked up stands (area px): a tree's
## crown fades while any of them is behind it, so nothing that matters is hidden. Grass, pots
## and signs don't count: they stay where they are, and the trees would never come back.
func standing_points() -> Array[Vector2]:
	var out: Array[Vector2] = [player.position]
	for child: Node in interactables.get_children():
		if not child is Node2D or not (child as Node2D).visible:
			continue
		if child is Enemy or child is ItemPickup or child.has_method(&"collect"):
			out.append((child as Node2D).position)
		# A villager who walks about may walk behind a tree: their feet.
		elif child is Villager and (child as Villager).wanders():
			out.append((child as Villager).position + Vector2(8.0, Villager.FEET_Y))
	return out


## Every light to draw right now (AreaLighting.light dictionaries).
## - In a `dark` area: a pool for each of the rule's lights (lights()), at the rule's place and
##   radius, and nothing else that could show what the rule says is dark. Glows sit inside a
##   light's fully lit core.
## - Elsewhere: a glow for everything that shines; and where the ambient colour is dim, a pool
##   round the hero and round each glow.
func scene_lights() -> Array:
	var out: Array = []
	var glows: Array = glows_now()
	if dark:
		var rules: Array = lights()
		for rule: Dictionary in rules:
			out.append(AreaLighting.light(rule["at"], float(rule["radius"]), RULE_TINT, AreaLighting.POOL, 1.0, false, true))
		for glow: Dictionary in glows:
			if _inside_a_core(glow, rules):
				out.append(_blooming(glow, AreaLighting.light(glow["at"], float(glow["radius"]), glow["color"], AreaLighting.GLOW, float(glow["strength"]), glow["flickers"])))
		return out
	# Indoors the hero stands in a pool of his own. Outdoors the night is dim, not dark, and
	# only lamps make pools.
	if lighting.is_dim() and not has_daylight():
		out.append(AreaLighting.light(player.position + Vector2(0, -8), Ambience.HERO_POOL, Color.WHITE, AreaLighting.POOL))
	var tint: float = NIGHT_POOL_TINT if has_daylight() else POOL_TINT
	var strength: float = NIGHT_POOL if has_daylight() else 1.0
	for glow: Dictionary in glows:
		# A lamp under the night sky lights the grass softly, in amber, and its glow keeps to
		# the lamp (Ambience.NIGHT_GLOW_REACH: the polish plan's G6).
		var lamp_at_night: bool = has_daylight() and lighting.is_dim() and Ambience.is_lamp(glow["color"])
		# A glow that lights no pool (the lava's: one engine light a block) is its glow alone.
		if lighting.is_dim() and glow.get("pool", true):
			var pool_color: Color = Ambience.NIGHT_POOL_COLOR if lamp_at_night else Color.WHITE.lerp(glow["color"], tint)
			var pool_strength: float = Ambience.NIGHT_POOL_STRENGTH if lamp_at_night else strength
			out.append(AreaLighting.light(glow["at"], float(glow["radius"]) * Ambience.REACH, pool_color, AreaLighting.POOL, pool_strength, glow["flickers"]))
		var reach: float = float(glow["radius"]) * (Ambience.NIGHT_GLOW_REACH if lamp_at_night else 1.0)
		var shine: float = float(glow["strength"]) * (Ambience.NIGHT_GLOW_STRENGTH if lamp_at_night else 1.0)
		out.append(_blooming(glow, AreaLighting.light(glow["at"], reach, glow["color"], AreaLighting.GLOW, shine, glow["flickers"])))
	return out


## `light` (made from `glow`), marked as never blooming over the screen when the glow says so (a
## Bogwisp's, the hero's Lantern: ScreenLook.emitters).
static func _blooming(glow: Dictionary, light: Dictionary) -> Dictionary:
	if not glow.get("bloom", true):
		light["bloom"] = false
	return light


## Everything that glows right now (Ambience.glow dictionaries): the tiles that give light,
## burning torches, crystals, and a lantern the hero carries.
func glows_now() -> Array:
	var out: Array = Ambience.shining(tile_glows, GameState.day_clock().lamps_lit(GameState.minute))
	for child: Node in interactables.get_children():
		if child is Torch and (child as Torch).is_lit():
			out.append(Ambience.glow((child as Torch).position + Torch.FLAME_AT, 30.0, Ambience.FIRE, 0.40, true))
		elif child is CrystalSwitch:
			var crystal: CrystalSwitch = child
			out.append(Ambience.glow(crystal.position + Vector2(8, 6), 18.0, CrystalSwitch.BLUE if crystal.is_on() else CrystalSwitch.RED, 0.30, false))
		elif child is Enemy:
			# A Bogwisp is a light itself.
			var wisp_glow: Dictionary = (child as Enemy).glow_now()
			if not wisp_glow.is_empty():
				out.append(wisp_glow)
		elif child is Furnishing:
			# The standing lamp, and the furnace while it burns.
			var home_glow: Dictionary = (child as Furnishing).glow_now()
			if not home_glow.is_empty():
				out.append(home_glow)
		elif child is PlacedThing:
			# A lamp post he has set down on his land, from dusk to dawn.
			var post_glow: Dictionary = (child as PlacedThing).glow_now()
			if not post_glow.is_empty():
				out.append(post_glow)
	var radius: float = hero_light_radius()
	if radius > DIM_RADIUS:
		# The Lantern has no flame drawn on him: its light never blooms over the screen.
		var lantern: Dictionary = Ambience.glow(player.position + Vector2(0, -8), radius * 0.5, Ambience.LAMP, 0.16, true)
		lantern["bloom"] = false
		out.append(lantern)
	return out


## Whether `glow` lies wholly inside the fully lit core of one of `rule_lights`: there it can
## add its colour without showing anything the rule says is dark.
static func _inside_a_core(glow: Dictionary, rule_lights: Array) -> bool:
	for rule: Dictionary in rule_lights:
		var core: float = float(rule["radius"]) * LightRules.CORE
		if (glow["at"] as Vector2).distance_to(rule["at"]) + float(glow["radius"]) <= core:
			return true
	return false


## The hero stepped into a pit: PIT_DAMAGE off their hearts and gone for PIT_TIME, then back on
## the last safe cell they stood on (or, if that was their last heart, at the entrance).
func fall_into_pit() -> void:
	if is_in_pit() or _dying:
		return
	_pit_left = PIT_TIME
	player.controls_enabled = false
	player.hurt_box.enabled = false
	# Into the middle of the pit, and no sliding on across it.
	player.motor.place(player.motor.cell)
	player.fall_in(PIT_TIME)
	player.sync_from_motor()
	EventBus.sound.emit(&"fall")
	GameState.damage(PIT_DAMAGE)


## True from the moment the hero drops into a pit until they're back at its edge.
func is_in_pit() -> bool:
	return _pit_left > 0.0


func _climb_out() -> void:
	_pit_left = 0.0
	if _dying:
		return
	_end_pit_fall()
	player.motor.place(_safe_cell)
	player.motor.invincible_left = PlayerMotor.INVINCIBLE_TIME
	player.sync_from_motor()
	player.controls_enabled = not is_talking()
	update_room()


func _end_pit_fall() -> void:
	player.end_fall()
	player.hurt_box.enabled = true


## Lets every active HitBox in this area hit the HurtBoxes it touches (TECH_DESIGN §4).
## Returns how many hits landed.
func resolve_combat() -> int:
	var hit_boxes: Array[HitBox] = []
	for node: Node in get_tree().get_nodes_in_group(HitBox.GROUP):
		if node is HitBox and is_ancestor_of(node) and (node as HitBox).active:
			hit_boxes.append(node as HitBox)
	var hurt_boxes: Array[HurtBox] = []
	for node: Node in get_tree().get_nodes_in_group(HurtBox.GROUP):
		if node is HurtBox and is_ancestor_of(node):
			hurt_boxes.append(node as HurtBox)
	var landed: int = 0
	for hit_box: HitBox in hit_boxes:
		for hurt_box: HurtBox in hurt_boxes:
			if hit_box.try_hit(hurt_box):
				landed += 1
	return landed


## The hero picks up every heart and coin they touch. Returns how many.
func collect_pickups() -> int:
	if _dying:
		return 0
	var collected: int = 0
	var at: Vector2 = player.hurt_box.global_position
	for child: Node in interactables.get_children():
		# What he has no room for stays where it lies, and he is told the once.
		if child is ItemDrop and not (child as ItemDrop).told and (child as ItemDrop).touches(at, player.hurt_box.radius) \
				and not (child as ItemDrop).has_room():
			(child as ItemDrop).told = true
			hud.show_message(NO_ROOM_WORDS % str(DataRegistry.get_item((child as ItemDrop).item_id).get("name", (child as ItemDrop).item_id)).to_lower())
		if child.has_method(&"touches") and child.has_method(&"collect") \
				and child.call(&"touches", at, player.hurt_box.radius) and child.call(&"collect"):
			collected += 1
			if child is HeartContainer:
				player.hold_up(&"heart_container")
			var follow: Variant = child.get(&"dialogue_id")
			if typeof(follow) == TYPE_STRING_NAME and follow != &"" and open_dialogue(follow):
				continue
			if child.has_method(&"pickup_message"):
				hud.show_message(str(child.call(&"pickup_message")))
	return collected


func enemies() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for child: Node in interactables.get_children():
		if child is Enemy:
			out.append(child as Enemy)
	return out


## True from the moment the hero runs out of hearts until they come back.
func is_dying() -> bool:
	return _dying


## Brings the hero back at the area's entrance with full hearts. Where a fall ends somewhere
## else (`fall_area`: a floor of the mine), he wakes there, whole, with what he carries.
func respawn() -> void:
	if fall_area != &"":
		keep_what_lies()
		_dying = false
		_travelling = true
		player.controls_enabled = false
		GameState.arrival_notice = _fell_words(GameState.fall())
		GameState.go_to(fall_area, fall_entry)
		travel.call(WorldPaths.scene_for(fall_area))
		return
	_dying = false
	_pit_left = 0.0
	_end_pit_fall()
	_safe_cell = _entrance_cell
	var words: String = _fell_words(GameState.fall())
	player.motor.place(_entrance_cell)
	player.face(_entrance_facing)
	update_room()
	player.controls_enabled = not is_talking()
	hud.flash()
	hud.show_message(words)


## What he is told as he wakes from a fall that cost him `lost` coins.
func _fell_words(lost: int) -> String:
	return FELL_WORDS + (COINS_LOST_WORDS % lost if lost > 0 else "")


## Leaves through `exit`: records where the hero is going in GameState, then changes scene.
func take_exit(exit: AreaExit) -> void:
	if _travelling:
		return
	# A door that keeps hours is shut outside them (GDD §6): the hero stays, and is told.
	if is_shut(exit):
		_say_shut(exit)
		return
	keep_what_lies()
	_travelling = true
	player.controls_enabled = false
	GameState.go_to(exit.target_area, exit.target_entry)
	travel.call(WorldPaths.scene_for(exit.target_area))


## Leaves for the entry point `entry` of `area` (the lift's way: no door is walked through).
func go_to_area(area: StringName, entry: StringName) -> void:
	if _travelling:
		return
	keep_what_lies()
	_travelling = true
	player.controls_enabled = false
	EventBus.sound.emit(&"lift")
	GameState.go_to(area, entry)
	travel.call(WorldPaths.scene_for(area))


func _on_travel_requested(area: StringName, entry: StringName) -> void:
	_travel_due = {"area": area, "entry": entry}


## The entry point `entry_id` (a Marker2D under Entries), or null.
func entry_marker(entry_id: StringName) -> Marker2D:
	var entries: Node = get_node_or_null(^"Entries")
	if entries == null or String(entry_id).is_empty():
		return null
	return entries.get_node_or_null(NodePath(String(entry_id))) as Marker2D


## The way an entry marker points, snapped to the nearest of the four directions.
static func entry_facing(marker: Node2D) -> Vector2:
	var pointing: Vector2 = Vector2.RIGHT.rotated(marker.rotation)
	if absf(pointing.x) > absf(pointing.y):
		return Vector2(signf(pointing.x), 0.0)
	return Vector2(0.0, signf(pointing.y))


## Where the hero starts: the entry point they came through, else where they were (a loaded
## game, if that cell can still be stood on), else PlayerSpawn.
## { "cell": Vector2i, "facing": Vector2, "through_entry": bool }
func _arrival() -> Dictionary:
	var saved: Dictionary = GameState.player
	var spawn: Dictionary = {
		"cell": PlayerMotor.cell_of(($PlayerSpawn as Node2D).position),
		"facing": Vector2.DOWN,
		"through_entry": false,
	}
	if str(saved.get("area", "")) != String(area_id):
		return spawn
	if saved.has("entry"):
		var marker: Marker2D = entry_marker(StringName(str(saved["entry"])))
		if marker == null:
			push_warning("%s: no entry point '%s'; starting at PlayerSpawn." % [area_id, saved["entry"]])
			return spawn
		return {"cell": PlayerMotor.cell_of(marker.position), "facing": entry_facing(marker), "through_entry": true}
	if saved.has("cell"):
		var cell: Array = saved["cell"]
		var at: Vector2i = Vector2i(int(cell[0]), int(cell[1]))
		# A cell that is solid now (the map changed after the save: a tree planted, a house
		# built) is nowhere to stand: he would be shut inside it.
		if grid.in_bounds(at) and not grid.is_solid(at):
			return {"cell": at, "facing": Vector2.DOWN, "through_entry": false}
	return spawn


## The first Interactables child of `type` that covers `cell`, or null.
func _find(type: Script, cell: Vector2i) -> Node2D:
	for child: Node in interactables.get_children():
		if is_instance_of(child, type) and child.call(&"covers", cell):
			return child as Node2D
	return null


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)


func _on_cell_changed(cell: Vector2i) -> void:
	if is_in_pit():
		return
	update_room()
	if terrain.is_pit(cell):
		fall_into_pit()
		return
	_safe_cell = cell
	var exit: AreaExit = exit_at(cell)
	if exit != null:
		take_exit(exit)
	elif shut_door_in_front() != null:
		# He has walked up to a door that is shut: he is told why it won't open.
		_say_shut(shut_door_in_front())
	elif not chained_words_in_front().is_empty():
		# ...or to a gate that is chained: he is told whose word would open it.
		EventBus.sound.emit(&"nope")
		hud.show_message(chained_words_in_front())


func _on_dialogue_closed() -> void:
	player.controls_enabled = true
	if _ending_due:
		show_ending()
	elif not _shop_due.is_empty():
		# The conversation asked for a shop's list: it opens now that the words are done.
		var due: Dictionary = _shop_due
		_shop_due = {}
		open_shop(due["shop"], due["mode"])
	elif _gift_due != &"":
		# ...or for the list of what he can give: the same.
		var who: StringName = _gift_due
		_gift_due = &""
		open_gifts(who)
	elif not _travel_due.is_empty():
		# ...or to be taken somewhere (the lift): he goes now.
		var to: Dictionary = _travel_due
		_travel_due = {}
		go_to_area(to["area"], to["entry"])


## Leaves for the ending screen (the game's last conversation just closed). The hero's place
## is kept, so "Keep exploring" brings them back here.
func show_ending() -> void:
	keep_what_lies()
	_ending_due = false
	_travelling = true
	player.controls_enabled = false
	GameState.update_player(area_id, player.motor.cell)
	travel.call(ENDING_SCENE)


## A moment's near-freeze for weight (EventBus.hit_stop): the game runs at HIT_STOP_SCALE for
## `seconds` of real time. Overlapping stops last until the latest ends.
func hit_stop(seconds: float) -> void:
	if seconds <= 0.0:
		return
	_hit_stop_until = maxi(_hit_stop_until, Time.get_ticks_msec() + int(seconds * 1000.0))
	Engine.time_scale = HIT_STOP_SCALE


func is_hit_stopped() -> bool:
	return _hit_stop_until > 0


func _end_hit_stop() -> void:
	_hit_stop_until = 0
	Engine.time_scale = 1.0


func _exit_tree() -> void:
	_end_hit_stop()


func _on_quest_announced(quest_id: StringName, what: StringName) -> void:
	hud.show_notice(Quests.announcement(quest_id, what))


## A recipe learned: it is said at the top of the screen, with the chime of a quest's news.
func _on_recipe_learned(recipe_id: StringName) -> void:
	var makes: Dictionary = DataRegistry.get_recipe(recipe_id).get("makes", {})
	EventBus.sound.emit(&"quest")
	hud.show_notice(Cooking.LEARNED_WORDS % str(DataRegistry.get_item(StringName(str(makes.get("item", "")))).get("name", recipe_id)))


## A skill rose: it is said at the top of the screen, with a chime.
func _on_skill_rose(skill: StringName, level: int) -> void:
	EventBus.sound.emit(&"skill")
	hud.show_notice(GameState.skills().risen_words(skill, level))


## "Quit to title" in the pause menu: the game is saved first.
func _on_quit_to_title() -> void:
	save_and_leave(func() -> void: travel.call(TITLE_SCENE))


## Saves the game where the hero stands, says so, and leaves by `then` a moment later: to the
## title, or out of the game when the window is closed (SaveSystem.close_requested). If the save
## can't be written he is told and the game goes on; asked again, it leaves without saving.
func save_and_leave(then: Callable) -> void:
	if _leaving:
		return
	var error: Error = save_here()
	if error != OK and not _told_unsaved:
		_told_unsaved = true
		EventBus.sound.emit(&"nope")
		_say_leaving(SaveSystem.NOT_SAVED_WORDS % error_string(error))
		return
	_leaving = true
	_travelling = true
	player.controls_enabled = false
	if error == OK:
		_say_leaving(SaveSystem.SAVING_WORDS)
	SaveSystem.after_notice(then)


## Writes the save with the hero where he stands. One lying fallen is saved as he would wake,
## at the entrance and whole, his fall paid for; one down a pit, on the ground he fell from; one on his way through
## a door, on his way.
func save_here() -> Error:
	keep_what_lies()
	if _dying and fall_area != &"":
		# Saved as he would wake: whole, on his way to where the fall ends. (No scene is
		# changed: whoever asked for the save is leaving anyway.)
		_dying = false
		_travelling = true
		GameState.fall()
		GameState.go_to(fall_area, fall_entry)
	elif _dying:
		respawn()
	if not _travelling:
		GameState.update_player(area_id, _safe_cell if is_in_pit() else player.motor.cell)
	return SaveSystem.save_game()


## Whether the game is saved and on its way out (to the title, or closing).
func is_leaving() -> bool:
	return _leaving


## Words about the save as the game leaves: at the top of the screen, and in the pause menu if
## it is open over it.
func _say_leaving(words: String) -> void:
	hud.show_notice(words)
	if hud.pause_menu.is_open():
		hud.pause_menu.say(words)


## The food menu's choice: it is eaten, if it would do him any good.
func _on_item_chosen(item_id: StringName) -> void:
	var item: Dictionary = DataRegistry.get_item(item_id)
	if GameState.eat(item_id):
		EventBus.sound.emit(&"drink" if Food.is_drink(item) else &"eat")
		hud.show_message(ATE_WORDS % [str(item.get("name", item_id)), Food.gives_text(item, GameState.food_energy(item_id))])
	else:
		EventBus.sound.emit(&"nope")
		# Water (N4): foul water wants boiling, and clean water wants a thirst.
		if Food.is_foul(item):
			hud.show_message(ThirstRules.FOUL_WORDS)
		else:
			hud.show_message(ThirstRules.NOT_THIRSTY_WORDS if Food.is_drink(item) else NOT_HUNGRY_WORDS)


## Drops the whole stack of `item_id` at the hero's feet (the Tab menu's Pack, after a yes):
## out of the pack and lying in his cell as a LeftItem, kept in the flags (GameState.drop_item).
## Returns how many were dropped (0 if it can't be).
func drop_from_pack(item_id: StringName) -> int:
	var cell: Vector2i = _safe_cell if is_in_pit() else player.motor.cell
	var dropped: int = GameState.drop_item(item_id, area_id, cell)
	if dropped <= 0:
		EventBus.sound.emit(&"nope")
		hud.show_message(PackList.CANT_DROP)
		return 0
	EventBus.sound.emit(&"set_down")
	hud.show_notice(PackList.dropped_words(DataRegistry.get_item(item_id), dropped))
	_show_left_items()
	return dropped


func _on_item_menu_closed() -> void:
	player.controls_enabled = not (_dying or _travelling or is_talking())


func _on_health_changed(current: int, maximum: int) -> void:
	hud.set_health(current, maximum)
	if GameState.is_dead() and not _dying:
		_fall()


## Out of hearts: the hero lies still for RESPAWN_DELAY, then respawn().
func _fall() -> void:
	_dying = true
	_respawn_left = RESPAWN_DELAY
	player.controls_enabled = false
	player.motor.die()
	player.sync_from_motor()


func _on_flag_set(flag: StringName, value: Variant) -> void:
	if flag == ENDING_FLAG and value == true:
		_ending_due = true
	if lanterns_flag != &"" and flag == lanterns_flag and value == true:
		_light_the_lanterns()
	for child: Node in interactables.get_children():
		(child as Node2D).queue_redraw()
		# A furnishing just made stands in its place from now on.
		if child is Furnishing and (child as Furnishing).is_solid():
			terrain.set_occupied((child as Furnishing).cell(), (child as Furnishing).occupies())
	_refresh_doors()


## Closed doors fill and seal their cells (nothing passes, not even arrows); open ones don't.
## Shutters that stay open remember opening.
func _refresh_doors() -> void:
	for door: DungeonDoor in doors():
		door.latch()
		var open: bool = door.is_open()
		if open and _door_open.has(door) and not _door_open[door] and door.kind == DungeonState.SHUTTER:
			EventBus.sound.emit(&"solved")
		_door_open[door] = open
		for cell: Vector2i in door.cells():
			terrain.set_occupied(cell, not open)
			terrain.set_sealed(cell, not open)


## A monster beaten is practice at combat (P4b), a boss much more. When the last enemy sharing
## a clear flag falls, the flag is set (a shutter may open).
func _on_enemy_died(enemy: Enemy) -> void:
	GameState.practise(Skills.COMBAT, Skills.BOSS if enemy is ArenaBoss else Skills.MONSTER)
	if enemy.clear_flag == &"":
		return
	for other: Enemy in enemies():
		if other.clear_flag == enemy.clear_flag and not other.is_dead():
			return
	GameState.set_flag(enemy.clear_flag, true)


## Everything the HUD shows, worked out again now.
func _update_hud() -> void:
	_hud_minute = -1
	_hud_pack = 0
	_tracker_due = true
	_tips_due = true
	_follow_hud()


## The quest on the screen may have changed: the next look works it out again.
func _tracker_changed() -> void:
	_tracker_due = true


## A tip's moment may have come: the next look asks (the UI plan's step 4).
func _tips_changed() -> void:
	_tips_due = true


## Settings' "Screen effects" may have changed: the look follows it at once.
func _screen_effects_changed() -> void:
	if screen_effects != null:
		screen_effects.set_enabled(Settings.data.screen_effects)


## The energy has changed: a tip may want it lower than it was, so the next look asks, once a
## whole point.
func _tips_on_energy(current: float, _maximum: float) -> void:
	if floori(current) != _tips_energy:
		_tips_energy = floori(current)
		_tips_due = true


## The tip at the bottom left (the UI plan's step 4): out of sight while he is busy; when one may
## come, the first tip not yet seen whose moment this is (Tips.next()), shown once and kept as
## seen. Looked for only when something has changed (`_tips_due`), and again after a tip, for
## the next whose moment came while it showed.
func _follow_tips() -> void:
	var busy: bool = tip_busy()
	hud.tip.set_held(busy)
	if not _tips_due or busy or not Settings.data.show_tips or not hud.tip.is_free():
		return
	var tip: Dictionary = Tips.next(DataRegistry.entries(&"tips"), tip_context())
	if tip.is_empty():
		_tips_due = false
		return
	GameState.see_tip(StringName(str(tip["id"])))
	hud.tip.show_tip(tip, Tips.lines_of(tip, HowToPlay.key_names()))


## Whether he is too busy for a tip: talking, in a list or build mode, falling, down, or on his
## way out.
func tip_busy() -> bool:
	return _travelling or _dying or _collapsing or is_in_pit() or is_talking() or is_in_menu()


## What Tips.next() asks of this moment: where he is, what is in hand and in the pack, his
## energy, the hour, whether it is out of doors, the tips seen, and the conditions as they stand.
func tip_context() -> Dictionary:
	var entries: Array[Dictionary] = GameState.hand_entries()
	var in_hand: int = HandBar.index_of(entries, GameState.equipped)
	return {
		"area": area_id,
		"holding": entries[in_hand] if in_hand >= 0 and in_hand < entries.size() else {},
		"carrying": held_items(),
		"energy": GameState.energy,
		"thirst": GameState.thirst,
		"near": things_near(),
		"minute": GameState.minute,
		"day_starts": GameState.day_clock().starts,
		"outdoors": has_daylight(),
		"seen": GameState.tips_seen,
		"condition": func(condition: Dictionary) -> bool: return ConditionEvaluator.for_state(GameState).is_met(condition),
	}


## What the HUD shows, followed each frame (the polish plan's A4): the clock only when the
## minute or the day changes, the item bar only when the pack, the hand,
## the bar or a conversation or menu changes; the quest tracker only when a quest, a flag, the
## pack, the day or the player's choice has changed (`_tracker_due`); the prompt (what he faces,
## which may walk in front of him) each frame, which is cheap.
func _follow_hud() -> void:
	var minute: int = floori(GameState.minute) + GameState.day * 100000
	if minute != _hud_minute:
		_hud_minute = minute
		_tips_due = true
		hud.set_clock(GameState.time_text())
		hud.set_time(GameState.minute)
	hud.set_area(area_text())
	var pack: int = hash([GameState.inventory, GameState.equipped, GameState.bar, is_talking(), is_in_menu()])
	if pack != _hud_pack:
		_hud_pack = pack
		_tracker_due = true
		_tips_due = true
		_show_bar()
	if _tracker_due:
		_tracker_due = false
		hud.show_tracker(Quests.tracked_entry())
	_follow_tips()
	if is_talking() or is_in_menu():
		hud.set_prompt("")
		return
	var pickup: ItemPickup = pickup_to_take()
	if pickup != null:
		hud.set_prompt(MenuInput.prompt("Pick up the %s" % pickup.item_name()))
		return
	var talkable: Talkable = talkable_in_front()
	if talkable != null:
		hud.set_prompt(MenuInput.prompt(talkable.prompt()))
		return
	var animal: Animal = animal_in_front()
	if animal != null:
		hud.set_prompt(MenuInput.prompt(animal.prompt()))
		return
	var placed_use: StringName = placed_use_in_front()
	if placed_use != &"":
		hud.set_prompt(MenuInput.prompt(str(PLACED_PROMPTS[placed_use])))
		return
	var usable: Node2D = usable_in_front()
	var text: String = str(usable.call(&"prompt")) if usable != null else ""
	if text.is_empty() and sprinkler_in_front() != Vector2i(-1, -1):
		text = SPRINKLER_PROMPT
	if text.is_empty():
		text = crop_prompt()
	if text.is_empty():
		text = water_prompt()
	hud.set_prompt(MenuInput.prompt(text) if not text.is_empty() else "")
