extends "res://tests/test_case.gd"
## The painted valley of the title screen and where things stand on it.

const LandingPicture := preload("res://scripts/ui/landing_picture.gd")
const LandingLayout := preload("res://scripts/ui/landing_layout.gd")

const SIZES := [Vector2(1280, 720), Vector2(1280, 960), Vector2(1720, 720)]


func _picture() -> LandingPicture:
	var picture := LandingPicture.new()
	picture.config = ConfigStore.title
	picture.layout = LandingLayout.load_from()
	tree.root.add_child(picture)
	# So a test can give it any window's size.
	picture.set_anchors_preset(Control.PRESET_TOP_LEFT)
	return picture


func _stop(picture: LandingPicture) -> void:
	picture.ulun.free()
	picture.queue_free()
	await tree.process_frame


func test_the_layout_file_reads_cleanly() -> void:
	assert_eq(LandingLayout.load_from().problems, [] as Array[String])


func test_a_missing_or_broken_layout_is_reported_and_has_places() -> void:
	var missing: RefCounted = LandingLayout.load_from("res://config/nothing.json")
	assert_eq(missing.problems.size(), 1)
	assert_true(missing.options.x > 0.5, "the options still go on the right")
	var path := "user://test_landing.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"options": "right", "ulun": {"x": 0.3}}')
	file.close()
	var broken: RefCounted = LandingLayout.load_from(path)
	assert_eq(broken.problems.size(), 1, str(broken.problems))
	assert_eq(broken.ulun_x, 0.3, "what is right is still read")
	DirAccess.remove_absolute(path)


func test_there_are_four_layers_and_ulun() -> void:
	var picture := _picture()
	assert_eq(picture.layers.keys(), ["sky", "hills", "village", "foreground"])
	for layer: TextureRect in picture.layers.values():
		assert_true(layer.texture != null, "a painting or a stand-in: %s" % layer.name)
	assert_true(picture.ulun.texture.resource_path.ends_with("farmer_back_side.png"), "never with the sword")
	await _stop(picture)


func test_the_layers_cover_any_window_and_keep_their_shape() -> void:
	var picture := _picture()
	for window: Vector2 in SIZES:
		picture.size = window
		# Through a whole sway, the farthest points included.
		for i in 48:
			picture.step(ConfigStore.title.drift_seconds / 48.0)
			for layer: TextureRect in picture.layers.values():
				var shown := Rect2(layer.position, layer.size)
				assert_true(shown.grow(0.5).encloses(Rect2(Vector2.ZERO, window)), "%s at %s: %s" % [layer.name, window, shown])
				var shape := layer.texture.get_size()
				assert_almost(layer.size.x / layer.size.y, shape.x / shape.y, 0.001, "%s is stretched" % layer.name)
		assert_true(Rect2(Vector2.ZERO, window).encloses(Rect2(picture.ulun.position, picture.ulun.size)), "Ulun at %s" % window)
		assert_true(Rect2(picture.ulun.position, picture.ulun.size).has_point(picture.head()))
	await _stop(picture)


func test_ulun_drifts_with_the_rise() -> void:
	var picture := _picture()
	picture.size = SIZES[0]
	var rise: TextureRect = picture.layers["foreground"]
	var apart := picture.ulun.position.x - rise.position.x
	picture.step(ConfigStore.title.drift_seconds / 4.0)
	assert_almost(picture.ulun.position.x - rise.position.x, apart, 0.001)
	await _stop(picture)
