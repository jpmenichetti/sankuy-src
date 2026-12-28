class_name SwordLookConfig
extends "res://scripts/config/config_base.gd"
## How the sword looks in Ulun's hand. Edit config/sword_look.tres.
## Where the hand is in each picture is in config/sword_hands.tres.
## Rolls are in degrees, clockwise on screen, 0 = point up. Left-facing views
## use the right-facing numbers, mirrored.

@export_group("The picture")
## How tall the sword is on screen, in tiles.
@export var picture_height_tiles: float = 0.9
## Where the grip is along the picture, from its tip (0) to its end (1).
@export var grip_fraction: float = 0.85
## Where the eye stone is along the picture, from its tip (0) to its end (1).
@export var eye_fraction: float = 0.625
## Color of the stand-in blade used while the picture is missing.
@export var stand_in_color: Color = Color(1.0, 0.85, 0.4)
## How far toward or away from the camera the sword sits, so it goes in front
## of Ulun's body or behind it, in tiles.
@export var depth_shift_tiles: float = 0.55

@export_group("Held at his side")
@export var front_roll: float = -20.0
@export var back_roll: float = 20.0
@export var side_roll: float = 48.0
@export var front_side_roll: float = -24.0
@export var back_side_roll: float = 24.0

@export_group("Walking")
## How far the sword tips as the hand swings: degrees for each tile the hand
## has moved sideways from where it is standing.
@export var walk_roll_per_tile: float = 12.0
## How far the sword follows the fist drawn in each walking picture: 0 stays
## where it is while he stands, 1 goes all the way.
@export var walk_hand_follow: float = 0.15

@export_group("Swinging")
## For the views drawn holding the sword: when each of the four swing pictures
## ends, as a share of the whole swing (sweep and follow-through). The last is 1.
@export var drawn_frame_ends: PackedFloat32Array = PackedFloat32Array([0.15, 0.35, 0.75, 1.0])
## How long the sweep takes, in seconds.
@export var sweep_seconds: float = 0.22
## 1 = even speed; higher = fast at the start, slow at the end.
@export var sweep_ease: float = 2.0
## How wide the sweep is, in degrees (the fight's arc is in combat.tres).
@export var sweep_arc_degrees: float = 100.0
## How far the sword reaches out at mid-sweep, in tiles.
@export var sweep_reach_tiles: float = 0.15
## After the sweep the sword carries on this much further, then comes back.
@export var follow_degrees: float = 20.0
@export var follow_seconds: float = 0.18
## How far Ulun leans into the swing, in degrees.
@export var lean_degrees: float = 9.0
## The trail the sweep leaves, and how long it takes to fade.
@export var trail_color: Color = Color(1.0, 0.82, 0.35, 0.55)
@export var trail_fade_seconds: float = 0.2


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "picture_height_tiles", 0.2, 3.0)
	_clamp_field(report, "grip_fraction", 0.0, 1.0)
	_clamp_field(report, "eye_fraction", 0.0, 1.0)
	_clamp_field(report, "depth_shift_tiles", 0.0, 2.0)
	for view in ["front", "back", "side", "front_side", "back_side"]:
		_clamp_field(report, view + "_roll", -180.0, 180.0)
	_clamp_field(report, "walk_roll_per_tile", -720.0, 720.0)
	_clamp_field(report, "walk_hand_follow", 0.0, 1.0)
	_clamp_field(report, "sweep_seconds", 0.02, 2.0)
	_clamp_field(report, "sweep_ease", 1.0, 6.0)
	_clamp_field(report, "sweep_arc_degrees", 10.0, 360.0)
	_clamp_field(report, "sweep_reach_tiles", 0.0, 3.0)
	_clamp_field(report, "follow_degrees", 0.0, 180.0)
	_clamp_field(report, "follow_seconds", 0.0, 2.0)
	_clamp_field(report, "lean_degrees", 0.0, 45.0)
	_clamp_field(report, "trail_fade_seconds", 0.0, 2.0)
	return report
