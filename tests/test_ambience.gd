extends "res://tests/test_case.gd"
## The background sounds: fading between maps, and the river by distance.

const Ambience := preload("res://scripts/audio/ambience.gd")


func _new(sounds: Array[String], water: Array[Vector2i]) -> Node:
	var ambience: Node = Ambience.new()
	tree.root.add_child(ambience)
	ambience.play(sounds)
	ambience.set_water(water)
	return ambience


func _settle(ambience: Node, at: Vector2) -> void:
	for i in 400:
		ambience.listen(at, 1.0 / 60.0)


func test_the_river_is_quieter_far_from_the_water() -> void:
	var ambience := _new(["stream_loop", "wood_wind_loop"], [Vector2i(0, 0)])
	var volumes := []
	for x in [1.0, 6.0, 12.0, 40.0]:
		_settle(ambience, Vector2(x, 0.5))
		volumes.append(ambience.playing["stream_loop"].volume_db)
		assert_almost(ambience.playing["wood_wind_loop"].volume_db, ConfigStore.sound.wood_wind_loop_volume_db, 0.01, "the wind is the same everywhere")
	assert_almost(volumes[0], ConfigStore.sound.stream_loop_volume_db, 0.01, "full volume on the bank")
	assert_true(volumes[0] > volumes[1] and volumes[1] > volumes[2] and volumes[2] > volumes[3], "quieter each time: %s" % str(volumes))
	assert_almost(volumes[3], Ambience.SILENT_DB, 0.01, "silent far away")
	ambience.free()


func test_a_sound_the_next_map_lacks_fades_out_and_goes() -> void:
	var ambience := _new(["stream_loop"], [Vector2i(0, 0)])
	_settle(ambience, Vector2(1, 0.5))
	var player: Node = ambience.playing["stream_loop"]
	ambience.play([] as Array[String])
	ambience.listen(Vector2(1, 0.5), 0.1)
	assert_false(player.is_queued_for_deletion(), "still fading")
	_settle(ambience, Vector2(1, 0.5))
	assert_true(player.is_queued_for_deletion(), "gone")
	ambience.free()


func test_leaving_the_river_never_makes_it_louder() -> void:
	var ambience := _new(["stream_loop"], [Vector2i(0, 0)])
	_settle(ambience, Vector2(9, 0.5))
	var player: Node = ambience.playing["stream_loop"]
	var before: float = player.volume_db
	assert_true(before < ConfigStore.sound.stream_loop_volume_db - 1.0, "setup: far from the water")
	ambience.play([] as Array[String])
	ambience.set_water([] as Array[Vector2i])
	for i in 60:
		ambience.listen(Vector2(9, 0.5), 1.0 / 60.0)
		assert_true(player.volume_db <= before + 0.001, "quieter all the way")
	ambience.free()


func test_the_river_plays_once_after_a_walk_into_the_wood_and_back() -> void:
	var ambience := _new(["stream_loop"], [Vector2i(0, 0)])
	_settle(ambience, Vector2(1, 0.5))
	for names: Array[String] in [["stream_loop", "wood_wind_loop"] as Array[String], ["stream_loop"] as Array[String]]:
		ambience.play(names)
		ambience.listen(Vector2(1, 0.5), 0.1)
		var rivers := ambience.get_children().filter(func(player: Node) -> bool: return player.get_meta("sound") == "stream_loop")
		assert_eq(rivers.size(), 1, "one river going")
	ambience.free()
