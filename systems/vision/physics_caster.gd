extends RefCounted
## Casts sight rays through the physics world, at a fixed height above the
## floor, against the "blocks sight" layer only. Reuses one query and one
## result so a fan allocates nothing per ray.

var space: PhysicsDirectSpaceState3D
var _query := PhysicsRayQueryParameters3D.new()
var _result := PhysicsIntersectRayResult3D.new()
var _height := 0.5


func _init(physics_space: PhysicsDirectSpaceState3D, sight_height: float, sight_layer: int) -> void:
	space = physics_space
	_height = sight_height
	_query.collision_mask = 1 << (sight_layer - 1)
	_query.collide_with_areas = false
	_query.hit_from_inside = false


func cast(from: Vector2, direction: Vector2, max_distance: float) -> float:
	var start := Vector3(from.x, _height, from.y)
	_query.from = start
	_query.to = start + Vector3(direction.x, 0.0, direction.y) * max_distance
	if space.intersect_ray_into(_query, _result):
		return Vector2(_result.position.x - from.x, _result.position.z - from.y).length()
	return -1.0
