class_name CameraConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the camera. Edit config/camera.tres.

## How much of the world fits on screen (the orthographic size). Smaller
## zooms in.
@export var orthographic_size: float = 16.0
## How quickly the camera catches up with Ulun (higher is snappier).
@export var follow_speed: float = 6.0
## How far the camera leans toward where Ulun looks, in tiles.
@export var lead_tiles: float = 1.0
## Turn of the camera around the vertical axis, in degrees.
@export var yaw_degrees: float = 45.0
## Tilt of the camera, in degrees (negative looks down).
@export var pitch_degrees: float = -35.264
## How far the camera sits from what it follows, in tiles.
@export var distance_tiles: float = 30.0

## The camera shake of a tremor: how long it lasts and how far the picture
## moves at its strongest, in tiles. The cone and the sight don't move.
@export var shake_seconds: float = 1.2
@export var shake_tiles: float = 0.3

## The look-at cue (a wall opening): how long the camera holds on the spot, how
## far the wall shakes in tiles, and how long it shakes before it slides down.
@export var look_hold_seconds: float = 2.0
@export var look_shake_tiles: float = 0.06
@export var look_shake_seconds: float = 0.8


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "orthographic_size", 2.0, 80.0)
	_clamp_field(report, "follow_speed", 0.5, 60.0)
	_clamp_field(report, "lead_tiles", 0.0, 6.0)
	_clamp_field(report, "yaw_degrees", -360.0, 360.0)
	_clamp_field(report, "pitch_degrees", -89.0, -5.0)
	_clamp_field(report, "distance_tiles", 5.0, 100.0)
	_clamp_field(report, "shake_seconds", 0.0, 10.0)
	_clamp_field(report, "shake_tiles", 0.0, 3.0)
	_clamp_field(report, "look_hold_seconds", 0.0, 10.0)
	_clamp_field(report, "look_shake_tiles", 0.0, 0.5)
	_clamp_field(report, "look_shake_seconds", 0.0, 5.0)
	return report
