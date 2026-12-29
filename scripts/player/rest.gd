extends Node
## Ulun resting: he steps over to the seat, sits down, the cone closes like an
## eye, his hearts fill, the cone opens, he stands up and only then steps back
## to where he stood. The game can keep his eyes closed for as long as
## a scene plays. Times are in config/rest.tres. It frees itself when it is over,
## and leaves the cone open and Ulun standing however it ends.

## The cone has just closed. Whoever hears this can set `waiting` to stay here.
signal eyes_closed
signal finished
signal sound(sound_name: String)

var config: Resource
var ulun: Node3D
var vision: Node3D
var place: Node3D
## While true the cone stays closed.
var waiting := false
var time := 0.0

var _from := Vector3.ZERO
## On the edge of the stone that faces the screen, feet on the ground.
var _spot := Vector3.ZERO
var _layers := 0
var _missing := 0
var _filled := 0


func setup(resting_place: Node3D, player: Node3D, vision_system: Node3D, rest_config: Resource) -> void:
	name = "Rest"
	place = resting_place
	ulun = player
	vision = vision_system
	config = rest_config
	_from = ulun.global_position
	var camera := ulun.get_viewport().get_camera_3d()
	var front := camera.global_basis.z if camera else Vector3.BACK
	front = Vector3(front.x, 0.0, front.z).normalized() * config.sit_forward_tiles
	_spot = Vector3(place.global_position.x, _from.y, place.global_position.z) + front
	_missing = ulun.health.max_hearts - ulun.health.hearts
	ulun.stepping = true
	ulun.at_seat = true
	# He sits closer to it than he can walk.
	_layers = place.collision_layer
	place.collision_layer = 0


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	if waiting:
		return
	var before := time
	time += delta
	if before < config.close_end and time >= config.close_end:
		# Stop exactly here, so a scene starts with the cone closed.
		time = config.close_end
	# He only moves on his feet: over before he sits, back after he stands.
	var back: float = config.finish + config.stand_seconds
	var end: float = back + config.sit_end
	ulun.global_position = _on_the_way(_share(0.0, config.sit_end) - _share(back, end))
	ulun.resting = time >= config.sit_end and time < config.finish
	ulun.stepping = time < config.sit_end or (time > back and time < end)
	vision.openness = 1.0 - _share(config.sit_end, config.close_end) + _share(config.open_start, config.finish)
	if before < config.close_end and time >= config.close_end:
		eyes_closed.emit()
		return
	if time > config.close_end:
		var due := ceili(_share(config.close_end, config.open_start) * _missing)
		while _filled < due and ulun.health.refill_one():
			_filled += 1
			sound.emit("heart_tick")
	if time >= end:
		set_process(false)
		finished.emit()
		queue_free()


## Between where he stood (0) and the seat (1), going around the stone.
func _on_the_way(share: float) -> Vector3:
	var middle := Vector3(place.global_position.x, _from.y, place.global_position.z)
	var a := _from - middle
	var b := _spot - middle
	var turn := lerp_angle(atan2(a.z, a.x), atan2(b.z, b.x), share)
	return middle + Vector3(cos(turn), 0.0, sin(turn)) * lerpf(a.length(), b.length(), share)


func _share(from: float, to: float) -> float:
	return clampf((time - from) / maxf(to - from, 0.001), 0.0, 1.0)


func _exit_tree() -> void:
	vision.openness = 1.0
	ulun.resting = false
	ulun.stepping = false
	ulun.at_seat = false
	if is_instance_valid(place):
		place.collision_layer = _layers
