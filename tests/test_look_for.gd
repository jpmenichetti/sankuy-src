extends "res://tests/test_case.gd"
## Finding something with the cone in a scene, as rules.

const LookFor := preload("res://scripts/story/look_for.gd")


func _run(look: RefCounted, seconds: float, seen: bool) -> void:
	for i in roundi(seconds * 60.0):
		look.tick(1.0 / 60.0, seen, false)


func test_it_waits_while_the_cone_is_elsewhere_and_ends_after_resting_on_it() -> void:
	var config := HerdConfig.new()
	var look := LookFor.new(config)
	_run(look, 5.0, false)
	assert_false(look.is_over, "still looking")
	_run(look, config.look_rest_seconds * 0.6, true)
	_run(look, 0.1, false)
	_run(look, config.look_rest_seconds * 0.6, true)
	assert_false(look.is_over, "sweeping past isn't enough")
	_run(look, config.look_rest_seconds * 0.6, true)
	assert_true(look.is_over, "resting on it is")


func test_after_the_time_limit_ulun_turns_and_it_always_ends() -> void:
	var config := HerdConfig.new()
	var look := LookFor.new(config)
	_run(look, config.look_limit_seconds - 0.1, false)
	assert_false(look.turn_to_it, "the player's turn")
	_run(look, 0.2, false)
	assert_true(look.turn_to_it and not look.is_over, "Ulun turns by himself")
	_run(look, 4.0, false)
	assert_true(look.is_over, "and it ends even if it stays hidden")


func test_skipping_the_scene_ends_it_at_once() -> void:
	assert_true(LookFor.new(HerdConfig.new()).tick(0.01, false, true), "over")
