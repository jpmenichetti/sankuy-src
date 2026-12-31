class_name HomeConfig
extends "res://scripts/config/config_base.gd"
## Ulun's house from the inside, the way home at dusk, and the last image of
## the chapter. Edit config/home.tres.

@export_group("The room")
## How high the two far walls stand; the two near ones are cut low so they hide nothing.
@export var far_wall_tiles: float = 1.9
@export var near_wall_tiles: float = 0.22
@export var wall_thickness_tiles: float = 0.18
@export var floor_color: Color = Color(0.62, 0.46, 0.31)
@export var plaster_color: Color = Color(0.86, 0.8, 0.68)
@export var beam_color: Color = Color(0.36, 0.25, 0.16)
@export var stone_color: Color = Color(0.55, 0.52, 0.47)
@export var clay_color: Color = Color(0.72, 0.4, 0.27)
@export var rug_color: Color = Color(0.55, 0.25, 0.22)
@export var ember_color: Color = Color(1.0, 0.45, 0.15)
@export var ember_light: float = 0.7
## What lies around the house: nothing to see.
@export var outside_color: Color = Color(0.03, 0.03, 0.05)

@export_group("The river at dusk")
## The height of Kalnal's sitting picture, head to feet.
@export var sit_height_tiles: float = 1.25
## How much of it, the legs, hangs below the floor, over the edge of the bank.
@export var sit_legs_tiles: float = 0.42
## How far it is drawn toward the camera so the bank does not cut into the legs.
@export var sit_lift_tiles: float = 1.2
@export var sit_forward_tiles: float = 0.56
## Filling his bucket and tasting the water.
@export var bucket_seconds: float = 2.6
@export var bucket_reach_tiles: float = 0.45
## The deer lower their heads to the water, slowly.
@export var drink_seconds: float = 3.4
@export var drink_squash: float = 0.07

@export_group("The last image")
## How long after he lies down he gets up again.
@export var pause_seconds: float = 4.0
## Looking round the room with the sword leaning by the door.
@export var lean_seconds: float = 1.2
@export var lie_down_seconds: float = 1.2
@export var turn_seconds: float = 1.6
## As its eye turns away the cone narrows to this share of its width, takes this
## long to go out, and then the pale cone takes this long to open.
@export var thin_cone_share: float = 0.12
@export var gold_out_seconds: float = 0.8
@export var pale_open_seconds: float = 1.4
## With its eye to the wall, before the picture goes black.
@export var dark_seconds: float = 3.0
## Asleep in the dark, before the last line.
@export var asleep_seconds: float = 1.5
## After the last line, before the picture starts to go black.
@export var unanswered_seconds: float = 2.0
@export var black_fade_seconds: float = 2.5
## Black, before the game starts again.
@export var black_seconds: float = 2.5
## How far the sword leans, in degrees.
@export var sword_lean_degrees: float = 14.0


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "far_wall_tiles", 0.3, 4.0)
	_clamp_field(report, "near_wall_tiles", 0.02, 4.0)
	_clamp_field(report, "wall_thickness_tiles", 0.02, 1.0)
	_clamp_field(report, "ember_light", 0.0, 20.0)
	_clamp_field(report, "sit_height_tiles", 0.2, 3.0)
	_clamp_field(report, "sit_legs_tiles", 0.0, 1.5)
	_clamp_field(report, "sit_lift_tiles", 0.0, 3.0)
	_clamp_field(report, "sit_forward_tiles", 0.0, 1.0)
	_clamp_field(report, "bucket_seconds", 0.0, 60.0)
	_clamp_field(report, "bucket_reach_tiles", 0.0, 2.0)
	_clamp_field(report, "drink_seconds", 0.1, 60.0)
	_clamp_field(report, "drink_squash", 0.0, 0.5)
	for field in ["pause_seconds", "lean_seconds", "lie_down_seconds", "turn_seconds", "gold_out_seconds", "pale_open_seconds", "dark_seconds", "asleep_seconds", "unanswered_seconds", "black_fade_seconds", "black_seconds"]:
		_clamp_field(report, field, 0.0, 60.0)
	_clamp_field(report, "thin_cone_share", 0.0, 1.0)
	_clamp_field(report, "sword_lean_degrees", 0.0, 80.0)
	return report
