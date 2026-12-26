extends "res://tests/test_case.gd"
## Where the spirit floats: which shoulder, and what he does without room.

const Place := preload("res://scripts/spirit/spirit_place.gd")
const SpiritConfig := preload("res://scripts/config/spirit_config.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const YAW := PI / 4.0
const VIEW := {"yaw": YAW, "pitch": 0.6155, "screen": Rect2()}
const TALL := 1.61

## Screen directions on the ground for a camera at 45 degrees.
const RIGHT := Vector2(0.7071, -0.7071)
const TOWARD := Vector2(0.7071, 0.7071)


func _open(_cell: Vector2i) -> bool:
	return true


func _looks() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 8:
		out.append(Vector2.RIGHT.rotated(i * PI / 4.0))
	return out


func _pick(ulun: Vector2, look: Vector2, is_open: Callable, people := [], view := VIEW) -> Vector2:
	return Place.pick(ulun, Place.far_side(look, YAW, SpiritConfig.new()), view, TALL, SpiritConfig.new(), is_open, people)


func test_he_floats_over_the_shoulder_away_from_the_look() -> void:
	var cfg := SpiritConfig.new()
	var ulun := Vector2(10.5, 10.5)
	var left := _pick(ulun, RIGHT, _open) - ulun
	assert_almost(left.dot(RIGHT), -cfg.shoulder_tiles, 0.001, "looking right, he is on the left")
	var right := _pick(ulun, -RIGHT, _open) - ulun
	assert_almost(right.dot(RIGHT), cfg.shoulder_tiles, 0.001, "looking left, he is on the right")
	assert_almost(left.dot(TOWARD), -cfg.behind_tiles, 0.001, "behind Ulun")


func test_looking_nearly_straight_keeps_the_shoulder_he_is_at() -> void:
	var cfg := SpiritConfig.new()
	for last in [-1.0, 1.0]:
		for lean in [-0.15, 0.0, 0.15]:
			assert_eq(Place.far_side(TOWARD + RIGHT * lean, YAW, cfg, last), last, "lean %s" % lean)
	assert_eq(Place.far_side(TOWARD + RIGHT, YAW, cfg, 1.0), -1.0, "a clear look right moves him")
	assert_eq(Place.far_side(TOWARD, YAW, cfg), 1.0, "with no shoulder yet, away from the sword")


func test_a_wall_on_that_side_sends_him_to_the_other_shoulder() -> void:
	var ulun := Vector2(10.5, 10.5)
	var walled := func(cell: Vector2i) -> bool: return (Vector2(cell) + Vector2(0.5, 0.5) - ulun).dot(RIGHT) > -0.6
	var offset := _pick(ulun, RIGHT, walled) - ulun
	assert_true(offset.dot(RIGHT) > 0.5, "on the right instead (%s)" % offset)


func test_a_person_at_that_shoulder_sends_him_to_the_other_one() -> void:
	var ulun := Vector2(10.5, 10.5)
	var person := {"spot": ulun - RIGHT * 1.0, "height": 1.2}
	var offset := _pick(ulun, RIGHT, _open, [person]) - ulun
	assert_true(offset.dot(RIGHT) > 0.5, "on the right instead (%s)" % offset)


func test_the_screen_edge_sends_him_to_the_other_shoulder() -> void:
	var ulun := Vector2(10.5, 10.5)
	var view := VIEW.duplicate()
	var at := Place.on_screen(ulun, view)
	view["screen"] = Rect2(at - Vector2(0.4, 5), Vector2(10, 10))
	var offset := _pick(ulun, RIGHT, _open, [], view) - ulun
	assert_true(offset.dot(RIGHT) > 0.5, "on the right instead (%s)" % offset)


func test_he_is_never_nearer_the_camera_than_ulun() -> void:
	var blocked := func(cell: Vector2i) -> bool: return cell == Vector2i(10, 10)
	for look in _looks():
		for is_open in [_open, blocked]:
			for ulun in [Vector2(10.5, 10.5), Vector2(10.1, 10.9)]:
				var spot := _pick(ulun, look, is_open)
				assert_true(Place.nearness(spot, YAW) < Place.nearness(ulun, YAW), "look %s: %s" % [look, spot])


func test_in_the_one_tile_passage_he_floats_on_open_floor_behind_ulun() -> void:
	var grid := Grid.load_level("ruins")
	var is_open := func(cell: Vector2i) -> bool: return grid.is_open_floor(cell)
	for cell in [Vector2i(4, 13), Vector2i(4, 14)]:
		assert_true(is_open.call(cell), "setup: %s is floor" % cell)
		assert_false(is_open.call(cell + Vector2i(1, 0)) or is_open.call(cell - Vector2i(1, 0)), "setup: walls on both sides")
		for shift in [Vector2.ZERO, Vector2(0.15, 0.4), Vector2(-0.15, -0.4)]:
			var ulun: Vector2 = Vector2(cell) + Vector2(0.5, 0.5) + shift
			for look in _looks():
				var spot := _pick(ulun, look, is_open)
				assert_true(is_open.call(Vector2i(spot.floor())), "%s look %s: %s is floor" % [ulun, look, spot])
				assert_true(Place.nearness(spot, YAW) < Place.nearness(ulun, YAW), "%s look %s: %s is behind" % [ulun, look, spot])
