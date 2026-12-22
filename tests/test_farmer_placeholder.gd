extends "res://tests/test_case.gd"
## Movement of the placeholder farmer, measured with real physics frames in a
## small world built for each test: open floor, an isometric camera and,
## where needed, a wall.

const FARMER_SCENE := "res://scenes/farmer_placeholder.tscn"
const TEST_ROOM_SCENE := "res://scenes/test_room.tscn"
const PlayerConfig := preload("res://scripts/config/player_config.gd")

var _world: Node3D


func test_moves_at_configured_speed_along_camera_right() -> void:
	var farmer := await _spawn_farmer(4.0)
	var start := farmer.global_position
	await _hold_action("move_right", 1.0)
	var moved := farmer.global_position - start
	var camera_right := _flat(_world.get_viewport().get_camera_3d().global_basis.x)
	assert_almost(moved.dot(camera_right), 4.0, 0.25, "distance along camera right after 1 s")
	assert_almost(moved.y, 0.0, 0.01, "stays on the ground plane")
	_cleanup()


func test_stays_still_without_input() -> void:
	var farmer := await _spawn_farmer(4.0)
	var start := farmer.global_position
	await _physics_seconds(1.0)
	assert_almost(farmer.global_position.distance_to(start), 0.0, 0.001, "no drift without input")
	_cleanup()


func test_diagonal_is_not_faster_than_straight() -> void:
	var farmer := await _spawn_farmer(4.0)
	var start := farmer.global_position
	Input.action_press("move_up")
	await _hold_action("move_right", 1.0)
	Input.action_release("move_up")
	var distance := farmer.global_position.distance_to(start)
	assert_almost(distance, 4.0, 0.25, "diagonal distance after 1 s")
	_cleanup()


func test_walls_stop_the_farmer() -> void:
	var farmer := await _spawn_farmer(4.0)
	var camera_right := _flat(_world.get_viewport().get_camera_3d().global_basis.x)
	# A wall 2 units away along camera right; its near face is 1.75 units away.
	_add_wall(farmer.global_position + camera_right * 2.0, camera_right)
	await _physics_frames(2)
	await _hold_action("move_right", 2.0)
	var travelled := (farmer.global_position - Vector3.ZERO).dot(camera_right)
	assert_true(travelled < 1.75, "farmer stops short of the wall (travelled %.2f)" % travelled)
	assert_true(travelled > 1.0, "farmer reaches the wall (travelled %.2f)" % travelled)
	_cleanup()


func test_speed_comes_from_config() -> void:
	var farmer := await _spawn_farmer(2.0)
	var start := farmer.global_position
	await _hold_action("move_right", 1.0)
	assert_almost(farmer.global_position.distance_to(start), 2.0, 0.2, "distance with speed 2")
	_cleanup()


func test_project_config_sets_a_speed() -> void:
	var config := load("res://config/player.tres")
	assert_true(config is PlayerConfig, "config/player.tres is a player config")
	assert_true(config.move_speed > 0.0, "move speed is positive")


func test_test_room_has_farmer_and_camera() -> void:
	var room: Node = load(TEST_ROOM_SCENE).instantiate()
	tree.root.add_child(room)
	await tree.process_frame
	assert_true(room.find_child("Farmer", true, false) != null, "test room contains the farmer")
	assert_true(room.get_viewport().get_camera_3d() != null, "test room has an active camera")
	room.queue_free()
	await tree.process_frame


# --- helpers ---

func _spawn_farmer(speed: float) -> CharacterBody3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	floor_shape.shape = BoxShape3D.new()
	floor_shape.shape.size = Vector3(40, 1, 40)
	floor_shape.position.y = -0.5
	floor_body.add_child(floor_shape)
	_world.add_child(floor_body)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var farmer: CharacterBody3D = load(FARMER_SCENE).instantiate()
	var config := PlayerConfig.new()
	config.move_speed = speed
	farmer.config = config
	_world.add_child(farmer)
	await _physics_frames(2)
	return farmer


func _add_wall(center: Vector3, normal: Vector3) -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(0.5, 2, 6)
	wall.add_child(shape)
	_world.add_child(wall)
	wall.global_position = center + Vector3(0, 1, 0)
	wall.look_at(wall.global_position + normal.cross(Vector3.UP), Vector3.UP)


func _hold_action(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _physics_seconds(seconds)
	Input.action_release(action)


func _physics_seconds(seconds: float) -> void:
	await _physics_frames(roundi(seconds * Engine.physics_ticks_per_second))


func _physics_frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z).normalized()


func _cleanup() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	_world.queue_free()
	_world = null
