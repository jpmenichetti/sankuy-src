extends Node3D
## The playable scene: builds the level named in config/level.tres, puts Ulun
## on its start, and wires the camera and the vision system to him. A level
## with a mistake shows its messages on screen and falls back to a small open
## floor, so the camera, the cone and the dev keys still work.

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const Store := preload("res://scripts/autoload/config_store.gd")

## Set before adding the scene to the tree to open a different level.
var level_name := ""
## Folder to read levels from first (the repo's levels/ next to the exported
## app, by default). Tests point this at a fixture folder.
var levels_dir := ""

var grid: RefCounted
var level_root: Node3D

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
	camera.target = ulun
	camera.make_current()
	vision.target = ulun
	vision.post_material = post.mesh.material
	DevKeys.gold_preview_changed.connect(vision.set_gold)
	$Hud/Label.text = _label_text()


func _label_text() -> String:
	var text := "Sankuy M2 test field"
	if ConfigStore.debug.dev_tools_enabled:
		text += "   [F5 reload configs, G or Back: gold cone]"
	return text
