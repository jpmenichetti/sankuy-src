class_name HerdConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for a herd of deer that fights in steps, and for the first
## stag's scene. Edit config/herd.tres. Tiles, tiles per second and seconds.

@export_group("Joining the fight")
## The least time between the start of two charges.
@export var charge_gap_seconds: float = 1.2
## With no crash for this long, the next deer joins anyway.
@export var no_crash_seconds: float = 12.0

@export_group("Circling")
## How far from Ulun the circling deer stays.
@export var circle_radius_tiles: float = 5.5
@export var circle_speed: float = 2.6
## Its speed while it gets out of the cone.
@export var circle_hurry_speed: float = 7.0
## How far past the cone's edge it stays, in degrees.
@export var circle_margin_degrees: float = 18.0

@export_group("Once healed")
## How fast a healed deer walks to where it waits and gathers, and runs off.
@export var calm_speed: float = 3.2
@export var leave_speed: float = 6.0
## A deer that isn't where it should be after this long is put there.
@export var errand_seconds: float = 7.0
## How long the herd looks back at Ulun before it leaves.
@export var look_back_seconds: float = 2.0
## How long the camera shows what they leave behind.
@export var door_look_seconds: float = 3.0

@export_group("The first stag")
## How long the gold cone must rest on what Ulun is looking for.
@export var look_rest_seconds: float = 0.5
## After this long he turns to it by himself.
@export var look_limit_seconds: float = 12.0
## Seconds between two scrapes of a hoof while he looks.
@export var look_sound_seconds: float = 1.3
## How long a healed stag looks at Ulun before it bolts, and how long after
## the last hit its scene starts.
@export var heal_look_seconds: float = 1.1
@export var heal_scene_seconds: float = 2.2


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "charge_gap_seconds", 0.0, 10.0)
	_clamp_field(report, "no_crash_seconds", 1.0, 120.0)
	_clamp_field(report, "circle_radius_tiles", 1.5, 20.0)
	_clamp_field(report, "circle_speed", 0.1, 20.0)
	_clamp_field(report, "circle_hurry_speed", 0.1, 20.0)
	_clamp_field(report, "circle_margin_degrees", 0.0, 90.0)
	_clamp_field(report, "calm_speed", 0.5, 20.0)
	_clamp_field(report, "leave_speed", 0.5, 20.0)
	_clamp_field(report, "errand_seconds", 1.0, 60.0)
	_clamp_field(report, "look_back_seconds", 0.0, 10.0)
	_clamp_field(report, "door_look_seconds", 0.1, 10.0)
	_clamp_field(report, "look_rest_seconds", 0.0, 5.0)
	_clamp_field(report, "look_limit_seconds", 1.0, 120.0)
	_clamp_field(report, "look_sound_seconds", 0.2, 10.0)
	_clamp_field(report, "heal_look_seconds", 0.0, 5.0)
	_clamp_field(report, "heal_scene_seconds", 0.0, 10.0)
	return report
