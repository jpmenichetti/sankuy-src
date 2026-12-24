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
	var sword := _sword()
	assert_true(sword.press(), "first swing")
	sword.tick(0.05)
	assert_false(sword.press(), "too soon, and too early to be remembered")
	assert_false(sword.tick(0.25), "the early press was dropped")
	assert_true(sword.press(), "after the cooldown")


func test_a_press_just_before_the_sword_is_ready_swings_as_soon_as_it_is() -> void:
	var sword := _sword()
	sword.press()
	sword.tick(0.15)
	assert_false(sword.press(), "not yet")
	assert_false(sword.tick(0.05), "still cooling down")
	assert_true(sword.tick(0.06), "the remembered press swings when the cooldown ends")
	assert_false(sword.tick(0.5), "only once")


func _sword() -> RefCounted:
	var config := CombatConfig.new()
	config.swing_cooldown_seconds = 0.25
	config.swing_buffer_seconds = 0.15
	return Sword.new(config)
