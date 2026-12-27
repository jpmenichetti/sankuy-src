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
## The size of the bare patch at a house door, around a well and at an exit,
## and how far the bare margin of a field reaches.
@export var worn_door_radius: float = 1.3
@export var worn_well_radius: float = 1.7
@export var worn_exit_radius: float = 1.4
@export var field_edge_tiles: float = 0.5

@export_group("Color")
## How much lighter, darker or drier large areas of grass get.
@export var tint_strength: float = 0.1
## The size of those areas.
@export var tint_size_tiles: float = 5.0
## How far outside the grey ground the grass is still drier.
@export var grey_dry_reach_tiles: float = 8.0

@export_group("Details")
## Share of grass tiles that hold a group of details.
@export var detail_group_chance: float = 0.3
@export var details_per_group_min: int = 1
@export var details_per_group_max: int = 3
## Size of the flat pictures and of the upright ones.
@export var flat_detail_size: float = 0.65
@export var upright_detail_size: float = 0.55
## Share of trees with fallen leaves at their foot.
@export var leaves_under_trees_chance: float = 0.45
## On maps with deer, details and color changes are multiplied by this, so
## enemies stay easy to see.
@export var fight_detail_share: float = 0.5
## Share of the usual details on a whole grey map: only pebbles and dry
## tufts are there. (Round the old stones there are none.)
@export var grey_detail_share: float = 1.0
## How often each kind of detail is picked, next to the others. Pebbles and dry
## tufts grow more common on dry ground; the green kinds and flowers less.
@export var pebble_weight: float = 1.0
@export var clover_weight: float = 1.0
@export var loose_leaves_weight: float = 0.5
@export var green_tuft_weight: float = 1.5
@export var dry_tuft_weight: float = 0.3
@export var dry_tuft_dry_gain: float = 3.0
@export var flower_weight: float = 0.6


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "mask_pixels_per_tile", 4, 32)
	_clamp_field(report, "corner_radius", 0.0, 0.5)
	_clamp_field(report, "edge_waviness", 0.0, 0.4)
	_clamp_field(report, "edge_softness", 0.01, 0.45)
	_clamp_field(report, "grey_fade_tiles", 0.0, 6.0)
	_clamp_field(report, "worn_strength", 0.0, 1.0)
	_clamp_field(report, "worn_door_radius", 0.0, 6.0)
	_clamp_field(report, "worn_well_radius", 0.0, 6.0)
	_clamp_field(report, "worn_exit_radius", 0.0, 6.0)
	_clamp_field(report, "field_edge_tiles", 0.0, 1.5)
	_clamp_field(report, "grey_dry_reach_tiles", 0.0, 30.0)
	_clamp_field(report, "leaves_under_trees_chance", 0.0, 1.0)
	_clamp_field(report, "fight_detail_share", 0.0, 1.0)
	_clamp_field(report, "grey_detail_share", 0.0, 2.0)
	_clamp_field(report, "pebble_weight", 0.0, 10.0)
	_clamp_field(report, "clover_weight", 0.0, 10.0)
	_clamp_field(report, "loose_leaves_weight", 0.0, 10.0)
	_clamp_field(report, "green_tuft_weight", 0.0, 10.0)
	_clamp_field(report, "dry_tuft_weight", 0.0, 10.0)
	_clamp_field(report, "dry_tuft_dry_gain", 0.0, 10.0)
	_clamp_field(report, "flower_weight", 0.0, 10.0)
	_clamp_field(report, "tint_strength", 0.0, 0.5)
	_clamp_field(report, "tint_size_tiles", 1.0, 30.0)
	_clamp_field(report, "detail_group_chance", 0.0, 1.0)
	_clamp_field(report, "details_per_group_min", 1, 8)
	_clamp_field(report, "details_per_group_max", 1, 8)
	_clamp_field(report, "flat_detail_size", 0.1, 1.5)
	_clamp_field(report, "upright_detail_size", 0.1, 1.5)
	return report
