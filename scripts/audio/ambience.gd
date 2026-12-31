extends Node
## The background sounds of a place. `play` fades in the ones the new map has
## and fades out the rest; a sound both maps share goes on without a break. The
## stream gets quieter as Ulun moves away from the water.

const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const SILENT_DB := -60.0
const STREAM := "stream_loop"

## Sound name -> its AudioStreamPlayer.
var playing := {}
## The middles of the map's water tiles, in tiles.
var water: Array[Vector2] = []

## AudioStreamPlayer -> how far it has faded in, 0 to 1.
var _faded := {}
## How loud the stream is where Ulun stands, 0 to 1. Negative: not known yet.
## A stream that is fading out keeps the last one.
var _nearness := -1.0


func play(names: Array[String]) -> void:
	for sound in playing.keys():
		if not sound in names:
			playing.erase(sound)
	for sound in names:
		if playing.has(sound):
			continue
		var player := AudioStreamPlayer.new()
		player.name = sound
		player.bus = &"Sounds"
		player.stream = Sounds.stream(sound)
		player.volume_db = SILENT_DB
		player.set_meta("sound", sound)
		add_child(player)
		player.play()
		playing[sound] = player
		_faded[player] = 0.0


## Hears the map's water from `cells`. The next `listen` jumps to its loudness,
## unless this map has no stream.
func set_water(cells: Array[Vector2i]) -> void:
	water.clear()
	for cell in cells:
		water.append(Vector2(cell) + Vector2(0.5, 0.5))
	if playing.has(STREAM):
		_nearness = -1.0


## Sets every volume for Ulun standing at `at` (in tiles).
func listen(at: Vector2, delta: float) -> void:
	var config: Resource = ConfigStore.sound
	if playing.has(STREAM):
		var wanted := nearness(at, water, config)
		_nearness = wanted if _nearness < 0.0 else move_toward(_nearness, wanted, delta)
	var step := delta / maxf(config.ambience_fade_seconds, 0.001)
	for player: AudioStreamPlayer in _faded.keys():
		var sound: String = player.get_meta("sound")
		var on: bool = playing.get(sound) == player
		_faded[player] = move_toward(_faded[player], 1.0 if on else 0.0, step)
		if not on and _faded[player] <= 0.0:
			_faded.erase(player)
			player.queue_free()
			continue
		var full := Sounds.volume_db(sound, config)
		var share: float = sqrt(_faded[player]) * (_nearness if sound == STREAM else 1.0)
		player.volume_db = lerpf(SILENT_DB, full, share)


## How loud water is from `at`: 1 beside it, falling to 0 far away. A map with
## no water tiles hears it everywhere the same.
static func nearness(at: Vector2, tiles: Array[Vector2], config: Resource) -> float:
	if tiles.is_empty():
		return 1.0
	var nearest := INF
	for tile in tiles:
		nearest = minf(nearest, at.distance_squared_to(tile))
	return 1.0 - smoothstep(config.stream_full_volume_tiles, maxf(config.stream_silent_tiles, config.stream_full_volume_tiles + 0.1), sqrt(nearest))
