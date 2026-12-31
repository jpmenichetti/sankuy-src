class_name ObjectiveConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the objective line and its red marker. Edit
## config/objective.tres. Sizes are written for a 1280 x 720 screen; the game
## scales them with the window.

## Size of the objective text, in pixels, and the space between it and the
## screen's top and right edges.
@export var text_size: int = 30
## Size of a name's icon inside the line, in pixels.
@export var icon_size: int = 40
@export var text_margin: int = 16
## Space between the screen's top and the line, in pixels (clear of the map name).
@export var text_top: int = 64
## Width of the line before it wraps, in pixels.
@export var text_width: int = 520
## The marker: its size in pixels, its color, and how it bobs (pixels up and
## down, times per second).
@export var marker_size: float = 26.0
@export var marker_color: Color = Color(0.95, 0.12, 0.1)
@export var bob_pixels: float = 8.0
@export var bob_hz: float = 0.7
## How far from the screen's edge the marker stops when its target is out of
## view, in pixels.
@export var edge_margin: float = 56.0
## How far above the target's tile the marker floats, in tiles.
@export var height_tiles: float = 1.6
@export_group("Heading")
## Size of the words above the goal, in pixels.
@export var heading_size: int = 22
@export_group("A new goal")
## How far the text slides in from, in pixels, and how long it takes.
@export var slide_pixels: float = 60.0
@export var slide_seconds: float = 0.4
## The color it arrives in, and how long it takes to settle.
@export var highlight_color: Color = Color(1.6, 1.5, 0.9)
@export var highlight_seconds: float = 1.4
## How much bigger the marker swells once (0.6 is 60%), and for how long.
@export var pulse_size: float = 0.6
@export var pulse_seconds: float = 0.7


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "text_size", 8, 96)
	_clamp_field(report, "icon_size", 8, 128)
	_clamp_field(report, "text_margin", 0, 200)
	_clamp_field(report, "text_top", 0, 400)
	_clamp_field(report, "text_width", 100, 1200)
	_clamp_field(report, "marker_size", 6.0, 120.0)
	_clamp_field(report, "bob_pixels", 0.0, 40.0)
	_clamp_field(report, "bob_hz", 0.0, 4.0)
	_clamp_field(report, "edge_margin", 0.0, 200.0)
	_clamp_field(report, "height_tiles", 0.0, 5.0)
	_clamp_field(report, "heading_size", 8, 72)
	_clamp_field(report, "slide_pixels", 0.0, 400.0)
	_clamp_field(report, "slide_seconds", 0.05, 3.0)
	_clamp_field(report, "highlight_seconds", 0.05, 5.0)
	_clamp_field(report, "pulse_size", 0.0, 3.0)
	_clamp_field(report, "pulse_seconds", 0.05, 3.0)
	return report
