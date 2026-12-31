extends Node3D
## A sun carving on a wall. The block is a wall (blocks walking and sight) and
## its face toward the floor shows a round stone medallion with a sun and a
## closed eye. While the gold cone rests on it the rays fill with gold from the
## middle; when it opens, the eye opens and glows. The pale cone does nothing.
## Resting the gold cone on it opens the sealed walls it is linked to (see
## CarvingTimer and the game).

signal lit

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const CarvingTimer := preload("res://scripts/props/carving_timer.gd")
const SHADER := preload("res://scripts/props/sun_carving.gdshader")
const CLOSED_ART := "res://assets/ui/sun_carving_closed.png"
const OPEN_ART := "res://assets/ui/sun_carving_open.png"

var cell := Vector2i.ZERO
## The direction its face looks, on the ground (the side that touches floor).
var face := Vector2.DOWN
## Sealed walls this carving opens.
var walls: Array = []
## The scene played when it opens, or "".
var scene := ""
var timer: RefCounted = CarvingTimer.new(0.5)
var is_lit := false
## The door this carving is an eye of (see linked_carvings.gd), or "" for one
## that opens its walls by itself.
var link := ""
## Story flags without which no light wakes it.
var needs: Array[String] = []
## How much of the medallion's rays are gold (0 to 1), and how open its eye is.
var fill := 0.0
var eye_open := 0.0
var eye_open_seconds := 0.3
var _picture: MeshInstance3D
var _material: ShaderMaterial


## Builds the wall block and the disc. `face_direction` is the floor side.
func setup(at: Vector2i, face_direction: Vector2, height: float, layers: int, stone: Material, rest_seconds: float) -> void:
	cell = at
	name = "SunCarving"
	face = face_direction
	timer = CarvingTimer.new(rest_seconds)
	position = Vector3(at.x + 0.5, 0.0, at.y + 0.5)
	var body := StaticBody3D.new()
	body.name = "Wall"
	body.collision_layer = layers
	body.collision_mask = 0
	body.position.y = height / 2.0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, height, 1.0)
	shape.shape = box
	body.add_child(shape)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.0, height, 1.0)
	mesh.material = stone
	var block := MeshInstance3D.new()
	block.mesh = mesh
	body.add_child(block)
	add_child(body)
	_build_picture(height)
	add_to_group(DarkPictures.GROUP)


## Where a ray must reach to see the carving: a little way in front of its face.
func sight_point() -> Vector2:
	var center := Vector2(position.x, position.z)
	return center + face * 0.62


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func light_points() -> Array:
	return [sight_point()]


## In the dark the stone goes with the wall; an opened eye keeps a faint gold.
func show_light(amount: float) -> void:
	_material.set_shader_parameter("shade", amount)


func brightness() -> float:
	var shade: Variant = _material.get_shader_parameter("shade")
	return 1.0 if shade == null else shade


## Shows how long the gold cone has rested: `rested` of `rest_seconds`.
func show_progress(rested: float, rest_seconds: float) -> void:
	if is_lit:
		return
	fill = clampf(rested / maxf(rest_seconds, 0.001), 0.0, 1.0)
	_material.set_shader_parameter("fill", fill)


## Glows from now on and tells whoever listens. `quietly` (a rebuilt map
## restoring an opened carving) shows the open eye at once.
func light_up(color: Color, strength: float, quietly := false) -> void:
	if is_lit:
		return
	is_lit = true
	fill = 1.0
	_material.set_shader_parameter("gold", color)
	_material.set_shader_parameter("glow", strength)
	_material.set_shader_parameter("fill", 1.0)
	if quietly or eye_open_seconds <= 0.0 or not is_inside_tree():
		_set_eye(1.0)
	else:
		var tween := create_tween()
		tween.tween_method(_set_eye, 0.0, 1.0, eye_open_seconds)
	lit.emit()


## Closes the eye again and takes the gold away.
func shut() -> void:
	if not is_lit:
		return
	is_lit = false
	fill = 0.0
	_material.set_shader_parameter("fill", 0.0)
	if eye_open_seconds <= 0.0 or not is_inside_tree():
		_set_eye(0.0)
	else:
		create_tween().tween_method(_set_eye, 1.0, 0.0, eye_open_seconds)


## Hangs the medallion `height` tiles up, `size` tiles wide and `out` tiles in
## front of the wall's middle.
func mount(height: float, size: float, out: float) -> void:
	_picture.position = Vector3(face.x * out, height, face.y * out)
	(_picture.mesh as QuadMesh).size = Vector2.ONE * size


## For a carving that something else carries: takes its own wall block away.
func hang_on(height: float, size: float, out: float) -> void:
	get_node("Wall").free()
	mount(height, size, out)


func _set_eye(value: float) -> void:
	eye_open = value
	_material.set_shader_parameter("eye_open", value)


func _build_picture(height: float) -> void:
	var size: float = ConfigStore.vision.carving_size_tiles
	eye_open_seconds = ConfigStore.vision.carving_eye_seconds
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * size
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	var has_art := ResourceLoader.exists(CLOSED_ART) and ResourceLoader.exists(OPEN_ART)
	_material.set_shader_parameter("has_art", has_art)
	if has_art:
		_material.set_shader_parameter("closed_tex", load(CLOSED_ART))
		_material.set_shader_parameter("open_tex", load(OPEN_ART))
	_material.set_shader_parameter("eye_keep", ConfigStore.vision.dark_picture_eye_glow)
	_material.set_shader_parameter("dim", ConfigStore.vision.dark_picture_dim)
	mesh.material = _material
	_picture = MeshInstance3D.new()
	_picture.name = "Picture"
	_picture.mesh = mesh
	_picture.position = Vector3(face.x * 0.53, height * 0.55, face.y * 0.53)
	# A quad faces +Z; turn it to look along the face direction.
	_picture.rotation = Vector3(0.0, atan2(face.x, face.y), 0.0)
	add_child(_picture)
