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


func test_the_four_screen_directions() -> void:
	var right := _facing_for(0.0)
	assert_eq(right.view, "side", "right is side")
	assert_false(right.flipped, "right is not flipped")
	var left := _facing_for(180.0)
	assert_eq(left.view, "side", "left is side")
	assert_true(left.flipped, "left is flipped")
	assert_eq(_facing_for(90.0).view, "front", "screen down is front")
	assert_eq(_facing_for(-90.0).view, "back", "screen up is back")


func test_hysteresis_keeps_the_view_near_a_boundary() -> void:
	var facing := _facing_for(0.0)
	_facing_for(-44.0, facing)
	assert_eq(facing.view, "side", "44 degrees still side")
	_facing_for(-54.0, facing)
	assert_eq(facing.view, "side", "54 degrees still side")
	_facing_for(-56.0, facing)
	assert_eq(facing.view, "back", "56 degrees changes to back")
	_facing_for(-40.0, facing)
	assert_eq(facing.view, "back", "stays back until well past the boundary")
