extends "res://tests/test_case.gd"
## The game's story events and triggers, driven through real scenes with small
## maps and dialog written to fixture folders.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const StoreScript := preload("res://scripts/dialog/dialog_store.gd")
const MAPS := "user://events_maps"
const DIALOG := "user://events_dialog"
const TERMS := '{"terms": [{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true}]}'

var _saved_fade := 0.0
var _store: Node


func _before(scenes: String) -> void:
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	for dir_path in [MAPS, DIALOG]:
		var dir := ProjectSettings.globalize_path(dir_path)
		DirAccess.make_dir_recursive_absolute(dir)
		for file in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(file))
	_write(MAPS, "m.txt", "#########\n#P.....>#\n#.......#\n#########\n")
	_write(MAPS, "m.json", '{"exits": [{"at": [2, 8], "to": "m", "when": ["stairs_open"], "unless": ["ruins_collapsed"], "hidden_as": "%", "closed_as": "R"}], "rubble": [[2, 3], [2, 4]], "triggers": [{"cells": [[2, 5], [3, 6]], "scene": "after_sword", "when": ["has_sword"]}, {"cells": [[3, 3], [3, 3]], "scene": "plain"}]}')
	_write(DIALOG, "terms.json", TERMS)
	_write(DIALOG, "t.txt", scenes)
	_store = StoreScript.new()
	_store.load_from(ProjectSettings.globalize_path(DIALOG))


func _write(folder: String, file: String, text: String) -> void:
	var handle := FileAccess.open(folder.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _game() -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "m"
	game.levels_dir = ProjectSettings.globalize_path(MAPS)
	game.dialog_store = _store
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	game.queue_free()
	_store.free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _wait(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame


func test_a_shake_event_shakes_the_camera_and_the_scene_waits_for_it() -> void:
	_before("[s]\n# [shake] the ground shakes\nULUN: After.\n")
	var game := await _game()
	var saved: float = ConfigStore.camera.shake_seconds
	ConfigStore.camera.shake_seconds = 0.4
	game.runner.play("s")
	await tree.physics_frame
	assert_true(game.camera.is_shaking(), "the camera shakes")
	assert_eq(game.runner.state, game.DialogRunner.State.EVENT, "the scene is waiting on the event")
	await _wait(0.7)
	assert_false(game.camera.is_shaking(), "the shake ended")
	assert_eq(game.runner.current_speaker, "Ulun", "now the next line plays")
	ConfigStore.camera.shake_seconds = saved
	await _stop(game)


func test_open_stairs_sets_the_flag_and_the_exit_comes_alive() -> void:
	_before("[s]\n# [open_stairs] the field cracks open\nULUN: Stairs.\n")
	var game := await _game()
	var cell := Vector2i(7, 1)
	assert_false(game.story.has("stairs_open"), "closed to start")
	assert_eq(game._exit_overrides.get(cell, ""), "%", "drawn as grey crops")
	game.runner.play("s")
	await tree.physics_frame
	assert_true(game.story.has("stairs_open"), "the flag is set")
	assert_false(game._exit_overrides.has(cell), "the exit is drawn as an exit now")
	await _stop(game)


func test_draw_sword_sets_the_flag_turns_the_cone_gold_and_unlocks_attacks() -> void:
	_before("[s]\n# [draw_sword] Ulun draws the sword\nULUN: Warm.\n")
	var game := await _game()
	assert_false(game.can_attack(), "no sword at first")
	game.runner.play("s")
	await _wait(1.4)
	assert_true(game.story.has("has_sword"), "the flag is set")
	assert_true(game.can_attack(), "he can attack")
	assert_true(game.vision.is_gold(), "the cone is gold")
	assert_eq(game.runner.current_speaker, "Ulun", "the scene went on after the cone turned")
	await _stop(game)


func test_collapse_closes_the_stairs_exit_for_good_and_shows_rubble() -> void:
	_before("[s]\n# [open_stairs] open\n# [collapse] the stairs fall\nULUN: Trapped.\n")
	var game := await _game()
	var saved: float = ConfigStore.camera.shake_seconds
	ConfigStore.camera.shake_seconds = 0.2
	game.runner.play("s")
	await _wait(0.5)
	assert_true(game.story.has("ruins_collapsed"), "the flag is set")
	assert_eq(game._exit_overrides.get(Vector2i(7, 1), ""), "R", "the stairs are rubble")
	assert_true(game.story.passes(["stairs_open"], ["ruins_collapsed"]) == false, "the exit's conditions no longer pass")
	ConfigStore.camera.shake_seconds = saved
	await _stop(game)


func test_rubble_drops_blocks_on_the_companions_cells_that_block_walking() -> void:
	_before("[s]\n# [rubble] rubble falls\nULUN: Careful.\n")
	var game := await _game()
	game.runner.play("s")
	await _wait(1.4)
	var blocks := 0
	for child in game.map_root.get_children():
		if child is StaticBody3D:
			blocks += 1
			assert_true(child.position.y < 1.0, "it has landed")
			assert_true(child.collision_layer != 0, "it blocks")
	assert_eq(blocks, 2, "one block per rubble cell")
	await _stop(game)


func test_an_unknown_event_still_shows_a_message_and_is_skipped() -> void:
	_before("[s]\n# [conjure] something\nULUN: Still here.\n")
	var game := await _game()
	game.runner.play("s")
	await tree.physics_frame
	assert_eq(game.runner.current_speaker, "Ulun", "the scene went on")
	var found := false
	for line in MessageOverlay.lines():
		if line.contains("conjure"):
			found = true
	assert_true(found, "a message names the event")
	await _stop(game)


func test_a_trigger_waits_for_its_flags_and_fires_only_once() -> void:
	_before("[after_sword]\nULUN: Sword.\n\n[plain]\nULUN: Plain.\n")
	var game := await _game()
	game.ulun.global_position = Grid.world_position(Vector2i(5, 1))
	await _wait(0.2)
	assert_false(game.runner.is_playing(), "the sword trigger doesn't fire without the sword")
	game.story.set_flag("has_sword")
	game.ulun.global_position = Grid.world_position(Vector2i(5, 1))
	await _wait(0.2)
	assert_true(game.runner.is_playing(), "it fires once the sword is drawn")
	assert_eq(game.runner.current_scene, "after_sword", "the right scene")
	game.runner.skip()
	await tree.physics_frame
	game.ulun.global_position = Grid.world_position(Vector2i(1, 1))
	await _wait(0.1)
	game.ulun.global_position = Grid.world_position(Vector2i(5, 1))
	await _wait(0.2)
	assert_false(game.runner.is_playing(), "stepping back on it doesn't replay it")
	await _stop(game)
