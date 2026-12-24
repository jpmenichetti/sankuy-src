class_name NpcConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for villagers and talking. Edit config/npc.tres.

@export_group("Talking")
## How close Ulun must stand to talk, in tiles.
@export var talk_range_tiles: float = 1.6
## How far from the direction Ulun looks a villager may be and still be
## talked to, in degrees.
@export var talk_angle_degrees: float = 70.0

@export_group("Look")
## Height of a villager on screen, in tiles (1.0 is as tall as Ulun).
@export var height_tiles: float = 1.15
## A small idle bob: how often it repeats per second, how high it lifts in
## tiles, and how much it squashes.
@export var bob_hz: float = 0.45
@export var bob_height_tiles: float = 0.03
@export var bob_squash: float = 0.015
## How high above a villager's feet the talk prompt floats, in tiles.
@export var prompt_height_tiles: float = 1.5
## Size of the talk prompt text, in pixels.
@export var prompt_size: int = 22
## Colors of the stand-in capsule used while a villager's picture is missing.
@export var stand_in_color: Color = Color(0.75, 0.6, 0.35)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "talk_range_tiles", 0.5, 6.0)
	_clamp_field(report, "talk_angle_degrees", 10.0, 180.0)
	_clamp_field(report, "height_tiles", 0.3, 3.0)
	_clamp_field(report, "bob_hz", 0.0, 4.0)
	_clamp_field(report, "bob_height_tiles", 0.0, 0.3)
	_clamp_field(report, "bob_squash", 0.0, 0.2)
	_clamp_field(report, "prompt_height_tiles", 0.5, 4.0)
	_clamp_field(report, "prompt_size", 8, 64)
	return report
