extends "res://tests/test_case.gd"
## The painted valley of the title screen and where things stand on it.

const LandingPicture := preload("res://scripts/ui/landing_picture.gd")
const LandingLayout := preload("res://scripts/ui/landing_layout.gd")
const FirstScale := preload("res://scripts/story/first_scale.gd")

const SIZES := [Vector2(1280, 720), Vector2(1280, 960), Vector2(1720, 720)]


func _picture() -> LandingPicture:
	var picture := LandingPicture.new()
	picture.config = ConfigStore.title
	picture.layout = LandingLayout.load_from()
	tree.root.add_child(picture)
	# So a test can give it any window's size.
	picture.set_anchors_preset(Control.PRESET_TOP_LEFT)
	return picture


func _with(flags: Array, breathing: bool) -> LandingPicture:
	var picture := LandingPicture.new()
	picture.config = ConfigStore.title
	picture.layout = LandingLayout.load_from()
	picture.flags = flags
	picture.breathing = breathing
	tree.root.add_child(picture)
	picture.set_anchors_preset(Control.PRESET_TOP_LEFT)
	picture.size = SIZES[0]
	return picture


func _drawn(picture: LandingPicture) -> int:
	return picture.layers["village"].material.get_shader_parameter("count")


func test_the_first_scale_heals_one_patch() -> void:
	var sick := _with([], false)
	var all: int = sick.layout.patches.size()
	assert_true(all >= 3, "several patches")
	assert_eq(_drawn(sick), all)
	await _stop(sick)
	var healed := _with([FirstScale.TAKEN], false)
	assert_eq(_drawn(healed), all - 1)
	await _stop(healed)


## A flag typed by hand that the game never saves would leave its patch sick
## for good, and nothing else would say so.
func test_every_patch_waits_for_a_flag_the_game_saves() -> void:
	var saved := ["", FirstScale.TAKEN]
	for patch: Dictionary in LandingLayout.load_from().patches:
		assert_true(patch["healed_by"] in saved,
			"config/landing.json: \"%s\" is not a flag the game saves; take it from the script that sets it" % patch["healed_by"])


func test_a_bad_patch_is_reported_and_the_others_stay() -> void:
	var path := "user://test_landing_patches.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"patches": [{"at": [0.5, 0.5]}, {"at": [0.2, 0.8], "size": [0.1, 0.05]}]}')
	file.close()
	var layout: RefCounted = LandingLayout.load_from(path)
	assert_eq(layout.problems.size(), 1, str(layout.problems))
	assert_eq(layout.patches.size(), 1)
	assert_eq(layout.patches[0]["healed_by"], "")
	DirAccess.remove_absolute(path)


func test_the_hills_are_still_until_they_breathe() -> void:
	for breathing: bool in [false, true]:
		var picture := _with([], breathing)
		var hills: TextureRect = picture.layers["hills"]
		var least := hills.size.y
		var most := hills.size.y
		for i in 32:
			picture.step(ConfigStore.title.breath_seconds / 32.0)
			least = minf(least, hills.size.y)
			most = maxf(most, hills.size.y)
			assert_almost(hills.position.y + hills.size.y, picture.size.y, 0.01, "the bottom stays")
		var expected: float = ConfigStore.title.breath_share if breathing else 0.0
		assert_almost(most / least - 1.0, expected, 0.001, "breathing %s" % breathing)
		await _stop(picture)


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
