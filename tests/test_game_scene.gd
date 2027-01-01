extends "res://tests/test_case.gd"
## The playable scene wired together, and what it does with bad levels.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const FIXTURE := "user://levels_fixture"


func test_game_builds_the_configured_level_and_wires_everything() -> void:
	var game := await _start("test_clearing")
	var grid: RefCounted = game.grid
	assert_true(grid.is_valid(), "test field is valid")
	assert_eq(game.ulun.global_position, Grid.world_position(grid.start_cell()), "Ulun stands on P")
	assert_true(game.get_viewport().get_camera_3d() == game.camera, "the follow camera is active")
	assert_true(game.camera.target == game.ulun, "camera follows Ulun")
	assert_true(game.vision.target == game.ulun, "vision looks through Ulun")
	assert_true(game.vision.post_material != null, "vision drives the dimming shader")
	assert_true(game.level_root.get_child_count() > 0, "level was built")
	assert_eq(MessageOverlay.lines().size(), 0, "no messages for a good level")
	var awake: AudioStreamPlayer = game.get_node("SoundKeepAwake")
	assert_true(awake.playing, "the sound output is kept awake, so dialog does not stall")
	await _stop(game)


func test_missing_level_shows_an_error_and_does_not_crash() -> void:
	var game := await _start("no_such_level")
	assert_true(MessageOverlay.lines().any(func(l: String) -> bool: return l.contains("no_such_level.txt")), "message names the file")
	assert_eq(game.ulun.global_position, Vector3(7.5, 0, 7.5), "falls back to the open floor")
	await _stop(game)


func test_level_with_two_starts_shows_the_error() -> void:
	_write_level("two_starts", "P....\n....P\n")
	var game := await _start("two_starts", ProjectSettings.globalize_path(FIXTURE))
	assert_true(MessageOverlay.lines().any(func(l: String) -> bool: return l.contains("2 player starts")), "message explains it")
	assert_true(MessageOverlay.lines().any(func(l: String) -> bool: return l.contains("line 2, column 5")), "message names the second start")
	await _stop(game)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FIXTURE).path_join("two_starts.txt"))


func test_the_corner_names_the_place_and_lists_test_keys_only_with_dev_tools() -> void:
	var tools: bool = ConfigStore.debug.dev_tools_enabled
	ConfigStore.debug.dev_tools_enabled = false
	var game := await _start("village")
	var label: Label = game.get_node("Hud/Label")
	assert_eq(label.text, "Sankan")
	ConfigStore.debug.dev_tools_enabled = true
	assert_true(game._label_text().begins_with("Sankan   [F3"), "the keys with dev tools on")
	await _stop(game)
	ConfigStore.debug.dev_tools_enabled = tools


func _start(level_name: String, levels_dir: String = "") -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = level_name
	game.levels_dir = levels_dir
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _write_level(name: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE))
	var file := FileAccess.open(FIXTURE.path_join(name + ".txt"), FileAccess.WRITE)
	file.store_string(text)
	file.close()
