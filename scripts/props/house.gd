extends Node3D
## A village house built over a block of wall tiles: a stone base, plaster
## walls with corner beams, a door and windows on the two sides the camera
## sees, and a thatched roof that fades when it hides Ulun. The walls are one
## box for walking and sight, like any wall; the roof has no collider.
##
## Three variations share the footprint rules but differ in roof shape, roof
## height, chimney, window count and colors.

const Fade := preload("res://scripts/props/fadeable.gd")
const Wall := preload("res://scripts/props/ancient_wall.gd")
const Thatch := preload("res://scripts/props/thatch_roof.gd")
const PLASTER_TEXTURE := "res://assets/textures/plaster.png"
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const WOOD_TEXTURE := "res://assets/textures/wood.png"

var rect_min := Vector2i.ZERO
var rect_max := Vector2i.ZERO
var variant := 1


## The roof shape of each variation: gable along x, gable along z, hip.
static func roof_kind(variant_number: int) -> String:
	match variant_number:
		2:
			return "gable_z"
		3:
			return "hip"
		_:
			return "gable_x"


## Where along the south wall the door is, as a share of the width from the middle.
static func door_share(low: Vector2i, variant_number: int) -> float:
	return Wall.rng_for(low, 190 + variant_number).randf_range(-0.12, 0.12)


## The ground just outside the door, in tiles.
static func door_spot(low: Vector2i, high: Vector2i, variant_number: int) -> Vector2:
	var w := float(high.x - low.x + 1)
	return Vector2(low.x + w / 2.0 + door_share(low, variant_number) * w, high.y + 1.4)


## Builds the house over the cells from `low` to `high` (inclusive).
func setup(low: Vector2i, high: Vector2i, variant_number: int, config: Resource, sight_height: float, layers: int) -> void:
	rect_min = low
	rect_max = high
	variant = variant_number
	name = "House"
	var rng := Wall.rng_for(low, 90 + variant_number)
	var w := float(high.x - low.x + 1)
	var d := float(high.y - low.y + 1)
	var center := Vector3(low.x + w / 2.0, 0.0, low.y + d / 2.0)
	var wall_height := maxf(config.house_wall_height, sight_height + 0.1)
	var base := minf(config.house_base_height, wall_height * 0.5)
	var plaster := _material(config.house_plaster_color.lightened(rng.randf_range(-0.04, 0.06)), PLASTER_TEXTURE)
	var stone := _material(config.house_stone_color, STONE_TEXTURE)
	var beam := _material(config.house_beam_color, WOOD_TEXTURE)
	var dark := _material(config.house_window_color, "")

	# One box for walking and for sight.
	var body := StaticBody3D.new()
	body.name = "Walls"
	body.collision_layer = layers
	body.collision_mask = 0
	body.position = center + Vector3(0, wall_height / 2.0, 0)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(w, wall_height, d)
	shape.shape = box
	body.add_child(shape)
	add_child(body)

	_box("Base", center + Vector3(0, base / 2.0, 0), Vector3(w, base, d), stone)
	_box("Plaster", center + Vector3(0, base + (wall_height - base) / 2.0, 0), Vector3(w - 0.08, wall_height - base, d - 0.08), plaster)
	# Corner posts and a beam under the eaves.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box("Post", center + Vector3(sx * (w / 2.0 - 0.03), wall_height / 2.0, sz * (d / 2.0 - 0.03)), Vector3(0.12, wall_height, 0.12), beam)
	_box("BeamSouth", center + Vector3(0, wall_height - 0.06, d / 2.0 - 0.02), Vector3(w, 0.1, 0.08), beam)
	_box("BeamEast", center + Vector3(w / 2.0 - 0.02, wall_height - 0.06, 0), Vector3(0.08, 0.1, d), beam)
	_dress_south(center, w, d, base, wall_height, beam, dark)
	_dress_east(center, w, d, base, wall_height, beam, dark)
	_add_extras(center, w, d, base, wall_height, beam, rng)
	_add_roof(center, w, d, wall_height, config, stone, rng)


## What fills the triangle under each variation's roof.
static func front_kind(variant_number: int) -> String:
	return "planks" if variant_number == 1 else "plaster"


## Small things on the walls, different on each house. None of them block.
func _add_extras(center: Vector3, w: float, d: float, base: float, wall_height: float, wood: Material, rng: RandomNumberGenerator) -> void:
	var south := center.z + d / 2.0
	var door_x := center.x + door_share(rect_min, variant) * w
	match variant:
		2:
			# Shutters folded back beside the front windows.
			for child in get_children():
				if child.name.begins_with("Window") and not child.name.begins_with("WindowSill") and is_equal_approx(child.position.z, south + 0.01):
					for side in [-1.0, 1.0]:
						_box("Shutter", child.position + Vector3(side * 0.29, 0.0, 0.015), Vector3(0.16, 0.42, 0.04), wood)
		3:
			# Split logs stacked against the east wall.
			for row in 3:
				for i in 5 - row:
					var log := CylinderMesh.new()
					log.top_radius = 0.065
					log.bottom_radius = 0.065
					log.height = 0.2
					log.radial_segments = 8
					var node := MeshInstance3D.new()
					node.name = "Woodpile"
					node.mesh = log
					node.material_override = wood
					node.rotation.z = PI / 2.0
					node.position = Vector3(center.x + w / 2.0 + 0.11, 0.07 + row * 0.12, center.z + d * 0.18 + (i + row * 0.5) * 0.14 + rng.randf_range(-0.01, 0.01))
					add_child(node)
		_:
			# A little plank awning over the door, on two braces.
			var top := minf(base + 1.12, wall_height - 0.04)
			var awning := MeshInstance3D.new()
			awning.name = "Awning"
			var board := BoxMesh.new()
			board.size = Vector3(0.95, 0.05, 0.4)
			awning.mesh = board
			awning.material_override = wood
			awning.position = Vector3(door_x, top, south + 0.18)
			awning.rotation.x = 0.35
			add_child(awning)
			for side in [-1.0, 1.0]:
				_box("Brace", Vector3(door_x + side * 0.4, top - 0.14, south + 0.07), Vector3(0.05, 0.22, 0.05), wood)


func _dress_south(center: Vector3, w: float, d: float, base: float, wall_height: float, beam: Material, dark: Material) -> void:
	var z := center.z + d / 2.0 + 0.01
	var door_x := center.x + door_share(rect_min, variant) * w
	_box("Door", Vector3(door_x, base + 0.45, z), Vector3(0.55, 0.9, 0.05), beam.duplicate())
	_box("DoorFrame", Vector3(door_x, base + 0.48, z - 0.005), Vector3(0.7, 1.0, 0.03), dark)
	var windows := 1 + (variant % 3)
	for i in windows:
		var wx := center.x - w / 2.0 + (float(i) + 0.5) * w / float(windows)
		if absf(wx - door_x) < 0.7:
			continue
		_box("Window", Vector3(wx, wall_height - 0.55, z), Vector3(0.4, 0.4, 0.05), dark)
		_box("WindowSill", Vector3(wx, wall_height - 0.78, z + 0.02), Vector3(0.5, 0.05, 0.08), beam)


func _dress_east(center: Vector3, w: float, d: float, base: float, wall_height: float, beam: Material, dark: Material) -> void:
	var x := center.x + w / 2.0 + 0.01
	var windows := maxi(int(d) - 1, 1)
	for i in windows:
		var wz := center.z - d / 2.0 + (float(i) + 0.5) * d / float(windows)
		_box("Window", Vector3(x, wall_height - 0.55, wz), Vector3(0.05, 0.4, 0.4), dark)
		_box("WindowSill", Vector3(x + 0.02, wall_height - 0.78, wz), Vector3(0.08, 0.05, 0.5), beam)


func _add_roof(center: Vector3, w: float, d: float, wall_height: float, config: Resource, stone: Material, rng: RandomNumberGenerator) -> void:
	var overhang: float = config.house_roof_overhang
	var rise: float = config.house_roof_height * (1.0 + 0.25 * float(variant - 1) * (1.0 if variant == 2 else 0.0)) * rng.randf_range(0.92, 1.08)
	var roof := Node3D.new()
	roof.name = "Roof"
	roof.position = Vector3(center.x, wall_height - 0.04, center.z)
	add_child(roof)
	var kind := roof_kind(variant)
	var sx := w + overhang * 2.0
	var sz := d + overhang * 2.0
	var front := front_kind(variant)
	match kind:
		"hip":
			Thatch.build_hip(roof, Vector2(sx, sz), overhang, rise, door_share(rect_min, variant) * w, config, rng, front)
		"gable_z":
			# The same roof turned, so its ridge runs along z.
			var turned := Node3D.new()
			turned.rotation.y = PI / 2.0
			roof.add_child(turned)
			Thatch.build(turned, Vector2(sz, sx), overhang, rise, config, rng, front)
		_:
			Thatch.build(roof, Vector2(sx, sz), overhang, rise, config, rng, front)
	if variant == 2:
		var chimney := MeshInstance3D.new()
		chimney.name = "Chimney"
		var chimney_mesh := BoxMesh.new()
		chimney_mesh.size = Vector3(0.3, rise + 0.35, 0.3)
		chimney.mesh = chimney_mesh
		chimney.material_override = stone
		chimney.position = Vector3(w * 0.28, (rise + 0.35) / 2.0 - 0.1, -d * 0.2)
		roof.add_child(chimney)
	if config.house_roofs_fade:
		Fade.register(roof, AABB(Vector3(center.x - sx / 2.0, wall_height - 0.04, center.z - sz / 2.0), Vector3(sx, rise + 0.4, sz)))


func _material(color: Color, texture_path: String) -> StandardMaterial3D:
	return Thatch.textured_material(color, texture_path, 0.7, 0.5)


func _box(box_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)
