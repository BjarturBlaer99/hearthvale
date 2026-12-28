class_name PlacedThing
extends Node2D
## Something the hero has set down that stands on his land (the Homestead, phase 2;
## docs/TECH_DESIGN.md §30): a fence, a gate, a hedge, a lamp post, a bench, a sapling. What
## it is, is its item's data (Placement); where it is and how old, GameState.homestead() says.
## PlacedThings makes one for every standing thing and takes it away again; this only draws
## it, joined to its neighbours, with a shadow at its foot. It is sorted with the hero and
## everyone else by where it stands, so he walks before it and behind it.
## - A lamp post shows its burning picture and gives light from dusk to dawn, steadily.
## - A sapling shows its stage's picture, which changes with the morning and never sways.
##   Grown, it draws nothing: PlacedThings stands a tall tree in its cell (Scenery).
## Since N7 only a thing that is more than its picture has a node of its own (one that gives
## light, grows, or is used: Placement.is_plain says which is not): the plain ones, a fence, a
## wall, a hedge, are drawn a row at a time (PlacedRow), their shadows by PlacedShadows.
## Position = the top-left corner of its cell.

## The shadow at a standing thing's foot, in its cell's own coordinates.
const SHADOW_AT: Vector2 = Vector2(8, 14)
const SHADOW_RADII: Vector2 = Vector2(6, 1.6)
const SHADOW_STRENGTH: float = 0.8

## Which item it is, that item's data, and the mornings it has stood (a sapling's).
var item_id: StringName = &""
var item: Dictionary = {}
var age: int = 0
## The land it stands on (his own, or a zone map's since N7): PlacedThings hands it over.
var land: Land
## Whether its shadow is drawn for it by the area's one shadow node (PlacedShadows: every row
## but the first); then it draws its picture alone.
var shadow_carried: bool = false

## Whether it was burning at the last look: it is drawn again when that turns.
var _was_lit: bool = false


func _ready() -> void:
	EventBus.time_changed.connect(_on_time_changed)


## Shows it as `id` after `mornings`.
func show_as(id: StringName, mornings: int = 0) -> void:
	item_id = id
	item = DataRegistry.get_item(id)
	age = mornings
	_was_lit = is_lit()
	queue_redraw()


func cell() -> Vector2i:
	return PlayerMotor.cell_of(position + Vector2(0.5, 0.5))


## Whether it fills its cell (a gate doesn't).
func blocks() -> bool:
	return Placement.blocks(item)


## Whether it is a sapling that has grown into a tree.
func is_grown() -> bool:
	return Placement.is_grown(item, age)


## Whether it burns now: a thing that gives light, between dusk and dawn (a lamp post) or at
## every hour (N7: a fire).
func is_lit() -> bool:
	return Placement.shines(item, GameState.day_clock().lamps_lit(GameState.minute))


## The light it gives now (an Ambience.glow), or {}: a lamp post's while it burns, steady; a
## fire's (N7) in a flame's colour, breathing as a torch's does if its data says so.
func glow_now() -> Dictionary:
	if not is_lit():
		return {}
	var light: Dictionary = Placement.light_of(item)
	return Ambience.glow(position + (light["at"] as Vector2), float(light["radius"]), Ambience.FIRE if light["fire"] else Ambience.LAMP,
		float(light["strength"]), bool(light["flickers"]))


## What a right click in play does with it (Placement.USE_STORE, USE_BOIL), or &"".
func use() -> StringName:
	return Placement.use_of(item)


## The neighbours it runs on to (PlacedArt's bits).
func joined() -> int:
	return joined_at(land, cell(), item)


## The neighbours a `thing` (a placeable's data) standing in `at` of `ground` runs on to
## (PlacedArt's bits): those that stand beside it and join in its own group (a fence and a
## gate; a wall and a door). None, for a thing that doesn't join.
static func joined_at(ground: Land, at: Vector2i, thing: Dictionary) -> int:
	if ground == null or not Placement.joins(thing):
		return 0
	var out: int = 0
	for way: Array in PlacedArt.WAYS:
		var beside: StringName = ground.standing_at(at + (way[0] as Vector2i))
		if beside != &"" and Placement.joins_with(thing, DataRegistry.get_item(beside)):
			out |= int(way[1])
	return out


func _draw() -> void:
	if item.is_empty() or is_grown():
		return
	if not shadow_carried:
		SoftShadow.draw(self, SHADOW_AT, SHADOW_RADII, SHADOW_STRENGTH)
	PlacedArt.draw_thing(self, item, age, Vector2.ZERO, joined(), Color.WHITE, is_lit())


## Dusk or dawn: a lamp post lights or goes dark.
func _on_time_changed(_day: int, _minute: int) -> void:
	if is_lit() != _was_lit:
		_was_lit = not _was_lit
		queue_redraw()
