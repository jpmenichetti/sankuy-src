class_name PuzzleConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the shrine's door, its rooms and the watching statues.
## Edit config/puzzle.tres. Tiles and seconds.

@export_group("The two-eyed door")
## How long both eyes must be in the gold cone at once.
@export var eyes_together_seconds: float = 0.6
## How long an eye stays open after the cone leaves it.
@export var eye_linger_seconds: float = 0.7
## Where the middle of an eye is, and how big it is.
@export var eye_height_tiles: float = 1.55
@export var eye_size_tiles: float = 1.3
## How long the jaws take to open.
@export var mouth_open_seconds: float = 1.6
## The hint comes after this long near the closed door, counted from the first
## time an eye shut again.
@export var hint_after_seconds: float = 45.0
@export var hint_near_tiles: float = 9.0

@export_group("The pillar and its button")
@export var pillar_height_tiles: float = 1.9
@export var pillar_width_tiles: float = 0.92
## How long the pillar takes to go into the ground, and the button to sink.
@export var pillar_sink_seconds: float = 1.6
## How long the view stays after the door or the pillar has finished moving.
@export var cue_settle_seconds: float = 0.6
@export var button_press_seconds: float = 0.15
## The button's stone, the bare soil around it, and how near its middle Ulun
## must stand.
@export var button_radius_tiles: float = 0.42
@export var button_color: Color = Color(1.9, 1.8, 1.55)
@export var button_soil_color: Color = Color(1.0, 0.8, 0.6)

@export_group("The hidden writing")
@export var writing_height_tiles: float = 1.5
## How much lighter than the other walls its stone is (0 to 1).
@export var writing_wall_lighter: float = 0.12
## How long letters take to appear in the cone and to go.
@export var writing_fade_seconds: float = 0.35
## How long a line takes to fill with light when it is read.
@export var writing_fill_seconds: float = 1.4
## The gold cone must show this share of the wall before the scene starts.
@export var writing_notice_share: float = 0.25
## How long the middle of the cone must rest on the scratched line, and how
## many degrees off the middle still count.
@export var scratched_hold_seconds: float = 0.8
@export var scratched_degrees: float = 28.0
## How long a full hold takes to drain away again after the cone leaves, and how
## bright the eye is as soon as it is found (0 to 1).
@export var scratched_drain_seconds: float = 2.0
@export var scratched_first_glow: float = 0.45

@export_group("The watching statues")
@export var statue_height_tiles: float = 1.45
## How far the lifted blade moves the picture's middle, as a share of its width.
@export var statue_blade_shift: float = 0.178
## A statue changes only after it has been out of the cone this long.
@export var statue_unseen_seconds: float = 0.25
## How long a statue shows each of the pictures between two poses, and how far
## it shakes meanwhile.
@export var statue_step_seconds: float = 0.11
@export var statue_shake_tiles: float = 0.012
## Half the width of a statue, for telling whether the cone touches it.
@export var statue_half_width_tiles: float = 0.45
## How bright a statue is far from the light Ulun carries (0 to 1), how bright
## one in the cone is at least, and how long going from dark to bright takes.
@export var statue_dark: float = 0.06
@export var statue_seen: float = 0.8
@export var statue_light_seconds: float = 0.25
## How long after the scrape Ulun turns round, and how long he looks before he speaks.
@export var hall_turn_seconds: float = 0.7
@export var hall_look_seconds: float = 1.3


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "eyes_together_seconds", 0.0, 5.0)
	_clamp_field(report, "eye_linger_seconds", 0.0, 5.0)
	_clamp_field(report, "eye_height_tiles", 0.2, 5.0)
	_clamp_field(report, "eye_size_tiles", 0.2, 4.0)
	_clamp_field(report, "mouth_open_seconds", 0.0, 10.0)
	_clamp_field(report, "hint_after_seconds", 1.0, 600.0)
	_clamp_field(report, "hint_near_tiles", 1.0, 50.0)
	# Lower than what the cone sees over, it would hide nothing.
	_clamp_field(report, "pillar_height_tiles", 0.7, 5.0)
	_clamp_field(report, "pillar_width_tiles", 0.8, 0.98)
	_clamp_field(report, "pillar_sink_seconds", 0.05, 10.0)
	_clamp_field(report, "cue_settle_seconds", 0.0, 5.0)
	_clamp_field(report, "button_press_seconds", 0.0, 3.0)
	_clamp_field(report, "button_radius_tiles", 0.2, 0.6)
	_clamp_field(report, "writing_height_tiles", 0.5, 4.0)
	_clamp_field(report, "writing_wall_lighter", 0.0, 1.0)
	_clamp_field(report, "writing_fade_seconds", 0.01, 5.0)
	_clamp_field(report, "writing_fill_seconds", 0.01, 10.0)
	_clamp_field(report, "writing_notice_share", 0.01, 1.0)
	_clamp_field(report, "scratched_hold_seconds", 0.1, 10.0)
	_clamp_field(report, "scratched_degrees", 1.0, 45.0)
	_clamp_field(report, "scratched_drain_seconds", 0.1, 30.0)
	_clamp_field(report, "scratched_first_glow", 0.0, 1.0)
	_clamp_field(report, "statue_height_tiles", 0.5, 4.0)
	_clamp_field(report, "statue_blade_shift", -0.5, 0.5)
	_clamp_field(report, "statue_unseen_seconds", 0.0, 5.0)
	_clamp_field(report, "statue_step_seconds", 0.01, 2.0)
	_clamp_field(report, "statue_shake_tiles", 0.0, 0.2)
	_clamp_field(report, "statue_half_width_tiles", 0.0, 2.0)
	_clamp_field(report, "statue_dark", 0.0, 1.0)
	_clamp_field(report, "statue_seen", 0.0, 1.0)
	_clamp_field(report, "statue_light_seconds", 0.01, 5.0)
	_clamp_field(report, "hall_turn_seconds", 0.0, 5.0)
	_clamp_field(report, "hall_look_seconds", 0.0, 10.0)
	return report
