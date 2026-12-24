extends Node3D
## The playable scene: builds the level named in config/level.tres, puts Ulun
## on its start, spawns the deer, and wires the camera, the vision system and
## the hearts to him. When Ulun dies, the screen fades and the room restarts. A level
## with a mistake shows its messages on screen and falls back to a small open
## floor, so the camera, the cone and the dev keys still work.

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const Store := preload("res://scripts/autoload/config_store.gd")
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")
const DEER_SCENE := preload("res://scenes/deer.tscn")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")

## Set before adding the scene to the tree to open a different level.
var level_name := ""
## Folder to read levels from first (the repo's levels/ next to the exported
## app, by default). Tests point this at a fixture folder.
var levels_dir := ""

## Emitted after a death, once the room has been set back to its start.
signal room_restarted

var grid: RefCounted
var level_root: Node3D
## Carries footsteps, swings and crashes to the deer.
var noise_bus: Node
## Holds the deer, so a room restart can replace them all.
var deer_root: Node3D
## What the deer know about this level's ground, shared by all of them.
var deer_terrain: RefCounted

@onready var ulun: CharacterBody3D = $Ulun
@onready var camera: Camera3D = $Camera
@onready var vision: Node3D = $VisionSystem
@onready var post: MeshInstance3D = $Camera/VisionPost
@onready var hearts_hud: HBoxContainer = $Hud/Hearts
@onready var _fade: ColorRect = $Hud/Fade

var _restarting := false


func _ready() -> void:
	if level_name == "":
		level_name = ConfigStore.level.start_level
	grid = Grid.load_level(level_name, levels_dir if levels_dir != "" else Store.exported_app_levels_dir())
	for line in grid.errors:
		MessageOverlay.add_persistent(line)
	for line in grid.warnings:
		MessageOverlay.add_persistent(line)
	if not grid.is_valid():
		grid = Grid.fallback()
	level_root = Builder.build(grid, self, ConfigStore.level, ConfigStore.vision)
	ulun.global_position = Grid.world_position(grid.start_cell())
	noise_bus = NoiseBus.new()
	noise_bus.name = "Noises"
	add_child(noise_bus)
	ulun.noise_bus = noise_bus
	deer_terrain = DeerTerrain.new(grid, ConfigStore.deer.body_radius, ConfigStore.level.solid_layer)
	deer_root = Node3D.new()
	deer_root.name = "Deer"
	add_child(deer_root)
	_spawn_deer()
	camera.target = ulun
	camera.make_current()
	vision.target = ulun
	vision.post_material = post.mesh.material
	var reveal: Node = EnemyReveal.new()
	reveal.name = "EnemyReveal"
	reveal.vision_system = vision
	add_child(reveal)
	DevKeys.gold_preview_changed.connect(vision.set_gold)
	ulun.health.changed.connect(hearts_hud.show_hearts)
	hearts_hud.show_hearts(ulun.health.hearts, ulun.health.max_hearts)
	ulun.died.connect(_on_ulun_died)
	$Hud/Label.text = _label_text()


## Fades to black, waits, sets the room back to its start and fades back in.
func _on_ulun_died() -> void:
	if _restarting:
		return
	_restarting = true
	var combat: Resource = ConfigStore.combat
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, combat.fade_seconds)
	tween.tween_interval(combat.respawn_delay_seconds)
	tween.tween_callback(restart_room)
	tween.tween_property(_fade, "color:a", 0.0, combat.fade_seconds)
	tween.tween_callback(func() -> void: _restarting = false)


## Ulun back on the start with full hearts, and every deer back on its spot,
## poisoned. The level itself stays as it is.
func restart_room() -> void:
	for deer in deer_root.get_children():
		deer_root.remove_child(deer)
		deer.queue_free()
	_spawn_deer()
	ulun.restart_at(Grid.world_position(grid.start_cell()))
	camera.snap()
	room_restarted.emit()


## One poisoned deer on each E of the level.
func _spawn_deer() -> void:
	for cell in grid.enemies:
		var deer: CharacterBody3D = DEER_SCENE.instantiate()
		deer.noise_bus = noise_bus
		deer.ulun = ulun
		deer.terrain = deer_terrain
		deer.position = Grid.world_position(cell)
		deer_root.add_child(deer)


func _label_text() -> String:
	var text := "Sankuy M3: %s" % level_name.replace("_", " ")
	if ConfigStore.debug.dev_tools_enabled:
		text += "   [F5 reload configs, G or Back: gold cone]"
	return text
