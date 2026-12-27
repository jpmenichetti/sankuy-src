extends StaticBody3D
## The great round seal: a stone disc as tall as a house wall, cracked down the
## middle, in a gap of the wall. Its sun carving opens it like a sealed wall
## (see sealed_wall.gd): the two halves lean apart and sink, and only then can
## anybody walk or see through.

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const CRACK_SHADER := preload("res://scripts/props/crack_glow.gdshader")
## Its crack is drawn after the dimming, so it shows from across the room.
const GLOW_PRIORITY := 9
## Down the middle of the disc, as [height share, how far to the side].
const CRACK := [Vector2(1.0, 0.03), Vector2(0.74, -0.07), Vector2(0.5, 0.06), Vector2(0.22, -0.05), Vector2(-0.1, 0.08), Vector2(-0.45, -0.04), Vector2(-0.8, 0.05), Vector2(-1.0, 0.0)]
## Each ring of the disc: its share of the radius and how far it stands out.
const RINGS := [Vector2(1.0, 0.30), Vector2(0.84, 0.24), Vector2(0.72, 0.34), Vector2(0.48, 0.28)]

## What is heard as it opens.
var open_sound := "seal_break"
var is_open := false
## The medallion on it, which sinks with it.
var carving: Node3D

var _halves: Array[Node3D] = []
var _glow: MeshInstance3D
var _light: OmniLight3D
var _tall := 1.0


## Over the wall tiles from `low` to `high` (one column), facing right on the map.
func setup(low: Vector2i, high: Vector2i, level: Resource, layers: int, wall_height: float) -> void:
	name = "GreatSeal"
	var wide := float(high.y - low.y + 1)
	position = Vector3(low.x + 0.5, 0.0, (low.y + high.y + 1) / 2.0)
	collision_layer = layers
	collision_mask = 0
	_tall = level.seal_height
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, wall_height, wide)
	shape.shape = box
	shape.position.y = wall_height / 2.0
	add_child(shape)
	var radius: float = minf(_tall * 0.58, wide * 0.47)
	for side: float in [-1.0, 1.0]:
		var half := Node3D.new()
		half.position.y = _tall - radius
		add_child(half)
		_halves.append(half)
		for i in RINGS.size():
			var color: Color = level.seal_color.darkened(0.16 if i % 2 == 1 else 0.0)
			_add_mesh(_half_disc(radius * RINGS[i].x, RINGS[i].y, side), half, _stone(color, level))
	_glow = MeshInstance3D.new()
	_glow.mesh = QuadMesh.new()
	(_glow.mesh as QuadMesh).size = Vector2(0.7, _tall)
	var light := ShaderMaterial.new()
	light.shader = CRACK_SHADER
	light.render_priority = GLOW_PRIORITY
	light.set_shader_parameter("line_width", 0.05)
	light.set_shader_parameter("glow_color", level.seal_glow_color)
	light.set_shader_parameter("strength", level.seal_glow_strength)
	_glow.material_override = light
	_glow.position = Vector3(0.35, _tall / 2.0, 0.0)
	_glow.rotation.y = PI / 2.0
	add_child(_glow)
	_light = OmniLight3D.new()
	_light.light_color = level.seal_glow_color
	_light.light_energy = level.seal_light_energy
	_light.omni_range = level.seal_light_tiles
	_light.shadow_enabled = false
	_light.position = Vector3(1.6, 1.4, 0.0)
	add_child(_light)


## How high the middle of the disc is, for the carving on it.
func middle_height() -> float:
	return _halves[0].position.y


func shake(seconds: float, tiles: float, done: Callable) -> void:
	if seconds <= 0.0 or tiles <= 0.0 or not is_inside_tree():
		done.call()
		return
	var tween := create_tween()
	var steps := maxi(2, int(seconds / 0.05))
	for i in steps:
		var jitter := Vector3(0.0, 0.0, randf_range(-1.0, 1.0)) * tiles
		tween.tween_property(_halves[i % 2], "position:z", jitter.z, seconds / steps)
	tween.tween_callback(done)


func open(seconds: float) -> void:
	if is_open:
		return
	is_open = true
	_glow.visible = false
	_light.visible = false
	if seconds <= 0.0 or not is_inside_tree():
		_finish()
		return
	var tween := create_tween().set_parallel()
	for i in _halves.size():
		var side := -1.0 if i == 0 else 1.0
		tween.tween_property(_halves[i], "rotation:x", side * 0.22, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(_halves[i], "position:y", _halves[i].position.y - _tall * 1.25, seconds * (0.8 + 0.2 * i)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if carving != null:
		tween.tween_property(carving, "position:y", -_tall * 1.25, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(_finish)


func _finish() -> void:
	collision_layer = 0
	visible = false
	if carving != null:
		carving.visible = false


## Half of a disc, `out` tiles thick to each side, cut along the crack.
static func _half_disc(radius: float, out: float, side: float) -> ArrayMesh:
	var line := PackedVector2Array() # x along the wall, y up
	for at in CRACK:
		line.append(Vector2(at.y * minf(1.0, radius) + side * 0.02, at.x * radius))
	var steps := 24
	for i in range(1, steps):
		var turn := -PI / 2.0 + PI * i / steps
		line.append(Vector2(cos(turn) * side, sin(turn)) * radius)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var flat := Geometry2D.triangulate_polygon(line)
	for i in range(0, flat.size(), 3):
		for face: float in [1.0, -1.0]:
			for k in 3:
				var at := line[flat[i + k]]
				tool.set_normal(Vector3(face, 0, 0))
				tool.add_vertex(Vector3(out * face, at.y, at.x))
	for i in line.size():
		var a := line[i]
		var b := line[(i + 1) % line.size()]
		var middle := (a + b) / 2.0 - Vector2(side * radius * 0.4, 0.0)
		var normal := Vector3(0, middle.y, middle.x).normalized()
		for corner in [Vector3(out, a.y, a.x), Vector3(out, b.y, b.x), Vector3(-out, b.y, b.x), Vector3(out, a.y, a.x), Vector3(-out, b.y, b.x), Vector3(-out, a.y, a.x)]:
			tool.set_normal(normal)
			tool.add_vertex(corner)
	return tool.commit()


static func _add_mesh(mesh: Mesh, parent: Node3D, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	parent.add_child(node)


static func _stone(color: Color, level: Resource) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * level.texture_tiling
	return material
