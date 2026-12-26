extends "res://tests/test_case.gd"
## The sounds the game plays before real recordings exist.

const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")


func test_every_named_sound_has_a_playable_clip() -> void:
	for sound_name in Sounds.NAMES:
		var stream: AudioStream = Sounds.stream(sound_name)
		assert_true(stream != null, "%s has a stream" % sound_name)
		if stream != null:
			assert_true(stream.get_length() > 0.0, "%s has a length" % sound_name)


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
