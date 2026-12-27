extends Node
## Runs the sealed chamber in the open map: the scale clears and with it the
## shrine's water, the pictures fill the screen, and after the memory Ulun is
## outside at dusk.

const Basin := preload("res://scripts/props/scale_basin.gd")
const Water := preload("res://scripts/props/water.gd")
const FullPicture := preload("res://scripts/ui/full_picture.gd")

var game: Node
var basin: Node3D

var _entry := {}


func _ready() -> void:
	game.runner.scene_finished.connect(_on_scene_finished)


func restore(level_root: Node3D) -> void:
	basin = null
	_entry = game.companion.scale_basin
	for node in level_root.get_children():
		if node is Basin:
			basin = node
			if game.story.seen(_entry["scene"]):
				basin.set_clean(1.0)


## Runs while nothing holds the world: a moment after the cone has widened, the
## memory comes.
func tick() -> void:
	if basin == null or not game.story.seen(_entry["scene"]) or game.story.seen(_entry["memory_scene"]):
		return
	game._hold("scale", true)
	var here := basin
	get_tree().create_timer(ConfigStore.pictures.before_memory_seconds, false).timeout.connect(func() -> void:
		if is_instance_valid(here) and basin == here:
			game._hold("scale", false)
			game.runner.play(_entry["memory_scene"]))


## The look is over: the scale is clean, and the water with it.
func clear(done: Callable) -> void:
	basin.set_clean(1.0)
	var from: float = game._water_grey
	game._water_grey = 0.0
	if game.runner.skipping:
		Water.set_grey(game.level_root, 0.0)
		done.call()
		return
	game.play_sound("water_clears")
	create_tween().tween_method(func(grey: float) -> void: Water.set_grey(game.level_root, grey), from, 0.0, ConfigStore.pictures.clear_seconds)
	get_tree().create_timer(ConfigStore.pictures.shine_seconds).timeout.connect(done)


## `[picture vision]` and `[picture memory]`. False when there is no such picture.
func show_picture(kind: String, done: Callable) -> bool:
	var picture := FullPicture.new()
	if not picture.setup(kind, ConfigStore.pictures):
		picture.free()
		return false
	picture.skipped = func() -> bool: return game.runner.skipping
	picture.finished.connect(done)
	var hud: Node = game.get_node("Hud")
	hud.add_child(picture)
	hud.move_child(picture, game._fade.get_index())
	return true


func _on_scene_finished(scene: String) -> void:
	if basin != null and scene == _entry["memory_scene"]:
		game.travel(_entry["to"], _entry["arrive"])
