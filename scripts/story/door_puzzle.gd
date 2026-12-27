extends Node
## The shrine's two-eyed door in the open map: feeds the light on its eyes to
## the rule (linked_carvings.gd), lets Ulun push the fallen block, gives the hint
## when the player is stuck, and opens the jaws. What was opened and moved is
## remembered by the story.

const LinkedCarvings := preload("res://scripts/props/linked_carvings.gd")
const PushBlock := preload("res://scripts/props/push_block.gd")
const StuckTimer := preload("res://scripts/story/stuck_timer.gd")
const Grid := preload("res://scripts/level/level_grid.gd")

var game: Node
## Null while the map has no such door or it is open.
var logic: RefCounted
var eyes: Array[Node] = []
var door: Node3D
var blocks: Array[Node] = []
var stuck: RefCounted

var _entry := {}


## The flag that remembers the door with these eyes is open.
static func flag(map: String, link: String) -> String:
	return "door:%s:%s" % [map, link]


static func block_flag(map: String, id: String, index: int) -> String:
	return "block:%s:%s:%d" % [map, id, index]


## Picks up the parts of a level that was just built, as the story left them.
func restore(level_root: Node3D) -> void:
	logic = null
	door = null
	eyes.clear()
	blocks.clear()
	_entry = game.companion.shrine_door
	for node in level_root.get_children():
		if node is PushBlock:
			blocks.append(node)
			node.sound.connect(game.play_sound)
			node.moved.connect(_remember_block.bind(node))
			for i in node.track.size():
				if game.story.has(block_flag(game.level_name, node.id, i)):
					node.place(i)
	if _entry.is_empty() or _entry["link"] == "":
		return
	for carving in get_tree().get_nodes_in_group("carvings"):
		if level_root.is_ancestor_of(carving) and carving.link == _entry["link"]:
			eyes.append(carving)
	for node in get_tree().get_nodes_in_group("shrine_doors"):
		if level_root.is_ancestor_of(node):
			door = node
	if game.story.has(flag(game.level_name, _entry["link"])):
		door.open(0.0)
		for eye in eyes:
			_light(eye, true)
		return
	var config: Resource = ConfigStore.puzzle
	logic = LinkedCarvings.new(eyes.size(), ConfigStore.vision.carving_rest_seconds, config.eye_linger_seconds, config.eyes_together_seconds)
	stuck = StuckTimer.new(config.hint_after_seconds)
	if game.story.seen(_entry["one_eye_scene"]):
		stuck.start()


## Runs while nothing holds the world.
func tick(delta: float) -> void:
	var at: Vector2 = game.ulun.ground_position()
	for block in blocks:
		block.lean(at, game.ulun.walk_direction, game.ulun.config.body_radius + 0.12, delta)
	if logic == null:
		return
	var gold: bool = game.vision.is_gold()
	var lit := eyes.map(func(eye: Node) -> bool: return gold and game.vision.visibility.is_point_visible(eye.sight_point()))
	var opened: bool = logic.step(lit, delta)
	for i in eyes.size():
		if i in logic.just_opened:
			_light(eyes[i], false)
			game.play_sound("stone_scrape")
		elif i in logic.just_shut:
			eyes[i].shut()
			game.play_sound("stone_scrape")
		elif not logic.open[i]:
			eyes[i].show_progress(logic.progress[i], 1.0)
	if opened:
		_open()
		return
	if not logic.just_shut.is_empty() and not game.story.seen(_entry["one_eye_scene"]):
		stuck.start()
		_say("one_eye_scene")
	elif stuck.tick(at.distance_to(Vector2(door.global_position.x, door.global_position.z)) <= ConfigStore.puzzle.hint_near_tiles, delta):
		_say("hint_scene")


func _open() -> void:
	logic = null
	var seconds: float = ConfigStore.puzzle.mouth_open_seconds
	var remembered := flag(game.level_name, _entry["link"])
	var scene: String = _entry["opens_scene"]
	var shake: float = ConfigStore.camera.look_shake_seconds
	game.play_sound("rumble")
	game.show_cue(door.global_position * Vector3(1, 0, 1), seconds + shake + 0.6, func() -> void:
		# The way in is part of the map from now on.
		game.story.set_flag(remembered)
		if scene != "" and not game.story.seen(scene):
			game.runner.play(scene))
	var mouth := door
	get_tree().create_timer(shake).timeout.connect(func() -> void:
		if is_instance_valid(mouth):
			game.play_sound("stone_scrape")
			mouth.open(seconds))


func _say(field: String) -> void:
	var scene: String = _entry[field]
	if scene != "" and not game.story.seen(scene):
		game.runner.play(scene)


func _light(eye: Node, quietly: bool) -> void:
	eye.light_up(ConfigStore.vision.carving_glow_color, ConfigStore.vision.carving_glow_strength, quietly)


func _remember_block(index: int, block: Node) -> void:
	for i in block.track.size():
		if i != index:
			game.story.clear_flag(block_flag(game.level_name, block.id, i))
	game.story.set_flag(block_flag(game.level_name, block.id, index))
