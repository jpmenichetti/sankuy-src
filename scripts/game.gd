extends Node3D
## The playable scene: builds the level named in config/level.tres, puts Ulun
## on its start, and wires the camera and the vision system to him. A level
## with a mistake shows its messages on screen and falls back to a small open
## floor, so the camera, the cone and the dev keys still work.

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const Store := preload("res://scripts/autoload/config_store.gd")
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")
const DEER_SCENE := preload("res://scenes/deer.tscn")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")

## Set before adding the scene to the tree to open a different level.
var level_name := ""
## Folder to read levels from first (the repo's levels/ next to the exported
## app, by default). Tests point this at a fixture folder.
var levels_dir := ""

var grid: RefCounted
var level_root: Node3D
## Carries footsteps, swings and crashes to the deer.
var noise_bus: Node
## Holds the deer, so a room restart can replace them all.
var deer_root: Node3D

@onready var ulun: CharacterBody3D = $Ulun
@onready var camera: Camera3D = $Camera
@onready var vision: Node3D = $VisionSystem
@onready var post: MeshInstance3D = $Camera/VisionPost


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
	$Hud/Label.text = _label_text()


## One poisoned deer on each E of the level.
func _spawn_deer() -> void:
	for cell in grid.enemies:
		var deer: CharacterBody3D = DEER_SCENE.instantiate()
		deer.noise_bus = noise_bus
		deer.ulun = ulun
		deer.position = Grid.world_position(cell)
		deer_root.add_child(deer)


func _label_text() -> String:
	var text := "Sankuy M2 test field"
	if ConfigStore.debug.dev_tools_enabled:
		text += "   [F5 reload configs, G or Back: gold cone]"
	return text
