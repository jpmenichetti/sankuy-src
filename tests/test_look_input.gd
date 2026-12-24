extends "res://tests/test_case.gd"
## Device arbitration, deadzone, spring-back and smoothing of the look input.

const LookInput := preload("res://scripts/player/look_input.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")

const YAW := PI / 4.0
const DT := 1.0 / 60.0


func test_stick_is_rotated_by_the_camera_yaw() -> void:
	var world := LookInput.screen_to_world(Vector2(1, 0), YAW)
	assert_almost(world.x, cos(YAW), 0.001, "x")
	assert_almost(world.y, -sin(YAW), 0.001, "z")


func test_stick_inside_the_deadzone_keeps_the_previous_direction() -> void:
	var look := LookInput.new(PlayerConfig.new())
	_settle(look, Vector2(0, 1), YAW)
	var before := look.direction
	_settle(look, Vector2(0.1, 0), YAW)
	assert_almost(look.direction.distance_to(before), 0.0, 0.001, "unchanged")


func test_springback_does_not_flip_the_cone() -> void:
	var look := LookInput.new(PlayerConfig.new())
	_settle(look, Vector2(0.9, 0), YAW)
	var expected := LookInput.screen_to_world(Vector2(1, 0), YAW)
	for sample in [Vector2(0.9, 0), Vector2(0.3, 0), Vector2(-0.25, 0), Vector2(0, 0)]:
		look.update(sample, YAW, null, Vector2.ZERO, DT)
	_settle(look, Vector2.ZERO, YAW)
	assert_true(look.direction.dot(expected) > 0.99, "still pointing right")


func test_small_mouse_motion_keeps_the_gamepad_and_a_large_one_switches() -> void:
	var look := LookInput.new(PlayerConfig.new())
	look.update(Vector2(1, 0), YAW, null, Vector2.ZERO, DT)
	assert_eq(look.device, LookInput.Device.GAMEPAD, "gamepad active")
	look.on_mouse_motion(2.0)
	look.update(Vector2.ZERO, YAW, null, Vector2.ZERO, DT)
	assert_eq(look.device, LookInput.Device.GAMEPAD, "2 px keeps the gamepad")
	look.on_mouse_motion(10.0)
	look.update(Vector2.ZERO, YAW, null, Vector2.ZERO, DT)
	assert_eq(look.device, LookInput.Device.MOUSE, "10 px switches to the mouse")
	look.update(Vector2(1, 0), YAW, null, Vector2.ZERO, DT)
	assert_eq(look.device, LookInput.Device.GAMEPAD, "a stick push switches back")


func test_a_mouse_click_or_key_takes_over() -> void:
	var look := LookInput.new(PlayerConfig.new())
	look.update(Vector2(1, 0), YAW, null, Vector2.ZERO, DT)
	look.on_mouse_click()
	assert_eq(look.device, LookInput.Device.MOUSE, "click")
	look.update(Vector2(1, 0), YAW, null, Vector2.ZERO, DT)
	look.on_keyboard()
	assert_eq(look.device, LookInput.Device.MOUSE, "key")


func test_cursor_aims_and_a_cursor_at_the_player_keeps_the_direction() -> void:
	var look := LookInput.new(PlayerConfig.new())
	var player := Vector2(5, 5)
	for i in 120:
		look.update(Vector2.ZERO, YAW, Vector2(5, 9), player, DT)
	assert_true(look.direction.dot(Vector2(0, 1)) > 0.99, "looks toward the cursor")
	var before := look.direction
	for i in 120:
		look.update(Vector2.ZERO, YAW, player, player, DT)
	assert_almost(look.direction.distance_to(before), 0.0, 0.001, "kept inside the minimum radius")


func test_turn_reaches_the_target_without_overshoot() -> void:
	var config := PlayerConfig.new()
	config.turn_speed = 10.0
	var look := LookInput.new(config)
	for i in 30:
		look.update(Vector2.ZERO, YAW, Vector2(1, 0), Vector2.ZERO, DT)
	# Now turn 180 degrees.
	var worst := 0.0
	var seconds := 0.0
	var reached := -1.0
	for i in 120:
		look.update(Vector2.ZERO, YAW, Vector2(-1, 0), Vector2.ZERO, DT)
		seconds += DT
		var off := rad_to_deg(look.direction.angle_to(Vector2(-1, 0)))
		worst = maxf(worst, absf(off))
		if reached < 0.0 and absf(off) < 5.0:
			reached = seconds
	# 180 * exp(-10 t) < 5  ->  t > ln(36) / 10 = 0.358 s
	assert_almost(reached, 0.36, 0.05, "time to get within 5 degrees")
	assert_true(worst <= 180.5, "never turns the long way or overshoots")
	assert_true(look.direction.dot(Vector2(-1, 0)) > 0.999, "ends on target")


func _settle(look: RefCounted, stick: Vector2, yaw: float) -> void:
	for i in 120:
		look.update(stick, yaw, null, Vector2.ZERO, DT)
