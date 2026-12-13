extends GdUnitTestSuite
## The name of what is in hand, shown by the item bar when the hand changes (the UI plan's U3):
## its name, and how many it has left to use; nothing for an empty hand.

const SWORD: Dictionary = {"id": "wooden_sword", "name": "Wooden Sword", "type": "weapon_melee"}
const SEEDS: Dictionary = {"id": "carrot_seeds", "name": "Carrot Seeds", "type": "seed"}
const BOMB: Dictionary = {"id": "bomb", "name": "Bomb", "type": "bomb"}
const BOW: Dictionary = {"id": "bow", "name": "Bow", "type": "weapon_ranged", "stats": {"ammo": "arrow"}}
const CAN: Dictionary = {"id": "watering_can", "name": "Watering Can", "type": "tool", "stats": {"tool": "water", "ammo": "water"}}
const HOE: Dictionary = {"id": "hoe", "name": "Hoe", "type": "tool", "stats": {"tool": "hoe"}}

var _held: Dictionary = {"carrot_seeds": 3, "bomb": 1, "arrow": 12, "water": 7}


func _count(item_id: StringName) -> int:
	return int(_held.get(String(item_id), 0))


func test_nothing_in_hand_says_nothing() -> void:
	assert_str(HandName.words({}, _count)).is_equal("")


func test_what_uses_nothing_up_is_its_name() -> void:
	assert_str(HandName.words(SWORD, _count)).is_equal("Wooden Sword")
	assert_str(HandName.words(HOE, _count)).is_equal("Hoe")


func test_what_is_used_up_itself_says_how_many() -> void:
	assert_str(HandName.words(SEEDS, _count)).is_equal("Carrot Seeds x3")
	assert_str(HandName.words(BOMB, _count)).is_equal("Bomb x1")


func test_what_uses_up_something_else_names_it() -> void:
	var names: Dictionary = {"arrow": "Arrows", "water": "Water"}
	assert_str(HandName.words(BOW, _count, names)).is_equal("Bow (Arrows x12)")
	assert_str(HandName.words(CAN, _count, names)).is_equal("Watering Can (Water x7)")
	_held["arrow"] = 0
	assert_str(HandName.words(BOW, _count, names)).override_failure_message("out of arrows says so").is_equal("Bow (Arrows x0)")
	assert_str(HandName.words(CAN, _count)).override_failure_message("with no names, the id").is_equal("Watering Can (Water x7)")


func test_a_thing_with_no_name_is_its_id() -> void:
	assert_str(HandName.words({"id": "odd_thing", "type": "weapon_melee"}, _count)).is_equal("odd_thing")
