extends StaticBody3D
## The shrine's door: the head of a stone serpent that lies on the building with
## its mouth on the ground, facing down on the map (toward the camera). Its eyes
## are two sun carvings to the left and right, and its closed mouth is the door:
## `open` lifts the snout. Its body lies coiled on the stepped stone building
## that `add_body` puts behind it.

const SweptMesh := preload("res://scripts/props/swept_mesh.gd")
const SCALES := preload("res://scripts/props/serpent_scales.gdshader")

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
## How far in front of their wall tile's middle the eyes hang, clear of the face.
const EYES_OUT := 0.92
## How far in front of the wall tiles' middle the mouth is.
const FACE := 1.0
const MOUTH_WIDE := 3.0
const MOUTH_TALL := 1.6

var is_open := false

var _upper: Node3D
var _lower: Node3D


func setup(low: Vector2i, high: Vector2i, level: Resource, layers: int) -> void:
	name = "ShrineDoor"
	add_to_group("shrine_doors")
	var wide := float(high.x - low.x + 1)
	var tall: float = level.shrine_door_height
	position = Vector3((low.x + high.x + 1) / 2.0, 0.0, low.y + 0.5)
	collision_layer = layers
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(wide, tall, 2.0)
	shape.shape = box
	shape.position.y = tall / 2.0
	add_child(shape)
	_build_face(level)


## Lifts the snout and sinks the lower jaw over `seconds`; only then can he walk in.
func open(seconds: float) -> void:
	if is_open:
		return
	is_open = true
	var up := deg_to_rad(-SNOUT_OPENS_DEGREES)
	var down := _lower.position.y - MOUTH_TALL
	if seconds <= 0.0 or not is_inside_tree():
		_upper.rotation.x = up
		_lower.position.y = down
		collision_layer = 0
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(_upper, "rotation:x", up, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_lower, "position:y", down, seconds).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(func() -> void: collision_layer = 0)


## The skull from the neck to behind the mouth, as [z, half width, top]. It is
## widest behind the eyes, like a viper's, and lies on the building's edge.
const SKULL := [[-3.3, 0.95, 4.75], [-2.4, 1.7, 4.95], [-1.4, 2.8, 4.85], [-0.4, 3.45, 4.45], [0.3, 3.4, 3.85], [0.65, 2.8, 3.45], [0.85, 2.3, 3.2]]
## The snout over the mouth, measured from its hinge, as [z, half width, top, bottom].
const SNOUT := [[-0.3, 2.1, 0.7, -0.75], [0.1, 1.95, 0.55, -0.85], [0.6, 1.62, 0.28, -0.85], [1.0, 1.25, 0.02, -0.82], [1.25, 0.85, -0.2, -0.74], [1.36, 0.45, -0.34, -0.62]]
const HINGE := Vector3(0.0, 2.45, 0.85)
const SNOUT_OPENS_DEGREES := 24.0
## The body behind the head, over the building's steps to the tip of the tail.
const COILS := [Vector3(0.0, 4.0, -2.6), Vector3(0.9, 4.3, -3.6), Vector3(2.7, 4.9, -3.7), Vector3(3.3, 5.3, -5.0), Vector3(1.9, 5.3, -5.7), Vector3(0.2, 5.0, -5.0), Vector3(-1.6, 4.2, -4.2), Vector3(-2.8, 3.6, -2.9), Vector3(-2.95, 3.4, -4.6), Vector3(-2.3, 4.0, -6.2), Vector3(-0.6, 5.0, -6.8), Vector3(1.2, 5.1, -7.0)]


func _build_face(level: Resource) -> void:
	var puzzle: Resource = ConfigStore.puzzle
	var skin := _scales(level.serpent_color, level, 0.52, 0.0)
	var pale: Color = level.serpent_color.lightened(0.2)
	var skull: Array[PackedVector3Array] = []
	for at in SKULL:
		skull.append(SweptMesh.ring_z(Vector3(0, at[2] / 2.0 - 0.1, at[0]), Vector2(at[1], at[2] / 2.0 + 0.1), 2.7, 40))
	_add_mesh(SweptMesh.build(skull, skin), self)
	_add_mesh(SweptMesh.build(SweptMesh.along(COILS, _body_size, 130), _scales(level.serpent_color, level, 0.36, 0.5)), self)
	# The eyes sit in round bulges at the sides of the head, with a thin rim.
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 3.0, puzzle.eye_height_tiles, EYES_OUT)
		var radius: float = puzzle.eye_size_tiles * 0.5
		var bulge: Array[PackedVector3Array] = []
		for i in 11:
			var turn := lerpf(-0.45, 0.42, i / 10.0) * PI
			bulge.append(SweptMesh.ring_z(at + Vector3(-side * 0.12, 0.12, -1.2 + sin(turn) * 1.18), Vector2(1.2, 1.4) * cos(turn), 2.0, 28))
		_add_mesh(SweptMesh.build(bulge, skin), self)
		var rim := TorusMesh.new()
		rim.inner_radius = radius * 0.95
		rim.outer_radius = radius * 1.2
		rim.material = _stone(level.serpent_color.darkened(0.12), level, false)
		_add_mesh(rim, self, at - Vector3(0, 0, 0.06)).rotation.x = PI / 2.0
	_upper = Node3D.new()
	_upper.position = HINGE
	add_child(_upper)
	var snout: Array[PackedVector3Array] = []
	for at in SNOUT:
		snout.append(SweptMesh.ring_z(Vector3(0, (at[2] + at[3]) / 2.0, at[0]), Vector2(at[1], (at[2] - at[3]) / 2.0), 2.5, 32))
	_add_mesh(SweptMesh.build(snout, skin), _upper)
	var bone := _stone(Color(0.86, 0.83, 0.74), level, false)
	for side: float in [-1.0, 1.0]:
		var nostril := _add_egg(Vector3(0.1, 0.06, 0.09), Vector3(side * 0.5, -0.2, 1.2), Color(0.05, 0.05, 0.05), level, _upper)
		nostril.rotation = Vector3(0.6, side * 0.5, side * -0.4)
		# One long curved fang on each side, and no other teeth.
		var fang := SweptMesh.along([Vector3(side * 1.2, -0.55, 0.86), Vector3(side * 1.24, -1.05, 1.0), Vector3(side * 1.18, -1.6, 0.86)], func(share: float) -> float: return 0.17 * (1.0 - share * 0.93), 10, 10)
		_add_mesh(SweptMesh.build(fang, bone), _upper)
	# The line of the mouth: a dark gap under the lip.
	var gap: Array[PackedVector3Array] = []
	for at in [[-0.3, 1.98], [0.1, 1.84], [0.6, 1.5], [1.0, 1.12], [1.22, 0.7]]:
		gap.append(SweptMesh.ring_z(Vector3(0, -0.84, at[0]), Vector2(at[1], 0.16), 4.0, 28))
	_add_mesh(SweptMesh.build(gap, _stone(Color(0.05, 0.04, 0.04), level, false)), _upper)
	# The dark inside, which the lower jaw covers while the mouth is closed.
	_add_block(Vector3(MOUTH_WIDE, MOUTH_TALL, 0.02), Vector3(0, MOUTH_TALL / 2.0, 0.9), Color(0.012, 0.012, 0.02), level, false)
	_lower = Node3D.new()
	add_child(_lower)
	var jaw: Array[PackedVector3Array] = []
	for at in [[0.3, 1.7, 1.46], [0.95, 1.62, 1.42], [1.4, 1.3, 1.3], [1.7, 0.95, 1.14], [1.82, 0.55, 0.95]]:
		jaw.append(SweptMesh.ring_z(Vector3(0, at[2] / 2.0, at[0]), Vector2(at[1], at[2] / 2.0), 3.2, 28))
	_add_mesh(SweptMesh.build(jaw, _scales(pale, level, 0.5, 0.0)), _lower)
	_add_tongue(level)


## How thick the body is, from the neck (0) to the tip of the tail (1).
static func _body_size(share: float) -> float:
	return lerpf(0.86, 0.72, share * 2.0) if share < 0.5 else lerpf(0.72, 0.04, pow((share - 0.5) * 2.0, 1.5))


## The forked tongue, a flat red stone on the ground in front of the mouth.
func _add_tongue(level: Resource) -> void:
	var red := _stone(level.serpent_tongue_color, level, true)
	var fork := Vector3(0.12, 0.03, 2.5)
	for line in [[Vector3(0, 0.03, 0.9), Vector3(-0.1, 0.03, 1.7), fork], [fork, Vector3(0.0, 0.03, 2.95), Vector3(-0.42, 0.03, 3.3)], [fork, Vector3(0.36, 0.03, 2.9), Vector3(0.8, 0.03, 3.1)]]:
		var thin: bool = line[0] == fork
		var strip := SweptMesh.along(line, func(share: float) -> float: return 0.17 * (1.0 - share * 0.85) if thin else 0.24 - share * 0.05, 12, 10)
		_add_mesh(SweptMesh.build(strip, red), self).scale.y = 0.45


func _add_mesh(mesh: Mesh, parent: Node3D, at := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
	return node


func _add_egg(half: Vector3, at: Vector3, color: Color, level: Resource, parent: Node3D = self) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 12
	mesh.material = _stone(color, level, half.x > 0.3)
	var node := _add_mesh(mesh, parent, at)
	node.scale = half * 2.0
	return node


static func _scales(color: Color, level: Resource, size: float, pattern: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SCALES
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("scale_size", size)
	material.set_shader_parameter("pattern", pattern)
	material.set_shader_parameter("stone_tiling", level.texture_tiling)
	if ResourceLoader.exists(STONE_TEXTURE):
		material.set_shader_parameter("stone", load(STONE_TEXTURE))
	return material


## The building over the wall tiles `low` to `high`: a high base, and steps that
## draw back from the front and the left. Its other two sides are the map's
## edge, so they stay straight. Only the look; the wall tiles do the blocking.
func add_body(low: Vector2i, high: Vector2i, level: Resource) -> void:
	# A little outside the wall tiles, so their faces never show through.
	var left := low.x - 0.04
	var right := high.x + 1.04
	var back := low.y - 0.04
	var front := high.y + 1.04
	var bottom := 0.0
	var tall: float = level.shrine_body_height
	for i in level.shrine_steps + 1:
		if right - left < 1.0 or front - back < 1.0:
			break
		var size := Vector3(right - left, tall, front - back)
		var middle := Vector3((left + right) / 2.0, bottom + tall / 2.0, (back + front) / 2.0)
		var color: Color = level.wall_color.darkened(0.06 * i)
		_add_block(size, middle - position, color, level)
		# A rim that juts out over the front and the left; the serpent's head covers
		# the lowest one.
		if i > 0:
			_add_block(Vector3(size.x + 0.12, 0.22, size.z + 0.12), middle - position + Vector3(-0.06, tall / 2.0, 0.06), color.lightened(0.08), level)
		bottom += tall
		tall = level.shrine_step_height
		left += level.shrine_step_inset
		front -= level.shrine_step_inset


func _add_block(size: Vector3, at: Vector3, color: Color, level: Resource, textured := true, parent: Node3D = self) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _stone(color, level, textured)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
	return node


static func _stone(color: Color, level: Resource, textured: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if textured and ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * level.texture_tiling
	return material
