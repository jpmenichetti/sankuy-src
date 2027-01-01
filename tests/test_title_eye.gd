extends "res://tests/test_case.gd"
## The eye in the title's "u".

const TitleEye := preload("res://scripts/ui/title_eye.gd")


func _named() -> Label:
	var label := Label.new()
	label.text = "Sankuy"
	label.add_theme_font_size_override("font_size", ConfigStore.title.name_size)
	label.size = Vector2(1280, 160)
	tree.root.add_child(label)
	return label


func _eye_in(label: Label) -> TitleEye:
	var eye := TitleEye.new()
	eye.config = ConfigStore.title
	label.add_child(eye)
	eye.set_process(false)
	return eye


func _stop(label: Label) -> void:
	label.queue_free()
	await tree.process_frame


func test_it_sits_in_the_u() -> void:
	var label := _named()
	var eye := _eye_in(label)
	var font := label.get_theme_font("font")
	var size: int = ConfigStore.title.name_size
	var left := (label.size.x - font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x) / 2.0
	var from := left + font.get_string_size("Sank", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var to := left + font.get_string_size("Sanku", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	assert_true(eye.position.x > from and eye.position.x < to, "%s not in %s..%s" % [eye.position.x, from, to])
	assert_true(eye.position.y < font.get_ascent(size), "above the baseline")
	await _stop(label)


func test_it_blinks_now_and_then_and_opens_again() -> void:
	var label := _named()
	var eye := _eye_in(label)
	var config: Resource = ConfigStore.title
	assert_true(eye.next_blink >= config.blink_min_seconds and eye.next_blink <= config.blink_max_seconds, str(eye.next_blink))
	eye.step(eye.next_blink)
	eye.step(config.blink_seconds / 2.0)
	assert_true(eye.openness < 0.1, "shut: %s" % eye.openness)
	eye.step(config.blink_seconds)
	assert_eq(eye.openness, 1.0)
	assert_true(eye.next_blink >= config.blink_min_seconds)
	await _stop(label)


func test_the_pupil_looks_toward_a_spot_and_stays_in() -> void:
	var label := _named()
	var eye := _eye_in(label)
	eye.look_toward(eye.global_position + Vector2(400, 300))
	assert_true(eye.gaze.x > 0.0 and eye.gaze.y > 0.0)
	assert_almost(eye.gaze.length(), eye.reach(), 0.01)
	assert_true(eye.gaze.length() + eye.width() * 0.12 < eye.width() * 0.27, "inside the iris")
	await _stop(label)
