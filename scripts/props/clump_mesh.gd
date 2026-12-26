extends RefCounted
## Builds leafy shapes in code: a few uneven, bumpy clumps with loose leaves
## poking out so the outline is ragged, merged into one mesh. Also flat moss
## patches. Everything comes from the random generator passed in, so the same
## seed always builds the same shape.
##
## A clump is {"at": Vector3, "radius": float, "squash": float}.

const RINGS := 7
const SEGMENTS := 10


## One mesh for all the `clumps`. `bump` is how uneven each surface is (share of
## the radius), `leaves` how many loose leaves each clump gets and `leaf_size`
## their size in tiles. Vertex colors shade the clumps a little differently,
## darker underneath.
static func build(clumps: Array, rng: RandomNumberGenerator, bump: float, leaves: int, leaf_size: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for clump in clumps:
		var shade := rng.randf_range(0.86, 1.12)
		_add_clump(tool, clump, rng, bump, shade)
		for i in leaves:
			_add_leaf(tool, clump, rng, leaf_size, shade)
	return tool.commit()


static func _add_clump(tool: SurfaceTool, clump: Dictionary, rng: RandomNumberGenerator, bump: float, shade: float) -> void:
	var radius: float = clump["radius"]
	var squash: float = clump.get("squash", 0.8)
	var points: Array = []
	var normals: Array = []
	for r in RINGS + 1:
		var tilt := PI * float(r) / float(RINGS)
		var row: Array = []
		var row_normals: Array = []
		var pole := r == 0 or r == RINGS
		var shared := 1.0 + rng.randf_range(-bump, bump)
		for s in SEGMENTS:
			var turn := TAU * float(s) / float(SEGMENTS)
			var direction := Vector3(sin(tilt) * cos(turn), cos(tilt), sin(tilt) * sin(turn))
			var swell := shared if pole else 1.0 + rng.randf_range(-bump, bump)
			row.append(clump["at"] + direction * radius * swell * Vector3(1.0, squash, 1.0))
			row_normals.append(direction)
		points.append(row)
		normals.append(row_normals)
	for r in RINGS:
		for s in SEGMENTS:
			var t := (s + 1) % SEGMENTS
			# Clockwise seen from outside, which is the front.
			for corner in [[r, s], [r + 1, t], [r, t], [r, s], [r + 1, s], [r + 1, t]]:
				var normal: Vector3 = normals[corner[0]][corner[1]]
				tool.set_color(_shaded(shade, normal))
				tool.set_normal(normal)
				tool.add_vertex(points[corner[0]][corner[1]])


static func _add_leaf(tool: SurfaceTool, clump: Dictionary, rng: RandomNumberGenerator, size: float, shade: float) -> void:
	var out := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
	var radius: float = clump["radius"]
	var at: Vector3 = clump["at"] + out * radius * Vector3(1.0, clump.get("squash", 0.8), 1.0)
	var side := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized().rotated(out, rng.randf() * TAU)
	var tip := at + (out + side.cross(out) * rng.randf_range(-0.5, 0.5)).normalized() * size * rng.randf_range(0.7, 1.4)
	tool.set_color(_shaded(shade * 1.04, out))
	tool.set_normal(out)
	tool.add_vertex(at - side * size * 0.55)
	tool.set_color(_shaded(shade * 1.04, out))
	tool.set_normal(out)
	tool.add_vertex(tip)
	tool.set_color(_shaded(shade * 1.04, out))
	tool.set_normal(out)
	tool.add_vertex(at + side * size * 0.55)


static func _shaded(shade: float, normal: Vector3) -> Color:
	var value := shade * lerpf(0.72, 1.08, clampf(normal.y * 0.5 + 0.5, 0.0, 1.0))
	return Color(value, value, value)
