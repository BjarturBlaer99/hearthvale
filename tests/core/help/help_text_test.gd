extends GdUnitTestSuite
## HelpText (the UI plan's step 3, H3): a How to play topic's words name keys by action in
## braces, and fill() puts in each key's name as the input map has it.


func test_fill_puts_in_each_name_it_knows_wherever_it_stands() -> void:
	var names: Dictionary = {"attack": "Space", "move": "WASD"}
	assert_str(HelpText.fill("{move}: walk   {attack}: sword, and {attack} again", names)).is_equal("WASD: walk   Space: sword, and Space again")


func test_fill_leaves_a_brace_it_does_not_know_and_words_with_none() -> void:
	assert_str(HelpText.fill("{nothing} here", {"attack": "Space"})).is_equal("{nothing} here")
	assert_str(HelpText.fill("No keys at all.", {"attack": "Space"})).is_equal("No keys at all.")
	assert_str(HelpText.fill("", {})).is_equal("")


func test_braces_lists_each_name_once_in_order() -> void:
	assert_array(Array(HelpText.braces("{b} then {a}, {b} and {c}"))).is_equal(["b", "a", "c"])
	assert_array(Array(HelpText.braces("an open { with no end"))).is_empty()


func test_names_takes_the_first_key_or_mouse_button_and_never_a_pad() -> void:
	var events: Dictionary = {
		&"attack": [_pad(JOY_BUTTON_X), _key(KEY_SPACE), _key(KEY_J)],
		&"interact": [_mouse(MOUSE_BUTTON_RIGHT), _pad(JOY_BUTTON_A)],
		&"use_hand": [_mouse(MOUSE_BUTTON_LEFT)],
		&"pause": [_key(KEY_ESCAPE)],
		&"slot_next": [_mouse(MOUSE_BUTTON_WHEEL_DOWN)],
		&"only_a_pad": [_pad(JOY_BUTTON_B)],
	}
	var names: Dictionary = HelpText.names(events)
	assert_str(names["attack"]).is_equal("Space")
	assert_str(names["interact"]).is_equal("Right click")
	assert_str(names["use_hand"]).is_equal("Left click")
	assert_str(names["pause"]).override_failure_message("Escape is called Esc, as the hint calls it").is_equal("Esc")
	assert_str(names["slot_next"]).is_equal("Wheel")
	assert_bool(names.has("only_a_pad")).is_false()


func test_the_movement_keys_are_one_word_and_the_number_keys_run_one_to_nine() -> void:
	var events: Dictionary = {
		&"move_up": [_key(KEY_W)], &"move_left": [_key(KEY_A)], &"move_down": [_key(KEY_S)], &"move_right": [_key(KEY_D)],
		&"slot_1": [_key(KEY_1)], &"slot_9": [_key(KEY_9)],
	}
	var names: Dictionary = HelpText.names(events)
	assert_str(names["move"]).is_equal("WASD")
	assert_str(names["slots"]).is_equal("1-9")
	# A group with one of its keys missing is not named.
	events.erase(&"move_left")
	assert_bool(HelpText.names(events).has("move")).is_false()


func test_a_brace_is_known_when_it_names_an_action_or_a_whole_group() -> void:
	var actions: Array = [&"attack", &"move_up", &"move_left", &"move_down", &"move_right"]
	assert_bool(HelpText.is_known("attack", actions)).is_true()
	assert_bool(HelpText.is_known("move", actions)).is_true()
	assert_bool(HelpText.is_known("slots", actions)).override_failure_message("no number keys in this map").is_false()
	assert_bool(HelpText.is_known("sword", actions)).is_false()


func test_topics_come_in_their_order_ties_by_id() -> void:
	var topics: Array = [
		{"id": "c", "order": 3}, {"id": "b", "order": 1}, {"id": "a", "order": 3}, {"id": "d", "order": 2},
	]
	var ids: Array = HelpText.in_order(topics).map(func(topic: Dictionary) -> String: return topic["id"])
	assert_array(ids).is_equal(["b", "d", "a", "c"])
	assert_array(topics.map(func(topic: Dictionary) -> String: return topic["id"])).override_failure_message("the list given is left as it was").is_equal(["c", "b", "a", "d"])


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	return event


func _mouse(button: MouseButton) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	return event


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	return event
