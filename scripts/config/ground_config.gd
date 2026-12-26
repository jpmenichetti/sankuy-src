class_name GroundConfig
extends "res://scripts/config/config_base.gd"
## How the ground looks: paths, soil, worn earth and the small details on the
## grass. Edit config/ground.tres. Distances are in tiles.

@export_group("Shapes")
## Sharpness of the painted shapes: mask pixels along one tile.
@export var mask_pixels_per_tile: int = 16
## How round the corners of paths and soil are (0.5 is the most).
@export var corner_radius: float = 0.45
## How wavy their edges are, and how soft.
@export var edge_waviness: float = 0.12
@export var edge_softness: float = 0.12
## Over how many tiles healthy soil fades into grey.
@export var grey_fade_tiles: float = 2.0
## How bare the worn patches get. It is not gradual: with the edge softness
## above, about 0.62 and up looks as bare as a trail, and about 0.38 and down
## does not show.
@export var worn_strength: float = 0.8

@export_group("Color")
## How much lighter, darker or drier large areas of grass get.
@export var tint_strength: float = 0.1
## The size of those areas.
@export var tint_size_tiles: float = 5.0

@export_group("Details")
## Share of grass tiles that hold a group of details.
@export var detail_group_chance: float = 0.3
@export var details_per_group_min: int = 1
@export var details_per_group_max: int = 3
## Size of the flat pictures and of the upright ones.
@export var flat_detail_size: float = 0.65
@export var upright_detail_size: float = 0.55


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "mask_pixels_per_tile", 4, 32)
	_clamp_field(report, "corner_radius", 0.0, 0.5)
	_clamp_field(report, "edge_waviness", 0.0, 0.4)
	_clamp_field(report, "edge_softness", 0.01, 0.45)
	_clamp_field(report, "grey_fade_tiles", 0.0, 6.0)
	_clamp_field(report, "worn_strength", 0.0, 1.0)
	_clamp_field(report, "tint_strength", 0.0, 0.5)
	_clamp_field(report, "tint_size_tiles", 1.0, 30.0)
	_clamp_field(report, "detail_group_chance", 0.0, 1.0)
	_clamp_field(report, "details_per_group_min", 1, 8)
	_clamp_field(report, "details_per_group_max", 1, 8)
	_clamp_field(report, "flat_detail_size", 0.1, 1.5)
	_clamp_field(report, "upright_detail_size", 0.1, 1.5)
	return report
