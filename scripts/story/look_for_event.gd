extends Node
## Runs a scene's `[look_for <name>]`: Ulun can aim but not walk, the thing
## makes its sound now and then, and `finished` comes once the gold cone has
## rested on it (see look_for.gd). Removes itself afterwards.

const LookFor := preload("res://scripts/story/look_for.gd")

signal finished

var target: Node3D
var ulun: Node3D
var vision: Node3D
var runner: RefCounted

var _logic: RefCounted
var _to_sound := 0.4


func _ready() -> void:
	_logic = LookFor.new(ConfigStore.herd)
	ulun.stop_looking()
	ulun.aim_enabled = true


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		_end()
		return
	var spot: Vector2 = target.ground_position()
	if _logic.turn_to_it:
		ulun.look_toward(target.global_position)
	_to_sound -= delta
	if _to_sound <= 0.0:
		_to_sound = ConfigStore.herd.look_sound_seconds
		target.scrape()
	if _logic.tick(delta, vision.visibility.is_point_visible(spot), runner.skipping):
		_end()


func _end() -> void:
	set_physics_process(false)
	ulun.aim_enabled = false
	# He keeps looking at what he found while they talk about it.
	if is_instance_valid(target):
		ulun.look_toward(target.global_position)
	finished.emit()
	queue_free()
