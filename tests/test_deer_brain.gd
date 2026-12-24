extends "res://tests/test_case.gd"
## The poisoned deer's rules, without physics: what it hears, when it
## charges, crashes, loses Ulun, gets hit and is healed.

const Brain := preload("res://scripts/enemies/deer_brain.gd")
const S := Brain.State
const FRAME := 1.0 / 60.0

var config: DeerConfig


func test_a_calm_deer_that_hears_a_footstep_warns_and_faces_the_noise() -> void:
	var b := _brain()
	assert_true(b.hear(Vector2(0, 5), config.footstep_loudness), "heard")
	assert_eq(b.state, S.WARNING, "warning")
	assert_almost(b.facing.distance_to(Vector2(0, 1)), 0.0, 0.001, "faces the noise")
	assert_true("warning" in b.take_events(), "warning event for the snort")


func test_a_noise_out_of_range_leaves_the_deer_calm() -> void:
	var b := _brain()
	assert_false(b.hear(Vector2(0, 7.5), config.footstep_loudness), "not heard")
	assert_eq(b.state, S.CALM, "still calm")


func test_a_newer_noise_moves_the_target_without_restarting_the_warning() -> void:
	var b := _brain()
	b.hear(Vector2(4, 0), 1.0)
	_run(b, 0.4)
	b.hear(Vector2(0, 4), 1.0)
	assert_eq(b.target, Vector2(0, 4), "target moved")
	_run(b, 0.25)
	assert_eq(b.state, S.CHARGING, "charges on the original schedule")
	assert_almost(b.charge_direction.distance_to(Vector2(0, 1)), 0.0, 0.001, "toward the newer noise")


func test_when_the_warning_ends_the_deer_charges_straight_at_the_spot() -> void:
	var b := _charging_at(Vector2(4, 0))
	var velocity: Vector2 = b.tick(FRAME)
	assert_almost(velocity.distance_to(Vector2(config.charge_speed, 0)), 0.0, 0.001, "full speed toward the spot")


func test_a_charging_deer_ignores_new_noises() -> void:
	var b := _charging_at(Vector2(4, 0))
	assert_false(b.hear(Vector2(0, 2), 2.5), "not heard while charging")
	assert_almost(b.charge_direction.distance_to(Vector2(1, 0)), 0.0, 0.001, "same direction")


func test_a_charge_that_hits_nothing_runs_past_the_spot_and_listens() -> void:
	var b := _charging_at(Vector2(4, 0))
	var seconds := _run_until(b, func() -> bool: return b.state != S.CHARGING, 5.0)
	assert_eq(b.state, S.LISTENING, "listening afterwards")
	assert_almost(seconds, (4.0 + config.charge_overshoot_tiles) / config.charge_speed, 2.0 * FRAME, "runs the distance plus the overshoot")
	assert_false("crash" in b.take_events(), "no crash")


func test_a_far_charge_stops_at_the_longest_charge() -> void:
	var b := _charging_at(Vector2(30, 0), 5.0)
	var seconds := _run_until(b, func() -> bool: return b.state != S.CHARGING, 5.0)
	assert_almost(seconds, config.max_charge_tiles / config.charge_speed, 2.0 * FRAME, "capped")


func test_a_crash_dazes_the_deer_and_is_reported_once() -> void:
	var b := _charging_at(Vector2(4, 0))
	b.take_events()
	b.crashed()
	b.crashed()
	assert_eq(b.state, S.DAZED, "dazed")
	assert_eq(b.take_events().count("crash"), 1, "one crash event")


func test_a_dazed_deer_ignores_noises_and_then_listens() -> void:
	var b := _charging_at(Vector2(4, 0))
	b.crashed()
	assert_false(b.hear(Vector2(1, 0), 2.5), "deaf while dazed")
	_run(b, config.dazed_seconds - 0.1)
	assert_eq(b.state, S.DAZED, "still dazed just before the time")
	_run(b, 0.2)
	assert_eq(b.state, S.LISTENING, "listening after the dazed time")


func test_a_listening_deer_loses_ulun_after_silence_but_warns_on_a_footstep() -> void:
	var b := _listening()
	_run(b, config.lose_seconds + 0.1)
	assert_eq(b.state, S.CALM, "calm after the lose time")
	var b2 := _listening()
	_run(b2, config.lose_seconds - 0.5)
	b2.hear(Vector2(2, 0), 1.0)
	assert_eq(b2.state, S.WARNING, "a footstep before then starts a warning")


func test_reaching_ulun_during_a_charge_is_reported_once_and_ends_the_charge() -> void:
	var b := _charging_at(Vector2(4, 0))
	assert_true(b.touched_ulun(), "contact")
	assert_false(b.touched_ulun(), "only once")
	assert_eq(b.state, S.LISTENING, "the charge ends")


func test_a_hit_interrupts_a_charge_staggers_the_deer_back_and_then_it_warns_at_the_swing() -> void:
	var b := _charging_at(Vector2(4, 0))
	b.hit(Vector2(-1, 0))
	assert_eq(b.state, S.HURT, "hurt")
	assert_eq(b.hits, 1, "one hit counted")
	var velocity: Vector2 = b.tick(FRAME)
	assert_true(velocity.x > 0.0, "pushed away from the swing")
	_run(b, config.hurt_seconds)
	assert_eq(b.state, S.WARNING, "warns afterwards")
	assert_eq(b.target, Vector2(-1, 0), "toward the swing")


func test_a_hit_on_a_dazed_deer_counts_and_leaves_it_dazed_for_the_same_time() -> void:
	var b := _charging_at(Vector2(4, 0))
	b.crashed()
	_run(b, 1.0)
	b.hit(Vector2(-1, 0))
	assert_eq(b.hits, 1, "counted")
	assert_eq(b.state, S.DAZED, "still dazed")
	_run(b, config.dazed_seconds - 1.0 + 0.05)
	assert_eq(b.state, S.LISTENING, "the dazed time was not reset")


func test_the_last_hit_heals_the_deer_in_any_state() -> void:
	var b := _brain()
	for i in config.hits_to_heal:
		b.hit(Vector2(-1, 0))
		_run(b, config.hurt_seconds + 0.05)
	assert_eq(b.state, S.HEALED, "healed from calm and hurt")
	assert_eq(b.take_events().count("healed"), 1, "one healed event")
	var b2 := _charging_at(Vector2(4, 0))
	b2.hits = config.hits_to_heal - 1
	b2.hit(Vector2(-1, 0))
	assert_eq(b2.state, S.HEALED, "healed straight out of a charge")


func test_a_healed_deer_ignores_noises_and_hits_and_runs_away_then_is_done() -> void:
	var b := _brain()
	b.hits = config.hits_to_heal - 1
	b.hit(Vector2(-1, 0))
	b.take_events()
	assert_false(b.hear(Vector2(1, 0), 2.5), "deaf")
	b.hit(Vector2(-1, 0))
	assert_eq(b.hits, config.hits_to_heal, "further hits ignored")
	var velocity: Vector2 = b.tick(FRAME)
	assert_true(velocity.x > 0.0, "runs away from where it was healed from")
	assert_almost(velocity.length(), config.flee_speed, 0.001, "at the flee speed")
	assert_false(b.is_done(), "not done yet")
	_run(b, config.flee_seconds)
	assert_true(b.is_done(), "done after the flee time")


func test_a_calm_deer_wanders_only_near_where_it_started() -> void:
	var b := _brain()
	var position := Vector2.ZERO
	var furthest := 0.0
	var moved := false
	for i in 60 * 30:
		b.position = position
		var velocity: Vector2 = b.tick(FRAME)
		position += velocity * FRAME
		moved = moved or velocity.length() > 0.0
		furthest = maxf(furthest, position.length())
	assert_true(moved, "it walks")
	assert_true(furthest <= config.wander_radius_tiles + 0.05, "stays within the wander radius (%.2f)" % furthest)


func test_a_calm_deer_only_walks_to_spots_it_can_reach() -> void:
	var b := _brain_on(_terrain(false, []))
	var moved := false
	for i in 60 * 10:
		var velocity: Vector2 = b.tick(FRAME)
		moved = moved or velocity.length() > 0.0
	assert_false(moved, "every spot is blocked, so it waits instead of pushing into a tree")


func test_a_walk_that_makes_no_progress_is_given_up_after_the_time_limit() -> void:
	var b := _brain()
	config.wander_give_up_seconds = 1.0
	var walking := 0
	var longest := 0
	for i in 60 * 10:
		# The body never moves, as if pressed against something the terrain missed.
		var velocity: Vector2 = b.tick(FRAME)
		walking = walking + 1 if velocity.length() > 0.0 else 0
		longest = maxi(longest, walking)
	assert_true(longest > 0, "it starts walking")
	assert_true(longest <= roundi(1.0 / FRAME) + 1, "but stops after the give-up time (%d frames)" % longest)


func test_a_reloaded_dazed_time_applies_to_the_next_daze() -> void:
	var b := _charging_at(Vector2(4, 0))
	config.dazed_seconds = 0.5
	b.crashed()
	_run(b, 0.6)
	assert_eq(b.state, S.LISTENING, "the new, shorter dazed time")


func test_a_deer_that_crashed_goes_around_what_blocks_its_next_charge() -> void:
	var terrain := _terrain(false, [Vector2(0, 2), Vector2(2, 2)])
	var b := _brain_on(terrain)
	_crash_then_hear(b, Vector2(4, 0))
	assert_eq(b.state, S.GOING_AROUND, "goes around instead of charging into the tree")
	var velocity: Vector2 = b.tick(FRAME)
	assert_almost(velocity.normalized().distance_to(Vector2(0, 1)), 0.0, 0.01, "walks toward the first step of the way around")
	assert_almost(velocity.length(), config.go_around_speed, 0.001, "at the going-around speed")


func test_once_its_run_is_clear_it_snorts_again_and_charges() -> void:
	var terrain := _terrain(false, [Vector2(0, 2), Vector2(2, 2)])
	var b := _brain_on(terrain)
	_crash_then_hear(b, Vector2(4, 0))
	b.take_events()
	terrain.clear = true
	b.tick(FRAME)
	assert_eq(b.state, S.WARNING, "warns again once the way is clear")
	assert_true("warning" in b.take_events(), "with a snort, so the charge is fair")
	_run(b, config.warning_seconds + FRAME)
	assert_eq(b.state, S.CHARGING, "then charges")


func test_a_deer_that_has_not_crashed_yet_charges_straight_even_when_blocked() -> void:
	var b := _brain_on(_terrain(false, [Vector2(0, 2)]))
	b.hear(Vector2(4, 0), 1.0)
	_run(b, config.warning_seconds + FRAME)
	assert_eq(b.state, S.CHARGING, "charges into the tree the first time")


func test_with_go_around_always_on_it_never_charges_into_something_first() -> void:
	var b := _brain_on(_terrain(false, [Vector2(0, 2)]))
	config.always_go_around = true
	b.hear(Vector2(4, 0), 1.0)
	_run(b, config.warning_seconds + FRAME)
	assert_eq(b.state, S.GOING_AROUND, "goes around from the start")


func test_a_deer_forgets_the_lesson_when_it_calms_down() -> void:
	var b := _brain_on(_terrain(false, [Vector2(0, 2)]))
	_crash_then_hear(b, Vector2(4, 0))
	assert_eq(b.state, S.GOING_AROUND, "setup: wary after the crash")
	_run(b, config.max_go_around_seconds + 0.1)
	_run(b, config.lose_seconds + 0.1)
	assert_eq(b.state, S.CALM, "calmed down")
	b.hear(Vector2(4, 0), 1.0)
	_run(b, config.warning_seconds + FRAME)
	assert_eq(b.state, S.CHARGING, "charges straight again, like a fresh deer")


func test_with_no_way_around_the_deer_listens_instead() -> void:
	var b := _brain_on(_terrain(false, []))
	_crash_then_hear(b, Vector2(4, 0))
	assert_eq(b.state, S.LISTENING, "nowhere to go: it waits and listens")


func test_a_newer_noise_while_going_around_sets_a_new_way() -> void:
	var terrain := _terrain(false, [Vector2(0, 2)])
	var b := _brain_on(terrain)
	_crash_then_hear(b, Vector2(4, 0))
	assert_true(b.hear(Vector2(0, 5), 1.0), "still hears while going around")
	assert_eq(b.target, Vector2(0, 5), "new target")
	assert_eq(terrain.asked_paths, 2, "asked for a new way")


func test_going_around_too_long_gives_up_and_listens() -> void:
	var b := _brain_on(_terrain(false, [Vector2(0, 50)]))
	_crash_then_hear(b, Vector2(4, 0))
	_run(b, config.max_go_around_seconds + 0.1)
	assert_eq(b.state, S.LISTENING, "gave up")


# --- helpers ---

const TERRAIN_STUB := """extends RefCounted
var clear := false
var way := PackedVector2Array()
var asked_paths := 0
func is_clear(_from: Vector2, _to: Vector2) -> bool:
	return clear
func way_around(_from: Vector2, _to: Vector2) -> PackedVector2Array:
	asked_paths += 1
	return way
"""


func _terrain(clear: bool, way: Array) -> RefCounted:
	var script := GDScript.new()
	script.source_code = TERRAIN_STUB
	script.reload()
	var terrain: RefCounted = script.new()
	terrain.clear = clear
	terrain.way = PackedVector2Array(way)
	return terrain


func _brain_on(terrain: RefCounted) -> RefCounted:
	var b := _brain()
	b.terrain = terrain
	return b


## Charges toward `spot`, crashes, recovers, then hears a noise at `spot`
## again and finishes the warning.
func _crash_then_hear(b: RefCounted, spot: Vector2) -> void:
	b.hear(spot, 1.0)
	_run(b, config.warning_seconds + FRAME)
	b.crashed()
	_run(b, config.dazed_seconds + FRAME)
	b.hear(spot, 1.0)
	_run(b, config.warning_seconds + FRAME)


func _brain() -> RefCounted:
	config = DeerConfig.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	return Brain.new(config, Vector2.ZERO, rng)


func _charging_at(spot: Vector2, loudness: float = 1.0) -> RefCounted:
	var b := _brain()
	b.hear(spot, loudness)
	_run(b, config.warning_seconds + FRAME)
	assert_eq(b.state, S.CHARGING, "setup: charging")
	return b


func _listening() -> RefCounted:
	var b := _charging_at(Vector2(4, 0))
	b.touched_ulun()
	return b


func _run(b: RefCounted, seconds: float) -> void:
	for i in roundi(seconds / FRAME):
		b.tick(FRAME)


func _run_until(b: RefCounted, done: Callable, limit: float) -> float:
	var t := 0.0
	while t < limit and not done.call():
		b.tick(FRAME)
		t += FRAME
	return t
