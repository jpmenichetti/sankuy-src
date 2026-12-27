extends Node
## Runs the herds of the open map: gives each deer its place in its herd
## (herd.gd decides who may act), tells them where Ulun and his cone are, and
## puts a healed deer that got stuck where it should be once nobody sees it.

const Herd := preload("res://scripts/enemies/herd.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")

## A herd, all healed, has run off. `entry` is its entry in the companion file.
signal herd_left(entry: Dictionary)

var world: RefCounted
var ulun: Node3D
var vision: Node3D
## Each {logic, deer: Array, entry}.
var herds: Array[Dictionary] = []


func clear() -> void:
	herds.clear()


## Starts the herd described by `entry` with `deer`, in fighting order.
## `healed` says for each whether it was healed before.
func start(entry: Dictionary, deer: Array, healed: Array) -> void:
	var logic := Herd.new(ConfigStore.herd)
	for list in ["wait", "gather"]:
		var spots: Array[Vector2] = []
		for cell in entry[list]:
			spots.append(_spot(cell))
		logic.set(list + "_spots", spots)
	logic.leave_spot = _spot(entry["leave"])
	for i in deer.size():
		logic.add(deer[i].brain, healed[i])
		if healed[i]:
			deer[i].show_healed()
		deer[i].crashed.connect(logic.crashed)
	var herd := {"logic": logic, "deer": deer, "entry": entry}
	# Bound to the entry, not the herd: a herd holding itself is never freed.
	logic.left.connect(_on_left.bind(entry))
	herds.append(herd)


static func _spot(cell: Vector2i) -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)


func _physics_process(delta: float) -> void:
	for herd in herds.duplicate():
		var logic: RefCounted = herd["logic"]
		logic.prey = ulun.ground_position()
		for deer in herd["deer"]:
			var brain: RefCounted = deer.brain
			brain.prey = logic.prey
			brain.prey_look = ulun.look.direction
			brain.cone_range = vision.visibility.range_tiles
			brain.cone_half_angle = deg_to_rad(vision.cone_angle() / 2.0)
			var overdue: Variant = brain.overdue_spot()
			if overdue == null:
				continue
			if deer.visuals.reveal_state != EnemyReveal.SHOWN or _off_screen(deer):
				deer.global_position = Vector3(overdue.x, 0.0, overdue.y)
				deer.reset_physics_interpolation()
				brain.placed()
			else:
				brain.go_to(overdue, ConfigStore.herd.leave_speed)
		# The fight waits with the rest of the world; healed deer don't.
		if world == null or not world.is_held() or logic.phase != Herd.Phase.FIGHT:
			logic.tick(delta)


func _off_screen(deer: Node3D) -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera == null or not get_viewport().get_visible_rect().has_point(camera.unproject_position(deer.global_position))


func _on_left(entry: Dictionary) -> void:
	for i in range(herds.size() - 1, -1, -1):
		if herds[i]["entry"]["id"] != entry["id"]:
			continue
		for deer in herds[i]["deer"]:
			deer.set_reveal(EnemyReveal.HIDDEN)
			get_tree().create_timer(1.0).timeout.connect(deer.queue_free)
		herds.remove_at(i)
	herd_left.emit(entry)
