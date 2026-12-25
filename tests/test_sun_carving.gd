extends "res://tests/test_case.gd"
## A sun carving in a real game: the gold cone opens its sealed wall, the pale
## cone doesn't, and a wall in the way hides it.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
const RayFan := preload("res://systems/vision/ray_fan.gd")
const FIXTURE := "user://carving_fixture"

var _saved_fade := 0.0


func _before() -> void:
	_saved_fade = ConfigStore.level.map_fade_seconds
	var dir := ProjectSettings.globalize_path(FIXTURE)
	DirAccess.make_dir_recursive_absolute(dir)
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	# Ulun starts at P in a long hall, the carving at the far end on the left wall
	# of a side nook, a sealed wall D blocking the way into a second room.
	_write("hall.txt", "##########\n#P.......*\n#........D\n##########\n")
	_write("hall.json", '{"carvings": [{"at": [2, 10], "opens": [[3, 10]]}]}')


func _write(file: String, text: String) -> void:
	var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _game() -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "hall"
	game.levels_dir = ProjectSettings.globalize_path(FIXTURE)
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _wait(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame


func _look_right_at_carving(game: Node) -> void:
	# Stand 3 tiles from the carving's face and look straight at it (east).
	game.ulun.teleport(Grid.world_position(Vector2i(6, 1)))
	game.ulun.look.hold = Vector2.RIGHT
	await _wait(0.4)


func _carving(game: Node) -> Node:
	return game.get_tree().get_nodes_in_group("carvings")[0]


func test_the_carving_faces_the_floor_and_links_to_its_sealed_wall() -> void:
	_before()
	var game := await _game()
	var carving := _carving(game)
	assert_eq(carving.cell, Vector2i(9, 1), "at the '*'")
	assert_eq(carving.face, Vector2(-1, 0), "its face looks into the hall")
	assert_eq(carving.walls.size(), 1, "linked to the one sealed wall")
	assert_eq(carving.walls[0].cell, Vector2i(9, 2), "the 'D' cell")
	await _stop(game)


func test_the_gold_cone_resting_on_the_carving_opens_the_wall() -> void:
	_before()
	var game := await _game()
	game.story.set_flag("has_sword")
	await _look_right_at_carving(game)
	await _wait(1.5)
	var carving := _carving(game)
	assert_true(carving.timer.is_open, "the carving opened")
	assert_true(carving.is_lit, "it glows")
	assert_true(game.story.has(game.carving_flag(carving)), "the game remembers it")
	await _wait(ConfigStore.vision.door_open_seconds + 0.3)
	assert_eq(carving.walls[0].collision_layer, 0, "the wall no longer blocks")
	# Ulun can walk through where the wall was.
	game.ulun.teleport(Grid.world_position(Vector2i(8, 2)))
	var through: Array[Vector3] = [Grid.world_position(Vector2i(9, 2))]
	game.ulun.walk_along(through)
	await _wait(1.0)
	assert_true(game.ulun.global_position.x > 9.3, "he walked through (x %s)" % game.ulun.global_position.x)
	await _stop(game)


func test_the_pale_cone_never_opens_it() -> void:
	_before()
	var game := await _game()
	await _look_right_at_carving(game)
	await _wait(2.0)
	assert_false(_carving(game).timer.is_open, "still shut")
	assert_true(_carving(game).walls[0].collision_layer != 0, "the wall still blocks")
	await _stop(game)


func test_an_opened_carving_stays_open_when_the_map_is_rebuilt() -> void:
	_before()
	var game := await _game()
	game.story.set_flag("has_sword")
	await _look_right_at_carving(game)
	await _wait(1.5)
	game._exit_overrides = {Vector2i(0, 0): "R"}
	game.story.set_flag("x")
	game.companion.exits.clear()
	game.map_root.remove_child(game.level_root)
	game.level_root.queue_free()
	game._build_level()
	await tree.process_frame
	var carving := _carving(game)
	assert_true(carving.is_lit, "the rebuilt carving still glows")
	assert_true(carving.walls[0].is_open, "and its wall is open")
	await _stop(game)


func test_a_carving_in_range_straight_ahead_is_seen_and_one_behind_a_wall_is_not() -> void:
	var grid := Grid.parse("P.........*\n", "t")
	var visibility: RefCounted = Visibility.new()
	var config: Resource = ConfigStore.vision
	RayFan.scan(GridCaster.new(grid), visibility, Vector2(0.5, 0.5), 0.0, config)
	var point := Vector2(9.5, 0.5) # in front of a carving 9 tiles away: out of the 8-tile range
	assert_false(visibility.is_point_visible(point), "10 tiles away is out of an 8-tile range")
	var near := Grid.parse("P......*\n", "t")
	RayFan.scan(GridCaster.new(near), visibility, Vector2(0.5, 0.5), 0.0, config)
	assert_true(visibility.is_point_visible(Vector2(6.5, 0.5)), "within range and clear")
	var walled := Grid.parse("P..#...*\n", "t")
	RayFan.scan(GridCaster.new(walled), visibility, Vector2(0.5, 0.5), 0.0, config)
	assert_false(visibility.is_point_visible(Vector2(6.5, 0.5)), "behind a wall it is not seen")
