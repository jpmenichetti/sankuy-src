extends "res://tests/test_case.gd"
## The dialog box: speaker, icons, escaping and typing.

const BoxScene := preload("res://scenes/dialog_box.tscn")
const Terms := preload("res://scripts/dialog/terms.gd")

const TERMS := '{"terms": [' \
	+ '{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true},' \
	+ '{"id": "Ñay", "name": "Ñay", "icon": "🌸", "speaks": true},' \
	+ '{"id": "Nalmuy", "name": "Nalmuy", "icon": "🌾", "speaks": true},' \
	+ '{"id": "Nilpauyki", "name": "Nilpauyki", "icon": "🗡️", "speaks": false}]}'


func _box() -> Control:
	var box: Control = BoxScene.instantiate()
	tree.root.add_child(box)
	return box


func _pieces(text: String) -> Array[Dictionary]:
	var problems: Array[String] = []
	return Terms.parse(TERMS).split(text, "t:1", problems)


func _speaker(id: String) -> Dictionary:
	var problems: Array[String] = []
	return Terms.parse(TERMS).resolve_speaker(id, "t:1", problems)


func test_a_line_shows_the_speaker_name_and_the_name_inside_the_text_after_its_icon() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Morning, {Nalmuy}."))
	box.finish()
	assert_eq(box.speaker_text(), "Ulun", "speaker name")
	assert_eq(box.plain_text(), "Morning, 🌾 Nalmuy.", "icon before the name inside the text")
	box.queue_free()


func test_a_speaker_with_a_picture_shows_it_and_one_without_shows_its_emoji() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Hi."))
	assert_true(FileAccess.file_exists("res://assets/ui/icon_ulun.png"), "setup: the Ulun icon exists")
	assert_true(box.speaker_icon_is_image(), "Ulun's icon is a picture")
	box.show_line(_speaker("NALMUY"), _pieces("Hi."))
	assert_false(box.speaker_icon_is_image(), "Nalmuy has no picture")
	assert_eq(box.speaker_icon_emoji(), "🌾", "the emoji")
	box.queue_free()


func test_brackets_in_a_line_show_as_text_and_do_not_make_bold() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("A [b]bold[/b] move."))
	box.finish()
	assert_eq(box.plain_text(), "A [b]bold[/b] move.", "shown as written")
	box.queue_free()


func test_only_part_of_a_line_shows_halfway_and_finish_shows_it_all() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("x".repeat(100)))
	var finished := [0]
	box.line_finished.connect(func() -> void: finished[0] += 1)
	var full_time: float = 100.0 / box.config.characters_per_second
	box.advance(full_time / 2.0)
	var shown: int = box.visible_character_count()
	assert_true(shown > 30 and shown < 70, "about half is showing (%d)" % shown)
	assert_false(box.is_finished(), "not finished")
	box.finish()
	assert_eq(box.visible_character_count(), 100, "everything shows")
	assert_true(box.is_finished(), "finished")
	assert_eq(finished[0], 1, "reported once")
	box.finish()
	assert_eq(finished[0], 1, "finishing again doesn't report again")
	box.queue_free()


func test_typing_to_the_end_reports_the_line_finished() -> void:
	var box := _box()
	var finished := [0]
	box.show_line(_speaker("ULUN"), _pieces("Short."))
	box.line_finished.connect(func() -> void: finished[0] += 1)
	box.advance(10.0)
	assert_eq(finished[0], 1, "finished by typing")
	box.queue_free()


func test_zero_characters_per_second_shows_a_line_at_once() -> void:
	var box := _box()
	box.config = DialogConfig.new()
	box.config.characters_per_second = 0.0
	box.show_line(_speaker("ULUN"), _pieces("All at once."))
	assert_true(box.is_finished(), "finished at once")
	assert_eq(box.visible_character_count(), box.total_character_count(), "everything shows")
	box.queue_free()


func test_the_bubble_sits_above_the_speaker_and_stays_on_screen() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Hello there."))
	box.point_at(Vector2(600, 900))
	box._process(0.0)
	var panel: Control = box.get_node("Panel")
	assert_true(panel.position.y + panel.size.y <= 900.0, "the bubble is above the speaker's head")
	assert_true(box.get_node("Pointer").visible, "with a pointer")
	box.point_at(Vector2(-300, 900))
	box._process(0.0)
	assert_true(panel.position.x >= 0.0, "kept on the screen's left edge")
	box.queue_free()


func test_the_hint_names_the_keys_for_the_device() -> void:
	var box := _box()
	box.set_hint(false)
	assert_true(box.get_node("Panel").find_child("Hint", true, false).text.contains("Esc"), "keyboard hint")
	box.set_hint(true)
	assert_true(box.get_node("Panel").find_child("Hint", true, false).text.contains("Start"), "gamepad hint")
	box.queue_free()


func test_the_bubble_keeps_clear_of_an_area_above_it_or_below_it() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Hello."))
	box.point_at(Vector2(600, 500))
	var panel: Control = box.get_node("Panel")
	var pointer: Polygon2D = box.get_node("Pointer")
	var screen: Vector2 = box.get_viewport_rect().size
	var high := Rect2(560, screen.y - 160.0, 80, 100)
	box.keep_clear(high)
	box._process(0.0)
	assert_true(panel.position.y + panel.size.y < high.position.y, "above when it fits")
	assert_true(pointer.polygon[2].y > pointer.polygon[0].y, "pointer down")
	var low := Rect2(560, 60, 80, 100)
	box.keep_clear(low)
	box._process(0.0)
	assert_true(panel.position.y > low.end.y, "below when it does not fit above")
	assert_true(pointer.polygon[2].y < pointer.polygon[0].y, "pointer up")
	assert_true(pointer.polygon[2].y >= low.end.y, "and off the area")
	box.queue_free()


func test_the_bubble_stays_off_the_wider_area_only_when_it_fits() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Hello."))
	box.point_at(Vector2(600, 500))
	var panel: Control = box.get_node("Panel")
	var screen: Vector2 = box.get_viewport_rect().size
	var speaker := Rect2(560, screen.y - 160.0, 80, 100)
	var both := speaker.merge(Rect2(700, screen.y - 300.0, 80, 240))
	box.keep_clear(speaker, both)
	box._process(0.0)
	assert_true(panel.position.y + panel.size.y < both.position.y, "off both when there is room")
	assert_almost(box.get_node("Pointer").polygon[2].y, speaker.position.y - box.config.bubble_gap, 0.01, "and the tip still reaches the speaker")
	box.keep_clear(speaker, Rect2(560, 40, 220, screen.y - 80.0))
	box._process(0.0)
	assert_false(Rect2(panel.position, panel.size).intersects(speaker), "off the speaker when there is not")
	box.queue_free()


func test_without_an_area_the_bubble_sits_right_over_the_anchor_as_before() -> void:
	var box := _box()
	box.show_line(_speaker("ULUN"), _pieces("Hello."))
	box.point_at(Vector2(700, 600))
	box.keep_clear(Rect2())
	box._process(0.0)
	var panel: Control = box.get_node("Panel")
	assert_almost(panel.position.y + panel.size.y, 600.0 - box.config.bubble_gap - box.config.pointer_height, 0.01, "bottom edge")
	assert_eq(box.get_node("Pointer").polygon[2], Vector2(700, 600.0 - box.config.bubble_gap), "pointer tip")
	box.queue_free()


func test_the_bubble_keeps_its_side_for_a_line_while_the_camera_moves_a_little() -> void:
	var box := _box()
	var panel: Control = box.get_node("Panel")
	box.point_at(Vector2(600, 400))
	box.show_line(_speaker("ULUN"), _pieces("Hello."))
	box._process(0.0)
	var limit: float = panel.size.y + box.config.box_margin + box.config.bubble_gap + box.config.pointer_height
	for start in [[limit + 5.0, true], [limit - 5.0, false]]:
		box.show_line(_speaker("ULUN"), _pieces("Hello."))
		for i in 5:
			box.keep_clear(Rect2(560, start[0], 80, 60))
			box._process(0.0)
		for shift in [-5.0, 5.0, -8.0, 0.0]:
			box.keep_clear(Rect2(560, limit + shift, 80, 60))
			box._process(0.0)
			assert_eq(panel.position.y < limit, start[1], "from %s, moved to %s" % [start[0] - limit, shift])
			assert_false(Rect2(panel.position, panel.size).intersects(box._clear_area), "still clear")
	box.queue_free()


func test_the_gamepad_hint_names_playstation_buttons() -> void:
	var box: Control = load("res://scripts/ui/dialog_box.gd").new()
	tree.root.add_child(box)
	box.set_hint(true)
	assert_eq(box._hint.text, "Cross (A): next   Options (Start): skip scene")
	box.queue_free()
	await tree.process_frame
