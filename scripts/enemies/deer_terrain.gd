extends RefCounted
## What a deer knows about the ground of its level: whether a straight run
## from one spot to another is clear of trees, rocks, walls and water, and a
## way around them when it isn't. One is shared by all deer in a level.
##
## The way around is found on the level grid; whether a run is clear is asked
## of the physics world, using the deer's own body width.

const Grid := preload("res://scripts/level/level_grid.gd")
## Tiles a deer can't walk through: the ones the level builder makes solid.
const BLOCKING := [Grid.WALL, Grid.TREE, Grid.ROCK, Grid.WATER, Grid.FENCE, Grid.WELL, Grid.NPC,
	Grid.ALTAR, Grid.GUARDIAN, Grid.SEALED, Grid.CARVING, Grid.BUSH, Grid.STUMP, Grid.FIREWOOD, Grid.TREE_TALL, Grid.TREE_YOUNG, Grid.TREE_DRY]

## The physics space to ask. Set by a deer before its brain thinks.
var space: PhysicsDirectSpaceState3D

var _astar := AStarGrid2D.new()
var _grid: RefCounted
var _query := PhysicsShapeQueryParameters3D.new()
var _height := 0.5


func _init(level_grid: RefCounted, body_radius: float, solid_layer: int) -> void:
	_grid = level_grid
	_astar.region = Rect2i(0, 0, level_grid.width, level_grid.height)
	_astar.cell_size = Vector2.ONE
	_astar.offset = Vector2(0.5, 0.5)
	# No squeezing diagonally between two trees.
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for r in level_grid.height:
		for c in level_grid.width:
			if level_grid.tile_at(c, r) in BLOCKING:
				_astar.set_point_solid(Vector2i(c, r))
	var shape := SphereShape3D.new()
	shape.radius = body_radius * 0.9
	_query.shape = shape
	_query.collision_mask = 1 << (solid_layer - 1)


## True when the deer could run straight from `from` to `to` (both (x, z))
## without its body touching anything solid.
func is_clear(from: Vector2, to: Vector2) -> bool:
	if space == null:
		return true
	var start := Vector3(from.x, _height, from.y)
	_query.transform = Transform3D(Basis.IDENTITY, start)
	_query.motion = Vector3(to.x - from.x, 0.0, to.y - from.y)
	var result := space.cast_motion(_query)
	return result.size() == 2 and result[0] >= 0.999


## Tile centers leading from `from` toward `to` around obstacles, without
## the starting tile. Empty when there is no way.
func way_around(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := _cell(from)
	var goal := _cell(to)
	if not _astar.is_in_boundsv(start) or not _astar.is_in_boundsv(goal) or _astar.is_point_solid(goal):
		return PackedVector2Array()
	var was_solid := _astar.is_point_solid(start)
	_astar.set_point_solid(start, false) # a deer pressed against a tree still starts from its tile
	var path := _astar.get_point_path(start, goal)
	_astar.set_point_solid(start, was_solid)
	if path.size() > 0:
		path.remove_at(0)
	return path


func _cell(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x), floori(at.y))
