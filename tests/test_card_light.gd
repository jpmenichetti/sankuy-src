extends "res://tests/test_case.gd"
## How much of a character's card the cone lights, pixel by pixel, and which
## cards are sent to the dimming shader. Scans use the grid caster.

const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const RayFan := preload("res://systems/vision/ray_fan.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
const VisionSystem := preload("res://systems/vision/vision_system.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")

## The game camera: turned 45 degrees and looking down at 35.264.
const VIEW := Vector3(-0.57735, -0.57735, -0.57735)
const RIGHT := Vector2(0.70711, -0.70711)
const ORIGIN := Vector2(10.5, 10.5)
const HEIGHT := 1.2
const HALF := 0.35


func _scan(facing_degrees: float, edits: Dictionary = {}, config: VisionConfig = null) -> RefCounted:
	var rows: Array[String] = []
	for r in 24:
		var line := ".".repeat(24)
		for cell in edits:
			if cell.y == r:
				line[cell.x] = edits[cell]
		rows.append(line)
	var visibility := Visibility.new()
	RayFan.scan(GridCaster.new(Grid.parse("\n".join(rows))), visibility, ORIGIN, deg_to_rad(facing_degrees), config if config else VisionConfig.new())
	return visibility


func _at(distance: float, degrees: float) -> Vector2:
	return ORIGIN + Vector2.from_angle(deg_to_rad(degrees)) * distance


## Light on the card standing at `feet`, at `up` of its height and `side`
## (-1 left edge, 1 right edge).
func _light(v: RefCounted, feet: Vector2, up: float, side: float) -> float:
	var flat := feet + RIGHT * HALF * side
	var world := Vector3(flat.x, HEIGHT * up, flat.y)
	var walls: Vector3 = v.card_walls(feet, HALF, RIGHT)
	return v.card_amount(world, VIEW, feet, HALF, RIGHT, walls, VisionConfig.new())


func test_cone_over_only_the_head_lights_the_head_and_not_the_feet() -> void:
	var v := _scan(45.0) # looking toward the camera: the head's ground point is nearer
	var feet := _at(9.0, 45.0)
	assert_true(_light(v, feet, 1.0, 0.0) > 0.9, "head lit")
	assert_true(_light(v, feet, 0.05, 0.0) < 0.1, "feet dim")


func test_cone_over_only_the_feet_lights_the_feet_and_not_the_head() -> void:
	var v := _scan(225.0) # looking away: the head's ground point is farther
	var feet := _at(7.0, 225.0)
	assert_true(_light(v, feet, 0.05, 0.0) > 0.9, "feet lit")
	assert_true(_light(v, feet, 1.0, 0.0) < 0.1, "head dim")


func test_cone_side_over_one_side_of_the_body() -> void:
	var v := _scan(45.0)
	var feet := _at(4.0, 45.0 + 45.0 - 2.0) # on the cone's side edge
	var one := _light(v, feet, 0.05, -1.0)
	var other := _light(v, feet, 0.05, 1.0)
	assert_true(maxf(one, other) > 0.7, "one side lit: %s %s" % [one, other])
	assert_true(minf(one, other) < 0.2, "the other dim: %s %s" % [one, other])


func test_a_card_behind_a_wall_is_dim_even_when_the_floor_behind_it_is_seen() -> void:
	var v := _scan(0.0, {Vector2i(13, 10): "R"})
	var feet := Vector2(15.5, 10.5)
	assert_true(_light(v, feet, 1.0, 0.0) < 0.05, "head dim")
	assert_true(_light(v, feet, 0.05, 0.0) < 0.05, "feet dim")


func test_feet_outside_the_cone_angle_still_light_the_part_inside() -> void:
	var v := _scan(180.0) # the head's ground point swings into the cone
	var feet := _at(4.0, 180.0 - 45.0 - 8.0)
	assert_false(v.is_point_visible(feet), "setup: the feet are outside")
	var lit := 0.0
	for up in [0.3, 0.6, 1.0]:
		for side in [-1.0, 0.0, 1.0]:
			lit = maxf(lit, _light(v, feet, up, side))
	assert_true(lit > 0.5, "some of the body is lit: %s" % lit)


func test_a_card_half_past_a_corner_is_lit_on_the_open_side_only() -> void:
	# The tile's edge is at z = 11; Ulun looks along +x from z = 10.5.
	var v := _scan(0.0, {Vector2i(12, 11): "#"})
	var feet := Vector2(15.5, 11.75)
	var walls: Vector3 = v.card_walls(feet, HALF, RIGHT)
	assert_true(walls.x != walls.z, "one side sees, the other doesn't: %s" % walls)


func test_a_neighbour_in_the_near_circle_is_fully_lit() -> void:
	var v := _scan(0.0)
	var feet := _at(0.6, 180.0)
	for up in [0.05, 1.0]:
		assert_almost(_light(v, feet, up, 0.0), 1.0, 0.001, "behind Ulun at height %s" % up)


func test_the_nearest_cards_are_kept_when_there_are_too_many() -> void:
	var cards: Array = []
	for d in [9.0, 1.0, 5.0, 3.0]:
		cards.append({"feet": Vector3(ORIGIN.x + d, 0.0, ORIGIN.y)})
	var kept := VisionSystem.nearest_cards(cards, ORIGIN, 2)
	assert_eq(kept.size(), 2)
	assert_eq([kept[0]["feet"].x, kept[1]["feet"].x], [ORIGIN.x + 1.0, ORIGIN.x + 3.0])
