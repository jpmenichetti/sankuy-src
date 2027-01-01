class_name TitleConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the title screen. Edit config/title.tres.

@export_group("Look")
@export var background: Color = Color(0.05, 0.07, 0.06, 1.0)
## Size of "Sankuy" and of the line under it, in pixels.
@export var name_size: int = 130
@export var subtitle_size: int = 34
@export var name_color: Color = Color(1.0, 0.85, 0.45, 1.0)
@export var subtitle_color: Color = Color(0.96, 0.94, 0.88, 1.0)
## How far down the screen the title starts, as a share of the screen's height.
@export var title_top: float = 0.05

@export_group("Valley")
## How far each layer drifts to either side, in pixels, and the seconds one
## full sway takes.
@export var drift_sky: float = 3.0
@export var drift_hills: float = 6.0
@export var drift_village: float = 9.0
@export var drift_foreground: float = 14.0
@export var drift_seconds: float = 24.0
## How much larger than the window the layers are drawn, to have room to drift
## (0.03 = 3%).
@export var overscan: float = 0.03

@export_group("Story")
## The grey of the sick fields, how much of it shows, and how ragged the edges
## of a patch are (0 = smooth).
@export var patch_grey: Color = Color(0.62, 0.62, 0.6, 1.0)
@export var patch_strength: float = 0.82
@export var patch_unevenness: float = 0.45
## How much the breathing hills rise (0.015 = 1.5%) and the seconds of a breath.
@export var breath_share: float = 0.015
@export var breath_seconds: float = 8.0

@export_group("Eye")
## Whether the title has its eye.
@export var eye_enabled: bool = true
## Its width and line thickness, as shares of the name's size.
@export var eye_size: float = 0.155
@export var eye_line: float = 0.026
## Its middle: how far across the letter (0 to 1), and how far above the
## baseline as a share of the name's size.
@export var eye_across: float = 0.5
@export var eye_up: float = 0.29
## How far the pupil looks, as a share of the eye's width.
@export var eye_look: float = 0.09
@export var blink_min_seconds: float = 8.0
@export var blink_max_seconds: float = 20.0
@export var blink_seconds: float = 0.22

@export_group("Leaving")
## Seconds for the eye to close on Quit and New game, and for the plain fade
## of Continue. 0 acts at once.
@export var close_seconds: float = 0.8
@export var continue_seconds: float = 0.4

@export_group("Cone")
## Half the cone's width, and how wide its soft edge is, in degrees.
@export var cone_half_degrees: float = 11.0
@export var cone_edge_degrees: float = 2.0
## Seconds to turn to another option.
@export var turn_seconds: float = 0.3
## Before any input it glances this far to either side, once every so often.
@export var glance_degrees: float = 2.0
@export var glance_seconds: float = 5.0
## Outside the cone: how blurred (a mip level of the screen), how much less
## colorful, and how far toward the pale tone (all 0 = as painted).
@export var blur_level: float = 1.8
@export var desaturation: float = 0.15
@export var paleness: float = 0.3
@export var pale_tone: Color = Color(0.6, 0.65, 0.78, 1.0)
## Inside: the tint before the sword and after it, how strongly it colors the
## picture, and how much of its own light it adds.
@export var cone_pale: Color = Color(0.55, 0.78, 1.0, 1.0)
@export var cone_gold: Color = Color(1.0, 0.7, 0.1, 1.0)
@export var tint_strength: float = 0.35
@export var lift: float = 0.13

@export_group("List")
## Width of a choice and of the "Start over?" question, in pixels.
@export var list_width: float = 600.0
## Height of one choice and the space between two, in pixels.
@export var row_height: float = 60.0
@export var row_spacing: int = 8
## Size of the choices' words and of the question, in pixels.
@export var item_size: int = 42
@export var question_size: int = 40
## Size of the saved place's icon, in pixels.
@export var icon_size: int = 46
## Space between the pieces of a choice, in pixels.
@export var piece_spacing: int = 12
@export var text_color: Color = Color(0.96, 0.94, 0.88, 1.0)
@export var disabled_color: Color = Color(0.36, 0.35, 0.34, 1.0)
## The soft dark shadow under every word.
@export var shadow_color: Color = Color(0.0, 0.0, 0.0, 0.6)
@export var shadow_offset: int = 3
@export var shadow_size: int = 8

@export_group("Selected choice")
## How much the selected choice grows (1.08 = 8%).
@export var selected_scale: float = 1.08
## How strong the other choices are (1 = full).
@export var unselected_alpha: float = 0.7
## The light behind the selected choice and its words: pale before the sword,
## gold after it. The alpha is how strong the light is.
@export var glow_pale: Color = Color(0.86, 0.9, 1.0, 0.3)
@export var glow_gold: Color = Color(1.0, 0.76, 0.3, 0.34)
@export var words_pale: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var words_gold: Color = Color(1.0, 0.87, 0.5, 1.0)
## The light's size: extra width beside the words in pixels, and its height as
## a multiple of a choice's height.
@export var glow_margin: float = 90.0
@export var glow_height: float = 1.5

@export_group("Fade in")
## Seconds from black to the screen. Any button skips it.
@export var fade_seconds: float = 1.5

@export_group("Ash")
@export var ash_count: int = 20
@export var ash_color: Color = Color(0.72, 0.72, 0.72, 0.4)
## A flake's width, in pixels, from smallest to largest.
@export var ash_size_min: float = 4.0
@export var ash_size_max: float = 11.0
## How fast a flake falls, in pixels a second.
@export var ash_fall_min: float = 8.0
@export var ash_fall_max: float = 22.0
## How fast the air carries all flakes sideways, and how far each one sways,
## in pixels (a second).
@export var ash_drift: float = 6.0
@export var ash_sway: float = 10.0
## How fast a flake swings from side to side.
@export var ash_sway_speed: float = 0.6


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "name_size", 16, 240)
	_clamp_field(report, "subtitle_size", 10, 96)
	_clamp_field(report, "title_top", 0.0, 0.4)
	_clamp_field(report, "list_width", 200.0, 1200.0)
	_clamp_field(report, "row_height", 24.0, 160.0)
	_clamp_field(report, "row_spacing", 0, 60)
	_clamp_field(report, "item_size", 10, 72)
	_clamp_field(report, "question_size", 10, 72)
	_clamp_field(report, "icon_size", 8, 128)
	_clamp_field(report, "piece_spacing", 0, 60)
	_clamp_field(report, "shadow_offset", 0, 20)
	_clamp_field(report, "shadow_size", 0, 30)
	_clamp_field(report, "selected_scale", 1.0, 1.5)
	_clamp_field(report, "unselected_alpha", 0.3, 1.0)
	_clamp_field(report, "glow_margin", 0.0, 400.0)
	_clamp_field(report, "glow_height", 0.5, 4.0)
	_clamp_field(report, "fade_seconds", 0.0, 10.0)
	_clamp_field(report, "ash_count", 0, 200)
	_clamp_field(report, "ash_size_min", 1.0, 64.0)
	_clamp_field(report, "ash_size_max", 1.0, 64.0)
	_clamp_field(report, "ash_fall_min", 0.0, 400.0)
	_clamp_field(report, "ash_fall_max", 0.0, 400.0)
	_clamp_field(report, "ash_drift", -200.0, 200.0)
	_clamp_field(report, "ash_sway", 0.0, 200.0)
	_clamp_field(report, "ash_sway_speed", 0.0, 10.0)
	for field in ["drift_sky", "drift_hills", "drift_village", "drift_foreground"]:
		_clamp_field(report, field, 0.0, 100.0)
	_clamp_field(report, "drift_seconds", 1.0, 600.0)
	_clamp_field(report, "overscan", 0.0, 0.2)
	_clamp_field(report, "cone_half_degrees", 2.0, 60.0)
	_clamp_field(report, "cone_edge_degrees", 0.1, 30.0)
	_clamp_field(report, "turn_seconds", 0.0, 2.0)
	_clamp_field(report, "glance_degrees", 0.0, 20.0)
	_clamp_field(report, "glance_seconds", 0.5, 60.0)
	_clamp_field(report, "blur_level", 0.0, 6.0)
	_clamp_field(report, "desaturation", 0.0, 1.0)
	_clamp_field(report, "paleness", 0.0, 1.0)
	_clamp_field(report, "tint_strength", 0.0, 1.0)
	_clamp_field(report, "lift", 0.0, 0.5)
	_clamp_field(report, "patch_strength", 0.0, 1.0)
	_clamp_field(report, "patch_unevenness", 0.0, 2.0)
	_clamp_field(report, "breath_share", 0.0, 0.1)
	_clamp_field(report, "breath_seconds", 1.0, 120.0)
	_clamp_field(report, "eye_size", 0.05, 0.6)
	_clamp_field(report, "eye_line", 0.01, 0.15)
	_clamp_field(report, "eye_across", 0.0, 1.0)
	_clamp_field(report, "eye_up", -0.5, 1.0)
	_clamp_field(report, "eye_look", 0.0, 0.25)
	_clamp_field(report, "blink_min_seconds", 0.5, 120.0)
	_clamp_field(report, "blink_max_seconds", blink_min_seconds, 120.0)
	_clamp_field(report, "blink_seconds", 0.05, 2.0)
	_clamp_field(report, "close_seconds", 0.0, 5.0)
	_clamp_field(report, "continue_seconds", 0.0, 5.0)
	return report
