extends "res://tests/test_case.gd"
## Ulun's hearts.

const Health := preload("res://scripts/combat/health.gd")


func test_a_hit_takes_hearts_and_a_second_one_too_soon_is_ignored() -> void:
	var health := _health()
	assert_true(health.take(1), "the first hit lands")
	assert_eq(health.hearts, 2, "two left")
	health.tick(0.5)
	assert_false(health.take(1), "a hit while unhurtable does nothing")
	assert_eq(health.hearts, 2, "still two")
	health.tick(0.6)
	assert_true(health.take(1), "a hit after the unhurtable time lands")
	assert_eq(health.hearts, 1, "one left")


func test_extra_hearts_come_empty_and_survive_a_reset() -> void:
	var health := _health()
	health.take(2)
	health.set_extra(1)
	assert_eq([health.hearts, health.max_hearts], [1, 4], "one more, empty")
	assert_true(health.refill_one(), "fills one")
	assert_eq(health.hearts, 2, "two full")
	health.reset()
	assert_eq([health.hearts, health.max_hearts], [4, 4], "all four after a fall")
	assert_false(health.refill_one(), "nothing left to fill")


func test_nothing_hurts_him_while_protected() -> void:
	var health := _health()
	health.protected = true
	assert_false(health.take(1), "protected")
	health.protected = false
	assert_true(health.take(1), "and hurtable right after")


func test_the_last_heart_reports_death_once() -> void:
	var health := _health()
	var deaths := [0]
	health.died.connect(func() -> void: deaths[0] += 1)
	health.take(3)
	assert_true(health.is_dead(), "dead")
	assert_eq(health.hearts, 0, "no hearts")
	health.tick(2.0)
	assert_false(health.take(1), "no damage after death")
	assert_eq(deaths[0], 1, "death reported once")


func test_reset_gives_back_every_heart() -> void:
	var health := _health()
	health.take(3)
	health.reset()
	assert_eq(health.hearts, 3, "full")
	assert_false(health.is_dead(), "alive")
	assert_true(health.take(1), "can be hurt again right away")


func _health() -> RefCounted:
	var config := CombatConfig.new()
	config.max_hearts = 3
	config.unhurtable_seconds = 1.0
	return Health.new(config)
