extends "res://tests/test_case.gd"
## The guardian's sword arm: a picture of its own that turns at the shoulder.

const GuardianVisuals := preload("res://scripts/enemies/guardian_visuals.gd")
const GuardianBrain := preload("res://scripts/enemies/guardian_brain.gd")


func _guardian(pictures := true) -> Node3D:
	var guardian: Node3D = GuardianVisuals.new()
	tree.root.add_child(guardian)
	guardian.position = Vector3(3, 0, 4)
	guardian.setup(ConfigStore.guardian, GuardianVisuals.CHARACTER_DIR if pictures else "res://nowhere/")
	return guardian


func test_the_shoulder_stays_on_its_mark_at_every_angle() -> void:
	var guardian := _guardian()
	var mark: Vector3 = ConfigStore.guardian.front_shoulder
	for turned in [false, true]:
		guardian.flipped = turned
		for degrees in range(-60, 200, 20):
			guardian.arm_degrees = degrees
			guardian.refresh()
			var off: Vector3 = guardian.arm_point(ConfigStore.guardian.arm_pivot) - guardian.body_point(Vector2(mark.x, mark.y))
			assert_true(Vector2(off.x, off.y).length() < 0.001, "at %d degrees it is off by %s" % [degrees, off])
	guardian.free()


func test_a_mirrored_view_mirrors_the_shoulder_and_the_angle() -> void:
	var guardian := _guardian()
	guardian.arm_degrees = 70.0
	guardian.lean_degrees = 5.0
	var tip := Vector2(512, 1010)
	guardian.refresh()
	var shoulder: Vector3 = guardian.shoulder_point() - guardian.position
	var end: Vector3 = guardian.arm_point(tip) - guardian.position
	assert_true(end.x < shoulder.x, "the blade points away from the body")
	guardian.flipped = true
	guardian.refresh()
	var mirrored: Vector3 = guardian.shoulder_point() - guardian.position
	var mirrored_end: Vector3 = guardian.arm_point(tip) - guardian.position
	assert_true(mirrored.is_equal_approx(Vector3(-shoulder.x, shoulder.y, shoulder.z)), "%s and %s" % [shoulder, mirrored])
	assert_true(mirrored_end.is_equal_approx(Vector3(-end.x, end.y, end.z)), "%s and %s" % [end, mirrored_end])
	guardian.free()


func test_without_pictures_the_blocks_turn_their_arm_the_same_way() -> void:
	var drawn := _guardian()
	var blocks := _guardian(false)
	assert_true(drawn.uses_pictures)
	assert_false(blocks.uses_pictures)
	for degrees in [27.0, 165.0, -24.0]:
		for guardian in [drawn, blocks]:
			guardian.arm_degrees = degrees
			guardian.refresh()
		assert_true(drawn.arm_point(Vector2(512, 1000)).is_equal_approx(blocks.arm_point(Vector2(512, 1000))), "at %d degrees" % degrees)
	drawn.free()
	blocks.free()


func test_the_raised_shield_hides_the_arm_that_carries_it() -> void:
	var guardian := _guardian()
	var cfg: Resource = ConfigStore.guardian
	guardian.shield_raise = 1.0
	for turned in [false, true]:
		guardian.flipped = turned
		guardian.refresh()
		var middle: Vector3 = guardian._shield.global_position
		var radius: float = cfg.height_tiles * cfg.shield_size * 0.45
		var arm: Sprite3D = guardian._forearm.get_child(0)
		var picture := arm.texture.get_image()
		for y in range(0, picture.get_height(), 8):
			for x in range(0, picture.get_width(), 8):
				if picture.get_pixel(x, y).a < 0.5:
					continue
				var from: Vector2 = (Vector2(x, y) - cfg.elbow) * arm.pixel_size
				var at: Vector3 = guardian._forearm.global_transform * Vector3(-from.x if turned else from.x, -from.y, 0.0)
				assert_true(Vector2(at.x - middle.x, at.y - middle.y).length() < radius, "arm pixel %d, %d shows" % [x, y])
	guardian.free()


func test_the_swing_warns_first_and_ends_at_rest() -> void:
	var cfg: Resource = ConfigStore.guardian
	var at := func(time: float) -> float: return GuardianVisuals.swing_pose(cfg, time, 1.0)["arm"]
	assert_almost(at.call(0.0), cfg.rest_degrees, 0.01)
	assert_almost(at.call(0.99), cfg.raised_degrees, cfg.tremble_degrees + 0.01, "up through the warning")
	assert_almost(at.call(1.0 + cfg.swing_seconds), cfg.down_degrees, 0.01, "then down")
	assert_almost(at.call(GuardianVisuals.attack_seconds(cfg, 1.0) - 0.001), cfg.rest_degrees, 0.1)
	assert_eq(at.call(60.0), cfg.rest_degrees)


func test_the_blade_does_not_sink_into_the_floor_at_rest() -> void:
	var guardian := _guardian()
	assert_true(guardian.arm_point(Vector2(512, 1020)).y >= -0.02, "tip at %s" % guardian.arm_point(Vector2(512, 1020)).y)
	guardian.free()


## The rules it follows while it gets up or goes down: nothing but the time.
func _run(guardian: Node3D, seconds: float) -> void:
	var brain: RefCounted = GuardianBrain.new(ConfigStore.guardian, Vector2.ZERO, Vector2.RIGHT)
	var frames := ceili(seconds * 60.0)
	for i in frames:
		guardian.follow(brain, 0.0, 1.0 / 60.0)
	guardian.refresh()


func _drawn_height(guardian: Node3D) -> float:
	return (guardian.get_node("Card/Body") as Sprite3D).scale.y


func test_it_is_up_only_after_the_whole_rise_and_grows_on_the_way() -> void:
	var guardian := _guardian()
	guardian.kneeling = true
	guardian.settle()
	guardian.refresh()
	var step: float = ConfigStore.guardian.rise_step_seconds
	var low := _drawn_height(guardian)
	assert_true(is_equal_approx(low, ConfigStore.guardian.kneeling_height), "lower on its knees: %s" % low)
	guardian.stand_up()
	_run(guardian, step * 1.5)
	assert_false(guardian.is_up(), "not yet halfway through")
	assert_true(_drawn_height(guardian) > low and _drawn_height(guardian) < 1.0, "between the two")
	_run(guardian, step * 1.6)
	assert_true(guardian.is_up(), "on its feet")
	assert_eq(_drawn_height(guardian), 1.0)
	guardian.queue_free()


func test_it_opens_its_hand_only_once_it_is_down() -> void:
	var guardian := _guardian()
	guardian.healed = true
	guardian.hand_out = true
	guardian.go_down()
	var body: Sprite3D = guardian.get_node("Card/Body")
	var seen: Array[String] = []
	var brain: RefCounted = GuardianBrain.new(ConfigStore.guardian, Vector2.ZERO, Vector2.RIGHT)
	brain.state = GuardianBrain.State.HEALED
	for i in ceili(ConfigStore.guardian.kneel_step_seconds * 3.2 * 60.0):
		guardian.follow(brain, 0.0, 1.0 / 60.0)
		guardian.refresh()
		var shown: String = body.texture.resource_path.get_file().get_basename()
		if shown != "" and (seen.is_empty() or seen.back() != shown):
			seen.append(shown)
	assert_false(guardian.is_moving())
	assert_eq(seen.slice(-3), ["guardian_healed_rise", "guardian_healed_kneel_shut", "guardian_healed_kneel"], "the open hand comes last: %s" % [seen])
	guardian.queue_free()


func _frames_in_four_shades() -> Array:
	return range(4).map(func(i: int) -> Texture2D:
		var image := Image.create_empty(1024, 1024, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.2 * i, 0.5, 0.5))
		return ImageTexture.create_from_image(image))


func test_walking_pictures_step_and_leave_the_arm_and_shield_where_they_were() -> void:
	var guardian := _guardian()
	var frames := _frames_in_four_shades()
	guardian.set_walk("side", frames)
	var brain: RefCounted = GuardianBrain.new(ConfigStore.guardian, Vector2.ZERO, Vector2(1, -1))
	brain.facing = Vector2(1, -1).normalized()
	var camera := Camera3D.new()
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	tree.root.add_child(camera)
	camera.make_current()
	var feet := [0]
	guardian.trod.connect(func() -> void: feet[0] += 1)
	guardian.follow(brain, 0.0, 0.01)
	guardian.refresh()
	assert_eq(guardian.view, "side", "seen from the side")
	var still: Texture2D = guardian._body.texture
	var shoulder: Vector3 = guardian.shoulder_point()
	var seen: Array = []
	for i in 8:
		guardian.follow(brain, 1.0, ConfigStore.guardian.step_seconds * 0.5)
		guardian.refresh()
		if not guardian._body.texture in seen:
			seen.append(guardian._body.texture)
		assert_true(guardian.walks(), "walking")
		assert_almost(guardian.lean_degrees, 0.0, 0.001, "no rocking")
		assert_true(guardian.shoulder_point().is_equal_approx(shoulder), "the arm stays on its shoulder")
	assert_eq(seen.size(), 4, "all four pictures")
	assert_eq(feet[0], 4, "a footfall every step")
	guardian.follow(brain, 0.0, 0.01)
	guardian.refresh()
	assert_true(guardian._body.texture == still, "standing again")
	guardian.set_walk("side", [])
	guardian.set_walk("front", [])
	brain.facing = Vector2(1, 1).normalized()
	guardian.follow(brain, 1.0, ConfigStore.guardian.step_seconds * 0.5)
	assert_false(guardian.walks(), "a view without pictures")
	assert_true(absf(guardian.lean_degrees) > 0.1, "rocks as before")
	camera.free()
	guardian.free()


func test_front_walking_pictures_lose_the_forearm_like_the_standing_one() -> void:
	var guardian := _guardian()
	var frames := _frames_in_four_shades()
	guardian.set_walk("front", frames)
	var area: Rect2 = Rect2(ConfigStore.guardian.forearm[0], Vector2.ZERO)
	for point: Vector2 in ConfigStore.guardian.forearm:
		area = area.expand(point)
	var middle := Vector2i(area.get_center())
	var cut: Image = guardian._walks["front"][0].get_image()
	assert_true(Geometry2D.is_point_in_polygon(Vector2(middle), ConfigStore.guardian.forearm), "a spot on the forearm")
	assert_true(cut.get_pixelv(middle).a < 0.5, "is cut away")
	assert_true(cut.get_pixel(10, 10).a > 0.5, "and the rest stays")
	guardian.free()
