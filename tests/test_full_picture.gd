extends "res://tests/test_case.gd"
## The painted pictures that fill the screen in a dialog scene.

const FullPicture := preload("res://scripts/ui/full_picture.gd")


func _config() -> Resource:
	var config: Resource = ConfigStore.pictures.duplicate()
	config.fade_in_seconds = 0.1
	config.hold_seconds = 0.2
	config.fade_out_seconds = 0.1
	return config


func test_it_fills_the_screen_and_leaves_by_itself() -> void:
	for kind in ["vision", "memory"]:
		var picture := FullPicture.new()
		assert_true(picture.setup(kind, _config()), kind)
		var ends := [0]
		picture.finished.connect(func() -> void: ends[0] += 1)
		tree.root.add_child(picture)
		assert_eq(picture.size, Vector2(tree.root.get_visible_rect().size), kind + " covers everything")
		picture._process(0.2)
		assert_almost(picture.modulate.a, 1.0, 0.001, kind + " is fully there")
		assert_eq(ends[0], 0, "not over yet")
		picture._process(0.3)
		assert_eq(ends[0], 1, "over once")
		assert_false(picture.visible, "and gone")
		await tree.process_frame


func test_skipping_takes_it_away_at_once() -> void:
	var picture := FullPicture.new()
	picture.setup("vision", _config())
	picture.skipped = func() -> bool: return true
	var ends := [0]
	picture.finished.connect(func() -> void: ends[0] += 1)
	tree.root.add_child(picture)
	picture._process(0.001)
	assert_eq(ends[0], 1)
	assert_false(picture.visible)
	await tree.process_frame


func test_missing_pictures_have_stand_ins() -> void:
	for kind in ["vision", "memory"]:
		var picture := FullPicture.new()
		picture.picture_dir = "res://assets/none/"
		assert_true(picture.setup(kind, _config()), kind + " still shows something")
		picture.free()


func test_an_unknown_picture_is_refused() -> void:
	var picture := FullPicture.new()
	assert_false(picture.setup("sunset", _config()))
	picture.free()


func test_a_smoothed_stream_keeps_its_ends() -> void:
	var line := PackedVector2Array([Vector2(0.1, 0.2), Vector2(0.4, 0.3), Vector2(0.5, 0.9)])
	var smooth := FullPicture._smooth(line)
	assert_eq(smooth.size(), FullPicture.STREAM_POINTS)
	assert_true(smooth[0].is_equal_approx(line[0]), "starts where it did")
	assert_true(smooth[-1].is_equal_approx(line[-1]), "ends where it did")
