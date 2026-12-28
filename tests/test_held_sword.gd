extends "res://tests/test_case.gd"
## The sword in Ulun's hand: its pose for each view, where his hand is, the
## sweep and its follow-through, and what Ulun shows with and without it.

const HeldSword := preload("res://scripts/player/held_sword.gd")
const SwordLookConfig := preload("res://scripts/config/sword_look_config.gd")
const ULUN_SCENE := "res://scenes/ulun.tscn"
const PlayerConfig := preload("res://scripts/config/player_config.gd")

var _world: Node3D


func _cfg() -> Resource:
	return SwordLookConfig.new()


func test_the_resting_roll_is_the_views_own_roll() -> void:
	var cfg := _cfg()
	var pose := HeldSword.pose(cfg, "side", false, 0.0, -1.0, Vector2.RIGHT)
	assert_almost(pose["roll"], cfg.side_roll, 0.001)
	assert_eq(pose["reach"], Vector2.ZERO, "the grip stays on the hand")


func test_a_left_facing_view_mirrors_the_roll() -> void:
	var cfg := _cfg()
	var right := HeldSword.pose(cfg, "side", false, 0.1, -1.0, Vector2.RIGHT)
	var left := HeldSword.pose(cfg, "side", true, 0.1, -1.0, Vector2.LEFT)
	assert_almost(left["roll"], -right["roll"], 0.001)


func test_the_roll_follows_the_hand() -> void:
	var cfg := _cfg()
	var rest: float = HeldSword.pose(cfg, "side", false, 0.0, -1.0, Vector2.RIGHT)["roll"]
	assert_true(HeldSword.pose(cfg, "side", false, 0.1, -1.0, Vector2.RIGHT)["roll"] > rest, "tips forward with the hand")
	assert_true(HeldSword.pose(cfg, "side", false, -0.1, -1.0, Vector2.RIGHT)["roll"] < rest, "and back with it")


func test_the_sweep_runs_across_the_arc_then_follows_through() -> void:
	var cfg := _cfg()
	var start: float = HeldSword.pose(cfg, "side", false, 0.0, 0.0, Vector2.RIGHT)["roll"]
	var end: float = HeldSword.pose(cfg, "side", false, 0.0, cfg.sweep_seconds - 0.0001, Vector2.RIGHT)["roll"]
	assert_almost(start, 90.0 - cfg.sweep_arc_degrees / 2.0, 0.01)
	assert_almost(end, 90.0 + cfg.sweep_arc_degrees / 2.0, 0.1)
	var carried: float = HeldSword.pose(cfg, "side", false, 0.0, cfg.sweep_seconds + cfg.follow_seconds / 2.0, Vector2.RIGHT)["roll"]
	assert_almost(carried, end + cfg.follow_degrees, 0.5, "past the end of the arc")
	var after: float = HeldSword.pose(cfg, "side", false, 0.0, HeldSword.swing_seconds(cfg), Vector2.RIGHT)["roll"]
	assert_almost(after, cfg.side_roll, 0.001, "then home")
	var up: float = HeldSword.pose(cfg, "side", false, 0.0, 0.0, Vector2.UP)["roll"]
	assert_almost(up, 0.0 - cfg.sweep_arc_degrees / 2.0, 0.01, "looking up the sweep is centred on 'up'")


func test_every_picture_has_a_hand_inside_it() -> void:
	var hands: Resource = ConfigStore.sword_hands
	for view in ["front", "back", "side", "front_side", "back_side"]:
		assert_eq(hands.get(view).size(), hands.PICTURES_PER_VIEW, view)
		for hand: Vector3 in hands.get(view):
			assert_true(Rect2(0, 0, hands.picture_pixels, hands.picture_pixels).has_point(Vector2(hand.x, hand.y)), "%s %s" % [view, hand])


func test_the_grip_is_on_the_marked_hand_in_every_view_and_picture() -> void:
	var saved: float = ConfigStore.sword_look.walk_hand_follow
	ConfigStore.sword_look.walk_hand_follow = 1.0
	var ulun := await _spawn()
	ulun.set_physics_process(false)
	var camera := _world.get_viewport().get_camera_3d()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	var pixel: float = ulun.config.sprite_height_tiles / ConfigStore.sword_hands.picture_pixels
	for view in ["front", "back", "side", "front_side", "back_side"]:
		for flipped in [false, true]:
			for picture in 5:
				ulun.facing.view = view
				ulun.facing.flipped = flipped
				ulun._moving = picture > 0
				ulun._update_sprite(0.0) # gives the picture its width
				sprite.frame = maxi(picture - 1, 0)
				ulun._update_held_sword()
				var hand: Vector3 = ConfigStore.sword_hands.hand(view, picture)
				var across: float = (hand.x - ConfigStore.sword_hands.picture_pixels / 2.0) * pixel * (-1.0 if flipped else 1.0)
				across *= ConfigStore.character_widths.scale_for("ulun", view)
				var on_card: Vector3 = ulun.global_position + camera.global_basis.x * across \
						+ Vector3.UP * (ConfigStore.sword_hands.picture_pixels - hand.y) * pixel
				var off := camera.unproject_position(ulun.held_sword.global_position).distance_to(camera.unproject_position(on_card))
				assert_true(off < 0.5, "%s flipped=%s picture %d is %s px off" % [view, flipped, picture, off])
	ConfigStore.sword_look.walk_hand_follow = saved
	_cleanup()


func test_the_sword_stays_nearly_still_while_he_walks() -> void:
	var ulun := await _spawn()
	ulun.set_physics_process(false)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	for view in ["front", "back", "side", "front_side", "back_side"]:
		ulun.facing.view = view
		ulun._moving = false
		ulun._update_sprite(0.0)
		var standing: Vector3 = ulun.carrying_hand()
		ulun._moving = true
		ulun._update_sprite(0.0)
		for picture in 4:
			sprite.frame = picture
			var moved := Vector2(ulun.carrying_hand().x - standing.x, ulun.carrying_hand().y - standing.y).length()
			assert_true(moved < 60.0, "%s picture %d moves the grip %s of 1024" % [view, picture + 1, moved])
	_cleanup()


func test_ulun_leans_into_a_swing_and_stands_up_again() -> void:
	var ulun := await _spawn()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	ulun.held_sword.start_sweep(Vector2.RIGHT)
	await _frames(8)
	assert_eq(sprite.billboard, BaseMaterial3D.BILLBOARD_DISABLED, "turned by hand while leaning")
	assert_true(sprite.basis.y.angle_to(Vector3.UP) > deg_to_rad(2.0), "tipped")
	await _frames(roundi((HeldSword.swing_seconds(ConfigStore.sword_look) + 0.2) * 60.0))
	assert_eq(sprite.billboard, BaseMaterial3D.BILLBOARD_FIXED_Y, "a billboard again")
	assert_almost(sprite.basis.y.angle_to(Vector3.UP), 0.0, 0.001, "upright again")
	_cleanup()


func test_the_sword_shows_only_when_he_can_attack_and_ends_at_rest_after_a_swing() -> void:
	var ulun := await _spawn()
	ulun.can_attack = func() -> bool: return false
	await _frames(3)
	assert_false(ulun.held_sword.visible, "no sword in hand without the sword")
	ulun.can_attack = func() -> bool: return true
	await _frames(3)
	assert_true(ulun.held_sword.visible, "shown with it")
	var rest: float = ulun.held_sword.last_pose["roll"]
	ulun.held_sword.start_sweep(Vector2.RIGHT)
	await _frames(4)
	assert_true(absf(ulun.held_sword.last_pose["roll"] - rest) > 5.0, "mid-sweep it has moved off its rest")
	await _frames(roundi((HeldSword.swing_seconds(ConfigStore.sword_look) + 0.2) * 60.0))
	assert_almost(ulun.held_sword.last_pose["roll"], rest, 0.5, "back at rest after the follow-through")
	_cleanup()


func test_the_sword_goes_behind_ulun_looking_away_and_in_front_looking_toward_the_camera() -> void:
	var ulun := await _spawn()
	var camera := _world.get_viewport().get_camera_3d()
	var toward := Vector2(camera.global_basis.z.x, camera.global_basis.z.z).normalized()
	ulun.look.hold = -toward
	await _frames(30)
	assert_eq(ulun.facing.view, "back", "he looks away from the camera")
	var behind: float = camera.global_basis.z.dot(ulun.held_sword.global_position - _grip(ulun))
	assert_true(behind < -0.1, "farther from the camera than Ulun (%s)" % behind)
	ulun.look.hold = toward
	await _frames(30)
	assert_eq(ulun.facing.view, "front", "now toward it")
	var front: float = camera.global_basis.z.dot(ulun.held_sword.global_position - _grip(ulun))
	assert_true(front > 0.1, "nearer the camera than Ulun (%s)" % front)
	_cleanup()


func test_a_missing_picture_falls_back_to_a_plain_blade_with_no_error() -> void:
	var sword: Node3D = HeldSword.new()
	sword.config = _cfg()
	sword.picture_path = "res://assets/characters/no_such_sword.png"
	tree.root.add_child(sword)
	assert_false(sword.uses_picture, "no picture")
	assert_true(sword.get_node("Picture") is MeshInstance3D, "a plain quad stands in")
	sword.queue_free()
	await tree.process_frame


## The spot on Ulun's picture that the sword is held at, before the depth shift.
func _grip(ulun: CharacterBody3D) -> Vector3:
	return ulun.hand_spot(ulun.carrying_hand())


func _spawn() -> CharacterBody3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var ulun: CharacterBody3D = load(ULUN_SCENE).instantiate()
	ulun.config = PlayerConfig.new()
	_world.add_child(ulun)
	# These tests are about the separate sword, which every view uses while it
	# has no pictures of him holding it.
	var frames: SpriteFrames = (ulun.get_node("Sprite") as AnimatedSprite3D).sprite_frames
	for animation in frames.get_animation_names():
		if animation.begins_with("armed_"):
			frames.remove_animation(animation)
	await _frames(2)
	return ulun


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _cleanup() -> void:
	if _world:
		_world.queue_free()
		_world = null


func test_the_eye_glow_sits_on_the_eye_stone_and_fades_to_its_goal() -> void:
	var ulun := await _spawn()
	var sword: Node3D = ulun.held_sword
	var eye: MeshInstance3D = sword.get_node("EyeGlow")
	sword._process(1.0)
	assert_false(eye.visible, "no glow by default")
	sword.eye_glow_goal = 0.8
	sword._process(0.01)
	assert_true(eye.visible and sword._eye_glow < 0.8, "fading in")
	sword._process(5.0)
	assert_almost(sword._eye_glow, 0.8, 0.001, "at its goal")
	var cfg: Resource = ConfigStore.sword_look
	assert_almost(eye.position.y, (cfg.grip_fraction - cfg.eye_fraction) * cfg.picture_height_tiles, 0.001, "between the grip and the tip")
	assert_true(eye.material_override.render_priority > 0, "drawn after the dimming")
	sword.eye_glow_goal = 0.0
	sword._process(5.0)
	assert_false(eye.visible, "out again")
	_cleanup()


func test_its_back_has_no_eye_and_no_glow() -> void:
	for path: String in [HeldSword.BACK, "res://assets/characters/nothing.png"]:
		var sword: Node3D = HeldSword.new()
		sword.back_path = path
		tree.root.add_child(sword)
		sword.eye_glow_goal = 0.8
		assert_eq(sword.show_back(true), path == HeldSword.BACK, "swaps when the picture is there")
		sword._process(10.0)
		assert_false(sword.get_node("EyeGlow").visible, "no glow from behind")
		sword.show_back(false)
		sword._process(0.1)
		assert_true(sword.get_node("EyeGlow").visible, "and it is back with the front")
		sword.queue_free()
