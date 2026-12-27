extends "res://tests/test_case.gd"
## Kalunuyki's figure, the sword's eye and the bubble in the real game, with the
## real ruins and the approved dialog.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const State := preload("res://scripts/dialog/dialog_runner.gd").State
const ALTAR := Vector2i(29, 6)
const PASSAGE := Vector2i(4, 13)

var _saved := {}


func test_taking_the_sword_he_appears_with_his_name_and_stays_through_the_collapse() -> void:
	var game := await _game(ALTAR)
	game.runner.play("ruins_sword_wakes")
	await _check_whole_story(game)
	await _stop(game)


func test_leaving_the_sword_first_ends_the_same_way() -> void:
	var game := await _game(ALTAR)
	game.runner.play("ruins_find_sword_leave")
	await _check_whole_story(game)
	await _stop(game)


## Reads on to the end, checking the figure and the eye at every stop.
func _check_whole_story(game: Node) -> void:
	var named := false
	var his_lines := 0
	var faint_lines := 0
	for i in 4000:
		await tree.process_frame
		if not game.runner.is_playing():
			break
		var text: String = game.dialog_box.plain_text()
		var goal: float = game.ulun.held_sword.eye_glow_goal
		if game.runner.state == State.EVENT:
			assert_eq(goal, 0.0, "no glow during an event")
			assert_eq(game.spirit.is_showing(), named, "the figure during an event")
			continue
		var his: bool = game.runner.current_speaker == "Kalunuyki"
		if his:
			his_lines += 1
			named = named or text.begins_with("I am")
		assert_eq(game.spirit.is_showing(), named, text)
		assert_eq(goal > 0.0, his, "glow on: " + text)
		if text.begins_with("...Old stories"):
			faint_lines += 1
			assert_true(game.spirit.is_faint(), "fainter")
			assert_almost(goal, ConfigStore.spirit.glow_faint_strength, 0.001, "fainter glow")
		else:
			assert_false(game.spirit.is_faint(), "not faint: " + text)
		game.runner.interact()
	assert_false(game.runner.is_playing(), "the story ended")
	assert_true(game.story.seen("ruins_guide"), "with the sun line")
	assert_true(named and his_lines >= 10 and faint_lines == 1, "his lines were seen (%d)" % his_lines)
	assert_false(game.spirit.is_showing(), "and he leaves")
	game.spirit._process(5.0)
	assert_false(game.spirit.visible, "faded out")


func test_skipping_from_the_first_line_never_shows_him() -> void:
	var game := await _game(ALTAR)
	game.runner.play("ruins_sword_wakes")
	game.runner.skip()
	for i in 600:
		await tree.process_frame
		assert_false(game.spirit.visible, "not shown")
		if not game.runner.is_playing():
			break
	assert_false(game.runner.is_playing(), "the scene ended")
	await _stop(game)


func test_without_the_sword_he_does_not_show_on_his_own_line() -> void:
	var game := await _game(ALTAR)
	game.runner.play("ruins_guide")
	await _frames(5)
	assert_eq(game.runner.current_speaker, "Kalunuyki", "setup: his line")
	assert_false(game.spirit.visible, "no figure")
	await _stop(game)


func test_glow_and_off_keep_the_bubble_where_it_was() -> void:
	var game := await _game(PASSAGE, true)
	game.runner.play("ruins_call_to_shrine")
	var panel: Control = game.dialog_box.get_node("Panel")
	# The camera glides on for a moment; hold it still to compare positions.
	game.camera.set_process(false)
	game.camera.set_physics_process(false)
	for choice in ["off", "glow"]:
		ConfigStore.spirit.show = choice
		await _frames(3)
		assert_false(game.spirit.is_showing(), choice)
		assert_eq(game.ulun.held_sword.eye_glow_goal > 0.0, choice == "glow", "the eye with " + choice)
		# The placement from before the figure existed, worked out here.
		var cfg: Resource = ConfigStore.dialog
		var screen: Vector2 = game.dialog_box.get_viewport_rect().size
		var head: Vector2 = game.camera.unproject_position(game.ulun.global_position + Vector3.UP * (ConfigStore.player.sprite_height_tiles + 0.1))
		var left := clampf(head.x - panel.size.x / 2.0, cfg.box_margin, maxf(cfg.box_margin, screen.x - panel.size.x - cfg.box_margin))
		var top := maxf(cfg.box_margin, head.y - cfg.bubble_gap - cfg.pointer_height - panel.size.y)
		assert_true(panel.position.distance_to(Vector2(left, top)) < 1.0, "%s: %s, expected %s" % [choice, panel.position, Vector2(left, top)])
	ConfigStore.spirit.show = "figure"
	await _frames(3)
	assert_true(game.spirit.is_showing() and game.spirit.visible, "switched back during the scene")
	await _stop(game)


func test_no_approved_line_of_his_covers_a_head_at_1280_by_720() -> void:
	var window := tree.root
	var saved_size := window.size
	window.size = Vector2i(1280, 720)
	var checked := 0
	for place in [[ALTAR, ["ruins_guide", "ruins_sword_wakes"]], [PASSAGE, ["ruins_call_to_shrine"]], [Vector2i(29, 9), ["ruins_statues_after"]], [Vector2i(27, 4), ["ruins_sun_carving"]], [Vector2i(10, 6), ["field_collapsed"]]]:
		var game := await _game(place[0], true)
		assert_eq(game.dialog_box.get_viewport_rect().size, Vector2(1280, 720), "setup: the screen size")
		var panel: Control = game.dialog_box.get_node("Panel")
		game.runner.play("ruins_guide")
		await _frames(2)
		for scene in place[1]:
			for item in game.dialog_store.scene(scene)["items"]:
				if item["type"] != "line" or item["speaker"] != "KALUNUYKI" or item.get("spirit", "") == "voice":
					continue
				game.runner._show_line(item)
				await _frames(2)
				var bubble := Rect2(panel.position, panel.size)
				var tile: float = 720.0 / game.camera.size
				for head in [game.spirit.head_point(), game.ulun.global_position + Vector3.UP * ConfigStore.player.sprite_height_tiles]:
					var top: Vector2 = game.camera.unproject_position(head)
					var face := Rect2(top.x - tile * 0.3, top.y, tile * 0.6, tile * 0.6)
					assert_false(bubble.intersects(face), "%s at %s covers %s: %s" % [bubble, place[0], face, item["text"]])
				assert_true(Rect2(0, 0, 1280, 720).encloses(bubble), "on screen: " + item["text"])
				checked += 1
		await _stop(game)
	assert_true(checked >= 15, "every line was checked (%d)" % checked)
	window.size = saved_size


func test_changing_map_removes_him_at_once() -> void:
	var game := await _game(PASSAGE, true)
	game.runner.play("ruins_call_to_shrine")
	await _frames(5)
	assert_true(game.spirit.visible, "setup: he shows")
	game.load_map("village")
	assert_false(game.spirit.visible, "gone")
	await _stop(game)


func test_he_changes_nothing_ulun_sees_or_bumps_into() -> void:
	var results := []
	for choice in ["figure", "off"]:
		var game := await _game(ALTAR, true)
		ConfigStore.spirit.show = choice
		# He has to hold still: what he sees mid-turn depends on frame times.
		game.ulun.look.hold = Vector2.LEFT
		game.runner.play("ruins_guide")
		for i in 60:
			await tree.physics_frame
		assert_eq(game.spirit.visible, choice == "figure", "setup: " + choice)
		var bodies: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(game.ulun.global_position + Vector3(0, 0.5, 0), game.ulun.global_position + Vector3(-6, 0.5, -1), 0xFFFFFFFF, [game.ulun.get_rid()]))
		var sight := []
		for i in 16:
			var at: Vector3 = game.ulun.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 16.0) * 2.0
			sight.append(game.vision.visibility.is_point_visible(Vector2(at.x, at.z)))
		results.append([bodies.get("position", Vector3.INF), sight, tree.get_nodes_in_group("light_cards").size(), tree.get_nodes_in_group("npcs").size()])
		await _stop(game)
	assert_eq(results[0], results[1], "the same with and without him")


func _game(cell: Vector2i, with_sword := false) -> Node:
	MessageOverlay.clear_all()
	_saved = {"shake": ConfigStore.camera.shake_seconds, "speed": ConfigStore.dialog.characters_per_second, "rubble": ConfigStore.level.rubble_settle_seconds, "crack": ConfigStore.level.ceiling_crack_seconds, "show": ConfigStore.spirit.show}
	ConfigStore.camera.shake_seconds = 0.1
	ConfigStore.level.rubble_settle_seconds = 0.1
	ConfigStore.level.ceiling_crack_seconds = 0.1
	ConfigStore.dialog.characters_per_second = 0.0
	ConfigStore.spirit.show = "figure"
	var game: Node = load(GAME).instantiate()
	game.level_name = "ruins"
	tree.root.add_child(game)
	# Only the scenes a test plays, not the ones on the floor here.
	game.set_physics_process(false)
	await tree.physics_frame
	if with_sword:
		game.story.set_flag("has_sword")
	game.ulun.teleport(Grid.world_position(cell))
	game.camera.snap()
	await tree.physics_frame
	await tree.physics_frame
	return game


func _frames(count: int) -> void:
	for i in count:
		await tree.process_frame


func _stop(game: Node) -> void:
	ConfigStore.camera.shake_seconds = _saved["shake"]
	ConfigStore.dialog.characters_per_second = _saved["speed"]
	ConfigStore.level.rubble_settle_seconds = _saved["rubble"]
	ConfigStore.level.ceiling_crack_seconds = _saved["crack"]
	ConfigStore.spirit.show = _saved["show"]
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame
	await tree.process_frame
