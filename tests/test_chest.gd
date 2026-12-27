extends "res://tests/test_case.gd"
## Heart chests: the timeline, and opening one in the real game scene.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Chest := preload("res://scripts/props/chest.gd")
const Opening := preload("res://scripts/props/chest_opening.gd")
const Brain := preload("res://scripts/enemies/deer_brain.gd")
const FIXTURE := "user://chest_fixture"
const MAP := "###########\n#P.C......#\n#.........#\n#......E..#\n###########\n"
const COMPANION := '{"chests": [{"at": [2, 4], "id": "one"}]}'


func _game() -> Node:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE))
	for file in {"c.txt": MAP, "c.json": COMPANION}:
		var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
		handle.store_string({"c.txt": MAP, "c.json": COMPANION}[file])
		handle.close()
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "c"
	game.levels_dir = ProjectSettings.globalize_path(FIXTURE)
	tree.root.add_child(game)
	await _frames(2)
	assert_eq(MessageOverlay.lines().size(), 0, "no messages: %s" % str(MessageOverlay.lines()))
	game.ulun.teleport(Grid.world_position(Vector2i(2, 1)))
	game.ulun.look.hold = Vector2.RIGHT
	await _frames(40)
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _press(game: Node) -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	game._unhandled_input(event)


func _chest(game: Node) -> Node:
	return tree.get_nodes_in_group(Chest.GROUP).filter(func(n: Node) -> bool: return game.is_ancestor_of(n))[0]


## Runs the opening to `seconds`, without waiting for real time.
func _advance(game: Node, seconds: float) -> void:
	game._using.set_process(false)
	while is_instance_valid(game._using) and not game._using.is_queued_for_deletion() and game._using.time < seconds:
		game._using.advance(0.05)


func test_each_moment_shows_its_picture() -> void:
	var config: Resource = ConfigStore.chest
	for row in [[0.0, 0], [0.39, 0], [0.41, 1], [0.55, 2], [0.65, 3], [0.7, 3], [2.4, 3]]:
		assert_eq(Opening.frame_at(row[0], config), row[1], "at %.2f s" % row[0])


func test_opening_one_adds_a_heart_and_fills_them_all_for_good() -> void:
	var game := await _game()
	assert_true(game.talk_target is Chest, "it can be used")
	await tree.process_frame
	assert_eq(game.talk_prompt.shown_word(), "Open", "the prompt says so")
	game.ulun.health.take(2)
	assert_eq(game.ulun.health.hearts, 1, "setup: one heart left")
	_press(game)
	assert_true(game.world.is_held_by("chest"), "the world stands still")
	assert_false(game.ulun.controls_enabled, "no controls")
	var opening: Node = game._using
	_press(game)
	assert_true(game._using == opening, "a second press starts nothing")
	_advance(game, 1.0)
	assert_eq([game.ulun.health.hearts, game.ulun.health.max_hearts], [1, 3], "nothing gained while it rises")
	_advance(game, 5.0)
	assert_eq([game.ulun.health.hearts, game.ulun.health.max_hearts], [4, 4], "four of four")
	assert_eq(game.hearts_hud.full_count(), 4, "four on screen")
	assert_false(game.world.is_held(), "the world goes on")
	assert_true(game.ulun.controls_enabled, "controls are back")
	await _frames(3)
	assert_true(game.talk_target == null, "no prompt at an open chest")
	_press(game)
	assert_eq(game.ulun.health.max_hearts, 4, "and nothing more to gain")
	game.ulun.health.take(4)
	game.restart_room()
	assert_eq([game.ulun.health.hearts, game.ulun.health.max_hearts], [4, 4], "still four after a fall")
	game.load_map("c")
	await _frames(2)
	assert_eq(_chest(game).frame, 3, "it is open when the map is built again")
	assert_false(_chest(game).can_use(), "and can't be opened again")
	await _stop(game)


func test_the_wood_chests_second_scene_plays_once_it_is_open() -> void:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "wood"
	for flag in ["has_sword", "visited:wood", "seen:wood_first_deer", "healed:wood:stag", "seen:wood_deer_healed", "seen:wood_chest"]:
		game.story.set_flag(flag)
	tree.root.add_child(game)
	await _frames(3)
	game._open_chest(tree.get_nodes_in_group(Chest.GROUP).filter(func(n: Node) -> bool: return n is Chest and game.is_ancestor_of(n))[0])
	_advance(game, 2.0)
	assert_false(game.runner.is_playing(), "not while it opens")
	_advance(game, 5.0)
	assert_eq(game.runner.current_scene, "wood_chest_opened", "after it")
	assert_true(game.world.is_held(), "the world waits for the scene")
	game.runner.skip()
	await _frames(3)
	assert_false(game.world.is_held(), "and then goes on")
	await _stop(game)


func test_a_deer_about_to_charge_waits_for_the_whole_opening() -> void:
	var game := await _game()
	var deer: Node = tree.get_nodes_in_group("enemies")[0]
	deer.brain.hear(game.ulun.ground_position(), 1.0)
	assert_eq(deer.brain.state, Brain.State.WARNING, "setup: it is about to charge")
	_press(game)
	game._using.set_process(false)
	var at: Vector3 = deer.global_position
	await _frames(90)
	assert_eq(deer.brain.state, Brain.State.WARNING, "still about to charge")
	assert_almost(deer.global_position.distance_to(at), 0.0, 0.001, "and on its spot")
	assert_false(game.ulun.health.take(1), "Ulun can't be hurt")
	_advance(game, 5.0)
	await _frames(60)
	assert_true(deer.brain.state != Brain.State.WARNING, "then it goes on")
	await _stop(game)


func test_leaving_the_map_in_the_middle_lets_the_world_go() -> void:
	var game := await _game()
	_press(game)
	game.load_map("c")
	assert_false(game.world.is_held_by("chest"), "not held")
	assert_true(_chest(game).can_use(), "and the chest is closed again")
	await _stop(game)


func test_a_chest_needs_a_name_of_its_own() -> void:
	for case in [['', "line 1, column 2"], ['{"chests": [{"at": [1, 2]}]}', "line 1, column 2"], ['{"chests": [{"at": [1, 2], "id": "a"}, {"at": [1, 3], "id": "a"}]}', "line 1, column 3"], ['{"chests": [{"at": [1, 2], "id": "a"}, {"at": [1, 3], "id": "b"}, {"at": [1, 1], "id": "c"}]}', "line 1, column 1"]]:
		var companion := Companion.parse(case[0], Grid.parse("PCC", "m.txt"), "m.json")
		assert_true(companion.messages.any(func(line: String) -> bool: return line.contains(case[1])), "%s: %s" % [case[0], str(companion.messages)])


func test_a_chest_blocks_walking() -> void:
	var grid := Grid.parse("PC.", "m.txt")
	assert_false(grid.is_open_floor(Vector2i(1, 0)), "nobody stands in it")
	assert_eq(grid.warnings.size() + grid.notes.size(), 0, "a known tile")


func test_without_pictures_a_stone_box_opens_the_same_way() -> void:
	var chest := Chest.new()
	tree.root.add_child(chest)
	chest.setup(Vector2i(1, 1), "x", 1, "res://no_such_%d.png")
	assert_false(chest.uses_picture(), "the stand-in")
	chest.show_frame(1)
	chest.pose(0.05, 0.1)
	assert_true(chest._lid.rotation.x < 0.0, "its lid lifts")
	chest.show_open()
	assert_false(chest.can_use(), "and it stays open")
	chest.free()
