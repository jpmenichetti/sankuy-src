extends "res://tests/test_case.gd"
## The rule behind a sun carving: gold light, seen, rested long enough.

const CarvingTimer := preload("res://scripts/props/carving_timer.gd")


func _run(timer: RefCounted, gold: bool, seen: bool, seconds: float) -> bool:
	var opened := false
	var frames := roundi(seconds * 60.0)
	for i in frames:
		if timer.step(gold, seen, 1.0 / 60.0):
			opened = true
	return opened


func test_gold_and_seen_for_the_rest_time_opens_it() -> void:
	var timer := CarvingTimer.new(0.5)
	assert_true(_run(timer, true, true, 0.5), "0.5 s opens it")
	assert_true(timer.is_open, "it is open")


func test_a_shorter_rest_does_not_open_it() -> void:
	var timer := CarvingTimer.new(0.5)
	assert_false(_run(timer, true, true, 0.4), "0.4 s does not")
	assert_false(timer.is_open, "still shut")


func test_pale_light_never_opens_it() -> void:
	var timer := CarvingTimer.new(0.5)
	assert_false(_run(timer, false, true, 2.0), "2 s of pale light")
	assert_false(timer.is_open, "still shut")


func test_one_frame_unseen_puts_the_progress_back_to_zero() -> void:
	var timer := CarvingTimer.new(0.5)
	_run(timer, true, true, 0.3)
	_run(timer, true, false, 1.0 / 60.0)
	assert_eq(timer.progress, 0.0, "progress fell back")
	assert_false(_run(timer, true, true, 0.3), "0.3 s more is not enough")
	assert_false(timer.is_open, "still shut")


func test_once_open_it_stays_open_and_reports_it_only_once() -> void:
	var timer := CarvingTimer.new(0.2)
	assert_true(_run(timer, true, true, 0.3), "opens")
	assert_false(_run(timer, false, false, 1.0), "nothing more to report")
	assert_true(timer.is_open, "stays open when the cone leaves")
