extends "res://tests/test_case.gd"
## Ulun drawn holding the sword, in the views that have those pictures.

const ULUN_SCENE := "res://scenes/ulun.tscn"
const PlayerConfig := preload("res://scripts/config/player_config.gd")
const HeldSword := preload("res://scripts/player/held_sword.gd")

var _world: Node3D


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
	await tree.physics_frame
	ulun.set_physics_process(false)
	ulun.facing.view = "side"
	ulun.facing.flipped = false
	return ulun


func _shown(ulun: CharacterBody3D) -> String:
	return String((ulun.get_node("Sprite") as AnimatedSprite3D).animation)


## Waits until he is gone, so that no later test finds his card.
func _cleanup() -> void:
	_world.queue_free()
	_world = null
	await tree.process_frame


func test_the_side_view_shows_the_drawn_sword_and_no_separate_one() -> void:
	var ulun := await _spawn()
	ulun._update_sprite(0.0)
	assert_eq(_shown(ulun), "armed_side")
	assert_true(ulun.held_sword.visible and ulun.held_sword.drawn_in_hand, "only its glow")
	assert_false(ulun.held_sword.get_node("Picture").visible, "no second sword")
	ulun._moving = true
	ulun._update_sprite(0.0)
	assert_eq(_shown(ulun), "armed_walk_side")
	assert_eq((ulun.get_node("Sprite") as AnimatedSprite3D).position.y, 0.0, "no code hop")
	await _cleanup()


func test_other_views_and_empty_hands_keep_the_usual_pictures() -> void:
	var ulun := await _spawn()
	ulun.facing.view = "front"
	(ulun.get_node("Sprite") as AnimatedSprite3D).sprite_frames.remove_animation("armed_front") # as if the art were missing
	ulun._update_sprite(0.0)
	assert_eq(_shown(ulun), "front")
	assert_true(ulun.held_sword.get_node("Picture").visible, "the separate sword")
	ulun.facing.view = "side"
	ulun.hands_empty = true
	ulun._update_sprite(0.0)
	assert_eq(_shown(ulun), "side", "the sword leans somewhere")
	ulun.hands_empty = false
	ulun.can_attack = func() -> bool: return false
	ulun._update_sprite(0.0)
	assert_eq(_shown(ulun), "side", "before he has it")
	await _cleanup()


func test_the_swing_shows_its_four_pictures_in_order_without_leaning() -> void:
	var ulun := await _spawn()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	ulun.held_sword.start_sweep(Vector2.RIGHT)
	var seen: Array[int] = []
	var step: float = HeldSword.swing_seconds(ConfigStore.sword_look) / 40.0
	for i in 39:
		ulun._update_sprite(step)
		assert_eq(_shown(ulun), "armed_swing_side")
		assert_almost(sprite.basis.y.angle_to(Vector3.UP), 0.0, 0.001, "upright")
		if not sprite.frame in seen:
			seen.append(sprite.frame)
	assert_eq(seen, [0, 1, 2, 3] as Array[int])
	ulun._update_sprite(step * 2.0)
	assert_eq(_shown(ulun), "armed_side", "at rest again")
	await _cleanup()


func test_the_swing_pictures_change_when_the_config_says() -> void:
	var ulun := await _spawn()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	var saved: PackedFloat32Array = ConfigStore.sword_look.drawn_frame_ends
	ConfigStore.sword_look.drawn_frame_ends = PackedFloat32Array([0.7, 0.8, 0.9, 1.0])
	ulun.held_sword.start_sweep(Vector2.RIGHT)
	var whole: float = HeldSword.swing_seconds(ConfigStore.sword_look)
	ulun._update_sprite(whole * 0.5)
	assert_eq(sprite.frame, 0, "still winding up at half")
	ulun._update_sprite(whole * 0.35)
	assert_eq(sprite.frame, 2)
	ConfigStore.sword_look.drawn_frame_ends = saved
	await _cleanup()


func test_from_behind_the_eye_only_glows_around_its_edge() -> void:
	var ulun := await _spawn()
	for view in ["front", "front_side", "side", "back_side", "back"]:
		ulun.facing.view = view
		ulun._update_sprite(0.0)
		assert_eq(ulun.held_sword.drawn_from_behind, view.begins_with("back"), view)
	await _cleanup()


func test_the_glow_sits_on_the_marked_eye_and_mirrors() -> void:
	var ulun := await _spawn()
	var camera := _world.get_viewport().get_camera_3d()
	ulun._update_sprite(0.0)
	var right: float = camera.global_basis.x.dot(ulun.held_sword.global_position - ulun.global_position)
	assert_true(right > 0.1, "out in front of him: %s" % right)
	ulun.facing.flipped = true
	ulun._update_sprite(0.0)
	var left: float = camera.global_basis.x.dot(ulun.held_sword.global_position - ulun.global_position)
	assert_almost(left, -right, 0.001, "mirrored")
	await _cleanup()


func test_every_drawn_picture_has_its_eye_marked() -> void:
	var ulun := await _spawn()
	var frames: SpriteFrames = (ulun.get_node("Sprite") as AnimatedSprite3D).sprite_frames
	var marked := 0
	for animation in frames.get_animation_names():
		if not animation.begins_with("armed_"):
			continue
		for i in frames.get_frame_count(animation):
			var texture := frames.get_frame_texture(animation, i)
			var name := texture.resource_path.get_file().get_basename()
			var mark: Variant = ConfigStore.sword_eyes.eye(name)
			assert_true(mark != null and Rect2(Vector2.ZERO, texture.get_size()).has_point(mark), name)
			marked += 1
	var views := Array(frames.get_animation_names()).filter(func(animation: String) -> bool:
		return animation.begins_with("armed_") and not animation.contains("walk_") and not animation.contains("swing_"))
	assert_true(views.has("armed_side") and views.size() == 5, "drawn views: %s" % str(views))
	assert_eq(marked, 9 * views.size(), "standing, four walking, four swinging in each")
	await _cleanup()
