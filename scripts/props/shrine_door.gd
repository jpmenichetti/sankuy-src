extends StaticBody3D
## The shrine's door: the face of a stone serpent in front of the wall tiles it
## covers, facing down on the map (toward the camera). Its eyes are two sun
## carvings to the left and right, and its closed jaws are the door: `open`
## parts them. Behind it, `add_body` puts the stepped stone building.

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


## Parts the jaws over `seconds`; only then can he walk in.
func open(seconds: float) -> void:
	if is_open:
		return
	is_open = true
	var up := MOUTH_TALL * 0.42
	var down := MOUTH_TALL * 0.6
	if seconds <= 0.0 or not is_inside_tree():
		_upper.position.y += up
		_lower.position.y -= down
		collision_layer = 0
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(_upper, "position:y", _upper.position.y + up, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_lower, "position:y", _lower.position.y - down, seconds).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(func() -> void: collision_layer = 0)


## The head: half an egg set into the wall, covered in scales. `HEAD` is its
## half width, half height and half depth, `HEAD_Y` the height of its middle.
const HEAD := Vector3(4.1, 2.75, 1.0)
const HEAD_Y := 0.95


## How far the head juts out at a spot of the face, or a negative number outside it.
static func _bulge(x: float, y: float) -> float:
	var left := 1.0 - pow(x / HEAD.x, 2.0) - pow((y - HEAD_Y) / HEAD.y, 2.0)
	return sqrt(left) * HEAD.z if left > 0.0 else -1.0


func _build_face(level: Resource) -> void:
	var skin: Color = level.serpent_color
	var pale: Color = skin.lightened(0.22)
	var dark: Color = skin.darkened(0.55)
	_add_egg(HEAD, Vector3(0, HEAD_Y, 0), skin.darkened(0.3), level)
	_add_scales(skin, level)
	for side: float in [-1.0, 1.0]:
		_add_ring(Vector3(side * 3.0, ConfigStore.puzzle.eye_height_tiles, EYES_OUT - 0.1), ConfigStore.puzzle.eye_size_tiles * 0.5, pale, dark, level)
		var brow := _add_egg(Vector3(1.15, 0.24, 0.42), Vector3(side * 2.75, ConfigStore.puzzle.eye_height_tiles + 0.82, 0.7), pale, level)
		brow.rotation.z = side * 0.3
		# Cheeks: the corners of the mouth.
		_add_egg(Vector3(0.3, MOUTH_TALL * 0.62, 0.34), Vector3(side * (MOUTH_WIDE / 2.0 + 0.12), MOUTH_TALL * 0.5, FACE), pale, level)
	# The snout juts out over the mouth, with two nostrils.
	_add_egg(Vector3(MOUTH_WIDE * 0.62, 0.42, 0.95), Vector3(0, MOUTH_TALL + 0.24, FACE - 0.05), pale, level)
	_add_egg(Vector3(0.75, 0.3, 0.8), Vector3(0, MOUTH_TALL + 0.56, FACE - 0.1), pale.lightened(0.08), level)
	for side: float in [-1.0, 1.0]:
		var nostril := _add_egg(Vector3(0.17, 0.1, 0.1), Vector3(side * 0.55, MOUTH_TALL + 0.42, FACE + 0.72), dark.darkened(0.6), level)
		nostril.rotation.z = side * -0.35
	# The dark inside, which the jaws cover.
	_add_block(Vector3(MOUTH_WIDE, MOUTH_TALL, 0.02), Vector3(0, MOUTH_TALL / 2.0, FACE + 0.02), Color(0.012, 0.012, 0.02), level, false)
	_upper = _add_jaw(MOUTH_TALL * 0.74, MOUTH_TALL * 0.52, -1.0, level)
	_lower = _add_jaw(MOUTH_TALL * 0.24, MOUTH_TALL * 0.48, 1.0, level)


## Overlapping scales over the forehead and between the eyes, in two tones.
func _add_scales(skin: Color, level: Resource) -> void:
	var gap := 0.46
	var row := 0
	var y := HEAD_Y + HEAD.y - 0.2
	while y > MOUTH_TALL + 0.3:
		for i in range(-10, 11):
			var x := (i + 0.5 * (row % 2)) * gap
			var out := _bulge(x, y)
			var by_eye := Vector2(absf(x) - 3.0, y - ConfigStore.puzzle.eye_height_tiles).length() < ConfigStore.puzzle.eye_size_tiles * 0.62
			if out <= 0.12 or by_eye:
				continue
			var tone: Color = [skin, skin.lightened(0.1), skin.darkened(0.1)][posmod(i * 2 + row, 3)]
			var plate := _add_egg(Vector3(gap * 0.52, gap * 0.6, 0.09), Vector3(x, y, out + 0.01), tone, level)
			plate.rotation = Vector3(-(y - HEAD_Y) / HEAD.y * 0.7, x / HEAD.x * 0.8, 0.0)
		y -= gap * 0.62
		row += 1


## Half of the closed mouth: a slab with a row of teeth along the seam. Teeth
## point along `way` (1 up, -1 down).
func _add_jaw(middle: float, tall: float, way: float, level: Resource) -> Node3D:
	var jaw := Node3D.new()
	jaw.position = Vector3(0, middle, FACE)
	add_child(jaw)
	_add_block(Vector3(MOUTH_WIDE, tall, 0.12), Vector3(0, 0, 0.09 + 0.02 * way), level.serpent_color.darkened(0.12 if way < 0.0 else 0.22), level, false, jaw)
	var teeth := 6 if way < 0.0 else 5
	for i in teeth:
		var fang := i == 0 or i == teeth - 1
		var tooth := PrismMesh.new()
		tooth.size = Vector3(0.36, 0.55 if fang and way < 0.0 else 0.3, 0.12)
		tooth.material = _stone(Color(0.86, 0.84, 0.76), level, false)
		var node := MeshInstance3D.new()
		node.mesh = tooth
		node.position = Vector3((i - (teeth - 1) / 2.0) * 0.5, (tall / 2.0 + tooth.size.y * 0.2) * way, 0.2)
		node.rotation.z = 0.0 if way > 0.0 else PI
		jaw.add_child(node)
	return jaw


## A thick lid around an eye, over a dark hollow.
func _add_ring(at: Vector3, radius: float, color: Color, hollow: Color, level: Resource) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = radius * 0.96
	ring.outer_radius = radius * 1.3
	ring.material = _stone(color, level, false)
	var disc := CylinderMesh.new()
	disc.top_radius = radius * 1.1
	disc.bottom_radius = radius * 1.1
	disc.height = 0.3
	disc.material = _stone(hollow, level, false)
	for part in [[ring, Vector3.ZERO], [disc, Vector3(0, 0, -0.12)]]:
		var node := MeshInstance3D.new()
		node.mesh = part[0]
		node.position = at + part[1]
		node.rotation.x = PI / 2.0
		add_child(node)


func _add_egg(half: Vector3, at: Vector3, color: Color, level: Resource) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 32 if half.x > 0.5 else 8
	mesh.rings = 16 if half.x > 0.5 else 4
	mesh.material = _stone(color, level, false)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.scale = half * 2.0
	add_child(node)
	return node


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
