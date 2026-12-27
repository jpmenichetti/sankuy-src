extends "res://tests/test_case.gd"
## The two-eyed door's rule, and the timer for its hint.

const LinkedCarvings := preload("res://scripts/props/linked_carvings.gd")
const StuckTimer := preload("res://scripts/story/stuck_timer.gd")
const STEP := 1.0 / 60.0


func _rule() -> RefCounted:
	return LinkedCarvings.new(2, 0.5, 0.7, 0.6)


func test_both_eyes_in_the_light_open_the_door() -> void:
	var rule := _rule()
	var opened := 0
	for i in 120:
		if rule.step([true, true], STEP):
			opened += 1
	assert_eq(opened, 1, "once")
	assert_true(rule.is_open, "for good")


func test_sweeping_between_the_eyes_never_opens_it_at_any_speed() -> void:
	for frames in [1, 2, 5, 12, 25, 31, 36, 42, 60, 90]:
		var rule := _rule()
		for i in 1800:
			var left: bool = (i / frames) % 2 == 0
			rule.step([left, not left], STEP)
		assert_false(rule.is_open, "%d frames on each" % frames)


func test_an_eye_shuts_a_moment_after_the_light_leaves_it() -> void:
	var rule := _rule()
	for i in 40:
		rule.step([true, false], STEP)
	assert_eq(rule.open, [true, false] as Array[bool], "one eye open")
	var shut_after := 0
	for i in 120:
		rule.step([false, false], STEP)
		if not rule.just_shut.is_empty():
			shut_after = i
			assert_eq(rule.just_shut, [0] as Array[int], "that one")
	assert_almost(shut_after * STEP, 0.7, 0.05, "after the linger")


func test_the_hint_comes_once_and_counts_only_time_near_the_door() -> void:
	var timer := StuckTimer.new(2.0)
	assert_false(timer.tick(true, 10.0), "not before it starts")
	timer.start()
	assert_false(timer.tick(false, 10.0), "away doesn't count")
	assert_false(timer.tick(true, 1.0), "not yet")
	assert_true(timer.tick(true, 1.1), "now")
	assert_false(timer.tick(true, 10.0), "and never again")
