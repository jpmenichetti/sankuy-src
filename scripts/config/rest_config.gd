class_name RestConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for resting places. Edit config/rest.tres.
## Times are seconds since Interact was pressed; sizes are in tiles.

@export_group("When things happen")
## Ulun has sat down, and the cone starts to close.
@export var sit_end: float = 0.3
## The cone is closed. The hearts fill from here until it opens again.
@export var close_end: float = 1.3
@export var open_start: float = 1.9
## The cone is open again and Ulun stands up.
@export var finish: float = 3.0
## He stands this long on the seat before stepping back to where he was.
@export var stand_seconds: float = 0.25

@export_group("Rules")
## The Rest prompt shows with Ulun's middle this close to the thing's edge,
## whichever way he faces.
@export var reach_tiles: float = 0.85
## With an awake enemy closer than this, Ulun can't rest.
@export var enemy_distance_tiles: float = 8.0

@export_group("Look")
## The height of the sitting picture's canvas. It is drawn at the same scale as
## the standing one, so this stays close to the player's sprite height.
@export var sitting_height_tiles: float = 1.37
## How far in front of the stone's middle his feet are.
@export var sit_forward_tiles: float = 0.62
## How far his picture is drawn toward the camera while he is at a seat or in
## front of one, so the bed, bench or stone does not cut into it. It does not
## move on screen.
@export var seat_lift_tiles: float = 1.2
## How close to a seat's edge that starts.
@export var front_reach_tiles: float = 0.9
## How far to his right on screen the sword leans while he sits.
@export var sword_beside_tiles: float = 0.6
## How far his front picture is lowered while there is no sitting picture.
@export var lowered_tiles: float = 0.35
## How far the patch that is still green reaches around the stone, on average:
## its edge is ragged.
@export var green_radius_tiles: float = 1.7
## How many tufts and clovers grow on it.
@export var green_plants: int = 12
## The moss on a bench.
@export var green_color: Color = Color(0.58, 0.9, 0.42)
## How much of the bench it covers (0 to 1).
@export var moss_share: float = 0.5
@export var stone_color: Color = Color(0.86, 0.87, 0.8)
## How small the stone picture is on the stone's top. Less than 1 is larger.
@export var slab_texture_scale: float = 0.45
@export var wood_color: Color = Color(0.5, 0.36, 0.24)
@export var blanket_color: Color = Color(0.55, 0.25, 0.22)
## The width of the picture of him asleep, and how far it is lifted toward the
## camera so the bed does not cut into it.
@export var sleeper_tiles: float = 1.05
@export var sleeper_lift_tiles: float = 0.6


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "sit_end", 0.0, 10.0)
	# Each moment comes after the one before it.
	var before := "sit_end"
	for field in ["close_end", "open_start", "finish"]:
		_clamp_field(report, field, get(before) + 0.01, 30.0)
		before = field
	_clamp_field(report, "stand_seconds", 0.0, 3.0)
	_clamp_field(report, "reach_tiles", 0.4, 3.0)
	_clamp_field(report, "enemy_distance_tiles", 0.0, 50.0)
	_clamp_field(report, "sitting_height_tiles", 0.2, 3.0)
	_clamp_field(report, "sleeper_tiles", 0.2, 4.0)
	_clamp_field(report, "sleeper_lift_tiles", 0.0, 3.0)
	_clamp_field(report, "sit_forward_tiles", 0.0, 1.0)
	_clamp_field(report, "seat_lift_tiles", 0.0, 3.0)
	_clamp_field(report, "front_reach_tiles", 0.0, 3.0)
	_clamp_field(report, "sword_beside_tiles", -2.0, 2.0)
	_clamp_field(report, "lowered_tiles", 0.0, 1.5)
	_clamp_field(report, "green_radius_tiles", 0.0, 5.0)
	_clamp_field(report, "slab_texture_scale", 0.05, 5.0)
	_clamp_field(report, "moss_share", 0.0, 1.0)
	_clamp_field(report, "green_plants", 0, 60)
	return report
