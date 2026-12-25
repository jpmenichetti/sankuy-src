extends RefCounted
## Finds a walkable route across a level grid (8 directions, never cutting a
## corner). Pure logic: used to walk Ulun to his starting spot.

const Grid := preload("res://scripts/level/level_grid.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")


## The cells from `from` to `to`, both included. Empty when there is no route.
static func find(grid: RefCounted, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var astar := AStarGrid2D.new()
	astar.region = Rect2i(0, 0, grid.width, grid.height)
	astar.cell_size = Vector2.ONE
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for r in grid.height:
		for c in grid.width:
			if grid.tile_at(c, r) in DeerTerrain.BLOCKING:
				astar.set_point_solid(Vector2i(c, r))
	astar.set_point_solid(from, false)
	astar.set_point_solid(to, false)
	var out: Array[Vector2i] = []
	for cell in astar.get_id_path(from, to):
		out.append(cell)
	return out
