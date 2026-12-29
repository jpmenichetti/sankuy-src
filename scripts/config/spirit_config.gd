class_name SpiritConfig
extends "res://scripts/config/config_base.gd"
## How Kalunuyki's spirit and the sword's eye show while he speaks. Edit
## config/spirit.tres. Where the eye is on the sword is in sword_look.tres.

const CHOICES := ["figure", "glow", "off"]

@export_group("The switch")
## "figure": he appears and the sword's eye glows. "glow": only the eye.
## "off": only his voice in the bubble.
@export var show: String = "figure"

@export_group("The figure")
## How solid he is. Never fully solid, so the ground always shows through.
@export_range(0.05, 0.85) var opacity: float = 0.5
## How solid he is on a line marked `@spirit faint`.
@export_range(0.02, 0.85) var faint_opacity: float = 0.24
## On a line marked `@spirit afraid`: how little of him is left at the lowest,
## and how long one flicker takes.
@export_range(0.0, 1.0) var flicker_low: float = 0.15
@export var flicker_seconds: float = 0.5
## His height next to Ulun's.
@export var height_share: float = 1.15
## The share of his picture, from the bottom, that dissolves into mist.
@export var mist_share: float = 0.38
## How fast the mist drifts.
@export var mist_speed: float = 0.25
## How far he floats up and down, in tiles, and how long one float takes.
@export var float_tiles: float = 0.05
@export var float_seconds: float = 3.6
## How far off the ground he hangs, in tiles.
@export var lift_tiles: float = 0.08
@export var fade_in_seconds: float = 0.9
@export var fade_out_seconds: float = 0.9
## Color of the plain shape used until his pictures arrive.
@export var stand_in_color: Color = Color(0.66, 0.81, 0.95)

@export_group("Where he floats")
## How far to Ulun's side, and how far behind him, in tiles.
@export var shoulder_tiles: float = 0.72
@export var behind_tiles: float = 0.35
## Half the width he needs between walls and people, in tiles.
@export var half_width_tiles: float = 0.32
## How far sideways Ulun's look may point (0 to 1) and still count as straight,
## which leaves him at the shoulder he is at.
@export var straight_look: float = 0.25
## About how long he takes to drift to a new spot.
@export var move_seconds: float = 0.3

@export_group("The sword's eye")
@export var glow_color: Color = Color(1.0, 0.8, 0.35)
## How far the glow reaches from the eye, in tiles.
@export var glow_radius_tiles: float = 0.3
@export var glow_strength: float = 0.85
## Its strength on a line marked `@spirit faint`.
@export var glow_faint_strength: float = 0.35
@export var glow_fade_seconds: float = 0.35
## In the views from behind the eye is turned away: a ring around its stone, at
## this share of the glow.
@export var glow_back_share: float = 0.6


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	if not show in CHOICES:
		report.append("show: \"%s\" is not figure, glow or off, using figure" % show)
		show = "figure"
	_clamp_field(report, "opacity", 0.05, 0.85)
	_clamp_field(report, "faint_opacity", 0.02, 0.85)
	_clamp_field(report, "flicker_low", 0.0, 1.0)
	_clamp_field(report, "flicker_seconds", 0.05, 10.0)
	_clamp_field(report, "height_share", 0.5, 2.0)
	_clamp_field(report, "mist_share", 0.0, 1.0)
	_clamp_field(report, "mist_speed", 0.0, 5.0)
	_clamp_field(report, "float_tiles", 0.0, 0.5)
	_clamp_field(report, "float_seconds", 0.2, 30.0)
	_clamp_field(report, "lift_tiles", 0.0, 1.0)
	_clamp_field(report, "fade_in_seconds", 0.0, 10.0)
	_clamp_field(report, "fade_out_seconds", 0.0, 10.0)
	_clamp_field(report, "shoulder_tiles", 0.2, 3.0)
	_clamp_field(report, "behind_tiles", 0.05, 3.0)
	_clamp_field(report, "half_width_tiles", 0.0, 1.0)
	_clamp_field(report, "straight_look", 0.0, 0.9)
	_clamp_field(report, "move_seconds", 0.0, 5.0)
	_clamp_field(report, "glow_radius_tiles", 0.02, 2.0)
	_clamp_field(report, "glow_strength", 0.0, 3.0)
	_clamp_field(report, "glow_faint_strength", 0.0, 3.0)
	_clamp_field(report, "glow_fade_seconds", 0.0, 5.0)
	_clamp_field(report, "glow_back_share", 0.0, 1.0)
	return report
