extends "res://tests/test_case.gd"
## The pause menu: opening freezes the game, the main list, going back and the
## Quit question. Whether it may open at all (during a scene, a map change,
## a walk-in) is checked through the game scene.

const GAME := "res://scenes/game.tscn"
const PauseMenu := preload("res://scripts/ui/pause_menu.gd")


func _key(action: String) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _start() -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "test_clearing"
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	tree.paused = false
	game.queue_free()
	await tree.process_frame


func test_pause_opens_the_menu_and_freezes_the_game() -> void:
	var game := await _start()
	assert_false(game.menu.is_open(), "closed at the start")
	game._unhandled_input(_key("pause"))
	assert_true(game.menu.is_open(), "pause opens it")
	assert_true(tree.paused, "the game is frozen")
	assert_eq(game.menu.focused_item(), "resume", "Resume is highlighted first")
	await _stop(game)


func test_back_from_the_main_list_resumes() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu._unhandled_input(_key("pause"))
	assert_false(game.menu.is_open(), "closed")
	assert_false(tree.paused, "the game runs again")
	await _stop(game)


func test_cancel_also_goes_back() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu._unhandled_input(_key("ui_cancel"))
	assert_false(game.menu.is_open(), "closed by cancel")
	await _stop(game)


func test_resume_item_closes_it() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu.choose("resume")
	assert_false(game.menu.is_open(), "closed")
	assert_false(tree.paused, "unfrozen")
	await _stop(game)


func test_map_and_library_open_and_back_returns_to_the_list() -> void:
	var game := await _start()
	for item in ["map", "library"]:
		if not game.menu.is_open():
			game._unhandled_input(_key("pause"))
		game.menu.choose(item)
		assert_eq(game.menu.state_name(), item, "%s screen is showing" % item)
		game.menu._unhandled_input(_key("pause"))
		assert_eq(game.menu.state_name(), "main", "back from %s lands on the list" % item)
		assert_eq(game.menu.focused_item(), item, "the opener is highlighted again")
		assert_true(game.menu.is_open(), "still open")
	await _stop(game)


func test_quit_asks_first_and_no_is_the_default() -> void:
	var game := await _start()
	var quits := [0]
	game.menu.quit_requested.disconnect(game._quit)
	game.menu.quit_requested.connect(func() -> void: quits[0] += 1)
	game._unhandled_input(_key("pause"))
	game.menu.choose("quit")
	assert_eq(game.menu.state_name(), "confirm", "asks first")
	assert_eq(quits[0], 0, "nothing quit yet")
	assert_eq(game.menu.focused_item(), "no", "No is highlighted")
	game.menu._unhandled_input(_key("ui_cancel"))
	assert_eq(game.menu.state_name(), "main", "cancel answers no")
	assert_eq(quits[0], 0, "still playing")
	game.menu.choose("quit")
	game.menu.choose("yes")
	assert_eq(quits[0], 1, "yes quits")
	await _stop(game)


func test_it_does_not_open_during_a_scene() -> void:
	var game := await _start()
	game.runner.play("farm_nay_intro")
	assert_true(game.runner.is_playing(), "a scene is playing")
	game._unhandled_input(_key("pause"))
	assert_false(game.menu.is_open(), "pause skips the scene instead")
	await _stop(game)


func test_it_does_not_open_while_the_map_changes_or_ulun_respawns() -> void:
	var game := await _start()
	game._changing_map = true
	game._unhandled_input(_key("pause"))
	assert_false(game.menu.is_open(), "not while changing map")
	game._changing_map = false
	game._restarting = true
	game._unhandled_input(_key("pause"))
	assert_false(game.menu.is_open(), "not while respawning")
	game._restarting = false
	await _stop(game)


func test_ulun_does_not_move_while_it_is_open() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	var before: Vector3 = game.ulun.global_position
	Input.action_press("move_right")
	await tree.physics_frame
	await tree.physics_frame
	Input.action_release("move_right")
	assert_eq(game.ulun.global_position, before, "frozen")
	await _stop(game)


func test_the_real_map_and_library_screens_open_from_the_menu() -> void:
	var game := await _start()
	game.story.set_flag("visited:farm")
	game._unhandled_input(_key("pause"))
	game.menu.choose("map")
	assert_eq(game.menu._screen.get_script().resource_path, "res://scripts/ui/map_screen.gd", "the map screen")
	assert_true(game.menu._screen.lifted.has("farm"), "the farm is lifted for this story")
	game.menu.go_back()
	game.menu.choose("library")
	assert_eq(game.menu._screen.get_script().resource_path, "res://scripts/ui/library_screen.gd", "the library screen")
	assert_true(game.menu._screen.shown_names.has("Ulun"), "Ulun is listed")
	game.menu.go_back()
	assert_eq(game.menu.state_name(), "main", "back on the list")
	await _stop(game)


func test_a_new_game_map_has_nothing_lifted() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu.choose("map")
	assert_false(game.menu._screen.lifted.has("village"), "the village is still fogged")
	await _stop(game)


func test_the_games_move_and_interact_controls_steer_the_menu() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu._unhandled_input(_key("move_down"))
	await tree.process_frame
	await tree.process_frame
	assert_eq(game.menu.focused_item(), "map", "move down goes to the next item")
	game.menu._unhandled_input(_key("interact"))
	await tree.process_frame
	await tree.process_frame
	assert_eq(game.menu.state_name(), "map", "interact picks it")
	await _stop(game)


func _pad_button(index: int) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = true
	return event


func test_circle_is_bound_to_back() -> void:
	for pair in [["menu_back", JOY_BUTTON_B]]:
		assert_true(InputMap.has_action(pair[0]), "%s exists" % pair[0])
		assert_true(InputMap.event_is_action(_pad_button(pair[1]), pair[0]), "%s answers to the right button" % pair[0])


func test_real_cross_and_circle_presses_steer_the_menu() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu.choose("map")
	game.menu._unhandled_input(_pad_button(JOY_BUTTON_A))
	await tree.process_frame
	await tree.process_frame
	assert_eq(game.menu.state_name(), "main", "cross presses the focused Back button")
	game.menu._unhandled_input(_pad_button(JOY_BUTTON_B))
	assert_false(game.menu.is_open(), "circle goes back again and resumes")
	await _stop(game)


func _button(index: JoyButton) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func test_circle_on_the_controls_page_returns_to_settings_first() -> void:
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu.choose("settings")
	await tree.process_frame
	var screen: Control = game.menu._screen
	screen.controls_button.pressed.emit()
	_button(JOY_BUTTON_B)
	await tree.process_frame
	assert_eq(game.menu.state_name(), "settings", "still in Settings")
	assert_true(screen.controls_button.has_focus())
	_button(JOY_BUTTON_B)
	await tree.process_frame
	assert_eq(game.menu.state_name(), "main", "then the list")
	await _stop(game)


func test_settings_works_with_the_controller_alone() -> void:
	const FILE := "user://test_settings.json"
	DirAccess.remove_absolute(FILE)
	AudioSettings.use_file(FILE)
	var game := await _start()
	game._unhandled_input(_key("pause"))
	game.menu.choose("settings")
	await tree.process_frame
	assert_eq(game.menu.state_name(), "settings")
	var screen: Control = game.menu._screen
	assert_true(screen.sliders["music"].has_focus(), "Music is highlighted")
	_button(JOY_BUTTON_DPAD_LEFT)
	assert_eq(AudioSettings.level("music"), ConfigStore.music.starting_music_step - 1, "left lowers it")
	_button(JOY_BUTTON_DPAD_DOWN)
	assert_true(screen.sliders["sounds"].has_focus(), "down moves on")
	_button(JOY_BUTTON_B)
	await tree.process_frame
	assert_eq(game.menu.state_name(), "main", "Circle goes back")
	assert_eq(game.menu.focused_item(), "settings")
	assert_true(FileAccess.file_exists(FILE), "written to the test's own file")
	await _stop(game)
	DirAccess.remove_absolute(FILE)
	AudioSettings.use_file("user://settings.json")
