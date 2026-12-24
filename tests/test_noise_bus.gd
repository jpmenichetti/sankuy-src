extends "res://tests/test_case.gd"
## Noises and who can hear them.

const NoiseBus := preload("res://scripts/combat/noise_bus.gd")


func test_a_footstep_is_heard_just_inside_the_hearing_range_and_not_just_outside() -> void:
	assert_true(NoiseBus.can_hear(6.9, 1.0, 7.0), "6.9 tiles away is heard")
	assert_false(NoiseBus.can_hear(7.1, 1.0, 7.0), "7.1 tiles away is not")


func test_a_swing_reaches_further_than_a_footstep() -> void:
	assert_true(NoiseBus.can_hear(10.0, 1.6, 7.0), "a swing 10 tiles away is heard")
	assert_false(NoiseBus.can_hear(10.0, 1.0, 7.0), "a footstep 10 tiles away is not")


func test_a_noise_reports_where_it_was_how_loud_and_who_made_it() -> void:
	var bus: Node = NoiseBus.new()
	var heard := []
	bus.noise_made.connect(func(at: Vector2, loudness: float, source: Object) -> void: heard.append([at, loudness, source]))
	bus.make_noise(Vector2(3, 4), 2.5, bus)
	assert_eq(heard.size(), 1, "one noise")
	assert_eq(heard[0][0], Vector2(3, 4), "position")
	assert_eq(heard[0][1], 2.5, "loudness")
	assert_true(heard[0][2] == bus, "source")
	bus.free()
