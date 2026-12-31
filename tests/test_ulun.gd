extends "res://tests/test_case.gd"
## Ulun's movement, measured with real physics frames in a small world built
## for each test: an isometric camera and, where needed, a wall or water.

const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const ULUN_SCENE := "res://scenes/ulun.tscn"
const PlayerConfig := preload("res://scripts/config/player_config.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")

var _world: Node3D


func test_moves_at_configured_speed_along_camera_right() -> void:
	var ulun := await _spawn(4.0)
	var start := ulun.global_position
	await _hold_action("move_right", 1.0)
	var moved := ulun.global_position - start
	var camera_right := _flat(_world.get_viewport().get_camera_3d().global_basis.x)
	assert_almost(moved.dot(camera_right), 4.0, 0.25, "distance along camera right after 1 s")
	assert_almost(moved.y, 0.0, 0.01, "stays on the ground plane")
	_cleanup()


func test_stays_still_without_input() -> void:
	var ulun := await _spawn(4.0)
	var start := ulun.global_position
	await _physics_seconds(1.0)
	assert_almost(ulun.global_position.distance_to(start), 0.0, 0.001, "no drift")
	_cleanup()


func test_diagonal_is_not_faster_than_straight() -> void:
	var ulun := await _spawn(4.0)
	var start := ulun.global_position
	Input.action_press("move_up")
	await _hold_action("move_right", 1.0)
	Input.action_release("move_up")
	assert_almost(ulun.global_position.distance_to(start), 4.0, 0.25, "diagonal distance after 1 s")
	_cleanup()


func test_walls_stop_ulun() -> void:
	var ulun := await _spawn(4.0)
	var camera_right := _flat(_world.get_viewport().get_camera_3d().global_basis.x)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(0.5, 2, 6)
	wall.add_child(shape)
	_world.add_child(wall)
	wall.global_position = ulun.global_position + camera_right * 2.0 + Vector3(0, 1, 0)
	wall.look_at(wall.global_position + camera_right.cross(Vector3.UP), Vector3.UP)
	await _physics_frames(2)
	await _hold_action("move_right", 2.0)
	var travelled := ulun.global_position.dot(camera_right)
	assert_true(travelled < 1.75, "stops short of the wall (travelled %.2f)" % travelled)
	assert_true(travelled > 1.0, "reaches the wall (travelled %.2f)" % travelled)
	_cleanup()


func test_speed_comes_from_config() -> void:
	var ulun := await _spawn(2.0)
	var start := ulun.global_position
	await _hold_action("move_right", 1.0)
	assert_almost(ulun.global_position.distance_to(start), 2.0, 0.2, "distance with speed 2")
	_cleanup()


func test_water_stops_ulun() -> void:
	# Water two tiles ahead along +X; moving right and down walks along +X.
	var ulun := await _spawn(4.0, "P...~~....")
	var start_x := ulun.global_position.x
	Input.action_press("move_down")
	await _hold_action("move_right", 2.0)
	Input.action_release("move_down")
	var x := ulun.global_position.x
	assert_true(x > start_x + 1.5, "walks toward the water (x %.2f)" % x)
	assert_true(x < 4.0 - 0.3, "stops short of the water edge at 4.0 (x %.2f)" % x)
	_cleanup()


func test_walking_does_not_change_where_ulun_looks() -> void:
	var ulun := await _spawn(4.0)
	Input.action_press("look_left")
	await _physics_seconds(1.0)
	var before: Vector3 = ulun.look_direction()
	await _hold_action("move_right", 0.5)
	assert_almost(ulun.look_direction().distance_to(before), 0.0, 0.01, "look direction unchanged")
	_cleanup()


func test_side_walk_cycle_plays_while_moving_sideways_and_stops_when_still() -> void:
	var ulun := await _spawn(4.0)
	ulun.hands_empty = true # the pictures without the sword
	Input.action_press("look_right")
	await _physics_seconds(1.0)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	assert_eq(sprite.animation, "side", "still image when standing")
	assert_false(sprite.flip_h, "looking right is not flipped")
	Input.action_press("move_right")
	await _physics_seconds(0.3)
	assert_eq(sprite.animation, "walk_side", "walk cycle while moving")
	assert_almost(sprite.sprite_frames.get_animation_speed("walk_side"), ulun.config.walk_fps, 0.001, "walk fps from config")
	Input.action_release("move_right")
	await _physics_seconds(0.3)
	assert_eq(sprite.animation, "side", "back to the still image")
	_cleanup()


func test_gamepad_look_turns_the_picture() -> void:
	var ulun := await _spawn(4.0)
	ulun.hands_empty = true
	Input.action_press("look_down")
	await _physics_seconds(1.0)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	assert_eq(sprite.animation, "front", "screen down is the front view")
	assert_true(ulun.cursor_hidden, "cursor hides when the stick takes over")
	_cleanup()


func test_a_drawn_walk_cycle_plays_in_the_front_view() -> void:
	var ulun := await _spawn(4.0)
	ulun.hands_empty = true
	Input.action_press("look_down")
	await _physics_seconds(1.0)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	assert_true(sprite.sprite_frames.has_animation("walk_front"), "the front walk sheet is loaded")
	Input.action_press("move_right")
	await _physics_seconds(0.3)
	Input.action_release("move_right")
	assert_eq(sprite.animation, "walk_front", "front walk cycle while moving")
	assert_eq(sprite.position.y, 0.0, "no code hop on top of a drawn cycle")
	_cleanup()


func test_a_view_without_a_walk_cycle_hops_and_squashes() -> void:
	var ulun := await _spawn(4.0)
	ulun.hands_empty = true
	Input.action_press("look_down")
	await _physics_seconds(1.0)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	sprite.sprite_frames.remove_animation("walk_front") # as if the art were missing
	assert_eq(sprite.animation, "front", "front view")
	Input.action_press("move_right")
	var highest := 0.0
	var squashed := false
	for i in 30:
		await tree.physics_frame
		highest = maxf(highest, sprite.position.y)
		squashed = squashed or sprite.scale.y < 0.99
	Input.action_release("move_right")
	assert_true(highest > ulun.config.bob_amplitude * 0.5, "the sprite hops (peak %.3f)" % highest)
	assert_true(squashed, "the sprite squashes")
	await _physics_seconds(0.3)
	assert_eq(sprite.position.y, 0.0, "back on the ground when still")
	var across: float = ConfigStore.character_widths.scale_for("ulun", "front")
	assert_almost(sprite.scale.x, across, 0.0001, "his usual width when still")
	assert_almost(sprite.scale.y, 1.0, 0.0001, "his usual height when still")
	_cleanup()


func test_diagonal_look_picks_a_three_quarter_view_with_a_stand_in_picture() -> void:
	var ulun := await _spawn(4.0)
	ulun.hands_empty = true
	Input.action_press("look_right")
	Input.action_press("look_down")
	await _physics_seconds(1.0)
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	assert_eq(sprite.animation, "front_side", "right-down is the front_side view")
	assert_false(sprite.flip_h, "facing right is not flipped")
	assert_true(sprite.sprite_frames.get_frame_texture("front_side", 0) != null, "it has a picture even before the art exists")
	_cleanup()


func test_sounds_are_heard_from_ulun_turned_like_the_screen() -> void:
	var ulun := await _spawn(4.0)
	var listener: AudioListener3D = ulun.get_node("Listener")
	assert_true(listener.is_current(), "Ulun's listener is the current one")
	var camera := _world.get_viewport().get_camera_3d()
	var right := _flat(camera.global_basis.x)
	assert_almost(_flat(listener.global_basis.x).distance_to(right), 0.0, 0.01, "listener's right is the screen's right")
	assert_almost(listener.global_basis.y.distance_to(Vector3.UP), 0.0, 0.01, "listener stays upright")
	_cleanup()


func test_walking_makes_footstep_noises_where_ulun_steps() -> void:
	var ulun := await _spawn(4.0)
	var noises := _listen(ulun)
	ulun.deer_config.footstep_noise_interval = 0.4
	await _hold_action("move_right", 1.0)
	assert_true(noises.size() >= 2 and noises.size() <= 3, "two or three footsteps in a second (got %d)" % noises.size())
	for noise in noises:
		assert_almost(noise[1], ulun.deer_config.footstep_loudness, 0.001, "footstep loudness")
		assert_true(noise[2] == ulun, "Ulun made it")
	if noises.size() >= 2:
		assert_true(noises[1][0].distance_to(noises[0][0]) > 1.0, "each step is where Ulun is at the time")
	_cleanup()


func test_walking_is_heard_and_stopping_is_silent() -> void:
	var ulun := await _spawn(4.0)
	ulun.deer_config.footstep_noise_interval = 0.4
	var feet: AudioStreamPlayer = ulun.get_node("Feet")
	assert_false(feet.playing, "quiet standing")
	await _hold_action("move_right", 0.6)
	assert_true(feet.stream == Sounds.stream("step_grass"), "his step sounds, on grass unless told")
	assert_eq(feet.bus, &"Sounds", "under the Sounds slider")
	_cleanup()


func test_standing_still_makes_no_noise() -> void:
	var ulun := await _spawn(4.0)
	var noises := _listen(ulun)
	await _physics_seconds(3.0)
	assert_eq(noises.size(), 0, "silent")
	_cleanup()


# --- helpers ---

func _listen(ulun: CharacterBody3D) -> Array:
	var bus: Node = NoiseBus.new()
	_world.add_child(bus)
	ulun.noise_bus = bus
	ulun.deer_config = DeerConfig.new()
	var noises := []
	bus.noise_made.connect(func(at: Vector2, loudness: float, source: Object) -> void: noises.append([at, loudness, source]))
	return noises


func _spawn(speed: float, level_text: String = "") -> CharacterBody3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var start := Vector3.ZERO
	if level_text != "":
		var grid := Grid.parse(level_text)
		Builder.build(grid, _world, LevelConfig.new(), VisionConfig.new())
		start = Grid.world_position(grid.start_cell())
	var ulun: CharacterBody3D = load(ULUN_SCENE).instantiate()
	var config := PlayerConfig.new()
	config.move_speed = speed
	ulun.config = config
	_world.add_child(ulun)
	ulun.global_position = start
	await _physics_frames(2)
	return ulun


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
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")
	for action in ["look_left", "look_right", "look_up", "look_down"]:
		Input.action_release(action)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_world.queue_free()
	_world = null
