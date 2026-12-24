extends "res://tests/test_case.gd"
## Which spots a swing reaches, and how often Ulun can swing.

const Sword := preload("res://scripts/combat/sword.gd")


func test_the_swing_reaches_ahead_but_not_behind_or_too_far() -> void:
	var look := Vector2.RIGHT
	assert_true(Sword.in_arc(Vector2.ZERO, look, Vector2(1, 0), 1.4, 120.0), "1 tile straight ahead")
	assert_false(Sword.in_arc(Vector2.ZERO, look, Vector2(-1, 0), 1.4, 120.0), "1 tile behind")
	assert_false(Sword.in_arc(Vector2.ZERO, look, Vector2(2, 0), 1.4, 120.0), "2 tiles ahead is out of reach")


func test_the_arc_is_centered_on_the_look_direction() -> void:
	var look := Vector2.RIGHT
	assert_true(Sword.in_arc(Vector2.ZERO, look, Vector2.from_angle(deg_to_rad(55.0)), 1.4, 120.0), "55 degrees off is inside a 120 degree arc")
	assert_false(Sword.in_arc(Vector2.ZERO, look, Vector2.from_angle(deg_to_rad(65.0)), 1.4, 120.0), "65 degrees off is outside")


func test_a_second_swing_waits_for_the_cooldown() -> void:
	var config := CombatConfig.new()
	config.swing_cooldown_seconds = 0.35
	var sword := Sword.new(config)
	assert_true(sword.try_swing(), "first swing")
	sword.tick(0.2)
	assert_false(sword.try_swing(), "too soon")
	sword.tick(0.2)
	assert_true(sword.try_swing(), "after the cooldown")
