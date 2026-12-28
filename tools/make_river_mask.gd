extends SceneTree
## Marks which pixels of the valley picture are the river's water, so the vision
## can turn them grey without touching the banks. It takes the blue pixels near
## the river's line in config/pictures.tres that are joined to it. Run it after
## the picture or that line changes, then tools/dev.sh check:
##   $GODOT --headless --path . --script tools/make_river_mask.gd

const FROM := "res://assets/illustrations/vision_valley.png"
const OUT := "res://assets/illustrations/vision_river_mask.png"


func _initialize() -> void:
	var config: Resource = load("res://config/pictures.tres")
	var picture := Image.load_from_file(ProjectSettings.globalize_path(FROM))
	var size := picture.get_size()
	var mask := Image.create(size.x, size.y, false, Image.FORMAT_L8)
	var line := PackedVector2Array()
	for point: Vector2 in config.river_line:
		line.append(point * Vector2(size))
	var reach: float = config.river_reach * size.y
	var open: Array[Vector2i] = []
	for i in line.size() - 1:
		for step in ceili(line[i].distance_to(line[i + 1])):
			var at := Vector2i(line[i].move_toward(line[i + 1], step))
			open.append(at.clamp(Vector2i.ZERO, size - Vector2i.ONE))
	var seen := {}
	while not open.is_empty():
		var at: Vector2i = open.pop_back()
		if seen.has(at) or not Rect2i(Vector2i.ZERO, size).has_point(at):
			continue
		seen[at] = true
		var c := picture.get_pixelv(at)
		if c.b <= c.r + 0.04 or c.b < c.g - 0.03 or _off(line, Vector2(at)) > reach:
			continue
		mask.set_pixelv(at, Color.WHITE)
		open.append_array([at + Vector2i.LEFT, at + Vector2i.RIGHT, at + Vector2i.UP, at + Vector2i.DOWN])
	quit(0 if mask.save_png(OUT) == OK else 1)


func _off(line: PackedVector2Array, at: Vector2) -> float:
	var least := INF
	for i in line.size() - 1:
		least = minf(least, at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])))
	return least
