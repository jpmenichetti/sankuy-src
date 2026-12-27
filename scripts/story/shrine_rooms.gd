extends Node
## What the shrine's rooms do in the open map: the writing that only gold light
## shows, and the hall whose statues move while nobody looks. The light on the
## wall and the statues go on during scenes; new scenes start from `tick`.

const HiddenWriting := preload("res://scripts/props/hidden_writing.gd")
const ReadSpot := preload("res://scripts/props/read_spot.gd")
const WatchingHall := preload("res://scripts/props/watching_hall.gd")
const Statue := preload("res://scripts/props/watching_statue.gd")
const Grid := preload("res://scripts/level/level_grid.gd")

var game: Node
var writing: Node3D
var hall: RefCounted

var _entry := {}
var _hall_entry := {}
var _on_scratches := 0.0
## Counts up from the scrape in the hall; negative while nothing happens.
var _turning := -1.0
## How long he has waited for the last blades before he turns.
var _waited := 0.0


func restore(level_root: Node3D) -> void:
	writing = null
	hall = null
	_on_scratches = 0.0
	_turning = -1.0
	_entry = game.companion.writing
	_hall_entry = game.companion.watching_hall
	var statues := []
	for node in level_root.get_children():
		if node is HiddenWriting:
			writing = node
			if game.story.seen(_entry["scene"]):
				writing.fill_line(0, 0.0)
				writing.fill_line(1, 0.0)
			if game.story.seen(_entry["scratched_scene"]):
				writing.fill_line(2, 0.0)
			_add_read_spots()
		elif node is Statue:
			statues.append(node)
	if _hall_entry.is_empty():
		return
	hall = WatchingHall.new(statues, ConfigStore.puzzle.statue_unseen_seconds)
	if game.story.seen(_hall_entry["lifted_scene"]):
		hall.wanted = Statue.Pose.LIFTED
	elif game.story.seen(_hall_entry["raised_scene"]):
		hall.wanted = Statue.Pose.RAISED
	for statue in statues:
		statue.take_pose(hall.wanted, _sword_is_left_of(statue))


func _physics_process(delta: float) -> void:
	if writing != null:
		var gold: bool = game.vision.is_gold()
		writing.show_light(func(at: Vector2) -> bool: return gold and game.vision.visibility.is_point_visible(at), delta)
	if hall != null:
		var seen: Array = hall.statues.map(_is_seen)
		_light_statues(seen, delta)
		if hall.tick(seen, hall.statues.map(_sword_is_left_of), delta) > 0 and _turning < 0.0:
			game.play_sound("statue_scrape")
		if _turning >= 0.0:
			_turn_round(delta)


## Runs while nothing holds the world.
func tick(delta: float) -> void:
	if writing != null:
		_read_wall(delta)
	if hall != null and not game.runner.is_playing():
		_watch_hall()


## `[fill_line n]`: Ulun looks at line n (from 1) and it fills with light.
func fill_line(number: int, done: Callable) -> void:
	if writing == null:
		done.call()
		return
	var seconds: float = 0.0 if game.runner.skipping else ConfigStore.puzzle.writing_fill_seconds
	var spot: Vector2 = writing.line_point(clampi(number - 1, 0, HiddenWriting.LINES - 1))
	game.ulun.look_toward(Vector3(spot.x, 0, spot.y))
	writing.fill_line(number - 1, seconds)
	if seconds <= 0.0:
		done.call()
	else:
		get_tree().create_timer(seconds).timeout.connect(done)


## In front of each line, so he can read that one again after the first time.
## The scratched one can also be read the first time from here, once the other
## two are known.
func _add_read_spots() -> void:
	var again: Array = _entry["again_scenes"]
	for line in again.size():
		var scratched := line == HiddenWriting.LINES - 1
		var first: String = _entry["scene"]
		var at: Vector2 = writing.line_point(line)
		var spot := ReadSpot.new()
		spot.setup(at - Vector2(writing.position.x, writing.position.z), ConfigStore.puzzle.writing_height_tiles, again[line], func() -> bool: return game.story.seen(first) and game.vision.is_gold())
		if scratched:
			spot.until_seen(_entry["scratched_scene"], game.story)
			spot.used.connect(func() -> void: writing.fill_line(line, ConfigStore.puzzle.writing_fill_seconds))
		writing.add_child(spot)


func _read_wall(delta: float) -> void:
	var config: Resource = ConfigStore.puzzle
	if not game.story.seen(_entry["scene"]):
		if writing.shown_share() >= config.writing_notice_share:
			game.runner.play(_entry["scene"])
		return
	if game.story.seen(_entry["scratched_scene"]):
		return
	var spot: Vector2 = writing.line_point(2)
	var off := absf(rad_to_deg(game.ulun.look.direction.angle_to(spot - game.ulun.ground_position())))
	var on_it: bool = game.vision.is_gold() and off <= config.scratched_degrees and game.vision.visibility.is_point_visible(spot)
	# Looking away loses it only slowly, and the eye glows as it fills.
	var drain: float = delta * config.scratched_hold_seconds / config.scratched_drain_seconds
	_on_scratches = _on_scratches + delta if on_it else maxf(_on_scratches - drain, 0.0)
	writing.warm_mark(_on_scratches / config.scratched_hold_seconds)
	if _on_scratches >= config.scratched_hold_seconds:
		writing.fill_line(2, config.writing_fill_seconds)
		game.runner.play(_entry["scratched_scene"])


func _watch_hall() -> void:
	var at := Vector2i(game.ulun.ground_position().floor())
	var story: RefCounted = game.story
	if story.seen(_hall_entry["lifted_scene"]):
		return
	if _inside(at, _hall_entry["lift"]):
		_turning = 0.0
		_waited = 0.0
		game._hold("hall", true)
		# He walks on toward the door, so nothing behind him is seen.
		game.ulun.look_toward(Grid.world_position(_hall_entry["ahead"]))
		return
	if hall.wanted == Statue.Pose.BOWED:
		if _inside(at, _hall_entry["raise"]):
			hall.wanted = Statue.Pose.RAISED
	elif not story.seen(_hall_entry["raised_scene"]) and hall.statues.any(func(statue: Node) -> bool: return statue.pose == Statue.Pose.RAISED and game.vision.visibility.is_point_visible(statue.ground_position())):
		game.runner.play(_hall_entry["raised_scene"])


## The scrape behind him, the turn, a moment to see it, and then the scene.
func _turn_round(delta: float) -> void:
	var config: Resource = ConfigStore.puzzle
	var before := _turning
	_turning += delta
	var scrape: float = config.hall_turn_seconds * 0.5
	if before < scrape and _turning >= scrape:
		hall.wanted = Statue.Pose.LIFTED
		game.play_sound("stone_scrape")
	var turn: float = scrape + config.statue_unseen_seconds + config.hall_turn_seconds
	if before < turn and _turning >= turn:
		# Not before every blade is up, or his light would stop them halfway.
		_waited += delta
		if not hall.is_settled() and _waited < hall.statues[0].longest_move_seconds():
			_turning = before
			return
		game.ulun.look_toward(Grid.world_position(_hall_entry["back"]))
	if _turning >= turn + config.hall_look_seconds:
		_turning = -1.0
		game._hold("hall", false)
		game.runner.play(_hall_entry["lifted_scene"])


static func _inside(cell: Vector2i, area: Dictionary) -> bool:
	return Rect2i(area["min"], area["max"] - area["min"] + Vector2i.ONE).has_point(cell)


## Statues fade into the dark with the distance from the light Ulun carries.
func _light_statues(seen: Array, delta: float) -> void:
	var config: Resource = ConfigStore.puzzle
	var lamp: OmniLight3D = game.carried_light
	for i in seen.size():
		var statue: Node = hall.statues[i]
		var amount := 1.0
		if lamp.visible:
			var away: float = statue.ground_position().distance_to(game.ulun.ground_position())
			amount = lerpf(config.statue_dark, 1.0, 1.0 - smoothstep(0.0, lamp.omni_range, away))
			if seen[i]:
				amount = maxf(amount, config.statue_seen)
		statue.show_light(move_toward(statue.brightness(), amount, delta / config.statue_light_seconds))


## True when the cone touches any of the statue: its middle or either side.
func _is_seen(statue: Node) -> bool:
	var right := _screen_right() * ConfigStore.puzzle.statue_half_width_tiles
	var middle: Vector2 = statue.ground_position()
	return [middle, middle - right, middle + right].any(game.vision.visibility.is_point_visible)


func _sword_is_left_of(statue: Node) -> bool:
	return (game.ulun.ground_position() - statue.ground_position()).dot(_screen_right()) < 0.0


func _screen_right() -> Vector2:
	var right: Vector3 = game.camera.global_basis.x
	return Vector2(right.x, right.z).normalized()
