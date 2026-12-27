extends RefCounted
## A smooth body made of rings one after the other, such as a serpent's. UV is
## in tiles: x around each ring from its top, y along the rings.


## `rings` are arrays with the same number of points, each going round once from
## the top. The last ring is closed with a cap.
static func build(rings: Array[PackedVector3Array], material: Material) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	var sides := rings[0].size()
	for i in rings.size():
		if i > 0:
			along += _middle(rings[i - 1]).distance_to(_middle(rings[i]))
		var round := 0.0
		for k in sides + 1:
			if k > 0:
				round += rings[i][k % sides].distance_to(rings[i][k - 1])
		# Measured from the top both ways, so both sides match.
		var at := 0.0
		for k in sides + 1:
			if k > 0:
				at += rings[i][k % sides].distance_to(rings[i][k - 1])
			tool.set_uv(Vector2(at if k <= sides / 2 else at - round, along))
			tool.add_vertex(rings[i][k % sides])
	for i in rings.size() - 1:
		for k in sides:
			var a := i * (sides + 1) + k
			var b := a + sides + 1
			for corner in [a, a + 1, b, b, a + 1, b + 1]:
				tool.add_index(corner)
	var last := rings.size() - 1
	var middle := rings.size() * (sides + 1)
	tool.set_uv(Vector2(0.0, along + 0.2))
	tool.add_vertex(_middle(rings[last]))
	for k in sides:
		for corner in [last * (sides + 1) + k, last * (sides + 1) + k + 1, middle]:
			tool.add_index(corner)
	tool.generate_normals()
	tool.set_material(material)
	return tool.commit()


## One ring across the z axis: `half` wide and tall, rounder with a lower `square`.
static func ring_z(middle: Vector3, half: Vector2, square: float, sides := 28) -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in sides:
		var turn := TAU * k / sides
		var x := signf(sin(turn)) * pow(absf(sin(turn)), 2.0 / square)
		var y := signf(cos(turn)) * pow(absf(cos(turn)), 2.0 / square)
		out.append(middle + Vector3(x * half.x, y * half.y, 0.0))
	return out


## Rings along a smooth line through `points`; `radius` gives the size for a
## share (0 to 1) of the way.
static func along(points: Array, radius: Callable, steps: int, sides := 16) -> Array[PackedVector3Array]:
	var curve := Curve3D.new()
	for i in points.size():
		var before: Vector3 = points[maxi(i - 1, 0)]
		var after: Vector3 = points[mini(i + 1, points.size() - 1)]
		var lean := (after - before) / 6.0
		curve.add_point(points[i], -lean, lean)
	var out: Array[PackedVector3Array] = []
	var length := curve.get_baked_length()
	var side_before := Vector3.ZERO
	for i in steps + 1:
		var share := float(i) / steps
		var at := curve.sample_baked(share * length)
		var ahead := curve.sample_baked(minf(share * length + 0.05, length)) - curve.sample_baked(maxf(share * length - 0.05, 0.0))
		var side := Vector3.UP.cross(ahead).normalized()
		if side.dot(side_before) < 0.0:
			side = -side # Past upright: keep the ring from twisting half round.
		side_before = side
		var up := ahead.cross(side).normalized()
		var size: float = radius.call(share)
		var ring := PackedVector3Array()
		for k in sides:
			var turn := TAU * k / sides
			ring.append(at + (side * sin(turn) + up * cos(turn)) * size)
		out.append(ring)
	return out


static func _middle(ring: PackedVector3Array) -> Vector3:
	var sum := Vector3.ZERO
	for point in ring:
		sum += point
	return sum / ring.size()
