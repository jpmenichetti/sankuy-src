class_name NpcConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for villagers and talking. Edit config/npc.tres.

@export_group("Talking")
## How close Ulun must stand to talk, in tiles.
@export var talk_range_tiles: float = 1.6
## How far from the direction Ulun looks a villager may be and still be
## talked to, in degrees.
@export var talk_angle_degrees: float = 70.0
## A named person's icon and name show above them this close and inside the
## cone, and fade in and out in this many seconds.
@export var label_range_tiles: float = 4.0
@export var label_fade_seconds: float = 0.2

@export_group("Look")
## Height of a villager on screen, in tiles (1.0 is as tall as Ulun).
@export var height_tiles: float = 1.15
## A small idle bob: how often it repeats per second, how high it lifts in
## tiles, and how much it squashes.
@export var bob_hz: float = 0.45
@export var bob_height_tiles: float = 0.03
@export var bob_squash: float = 0.015
## Gap between a villager's head and the talk prompt, in pixels.
@export var prompt_gap_pixels: float = 10.0
## Size of the talk prompt text, in pixels.
@export var prompt_size: int = 22
## Colors of the stand-in capsule used while a villager's picture is missing.
@export var stand_in_color: Color = Color(0.75, 0.6, 0.35)


@export_group("Crowd")
## How fast a walking villager goes (tiles per second), how close Ulun may come
## before it stops, how close before it steps aside, and how often and how long
## it pauses (seconds).
@export var walk_speed_tiles: float = 0.9
@export var stop_distance_tiles: float = 2.4
@export var yield_distance_tiles: float = 1.2
@export var pause_chance: float = 0.35
@export var pause_seconds_min: float = 1.0
@export var pause_seconds_max: float = 3.5
## Walking animation speed (frames per second).
@export var walk_fps: float = 6.0
## How far (a share of the color wheel) a pixel's hue may be from the key green
## or blue and still be recolored. 0.14 is about 50 degrees (the scarf shades toward olive).
@export var recolor_tolerance: float = 0.14

@export_group("Errands")
## A villager who walks somewhere for the story: how fast (tiles per second;
## Ulun goes 4), and how near Ulun must be, right in the way, to stop it.
@export var errand_speed_tiles: float = 3.6
@export var errand_gap_tiles: float = 0.95
## Its hop while it has no walking pictures: hops per second and height in tiles.
@export var walk_hop_hz: float = 3.2
@export var walk_hop_tiles: float = 0.09


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "talk_range_tiles", 0.5, 6.0)
	_clamp_field(report, "talk_angle_degrees", 10.0, 180.0)
	_clamp_field(report, "label_range_tiles", 0.5, 12.0)
	_clamp_field(report, "label_fade_seconds", 0.0, 3.0)
	_clamp_field(report, "height_tiles", 0.3, 3.0)
	_clamp_field(report, "bob_hz", 0.0, 4.0)
	_clamp_field(report, "bob_height_tiles", 0.0, 0.3)
	_clamp_field(report, "bob_squash", 0.0, 0.2)
	_clamp_field(report, "prompt_gap_pixels", 0.0, 200.0)
	_clamp_field(report, "prompt_size", 8, 64)
	_clamp_field(report, "walk_speed_tiles", 0.1, 4.0)
	_clamp_field(report, "errand_speed_tiles", 0.5, 8.0)
	_clamp_field(report, "errand_gap_tiles", 0.3, 3.0)
	_clamp_field(report, "walk_hop_hz", 0.0, 10.0)
	_clamp_field(report, "walk_hop_tiles", 0.0, 0.5)
	_clamp_field(report, "stop_distance_tiles", 0.5, 8.0)
	_clamp_field(report, "yield_distance_tiles", 0.3, 4.0)
	_clamp_field(report, "pause_chance", 0.0, 1.0)
	_clamp_field(report, "pause_seconds_min", 0.0, 20.0)
	_clamp_field(report, "pause_seconds_max", 0.0, 30.0)
	_clamp_field(report, "walk_fps", 1.0, 30.0)
	_clamp_field(report, "recolor_tolerance", 0.01, 0.25)
	return report
