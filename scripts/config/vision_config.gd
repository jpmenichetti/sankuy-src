class_name VisionConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the field of view. Edit config/vision.tres.
## Distances are in tiles (one tile is one world unit).

@export_group("Cone")
## Width of the cone, in degrees.
@export var cone_angle_degrees: float = 90.0
## How far the cone reaches, in tiles.
@export var cone_range_tiles: float = 8.0
## The area right around Ulun that is always clear, in tiles.
@export var near_radius_tiles: float = 1.0
## Height above the floor where sight rays travel, in tiles.
@export var sight_height: float = 0.5
## Number of rays that scan the cone. More rays follow corners more exactly.
@export var ray_count: int = 181

@export_group("Look of the dimming")
## How much the world outside the cone is darkened (0 = not at all, 1 = black).
@export var dimming: float = 0.45
## How much color is drained outside the cone (0 = none, 1 = grey).
@export var desaturation: float = 0.6
## Softness of the cone's far edge, in tiles.
@export var edge_softness_tiles: float = 0.3
## Softness of the cone's sides, in degrees.
@export var angle_softness_degrees: float = 4.0
## How far past an obstacle's front face counts as lit on screen, in tiles,
## so the walls Ulun looks at read as seen.
@export var wall_bleed_tiles: float = 0.75

@export_group("Color")
## Tint inside the cone while it is pale.
@export var pale_color: Color = Color(0.85, 0.92, 1.0)
## Tint inside the cone while it is gold.
@export var gold_color: Color = Color(1.0, 0.82, 0.35)
## How strongly the cone color tints the world (0 = not at all, 1 = fully).
@export var tint_strength: float = 0.25
## Seconds the cone takes to change between pale and gold.
@export var color_transition_seconds: float = 1.0

## The most rays the shader can hold. This is a limit of the dimming shader,
## not a tuning value.
const MAX_RAYS := 256


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "cone_angle_degrees", 10.0, 360.0)
	_clamp_field(report, "cone_range_tiles", 1.0, 40.0)
	_clamp_field(report, "near_radius_tiles", 0.0, 4.0)
	_clamp_field(report, "sight_height", 0.1, 1.5)
	_clamp_field(report, "ray_count", 3, MAX_RAYS)
	_clamp_field(report, "dimming", 0.0, 1.0)
	_clamp_field(report, "desaturation", 0.0, 1.0)
	_clamp_field(report, "edge_softness_tiles", 0.0, 3.0)
	_clamp_field(report, "angle_softness_degrees", 0.0, 30.0)
	_clamp_field(report, "wall_bleed_tiles", 0.0, 3.0)
	_clamp_field(report, "tint_strength", 0.0, 1.0)
	_clamp_field(report, "color_transition_seconds", 0.0, 10.0)
	return report
