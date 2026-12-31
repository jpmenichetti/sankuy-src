extends Node
## The last image of the chapter, in Ulun's house at night. Runs the scene's
## `[night lean]`, `[night lie_down]`, `[night get_up]`, `[night turn]` and
## `[night sleep]`: he leans the sword by the door, lies down in its light, gets
## up again, turns its eye to the wall and goes back to sleep. After the scene
## the picture goes black and the game starts again.
## Times are in config/home.tres.

const LeaningSword := preload("res://scripts/props/leaning_sword.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const Grid := preload("res://scripts/level/level_grid.gd")

var game: Node
## Starts the game from the beginning. The story lives in the game scene, so
## loading that again forgets all of it. Tests put their own step here.
var start_again: Callable = func() -> void: get_tree().reload_current_scene()
var sword: Node3D
## True from the end of the scene until the game starts again.
var is_ending := false

var _entry := {}
var _bed: Node3D
var _fade: Tween
## What is happening now, one after another: {seconds, step (gets a share from
## 0 to 1), walk (spots)}.
var _steps: Array[Dictionary] = []
var _time := 0.0
var _done: Callable


func _ready() -> void:
	game.runner.scene_finished.connect(_on_scene_finished)


func restore(level_root: Node3D) -> void:
	_entry = game.companion.night
	_bed = null
	for node in level_root.get_children():
		if node is RestingPlace and node.kind == "bed":
			_bed = node


## Drops everything: another map is opening.
func reset() -> void:
	_steps.clear()
	_done = Callable()
	if _fade != null:
		_fade.kill()
		_fade = null
		game._fade.color.a = 0.0
	is_ending = false
	if is_instance_valid(sword):
		sword.free()
	sword = null
	game.vision.target = game.ulun
	game.vision.width_share = 1.0
	game.ulun.hands_empty = false
	game.ulun.lying = false


## Runs one part of the scene. `done` comes when it is over, at once when the
## player skips.
func act(part: String, done: Callable) -> bool:
	if _entry.is_empty() or _bed == null:
		return false
	var home: Resource = ConfigStore.home
	match part:
		"lean":
			_walk([_entry["stand"]])
			_do(0.0, func(_share: float) -> void: _lean())
			_do(home.lean_seconds, func(share: float) -> void: sword.turn(smoothstep(0.0, 1.0, share)))
		"lie_down":
			_walk([_entry["bedside"]])
			_do(0.0, func(_share: float) -> void: _set_lying(true))
			_do(home.lie_down_seconds, Callable())
			_do(home.pause_seconds, Callable())
		"get_up":
			_do(0.0, func(_share: float) -> void: _set_lying(false))
			_walk([_entry["stand"]])
		"turn":
			_do(0.0, func(_share: float) -> void:
				if sword == null:
					_lean()
				game.ulun.look_toward(sword.global_position)
				sword.aim(sword.direction, Vector2.DOWN))
			_do(home.turn_seconds, func(share: float) -> void:
				sword.turn(smoothstep(0.0, 1.0, share), true)
				game.vision.width_share = lerpf(1.0, home.thin_cone_share, smoothstep(0.0, 1.0, share)))
			_do(home.gold_out_seconds, func(share: float) -> void:
				game.vision.width_share = lerpf(home.thin_cone_share, 0.0, share))
			_do(0.0, func(_share: float) -> void:
				game.story.set_flag(game.EYE_AWAY_FLAG)
				game.vision.advance_color(ConfigStore.vision.color_transition_seconds))
			_do(home.pale_open_seconds, func(share: float) -> void:
				game.vision.width_share = smoothstep(0.0, 1.0, share))
			_do(home.dark_seconds, Callable())
		"sleep":
			_walk([_entry["bedside"]])
			_do(0.0, func(_share: float) -> void: _set_lying(true))
			_do(home.lie_down_seconds, Callable())
			_do(home.asleep_seconds, Callable())
		_:
			return false
	_done = done
	_time = 0.0
	return true


func _process(delta: float) -> void:
	if _steps.is_empty():
		return
	_time += delta
	while not _steps.is_empty():
		var step: Dictionary = _steps[0]
		var over := true
		if step.has("walk"):
			over = _walked(step)
		else:
			var share: float = 1.0 if game.runner.skipping or step["seconds"] <= 0.0 else clampf(_time / step["seconds"], 0.0, 1.0)
			if step["step"].is_valid():
				step["step"].call(share)
			over = share >= 1.0
		if not over:
			return
		_steps.remove_at(0)
		_time = 0.0
	var done := _done
	_done = Callable()
	done.call()


func _do(seconds: float, step: Callable) -> void:
	_steps.append({"seconds": seconds, "step": step})


func _walk(cells: Array) -> void:
	_steps.append({"walk": cells.map(func(cell: Vector2i) -> Vector3: return Grid.world_position(cell))})


## Sends him off the first time it is asked, and is true once he is there.
func _walked(step: Dictionary) -> bool:
	if not step.has("off"):
		step["off"] = true
		var spots: Array[Vector3] = []
		spots.assign(step["walk"])
		game.ulun.walk_along(spots)
	if game.runner.skipping:
		game.ulun.finish_walk()
	return not game.ulun.is_walking()


## The sword leaves his hand, and the light comes from where it stands.
func _lean() -> void:
	sword = LeaningSword.new()
	var cell: Vector2i = _entry["sword"]
	sword.position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.68)
	game.map_root.add_child(sword)
	var at := Vector2(sword.position.x, sword.position.z)
	sword.aim(game.ulun.look.direction, _bed.ground_position() + Vector2(0.4, 0.0) - at)
	game.ulun.hands_empty = true
	game.vision.target = sword
	game.play_sound("stone_scrape")


func _set_lying(on: bool) -> void:
	game.ulun.lying = on
	_bed.set_sleeper(on)


func _on_scene_finished(scene: String) -> void:
	if _entry.is_empty() or scene != _entry["scene"]:
		return
	is_ending = true
	game._hold("night", true)
	var home: Resource = ConfigStore.home
	_fade = create_tween()
	# Nobody answers the last line.
	_fade.tween_interval(home.unanswered_seconds)
	_fade.tween_property(game._fade, "color:a", 1.0, home.black_fade_seconds)
	_fade.tween_interval(home.black_seconds)
	_fade.tween_callback(func() -> void:
		_fade = null
		start_again.call())
