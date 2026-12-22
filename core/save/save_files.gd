class_name SaveFiles
extends RefCounted
## The files of a save slot, and what can be read from one (pure). A save is written beside
## its place first and put there only when it is whole, and the save that was there is kept as a
## backup, so a write that is cut short (the power, a full disk, the game closed) never costs
## the game:
##   slot_1.json          the save
##   slot_1.json.tmp      the save being written; never read
##   slot_1.backup.json   the save before the last
## SaveSystem does the writing and the reading; this says where, and whether what was read is a
## save this game can use.
##
## Since the wasteland pivot (N4, 2026-12-22) the game's saves are in a folder of their own
## inside the save folder (GAME_FOLDER), and the cosy game's save, which lies directly in the
## save folder, is kept apart: nothing writes, moves or removes a file there (is_kept_apart).

## The folder, inside the save folder, that holds the new game's saves.
const GAME_FOLDER: String = "wasteland"
## What a save of the new game says it is (its "game").
const GAME_MARK: String = "wasteland"


## The folder the new game's saves are in, given the save folder (`saves`).
static func game_dir(saves: String) -> String:
	return saves.path_join(GAME_FOLDER)


## Whether `path` is a file kept apart: one that lies directly in `kept_dir` (the cosy game's
## save, its backup, a save of it half written). A file in a folder inside `kept_dir` is not.
## Paths are compared as written, but for case and for "." and ".." steps.
static func is_kept_apart(path: String, kept_dir: String) -> bool:
	if kept_dir.strip_edges().is_empty():
		return false
	return _plain(path.get_base_dir()) == _plain(kept_dir)


static func _plain(dir: String) -> String:
	return dir.replace("\\", "/").simplify_path().trim_suffix("/").to_lower()


## The file a save is written to before it is put in the place of `path`.
static func temp_path(path: String) -> String:
	return path + ".tmp"


## The file the save that was at `path` is kept in when a new one is written.
static func backup_path(path: String) -> String:
	return "%s.backup.%s" % [path.get_basename(), path.get_extension()]


## What is wrong with `text` as a save: OK if it is one this game can load, ERR_PARSE_ERROR if
## it isn't a save at all (cut short, empty, not JSON), ERR_INVALID_DATA if its version is one
## this game doesn't know (`newest` is the newest it does).
static func problem(text: String, newest: int) -> Error:
	if text.strip_edges().is_empty():
		return ERR_PARSE_ERROR
	var json: JSON = JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return ERR_PARSE_ERROR
	var version: int = int((json.data as Dictionary).get("version", 0))
	return OK if version >= 1 and version <= newest else ERR_INVALID_DATA


## The save in `text` as it was written, or {} if it can't be used (problem()).
static func read(text: String, newest: int) -> Dictionary:
	if problem(text, newest) != OK:
		return {}
	return JSON.parse_string(text)
