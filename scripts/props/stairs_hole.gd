extends Node3D
## The hole the tremor opens in the field: broken stone edges, torn soil, and
## worn steps going down to a doorway with a faint light. The steps go down
## toward the north (the far side from the camera), so each tread is seen from
## above and the doorway faces the camera.
##
## The level builder leaves the ground out under the hole (its cells draw
## nothing), so this node draws the pit itself. It has no collider: Ulun walks
## down the steps (his picture is lowered by `drop_at`) and out through the
## exit cells on the doorway row.

var rect_min := Vector2i.ZERO
var rect_max := Vector2i.ZERO
var depth := 0.9
var step_count := 6
var _steps: Node3D


## Builds the pit over the cells from `low` to `high` (inclusive).
func setup(low: Vector2i, high: Vector2i, config: Resource) -> void:
	name = "StairsHole"
	add_to_group("stairs_hole")
	rect_min = low
	rect_max = high
	depth = config.hole_depth
	step_count = config.hole_steps
	var width := float(high.x - low.x + 1)
	var length := float(high.y - low.y + 1)
	var x0 := float(low.x)
	var z0 := float(low.y)
	var wall := _material(config.hole_wall_color)
	var tread := _material(config.hole_step_color)
	var soil := _material(config.soil_edge_color)
	# The pit floor and its inner walls (the two the camera can see, plus the others for completeness).
	_box("Bottom", Vector3(x0 + width / 2.0, -depth - 0.05, z0 + length / 2.0), Vector3(width, 0.1, length), wall)
	_box("WestWall", Vector3(x0 - 0.05, -depth / 2.0, z0 + length / 2.0), Vector3(0.1, depth, length), wall)
	_box("EastWall", Vector3(x0 + width + 0.05, -depth / 2.0, z0 + length / 2.0), Vector3(0.1, depth, length), wall)
	_box("NorthWall", Vector3(x0 + width / 2.0, -depth / 2.0, z0 - 0.05), Vector3(width, depth, 0.1), wall)
	_box("SouthWall", Vector3(x0 + width / 2.0, -depth / 2.0, z0 + length + 0.05), Vector3(width, depth, 0.1), wall)
	# The doorway in the north wall: a dark frame with a faint warm light.
	var door_width := minf(width * 0.45, 1.3)
	_box("DoorFrame", Vector3(x0 + width / 2.0, -depth * 0.5, z0 + 0.02), Vector3(door_width + 0.2, depth * 0.9, 0.06), _material(config.hole_wall_color.darkened(0.4)))
	var glow := StandardMaterial3D.new()
	glow.albedo_color = config.hole_light_color * 0.55
	glow.emission_enabled = true
	glow.emission = config.hole_light_color * 0.55
	glow.emission_energy_multiplier = 1.0
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Light seeping from far below: a low slit at the foot of the doorway.
	_box("DoorLight", Vector3(x0 + width / 2.0, -depth + depth * 0.2, z0 + 0.06), Vector3(door_width * 0.8, depth * 0.3, 0.04), glow)
	# Steps: each one lower than the last, going north. Solid from the bottom up
	# so every riser is filled in.
	_steps = Node3D.new()
	_steps.name = "Steps"
	add_child(_steps)
	var run := (length - 0.25) / float(step_count)
	for i in step_count:
		var top := -depth * float(i + 1) / float(step_count + 1)
		var z_front := z0 + length - run * float(i)
		var tread_box := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(width - 0.1, top + depth, run)
		tread_box.mesh = mesh
		tread_box.material_override = tread if i % 2 == 0 else _material(config.hole_step_color.darkened(0.3))
		tread_box.position = Vector3(x0 + width / 2.0, (top - depth) / 2.0 - 0.0, z_front - run / 2.0)
		tread_box.position.y = -depth + mesh.size.y / 2.0
		_steps.add_child(tread_box)
	# Broken edge of the hole: uneven chunks of stone and torn soil around the rim.
	var rng := RandomNumberGenerator.new()
	rng.seed = low.x * 7919 + low.y * 104729
	var rim_points: Array[Vector3] = []
	for k in int(width * 3.0 + 2):
		rim_points.append(Vector3(x0 - 0.1 + rng.randf() * (width + 0.2), 0.0, z0 - 0.1 - rng.randf() * 0.15))
		rim_points.append(Vector3(x0 - 0.1 + rng.randf() * (width + 0.2), 0.0, z0 + length + 0.1 + rng.randf() * 0.15))
	for k in int(length * 3.0 + 2):
		rim_points.append(Vector3(x0 - 0.1 - rng.randf() * 0.15, 0.0, z0 + rng.randf() * length))
		rim_points.append(Vector3(x0 + width + 0.1 + rng.randf() * 0.15, 0.0, z0 + rng.randf() * length))
	var rim := Node3D.new()
	rim.name = "Rim"
	add_child(rim)
	for point in rim_points:
		var size := rng.randf_range(0.12, 0.3)
		var chunk := MeshInstance3D.new()
		var chunk_mesh := BoxMesh.new()
		chunk_mesh.size = Vector3(size, size * rng.randf_range(0.4, 0.9), size * rng.randf_range(0.7, 1.2))
		chunk.mesh = chunk_mesh
		chunk.material_override = soil if rng.randf() < 0.45 else wall
		chunk.position = point + Vector3(0, chunk_mesh.size.y / 2.0, 0)
		chunk.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * PI, rng.randf_range(-0.2, 0.2))
		rim.add_child(chunk)


func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m


func _box(box_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)


## Lets the steps grow up out of the pit over `seconds`, after waiting `after`
## seconds with the pit empty.
func rise(seconds: float, after := 0.0) -> void:
	if seconds <= 0.0 or not is_inside_tree():
		return
	_steps.scale.y = 0.01
	_steps.position.y = -depth
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_steps, "scale:y", 1.0, seconds).set_delay(after).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_steps, "position:y", 0.0, seconds).set_delay(after).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Lumps of soil and broken ground that tumble from the rim into the pit over
## `seconds` and are gone.
func drop_soil(seconds: float, color: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rect_min.x * 193 + rect_min.y * 389
	var material := _material(color)
	for i in 16:
		var size := rng.randf_range(0.14, 0.32)
		var clod := MeshInstance3D.new()
		clod.name = "Clod"
		var mesh := BoxMesh.new()
		mesh.size = Vector3(size, size * 0.7, size * rng.randf_range(0.7, 1.1))
		clod.mesh = mesh
		clod.material_override = material
		var from := Vector3(rng.randf_range(rect_min.x + 0.2, rect_max.x + 0.8), rng.randf_range(0.1, 0.5), rng.randf_range(rect_min.y + 0.2, rect_max.y + 0.8))
		clod.position = from
		clod.rotation = Vector3(rng.randf(), rng.randf() * TAU, rng.randf())
		add_child(clod)
		var wait := rng.randf() * seconds * 0.45
		var tween := clod.create_tween()
		tween.tween_interval(wait)
		tween.tween_property(clod, "position:y", -depth, seconds * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(clod, "rotation:x", clod.rotation.x + 2.5, seconds * 0.55)
		tween.tween_callback(clod.queue_free)


## How far below the ground a picture standing at `point` is: zero outside the
## hole, down to `-depth` at the doorway.
func drop_at(point: Vector3) -> float:
	if point.x < rect_min.x or point.x > rect_max.x + 1 or point.z < rect_min.y or point.z > rect_max.y + 1:
		return 0.0
	var length := float(rect_max.y - rect_min.y + 1)
	var along := clampf((rect_max.y + 1 - point.z) / length, 0.0, 1.0)
	return -depth * along * float(step_count) / float(step_count + 1)
