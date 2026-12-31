class_name MusicConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the music. Edit config/music.tres.
## Volumes are in decibels: 0 is as recorded, -6 is about half as loud.

@export_group("Volumes")
## Added to every piece and cue.
@export var music_volume_db: float = 0.0
## The Music slider's step (0 to 10) until the player moves it. Sounds starts
## at 10.
@export var starting_music_step: int = 5

@export_group("Fades")
## From one piece to the next.
@export var piece_fade_seconds: float = 2.0
## The place's music stepping aside for a cue and coming back.
@export var cue_fade_seconds: float = 0.5
## Getting quieter for a hunt, a dialog or the pause menu, and back.
@export var duck_fade_seconds: float = 0.5

@export_group("Quieter")
## How much the music drops, in decibels. When several apply, only the largest
## counts.
@export var hunt_duck_db: float = 6.0
@export var dialog_duck_db: float = 3.0
@export var pause_duck_db: float = 8.0

@export_group("Guardian")
## The guardian's second layer comes in when this many strikes have landed.
@export var guardian_second_layer_strikes: int = 2


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "music_volume_db", -60.0, 12.0)
	_clamp_field(report, "starting_music_step", 0, 10)
	for field in ["piece_fade_seconds", "cue_fade_seconds", "duck_fade_seconds"]:
		_clamp_field(report, field, 0.0, 10.0)
	for field in ["hunt_duck_db", "dialog_duck_db", "pause_duck_db"]:
		_clamp_field(report, field, 0.0, 60.0)
	_clamp_field(report, "guardian_second_layer_strikes", 0, 10)
	return report
