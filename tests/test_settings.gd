extends "res://tests/test_case.gd"
## The two volumes: the settings file, the audio buses and the Settings screen.
## Every test writes its own file, never the player's.

const Store := preload("res://scripts/save/settings_store.gd")
const SettingsScreen := preload("res://scripts/ui/settings_screen.gd")
const GAME := "res://scenes/game.tscn"
const FILE := "user://test_settings.json"


func _fresh() -> void:
	DirAccess.remove_absolute(FILE)
	DirAccess.remove_absolute(FILE + ".tmp")
	AudioSettings.use_file(FILE)


func _done() -> void:
	DirAccess.remove_absolute(FILE)
	DirAccess.remove_absolute(FILE + ".tmp")
	AudioSettings.use_file(Store.DEFAULT_PATH)


func _text(path: String, words: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(words)
	file.close()


func _bus(name_of_bus: String) -> int:
	return AudioServer.get_bus_index(name_of_bus)


func test_both_volumes_are_read_back() -> void:
	_fresh()
	AudioSettings.set_level("music", 4)
	AudioSettings.set_level("sounds", 7)
	assert_eq(Store.new(FILE).read(), {"music": 4, "sounds": 7})
	_done()


func test_no_file_or_a_broken_one_gives_the_starting_volumes() -> void:
	_fresh()
	assert_eq(Store.new(FILE).read(), {"music": 10, "sounds": 10}, "the store alone knows no other number")
	AudioSettings.use_file(FILE)
	assert_eq([AudioSettings.level("music"), AudioSettings.level("sounds")], [5, 10], "no file")
	_text(FILE, "{ not json")
	AudioSettings.use_file(FILE)
	assert_eq([AudioSettings.level("music"), AudioSettings.level("sounds")], [5, 10], "broken file")
	_text(FILE, '{"sounds": 3}')
	AudioSettings.use_file(FILE)
	assert_eq([AudioSettings.level("music"), AudioSettings.level("sounds")], [5, 3], "only what is missing")
	_done()


func test_a_file_keeps_the_volumes_it_has() -> void:
	_fresh()
	_text(FILE, '{"music": 8, "sounds": 3}')
	AudioSettings.use_file(FILE)
	assert_eq([AudioSettings.level("music"), AudioSettings.level("sounds")], [8, 3])
	_done()


func test_a_file_left_only_as_the_temporary_one_is_recovered() -> void:
	_fresh()
	_text(FILE + ".tmp", '{"music": 3, "sounds": 2}')
	assert_eq(Store.new(FILE).read(), {"music": 3, "sounds": 2})
	_done()


func test_music_at_zero_mutes_its_bus_and_leaves_sounds_alone() -> void:
	_fresh()
	AudioSettings.set_level("music", 0)
	assert_true(AudioServer.is_bus_mute(_bus("Music")), "music muted")
	assert_false(AudioServer.is_bus_mute(_bus("Sounds")), "sounds not")
	assert_almost(AudioServer.get_bus_volume_db(_bus("Sounds")), 0.0, 0.01, "sounds untouched")
	AudioSettings.set_level("music", 5)
	assert_false(AudioServer.is_bus_mute(_bus("Music")), "and back")
	assert_true(AudioServer.get_bus_volume_db(_bus("Music")) < -6.0, "quieter")
	_done()


func test_every_effect_player_in_the_game_is_on_the_sounds_bus() -> void:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "siltikalun"
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	var wrong: Array[String] = []
	var queue: Array[Node] = [game]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		queue.append_array(node.get_children())
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			var stream: AudioStream = node.stream
			var silence: bool = stream is AudioStreamWAV and stream.data.count(0) == stream.data.size()
			if node.bus != &"Sounds" and node.bus != &"Music" and not silence:
				wrong.append(str(game.get_path_to(node)))
	assert_eq(wrong, [] as Array[String], "players outside the two buses")
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func test_the_sliders_start_at_the_volumes_and_change_them_at_once() -> void:
	_fresh()
	AudioSettings.set_level("music", 6)
	var screen := SettingsScreen.new()
	tree.root.add_child(screen)
	screen.focus_first()
	assert_true(screen.sliders["music"].has_focus(), "Music first")
	assert_eq(int(screen.sliders["music"].value), 6)
	screen.sliders["sounds"].value = 0
	assert_true(AudioServer.is_bus_mute(_bus("Sounds")), "at once")
	assert_eq(Store.new(FILE).read(), {"music": 6, "sounds": 0})
	screen.queue_free()
	await tree.process_frame
	_done()


func _open_settings() -> Control:
	var screen := SettingsScreen.new()
	tree.root.add_child(screen)
	screen.focus_first()
	return screen


func test_controls_shows_the_page_and_back_returns() -> void:
	_fresh()
	var screen := _open_settings()
	assert_false(screen.step_back(), "nothing to close yet")
	screen.controls_button.pressed.emit()
	assert_true(screen.controls_back.is_visible_in_tree(), "the page")
	assert_true(screen.controls_back.has_focus(), "on its Back")
	assert_false(screen.sliders["music"].is_visible_in_tree(), "the volumes are put away")
	screen.controls_back.pressed.emit()
	assert_true(screen.controls_button.has_focus(), "back on Controls")
	assert_true(screen.sliders["music"].is_visible_in_tree())
	screen.controls_button.pressed.emit()
	assert_true(screen.step_back(), "the menus' back closes the page first")
	assert_true(screen.controls_button.has_focus())
	screen.queue_free()
	await tree.process_frame
	_done()


func test_up_and_down_walk_the_settings_round() -> void:
	_fresh()
	var screen := _open_settings()
	var order: Array[Control] = [screen.sliders["music"], screen.sliders["sounds"], screen.controls_button, screen.back]
	for i in order.size():
		assert_eq(order[i].get_node(order[i].focus_neighbor_bottom), order[(i + 1) % order.size()], "down from %d" % i)
		assert_eq(order[i].get_node(order[i].focus_neighbor_top), order[i - 1], "up from %d" % i)
	screen.queue_free()
	await tree.process_frame
	_done()


func test_the_page_names_both_devices() -> void:
	var screen := _open_settings()
	var words: Array[String] = []
	for label: Label in screen.find_children("*", "Label", true, false):
		words.append(label.text)
	for wanted in ["Left stick", "W A S D", "Right stick", "Mouse", "R2 or Square (RT or X)", "Left click", "Cross (A)", "E", "Options (Start)", "Esc", "Circle (B)"]:
		assert_true(wanted in words, wanted)
	screen.queue_free()
	await tree.process_frame
