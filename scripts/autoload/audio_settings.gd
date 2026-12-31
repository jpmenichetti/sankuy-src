extends Node
## The player's two volumes, Music and Sounds. Reads them when the game starts
## and puts them on the audio buses of default_bus_layout.tres.

const Store := preload("res://scripts/save/settings_store.gd")
const BUSES := {"music": &"Music", "sounds": &"Sounds"}

var _store: Store
var _levels := {}


func _ready() -> void:
	use_file(Store.DEFAULT_PATH)


## Reads the settings from `path` and writes there from now on. Tests point it
## at their own file.
func use_file(path: String) -> void:
	_store = Store.new(path)
	_levels = _store.read({"music": ConfigStore.music.starting_music_step})
	for kind in BUSES:
		_apply(kind)


func level(kind: String) -> int:
	return _levels[kind]


func set_level(kind: String, value: int) -> void:
	_levels[kind] = clampi(value, 0, Store.MOST)
	_apply(kind)
	if not _store.write(_levels):
		MessageOverlay.add_persistent("The settings could not be saved (%s)" % _store.path)


func _apply(kind: String) -> void:
	var bus := AudioServer.get_bus_index(BUSES[kind])
	var share := float(_levels[kind]) / Store.MOST
	AudioServer.set_bus_mute(bus, share <= 0.0)
	# Squared, so the middle of the slider sounds like the middle.
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(share * share, 0.0001)))
