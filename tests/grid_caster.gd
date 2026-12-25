extends RefCounted
## A ray caster over a LevelGrid for tests: walks the ray in small steps and
## stops at the first wall, tree or rock tile. Water does not stop it.

var grid: RefCounted


func _init(level_grid: RefCounted) -> void:
	grid = level_grid


func cast(from: Vector2, direction: Vector2, max_distance: float) -> float:
	var d := 0.0
	while d <= max_distance:
		var p := from + direction * d
		var tile: String = grid.tile_at(floori(p.x), floori(p.y))
		if tile in ["#", "T", "R", "D", "*"]:
			return d
		d += 0.01
	return -1.0
