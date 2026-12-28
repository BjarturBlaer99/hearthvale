extends GdUnitTestSuite
## MusicTracks (the music plan, 2026-12-01): which track of xDeviruchi's pack each tune plays,
## its loop in samples, its gain, and the baked tune played when the pack's file is missing.

const RULES: Dictionary = {
	"id": "music",
	"folder": "res://audio/music/xdeviruchi",
	"rate": 44100,
	"tunes": {
		"village": {"track": "Town.ogg", "loop_start": 44100, "loop_length": 88200, "gain_db": -3.5},
		"title": {"track": "Title.ogg", "loop_start": 0, "loop_length": 0, "baked": "village"},
		"road": {"track": "Road.ogg", "plays": "baked"},
	},
}


func test_it_reads_each_tune() -> void:
	var tracks: MusicTracks = MusicTracks.new(RULES)
	assert_array(tracks.tunes()).is_equal([&"road", &"title", &"village"])
	assert_str(tracks.path_of(&"village")).is_equal("res://audio/music/xdeviruchi/Town.ogg")
	assert_float(tracks.loop_start_seconds(&"village")).is_equal(1.0)
	assert_int(tracks.loop_end(&"village")).is_equal(132300)
	assert_float(tracks.gain_db(&"village")).is_equal(-3.5)
	assert_that(tracks.baked_of(&"village")).override_failure_message("its own baked tune").is_equal(&"village")
	assert_that(tracks.baked_of(&"title")).is_equal(&"village")
	assert_bool(tracks.plays_baked(&"road")).override_failure_message("told to play its baked tune").is_true()
	assert_bool(tracks.plays_baked(&"title")).override_failure_message("naming one to fall back on is not that").is_false()
	assert_int(tracks.loop_end(&"title")).override_failure_message("0: the whole file loops").is_equal(0)


func test_a_tune_it_doesnt_know_falls_back_to_its_own_baked_tune() -> void:
	var tracks: MusicTracks = MusicTracks.new(RULES)
	assert_bool(tracks.has_tune(&"cellar")).is_false()
	assert_str(tracks.path_of(&"cellar")).is_empty()
	assert_that(tracks.baked_of(&"cellar")).is_equal(&"cellar")
	assert_float(tracks.gain_db(&"cellar")).is_equal(0.0)


func test_good_rules_have_no_problems() -> void:
	assert_array(Array(MusicTracks.problems(RULES))).is_empty()


func test_bad_rules_are_named() -> void:
	var bad: Dictionary = RULES.duplicate(true)
	bad["folder"] = "C:/music"
	bad["tunes"]["village"]["track"] = "Town.wav"
	bad["tunes"]["village"]["loop_start"] = -1
	bad["tunes"]["village"]["loop_length"] = 1.5
	bad["tunes"]["village"]["gain_db"] = 40
	bad["tunes"]["title"]["baked"] = 3
	bad["tunes"]["road"]["plays"] = "pack"
	var problems: String = "\n".join(MusicTracks.problems(bad))
	assert_str(problems).contains("'folder'").contains("'track'").contains("'loop_start' must not be below 0") \
		.contains("'loop_length' must be a whole number").contains("'gain_db'").contains("'baked'").contains("'plays' can only say")
	assert_array(Array(MusicTracks.problems({"folder": "res://x", "tunes": {}}))).is_not_empty()


func test_the_games_music_rules_are_read_without_problems() -> void:
	assert_array(Array(MusicTracks.problems(DataRegistry.get_rules(&"music")))).is_empty()
	assert_array(Array(DataRegistry.errors)).is_empty()
