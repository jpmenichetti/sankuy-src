class_name LevelConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for building levels. Edit config/level.tres.

## The level to open, without ".txt", from the levels/ folder.
@export var start_level: String = "test_field"

@export_group("Heights")
## Height of walls, in tiles.
@export var wall_height: float = 1.0
## Height of trees, in tiles.
@export var tree_height: float = 1.2
## Height of rocks, in tiles.
@export var rock_height: float = 0.6
## How far the water surface sits below the floor, in tiles.
@export var water_depth: float = 0.3

@export_group("Physics layers")
## Layer number of things that block walking.
@export var solid_layer: int = 1
## Layer number of things that block sight.
@export var blocks_sight_layer: int = 2

@export_group("Textures")
## How many times a grass or stone image repeats per tile (0.25 = one image
## covers four tiles). Used once the real images are in assets/textures/.
@export var texture_tiling: float = 0.25

@export_group("Stand-in colors")
## Used until the real grass and stone images arrive.
@export var floor_color: Color = Color(0.56, 0.68, 0.4)
@export var wall_color: Color = Color(0.62, 0.6, 0.56)
@export var trunk_color: Color = Color(0.42, 0.3, 0.2)
@export var crown_color: Color = Color(0.25, 0.5, 0.25)
@export var rock_color: Color = Color(0.5, 0.5, 0.52)
@export var water_color: Color = Color(0.25, 0.45, 0.7)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "wall_height", 0.3, 4.0)
	_clamp_field(report, "tree_height", 0.3, 4.0)
	_clamp_field(report, "rock_height", 0.3, 4.0)
	_clamp_field(report, "water_depth", 0.05, 2.0)
	_clamp_field(report, "texture_tiling", 0.05, 4.0)
	_clamp_field(report, "solid_layer", 1, 32)
	_clamp_field(report, "blocks_sight_layer", 1, 32)
	return report
