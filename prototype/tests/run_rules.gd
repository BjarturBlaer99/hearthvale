extends SceneTree
## Starts the checks once the game's own nodes exist.
##   godot --headless --path prototype --fixed-fps 60 -s res://tests/run_rules.gd     (exit code 0 = all well)


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	root.add_child(load("res://tests/rules.gd").new())
