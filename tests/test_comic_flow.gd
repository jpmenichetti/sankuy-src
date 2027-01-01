extends "res://tests/test_case.gd"
## New game in the real game scene: the comic over the farm, then the morning.

const GAME := "res://scenes/game.tscn"
const SaveStore := preload("res://scripts/save/save_store.gd")
const FILE := "user://test_comic_flow.json"
const OLD := {"map": "village", "spot": Vector2i(7, 13), "hearts": 2, "flags": ["visited:farm", "visited:village"]}


func _game() -> Node:
	MessageOverlay.clear_all()
	DirAccess.remove_absolute(FILE)
	var game: Node = load(GAME).instantiate()
	game.with_comic = true
	game.save_store = SaveStore.new(FILE)
	tree.root.add_child(game)
	await _frames(3)
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	DirAccess.remove_absolute(FILE)
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame
		await tree.process_frame


func _button(button: JoyButton, pressed := true) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	return event


## Runs the comic until its morning has come, or it has left.
func _to_morning(game: Node) -> void:
	var guard := 0
	while game.comic != null and not game.comic.timeline.is_over() and guard < 2000:
		game.comic.advance(0.1)
		guard += 1


func test_the_farm_waits_behind_the_comic() -> void:
	var game: Node = await _game()
	var start: Vector3 = game.ulun.global_position
	assert_true(game.comic != null)
	assert_false(game.runner.is_playing())
	assert_false(game.ulun.controls_enabled)
	assert_false(game.get_node("Hud/Hearts").visible)
	assert_true(game.get_node("Hud/Fade").visible)
	assert_eq(game.get_node("Hud/Fade").color.a, 1.0)
	game.comic._input(_button(JOY_BUTTON_START))
	var pause := InputEventAction.new()
	pause.action = "pause"
	pause.pressed = true
	game._unhandled_input(pause)
	Input.action_press("move_down")
	await _frames(20)
	Input.action_release("move_down")
	assert_false(game.menu.is_open())
	assert_eq(game.ulun.global_position, start)
	assert_false(FileAccess.file_exists(FILE), "nothing saved during the comic")
	await _stop(game)


func test_quitting_during_the_comic_leaves_the_old_save() -> void:
	MessageOverlay.clear_all()
	SaveStore.new(FILE).write(OLD)
	var before := FileAccess.get_file_as_string(FILE)
	var game: Node = load(GAME).instantiate()
	game.with_comic = true
	game.save_store = SaveStore.new(FILE)
	tree.root.add_child(game)
	await _frames(10)
	game.queue_free()
	await tree.process_frame
	assert_eq(FileAccess.get_file_as_string(FILE), before)
	DirAccess.remove_absolute(FILE)
	MessageOverlay.clear_all()


func test_each_page_has_its_piece_once_then_the_morning_has_birds_only() -> void:
	var game: Node = await _game()
	assert_eq([game.music.piece, game.music.loop], ["intro_1_dusk", false])
	assert_true(game.comic._ambience.playing.has("dusk_loop"))
	assert_true(game._ambience.playing.is_empty(), "the farm is silent under the comic")
	while game.comic.timeline.page < 1:
		game.comic.advance(0.1)
	await _frames(2)
	assert_eq(game.music.piece, "intro_2_night")
	assert_false(game.music.player_of("intro_2_night").stream.get_sync_stream(0).loop)
	_to_morning(game)
	await _frames(2)
	assert_eq(game.music.piece, "")
	assert_true(game._ambience.playing.has("morning_birds"))
	await _stop(game)


func test_pause_while_the_last_frame_grows_starts_nothing() -> void:
	var game: Node = await _game()
	_to_morning(game)
	assert_true(game.comic != null, "still growing")
	game.comic._input(_button(JOY_BUTTON_START))
	var pause := InputEventAction.new()
	pause.action = "pause"
	pause.pressed = true
	game._unhandled_input(pause)
	await _frames(2)
	assert_false(game.runner.is_playing())
	assert_true(game.ulun.is_walking())
	await _stop(game)


func test_after_the_comic_come_the_walk_the_scene_and_the_first_save() -> void:
	var game: Node = await _game()
	_to_morning(game)
	while game.comic != null:
		game.comic.advance(0.1)
	await _frames(2)
	assert_true(game.get_node("Hud/Hearts").visible)
	assert_false(FileAccess.file_exists(FILE))
	game.ulun.finish_walk()
	assert_true(game.runner.is_playing())
	assert_eq(game.runner.current_scene, "farm_ulun_morning")
	assert_false(FileAccess.file_exists(FILE))
	game.runner.skip()
	await _frames(3)
	assert_true(FileAccess.file_exists(FILE))
	assert_eq([game.music.piece, game.music.loop], ["sankan", true])
	assert_false(game._ambience.playing.has("morning_birds"))
	await _stop(game)


func test_a_skip_still_fades_the_music_quickly() -> void:
	var game: Node = await _game()
	game.comic._input(_button(JOY_BUTTON_A))
	for i in 12:
		if game.comic != null:
			game.comic.advance(0.1)
	await _frames(2)
	assert_true(game.comic == null)
	assert_eq(game.music.fade_seconds, 0.5)
	game.ulun.finish_walk()
	game.runner.skip()
	await _frames(3)
	assert_eq(game.music.fade_seconds, -1.0)
	await _stop(game)


func test_a_farm_with_no_opening_is_not_left_black() -> void:
	var game: Node = await _game()
	game._pending_start_scene = ""
	_to_morning(game)
	assert_eq(game.get_node("Hud/Fade").color.a, 0.0)
	await _frames(2)
	assert_false(game._morning)
	await _stop(game)


func test_holding_the_button_goes_straight_to_the_morning() -> void:
	var game: Node = await _game()
	game.comic._input(_button(JOY_BUTTON_A))
	for i in 12:
		game.comic.advance(0.1)
		if game.comic == null:
			break
	assert_true(game.comic == null, "skipped")
	await _frames(2)
	assert_true(game.ulun.is_walking())
	assert_true(game.get_node("Hud/Hearts").visible)
	await _stop(game)


func test_the_game_without_the_comic_is_as_before() -> void:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	tree.root.add_child(game)
	await _frames(2)
	assert_true(game.comic == null)
	assert_true(game.ulun.is_walking())
	await _stop(game)
