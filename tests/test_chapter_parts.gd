extends "res://tests/test_case.gd"
## The F8 test key: every part of the chapter opens with the story a player
## would have there.

const GAME := "res://scenes/game.tscn"
const Parts := preload("res://scripts/story/chapter_parts.gd")

var _saved_fade := 0.0


func _game() -> Node:
	MessageOverlay.clear_all()
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	var game: Node = load(GAME).instantiate()
	game.level_name = "test_field"
	tree.root.add_child(game)
	await _frames(2)
	return game


func _stop(game: Node) -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	ConfigStore.debug.dev_tools_enabled = true
	Engine.time_scale = 1.0
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _stand_on(game: Node, line: int, column: int) -> void:
	game.ulun.teleport(Vector3(column - 0.5, 0.0, line - 0.5))


func _flags_of(part: Dictionary) -> Array:
	var out: Array = part["flags"].duplicate()
	if not "visited:" + part["map"] in out:
		out.append("visited:" + part["map"])
	out.sort()
	return out


func test_every_part_opens_on_open_floor_with_no_messages_whatever_came_before() -> void:
	var chapter := Parts.load_file()
	assert_eq(chapter.errors, [] as Array[String], "the file is clean")
	var game := await _game()
	game.story.set_flag("seen:something_else")
	game.story.set_flag("chest:somewhere")
	for round in 2:
		for part in chapter.parts:
			game.ulun.health.take(1)
			MessageOverlay.clear_all()
			assert_true(DevKeys.next_part(), "F8")
			assert_eq(game.level_name, part["map"], part["name"])
			assert_eq(_story_flags(game), _flags_of(part), "%s: only its own story" % part["name"])
			var cell := Vector2i(floori(game.ulun.global_position.x), floori(game.ulun.global_position.z))
			assert_true(game.grid.is_open_floor(cell), "%s: on open floor" % part["name"])
			assert_true(game.can_attack(), "%s: with the sword" % part["name"])
			assert_eq(game.ulun.health.hearts, ConfigStore.combat.max_hearts, "%s: full hearts" % part["name"])
			assert_eq(MessageOverlay.lines().size(), 1, "%s: only its name on screen: %s" % [part["name"], MessageOverlay.lines()])
			await _frames(4)
	await _stop(game)


func test_f9_starts_inside_the_shrine_and_f8_goes_on_from_there() -> void:
	var parts: Array = Parts.load_file().parts
	var game := await _game()
	assert_true(DevKeys.start_in_shrine(), "F9")
	assert_eq(game.level_name, "siltikalun")
	assert_eq(MessageOverlay.lines().size(), 1, "one message, its name")
	var at: int = game._part
	assert_eq(parts[at]["name"], "Inside the shrine")
	assert_eq(_story_flags(game), _flags_of(parts[at]), "with the story up to there")
	await _frames(4)
	DevKeys.next_part()
	assert_eq(game._part, at + 1, "F8 goes on")
	ConfigStore.debug.dev_tools_enabled = false
	assert_false(DevKeys.start_in_shrine(), "nothing with the test tools off")
	await _stop(game)


func test_with_the_test_tools_off_the_key_does_nothing() -> void:
	var game := await _game()
	ConfigStore.debug.dev_tools_enabled = false
	assert_false(DevKeys.next_part(), "nothing")
	assert_eq(game.level_name, "test_field", "same map")
	await _stop(game)


## Plays the chapter from its first part and compares the story on the way.
func test_playing_through_gives_the_same_story_as_the_parts() -> void:
	var parts: Array = Parts.load_file().parts
	var game := await _game()
	DevKeys.next_part()
	await _frames(3)
	assert_eq(game.runner.current_scene, "village_kalnal_after", "Kalnal at the well")
	game.runner.skip()
	_stand_on(game, 12, 38)
	await _frames(20)
	assert_eq(_story_flags(game), _flags_of(parts[1]), "arriving at the river")
	_stand_on(game, 12, 14)
	await _frames(3)
	game.runner.skip()
	_stand_on(game, 12, 36)
	await _frames(20)
	assert_eq(_story_flags(game), _flags_of(parts[2]), "arriving in the wood")
	_stand_on(game, 14, 8)
	await _frames(3)
	game.runner.skip()
	await _frames(3)
	_heal_all(game, ["stag"])
	await _frames(ceili(ConfigStore.herd.heal_scene_seconds * 60.0) + 5)
	game.runner.skip()
	_stand_on(game, 14, 24)
	await _frames(3)
	assert_eq(_story_flags(game), _flags_of(parts[3]), "before the herd")
	_heal_all(game, ["leader", "second", "third"])
	await _frames(3)
	assert_eq(_story_flags(game), _flags_of(parts[4]), "at the door")
	await _stop(game)


## The story so far, without the markers that only say which speakers have
## already had their icon pop up: a jumped-to part may show those again.
func _story_flags(game: Node) -> Array[String]:
	var out: Array[String] = []
	out.assign(game.story.all_flags().filter(func(flag: String) -> bool: return not flag.begins_with("met:")))
	return out


func _heal_all(game: Node, ids: Array) -> void:
	for deer in game.deer_root.get_children():
		if deer.id in ids:
			for i in ConfigStore.deer.hits_to_heal:
				deer.receive_hit(deer.global_position + Vector3(0, 0, 1))
