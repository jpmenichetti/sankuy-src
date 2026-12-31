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
## Width of a speech bubble, in pixels.
@export var bubble_width: float = 640.0
## Gap between a speaker's head and the bubble's pointer, in pixels.
@export var bubble_gap: float = 14.0
## Height of the pointer under a bubble, in pixels.
@export var pointer_height: float = 18.0
## Space kept between a bubble and the screen's edges, in pixels.
@export var box_margin: float = 28.0
## Size of the "how to continue" hint at the bubble's corner.
@export var hint_size: int = 15
## Size of the spoken text.
@export var text_size: int = 24
## Size of the speaker's name.
@export var speaker_size: int = 26
## Size of the name icons, in pixels.
@export var icon_size: int = 30
## Size of the speaker's icon beside the name, in pixels.
@export var speaker_icon_size: int = 68
## The first time someone speaks, how long their icon takes to travel from
## their head to the bubble, and how much larger it is on the way.
@export var icon_pop_seconds: float = 0.8
@export var icon_pop_scale: float = 1.3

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
	_clamp_field(report, "bubble_width", 240.0, 2000.0)
	_clamp_field(report, "bubble_gap", 0.0, 200.0)
	_clamp_field(report, "pointer_height", 0.0, 80.0)
	_clamp_field(report, "hint_size", 8, 40)
	_clamp_field(report, "box_margin", 0.0, 200.0)
	_clamp_field(report, "text_size", 10, 64)
	_clamp_field(report, "speaker_size", 10, 64)
	_clamp_field(report, "icon_size", 10, 96)
	_clamp_field(report, "speaker_icon_size", 10, 192)
	_clamp_field(report, "icon_pop_seconds", 0.0, 5.0)
	_clamp_field(report, "icon_pop_scale", 0.5, 4.0)
	return report
