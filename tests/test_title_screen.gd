extends "res://tests/test_case.gd"
## The title screen: Continue, New game, Quit. Uses its own save file.

const TITLE := "res://scenes/title.tscn"
const SaveStore := preload("res://scripts/save/save_store.gd")
const HomeNight := preload("res://scripts/story/home_night.gd")
const FILE := "user://test_title.json"
const SAVE := {"map": "village", "spot": Vector2i(7, 13), "hearts": 3, "flags": ["has_sword", "seen:village_kalnal_after", "visited:farm", "visited:village"]}

var _games: Array = []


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
