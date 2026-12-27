class_name DeerConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the poisoned deer. Edit config/deer.tres.
## Distances are in tiles, speeds in tiles per second, times in seconds.

@export_group("Hearing")
## How far a deer hears Ulun's footsteps, in tiles. Louder noises reach
## further: a noise is heard within this range times its loudness.
@export var hearing_range_tiles: float = 7.0
## Loudness of one of Ulun's footsteps.
@export var footstep_loudness: float = 1.0
## Loudness of a sword swing.
@export var swing_loudness: float = 1.6
## Loudness of a deer crashing into something.
@export var crash_loudness: float = 2.5
## Seconds between two footstep noises while Ulun walks.
@export var footstep_noise_interval: float = 0.4

@export_group("Charge")
## Seconds a deer snorts and lowers its head before it charges.
@export var warning_seconds: float = 0.6
## How fast a deer charges.
@export var charge_speed: float = 9.0
## How far a charge runs on past the spot the deer heard.
@export var charge_overshoot_tiles: float = 2.0
## The longest a charge can be.
@export var max_charge_tiles: float = 12.0
## How head-on a hit must be to count as a crash (0 = any touch, 1 = only
## straight on). Glancing hits slide along the obstacle instead.
@export var crash_head_on_dot: float = 0.5
## How close a charging deer must get to Ulun to hit him.
@export var contact_radius_tiles: float = 0.7

@export_group("Going around obstacles")
## Once a deer has crashed, it walks around whatever stands between it and
## the noise before charging again (until it calms down). With this on, it
## does so from the very first charge and never charges into an obstacle on
## its way to Ulun.
@export var always_go_around: bool = false
## How fast a deer walks around an obstacle.
@export var go_around_speed: float = 2.5
## Seconds a deer keeps trying to get around before it gives up and listens.
@export var max_go_around_seconds: float = 6.0

@export_group("After a charge")
## Seconds a deer stays dazed after a crash.
@export var dazed_seconds: float = 2.5
## Seconds of silence before a deer loses Ulun and calms down.
@export var lose_seconds: float = 3.0

@export_group("Sword hits")
## Sword hits needed to heal a deer.
@export var hits_to_heal: int = 3
## Seconds a hit deer staggers back.
@export var hurt_seconds: float = 0.4
## How fast a hit deer is pushed back.
@export var hurt_knockback_speed: float = 4.0
## Seconds the grey takes to burn off when a deer is healed.
@export var heal_seconds: float = 0.8

@export_group("Wandering")
## How fast a calm deer walks.
@export var wander_speed: float = 1.2
## How far from its starting spot a calm deer wanders.
@export var wander_radius_tiles: float = 3.0
## Shortest and longest pause between two walks, in seconds.
@export var wander_pause_min: float = 1.0
@export var wander_pause_max: float = 3.0
## Seconds a calm deer keeps walking toward a spot before it gives up and
## pauses, in case something unexpected is in the way.
@export var wander_give_up_seconds: float = 4.0

@export_group("Running away")
## How fast a healed deer runs away.
@export var flee_speed: float = 6.0
## Seconds a healed deer runs before it leaves the room.
@export var flee_seconds: float = 3.0

@export_group("Body")
## Radius of a deer's body. Keep it under 0.5 so one-tile gaps stay open.
@export var body_radius: float = 0.4
## Height of a deer's body.
@export var body_height: float = 1.0
## Degrees past a view boundary needed before the deer's picture changes,
## so it doesn't flicker on a diagonal.
@export var facing_hysteresis_degrees: float = 10.0
## How tall a deer stands in its picture, from hooves to ear tips.
@export var sprite_height_tiles: float = 1.3
## How tall a stag stands, from hooves to the tips of its antlers, and how
## tall from the side, where its head hangs low.
@export var stag_height_tiles: float = 1.65
@export var stag_side_height_tiles: float = 1.25
## Seconds between hoof sounds while walking and while charging.
@export var hoof_interval_walk: float = 0.45
@export var hoof_interval_charge: float = 0.16

@export_group("Movement of the picture")
## How much the deer crouches while it snorts before a charge.
@export var warning_squash: float = 0.1
## How much a dazed deer wobbles, and how many wobbles per second.
@export var dazed_wobble: float = 0.06
@export var dazed_wobble_hz: float = 2.0
## How much the deer swells for a moment as the grey burns off.
@export var heal_pop: float = 0.15

@export_group("Walking and running")
## Steps per second while walking and while charging. Without drawn walk
## sheets the picture hops once per step.
@export var walk_steps_per_second: float = 2.2
@export var charge_steps_per_second: float = 5.0
## How high the picture hops on each step, and how much it squashes, while
## there are no drawn walk sheets.
@export var step_bob_height: float = 0.07
@export var step_squash: float = 0.05
## Frames per second of the drawn walk sheets, walking and charging.
@export var walk_fps: float = 8.0
@export var charge_fps: float = 16.0

@export_group("Showing a hit")
## Seconds the white flash lasts when the sword hits.
@export var hit_flash_seconds: float = 0.12
## How bright the flash starts (0 = none, 1 = solid white).
@export var hit_flash_opacity: float = 0.85
## The color the grey turns toward as hits add up; each hit moves the deer
## a step closer to it, and the last hit heals it.
@export var healing_tint: Color = Color(1.0, 0.72, 0.5)
## How many flakes of grey ash come off the deer with each hit.
@export var hit_ash_amount: int = 14
## Seconds the ash flakes last.
@export var hit_ash_seconds: float = 0.7
## How fast the flakes fly off, slowest and fastest, in tiles per second.
@export var hit_ash_speed_min: float = 1.2
@export var hit_ash_speed_max: float = 2.4
## How wide the puff spreads around straight up, in degrees.
@export var hit_ash_spread_degrees: float = 70.0
## How fast the flakes fall back, in tiles per second squared.
@export var hit_ash_fall: float = 2.0
## Size of one flake, in tiles.
@export var hit_ash_flake_size: float = 0.1
## Color of the flakes (they fade out as they go).
@export var hit_ash_color: Color = Color(0.82, 0.8, 0.78)

@export_group("Showing a daze")
## Stars circling over a dazed deer's head.
@export var daze_star_count: int = 3
## Size of each star and each little cloud, in tiles.
@export var daze_star_size: float = 0.22
## How wide the circle of stars is, in tiles.
@export var daze_orbit_radius: float = 0.35
## How fast the stars go round, in turns per second.
@export var daze_orbit_speed: float = 0.7
## How far above the top of the head the stars circle, in tiles.
@export var daze_height_above: float = 0.12
## Color of the stars (used until star art exists).
@export var daze_star_color: Color = Color(1.0, 0.86, 0.3)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "hearing_range_tiles", 0.5, 30.0)
	_clamp_field(report, "footstep_loudness", 0.0, 5.0)
	_clamp_field(report, "swing_loudness", 0.0, 5.0)
	_clamp_field(report, "crash_loudness", 0.0, 5.0)
	_clamp_field(report, "footstep_noise_interval", 0.05, 3.0)
	_clamp_field(report, "warning_seconds", 0.0, 3.0)
	_clamp_field(report, "charge_speed", 1.0, 20.0)
	_clamp_field(report, "charge_overshoot_tiles", 0.0, 10.0)
	_clamp_field(report, "max_charge_tiles", 1.0, 40.0)
	_clamp_field(report, "crash_head_on_dot", 0.0, 1.0)
	_clamp_field(report, "contact_radius_tiles", 0.1, 2.0)
	_clamp_field(report, "go_around_speed", 0.1, 10.0)
	_clamp_field(report, "max_go_around_seconds", 0.5, 30.0)
	_clamp_field(report, "dazed_seconds", 0.0, 15.0)
	_clamp_field(report, "lose_seconds", 0.1, 30.0)
	_clamp_field(report, "hits_to_heal", 1, 20)
	_clamp_field(report, "hurt_seconds", 0.0, 3.0)
	_clamp_field(report, "hurt_knockback_speed", 0.0, 20.0)
	_clamp_field(report, "heal_seconds", 0.0, 5.0)
	_clamp_field(report, "wander_speed", 0.0, 5.0)
	_clamp_field(report, "wander_radius_tiles", 0.0, 15.0)
	_clamp_field(report, "wander_pause_min", 0.0, 20.0)
	_clamp_field(report, "wander_pause_max", 0.0, 20.0)
	_clamp_field(report, "wander_give_up_seconds", 0.5, 30.0)
	_clamp_field(report, "flee_speed", 0.0, 20.0)
	_clamp_field(report, "flee_seconds", 0.1, 20.0)
	_clamp_field(report, "body_radius", 0.1, 0.49)
	_clamp_field(report, "body_height", 0.3, 3.0)
	_clamp_field(report, "facing_hysteresis_degrees", 0.0, 40.0)
	_clamp_field(report, "sprite_height_tiles", 0.3, 4.0)
	_clamp_field(report, "hoof_interval_walk", 0.05, 3.0)
	_clamp_field(report, "hoof_interval_charge", 0.05, 3.0)
	_clamp_field(report, "warning_squash", 0.0, 0.5)
	_clamp_field(report, "dazed_wobble", 0.0, 0.5)
	_clamp_field(report, "heal_pop", 0.0, 1.0)
	_clamp_field(report, "walk_steps_per_second", 0.1, 10.0)
	_clamp_field(report, "charge_steps_per_second", 0.1, 15.0)
	_clamp_field(report, "step_bob_height", 0.0, 0.5)
	_clamp_field(report, "step_squash", 0.0, 0.3)
	_clamp_field(report, "walk_fps", 1.0, 30.0)
	_clamp_field(report, "charge_fps", 1.0, 40.0)
	_clamp_field(report, "hit_flash_seconds", 0.0, 1.0)
	_clamp_field(report, "hit_flash_opacity", 0.0, 1.0)
	_clamp_field(report, "hit_ash_amount", 0, 64)
	_clamp_field(report, "dazed_wobble_hz", 0.1, 10.0)
	_clamp_field(report, "hit_ash_seconds", 0.05, 5.0)
	_clamp_field(report, "hit_ash_speed_min", 0.0, 20.0)
	_clamp_field(report, "hit_ash_speed_max", 0.0, 20.0)
	_clamp_field(report, "hit_ash_spread_degrees", 0.0, 180.0)
	_clamp_field(report, "hit_ash_fall", -20.0, 20.0)
	_clamp_field(report, "hit_ash_flake_size", 0.01, 1.0)
	_clamp_field(report, "daze_star_count", 0, 8)
	_clamp_field(report, "daze_star_size", 0.02, 1.0)
	_clamp_field(report, "daze_orbit_radius", 0.0, 2.0)
	_clamp_field(report, "daze_orbit_speed", 0.0, 5.0)
	_clamp_field(report, "daze_height_above", -1.0, 2.0)
	return report
