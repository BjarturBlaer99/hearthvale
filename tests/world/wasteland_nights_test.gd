extends GdUnitTestSuite
## The wasteland pivot's N5 in the world: the valley's lamp posts are dead outside the holdout
## (their dark picture, no light, the cell still filled); two more monsters are out on the three
## countryside maps by night only (the Lampmoth and the Breaker, three to a map, by the dead lamp
## posts and the dead engines); whatever is met at night shows in the dark; and the seven
## monsters go by their new names wherever the screen names them.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const MARSH: String = "res://world/areas/willowmere/willowmere.tscn"
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## Each countryside map: where he arrives, its two dead lamp posts, and the cells of its three
## monsters of the night (two Lampmoths, then the Breaker).
const COUNTRYSIDE: Dictionary = {
	"south_field": {"entry": &"north_road", "lamps": [Vector2i(22, 10), Vector2i(25, 16)], "night": [Vector2i(23, 11), Vector2i(24, 17), Vector2i(13, 12)]},
	"north_fields": {"entry": &"south_road", "lamps": [Vector2i(19, 23), Vector2i(13, 8)], "night": [Vector2i(18, 22), Vector2i(12, 7), Vector2i(27, 9)]},
	"old_wood": {"entry": &"south_road", "lamps": [Vector2i(17, 9), Vector2i(12, 18)], "night": [Vector2i(16, 10), Vector2i(13, 19), Vector2i(25, 13)]},
}
const NIGHT_NODES: Array[String] = ["NightMothA", "NightMothB", "NightBreaker"]
const SHOWN_NAMES: Dictionary = {
	"slime": "Tamper", "bat": "Lampmoth", "goblin_archer": "Breaker", "bogwisp": "Straylight",
	"cragboar": "Ram Engine", "iron_warden": "Iron Vigil", "crypt_shade": "Crypt Pall",
	"night_moth": "Lampmoth", "night_breaker": "Breaker",
}
## The cosy game's names for them: no word the screen shows may hold one.
const OLD_NAMES: Array[String] = ["slime", "slimes", "goblin", "goblins", "bat", "bats", "bogwisp", "bogwisps", "wisp", "wisps", "cragboar", "boar", "warden", "shade"]
const SHOWN_KEYS: Array[String] = ["text", "journal", "title", "name", "prompt", "words", "label"]
const WORD_FOLDERS: Array[String] = ["res://data/dialogue", "res://data/quests", "res://data/items", "res://data/enemies", "res://data/help", "res://data/tips", "res://data/villagers", "res://data/shops", "res://data/recipes", "res://data/crafting"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


# --- Dead lamps ---------------------------------------------------------------------------

func test_the_holdouts_lamp_posts_still_burn() -> void:
	_at("22:00")
	var village: AreaController = _load(VILLAGE)
	var decor: TileMapLayer = village.get_node(^"Decor")
	assert_bool(village.lamps_burn_here()).is_true()
	assert_int(village.dead_lamps).override_failure_message("none dead in Hearthvale").is_equal(0)
	assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_LIT)).size()).is_equal(3)
	assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD)).size()).is_equal(0)
	assert_int(_lamp_glows(village).size()).override_failure_message("three lamps lit at night").is_equal(3)


func test_out_in_the_valley_the_lamp_posts_are_dead() -> void:
	_at("23:30")
	for id: String in COUNTRYSIDE:
		GameState.go_to(StringName(id), COUNTRYSIDE[id]["entry"])
		var area: AreaController = _load(WorldPaths.scene_for(StringName(id)))
		var decor: TileMapLayer = area.get_node(^"Decor")
		var lamps: Array = COUNTRYSIDE[id]["lamps"]
		assert_bool(area.lamps_burn_here()).override_failure_message(id).is_false()
		assert_int(area.dead_lamps).override_failure_message("%s: two dead lamp posts" % id).is_equal(lamps.size())
		assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_LIT)).size()).override_failure_message("%s: none shown lit" % id).is_equal(0)
		var dead: Array[Vector2i] = decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD))
		dead.sort()
		var wanted: Array = lamps.duplicate()
		wanted.sort()
		assert_array(dead).override_failure_message("%s: where the map lays them" % id).is_equal(wanted)
		assert_int(_lamp_glows(area).size()).override_failure_message("%s: no lamp gives light at night" % id).is_equal(0)
		for cell: Vector2i in lamps:
			assert_bool(area.grid.is_solid(cell)).override_failure_message("%s: the post at %s fills its cell, dead or lit" % [id, cell]).is_true()


func test_the_scene_itself_still_holds_a_lamp_post_and_the_area_darkens_it() -> void:
	# The map lays "prop_lamp": whether it burns is the rule's to say, as the area loads.
	for id: String in COUNTRYSIDE:
		var scene: Node = (load(WorldPaths.scene_for(StringName(id))) as PackedScene).instantiate()
		var decor: TileMapLayer = scene.get_node(^"Decor")
		assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_LIT)).size()).override_failure_message(id).is_equal(2)
		assert_int(Ambience.darken_lamps(decor)).is_equal(2)
		assert_int(Ambience.darken_lamps(decor)).override_failure_message("nothing left to darken").is_equal(0)
		assert_array(Ambience.tile_glows([decor]).filter(func(glow: Dictionary) -> bool: return glow["color"] == Ambience.LAMP)).is_empty()
		scene.free()
	assert_int(Ambience.darken_lamps(null)).is_equal(0)


func test_a_dead_lamp_post_is_no_light_giving_tile() -> void:
	assert_bool(GreyboxTiles.is_known_kind(GreyboxTiles.LAMP_DEAD)).is_true()
	assert_bool(GreyboxTiles.is_prop(GreyboxTiles.LAMP_DEAD)).is_true()
	assert_that(GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD)).override_failure_message("the free cell beside the well").is_equal(Vector2i(7, 9))
	assert_bool(Ambience.TILE_LIGHTS.has(GreyboxTiles.LAMP_DEAD)).is_false()
	assert_bool(Ambience.LIT_AT_DUSK.has(GreyboxTiles.LAMP_DEAD)).is_false()
	assert_bool(Ambience.TILE_LIGHTS.has(GreyboxTiles.LAMP_LIT)).is_true()


func test_the_dead_lamp_posts_picture_is_the_same_post_with_its_glass_dark() -> void:
	var atlas: Image = (load("res://world/tiles/greybox_tiles.png") as Texture2D).get_image()
	var lit: Vector2i = GreyboxTiles.coords(GreyboxTiles.LAMP_LIT) * GreyboxTiles.TILE_SIZE
	var dead: Vector2i = GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD) * GreyboxTiles.TILE_SIZE
	var changed: int = 0
	for y: int in GreyboxTiles.TILE_SIZE:
		for x: int in GreyboxTiles.TILE_SIZE:
			var was: Color = atlas.get_pixel(lit.x + x, lit.y + y)
			var now: Color = atlas.get_pixel(dead.x + x, dead.y + y)
			# Two clear pixels are the same pixel, whatever colour lies under them.
			var same: bool = (was.a < 0.01 and now.a < 0.01) or was.is_equal_approx(now)
			if not same:
				changed += 1
			if y >= 10:
				assert_bool(same).override_failure_message("the same post below its crossbar (%d, %d)" % [x, y]).is_true()
			if y in [3, 4] and now.a > 0.5:
				assert_float(now.v).override_failure_message("the glass is dark (%d, %d)" % [x, y]).is_less(0.42)
	assert_int(changed).override_failure_message("a picture of its own").is_greater(8)


func test_the_dead_lamp_posts_block_no_way() -> void:
	for id: String in COUNTRYSIDE:
		GameState.go_to(StringName(id), COUNTRYSIDE[id]["entry"])
		var area: AreaController = _load(WorldPaths.scene_for(StringName(id)))
		var reachable: Dictionary = _reachable(area, area.player.motor.cell)
		for child: Node in area.interactables.get_children():
			var at: Vector2i = GridBody.cell_of((child as Node2D).position) if child is Node2D else Vector2i(-9, -9)
			if child is AreaExit or child is Searchable or child is ForageSpot or child is Villager:
				assert_bool(_beside(reachable, at)).override_failure_message("%s: %s can still be reached" % [id, child.name]).is_true()
		for cell: Vector2i in COUNTRYSIDE[id]["lamps"]:
			assert_bool(reachable.has(cell)).override_failure_message("nobody stands in a lamp post").is_false()
			assert_bool(_beside(reachable, cell)).override_failure_message("%s: he can walk up to the post at %s" % [id, cell]).is_true()
			for side: Vector2i in SIDES:
				assert_bool(area.grid.is_solid(cell + side)).override_failure_message("%s: open ground round the post at %s" % [id, cell]).is_false()


# --- The night's own monsters ---------------------------------------------------------------

func test_the_two_monsters_of_the_night_are_data() -> void:
	var moth: Dictionary = DataRegistry.get_enemy(&"night_moth")
	var bat: Dictionary = DataRegistry.get_enemy(&"bat")
	assert_bool(NightRules.is_of_the_night(moth)).is_true()
	assert_str(str(moth["behaviour"])).override_failure_message("no new kind of behaviour").is_equal("flier")
	assert_int(int(moth["health"])).override_failure_message("a Lampmoth's health by night").is_equal(2)
	assert_float(float(moth["speed"])).is_equal(69.0)
	assert_float(float(moth["sight"])).is_equal(83.0)
	assert_int(int(moth["contact_damage"])).override_failure_message("it hits no harder than by day").is_equal(int(bat["contact_damage"]))
	assert_that(moth["drops"]).override_failure_message("a Lampmoth's drops").is_equal(bat["drops"])
	var breaker: Dictionary = DataRegistry.get_enemy(&"night_breaker")
	var archer: Dictionary = DataRegistry.get_enemy(&"goblin_archer")
	assert_bool(NightRules.is_of_the_night(breaker)).is_true()
	assert_str(str(breaker["behaviour"])).is_equal("archer")
	assert_int(int(breaker["health"])).is_equal(6)
	assert_float(float(breaker["speed"])).is_equal(37.0)
	assert_float(float(breaker["sight"])).is_equal(146.0)
	assert_int(int(breaker["contact_damage"])).is_equal(int(archer["contact_damage"]))
	assert_that(breaker["shot"]).override_failure_message("its arrows are a Breaker's").is_equal(archer["shot"])
	assert_float(float(breaker["drops"][0]["weight"])).override_failure_message("chits twice as likely, as the night's rule makes them").is_equal(float(archer["drops"][0]["weight"]) * 2.0)
	# The night's rule would have made the day's kinds this strong: the night's own are as strong and no stronger.
	var rules: NightRules = NightRules.new(DataRegistry.get_rules(DataRegistry.RULES_NIGHT))
	assert_int(int(rules.strengthen(bat)["health"])).is_equal(int(moth["health"]))
	assert_int(int(rules.strengthen(archer)["health"])).is_equal(int(breaker["health"]))
	assert_float(float(rules.strengthen(bat)["speed"])).is_equal_approx(float(moth["speed"]), 0.5)
	assert_float(float(rules.strengthen(archer)["sight"])).is_equal_approx(float(breaker["sight"]), 0.5)


func test_by_day_the_nights_monsters_lie_low() -> void:
	_at("12:00")
	for id: String in COUNTRYSIDE:
		GameState.go_to(StringName(id), COUNTRYSIDE[id]["entry"])
		var area: AreaController = _load(WorldPaths.scene_for(StringName(id)))
		var cells: Array = COUNTRYSIDE[id]["night"]
		for i: int in NIGHT_NODES.size():
			var enemy: Enemy = area.interactables.get_node_or_null(NodePath(NIGHT_NODES[i]))
			assert_object(enemy).override_failure_message("%s has its %s" % [id, NIGHT_NODES[i]]).is_not_null()
			assert_that(enemy.enemy_id).is_equal(&"night_breaker" if i == 2 else &"night_moth")
			assert_that(GridBody.cell_of(enemy.position)).override_failure_message("%s: %s" % [id, enemy.name]).is_equal(cells[i])
			assert_bool(enemy.lying_low).override_failure_message("%s: %s lies low by day" % [id, enemy.name]).is_true()
			assert_bool(enemy.visible).is_false()
			assert_object(enemy.brain).override_failure_message("not set up").is_null()
			assert_bool(enemy.hurt_box.enabled).override_failure_message("nothing to hit").is_false()
			assert_bool(enemy.hit_box.active).override_failure_message("nothing that hurts").is_false()
			assert_that(enemy.clear_flag).override_failure_message("no bounty counts it").is_equal(&"")
			assert_bool(enemy.stays_beaten).is_false()


func test_at_night_they_are_out_as_their_data_says_and_show_in_the_dark() -> void:
	_at("21:00")
	for id: String in COUNTRYSIDE:
		GameState.go_to(StringName(id), COUNTRYSIDE[id]["entry"])
		var area: AreaController = _load(WorldPaths.scene_for(StringName(id)))
		assert_bool(area.is_night_outdoors()).is_true()
		for node_name: String in NIGHT_NODES:
			var enemy: Enemy = area.interactables.get_node(NodePath(node_name))
			var data: Dictionary = DataRegistry.get_enemy(enemy.enemy_id)
			assert_bool(enemy.lying_low).override_failure_message("%s: %s is out" % [id, node_name]).is_false()
			assert_bool(enemy.visible).is_true()
			assert_object(enemy.brain).is_not_null()
			assert_int(enemy.brain.max_health).override_failure_message("%s: the night makes its own no tougher" % node_name).is_equal(int(data["health"]))
			assert_float(enemy.brain.speed).is_equal(float(data["speed"]))
			assert_float(enemy.brain.sight).is_equal(float(data["sight"]))
			assert_bool(enemy.hurt_box.enabled).is_true()
			assert_bool(enemy.shows_in_the_dark()).is_true()
			assert_that(enemy.modulate).override_failure_message("%s: %s shows in the dark" % [id, node_name]).is_equal(Enemy.NIGHT_TINT)
			assert_int((enemy.material as CanvasItemMaterial).light_mode).is_equal(CanvasItemMaterial.LIGHT_MODE_UNSHADED)
			assert_bool(area.grid.is_solid(enemy.body.cell)).override_failure_message("%s: %s on open ground" % [id, node_name]).is_false()


func test_they_stand_clear_of_the_ways_in_and_of_what_he_uses() -> void:
	for id: String in COUNTRYSIDE:
		GameState.go_to(StringName(id), COUNTRYSIDE[id]["entry"])
		var area: AreaController = _load(WorldPaths.scene_for(StringName(id)))
		var arrivals: Array[Vector2i] = []
		for marker: Node in area.get_node(^"Entries").get_children():
			arrivals.append(GridBody.cell_of((marker as Node2D).position))
		for cell: Vector2i in COUNTRYSIDE[id]["night"]:
			assert_bool(area.grid.is_solid(cell)).override_failure_message("%s: %s is open ground" % [id, cell]).is_false()
			for arrival: Vector2i in arrivals:
				assert_int(absi(arrival.x - cell.x) + absi(arrival.y - cell.y)).override_failure_message("%s: %s is well away from where he arrives (%s)" % [id, cell, arrival]).is_greater(5)
			for child: Node in area.interactables.get_children():
				if child is Enemy and NIGHT_NODES.has(String(child.name)):
					continue
				if child is Node2D and not child is Villager:
					assert_that(GridBody.cell_of((child as Node2D).position)).override_failure_message("%s: %s stands where %s is" % [id, cell, child.name]).is_not_equal(cell)


func test_they_rise_if_night_falls_while_he_is_there_and_the_days_monsters_stay_as_met() -> void:
	_at("19:50")
	GameState.go_to(&"south_field", &"north_road")
	var field: AreaController = _load(WorldPaths.scene_for(&"south_field"))
	var moth: Enemy = field.interactables.get_node(^"NightMothA")
	var slime: Enemy = field.interactables.get_node(^"SlimeA")
	assert_bool(moth.lying_low).is_true()
	_at("20:10")
	field._process(FRAME)
	assert_bool(moth.lying_low).override_failure_message("night fell: it rises").is_false()
	assert_object(moth.brain).is_not_null()
	assert_that(moth.modulate).is_equal(Enemy.NIGHT_TINT)
	assert_bool(slime.night).override_failure_message("met by day, it stays as met").is_false()
	assert_that(slime.modulate).is_equal(Color.WHITE)
	assert_int(slime.brain.max_health).is_equal(int(DataRegistry.get_enemy(&"slime")["health"]))


func test_a_straylight_is_its_own_light_and_is_never_tinted() -> void:
	_at("21:00")
	GameState.go_to(&"willowmere", &"west_planks")
	var marsh: AreaController = _load(MARSH)
	var seen: int = 0
	for enemy: Enemy in marsh.enemies():
		if enemy.enemy_id != &"bogwisp":
			continue
		seen += 1
		assert_bool(enemy.night).is_true()
		assert_bool(enemy.shows_in_the_dark()).is_false()
		assert_that(enemy.modulate).override_failure_message("seen as the rules of light say").is_equal(Color.WHITE)
		assert_object(enemy.material).is_null()
	assert_int(seen).is_equal(5)


func test_a_monster_met_by_day_is_not_tinted() -> void:
	_at("12:00")
	GameState.go_to(&"south_field", &"north_road")
	var field: AreaController = _load(WorldPaths.scene_for(&"south_field"))
	for enemy: Enemy in field.enemies():
		assert_bool(enemy.shows_in_the_dark()).is_false()
		assert_that(enemy.modulate).is_equal(Color.WHITE)


func test_the_bounty_counts_the_three_tampers_alone() -> void:
	_at("21:00")
	GameState.go_to(&"south_field", &"north_road")
	var field: AreaController = _load(WorldPaths.scene_for(&"south_field"))
	var counted: Array[String] = []
	for enemy: Enemy in field.enemies():
		if enemy.clear_flag == &"south_field_slimes_beaten":
			counted.append(String(enemy.enemy_id))
	assert_array(counted).is_equal(["slime", "slime", "slime"])


# --- Names ---------------------------------------------------------------------------------

func test_each_monster_goes_by_its_new_name() -> void:
	for id: String in SHOWN_NAMES:
		assert_str(str(DataRegistry.get_enemy(StringName(id))["name"])).override_failure_message(id).is_equal(SHOWN_NAMES[id])
	assert_str(str(DataRegistry.get_item(&"wisp_ember")["name"])).is_equal("Stray Ember")
	assert_int(DataRegistry.ids(&"enemies").size()).override_failure_message("the seven, and the night's two").is_equal(9)


func test_no_word_on_the_screen_keeps_an_old_name() -> void:
	var read: int = 0
	for folder: String in WORD_FOLDERS:
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for file: String in DirAccess.get_files_at(folder):
			if not file.ends_with(".json"):
				continue
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join(file)))
			assert_bool(parsed != null).override_failure_message(file + " can be read").is_true()
			read += 1
			for words: String in _shown_words(parsed):
				for old: String in OLD_NAMES:
					assert_bool(_has_word(words.to_lower(), old)).override_failure_message("%s still says '%s': %s" % [file, old, words]).is_false()
	assert_int(read).is_greater(60)


func test_the_words_that_named_them_name_them_anew() -> void:
	assert_str(str(DataRegistry.get_quest(&"slime_bounty")["title"])).is_equal("Tampers in the South Field")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/guard_rolf.json")).contains("Mind the breakers on the high ground.")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/old_henrik.json")).contains("Straylights, we called them.")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/sign_chapel.json")).contains("BOUND THE PALL WITH LIGHT.")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/sign_keep_warden.json")).contains("THE VIGIL WAKES")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/ending_keep.json")).contains("The Iron Vigil's lamp goes dark")
	assert_str(FileAccess.get_file_as_string("res://data/dialogue/ending_crypt.json")).contains("The Pall is gone")


func test_the_word_finder_finds_whole_words_only() -> void:
	assert_bool(_has_word("mind the bats, friend", "bats")).is_true()
	assert_bool(_has_word("a bat.", "bat")).is_true()
	assert_bool(_has_word("combat and battle", "bat")).is_false()
	assert_bool(_has_word("lampshade", "shade")).is_false()
	assert_bool(_has_word("the shade is gone", "shade")).is_true()


# --- Helpers -------------------------------------------------------------------------------

func _at(time: String) -> void:
	GameState.set_time(float(GameState.day_clock().in_day(time)))


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _lamp_glows(area: AreaController) -> Array:
	return area.glows_now().filter(func(glow: Dictionary) -> bool: return glow["color"] == Ambience.LAMP)


func _beside(reachable: Dictionary, cell: Vector2i) -> bool:
	if reachable.has(cell):
		return true
	for side: Vector2i in SIDES:
		if reachable.has(cell + side):
			return true
	return false


func _reachable(area: AreaController, start: Vector2i) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if not seen.has(next) and area.terrain.check_move(cell, next).is_allowed():
				seen[next] = true
				queue.append(next)
	return seen


## Every string of `data` that the screen shows: the values of the keys that hold words.
func _shown_words(data: Variant, key: String = "") -> Array[String]:
	var out: Array[String] = []
	if data is Dictionary:
		for inner: Variant in (data as Dictionary):
			out.append_array(_shown_words(data[inner], str(inner)))
	elif data is Array:
		for inner: Variant in (data as Array):
			out.append_array(_shown_words(inner, key))
	elif data is String and SHOWN_KEYS.has(key):
		out.append(data)
	return out


func _has_word(text: String, word: String) -> bool:
	var from: int = 0
	while true:
		var at: int = text.find(word, from)
		if at == -1:
			return false
		var before: bool = at == 0 or not _is_letter(text[at - 1])
		var end: int = at + word.length()
		var after: bool = end >= text.length() or not _is_letter(text[end])
		if before and after:
			return true
		from = at + 1
	return false


func _is_letter(character: String) -> bool:
	return (character >= "a" and character <= "z") or (character >= "A" and character <= "Z")
