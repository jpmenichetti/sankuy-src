extends StaticBody3D
## A fallen block of the shrine. Leaning on it slides it one cell along its
## track, and it can be pushed back, so it never gets stuck. It blocks walking
## and sight wherever it stands.

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const GROUP := "push_blocks"

signal moved(index: int)
signal sound(sound_name: String)

var id := ""
var track: Array[Vector2i] = []
## Which cell of the track it is on.
var index := 0
var sliding := false

var _grid: RefCounted
var _config: Resource
var _leaning := 0.0


func setup(block_id: String, cells: Array[Vector2i], start: int, grid: RefCounted, config: Resource, layers: int) -> void:
	name = "PushBlock"
	id = block_id
	track = cells
	_grid = grid
	_config = config
	collision_layer = layers
	collision_mask = 0
	var side: float = config.block_size_tiles
	var tall: float = config.block_height_tiles
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(side, tall, side)
	shape.shape = box
	shape.position.y = tall / 2.0
	add_child(shape)
	_build_look(side, tall)
	add_to_group(GROUP)
	index = start
	_stand_on(start)


## Puts it on a cell of its track at once.
func place(at: int) -> void:
	_grid.occupied.erase(track[index])
	index = clampi(at, 0, track.size() - 1)
	_stand_on(index)


## Ulun stands at `from` and walks in `direction` (both on the ground).
func lean(from: Vector2, direction: Vector2, reach: float, delta: float) -> void:
	var next := next_for(from, direction, reach)
	if sliding or next < 0:
		_leaning = 0.0
		return
	_leaning += delta
	if _leaning >= _config.push_hold_seconds:
		_leaning = 0.0
		_slide(next)


## Which cell of the track that push would move it to, or -1.
func next_for(from: Vector2, direction: Vector2, reach: float) -> int:
	var to := Vector2(position.x, position.z) - from
	var along := Vector2i(signi(roundi(to.x)), 0) if absf(to.x) > absf(to.y) else Vector2i(0, signi(roundi(to.y)))
	if along == Vector2i.ZERO or direction.dot(Vector2(along)) < 0.6:
		return -1
	var far := absf(to.dot(Vector2(along)))
	var aside := absf(to.dot(Vector2(along.y, along.x)))
	if far > _config.block_size_tiles / 2.0 + reach or aside > 0.55:
		return -1
	for step in [-1, 1]:
		var at: int = index + step
		if at >= 0 and at < track.size() and track[at] - track[index] == along:
			return at
	return -1


func _slide(to: int) -> void:
	sliding = true
	_grid.occupied.erase(track[index])
	index = to
	_grid.occupied.append(track[to])
	sound.emit("stone_scrape")
	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", Vector3(track[to].x + 0.5, 0.0, track[to].y + 0.5), _config.push_slide_seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		sliding = false
		moved.emit(index))


func _stand_on(at: int) -> void:
	position = Vector3(track[at].x + 0.5, 0.0, track[at].y + 0.5)
	_grid.occupied.append(track[at])


## Two courses of dressed stone with a broken top, lighter than the wall so it
## reads as something loose.
func _build_look(side: float, tall: float) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.8, 0.8, 0.78)
	material.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * 0.45
	for part in [
		[Vector3(side, tall * 0.5, side), Vector3(0, tall * 0.25, 0), 0.0],
		[Vector3(side * 0.94, tall * 0.4, side * 0.94), Vector3(0.0, tall * 0.7, 0.0), 0.04],
		[Vector3(side * 0.62, tall * 0.14, side * 0.8), Vector3(-side * 0.12, tall * 0.93, 0.02), -0.12],
	]:
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = material
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.position = part[1]
		node.rotation.y = part[2]
		add_child(node)
