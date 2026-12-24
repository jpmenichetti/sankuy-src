extends "res://tests/test_case.gd"
## The follow camera, driven by a real Ulun moved by hand.

const CameraScript := preload("res://scripts/camera/follow_camera.gd")
const CameraConfig := preload("res://scripts/config/camera_config.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")

var _world: Node3D


func test_first_frame_is_already_framed_on_ulun() -> void:
	var rig := await _spawn(Vector3(20, 0, 20), 0.0)
	assert_almost(rig.camera.focus_point().distance_to(rig.ulun.global_position), 0.0, 0.01, "framed on the first frame")
	_cleanup()


func test_camera_settles_after_ulun_moves() -> void:
	var rig := await _spawn(Vector3(0, 0, 0), 0.0)
	rig.ulun.global_position = Vector3(5, 0, 0)
	await _physics_seconds(1.0)
	assert_true(rig.camera.focus_point().distance_to(Vector3(5, 0, 0)) < 0.05, "within 0.05 tiles after 1 s at speed 6")
	var half := await _spawn_more_check(rig)
	assert_true(half, "camera is still behind after a very short time")
	_cleanup()


func test_lead_pushes_the_focus_along_the_look_direction() -> void:
	var rig := await _spawn(Vector3(3, 0, 3), 1.0)
	Input.action_press("look_right")
	await _physics_seconds(2.0)
	var screen_right := Vector3(cos(PI / 4.0), 0, -sin(PI / 4.0))
	var focus: Vector3 = rig.camera.focus_point() - rig.ulun.global_position
	assert_almost(focus.length(), 1.0, 0.05, "one tile of lead")
	assert_true(focus.normalized().dot(screen_right) > 0.99, "toward the look direction")
	_cleanup()


func test_no_lead_means_the_focus_is_ulun() -> void:
	var rig := await _spawn(Vector3(3, 0, 3), 0.0)
	await _physics_seconds(0.5)
	assert_almost(rig.camera.focus_point().distance_to(rig.ulun.global_position), 0.0, 0.01, "focus on Ulun")
	_cleanup()


func test_rotation_never_changes() -> void:
	var rig := await _spawn(Vector3.ZERO, 1.0)
	var before: Vector3 = rig.camera.rotation
	rig.ulun.global_position = Vector3(8, 0, -4)
	await _physics_seconds(1.0)
	assert_almost(rig.camera.rotation.distance_to(before), 0.0, 0.0001, "rotation")
	_cleanup()


func test_config_change_updates_the_orthographic_size() -> void:
	var rig := await _spawn(Vector3.ZERO, 1.0)
	rig.config.orthographic_size = 9.0
	rig.config.emit_changed()
	assert_eq(rig.camera.size, 9.0, "size")
	_cleanup()


func _spawn_more_check(rig: Dictionary) -> bool:
	rig.ulun.global_position = Vector3(10, 0, 0)
	await _physics_frames(2)
	return rig.camera.focus_point().x < 9.0


func _spawn(at: Vector3, lead: float) -> Dictionary:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera_config := CameraConfig.new()
	camera_config.lead_tiles = lead
	var camera: Camera3D = CameraScript.new()
	camera.config = camera_config
	_world.add_child(camera)
	camera.make_current()
	var ulun: CharacterBody3D = load("res://scenes/ulun.tscn").instantiate()
	ulun.config = PlayerConfig.new()
	_world.add_child(ulun)
	ulun.global_position = at
	camera.target = ulun
	Input.action_press("look_right")
	await _physics_frames(2)
	return {"camera": camera, "ulun": ulun, "config": camera_config}


func _physics_seconds(seconds: float) -> void:
	await _physics_frames(roundi(seconds * Engine.physics_ticks_per_second))


func _physics_frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _cleanup() -> void:
	for action in ["look_left", "look_right", "look_up", "look_down"]:
		Input.action_release(action)
	_world.queue_free()
	_world = null
