extends Node
## Runs the stone guardian's room in the open map: the guardian gets up when
## Ulun comes near, kneels again when he falls or leaves, gives a hint to a
## player who is stuck, and goes back to its seal once it is healed.

const Guardian := preload("res://scripts/enemies/guardian.gd")
const Grid := preload("res://scripts/level/level_grid.gd")

var game: Node
var guardian: CharacterBody3D

var _entry := {}
## Counts up while the healed guardian walks home; negative otherwise.
var _homeward := -1.0
var _home_done := Callable()
## Called once it has finished getting up or going down.
var _moved_done := Callable()


func _ready() -> void:
	game.room_restarted.connect(reset)


## The flag that remembers it was healed.
func healed_flag() -> String:
	return game.healed_flag("guardian")


func restore(level_root: Node3D) -> void:
	guardian = null
	_homeward = -1.0
	_moved_done = Callable()
	_entry = game.companion.guardian
	if _entry.is_empty():
		return
	guardian = Guardian.new()
	guardian.ulun = game.ulun
	guardian.world = game.world
	guardian.vision = game.vision
	var low := Vector2(_entry["min"])
	var high := Vector2(_entry["max"] + Vector2i.ONE)
	var space: float = ConfigStore.guardian.body_radius
	guardian.setup(Grid.world_position(_entry["cell"]), _out_of_the_wall(), Rect2(low, high - low).grow(-space))
	guardian.healed.connect(_on_healed)
	guardian.shook.connect(func() -> void:
		game.camera.shake(ConfigStore.guardian.step_shake_seconds, ConfigStore.guardian.step_shake_tiles))
	guardian.trod.connect(func() -> void:
		game.camera.shake(ConfigStore.guardian.walk_shake_seconds, ConfigStore.guardian.walk_shake_tiles))
	level_root.add_child(guardian)
	if game.story.has(healed_flag()):
		guardian.rest_healed(Grid.world_position(_entry["home"]), _out_of_the_wall())
	else:
		guardian.kneel(true)


## Back on its knees, as if nobody had come.
func reset() -> void:
	if guardian != null and not game.story.has(healed_flag()):
		guardian.start_over(Grid.world_position(_entry["cell"]), _out_of_the_wall())


## Its own piece of music while it fights, else "".
func music() -> String:
	if guardian == null or not guardian.brain.is_fighting():
		return ""
	return _entry.get("music", "")


## The guardian while one of its scenes plays, so the bubble stays off it.
func shown_in(scene: String) -> Node3D:
	return guardian if guardian != null and scene in [_entry["wakes_scene"], _entry["falls_scene"]] else null


## Runs while nothing holds the world.
func tick() -> void:
	if guardian == null:
		return
	var story: RefCounted = game.story
	if story.has(healed_flag()):
		if not story.seen(_entry["falls_scene"]):
			game.runner.play(_entry["falls_scene"])
		return
	var at: Vector2 = game.ulun.ground_position()
	var inside := Rect2i(_entry["min"], _entry["max"] - _entry["min"] + Vector2i.ONE).has_point(Vector2i(at.floor()))
	var brain: RefCounted = guardian.brain
	if not brain.is_fighting():
		if inside and at.distance_to(guardian.ground_position()) <= ConfigStore.guardian.wake_tiles:
			if story.seen(_entry["wakes_scene"]):
				guardian.wake()
			elif game.runner.play(_entry["wakes_scene"]):
				game.ulun.look_toward(guardian.global_position)
	elif not inside:
		reset()
	elif not story.seen(_entry["hint_scene"]) and (brain.glances >= ConfigStore.guardian.hint_after_glances or brain.since_strike >= ConfigStore.guardian.hint_after_seconds):
		if game.runner.play(_entry["hint_scene"]):
			game.ulun.look_toward(guardian.global_position)


## `[guardian rise]` gets it up and turns it to the sword; `[guardian home]`
## sends it back to the seal, where it kneels and holds out its hand.
func act(what: String, done: Callable) -> void:
	if guardian == null:
		done.call()
		return
	if what == "rise":
		guardian.visuals.stand_up()
		guardian.turning_to = game.ulun
		_moved_done = done
		return
	_home_done = done
	_homeward = 0.0
	guardian.walk_to(Vector2(_entry["home"]) + Vector2(0.5, 0.5))
	var spots: Array[Vector3] = [Grid.world_position(_entry["watch"])]
	game.ulun.walk_along(spots)


func _physics_process(delta: float) -> void:
	_finish_moving()
	if _homeward < 0.0 or guardian == null:
		return
	_homeward += delta
	if game.runner.skipping:
		_arrive()
	elif guardian.walking_to == null and not game.ulun.is_walking():
		_arrive()
	elif _homeward >= ConfigStore.guardian.home_seconds:
		# Too far to watch: put both of them there in the dark.
		_homeward = -1.0
		var tween := create_tween()
		tween.tween_property(game._fade, "color:a", 1.0, ConfigStore.level.map_fade_seconds)
		tween.tween_callback(_arrive)
		tween.tween_property(game._fade, "color:a", 0.0, ConfigStore.level.map_fade_seconds)


func _arrive() -> void:
	_homeward = -1.0
	game.ulun.finish_walk()
	guardian.rest_healed(Grid.world_position(_entry["home"]), _out_of_the_wall(), false)
	game.ulun.look_toward(guardian.global_position)
	_moved_done = _home_done


## Lets the scene go on once it stands, or kneels.
func _finish_moving() -> void:
	if guardian == null or not _moved_done.is_valid():
		return
	if game.runner.skipping:
		guardian.visuals.settle()
	if guardian.visuals.is_moving():
		return
	var done := _moved_done
	_moved_done = Callable()
	done.call()


## The last strike: everybody stands still while the grey burns off.
func _on_healed() -> void:
	game.story.set_flag(healed_flag())
	game._hold("guardian", true)
	var here := guardian
	get_tree().create_timer(ConfigStore.guardian.healed_pause_seconds, false).timeout.connect(func() -> void:
		if is_instance_valid(here) and guardian == here:
			game._hold("guardian", false))


## It kneels with its back to the seal.
func _out_of_the_wall() -> Vector2:
	return Vector2.RIGHT
