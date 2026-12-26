extends "res://tests/test_case.gd"
## Walking between maps in the real game scene, using small maps written to a
## fixture folder.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const FIXTURE := "user://maps_fixture"

var _saved_fade := 0.0
var _saved_dev_maps := PackedStringArray()


func _before() -> void:
	_saved_fade = ConfigStore.level.map_fade_seconds
	_saved_dev_maps = ConfigStore.debug.dev_maps
	ConfigStore.level.map_fade_seconds = 0.05
	var dir := ProjectSettings.globalize_path(FIXTURE)
	DirAccess.make_dir_recursive_absolute(dir)
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	_write("a.txt", "######\n#P.N.#\n#...>#\n######\n")
	_write("a.json", '{"title": "Map A", "npcs": [{"at": [2, 4], "id": "Ñay", "scenes": [{"scene": "hello"}]}], "exits": [{"at": [3, 5], "to": "b", "arrive": "from_a"}], "arrivals": {"back": [2, 3]}}')
	_write("b.txt", "#######\n#P....#\n#..>..#\n#######\n")
	_write("b.json", '{"arrivals": {"from_a": [3, 2]}, "exits": [{"at": [3, 4], "to": "a", "arrive": "back"}]}')
	_write("c.txt", "#####\n#P.>#\n#####\n")
	_write("c.json", '{"exits": [{"at": [2, 4], "to": "b", "when": ["door_open"], "unless": ["door_shut"], "hidden_as": "%", "closed_as": "R"}]}')
	_write("d.txt", "#####\n#P.>#\n#####\n")
	_write("d.json", '{"exits": [{"at": [2, 4], "to": "nowhere"}]}')


func _after() -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	ConfigStore.debug.dev_maps = _saved_dev_maps
	ConfigStore.debug.dev_tools_enabled = true


func _write(file: String, text: String) -> void:
	var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _game(map_name: String) -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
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


func _step_onto(game: Node, cell: Vector2i) -> void:
	game.ulun.global_position = Grid.world_position(cell)


func test_walking_onto_an_exit_loads_the_target_map_on_its_arrival() -> void:
	_before()
	var game := await _game("a")
	assert_eq(game.level_name, "a", "map a is open")
	_step_onto(game, Vector2i(4, 2))
	await _wait(0.4)
	assert_eq(game.level_name, "b", "map b is open")
	assert_eq(game.ulun.global_position, Grid.world_position(Vector2i(1, 2)), "Ulun is on the named arrival")
	assert_true(game.camera.focus_point().distance_to(game.ulun.global_position) <= ConfigStore.camera.lead_tiles + 0.05, "the camera snapped to him")
	assert_true(game.ulun.controls_enabled, "controls are back")
	await _stop(game)
	_after()


func test_the_old_maps_nodes_are_gone_and_the_new_map_has_its_villagers() -> void:
	_before()
	var game := await _game("a")
	assert_eq(tree.get_nodes_in_group("npcs").size(), 1, "map a has Ñay")
	var old_map: WeakRef = weakref(game.map_root)
	_step_onto(game, Vector2i(4, 2))
	await _wait(0.4)
	assert_true(old_map.get_ref() == null, "map a's nodes were freed")
	assert_eq(tree.get_nodes_in_group("npcs").size(), 0, "map b has no villagers")
	_step_onto(game, Vector2i(3, 2))
	await _wait(0.4)
	assert_eq(game.level_name, "a", "back on map a")
	assert_eq(game.ulun.global_position, Grid.world_position(Vector2i(2, 1)), "on the arrival called back")
	assert_eq(tree.get_nodes_in_group("npcs").size(), 1, "Ñay is there again")
	await _stop(game)
	_after()


func test_a_story_flag_set_on_one_map_is_still_set_after_going_and_coming_back() -> void:
	_before()
	var game := await _game("a")
	game.story.set_flag("beans_grey")
	_step_onto(game, Vector2i(4, 2))
	await _wait(0.4)
	_step_onto(game, Vector2i(3, 2))
	await _wait(0.4)
	assert_true(game.story.has("beans_grey"), "the flag survived two map changes")
	await _stop(game)
	_after()


func test_stepping_on_an_exit_during_the_fade_loads_the_map_only_once() -> void:
	_before()
	var game := await _game("a")
	var loads := [0]
	game.map_loaded.connect(func(_name: String) -> void: loads[0] += 1)
	_step_onto(game, Vector2i(4, 2))
	await _wait(0.03)
	_step_onto(game, Vector2i(4, 2))
	await _wait(0.4)
	assert_eq(loads[0], 1, "one load")
	await _stop(game)
	_after()


func test_an_exit_stays_hidden_until_its_flag_is_set_and_closes_when_the_unless_flag_is_set() -> void:
	_before()
	var game := await _game("c")
	var cell := Vector2i(3, 1)
	assert_true(game.level_root.get_node_or_null("Crops") != null, "drawn as its hidden tile (crops)")
	_step_onto(game, cell)
	await _wait(0.3)
	assert_eq(game.level_name, "c", "doesn't fire before the flag")
	game.story.set_flag("door_open")
	assert_true(game.level_root.get_node_or_null("Crops") == null, "drawn as itself once open")
	_step_onto(game, Vector2i(2, 1))
	await _wait(0.1)
	game.story.set_flag("door_shut")
	assert_true(game.level_root.get_node_or_null("Rock") != null, "drawn as rubble once closed")
	_step_onto(game, cell)
	await _wait(0.3)
	assert_eq(game.level_name, "c", "doesn't fire once closed")
	await _stop(game)
	_after()


func test_an_exit_to_a_map_that_does_not_exist_shows_a_message_and_ulun_stays() -> void:
	_before()
	var game := await _game("d")
	_step_onto(game, Vector2i(3, 1))
	await _wait(0.3)
	assert_eq(game.level_name, "d", "still on map d")
	assert_eq(game.ulun.global_position, Grid.world_position(Vector2i(3, 1)), "Ulun stayed")
	assert_true(MessageOverlay.lines().any(func(l: String) -> bool: return l.contains("nowhere")), "a message names the map")
	await _stop(game)
	_after()


func test_f7_gives_and_takes_the_sword_and_does_nothing_with_dev_tools_off() -> void:
	_before()
	var game := await _game("a")
	assert_false(game.can_attack(), "no sword at first")
	assert_true(DevKeys.toggle_sword(), "F7 works")
	assert_true(game.can_attack(), "sword given")
	assert_true(DevKeys.toggle_sword(), "F7 again")
	assert_false(game.can_attack(), "sword taken away")
	ConfigStore.debug.dev_tools_enabled = false
	assert_false(DevKeys.toggle_sword(), "F7 does nothing")
	assert_false(game.can_attack(), "still no sword")
	await _stop(game)
	_after()


func test_f6_cycles_through_the_dev_maps_in_order() -> void:
	_before()
	ConfigStore.debug.dev_maps = PackedStringArray(["a", "b", "c"])
	var game := await _game("a")
	DevKeys.next_map()
	assert_eq(game.level_name, "b", "b after a")
	DevKeys.next_map()
	assert_eq(game.level_name, "c", "c after b")
	DevKeys.next_map()
	assert_eq(game.level_name, "a", "back to a")
	ConfigStore.debug.dev_tools_enabled = false
	assert_false(DevKeys.next_map(), "F6 does nothing with dev tools off")
	await _stop(game)
	_after()


func test_the_cone_is_pale_without_the_sword_and_gold_with_it_and_attack_needs_it() -> void:
	_before()
	var game := await _game("a")
	Input.action_press("attack")
	await tree.physics_frame
	Input.action_release("attack")
	await tree.physics_frame
	assert_false(game.ulun.get_node("SwingArc").visible, "no swing arc without the sword")
	game.story.set_flag("has_sword")
	await _wait(1.3)
	var gold: Color = ConfigStore.vision.gold_color
	assert_almost(game.vision.cone_color.r, gold.r, 0.02, "the cone is gold")
	assert_almost(game.vision.cone_color.b, gold.b, 0.02, "the cone is gold (blue)")
	Input.action_press("attack")
	await tree.physics_frame
	Input.action_release("attack")
	await tree.physics_frame
	assert_true(game.ulun.get_node("SwingArc").visible, "the swing shows an arc with the sword")
	await _stop(game)
	_after()
