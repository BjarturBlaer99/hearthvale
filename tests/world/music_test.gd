extends GdUnitTestSuite
## The music from xDeviruchi's pack (docs/progress/music-pack-plan.md): every tune the game
## asks for has a track in data/rules/music.json and loads; the pack's file plays where it is
## here (it is kept out of git, so a clone may not have it) and the baked tune where it isn't;
## the tool never writes in the pack's folder; the credit is on the title and the ending.

const TITLE: String = "res://ui/title_screen.tscn"
const ENDING: String = "res://ui/ending_screen.tscn"
const CRYPT: String = "res://world/areas/crypt/crypt.tscn"
const TOOL: String = "res://tools/audio/make_audio.gd"
## A folder with no music in it.
const NOWHERE: String = "res://tests/fixtures/no_music_here"

var _shown: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Audio.play_music(&"")


func after_test() -> void:
	if is_instance_valid(_shown):
		_shown.free()
	_shown = null
	Audio.pack_folder = ""
	Audio.play_music(&"")
	GameState.clear()


func test_every_tune_has_a_track_and_every_track_a_tune() -> void:
	var named: Array = Array(Audio.tracks().tunes()).map(func(id: StringName) -> String: return String(id))
	var tunes: Array = Array(Audio.MUSIC).map(func(id: StringName) -> String: return String(id))
	named.sort()
	tunes.sort()
	assert_array(named).is_equal(tunes)


func test_every_tune_loads_from_the_pack_or_as_its_baked_tune() -> void:
	var songs: Dictionary = (load(TOOL) as GDScript).get_script_constant_map()["SONGS"]
	for id: StringName in Audio.MUSIC:
		var baked: StringName = Audio.tracks().baked_of(id)
		assert_bool(songs.has(String(baked))).override_failure_message("%s falls back to %s, which the tool bakes" % [id, baked]).is_true()
		assert_object(Audio.baked_stream(baked)).override_failure_message("audio/music/%s.wav" % baked).is_not_null()
		var stream: AudioStream = Audio.music_stream(id)
		assert_object(stream).override_failure_message("%s loads" % id).is_not_null()
		assert_float(stream.get_length()).override_failure_message("%s is a tune of some length" % id).is_greater(10.0)


func test_the_packs_files_that_are_here_loop_where_the_data_says() -> void:
	var tracks: MusicTracks = Audio.tracks()
	for id: StringName in Audio.MUSIC:
		var pack: AudioStreamOggVorbis = Audio.pack_stream(id)
		if pack == null:
			continue
		assert_bool(pack.loop).override_failure_message("%s loops" % id).is_true()
		assert_float(pack.loop_offset).override_failure_message("%s's loop begins after its intro" % id).is_equal_approx(tracks.loop_start_seconds(id), 0.0001)
		assert_float(pack.get_length()).override_failure_message("%s holds its whole loop" % id) \
			.is_greater_equal(float(tracks.loop_end(id)) / tracks.rate - 0.01)


func test_a_tune_whose_pack_file_is_missing_plays_its_baked_tune() -> void:
	Audio.pack_folder = NOWHERE
	assert_object(Audio.pack_stream(&"title")).is_null()
	assert_bool(Audio.play_music(&"title")).is_true()
	assert_that(Audio.current_music).is_equal(&"title")
	assert_bool(Audio.playing_pack).override_failure_message("no pack here: the baked tune").is_false()
	assert_object(Audio.music_stream(&"title")).is_same(Audio.baked_stream(&"title"))
	assert_object(Audio.music_stream(&"ending")).override_failure_message("the ending goes back to the title's").is_same(Audio.baked_stream(&"title"))
	assert_object(Audio.music_stream(&"final_boss")).is_same(Audio.baked_stream(&"boss"))


func test_a_tune_whose_pack_file_is_here_plays_it() -> void:
	var found: StringName = &""
	for id: StringName in Audio.MUSIC:
		if Audio.pack_stream(id) != null and not Audio.tracks().plays_baked(id):
			found = id
			break
	if found == &"":
		return # This copy of the game has no pack: nothing to play from it.
	assert_bool(Audio.play_music(found)).is_true()
	assert_bool(Audio.playing_pack).is_true()
	assert_object(Audio.music_stream(found)).is_instanceof(AudioStreamOggVorbis)


func test_the_wastelands_tunes_play_with_the_pack_and_without_it() -> void:
	for folder: String in ["", NOWHERE]:
		Audio.pack_folder = folder
		for id: StringName in Audio.MUSIC:
			if not Audio.tracks().plays_baked(id):
				continue
			assert_bool(Audio.play_music(id)).is_true()
			assert_bool(Audio.playing_pack).override_failure_message("%s is the baked tune" % id).is_false()
			assert_object(Audio.music_stream(id)).is_same(Audio.baked_stream(id))


func test_the_tool_never_writes_in_the_packs_folder() -> void:
	var tool: Dictionary = (load(TOOL) as GDScript).get_script_constant_map()
	var folder: String = Audio.tracks().folder
	assert_str(folder).is_not_empty()
	assert_str(str(tool["MUSIC_DIR"])).is_not_equal(folder)
	for id: String in tool["SONGS"]:
		assert_bool(Audio.MUSIC.has(StringName(id))).override_failure_message("%s is a tune the game has" % id).is_true()
		assert_str(id).override_failure_message("a baked tune is a file of its own in audio/music").not_contains("/")
	var source: String = FileAccess.get_file_as_string(TOOL)
	assert_str(source).override_failure_message("the tool names no file of the pack").not_contains(folder.get_file())


func test_the_title_the_ending_and_the_last_fight_have_their_own_tunes() -> void:
	_shown = (load(TITLE) as PackedScene).instantiate()
	get_tree().root.add_child(_shown)
	assert_that(Audio.current_music).is_equal(&"title")
	assert_str((_shown.get_node(^"Credit") as Label).text).is_equal(MusicTracks.CREDIT)
	_shown.free()
	_shown = (load(ENDING) as PackedScene).instantiate()
	get_tree().root.add_child(_shown)
	assert_that(Audio.current_music).is_equal(&"ending")
	assert_str((_shown.get_node(^"Credit") as Label).text).is_equal(MusicTracks.CREDIT)
	_shown.free()
	var crypt: Node = (load(CRYPT) as PackedScene).instantiate()
	var shade: ArenaBoss = crypt.get_node(^"Interactables/Shade")
	assert_that(shade.fight_music).is_equal(&"final_boss")
	crypt.free()
