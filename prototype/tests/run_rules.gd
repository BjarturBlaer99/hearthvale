extends SceneTree
## Starts the checks once the game's own nodes exist.
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/run_rules.gd     (exit code 0 = all well)
##   ... -- part=2     (a third of them; the three can run side by side)


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var rules: Node = load("res://tests/rules.gd").new()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("part="):
			rules.part = int(a.trim_prefix("part="))
	root.add_child(rules)
