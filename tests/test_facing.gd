extends "res://tests/test_case.gd"
## Which picture of Ulun shows for a look direction.

const Facing := preload("res://scripts/player/facing.gd")
const LookInput := preload("res://scripts/player/look_input.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")

const YAW := PI / 4.0


func _facing_for(screen_degrees: float, facing: RefCounted = null) -> RefCounted:
	if facing == null:
		facing = Facing.new(PlayerConfig.new())
	var screen := Vector2.from_angle(deg_to_rad(screen_degrees))
	facing.update(LookInput.screen_to_world(screen, YAW), YAW)
	return facing


func test_the_eight_screen_directions() -> void:
	var expected := {
		0.0: ["side", false], 45.0: ["front_side", false], 90.0: ["front", false],
		135.0: ["front_side", true], 180.0: ["side", true], -135.0: ["back_side", true],
		-90.0: ["back", false], -45.0: ["back_side", false],
	}
	for degrees in expected:
		var facing := _facing_for(degrees)
		assert_eq(facing.view, expected[degrees][0], "view at %s degrees" % degrees)
		assert_eq(facing.flipped, expected[degrees][1], "flipped at %s degrees" % degrees)


func test_hysteresis_keeps_the_view_near_a_boundary() -> void:
	var facing := _facing_for(0.0)
	_facing_for(-30.0, facing)
	assert_eq(facing.view, "side", "30 degrees up still side (boundary 22.5 + 10)")
	_facing_for(-32.0, facing)
	assert_eq(facing.view, "side", "32 degrees still side")
	_facing_for(-34.0, facing)
	assert_eq(facing.view, "back_side", "34 degrees changes to back_side")
	_facing_for(-20.0, facing)
	assert_eq(facing.view, "back_side", "stays until well past the boundary")


func test_view_toward_picks_the_picture_for_a_direction_without_hysteresis() -> void:
	var yaw := deg_to_rad(45.0)
	var right := Vector2(cos(yaw), -sin(yaw))
	var down := Vector2(sin(yaw), cos(yaw))
	assert_eq(Facing.view_toward(right, yaw), {"view": "side", "flipped": false}, "right")
	assert_eq(Facing.view_toward(-right, yaw), {"view": "side", "flipped": true}, "left")
	assert_eq(Facing.view_toward(right + down, yaw), {"view": "front_side", "flipped": false}, "down-right")
	assert_eq(Facing.view_toward(-right - down, yaw), {"view": "back_side", "flipped": true}, "up-left")
	assert_eq(Facing.view_toward(-down, yaw), {"view": "back", "flipped": false}, "up")
