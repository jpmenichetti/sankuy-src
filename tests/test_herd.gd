extends "res://tests/test_case.gd"
## The herd's rules with no physics: who wakes when, the gap between charges,
## the circling deer and what the healed ones do.

const Brain := preload("res://scripts/enemies/deer_brain.gd")
const Herd := preload("res://scripts/enemies/herd.gd")
const S := Brain.State
const FRAME := 1.0 / 60.0

var deer := DeerConfig.new()
var config := HerdConfig.new()


func _herd(healed: Array = []) -> RefCounted:
	var herd := Herd.new(config)
	for i in 3:
		var rng := RandomNumberGenerator.new()
		rng.seed = i + 1
		var brain := Brain.new(deer, Vector2(-4 + i * 4, -4), rng)
		herd.add(brain, i in healed)
	herd.wait_spots.assign([Vector2(-6, -7), Vector2(0, -7), Vector2(6, -7)])
	herd.gather_spots.assign([Vector2(-1, -7), Vector2(0, -8), Vector2(1, -7)])
	herd.leave_spot = Vector2(0, -14)
	return herd


## Runs the fight on open ground. `each` is called every frame.
func _run(herd: RefCounted, seconds: float, each := Callable()) -> void:
	for i in roundi(seconds / FRAME):
		if each.is_valid():
			each.call()
		herd.tick(FRAME)
		for brain in herd.members:
			brain.prey = herd.prey
			brain.position += brain.tick(FRAME) * FRAME


func _heal(brain: RefCounted) -> void:
	for i in deer.hits_to_heal:
		brain.hit(brain.position + Vector2(0, 1))


func _states(herd: RefCounted) -> Array:
	return herd.members.map(func(brain: RefCounted) -> int: return brain.state)


func test_the_others_ignore_footsteps_until_the_first_crash() -> void:
	var herd := _herd()
	for brain in herd.members:
		brain.hear(brain.position + Vector2(0, 2), deer.footstep_loudness)
	assert_eq(_states(herd), [S.WARNING, S.ASLEEP, S.ASLEEP], "only the first reacts")
	herd.crashed()
	assert_eq(_states(herd), [S.WARNING, S.WARNING, S.CIRCLING], "the crash wakes the second, the third circles")
	herd.crashed()
	assert_eq(herd.members[2].state, S.WARNING, "the next crash brings it in")


func test_the_first_healing_brings_the_third_in() -> void:
	var herd := _herd()
	herd.crashed()
	_heal(herd.members[0])
	_run(herd, FRAME)
	assert_eq(herd.members[2].state, S.WARNING, "joined")


func test_with_no_crash_all_three_are_awake_after_two_time_limits() -> void:
	var herd := _herd()
	_run(herd, config.no_crash_seconds + 1.0)
	assert_eq(herd.members[1].state, S.ASLEEP, "nothing happens before Ulun is noticed")
	var noise := func() -> void: herd.members[0].hear(Vector2.ZERO, 2.0)
	_run(herd, config.no_crash_seconds + 0.5, noise)
	assert_true(not herd.members[1].is_waiting() and herd.members[2].state == S.CIRCLING, "after one limit two are up")
	_run(herd, config.no_crash_seconds + 0.5, noise)
	assert_false(herd.members[2].is_waiting(), "after two, all three")


func test_two_charges_never_start_closer_than_the_gap() -> void:
	var herd := _herd()
	herd.crashed()
	herd.crashed()
	var starts: Array[float] = []
	var clock := [0.0]
	var before := [[], []]
	_run(herd, 60.0, func() -> void:
		clock[0] += FRAME
		herd.prey = Vector2.from_angle(clock[0]) * 2.0
		for i in 3:
			herd.members[i].hear(herd.prey, 2.0)
			if herd.members[i].state == S.CHARGING and not i in before[0]:
				starts.append(clock[0])
		before[0] = range(3).filter(func(i: int) -> bool: return herd.members[i].state == S.CHARGING))
	assert_true(starts.size() > 10, "a real fight: %d charges" % starts.size())
	for i in range(1, starts.size()):
		assert_true(starts[i] - starts[i - 1] >= config.charge_gap_seconds - 2.0 * FRAME, "gap of %.2f s" % (starts[i] - starts[i - 1]))


func test_the_circling_deer_stays_out_of_the_cone_and_leaves_it_when_it_turns() -> void:
	var herd := _herd()
	herd.crashed()
	var circling: RefCounted = herd.members[2]
	circling.position = Vector2(0, -5)
	var look := [Vector2(0, 1)]
	var inside := [0]
	var watch := func() -> void:
		circling.prey_look = look[0]
		inside[0] += int(absf(look[0].angle_to(circling.position)) < circling.cone_half_angle)
	_run(herd, 8.0, watch)
	assert_eq(inside[0], 0, "never inside while Ulun looks one way")
	assert_true(circling.position.length() > 3.0 and circling.position.length() < 8.0, "around him: %s" % circling.position)
	look[0] = circling.position.normalized()
	_run(herd, 1.2, watch)
	inside[0] = 0
	_run(herd, 4.0, watch)
	assert_eq(inside[0], 0, "out again soon after the cone found it")


func test_healing_in_any_order_ends_the_fight() -> void:
	for order in [[0, 1, 2], [2, 1, 0], [1, 2, 0], [2, 0, 1]]:
		var herd := _herd()
		var left := [0]
		herd.left.connect(func() -> void: left[0] += 1)
		for i in order:
			assert_eq(herd.phase, Herd.Phase.FIGHT, "still fighting")
			_heal(herd.members[i])
			_run(herd, 0.5)
		assert_eq(herd.phase, Herd.Phase.GATHER, "all healed in order %s" % [order])
		_run(herd, 14.0)
		assert_eq(left[0], 1, "they gather, look back and leave once")


func test_healed_ones_wait_and_look_back_together() -> void:
	var herd := _herd()
	_heal(herd.members[0])
	_run(herd, 5.0)
	assert_true(herd.members[0].position.distance_to(herd.wait_spots[0]) < 0.3, "waits at the edge")
	_heal(herd.members[1])
	_heal(herd.members[2])
	herd.prey = Vector2(3, 3)
	for i in 600:
		if herd.phase == Herd.Phase.LOOK_BACK:
			break
		_run(herd, FRAME)
	_run(herd, 0.2)
	for brain in herd.members:
		assert_true(brain.facing.dot((herd.prey - brain.position).normalized()) > 0.99, "looks at Ulun")


func test_after_a_fall_only_the_one_that_is_left_fights_and_it_is_awake() -> void:
	var herd := _herd([0, 1])
	assert_eq(_states(herd), [S.HEALED, S.HEALED, S.CALM], "the third is awake, the others healed")
	_heal(herd.members[2])
	_run(herd, FRAME)
	assert_eq(herd.phase, Herd.Phase.GATHER, "and healing it ends the fight")


func test_a_deer_that_cannot_reach_its_spot_is_reported_after_the_limit() -> void:
	var herd := _herd()
	_heal(herd.members[0])
	herd.tick(FRAME)
	for i in roundi((config.errand_seconds + 0.2) / FRAME):
		herd.members[0].tick(FRAME) # never moves
	assert_eq(herd.members[0].overdue_spot(), herd.wait_spots[0], "overdue")
	herd.members[0].placed()
	assert_true(herd.members[0].has_arrived(), "then it counts as there")
