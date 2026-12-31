extends Node
## Runs the sealed chamber in the open map: the scale clears and with it the
## shrine's water and the valley is seen; Ulun walks to the basin and the scale
## floats to his hand; then the memory comes, and after it he is outside at
## dusk. Each step starts from the flags the ones before it left, so skipping a
## scene changes nothing.

const Basin := preload("res://scripts/props/scale_basin.gd")
const Water := preload("res://scripts/props/water.gd")
const FullPicture := preload("res://scripts/ui/full_picture.gd")

## Ulun carries the first scale.
const TAKEN := "took:siltikalun:scale"

var game: Node
var basin: Node3D

var _entry := {}
## Counts up while he walks to the basin; negative otherwise.
var _walking := -1.0


func _ready() -> void:
	game.runner.scene_finished.connect(_on_scene_finished)


func restore(level_root: Node3D) -> void:
	basin = null
	_walking = -1.0
	_entry = game.companion.scale_basin
	for node in level_root.get_children():
		if node is Basin:
			basin = node
			if game.story.has(TAKEN):
				basin.set_taken()
			elif game.story.seen(_entry["scene"]):
				basin.set_clean(1.0)


## Runs while nothing holds the world.
func tick() -> void:
	var story: RefCounted = game.story
	if basin == null or not story.seen(_entry["scene"]) or story.seen(_entry["memory_scene"]):
		return
	if not story.has(TAKEN):
		_walk_to_the_basin()
	elif not story.seen(_entry["taken_scene"]):
		game.runner.play(_entry["taken_scene"])
	else:
		_after(ConfigStore.pictures.before_memory_seconds, func() -> void:
			game.runner.play(_entry["memory_scene"]))


func _walk_to_the_basin() -> void:
	var from: Vector2 = basin.ground_position()
	var at: Vector2 = game.ulun.ground_position()
	if at.distance_to(from) > ConfigStore.pictures.take_near_tiles:
		return
	game._hold("scale", true)
	_walking = 0.0
	# Beside it where the floor is dry (the water runs out to one side), on the
	# side he comes from.
	var reach: float = ConfigStore.pictures.take_tiles
	var spot := from + Vector2.UP * reach
	for side: Vector2 in [Vector2.DOWN, Vector2.LEFT]:
		if at.distance_to(from + side * reach) < at.distance_to(spot):
			spot = from + side * reach
	var spots: Array[Vector3] = [Vector3(spot.x, 0.0, spot.y)]
	game.ulun.walk_along(spots)


func _physics_process(delta: float) -> void:
	if _walking < 0.0 or basin == null:
		return
	_walking += delta
	if _walking >= ConfigStore.pictures.take_walk_seconds:
		game.ulun.finish_walk()
	if game.ulun.is_walking():
		return
	_walking = -1.0
	game.ulun.look_toward(basin.global_position)
	game.play_sound("heart_chime")
	basin.float_to(game.ulun, _take)


## The scale is in his hand: the cone widens, and he sees it before going on.
func _take() -> void:
	basin.set_taken()
	game.story.set_flag(TAKEN)
	_after(ConfigStore.vision.cone_widen_seconds)


## Holds the world for `seconds`, then lets it go and calls `then`, unless the
## map has changed meanwhile.
func _after(seconds: float, then := Callable()) -> void:
	game._hold("scale", true)
	var here := basin
	get_tree().create_timer(seconds, false).timeout.connect(func() -> void:
		if is_instance_valid(here) and basin == here:
			game._hold("scale", false)
			if then.is_valid():
				then.call())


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
	picture.finished.connect(func() -> void:
		game.music.end_cue("cue_" + kind)
		done.call())
	game._scene_cue("cue_" + kind)
	picture.phase_started.connect(func(phase: String) -> void:
		# The laughter comes with the picture.
		if kind == "memory" and phase == "focus":
			game.play_sound("laughter"))
	picture.origin = _on_screen(basin.global_position + Vector3.UP if kind == "vision" and basin != null else game.ulun.held_sword.global_position)
	var hud: Node = game.get_node("Hud")
	hud.add_child(picture)
	hud.move_child(picture, game._fade.get_index())
	return true


## A point of the world as shares of the screen.
func _on_screen(point: Vector3) -> Vector2:
	var size: Vector2 = game.get_viewport().get_visible_rect().size
	return (game.camera.unproject_position(point) / size).clamp(Vector2.ZERO, Vector2.ONE)


func _on_scene_finished(scene: String) -> void:
	if basin != null and scene == _entry["memory_scene"]:
		game.travel(_entry["to"], _entry["arrive"])
