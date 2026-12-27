class_name CombatConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the sword, Ulun's hearts and coming back after dying.
## Edit config/combat.tres. Distances are in tiles, times in seconds.

@export_group("Hearts")
## How many hearts Ulun has before he opens any chest.
@export var max_hearts: int = 3
## How many more each heart chest gives him.
@export var hearts_per_chest: int = 1
## Hearts a deer's charge takes.
@export var charge_damage: int = 1
## Seconds after a hit during which Ulun can't be hurt again.
@export var unhurtable_seconds: float = 1.0
## How often Ulun blinks while he can't be hurt, in blinks per second.
@export var blink_hz: float = 10.0
## How far a hit pushes Ulun back, and how long the push lasts.
@export var knockback_tiles: float = 1.0
@export var knockback_seconds: float = 0.2

@export_group("Sword")
## How far the sword reaches in front of Ulun.
@export var swing_range_tiles: float = 1.9
## How wide the swing is, in degrees, centered on where Ulun looks.
@export var swing_arc_degrees: float = 120.0
## Seconds before Ulun can swing again.
@export var swing_cooldown_seconds: float = 0.25
## A press this close to the end of the cooldown is remembered and swings as
## soon as the sword is ready, instead of being lost.
@export var swing_buffer_seconds: float = 0.15
## Seconds the swing's arc stays on screen.
@export var swing_show_seconds: float = 0.15
## How much Ulun squashes when he swings (0 = not at all).
@export var swing_squash: float = 0.12
## Color of the swing's arc on the ground (the last number is its opacity).
@export var swing_arc_color: Color = Color(1.0, 1.0, 0.95, 0.55)
## Where the arc's inner edge starts, as a share of the reach (0 = a full
## pie slice from Ulun, 0.9 = a thin band at the tip).
@export var swing_arc_inner_fraction: float = 0.45

@export_group("Dying")
## Seconds the screen takes to fade to black and back.
@export var fade_seconds: float = 0.5
## Seconds the screen stays black before the room restarts.
@export var respawn_delay_seconds: float = 1.0


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "max_hearts", 1, 20)
	_clamp_field(report, "hearts_per_chest", 0, 5)
	_clamp_field(report, "charge_damage", 0, 20)
	_clamp_field(report, "unhurtable_seconds", 0.0, 5.0)
	_clamp_field(report, "blink_hz", 1.0, 30.0)
	_clamp_field(report, "knockback_tiles", 0.0, 5.0)
	_clamp_field(report, "knockback_seconds", 0.01, 2.0)
	_clamp_field(report, "swing_range_tiles", 0.3, 5.0)
	_clamp_field(report, "swing_arc_degrees", 10.0, 360.0)
	_clamp_field(report, "swing_cooldown_seconds", 0.0, 3.0)
	_clamp_field(report, "swing_buffer_seconds", 0.0, 1.0)
	_clamp_field(report, "swing_show_seconds", 0.0, 2.0)
	_clamp_field(report, "swing_squash", 0.0, 0.5)
	_clamp_field(report, "swing_arc_inner_fraction", 0.0, 0.95)
	_clamp_field(report, "fade_seconds", 0.0, 5.0)
	_clamp_field(report, "respawn_delay_seconds", 0.0, 10.0)
	return report
