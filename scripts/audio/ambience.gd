extends Node
## The background sounds of a place. `play` fades in the ones the new map has
## and fades out the rest; a sound both maps share goes on without a break.

const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const SILENT_DB := -60.0

## Sound name -> its AudioStreamPlayer.
var playing := {}


func play(names: Array[String]) -> void:
	for sound in playing.keys():
		if not sound in names:
			var player: AudioStreamPlayer = playing[sound]
			playing.erase(sound)
			_fade(player, SILENT_DB).tween_callback(player.queue_free)
	for sound in names:
		if playing.has(sound):
			continue
		var player := AudioStreamPlayer.new()
		player.stream = Sounds.stream(sound)
		player.volume_db = SILENT_DB
		add_child(player)
		player.play()
		playing[sound] = player
		_fade(player, Sounds.volume_db(sound, ConfigStore.sound))


func _fade(player: AudioStreamPlayer, to_db: float) -> Tween:
	var tween := player.create_tween()
	tween.tween_property(player, "volume_db", to_db, ConfigStore.sound.ambience_fade_seconds)
	return tween
