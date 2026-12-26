extends RefCounted
## A gable roof of layered thatch with the ridge along x: overlapping rows with
## ragged lower edges, patches of older and newer straw, a thick ridge that sags
## a little, and plank gable ends. Picture only.

const THATCH_TEXTURE := "res://assets/textures/thatch.png"
const WOOD_TEXTURE := "res://assets/textures/wood.png"
const ROWS := 5
## Width of one tuft of the ragged edge, in tiles.
const TUFT := 0.24
const RIDGE_PIECES := 12


## Builds under `roof`, whose origin is the middle of the wall tops. `size` is
## the roof's footprint (x, z) with its overhang, `overhang` how far it passes
## the walls, `rise` the ridge height.
static func build(roof: Node3D, size: Vector2, overhang: float, rise: float, config: Resource, rng: RandomNumberGenerator) -> void:
	var half_x := size.x / 2.0
	var half_z := size.y / 2.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		var normal := Vector3(0.0, half_z, side * rise).normalized()
		for row in ROWS:
			# Lower rows first; each one higher lies a little further out.
			var low := float(row) / ROWS
			var high := minf(float(row + 1) / ROWS + 0.07, 1.0)
			var lift := normal * (0.03 + 0.012 * row)
			var tufts := maxi(int(ceil(size.x / TUFT)), 1)
			var tone := rng.randf_range(0.9, 1.08)
			var tone_left := 0
			var x := -half_x
			for i in tufts:
				if tone_left <= 0:
					tone = [0.8, 0.92, 1.0, 1.06, 1.16][rng.randi_range(0, 4)]
					tone_left = rng.randi_range(3, 7)
				tone_left -= 1
				var next := minf(x + size.x / tufts, half_x)
				var drop := rng.randf_range(-0.01, 0.09)
				var bottom := tone * 0.9
				var a := _slope(x, low, side, half_z, rise) + lift
				var b := _slope(next, low, side, half_z, rise) + lift
				var point := _slope((x + next) / 2.0, low - drop / maxf(rise, 0.1), side, half_z, rise) + lift
				var c := _slope(next, high, side, half_z, rise) + lift * 0.5
				var d := _slope(x, high, side, half_z, rise) + lift * 0.5
				_triangle(tool, normal, [a, b, c], [bottom, bottom, tone])
				_triangle(tool, normal, [a, c, d], [bottom, tone, tone])
				_triangle(tool, normal, [a, point, b], [bottom, bottom * 0.82, bottom])
				x = next
	var slopes := MeshInstance3D.new()
	slopes.name = "Slopes"
	slopes.mesh = tool.commit()
	slopes.material_override = _material(config.house_thatch_color, THATCH_TEXTURE)
	roof.add_child(slopes)
	_add_ridge(roof, half_x, rise, config, rng)
	_add_gables(roof, half_x - overhang, half_z - overhang, half_z, rise, config, rng)


## The point on one slope at `x`, `up` (0 eaves, 1 ridge) of the way up.
static func _slope(x: float, up: float, side: float, half_z: float, rise: float) -> Vector3:
	return Vector3(x, rise * up, side * half_z * (1.0 - up))


## Adds a triangle whose front is the side `normal` points to (Godot's front
## faces run clockwise).
static func _triangle(tool: SurfaceTool, normal: Vector3, points: Array, tones: Array) -> void:
	var turned: bool = (points[1] - points[0]).cross(points[2] - points[0]).dot(normal) > 0.0
	for i in ([0, 2, 1] if turned else [0, 1, 2]):
		tool.set_normal(normal)
		tool.set_color(Color(tones[i], tones[i], tones[i]))
		tool.add_vertex(points[i])


static func _add_ridge(roof: Node3D, half_x: float, rise: float, config: Resource, rng: RandomNumberGenerator) -> void:
	var material := _material(config.house_thatch_color.darkened(0.18), THATCH_TEXTURE)
	for i in RIDGE_PIECES:
		var share := (float(i) + 0.5) / RIDGE_PIECES
		var piece := MeshInstance3D.new()
		piece.name = "Ridge"
		var mesh := CylinderMesh.new()
		mesh.top_radius = rng.randf_range(0.11, 0.14)
		mesh.bottom_radius = rng.randf_range(0.11, 0.14)
		mesh.height = half_x * 2.0 / RIDGE_PIECES + 0.05
		mesh.radial_segments = 7
		mesh.rings = 1
		piece.mesh = mesh
		piece.material_override = material
		var sag := sin(share * PI) * 0.09
		piece.position = Vector3(-half_x + share * half_x * 2.0, rise + 0.05 - sag, 0.0)
		piece.rotation = Vector3(0.0, 0.0, PI / 2.0 - cos(share * PI) * 0.09 * PI / (half_x * 2.0))
		roof.add_child(piece)


## Upright boards filling the triangle at each end of the roof, set back under
## the thatch, with a beam along the bottom.
static func _add_gables(roof: Node3D, wall_x: float, wall_z: float, half_z: float, rise: float, config: Resource, rng: RandomNumberGenerator) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boards := maxi(int(ceil(wall_z * 2.0 / 0.22)), 2)
	for end in [-1.0, 1.0]:
		var x: float = end * (wall_x - 0.03)
		for i in boards:
			var a := -wall_z + wall_z * 2.0 * i / boards
			var b := -wall_z + wall_z * 2.0 * (i + 1) / boards
			var tone := (0.82 if i % 2 == 0 else 1.05) * rng.randf_range(0.94, 1.06)
			var normal := Vector3(end, 0.0, 0.0)
			var top_a := rise * (1.0 - absf(a) / half_z)
			var top_b := rise * (1.0 - absf(b) / half_z)
			_triangle(tool, normal, [Vector3(x, 0.0, a), Vector3(x, 0.0, b), Vector3(x, top_b, b)], [tone, tone, tone])
			_triangle(tool, normal, [Vector3(x, 0.0, a), Vector3(x, top_b, b), Vector3(x, top_a, a)], [tone, tone, tone])
		var beam := MeshInstance3D.new()
		beam.name = "GableBeam"
		var box := BoxMesh.new()
		box.size = Vector3(0.09, 0.09, wall_z * 2.0)
		beam.mesh = box
		beam.material_override = _material(config.house_beam_color, WOOD_TEXTURE)
		beam.position = Vector3(end * wall_x, 0.04, 0.0)
		roof.add_child(beam)
	var planks := MeshInstance3D.new()
	planks.name = "Planks"
	planks.mesh = tool.commit()
	planks.material_override = _material(config.house_beam_color.lightened(0.45), WOOD_TEXTURE)
	roof.add_child(planks)


## A rough material, with its picture when there is one: `whiten` is how far the
## color is lifted toward white so the picture shows, `scale` how often the
## picture repeats per tile.
static func textured_material(color: Color, texture_path: String, whiten: float, scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		m.albedo_color = color.lerp(Color.WHITE, whiten)
		m.albedo_texture = load(texture_path)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * scale
	return m


## The roof's own material: both faces drawn, shaded by each vertex's tone.
static func _material(color: Color, texture_path: String) -> StandardMaterial3D:
	var m := textured_material(color, texture_path, 0.6, 0.7)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	return m
