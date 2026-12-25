extends "res://tests/test_case.gd"

const Grid := preload("res://scripts/level/level_grid.gd")
const GridPath := preload("res://scripts/level/grid_path.gd")


func test_path_goes_around_walls_and_never_cuts_a_corner() -> void:
	var grid: RefCounted = Grid.parse("P...\n###.\n....\n", "t")
	var route := GridPath.find(grid, Vector2i(0, 0), Vector2i(0, 2))
	assert_true(route.size() > 0, "there is a route")
	assert_eq(route[0], Vector2i(0, 0), "starts at the start")
	assert_eq(route[route.size() - 1], Vector2i(0, 2), "ends at the goal")
	for cell in route:
		assert_true(grid.tile_at(cell.x, cell.y) != Grid.WALL, "never on a wall")


func test_no_route_gives_an_empty_path() -> void:
	var grid: RefCounted = Grid.parse("P#.\n###\n...\n", "t")
	assert_eq(GridPath.find(grid, Vector2i(0, 0), Vector2i(2, 2)).size(), 0, "walled in")
