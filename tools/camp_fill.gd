extends RefCounted
## Fills a map's zone with things set down, for a measure or a playtest (the wasteland pivot, N7):
## it asks build mode's own check of every cell, so nothing lands where play would refuse it, and
## sets each down through GameState, as play does. Loaded at run time by `tools/perf.gd` and
## `tools/playtest.gd` (a `-s` script compiles before the autoloads exist, so nothing here names
## one).

## What a full field is made of: so many of each standing thing, in this order, and paths under
## them and beyond for the rest (a cell holds one thing lying and one standing). Lamp posts are
## among them, more than the engine's lights can show at once.
const STANDING: Array = [[&"lamp_post", 20], [&"bench", 20], [&"gate", 30], [&"hedge", 50], [&"fence", 240]]
## The costliest field: the things that keep a node and a light each (a fire burns at every
## hour), a hundred and sixty of them among the walls.
const STANDING_LIT: Array = [[&"watch_fire", 120], [&"lamp_post", 20], [&"field_chest", 20], [&"plank_door", 20], [&"clay_wall", 90], [&"plate_wall", 90]]
const LYING: StringName = &"dirt_path"
## How near the hero nothing is stood, so he can walk about where he arrives.
const CLEAR: int = 3


## Sets down `most` things on `area`'s zone, row by row: the standing ones (as many as the zone
## has free cells for), then paths until `most` is reached. Returns how many were set down.
## With `lit`, the standing things are STANDING_LIT's.
static func fill(game_state: Node, area: Node, most: int = 500, lit: bool = false) -> int:
	var build: Node = area.get(&"build")
	var zone: RefCounted = area.get(&"zone")
	if build == null or zone == null:
		return 0
	var area_id: StringName = area.get(&"area_id")
	var hero: Vector2i = (area.get(&"player") as Node).get(&"motor").get(&"cell")
	var size: Vector2i = (area.get(&"grid") as RefCounted).get(&"size")
	var free: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			var at: Vector2i = Vector2i(x, y)
			if maxi(absi(x - hero.x), absi(y - hero.y)) <= CLEAR:
				continue
			if bool(zone.call(&"has", at)) and Placement.why_not({"type": "placeable", "stats": {"layer": "standing"}}, build.call(&"site_at", at)) == "":
				free.append(at)
	# The kinds are dealt out across the zone, not in blocks: the list is walked seven places at
	# a time, so lamp posts, benches, gates, hedges and fences stand mixed.
	# A map that holds more than five hundred (N8: the Ploughlands) gets the lists as many times
	# over, so the share of standing things to paths stays what it is at five hundred.
	var kinds: Array[StringName] = []
	for time: int in maxi(1, ceili(float(most) / 500.0)):
		for part: Array in (STANDING_LIT if lit else STANDING):
			for i: int in int(part[1]):
				kinds.append(part[0])
	var done: int = 0
	var standing: int = mini(mini(kinds.size(), free.size()), most)
	for i: int in standing:
		var kind: StringName = kinds[(i * 7) % kinds.size()] if kinds.size() % 7 != 0 else kinds[i]
		game_state.call(&"add_item", kind, 1)
		if bool(game_state.call(&"set_down", area_id, free[i], kind)):
			done += 1
	for i: int in free.size():
		if done >= most:
			break
		game_state.call(&"add_item", LYING, 1)
		if bool(game_state.call(&"set_down", area_id, free[free.size() - 1 - i], LYING)):
			done += 1
	return done
