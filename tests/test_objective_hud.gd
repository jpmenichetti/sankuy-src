extends "res://tests/test_case.gd"
## The objective line and marker in a running game.

const GAME := "res://scenes/game.tscn"
var _saved_fade := 0.0


func _game(map_name: String = "") -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	game.ulun.finish_walk()
	await tree.process_frame
	await tree.process_frame
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func test_the_line_writes_the_tag_with_its_icon_and_a_red_marker_floats_over_the_exit() -> void:
	var game := await _game()
	while game.runner.is_playing():
		game.runner.interact()
	game.story.set_flag("seen:farm_nay_intro")
	await tree.process_frame
	await tree.process_frame
	var hud: Control = game.objective_hud
	assert_true(hud.visible, "shown")
	assert_true(hud.shown_text().begins_with("Ask about the grey in") and hud.shown_text().ends_with(" Sankan"), "the tag became the name")
	assert_true(hud.shown_markup().contains("icon_sankan.png[/img] Sankan"), "with the drawn icon, not the emoji")
	assert_eq(hud.marker_count(), 1, "one marker, on the village exit")
	assert_eq((hud.get_node("Heading/Words") as Label).text, "Next goal", "the heading from the file")
	assert_true((hud.get_node("Heading") as Control).visible, "with the goal")
	await _stop(game)


func test_the_line_and_marker_hide_during_a_scene_and_in_the_menu() -> void:
	var game := await _game()
	while game.runner.is_playing():
		game.runner.interact()
	await tree.process_frame
	assert_true(game.objective_hud.visible, "visible when free")
	game.runner.play("farm_nay_intro")
	await tree.process_frame
	await tree.process_frame
	assert_false(game.objective_hud.visible, "hidden during dialog")
	while game.runner.is_playing():
		game.runner.interact()
	await tree.process_frame
	await tree.process_frame
	assert_true(game.objective_hud.visible, "back after the scene")
	game.menu.open()
	await tree.process_frame
	assert_false(game.objective_hud.visible, "hidden in the menu")
	game.menu.close()
	await _stop(game)


func test_a_target_out_of_view_puts_the_marker_on_the_screen_edge() -> void:
	var hud: Control = load("res://scripts/ui/objective_hud.gd").new()
	tree.root.add_child(hud)
	var view := Rect2(0, 0, 1280, 720)
	var points: Array[Vector2] = [Vector2(5000, 360), Vector2(640, 360)]
	hud.show_markers(points, view)
	var far: Node2D = hud.get_node("Marker")
	assert_true(view.grow(-ConfigStore.objective.edge_margin + 0.5).has_point(far.position), "kept inside the margin")
	assert_almost(far.position.x, 1280.0 - ConfigStore.objective.edge_margin, 0.5, "at the right edge")
	assert_eq(hud.marker_count(), 2, "two markers")
	hud.hide_markers()
	assert_eq(hud.marker_count(), 0, "all hidden")
	hud.queue_free()


func test_the_objective_numbers_are_clamped() -> void:
	var config := ConfigStore.ObjectiveConfig.new()
	config.text_size = 1
	config.marker_size = 500.0
	assert_eq(config.clamp_values().size(), 2, "two fields fixed")


func test_a_new_goal_pulses_once_and_the_same_one_again_does_not() -> void:
	var hud: Control = load("res://scripts/ui/objective_hud.gd").new()
	tree.root.add_child(hud)
	hud.set_heading("Next goal")
	var config: Resource = ConfigStore.objective
	hud.set_text("One")
	hud._process(config.pulse_seconds * 0.5)
	assert_true(hud.pulse() > 1.1, "swelling")
	hud._process(config.highlight_seconds)
	assert_eq(hud.pulse(), 1.0, "back to size")
	hud.set_text("One")
	hud._process(config.pulse_seconds * 0.5)
	assert_eq(hud.pulse(), 1.0, "the same goal does not pulse again")
	hud.set_text("Two")
	hud._process(config.pulse_seconds * 0.5)
	assert_true(hud.pulse() > 1.1, "a new one does")
	hud.queue_free()


func test_the_heading_hides_with_the_text_and_when_the_file_has_none() -> void:
	var hud: Control = load("res://scripts/ui/objective_hud.gd").new()
	tree.root.add_child(hud)
	var row: Control = hud.get_node("Heading")
	hud.set_text("Go")
	assert_false(row.visible, "no heading in the file")
	assert_eq(hud.shown_text(), "Go", "the goal stays")
	hud.set_heading("Next goal")
	assert_true(row.visible)
	hud.set_text("")
	assert_false(row.visible, "gone with the text")
	hud.queue_free()
