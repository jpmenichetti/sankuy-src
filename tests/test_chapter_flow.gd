extends "res://tests/test_case.gd"
## The Siltikalun chapter in the real game scene: out of the village, over the
## river and through the grey wood.

const GAME := "res://scenes/game.tscn"
const Loader := preload("res://scripts/level/map_loader.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")
const Water := preload("res://scripts/props/water.gd")

## The story when Ulun comes out of the well and has heard Kalnal.
const AFTER_INTRO := ["has_sword", "ruins_collapsed", "seen:village_kalnal_after", "visited:farm", "visited:village"]

var _saved_fade := 0.0


func _game(map_name: String, flags: Array) -> Node:
	MessageOverlay.clear_all()
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
	for flag in flags:
		game.story.set_flag(flag)
	tree.root.add_child(game)
	await _frames(2)
	return game


func _stop(game: Node) -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _stand_on(game: Node, cell: Vector2i) -> void:
	game.ulun.teleport(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


## Every cell that can be walked to from `start` without stepping on `closed`.
func _reachable(grid: RefCounted, start: Vector2i, closed: Callable = func(_cell: Vector2i) -> bool: return false) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if not seen.has(next) and grid.is_open_floor(next) and not closed.call(next):
				seen[next] = true
				queue.append(next)
	return seen


func test_the_chapters_maps_have_no_messages() -> void:
	for map_name in ["river"]:
		assert_eq(Loader.load_map(map_name)["messages"], [] as Array[String], map_name)


func test_the_village_opens_to_the_east_after_kalnals_scene() -> void:
	var game := await _game("village", ["has_sword", "visited:village"])
	_stand_on(game, Vector2i(36, 11))
	game.ulun.velocity = Vector3.ZERO
	assert_eq(game._exit_overrides.get(Vector2i(37, 11)), "-", "a fence closes the road")
	_stand_on(game, Vector2i(37, 11))
	await _frames(10)
	assert_eq(game.level_name, "village", "and it leads nowhere yet")
	_stand_on(game, Vector2i(30, 11))
	game.story.set_flag("seen:village_kalnal_after")
	assert_false(game._exit_overrides.has(Vector2i(37, 11)), "the fence is gone")
	_stand_on(game, Vector2i(37, 11))
	await _frames(20)
	assert_eq(game.level_name, "river", "the road leads to the river")
	await _stop(game)


func test_nobody_reaches_the_stones_without_hearing_kalnal() -> void:
	var loaded := Loader.load_map("river")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var trigger: Dictionary = companion.triggers[0]
	var inside := func(cell: Vector2i) -> bool: return Rect2i(trigger["min"], trigger["max"] - trigger["min"] + Vector2i.ONE).has_point(cell)
	var start: Vector2i = companion.arrivals["from_village"]
	var far: Vector2i = companion.arrivals["from_wood"]
	assert_true(_reachable(grid, start).has(far), "the stones lead across")
	assert_false(_reachable(grid, start, inside).keys().any(func(cell: Vector2i) -> bool: return grid.tile_at(cell.x, cell.y) == "o"), "only through the scene's cells")


func test_kalnal_is_in_the_village_or_at_the_river_and_never_both() -> void:
	for flags in [[], ["has_sword"], AFTER_INTRO, AFTER_INTRO + ["seen:river_kalnal"]]:
		var places := ["village", "river"].filter(func(map_name: String) -> bool:
			return Loader.load_map(map_name)["companion"].npcs.any(func(entry: Dictionary) -> bool:
				return entry["id"] == "Kalnal" and _story(flags).passes(entry["when"], entry["unless"])))
		assert_eq(places.size(), 1, "one place with %s: %s" % [flags, places])


func test_kalnal_speaks_before_the_crossing_and_the_way_leads_on() -> void:
	var game := await _game("river@from_village", AFTER_INTRO)
	assert_eq(game.companion.time_of_day, "morning", "morning light")
	_stand_on(game, Vector2i(13, 11))
	await _frames(3)
	assert_eq(game.runner.current_scene, "river_kalnal", "his scene")
	game.runner.skip()
	await _frames(3)
	assert_true(game.story.seen("river_kalnal"), "seen")
	# Over the stones on foot, from one bank to the other.
	var way: Array[Vector3] = []
	for cell in [Vector2i(17, 11), Vector2i(18, 11), Vector2i(18, 10), Vector2i(21, 10), Vector2i(21, 11), Vector2i(24, 11)]:
		way.append(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))
	game.ulun.walk_along(way)
	for i in 600:
		await tree.physics_frame
		if not game.ulun.is_walking():
			break
	assert_true(game.ulun.global_position.x > 24.0, "he gets across: %s" % game.ulun.global_position)
	await _stop(game)


func test_the_water_is_as_grey_as_the_map_says_and_keeps_it() -> void:
	var game := await _game("river", AFTER_INTRO)
	var water: MeshInstance3D = game.level_root.find_children("Water*", "MeshInstance3D", true, false)[0]
	assert_almost(water.mesh.material.get_shader_parameter("grey"), 0.55, 0.001, "half grey")
	Water.set_grey(game.level_root, 0.0)
	assert_almost(water.mesh.material.get_shader_parameter("grey"), 0.0, 0.001, "and it can clear")
	assert_eq(game._ambience.playing.keys(), ["stream_loop"], "the stream is heard")
	game.load_map("village", "from_river")
	assert_eq(game._ambience.playing.keys(), [], "and stops in the village")
	await _stop(game)
