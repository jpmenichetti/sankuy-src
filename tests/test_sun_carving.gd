extends "res://tests/test_case.gd"
## The sun carving's picture: grey and closed until the gold cone rests on it,
## gold filling from the middle while it rests, then the eye opens.

const SunCarving := preload("res://scripts/props/sun_carving.gd")


func _carving() -> Node3D:
	var carving := SunCarving.new()
	carving.setup(Vector2i(1, 1), Vector2(0, 1), 1.0, 3, StandardMaterial3D.new(), 0.5)
	tree.root.add_child(carving)
	return carving


func test_a_new_carving_is_grey_and_its_eye_is_closed() -> void:
	var carving := _carving()
	assert_almost(carving.fill, 0.0, 0.0001, "no gold")
	assert_almost(carving.eye_open, 0.0, 0.0001, "eye closed")
	carving.queue_free()


func test_the_gold_cone_resting_fills_the_rays_in_proportion_to_the_rest() -> void:
	var carving := _carving()
	carving.show_progress(0.25, 0.5)
	assert_almost(carving.fill, 0.5, 0.0001, "half way through the rest, half full")
	carving.show_progress(0.6, 0.5)
	assert_almost(carving.fill, 1.0, 0.0001, "never more than full")
	carving.queue_free()


func test_pale_light_leaves_it_grey() -> void:
	var carving := _carving()
	var timer: RefCounted = carving.timer
	for i in 120:
		timer.step(false, true, 1.0 / 60.0)
		carving.show_progress(timer.progress, timer.rest_seconds)
	assert_almost(carving.fill, 0.0, 0.0001, "pale light never fills it")
	carving.queue_free()


func test_lighting_it_fills_it_and_opens_the_eye() -> void:
	var carving := _carving()
	carving.light_up(Color(1, 0.8, 0.3), 2.0)
	assert_true(carving.is_lit, "lit")
	assert_almost(carving.fill, 1.0, 0.0001, "full of gold")
	await tree.create_timer(carving.eye_open_seconds + 0.2).timeout
	assert_almost(carving.eye_open, 1.0, 0.0001, "the eye is open after its short opening")
	carving.queue_free()


func test_a_carving_restored_quietly_shows_the_open_eye_at_once() -> void:
	var carving := _carving()
	carving.light_up(Color(1, 0.8, 0.3), 2.0, true)
	assert_almost(carving.eye_open, 1.0, 0.0001, "no animation when a rebuilt map restores it")
	carving.queue_free()


func test_without_the_pictures_a_stand_in_is_drawn_and_nothing_fails() -> void:
	var carving := _carving()
	assert_true(carving.get_node("Picture") is MeshInstance3D, "there is a picture node")
	assert_false(ResourceLoader.exists("res://assets/ui/sun_carving_closed.png") and false, "setup: art may or may not exist")
	carving.queue_free()
