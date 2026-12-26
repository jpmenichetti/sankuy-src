extends RefCounted
## The walking of one villager of the crowd. Pure logic, no nodes: it keeps a
## position and a direction, follows a route cell to cell (back and forth),
## pauses now and then, stops while Ulun is close, and steps aside when he
## walks up to it so it never blocks him.

const Grid := preload("res://scripts/level/level_grid.gd")
const GridPath := preload("res://scripts/level/grid_path.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")

## Where the villager is (x, z) and which way it last moved.
var position := Vector2.ZERO
var direction := Vector2.DOWN
## True while it stands still (paused, or stopped for Ulun).
var standing := true
var path: Array[Vector2i] = []
var index := 0
var _forward := true
var _pause_left := 0.0
var _detour := Vector2i(-1, -1)
var _rng := RandomNumberGenerator.new()
var _grid: RefCounted


## `route` is the waypoints to walk between, in order; the villager goes along
## them and back again. `start_index` is which waypoint it starts at.
func _init(level_grid: RefCounted, route: Array[Vector2i], start_index: int, seed_value: int) -> void:
	_grid = level_grid
	_rng.seed = seed_value
	path = build_path(level_grid, route)
	if path.is_empty():
		return
	var start_cell := route[clampi(start_index, 0, route.size() - 1)]
	index = maxi(path.find(start_cell), 0)
	position = _center(path[index])


## The cells along all the waypoints, walking from one to the next.
static func build_path(level_grid: RefCounted, route: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in range(route.size() - 1):
		var leg := GridPath.find(level_grid, route[i], route[i + 1])
		for cell in leg:
			if out.is_empty() or out.back() != cell:
				out.append(cell)
	if out.is_empty() and route.size() == 1:
		out.append(route[0])
	return out


## The free neighbour of `cell` (not walls, trees and so on) that is farthest
## from `from`, or `cell` when there is none. Where a walker steps to let
## someone by.
static func sidestep(level_grid: RefCounted, cell: Vector2i, from: Vector2i) -> Vector2i:
	var best := cell
	var best_distance := -1.0
	for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var next: Vector2i = cell + step
		if next == from or level_grid.tile_at(next.x, next.y) in DeerTerrain.BLOCKING:
			continue
		var distance := Vector2(next - from).length()
		if distance > best_distance:
			best = next
			best_distance = distance
	return best


## Moves by `delta` seconds. `ulun` is where Ulun stands (x, z).
func step(delta: float, ulun: Vector2, config: Resource) -> void:
	if path.is_empty():
		return
	var gap := position.distance_to(ulun)
	var ulun_cell := Vector2i(floori(ulun.x), floori(ulun.y))
	var here := Vector2i(floori(position.x), floori(position.y))
	if gap < config.yield_distance_tiles:
		# He is right here: step off the way.
		var aside := sidestep(_grid, here, ulun_cell)
		if aside != here:
			_detour = aside
	elif _detour != Vector2i(-1, -1) and gap > config.stop_distance_tiles:
		_detour = Vector2i(-1, -1)
	var target := _center(_detour) if _detour != Vector2i(-1, -1) else _center(path[index])
	if gap < config.stop_distance_tiles and _detour == Vector2i(-1, -1):
		standing = true
		return
	if _pause_left > 0.0 and _detour == Vector2i(-1, -1):
		_pause_left -= delta
		standing = true
		return
	var to_target := target - position
	var travel: float = config.walk_speed_tiles * delta
	if to_target.length() <= travel:
		position = target
		if _detour != Vector2i(-1, -1):
			standing = true
			return
		_advance()
		standing = true
		if _rng.randf() < config.pause_chance:
			_pause_left = _rng.randf_range(config.pause_seconds_min, config.pause_seconds_max)
		return
	standing = false
	direction = to_target.normalized()
	position += direction * travel


func _advance() -> void:
	if path.size() < 2:
		return
	if _forward and index == path.size() - 1:
		_forward = false
	elif not _forward and index == 0:
		_forward = true
	index += 1 if _forward else -1


static func _center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x + 0.5, cell.y + 0.5)
