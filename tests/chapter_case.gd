extends "res://tests/test_case.gd"
## Helpers for tests that play the chapter in the real game scene.

const GAME := "res://scenes/game.tscn"
const Loader := preload("res://scripts/level/map_loader.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")

## The story when Ulun comes out of the well and has heard Kalnal.
const AFTER_INTRO := ["has_sword", "ruins_collapsed", "seen:village_kalnal_after", "visited:farm", "visited:village"]
const IN_THE_WOOD := AFTER_INTRO + ["visited:river", "seen:river_kalnal"]
const AT_THE_DOOR := IN_THE_WOOD + ["visited:wood", "seen:wood_first_deer", "healed:wood:stag", "seen:wood_deer_healed", "healed:wood:leader", "healed:wood:second", "healed:wood:third", "seen:shrine_arrival"]
const IN_THE_SHRINE := AT_THE_DOOR + ["door:wood:eyes", "seen:shrine_door_opens", "visited:siltikalun"]

var _saved_fade := 0.0


func _game(map_name: String, flags: Array) -> Node:
	MessageOverlay.clear_all()
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
	for flag in flags:
		game.story.set_flag(flag)
	tree.root.add_child(game)
	await _frames(2)
	return game


func _stop(game: Node) -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _stand_on(game: Node, cell: Vector2i) -> void:
	game.ulun.teleport(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


## Every cell that can be walked to from `start` without stepping on `closed`.
func _reachable(grid: RefCounted, start: Vector2i, closed: Callable = func(_cell: Vector2i) -> bool: return false) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if not seen.has(next) and grid.is_open_floor(next) and not closed.call(next):
				seen[next] = true
				queue.append(next)
	return seen


## Reads the running scene to its end with the Interact button.
func _read(game: Node) -> void:
	for i in 400:
		if not game.runner.is_playing():
			return
		game.runner.interact()
		await tree.physics_frame
