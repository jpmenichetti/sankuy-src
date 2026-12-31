extends "res://tests/chapter_case.gd"
## The music: which piece each place plays, the fades, the second layer, the
## cues and how much quieter it gets.

const Music := preload("res://scripts/audio/music.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const DeerBrain := preload("res://scripts/enemies/deer_brain.gd")
const GuardianBrain := preload("res://scripts/enemies/guardian_brain.gd")


func _player() -> Node:
	var music := Music.new()
	tree.root.add_child(music)
	music.set_process(false)
	return music


func _run(music: Node, seconds: float) -> void:
	for i in ceili(seconds / 0.05):
		music.advance(0.05)


func _free(node: Node) -> void:
	node.queue_free()
	await tree.process_frame


func _piece(map_name: String, flags: Array) -> String:
	var path := "res://levels/%s" % map_name
	var grid := Grid.parse(FileAccess.get_file_as_string(path + ".txt"), map_name + ".txt")
	var companion := Companion.parse(FileAccess.get_file_as_string(path + ".json"), grid, map_name + ".json")
	return companion.music_for(_story(flags))


func test_each_place_has_its_piece() -> void:
	var scales := ["seen:village_nay_first_scale", "seen:village_yalan_first_scale"]
	for row in [
		["farm", [], "sankan"], ["village", [], "sankan"], ["river", [], "sankan"],
		["wood", [], "grey_wood"], ["wood", ["seen:shrine_first_memory"], "sankan"],
		["ruins", [], "nilpaumpa"], ["siltikalun", [], "siltikalun"],
		["house", [], "sankan"], ["house", [scales[0]], "sankan"], ["house", scales, "house_night"],
	]:
		assert_eq(_piece(row[0], row[1]), row[2], "%s %s" % [row[0], row[1]])


func test_a_piece_that_does_not_exist_is_reported_and_silent() -> void:
	var companion := Companion.parse('{"music": "no_such_piece"}', Grid.parse("P..", "m.txt"), "m.json")
	assert_true(companion.messages.any(func(l: String) -> bool: return l.contains("no_such_piece")), str(companion.messages))
	assert_eq(companion.music_for(_story([])), "")


func test_the_same_piece_keeps_playing_and_a_new_one_fades_over_it() -> void:
	var music := _player()
	var seconds: float = ConfigStore.music.piece_fade_seconds
	music.piece = "sankan"
	_run(music, seconds)
	var first: AudioStreamPlayer = music.player_of("sankan")
	music.piece = "sankan"
	_run(music, 0.5)
	assert_true(music.player_of("sankan") == first, "not restarted")
	music.piece = "grey_wood"
	_run(music, seconds / 2.0)
	assert_eq(music.heard().size(), 2, "both while they cross")
	_run(music, seconds)
	assert_eq(music.heard(), ["grey_wood"])
	await _free(music)


func test_the_second_layer_plays_in_step_and_is_heard_when_asked() -> void:
	var music := _player()
	music.piece = "sankan"
	music.second_seconds = 1.0
	_run(music, 0.5)
	var stream: AudioStreamSynchronized = music.player_of("sankan").stream
	assert_eq(stream.stream_count, 2, "both layers in one stream")
	for i in 2:
		assert_true((stream.get_sync_stream(i) as AudioStreamOggVorbis).loop, "layer %d loops" % i)
	assert_eq(music.second_share("sankan"), 0.0, "silent at first")
	assert_true(stream.get_sync_stream_volume(1) <= Music.SILENT_DB, "really silent")
	music.second = true
	_run(music, 1.2)
	assert_eq(music.second_share("sankan"), 1.0, "heard")
	music.second = false
	_run(music, 1.2)
	assert_eq(music.second_share("sankan"), 0.0, "gone again")
	await _free(music)


func test_a_cue_takes_the_floor_and_gives_it_back() -> void:
	var music := _player()
	var config: Resource = ConfigStore.music
	music.piece = "sankan"
	_run(music, config.piece_fade_seconds)
	var place: AudioStreamPlayer = music.player_of("sankan")
	var usual := place.volume_db
	music.cue("cue_healed")
	music.cue("cue_healed")
	_run(music, config.cue_fade_seconds * 2.0)
	assert_eq(music.cue_playing(), "cue_healed")
	assert_eq(place.volume_db, Music.SILENT_DB, "the place's music stepped aside")
	await tree.process_frame
	assert_eq(music.get_child_count(), 2, "never two cues at once")
	music.end_cue("cue_healed")
	_run(music, config.cue_fade_seconds * 3.0)
	assert_eq(music.cue_playing(), "")
	assert_almost(place.volume_db, usual, 0.01, "and came back")
	await _free(music)


func test_it_keeps_playing_lower_while_the_game_is_paused() -> void:
	var music := _player()
	var config: Resource = ConfigStore.music
	music.piece = "sankan"
	_run(music, config.piece_fade_seconds)
	var usual: float = music.player_of("sankan").volume_db
	tree.paused = true
	_run(music, config.duck_fade_seconds * 2.0)
	assert_eq(music.process_mode, Node.PROCESS_MODE_ALWAYS)
	assert_true(music.player_of("sankan").playing, "still playing")
	assert_almost(music.player_of("sankan").volume_db, usual - config.pause_duck_db, 0.01, "lower")
	tree.paused = false
	await _free(music)


func test_the_wood_hunt_lowers_the_music_and_dialog_does_not_add_to_it() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer"])
	await _frames(5)
	var config: Resource = ConfigStore.music
	assert_eq(game.music.piece, "grey_wood")
	var deer: Node = tree.get_nodes_in_group("enemies").filter(func(e: Node) -> bool: return game.is_ancestor_of(e) and "brain" in e)[0]
	deer.brain.state = DeerBrain.State.CHARGING
	game._update_music()
	assert_eq(game.music.duck_db, config.hunt_duck_db, "hunted")
	game.runner.play("wood_first_deer")
	game._update_music()
	assert_eq(game.music.duck_db, maxf(config.hunt_duck_db, config.dialog_duck_db), "only the larger")
	game.runner.skip()
	deer.brain.state = DeerBrain.State.CALM
	await _frames(2)
	game._update_music()
	assert_eq(game.music.duck_db, 0.0, "back")
	await _stop(game)


func test_the_guardian_has_its_piece_while_it_fights() -> void:
	var fighting := IN_THE_SHRINE + ["seen:shrine_inscription", "seen:shrine_watching_hall_1", "seen:shrine_watching_hall_2", "seen:shrine_guardian_wakes"]
	var game := await _game("siltikalun@guardian", fighting)
	_stand_on(game, Vector2i(48, 11))
	await _frames(5)
	await tree.process_frame
	await tree.process_frame
	assert_eq(game.music.piece, "guardian")
	assert_false(game.music.second, "no drums yet")
	game.guardian_fight.guardian.brain.strikes = ConfigStore.music.guardian_second_layer_strikes
	game._update_music()
	assert_true(game.music.second, "drums at the second strike")
	game.guardian_fight.guardian.brain.state = GuardianBrain.State.HEALED
	game._update_music()
	assert_eq(game.music.piece, "siltikalun")
	await _stop(game)


func test_leaving_the_map_stops_the_cue() -> void:
	var game := await _game("farm", AFTER_INTRO)
	game.music.cue("cue_rest")
	game.load_map("village")
	assert_eq(game.music.cue_playing(), "")
	await _stop(game)


func test_a_scene_being_skipped_plays_no_cue() -> void:
	var game := await _game("farm", AFTER_INTRO)
	game.runner.skipping = true
	game._scene_cue("cue_memory")
	assert_eq(game.music.cue_playing(), "")
	game.runner.skipping = false
	game._scene_cue("cue_memory")
	assert_eq(game.music.cue_playing(), "cue_memory")
	await _stop(game)
