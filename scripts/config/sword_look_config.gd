class_name SwordLookConfig
extends "res://scripts/config/config_base.gd"
## How the sword looks in Ulun's hand. Edit config/sword_look.tres.
## Offsets are on the screen, in tiles from Ulun's feet: x to the right, y up.
## Rolls are in degrees, clockwise on screen, 0 = point up. Left-facing views
## use the right-facing numbers, mirrored.

@export_group("The picture")
## How tall the sword is on screen, in tiles.
@export var picture_height_tiles: float = 0.9
## Where the grip is along the picture, from its tip (0) to its end (1).
@export var grip_fraction: float = 0.85
## Color of the stand-in blade used while the picture is missing.
@export var stand_in_color: Color = Color(1.0, 0.85, 0.4)
## How far toward or away from the camera the sword sits, so it goes in front
## of Ulun's body or behind it, in tiles.
@export var depth_shift_tiles: float = 0.3

@export_group("Held at his side: front")
@export var front_offset: Vector2 = Vector2(0.28, 0.45)
@export var front_roll: float = 20.0
@export var front_behind: bool = false
@export_group("Held at his side: back")
@export var back_offset: Vector2 = Vector2(0.28, 0.45)
@export var back_roll: float = 20.0
@export var back_behind: bool = true
@export_group("Held at his side: side")
@export var side_offset: Vector2 = Vector2(0.18, 0.42)
@export var side_roll: float = 28.0
@export var side_behind: bool = false
@export_group("Held at his side: front-side")
@export var front_side_offset: Vector2 = Vector2(0.24, 0.44)
@export var front_side_roll: float = 24.0
@export var front_side_behind: bool = false
@export_group("Held at his side: back-side")
@export var back_side_offset: Vector2 = Vector2(0.24, 0.44)
@export var back_side_roll: float = 24.0
@export var back_side_behind: bool = true

@export_group("Walking")
## How far the sword rolls from side to side with each step, in degrees.
@export var sway_roll_degrees: float = 14.0
## How far it bobs up and down, in tiles.
@export var sway_bob_tiles: float = 0.04

@export_group("Swinging")
## How long the sweep takes, in seconds.
@export var sweep_seconds: float = 0.22
## 1 = even speed; higher = fast at the start, slow at the end.
@export var sweep_ease: float = 2.0
## How wide the sweep is, in degrees (the fight's arc is in combat.tres).
@export var sweep_arc_degrees: float = 100.0
## How far the sword reaches out at mid-sweep, in tiles.
@export var sweep_reach_tiles: float = 0.45
## The trail the sweep leaves, and how long it takes to fade.
@export var trail_color: Color = Color(1.0, 0.82, 0.35, 0.55)
@export var trail_fade_seconds: float = 0.2


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "picture_height_tiles", 0.2, 3.0)
	_clamp_field(report, "grip_fraction", 0.0, 1.0)
	_clamp_field(report, "depth_shift_tiles", 0.0, 2.0)
	for view in ["front", "back", "side", "front_side", "back_side"]:
		_clamp_field(report, view + "_roll", -180.0, 180.0)
	_clamp_field(report, "sway_roll_degrees", 0.0, 90.0)
	_clamp_field(report, "sway_bob_tiles", 0.0, 0.5)
	_clamp_field(report, "sweep_seconds", 0.02, 2.0)
	_clamp_field(report, "sweep_ease", 1.0, 6.0)
	_clamp_field(report, "sweep_arc_degrees", 10.0, 360.0)
	_clamp_field(report, "sweep_reach_tiles", 0.0, 3.0)
	_clamp_field(report, "trail_fade_seconds", 0.0, 2.0)
	return report
