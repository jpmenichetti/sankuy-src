extends "res://tests/test_case.gd"
## The painted pictures that fill the screen in a dialog scene.

const FullPicture := preload("res://scripts/ui/full_picture.gd")


## Every phase a tenth of a second.
func _config() -> Resource:
	var config: Resource = ConfigStore.pictures.duplicate()
	for kind: String in FullPicture.PHASES:
		for phase: String in FullPicture.PHASES[kind]:
			config.set("%s_%s_seconds" % [kind, phase], 0.1)
	return config


func test_each_kind_passes_through_its_phases_and_ends_once() -> void:
	for kind: String in FullPicture.PHASES:
		var picture := FullPicture.new()
		assert_true(picture.setup(kind, _config()), kind)
		var ends := [0]
		var seen: Array[String] = []
		picture.finished.connect(func() -> void: ends[0] += 1)
		picture.phase_started.connect(func(phase: String) -> void: seen.append(phase))
		tree.root.add_child(picture)
		picture.set_process(false)
		assert_eq(picture.size, Vector2(tree.root.get_visible_rect().size), kind + " covers everything")
		for i in 40:
			if ends[0] == 0:
				picture._process(0.025)
		assert_eq(seen, Array(FullPicture.PHASES[kind], TYPE_STRING, "", null), kind + " in order")
		assert_eq(ends[0], 1, "over once")
		assert_false(picture.visible, "and gone")
		await tree.process_frame


func test_the_laughter_comes_before_the_memory_is_seen() -> void:
	var phases: Array = FullPicture.PHASES["memory"]
	assert_true(phases.find("laughter") < phases.find("focus"))
	var picture := FullPicture.new()
	picture.setup("memory", _config())
	tree.root.add_child(picture)
	picture.set_process(false)
	picture._process(0.15)
	assert_eq(picture.phase(), "laughter")
	assert_eq(picture.material.get_shader_parameter("veil"), 1.0, "only gold so far")
	picture.queue_free()
	await tree.process_frame


func test_skipping_in_any_phase_takes_it_away_at_once() -> void:
	for kind: String in FullPicture.PHASES:
		for i in FullPicture.PHASES[kind].size():
			var picture := FullPicture.new()
			picture.setup(kind, _config())
			var skip := [false]
			picture.skipped = func() -> bool: return skip[0]
			var ends := [0]
			picture.finished.connect(func() -> void: ends[0] += 1)
			tree.root.add_child(picture)
			picture.set_process(false)
			picture._process(0.1 * i + 0.05)
			assert_eq(picture.phase(), FullPicture.PHASES[kind][i])
			skip[0] = true
			picture._process(0.001)
			assert_eq(ends[0], 1, kind + " " + FullPicture.PHASES[kind][i])
			assert_false(picture.visible)
			await tree.process_frame


func test_the_river_greys_downstream_of_the_streams_only() -> void:
	var found := FullPicture.river(ConfigStore.pictures, 16.0 / 9.0)
	var joins: PackedFloat32Array = found["joins"]
	var first := joins[0]
	for join in joins:
		first = minf(first, join)
	assert_true(first > 0.0, "the river starts above them")
	assert_eq(FullPicture.grey_from(first - 0.01, joins, found["arrivals"], found["speed"]), INF, "blue above, for ever")
	var below := FullPicture.grey_from(first + 0.3, joins, found["arrivals"], found["speed"])
	assert_true(below > ConfigStore.pictures.stream_seconds, "blue until the grey has run there")
	var line: PackedVector2Array = found["line"]
	var length := 0.0
	for i in line.size() - 1:
		length += line[i].distance_to(line[i + 1])
	assert_true(FullPicture.grey_from(length, joins, found["arrivals"], found["speed"]) + 0.6 < ConfigStore.pictures.vision_hold_seconds, "grey to the end while it is seen")


func test_the_mask_marks_water_and_leaves_the_banks() -> void:
	var mask := (load("res://assets/illustrations/vision_river_mask.png") as Texture2D).get_image()
	var size := Vector2(mask.get_size())
	var line: PackedVector2Array = ConfigStore.pictures.river_line
	for point in line.slice(1, -1):
		assert_true(mask.get_pixelv(Vector2i(point * size)).r > 0.5, "water at %s" % point)
	for point in line.slice(4, -2):
		for side in [-0.12, 0.12]:
			assert_true(mask.get_pixelv(Vector2i((point + Vector2(side, 0.0)) * size)).r < 0.5, "dry beside %s" % point)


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
