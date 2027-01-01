extends "res://tests/test_case.gd"
## The sounds the game plays before real recordings exist.

const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")


func test_every_named_sound_has_a_playable_clip() -> void:
	for sound_name in Sounds.NAMES:
		var stream: AudioStream = Sounds.stream(sound_name)
		assert_true(stream != null, "%s has a stream" % sound_name)
		if stream != null:
			# Several takes in turn have no length of their own.
			var clip: AudioStream = stream.get_stream(0) if stream is AudioStreamRandomizer else stream
			assert_true(clip.get_length() > 0.0, "%s has a length" % sound_name)


func test_a_clip_is_built_once_and_reused() -> void:
	assert_true(Sounds.stream("deer_snort") == Sounds.stream("deer_snort"), "same object both times")


func test_an_unknown_name_gives_nothing() -> void:
	assert_true(Sounds.stream("no_such_sound") == null, "null for an unknown name")


func test_volume_adds_the_master_volume() -> void:
	var config := SoundConfig.new()
	config.master_volume_db = -2.0
	config.deer_crash_volume_db = -5.0
	assert_almost(Sounds.volume_db("deer_crash", config), -7.0, 0.001, "crash volume plus master")


func test_each_deer_sound_has_its_own_full_volume_range() -> void:
	var config := SoundConfig.new()
	for sound_name in ["deer_hoof", "deer_snort", "deer_crash", "deer_hit", "deer_heal"]:
		assert_true(Sounds.full_volume_tiles(sound_name, config) > 0.0, "%s has a range" % sound_name)
	assert_true(Sounds.full_volume_tiles("deer_hoof", config) < Sounds.full_volume_tiles("deer_snort", config),
		"hooves are loud only closer than the warning snort")


func test_the_keep_awake_loop_is_silent_and_stays_inside_its_samples() -> void:
	var wav: AudioStreamWAV = Sounds.silence()
	var samples := wav.data.size() / 2
	assert_eq(wav.data.count(0), wav.data.size(), "all zeros")
	assert_true(wav.loop_end < samples, "the loop ends on a real sample, so it does not click")


func test_without_a_recording_there_is_none() -> void:
	assert_true(Sounds.recorded("deer_hit", "user://nowhere/") == null)


func test_a_recorded_sound_is_the_one_in_the_game() -> void:
	# The deer's hit has been recorded; a sound not recorded is built in code.
	assert_true(Sounds.stream("deer_hit").resource_path.begins_with("res://assets/audio/"), "the file")
	assert_eq(Sounds.stream("text_tick").resource_path, "", "the stand-in")


func test_the_hoof_takes_are_all_played() -> void:
	var stream: AudioStream = Sounds.stream("deer_hoof")
	assert_true(stream is AudioStreamRandomizer, "several takes")
	if stream is AudioStreamRandomizer:
		assert_eq(stream.streams_count, 3)


func test_a_recorded_loop_repeats() -> void:
	var stream: AudioStream = Sounds.stream("guardian_turn")
	assert_true(stream is AudioStreamWAV and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "loops")


func test_the_comics_loops_repeat_and_its_one_shots_do_not() -> void:
	for sound: String in ["dusk_loop", "morning_birds", "drip", "leaf_ash"]:
		var wav := Sounds.stream(sound) as AudioStreamWAV
		assert_true(wav != null, sound)
		var loops: bool = sound in ["dusk_loop", "morning_birds"]
		assert_eq(wav.loop_mode == AudioStreamWAV.LOOP_FORWARD, loops, sound)
