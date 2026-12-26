extends "res://tests/test_case.gd"
## Which enemies are drawn, drawn as fog shapes, or hidden, from what Ulun
## can see. Scans use the grid caster, so no physics is involved.

const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const VisionSystem := preload("res://systems/vision/vision_system.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")

const LOOKER := "extends Node3D\nvar direction := Vector3.RIGHT\nfunc look_direction() -> Vector3:\n\treturn direction\n"
const ENEMY := """extends Node3D
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
var spot := Vector2.ZERO
var moving_speed := 0.0
var state := -1
func ground_position() -> Vector2:
	return spot
func speed() -> float:
	return moving_speed
func sight_points(from: Vector2) -> Array[Vector2]:
	return EnemyReveal.body_points(spot, 0.4, from)
func set_reveal(s: int) -> void:
	state = s
"""

const CARD_ENEMY := ENEMY + """
func card() -> Dictionary:
	return {"feet": Vector3(spot.x, 0.0, spot.y), "half_width": 0.35, "height": 1.2}
"""

## A tree at column 7, row 5; Ulun stands at (4.5, 5.5) looking along +x.
const LEVEL := """................
................
................
................
................
.......T........
................
................
................
................
................
................"""

var _world: Node3D
var _system: Node3D
var _looker: Node3D
var _reveal: Node
var _vision: VisionConfig


func test_an_enemy_ahead_in_the_cone_is_drawn() -> void:
	_setup()
	var enemy := _enemy(Vector2(6.5, 7.0))
	_scan(0.0)
	assert_eq(enemy.state, EnemyReveal.SHOWN, "drawn")
	_cleanup()


func test_an_enemy_behind_ulun_is_a_fog_shape_while_moving_and_hidden_while_still() -> void:
	_setup()
	var moving := _enemy(Vector2(1.5, 5.5), 1.2)
	var still := _enemy(Vector2(1.5, 8.5), 0.0)
	_scan(0.0)
	assert_eq(moving.state, EnemyReveal.FOG, "moving: fog shape")
	assert_eq(still.state, EnemyReveal.HIDDEN, "still: hidden")
	_cleanup()


func test_with_fog_shapes_for_still_enemies_too_a_still_enemy_shows_one() -> void:
	_setup()
	_vision.fog_shapes_only_when_moving = false
	var still := _enemy(Vector2(1.5, 5.5), 0.0)
	_scan(0.0)
	assert_eq(still.state, EnemyReveal.FOG, "fog shape")
	_cleanup()


func test_an_enemy_behind_a_tree_inside_the_cone_is_not_drawn() -> void:
	_setup()
	var enemy := _enemy(Vector2(9.5, 5.5))
	_scan(0.0)
	assert_false(enemy.state == EnemyReveal.SHOWN, "not drawn behind the tree")
	_cleanup()


func test_an_enemy_whose_edge_sticks_out_past_a_tree_is_drawn() -> void:
	_setup()
	var enemy := _enemy(Vector2(9.5, 6.25))
	var center_seen: bool = false
	_scan(0.0)
	center_seen = _system.visibility.is_point_visible(Vector2(9.5, 6.25))
	assert_false(center_seen, "setup: the middle of the body is behind the tree")
	assert_eq(enemy.state, EnemyReveal.SHOWN, "drawn because its edge is in view")
	_cleanup()


func test_an_enemy_stays_drawn_for_a_moment_after_leaving_the_cone() -> void:
	_setup()
	var enemy := _enemy(Vector2(6.5, 5.5))
	_scan(0.0)
	assert_eq(enemy.state, EnemyReveal.SHOWN, "drawn while looked at")
	_looker.direction = Vector3.LEFT
	_scan(0.1)
	assert_eq(enemy.state, EnemyReveal.SHOWN, "still drawn within the linger time")
	_scan(0.3)
	assert_eq(enemy.state, EnemyReveal.HIDDEN, "hidden after the linger time")
	_cleanup()


func test_an_enemy_right_next_to_ulun_is_drawn_even_behind_him() -> void:
	_setup()
	var enemy := _enemy(Vector2(3.8, 5.5))
	_scan(0.0)
	assert_eq(enemy.state, EnemyReveal.SHOWN, "inside the near radius")
	_cleanup()


func test_something_that_is_not_an_enemy_is_left_alone() -> void:
	_setup()
	var healed := _enemy(Vector2(1.5, 5.5))
	healed.remove_from_group("enemies")
	_scan(0.0)
	assert_eq(healed.state, -1, "never told to hide")
	_cleanup()


## A deer whose card stands 1.2 tall, at the game's camera angle.
func test_a_deer_with_only_its_head_in_the_cone_is_drawn() -> void:
	_setup()
	_looker.direction = Vector3(1, 0, 1).normalized()
	var spot := Vector2(4.5, 5.5) + Vector2(1, 1).normalized() * 9.0
	var deer := _card_enemy(spot)
	var footprint := _enemy(spot)
	_scan(0.0)
	assert_false(footprint.state == EnemyReveal.SHOWN, "setup: the footprint is out of range")
	assert_eq(deer.state, EnemyReveal.SHOWN, "drawn for its head")
	_cleanup()


func test_a_deer_behind_a_tree_or_outside_the_cone_stays_unshown() -> void:
	_setup()
	var behind := _card_enemy(Vector2(10.5, 5.5))
	var outside := _card_enemy(Vector2(1.5, 8.5))
	_scan(0.0)
	assert_false(behind.state == EnemyReveal.SHOWN, "behind the tree")
	assert_false(outside.state == EnemyReveal.SHOWN, "behind Ulun")
	_cleanup()


func _card_enemy(spot: Vector2) -> Node3D:
	var enemy := _node(CARD_ENEMY)
	enemy.spot = spot
	enemy.add_to_group("enemies")
	return enemy


# --- helpers ---

func _setup() -> void:
	_world = Node3D.new()
	tree.root.add_child(_world)
	_vision = VisionConfig.new()
	_looker = _node(LOOKER)
	_looker.position = Vector3(4.5, 0, 5.5)
	_system = VisionSystem.new()
	_system.vision = _vision
	_system.target = _looker
	_world.add_child(_system)
	_system.set_physics_process(false)
	_reveal = EnemyReveal.new()
	_reveal.config = _vision
	_world.add_child(_reveal)


func _enemy(spot: Vector2, moving_speed: float = 0.0) -> Node3D:
	var enemy := _node(ENEMY)
	enemy.spot = spot
	enemy.moving_speed = moving_speed
	enemy.add_to_group("enemies")
	return enemy


func _scan(now: float) -> void:
	_system.refresh(GridCaster.new(Grid.parse(LEVEL)))
	_reveal.apply(_system.visibility, now)


func _node(source: String) -> Node3D:
	var script := GDScript.new()
	script.source_code = source
	script.reload()
	var node := Node3D.new()
	node.set_script(script)
	_world.add_child(node)
	return node


func _cleanup() -> void:
	_world.free()
	_world = null
