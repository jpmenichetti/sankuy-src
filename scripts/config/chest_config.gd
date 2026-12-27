class_name ChestConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the heart chests. Edit config/chest.tres.
## Times are seconds since Interact was pressed; sizes are in tiles.

@export_group("Look")
## Height of the chest's picture (with the lid open).
@export var height_tiles: float = 1.1
## Color of the chest while it has no picture.
@export var placeholder_color: Color = Color(0.5, 0.5, 0.54)

@export_group("When things happen")
## The chest rattles until now, and then the lid opens.
@export var rattle_end: float = 0.4
@export var lid_end: float = 0.7
## The heart rises, floats and beats once, and flies to the hearts row.
@export var rise_end: float = 1.5
@export var beat_end: float = 1.8
@export var fly_end: float = 2.2
## The hearts are full again and Ulun can move.
@export var finish: float = 2.5

@export_group("Movement")
## How many times the chest rattles, and how far to each side.
@export var rattles: int = 2
@export var rattle_tiles: float = 0.05
## How much the chest stretches as the lid opens (0 = not at all).
@export var lid_bounce: float = 0.12
## How far the heart rises above the chest, and how big it is.
@export var rise_tiles: float = 1.0
@export var heart_tiles: float = 0.5
## How much the heart grows when it beats.
@export var beat_size: float = 0.35
@export var glow_color: Color = Color(1.0, 0.8, 0.35, 0.9)
## How big the glow is next to the heart.
@export var glow_size: float = 3.0

@export_group("The hearts row")
## How long a heart pops as it fills, and how much bigger it gets.
@export var pop_seconds: float = 0.2
@export var pop_size: float = 0.5


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "height_tiles", 0.2, 4.0)
	_clamp_field(report, "rattle_end", 0.0, 5.0)
	# Each moment comes after the one before it.
	var before := "rattle_end"
	for field in ["lid_end", "rise_end", "beat_end", "fly_end", "finish"]:
		_clamp_field(report, field, get(before) + 0.01, 20.0)
		before = field
	_clamp_field(report, "rattles", 0, 20)
	_clamp_field(report, "rattle_tiles", 0.0, 0.5)
	_clamp_field(report, "lid_bounce", 0.0, 1.0)
	_clamp_field(report, "rise_tiles", 0.0, 4.0)
	_clamp_field(report, "heart_tiles", 0.1, 3.0)
	_clamp_field(report, "beat_size", 0.0, 2.0)
	_clamp_field(report, "glow_size", 0.0, 10.0)
	_clamp_field(report, "pop_seconds", 0.0, 2.0)
	_clamp_field(report, "pop_size", 0.0, 3.0)
	return report
