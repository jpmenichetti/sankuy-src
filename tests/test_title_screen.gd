extends "res://tests/test_case.gd"
## The title screen: Continue, New game, Quit. Uses its own save file.

const TITLE := "res://scenes/title.tscn"
const SaveStore := preload("res://scripts/save/save_store.gd")
const HomeNight := preload("res://scripts/story/home_night.gd")
const FirstScale := preload("res://scripts/story/first_scale.gd")
const FILE := "user://test_title.json"
const SAVE := {"map": "village", "spot": Vector2i(7, 13), "hearts": 3, "flags": ["has_sword", "seen:village_kalnal_after", "visited:farm", "visited:village"]}

var _games: Array = []
var _close: float = ConfigStore.title.close_seconds
var _fade_out: float = ConfigStore.title.continue_seconds


func _title(save: Variant) -> Node:
	MessageOverlay.clear_all()
	DirAccess.remove_absolute(FILE)
	if save is Dictionary:
		SaveStore.new(FILE).write(save)
	elif save is String:
		var file := FileAccess.open(FILE, FileAccess.WRITE)
		file.store_string(save)
		file.close()
	var title: Node = load(TITLE).instantiate()
	title.save_path = FILE
	# Choices act at once, except in the tests of the closing eye.
	ConfigStore.title.close_seconds = 0.0
	ConfigStore.title.continue_seconds = 0.0
	_games.clear()
	title.started.connect(func(game: Node) -> void: _games.append(game))
	tree.root.add_child(title)
	await tree.process_frame
	return title


func _stop(title: Variant) -> void:
	for game in _games:
		game.queue_free()
	if is_instance_valid(title):
		title.queue_free()
	MessageOverlay.clear_all()
	ConfigStore.title.close_seconds = _close
	ConfigStore.title.continue_seconds = _fade_out
	await tree.process_frame


func _press(title: Node, action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	title._unhandled_input(event)


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func test_with_no_save_continue_is_dimmed_and_new_game_is_selected() -> void:
	var title := await _title(null)
	assert_false(title.can_choose("continue"))
	assert_eq(title.focused_item(), "new")
	title.choose("continue")
	assert_eq(_games.size(), 0, "nothing to continue")
	title.choose("new")
	assert_eq(_games.size(), 1, "starts at once")
	await _frames(4)
	assert_eq(_games[0].level_name, ConfigStore.level.start_level)
	assert_eq(tree.current_scene, _games[0])
	await _stop(title)


func test_continue_is_selected_and_opens_the_saved_map() -> void:
	var title := await _title(SAVE)
	assert_eq(title.focused_item(), "continue")
	title.choose("continue")
	await _frames(4)
	assert_eq(_games[0].level_name, "village")
	assert_true(_games[0].story.has("has_sword"))
	assert_true(_games[0].save_store != null, "and goes on saving")
	await _stop(title)


func test_new_game_asks_before_replacing_a_save() -> void:
	var title := await _title(SAVE)
	var before := FileAccess.get_file_as_string(FILE)
	title.choose("new")
	assert_eq(title.focused_item(), "keep")
	assert_eq(_games.size(), 0, "it asks first")
	_press(title, "menu_back")
	assert_eq(title.focused_item(), "new", "back out")
	title.choose("new")
	title.choose("keep")
	assert_eq(_games.size(), 0)
	title.choose("new")
	title.choose("over")
	assert_eq(_games.size(), 1)
	await _frames(4)
	assert_eq(_games[0].level_name, ConfigStore.level.start_level)
	assert_false(_games[0].story.has("has_sword"), "with nothing remembered")
	assert_eq(FileAccess.get_file_as_string(FILE), before, "the old save stays until the new game writes")
	await _stop(title)


func test_a_damaged_save_still_opens_with_continue_dimmed() -> void:
	var title := await _title("{broken")
	assert_false(title.can_choose("continue"))
	assert_false(FileAccess.file_exists(FILE), "moved aside")
	DirAccess.remove_absolute(FILE.get_basename() + ".damaged.json")
	await _stop(title)


func test_the_gamepad_accepts_and_quit_closes() -> void:
	var title := await _title(null)
	var asked := [0]
	title.quit = func() -> void: asked[0] += 1
	title._buttons["quit"].grab_focus()
	_press(title, "interact")
	Input.flush_buffered_events()
	await tree.process_frame
	await tree.process_frame
	assert_eq(asked[0], 1)
	await _stop(title)


func test_screenshot_arguments_skip_the_title() -> void:
	var shots := preload("res://scripts/autoload/screenshot.gd")
	assert_false(shots.wants_game(PackedStringArray(["--screenshot=/tmp/a.png", "--continue"])))
	for arg in ["--map=farm", "--story=has_sword", "--menu=map", "--play=farm_nay_call", "--at=1,2", "--look=1,0"]:
		assert_true(shots.wants_game(PackedStringArray([arg])), arg)
	assert_eq(shots.parse_title(PackedStringArray(["--save=/tmp/s.json", "--continue"])), {"save": "/tmp/s.json", "choose": "continue"})


func test_the_main_scene_is_the_title() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), TITLE)


func test_the_ending_leaves_for_the_title() -> void:
	assert_eq(HomeNight.TITLE_SCENE, ProjectSettings.get_setting("application/run/main_scene"))


func test_new_game_never_writes_over_a_damaged_save_that_stayed() -> void:
	# A folder where the damaged file would go, so it cannot be moved aside.
	var aside := "user://test_title.damaged.json"
	DirAccess.make_dir_absolute(aside)
	var title := await _title("not a save")
	title.choose("new")
	await _frames(10)
	for i in 2:
		await tree.process_frame
	assert_eq(FileAccess.get_file_as_string(FILE), "not a save")
	DirAccess.remove_absolute(aside)
	await _stop(title)


func test_settings_opens_and_returns_without_starting_a_game() -> void:
	var title := await _title(null)
	title.choose("settings")
	assert_true(title.settings.visible if title.settings != null else false, "the screen shows")
	_press(title, "pause")
	await tree.process_frame
	assert_eq(title.focused_item(), "settings", "back on the list")
	assert_eq(_games.size(), 0, "no game started")
	await _stop(title)


func test_back_on_the_controls_page_stays_in_settings() -> void:
	var title := await _title(null)
	title.choose("settings")
	title.settings.controls_button.pressed.emit()
	_press(title, "pause")
	await tree.process_frame
	assert_true(title.settings != null, "Settings stays open")
	assert_true(title.settings.controls_button.has_focus())
	await _stop(title)


func _heading_texts(title: Node) -> Array[String]:
	var out: Array[String] = []
	for line: Label in title._heading.get_children():
		out.append(line.text)
	return out


## The words on a choice, its pieces joined by spaces.
func _words(button: Button) -> String:
	var out: Array[String] = []
	for label: Label in button._labels:
		out.append(label.text)
	return " ".join(out)


func _real(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await tree.process_frame


func _cross() -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_A
	event.pressed = true
	return event


func test_the_name_is_on_two_lines() -> void:
	var title := await _title(null)
	assert_eq(_heading_texts(title), ["Sankuy", "The Eye of the Serpent"] as Array[String])
	await _stop(title)


func test_no_box_is_drawn_around_a_choice() -> void:
	var title := await _title(SAVE)
	assert_eq(title.find_children("*", "PanelContainer", true, false).size(), 0)
	for id in title._buttons:
		assert_true(title._buttons[id].get_theme_stylebox("focus") is StyleBoxEmpty, id)
	await _stop(title)


func test_the_light_is_gold_only_with_the_sword() -> void:
	var unarmed := SAVE.duplicate(true)
	unarmed["flags"] = ["visited:farm"]
	var cases := [[SAVE, "continue", ConfigStore.title.glow_gold], [unarmed, "continue", ConfigStore.title.glow_pale],
		[null, "new", ConfigStore.title.glow_pale]]
	for case: Array in cases:
		var title := await _title(case[0])
		assert_eq(title._buttons[case[1]].glow.modulate, case[2])
		await _stop(title)


func test_the_light_and_the_growth_follow_the_selection() -> void:
	var title := await _title(SAVE)
	var first: Button = title._buttons["continue"]
	var second: Button = title._buttons["new"]
	assert_true(first.glow.visible)
	assert_eq(first.scale, Vector2.ONE * ConfigStore.title.selected_scale)
	second.grab_focus()
	assert_false(first.glow.visible)
	assert_true(second.glow.visible)
	assert_eq(first.scale, Vector2.ONE)
	assert_almost(first._row.modulate.a, ConfigStore.title.unselected_alpha, 0.001)
	assert_eq(second._row.modulate.a, 1.0)
	await _stop(title)


func test_a_dimmed_continue_has_no_light_and_no_place() -> void:
	var title := await _title(null)
	var button: Button = title._buttons["continue"]
	assert_false(button.glow.visible)
	assert_eq(button.focus_mode, Control.FOCUS_NONE)
	assert_eq(_words(button), "Continue")
	await _stop(title)


func test_continue_names_the_saved_place_with_its_icon() -> void:
	var title := await _title(SAVE)
	var button: Button = title._buttons["continue"]
	assert_eq(_words(button), "Continue · Sankan")
	assert_eq(button.find_children("*", "TextureRect", true, false).size(), 1)
	await _stop(title)


func test_every_saved_place_fits_the_list() -> void:
	for map in ["farm", "house", "river", "ruins", "siltikalun", "village", "wood"]:
		var save := SAVE.duplicate(true)
		save["map"] = map
		var title := await _title(save)
		var wide: float = title._buttons["continue"]._row.get_combined_minimum_size().x * ConfigStore.title.selected_scale
		assert_true(wide <= ConfigStore.title.list_width, "%s is %s wide" % [map, wide])
		await _stop(title)


func test_the_title_hides_behind_settings() -> void:
	var title := await _title(SAVE)
	title.choose("settings")
	assert_false(title._heading.visible)
	_press(title, "pause")
	await tree.process_frame
	assert_true(title._heading.visible)
	assert_eq(title.focused_item(), "settings")
	await _stop(title)


func test_the_title_overlaps_neither_list() -> void:
	var was := tree.root.size
	tree.root.size = Vector2i(1280, 720)
	var title := await _title(SAVE)
	var heading: Rect2 = title._heading.get_global_rect()
	var main: Rect2 = title._main_box.get_global_rect()
	assert_false(heading.intersects(main), "%s %s" % [heading, main])
	assert_true(title.get_global_rect().encloses(main), "%s" % main)
	title.choose("new")
	await tree.process_frame
	await tree.process_frame
	var confirm: Rect2 = title._confirm_box.get_global_rect()
	assert_false(heading.intersects(confirm), "%s %s" % [heading, confirm])
	tree.root.size = was
	await _stop(title)


func test_a_press_during_the_fade_only_ends_it() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	key.pressed = true
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	for event: InputEvent in [_cross(), key, click]:
		var title := await _title(null)
		var asked := [0]
		title.quit = func() -> void: asked[0] += 1
		title._buttons["quit"].grab_focus()
		if event is InputEventMouseButton:
			event.position = title._buttons["quit"].get_global_rect().get_center()
		assert_true(title._fade != null, "starts black")
		await _real(event)
		assert_true(title._fade == null, event.as_text())
		var release := event.duplicate()
		release.pressed = false
		await _real(release)
		await tree.process_frame
		assert_eq(asked[0], 0, "chose nothing: " + event.as_text())
		await _stop(title)


func test_after_the_fade_a_press_chooses() -> void:
	var title := await _title(null)
	var asked := [0]
	title.quit = func() -> void: asked[0] += 1
	title._buttons["quit"].grab_focus()
	title._process(ConfigStore.title.fade_seconds)
	assert_true(title._fade == null)
	await _real(_cross())
	await tree.process_frame
	await tree.process_frame
	assert_eq(asked[0], 1)
	var release := _cross()
	release.pressed = false
	await _real(release)
	await _stop(title)


func test_a_stick_leaves_the_fade_running() -> void:
	var title := await _title(null)
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = 1.0
	await _real(stick)
	assert_true(title._fade != null)
	stick.axis_value = 0.0
	await _real(stick)
	await _stop(title)


func test_the_ash_stays_on_the_screen() -> void:
	var title := await _title(null)
	var ash: Control = title.find_child("Ash", true, false)
	assert_eq(ash.flakes.size(), ConfigStore.title.ash_count)
	var before: Vector2 = ash.flakes[0]["at"]
	ash.step(1.0)
	assert_true(ash.flakes[0]["at"] != before, "they move")
	ash.size = Vector2(700, 400)
	for i in 200:
		ash.step(1.0)
	for flake: Dictionary in ash.flakes:
		assert_true(Rect2(0, 0, 1, 1).has_point(flake["at"]), str(flake["at"]))
	await _stop(title)


func _angle_to(title: Node, id: String) -> float:
	var spot: Vector2 = title._buttons[id].get_global_rect().get_center()
	spot += title._layout.targets[id] * title.size
	return (spot - title.global_position - title._picture.head()).angle()


func test_the_cone_points_at_each_option() -> void:
	var title := await _title(SAVE)
	title._sight.awake = true
	for id in ["continue", "new", "settings", "quit"]:
		title._buttons[id].grab_focus()
		title._process(ConfigStore.title.turn_seconds)
		assert_almost(title._sight.angle, _angle_to(title, id), 0.01, id)
	await _stop(title)


func test_a_target_in_the_layout_moves_the_aim_for_its_option() -> void:
	var title := await _title(SAVE)
	title._sight.awake = true
	title._process(ConfigStore.title.turn_seconds)
	var plain: float = title._sight.angle
	title._layout.targets["continue"] = Vector2(0, -0.2)
	title._process(ConfigStore.title.turn_seconds)
	assert_true(title._sight.angle < plain - 0.05, "aims higher")
	await _stop(title)


func test_the_cone_rests_behind_settings_and_the_question() -> void:
	var title := await _title(SAVE)
	title._sight.awake = true
	for id in ["settings", "new"]:
		title._buttons[id].grab_focus()
		title._process(ConfigStore.title.turn_seconds)
		var was: float = title._sight.angle
		title.choose(id)
		await tree.process_frame
		title._process(ConfigStore.title.turn_seconds)
		assert_almost(title._sight.angle, was, 0.001, id)
		_press(title, "pause")
		await tree.process_frame
	await _stop(title)


func test_ulun_the_title_and_the_options_stay_inside_and_apart() -> void:
	var was := tree.root.size
	for window in [Vector2i(1280, 720), Vector2i(1280, 960), Vector2i(1720, 720)]:
		tree.root.size = window
		var title := await _title(SAVE)
		await tree.process_frame
		var screen: Rect2 = title.get_global_rect()
		var heading: Rect2 = title._heading.get_global_rect()
		var options: Rect2 = title._main_box.get_global_rect()
		var ulun: Rect2 = title._picture.ulun.get_global_rect()
		assert_true(screen.encloses(options), "%s options %s" % [window, options])
		assert_true(screen.encloses(ulun), "%s Ulun %s" % [window, ulun])
		assert_false(heading.intersects(options), "%s" % window)
		assert_false(options.intersects(ulun), "%s %s %s" % [window, options, ulun])
		await _stop(title)
	tree.root.size = was


func test_the_music_has_the_layers_the_save_has_earned() -> void:
	var unarmed := SAVE.duplicate(true)
	unarmed["flags"] = []
	var scaled := SAVE.duplicate(true)
	scaled["flags"] = ["has_sword", FirstScale.TAKEN]
	for case: Array in [[null, false, 2], [unarmed, false, 2], [SAVE, true, 2], [scaled, true, 3]]:
		var title := await _title(case[0])
		title._music.advance(0.1)
		var stream: AudioStreamSynchronized = title._music.player_of("landing").stream
		assert_eq(stream.stream_count, case[2], str(case[0]))
		assert_eq(title._music.second, case[1], "the pipe: %s" % str(case[0]))
		assert_eq(stream.get_sync_stream_volume(1) > -30.0, case[1])
		for i in stream.stream_count:
			var layer: AudioStreamOggVorbis = stream.get_sync_stream(i)
			assert_true(layer.loop, "layer %d loops" % i)
			assert_almost(layer.get_length(), 60.0, 0.05, "layer %d" % i)
		await _stop(title)


## A title screen whose choices close the eye, as in the game. Its frames are
## stepped by hand.
func _closing_title(save: Variant) -> Node:
	var title := await _title(save)
	ConfigStore.title.close_seconds = 0.8
	ConfigStore.title.continue_seconds = 0.4
	title.set_process(false)
	return title


func _key() -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_ENTER
	event.pressed = true
	return event


func test_quit_waits_for_the_eye_to_close_and_quits_once() -> void:
	var title := await _closing_title(null)
	var quits := [0]
	title.quit = func() -> void: quits[0] += 1
	title.choose("quit")
	title._process(0.5)
	assert_eq(quits[0], 0, "still closing")
	title._process(0.5)
	title._process(0.5)
	assert_eq(quits[0], 1)
	await _stop(title)


func test_new_game_and_start_over_close_the_eye_first() -> void:
	for save: Variant in [null, SAVE]:
		var title := await _closing_title(save)
		title.choose("new")
		if save != null:
			title.choose("over")
		assert_true(title._closing.wedge)
		title._process(0.5)
		assert_eq(_games.size(), 0, "still closing")
		title._process(0.4)
		assert_eq(_games.size(), 1)
		await _stop(title)


func test_continue_is_a_shorter_plain_fade() -> void:
	var title := await _closing_title(SAVE)
	title.choose("continue")
	assert_false(title._closing.wedge)
	title._process(0.41)
	assert_eq(_games.size(), 1)
	await _stop(title)


func test_a_second_press_skips_the_closing() -> void:
	var title := await _closing_title(null)
	title.choose("new")
	title._process(0.1)
	var release := _key()
	release.pressed = false
	var echo := _key()
	echo.echo = true
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	for event: InputEvent in [release, echo, wheel]:
		title._input(event)
		assert_true(title._closing.amount() < 1.0, "not a press: %s" % event)
	title._input(_key())
	assert_eq(title._closing.amount(), 1.0, "black at once")
	assert_eq(_games.size(), 0, "not on the press itself")
	title._process(0.0)
	assert_eq(_games.size(), 1)
	await _stop(title)


func test_the_picture_follows_the_save() -> void:
	var scaled := SAVE.duplicate(true)
	scaled["flags"] = ["has_sword", FirstScale.TAKEN]
	for case: Array in [[SAVE, false], [scaled, true]]:
		var title := await _title(case[0])
		var all: int = title._layout.patches.size()
		assert_eq(title._picture.breathing, case[1])
		assert_eq(title._picture.sick().size(), all - 1 if case[1] else all)
		await _stop(title)


func test_nothing_else_is_chosen_while_closing() -> void:
	var title := await _closing_title(SAVE)
	var quits := [0]
	title.quit = func() -> void: quits[0] += 1
	title.choose("continue")
	title.choose("quit")
	title.choose("settings")
	title._process(1.0)
	assert_eq([quits[0], _games.size(), title.settings], [0, 1, null])
	await _stop(title)


func test_the_music_fades_while_closing() -> void:
	var title := await _closing_title(null)
	title.choose("new")
	title._process(0.4)
	title._process(0.1)
	assert_true(title._music.level < 0.8 and title._music.level > 0.0, "level %s" % title._music.level)
	await _stop(title)


func test_only_new_game_plays_the_comic() -> void:
	for case: Array in [[null, "new", true], [SAVE, "continue", false]]:
		var title := await _title(case[0])
		title.choose(case[1])
		await tree.process_frame
		assert_eq(_games[0].with_comic, case[2], case[1])
		assert_eq(_games[0].comic != null, case[2], case[1])
		await _stop(title)


func test_starting_over_a_save_plays_the_comic() -> void:
	var title := await _title(SAVE)
	title.choose("new")
	title.choose("over")
	await tree.process_frame
	assert_true(_games[0].with_comic)
	assert_true(_games[0].comic != null)
	await _stop(title)
