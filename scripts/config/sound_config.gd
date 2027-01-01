class_name SoundConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for sounds. Edit config/sound.tres.
## Volumes are in decibels: 0 is as recorded, -6 is about half as loud.

@export_group("Volumes")
## Added to every sound.
@export var master_volume_db: float = 0.0
@export var deer_hoof_volume_db: float = -8.0
@export var deer_snort_volume_db: float = 0.0
@export var deer_crash_volume_db: float = 0.0
@export var deer_hit_volume_db: float = -2.0
@export var deer_heal_volume_db: float = -3.0
@export var sword_swing_volume_db: float = -6.0
@export var ulun_hurt_volume_db: float = -3.0
## His footsteps, by what is underfoot: quiet, under the steps of anything that
## hunts him.
@export var step_grass_volume_db: float = -30.0
@export var step_earth_volume_db: float = -25.5
@export var step_stone_volume_db: float = -23.0
@export var step_wood_volume_db: float = -25.0
## The ruins: the ground shaking and a sealed wall sliding down.
@export var rumble_volume_db: float = -4.0
@export var statue_scrape_volume_db: float = -10.0
@export var guardian_turn_volume_db: float = -9.0
@export var guardian_step_volume_db: float = -6.0
@export var guardian_raise_volume_db: float = -4.0
@export var guardian_blow_volume_db: float = -2.0
@export var guardian_hit_volume_db: float = -2.0
@export var shield_ring_volume_db: float = -8.0
@export var seal_break_volume_db: float = -3.0
@export var water_clears_volume_db: float = -8.0
@export var laughter_volume_db: float = -9.0
@export var bucket_volume_db: float = -8.0
@export var stone_scrape_volume_db: float = -6.0
## The shrine door: an eye lighting, an eye going out, the fallen pillar
## sinking with its thud.
@export var eye_open_volume_db: float = -6.0
@export var eye_shut_volume_db: float = -6.0
@export var pillar_sink_volume_db: float = -6.0
## A heart chest: opening, the heart coming out, each heart filling.
@export var chest_open_volume_db: float = -5.0
@export var heart_chime_volume_db: float = -8.0
@export var heart_tick_volume_db: float = -8.0
## The background of a place: the river, the grey wood. They fade in and out
## over `ambience_fade_seconds` when Ulun changes maps.
@export var stream_loop_volume_db: float = -22.0
@export var wood_wind_loop_volume_db: float = -20.0
@export var ambience_fade_seconds: float = 2.0

@export_group("Comic and morning")
## Evening wind and crickets, under page 1.
@export var dusk_loop_volume_db: float = -20.0
## Each frame of page 2.
@export var drip_volume_db: float = -6.0
## The leaf crumbling.
@export var leaf_ash_volume_db: float = -8.0
## Birds far away, from the morning until Ulun can move.
@export var morning_birds_volume_db: float = -20.0

@export_group("Distance")
## How a deer's sounds fade with distance beyond their full-volume range:
## 0 = gently (half as loud each time the distance doubles),
## 1 = steeply (a quarter as loud each time the distance doubles),
## 2 = smoothly (like a real room, between the two).
@export var fade_model: int = 1
## Each deer sound plays at full volume within this many tiles of Ulun and
## fades beyond it. Short ranges mean "loud only when quite close".
@export var deer_hoof_full_volume_tiles: float = 1.5
@export var deer_snort_full_volume_tiles: float = 4.0
@export var deer_crash_full_volume_tiles: float = 2.0
@export var deer_hit_full_volume_tiles: float = 3.0
@export var deer_heal_full_volume_tiles: float = 3.0
## Within this distance the guardian is heard at full volume.
@export var guardian_full_volume_tiles: float = 5.0
## Beyond this distance in tiles a sound can't be heard at all.
@export var max_distance_tiles: float = 30.0
## The river plays at full volume within this many tiles of the water, gets
## quieter beyond it, and is silent at the second distance.
@export var stream_full_volume_tiles: float = 2.0
@export var stream_silent_tiles: float = 14.0


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	for field in ["master_volume_db", "deer_hoof_volume_db", "deer_snort_volume_db", "deer_crash_volume_db",
			"deer_hit_volume_db", "deer_heal_volume_db", "sword_swing_volume_db", "ulun_hurt_volume_db", "step_grass_volume_db", "step_earth_volume_db", "step_stone_volume_db", "step_wood_volume_db", "rumble_volume_db", "stone_scrape_volume_db", "eye_open_volume_db", "eye_shut_volume_db", "pillar_sink_volume_db", "laughter_volume_db", "guardian_hit_volume_db", "statue_scrape_volume_db",
			"chest_open_volume_db", "heart_chime_volume_db", "heart_tick_volume_db", "stream_loop_volume_db", "wood_wind_loop_volume_db",
			"dusk_loop_volume_db", "drip_volume_db", "leaf_ash_volume_db", "morning_birds_volume_db"]:
		_clamp_field(report, field, -60.0, 12.0)
	_clamp_field(report, "ambience_fade_seconds", 0.0, 10.0)
	_clamp_field(report, "fade_model", 0, 2)
	for field in ["deer_hoof_full_volume_tiles", "deer_snort_full_volume_tiles", "deer_crash_full_volume_tiles",
			"deer_hit_full_volume_tiles", "deer_heal_full_volume_tiles"]:
		_clamp_field(report, field, 0.1, 50.0)
	_clamp_field(report, "max_distance_tiles", 1.0, 200.0)
	_clamp_field(report, "stream_full_volume_tiles", 0.0, 50.0)
	_clamp_field(report, "stream_silent_tiles", 1.0, 200.0)
	return report
