extends RefCounted
## A villager going somewhere for the story, once. Pure logic, no nodes, used in
## place of the crowd's walker (crowd_walker.gd): it follows a route without
## pausing, waits only when Ulun stands right in its way, and then it is done.

## Where the villager is (x, z) and which way it last moved.
var position := Vector2.ZERO
var direction := Vector2.RIGHT
var standing := false
var is_done := false

var _way: Array[Vector2] = []


## Starts at `from` (tiles) and goes through the middles of `cells`.
func _init(from: Vector2, cells: Array[Vector2i]) -> void:
	position = from
	for cell in cells.slice(1):
		_way.append(Vector2(cell) + Vector2(0.5, 0.5))
	is_done = _way.is_empty()


func step(delta: float, ulun: Vector2, config: Resource) -> void:
	standing = true
	if is_done:
		return
	var to := _way[0] - position
	var to_ulun := ulun - position
	if to_ulun.length() < config.errand_gap_tiles and to_ulun.dot(to) > 0.0:
		return
	standing = false
	if to.length() > 0.001:
		direction = to.normalized()
	var travel: float = config.errand_speed_tiles * delta
	if to.length() > travel:
		position += direction * travel
		return
	position = _way.pop_front()
	is_done = _way.is_empty()
