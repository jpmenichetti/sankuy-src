extends Node3D
## The inside of a house: plank floor, plaster walls with beams, a window and
## a few plain things. Only the two far walls stand tall; the near ones are cut
## low, so the room is open to the camera. The wall tiles themselves block
## walking and sight like any wall (the level builder adds that); this draws
## what is seen, and the furniture that stands in the way.

const WOOD_TEXTURE := "res://assets/textures/wood.png"
const PLASTER_TEXTURE := "res://assets/textures/plaster.png"
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const GROUP := "house_interiors"
## Each kind of furniture and whether it stops Ulun.
const KINDS := {"table": true, "stool": true, "hearth": true, "jars": true, "shelf": false, "rug": false, "window": false}

var config: Resource
var _glass: StandardMaterial3D


static func floor_material(home: Resource) -> StandardMaterial3D:
	return _material(home.floor_color, WOOD_TEXTURE, 0.7)


func setup(grid: RefCounted, furniture: Array, home: Resource, solid_layers: int) -> void:
	name = "HouseInterior"
	config = home
	add_to_group(GROUP)
	_glass = StandardMaterial3D.new()
	_glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glass.albedo_color = Color(0.7, 0.8, 0.9)
	_add_outside(grid)
	_add_walls(grid)
	for entry in furniture:
		_add_furniture(entry["kind"], Vector3(entry["cell"].x + 0.5, 0.0, entry["cell"].y + 0.5), solid_layers)


## The sky seen through the windows.
func set_sky(color: Color) -> void:
	_glass.albedo_color = color


func _add_outside(grid: RefCounted) -> void:
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = config.outside_color
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	_mesh("Outside", plane, Vector3(grid.width / 2.0, -0.05, grid.height / 2.0), dark)


## A thin wall along every side where a floor tile meets a wall tile.
func _add_walls(grid: RefCounted) -> void:
	var plaster := _material(config.plaster_color, PLASTER_TEXTURE, 0.6)
	var stone := _material(config.stone_color, STONE_TEXTURE, 0.8)
	var beam := _material(config.beam_color, WOOD_TEXTURE, 1.0)
	var thick: float = config.wall_thickness_tiles
	for y in grid.height:
		for x in grid.width:
			if grid.tile_at(x, y) == "#":
				continue
			for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]:
				if grid.tile_at(x + step.x, y + step.y) != "#" or grid.tile_at(x, y) == ">":
					continue
				var far := step == Vector2i.UP or step == Vector2i.LEFT
				var tall: float = config.far_wall_tiles if far else config.near_wall_tiles
				var out := (0.5 + thick / 2.0)
				var middle := Vector3(x + 0.5 + step.x * out, 0.0, y + 0.5 + step.y * out)
				var flat := Vector3(1.0, 0.0, thick) if step.x == 0 else Vector3(thick, 0.0, 1.0)
				if not far:
					_box("NearWall", middle + Vector3(0, tall / 2.0, 0), flat + Vector3(0, tall, 0), beam)
					continue
				_box("Base", middle + Vector3(0, 0.15, 0), flat * 1.04 + Vector3(0, 0.3, 0), stone)
				_box("Plaster", middle + Vector3(0, 0.3 + (tall - 0.3) / 2.0, 0), flat + Vector3(0, tall - 0.3, 0), plaster)
				_box("Beam", middle + Vector3(0, tall, 0), flat * 1.1 + Vector3(0, 0.12, 0), beam)
				if (x + y) % 3 == 0:
					var post := Vector3(0.12, tall, thick * 1.25) if step.x == 0 else Vector3(thick * 1.25, tall, 0.12)
					_box("Post", middle + Vector3(0, tall / 2.0, 0), post, beam)


func _add_furniture(kind: String, at: Vector3, solid_layers: int) -> void:
	var wood := _material(config.beam_color.lightened(0.25), WOOD_TEXTURE, 1.0)
	var clay := _material(config.clay_color, "", 1.0)
	match kind:
		"table":
			_box("Table", at + Vector3(0, 0.46, 0), Vector3(0.95, 0.07, 0.8), wood)
			for x: float in [-0.38, 0.38]:
				for z: float in [-0.3, 0.3]:
					_box("Leg", at + Vector3(x, 0.22, z), Vector3(0.08, 0.44, 0.08), wood)
			_round("Bowl", at + Vector3(-0.15, 0.54, 0.05), 0.15, 0.09, 0.09, clay)
			_round("Cup", at + Vector3(0.22, 0.55, -0.12), 0.06, 0.05, 0.12, clay)
		"stool":
			_round("Seat", at + Vector3(0, 0.27, 0), 0.22, 0.22, 0.06, wood)
			for i in 3:
				_box("Leg", at + Vector3(cos(i * TAU / 3.0) * 0.14, 0.12, sin(i * TAU / 3.0) * 0.14), Vector3(0.05, 0.24, 0.05), wood)
		"hearth":
			var stone := _material(config.stone_color, STONE_TEXTURE, 1.2)
			_box("Back", at + Vector3(0, 0.75, -0.38), Vector3(0.96, 1.5, 0.24), stone)
			for x: float in [-0.4, 0.4]:
				_box("Side", at + Vector3(x, 0.35, -0.05), Vector3(0.16, 0.7, 0.6), stone)
			_box("Lintel", at + Vector3(0, 0.76, -0.05), Vector3(1.0, 0.14, 0.64), stone)
			var embers := StandardMaterial3D.new()
			embers.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			embers.albedo_color = config.ember_color
			_round("Embers", at + Vector3(0, 0.05, -0.05), 0.2, 0.26, 0.08, embers)
			var glow := OmniLight3D.new()
			glow.name = "Glow"
			glow.light_color = config.ember_color
			glow.light_energy = config.ember_light
			glow.omni_range = 2.5
			glow.shadow_enabled = false
			glow.position = at + Vector3(0, 0.3, 0.2)
			add_child(glow)
		"jars":
			_round("Jar", at + Vector3(-0.12, 0.24, -0.1), 0.13, 0.17, 0.48, clay)
			_round("Jar", at + Vector3(0.2, 0.16, 0.12), 0.1, 0.13, 0.32, clay)
		"shelf":
			_box("Shelf", at + Vector3(0, 1.05, -0.36), Vector3(0.9, 0.05, 0.26), wood)
			for x: float in [-0.28, 0.0, 0.27]:
				_round("Pot", at + Vector3(x, 1.16, -0.36), 0.07, 0.09, 0.17, clay)
		"rug":
			_box("Rug", at + Vector3(0, 0.012, 0), Vector3(1.7, 0.02, 1.1), _material(config.rug_color, "", 1.0))
			_box("Stripe", at + Vector3(0, 0.024, 0), Vector3(1.7, 0.004, 0.18), _material(config.plaster_color, "", 1.0))
		"window":
			_box("Glass", at + Vector3(0, 1.1, -0.49), Vector3(0.62, 0.6, 0.03), _glass)
			for x: float in [-0.33, 0.0, 0.33]:
				_box("Frame", at + Vector3(x, 1.1, -0.47), Vector3(0.06, 0.7, 0.05), wood)
			for y: float in [0.78, 1.42]:
				_box("Frame", at + Vector3(0, y, -0.47), Vector3(0.76, 0.07, 0.06), wood)
	if KINDS[kind]:
		var body := StaticBody3D.new()
		body.name = "Furniture"
		body.collision_layer = solid_layers
		body.collision_mask = 0
		body.position = at + Vector3(0, 0.3, 0)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.9, 0.6, 0.9)
		shape.shape = box
		body.add_child(shape)
		add_child(body)


func _box(part: String, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_mesh(part, mesh, at, material)


func _round(part: String, at: Vector3, top: float, bottom: float, tall: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = tall
	mesh.radial_segments = 16
	_mesh(part, mesh, at, material)


func _mesh(part: String, mesh: Mesh, at: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = part
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)


static func _material(color: Color, texture_path: String, tiling: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		material.albedo_texture = load(texture_path)
		material.albedo_color = color.lightened(0.15)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * tiling
	return material
