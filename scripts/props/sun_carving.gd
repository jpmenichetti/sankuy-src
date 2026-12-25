extends Node3D
## A sun carving on a wall. The block is a wall (blocks walking and sight) and
## its face toward the floor shows a faint sun disc. Resting the gold cone on
## it opens the sealed walls it is linked to (see CarvingTimer and the game).

signal lit

const CarvingTimer := preload("res://scripts/props/carving_timer.gd")

var cell := Vector2i.ZERO
## The direction its face looks, on the ground (the side that touches floor).
var face := Vector2.DOWN
## Sealed walls this carving opens.
var walls: Array = []
## The scene played when it opens, or "".
var scene := ""
var timer: RefCounted = CarvingTimer.new(0.5)
var is_lit := false
var _disc: MeshInstance3D
var _material: StandardMaterial3D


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
	_build_disc(height)


## Where a ray must reach to see the carving: a little way in front of its face.
func sight_point() -> Vector2:
	var center := Vector2(position.x, position.z)
	return center + face * 0.62


## Glows from now on and tells whoever listens.
func light_up(color: Color, strength: float) -> void:
	if is_lit:
		return
	is_lit = true
	_material.albedo_color = color
	_material.emission_enabled = true
	_material.emission = color
	_material.emission_energy_multiplier = strength
	lit.emit()


func _build_disc(height: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.28
	mesh.bottom_radius = 0.28
	mesh.height = 0.02
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.55, 0.5, 0.42)
	mesh.material = _material
	_disc = MeshInstance3D.new()
	_disc.name = "Disc"
	_disc.mesh = mesh
	# A flat cylinder stands on its end against the wall face.
	_disc.position = Vector3(face.x * 0.51, height * 0.55, face.y * 0.51)
	_disc.rotation = Vector3(PI / 2.0, atan2(face.x, face.y), 0.0)
	add_child(_disc)
