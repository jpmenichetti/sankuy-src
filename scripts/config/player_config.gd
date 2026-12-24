class_name PlayerConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the player character. Edit config/player.tres.

## Walking speed in world units (tiles) per second.
@export var move_speed: float = 4.0
## Radius of Ulun's body, in tiles. Keep it under 0.5 so one-tile gaps stay open.
@export var body_radius: float = 0.35
## Height of Ulun's body, in tiles.
@export var body_height: float = 1.6

@export_group("Looking")
## Right-stick push (0 to 1) below which the stick is ignored.
@export var look_deadzone: float = 0.25
## How fast the look direction turns toward its target (higher is snappier).
@export var turn_speed: float = 18.0
## When the stick snaps back to center, samples are ignored while its push
## drops by more than this share per frame. Keeps the cone from flipping.
@export var springback_drop: float = 0.35
## Mouse movement in pixels that makes the mouse take over from the gamepad.
@export var mouse_takeover_pixels: float = 6.0
## Cursor spots closer than this to Ulun, in tiles, are ignored.
@export var mouse_min_radius_tiles: float = 0.6
## Degrees past a view boundary needed before Ulun's picture changes.
@export var facing_hysteresis_degrees: float = 10.0

@export_group("Drawing")
## How tall Ulun's picture is, in tiles.
@export var sprite_height_tiles: float = 1.4
## Frames per second of the side walk cycle.
@export var walk_fps: float = 9.0
## Height of the walking bob in front and back views, in tiles.
@export var bob_amplitude: float = 0.06
## How much Ulun squashes and stretches with each step in views that have
## no drawn walk cycle (0 = not at all, 0.1 = a tenth of his height).
@export var walk_squash: float = 0.06
## Bobs per second.
@export var bob_hz: float = 2.0


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "move_speed", 0.5, 20.0)
	_clamp_field(report, "body_radius", 0.1, 0.49)
	_clamp_field(report, "body_height", 0.6, 3.0)
	_clamp_field(report, "look_deadzone", 0.0, 0.9)
	_clamp_field(report, "turn_speed", 1.0, 100.0)
	_clamp_field(report, "springback_drop", 0.05, 1.0)
	_clamp_field(report, "mouse_takeover_pixels", 0.0, 100.0)
	_clamp_field(report, "mouse_min_radius_tiles", 0.0, 3.0)
	_clamp_field(report, "facing_hysteresis_degrees", 0.0, 40.0)
	_clamp_field(report, "sprite_height_tiles", 0.5, 4.0)
	_clamp_field(report, "walk_fps", 1.0, 30.0)
	_clamp_field(report, "bob_amplitude", 0.0, 0.3)
	_clamp_field(report, "walk_squash", 0.0, 0.3)
	_clamp_field(report, "bob_hz", 0.1, 10.0)
	return report
