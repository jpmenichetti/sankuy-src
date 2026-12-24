class_name DialogConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the dialog box. Edit config/dialog.tres.

@export_group("Typing")
## How many characters appear per second. 0 shows a whole line at once.
@export var characters_per_second: float = 55.0
## A soft tick plays every this many characters typed.
@export var tick_every_characters: int = 3
## Volume of the tick, in decibels.
@export var tick_volume_db: float = -16.0

@export_group("Box")
## Height of the box, in pixels.
@export var box_height: float = 190.0
## Space between the box and the screen's edges, in pixels.
@export var box_margin: float = 28.0
## Size of the spoken text.
@export var text_size: int = 24
## Size of the speaker's name.
@export var speaker_size: int = 26
## Size of the name icons, in pixels.
@export var icon_size: int = 30

@export_group("Colors")
@export var box_color: Color = Color(0.07, 0.06, 0.09, 0.88)
@export var border_color: Color = Color(0.85, 0.72, 0.4, 1.0)
@export var text_color: Color = Color(0.96, 0.94, 0.88, 1.0)
@export var speaker_color: Color = Color(1.0, 0.85, 0.45, 1.0)
@export var choice_color: Color = Color(0.96, 0.94, 0.88, 1.0)
@export var choice_highlight_color: Color = Color(1.0, 0.85, 0.45, 1.0)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "characters_per_second", 0.0, 1000.0)
	_clamp_field(report, "tick_every_characters", 1, 50)
	_clamp_field(report, "tick_volume_db", -60.0, 12.0)
	_clamp_field(report, "box_height", 80.0, 500.0)
	_clamp_field(report, "box_margin", 0.0, 200.0)
	_clamp_field(report, "text_size", 10, 64)
	_clamp_field(report, "speaker_size", 10, 64)
	_clamp_field(report, "icon_size", 10, 96)
	return report
