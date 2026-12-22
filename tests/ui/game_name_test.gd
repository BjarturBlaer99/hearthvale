extends GdUnitTestSuite
## The game is called Tabbyhollow (2026-12-04; docs/progress/tabbyhollow-rename-plan.md): the title
## screen and the window say so, and the village keeps its name. The player's saves stay where
## they were: user:// is still the folder the name Hearthvale gave it, by a custom folder of that
## name, so nothing is moved. Reads names and paths only; no file is opened.

const TITLE: String = "res://ui/title_screen.tscn"
## Where Godot kept user:// on Windows while the game was named Hearthvale.
const OLD_FOLDER: String = "Godot/app_userdata/Hearthvale"


func test_the_title_screen_shows_the_new_name() -> void:
	var title: Node = (load(TITLE) as PackedScene).instantiate()
	assert_str((title.get_node(^"Title") as Label).text).is_equal("TABBYHOLLOW")
	title.free()


func test_the_project_and_its_window_are_named_tabbyhollow() -> void:
	assert_str(str(ProjectSettings.get_setting("application/config/name"))).is_equal("Tabbyhollow")


func test_user_folder_is_kept_where_the_saves_are() -> void:
	assert_bool(bool(ProjectSettings.get_setting("application/config/use_custom_user_dir"))).is_true()
	assert_str(str(ProjectSettings.get_setting("application/config/custom_user_dir_name"))).is_equal(OLD_FOLDER)
	if OS.get_name() != "Windows":
		return
	var appdata: String = OS.get_environment("APPDATA").replace("\\", "/")
	assert_str(OS.get_user_data_dir()).is_equal(appdata.path_join(OLD_FOLDER))
	assert_str(ProjectSettings.globalize_path(SaveSystem.slot_path(SaveSystem.GAME_SLOT))) \
			.is_equal(appdata.path_join(OLD_FOLDER).path_join("saves/wasteland/slot_1.json"))
	# The new game's saves are in a folder of their own inside it (the wasteland pivot's N4); the
	# cosy game's save lies beside that folder, where it always was, and is never touched
	# (tests/autoload/wasteland_save_test.gd).
	assert_str(ProjectSettings.globalize_path(SaveSystem.COSY_DIR)).is_equal(appdata.path_join(OLD_FOLDER).path_join("saves"))


func test_the_village_keeps_its_name() -> void:
	var village: Node = (load("res://world/areas/village/village.tscn") as PackedScene).instantiate()
	assert_str(str(village.get(&"area_name"))).is_equal("Hearthvale")
	village.free()
