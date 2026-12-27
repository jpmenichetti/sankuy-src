extends "res://tests/test_case.gd"
## The guardian's sword arm: a picture of its own that turns at the shoulder.

const GuardianVisuals := preload("res://scripts/enemies/guardian_visuals.gd")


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
