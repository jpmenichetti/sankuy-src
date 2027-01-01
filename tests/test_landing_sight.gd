extends "res://tests/test_case.gd"
## The cone of sight on the title screen: where it points.

const LandingSight := preload("res://scripts/ui/landing_sight.gd")

const FROM := Vector2(300, 500)


func _sight() -> LandingSight:
	var sight := LandingSight.new()
	sight.config = ConfigStore.title
	tree.root.add_child(sight)
	sight.set_process(false)
	return sight


func _stop(sight: LandingSight) -> void:
	sight.queue_free()
	await tree.process_frame


func _aim(sight: LandingSight, id: String, target: Vector2, seconds: float) -> void:
	sight.apex = FROM
	sight.follow(id, target)
	sight.step(seconds, FROM, true)


func test_it_turns_to_a_new_choice_in_the_turn_time() -> void:
	var sight := _sight()
	var turn: float = ConfigStore.title.turn_seconds
	var high := Vector2(900, 400)
	var low := Vector2(900, 650)
	sight.awake = true
	_aim(sight, "continue", high, turn)
	assert_almost(sight.angle, (high - FROM).angle(), 0.001, "the first choice, at once")
	_aim(sight, "quit", low, turn / 2.0)
	assert_true(sight.angle > (high - FROM).angle() and sight.angle < (low - FROM).angle(), "half way: %s" % sight.angle)
	_aim(sight, "quit", low, turn / 2.0)
	assert_almost(sight.angle, (low - FROM).angle(), 0.001)
	await _stop(sight)


func test_it_turns_the_short_way() -> void:
	var sight := _sight()
	sight.awake = true
	var turn: float = ConfigStore.title.turn_seconds
	# Just above and just below the line that points left, where angles jump.
	_aim(sight, "a", FROM + Vector2(-100, -10), turn)
	_aim(sight, "b", FROM + Vector2(-100, 10), turn / 2.0)
	assert_true(absf(sight.angle) > 3.0, "stays on the left: %s" % sight.angle)
	await _stop(sight)


func test_before_any_input_it_only_glances_about_the_choice() -> void:
	var sight := _sight()
	var target := Vector2(900, 400)
	var glance := deg_to_rad(ConfigStore.title.glance_degrees)
	var most := 0.0
	for i in 40:
		_aim(sight, "continue", target, ConfigStore.title.glance_seconds / 40.0)
		most = maxf(most, absf(sight.angle - (target - FROM).angle()))
	assert_true(most > glance * 0.9 and most <= glance + 0.001, "glanced %s" % most)
	sight.awake = true
	_aim(sight, "continue", target, 0.1)
	assert_almost(sight.angle, (target - FROM).angle(), 0.001, "and settles")
	await _stop(sight)


func test_held_it_keeps_its_direction() -> void:
	var sight := _sight()
	_aim(sight, "settings", Vector2(900, 550), 1.0)
	var was := sight.angle
	sight.step(1.0, FROM, false)
	assert_eq(sight.angle, was)
	await _stop(sight)


func test_the_tint_is_gold_only_with_the_sword() -> void:
	var sight := _sight()
	var shader: ShaderMaterial = sight.material
	assert_eq(shader.get_shader_parameter("tint"), ConfigStore.title.cone_pale)
	sight.set_armed(true)
	assert_eq(shader.get_shader_parameter("tint"), ConfigStore.title.cone_gold)
	await _stop(sight)
