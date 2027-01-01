extends Node
## The music of the game scene. `piece` is the place's piece; changing it fades
## from the old one to the new one. A piece's second layer plays in step with
## it, heard while `second` is true. A cue plays over everything else: the
## place's music steps aside until it ends. It keeps playing while the game is
## paused, only quieter. Values are in config/music.tres.

const DIR := "res://assets/audio/music/"
const SECOND := "_second"
const SILENT_DB := -60.0

## The place's piece, or "" for none.
var piece := ""
## Whether the second layer is heard.
var second := false
## How fast the second layer comes and goes.
var second_seconds := 1.0
## Further layers of the piece, by file name, heard all the time. Set it before
## the piece starts.
var more: Array[String] = []
## How much quieter than usual the game wants the music, in decibels.
var duck_db := 0.0
## False for pieces that play once. Read when a piece starts.
var loop := true
## Seconds from one piece to the next; below zero uses the config's.
var fade_seconds := -1.0
## The share of its loudness the place's music is heard at: 1 as usual.
var level := 1.0

## Piece name -> its player, for the pieces wanted or still fading out.
var _players := {}
## The cue that is playing, or null.
var _cue: AudioStreamPlayer
var _cue_name := ""
var _cue_ending := false
var _cue_share := 1.0
## 0 while a cue has the floor, 1 when the place's music has it.
var _floor := 1.0
var _duck := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


static func exists(name_of_piece: String) -> bool:
	return ResourceLoader.exists(DIR + name_of_piece + ".ogg")


## The name of the cue being heard, or "".
func cue_playing() -> String:
	return _cue_name


## The pieces being heard, faded-out ones excluded.
func heard() -> Array:
	return _players.keys()


## The player of a piece that is wanted or fading, or null.
func player_of(name_of_piece: String) -> AudioStreamPlayer:
	return _players.get(name_of_piece)


## How far the second layer of a piece has faded in, 0 to 1.
func second_share(name_of_piece: String) -> float:
	var player := player_of(name_of_piece)
	return player.get_meta("second") if player != null else 0.0


## Plays a short cue once, replacing the one playing.
func cue(name_of_cue: String) -> void:
	stop_cue()
	if not exists(name_of_cue):
		return
	_cue = AudioStreamPlayer.new()
	_cue.name = name_of_cue
	_cue.bus = &"Music"
	# It pauses with the game, so it stays with what it was made for.
	_cue.process_mode = Node.PROCESS_MODE_PAUSABLE
	_cue.stream = load(DIR + name_of_cue + ".ogg")
	_cue.volume_db = ConfigStore.music.music_volume_db
	_cue_name = name_of_cue
	_cue_ending = false
	_cue_share = 1.0
	add_child(_cue)
	_cue.finished.connect(_on_cue_finished.bind(_cue))
	_cue.play()


## Fades out the cue playing, if it is `name_of_cue` (any cue when "").
func end_cue(name_of_cue: String = "") -> void:
	if _cue != null and name_of_cue in ["", _cue_name]:
		_cue_ending = true


func stop_cue() -> void:
	if _cue != null:
		_cue.queue_free()
	_cue = null
	_cue_name = ""


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	var config: Resource = ConfigStore.music
	if piece != "" and not _players.has(piece) and exists(piece):
		_players[piece] = _start(piece)
	if _cue != null and _cue_ending:
		_cue_share = move_toward(_cue_share, 0.0, _step(delta, config.cue_fade_seconds))
		_cue.volume_db = _db(config.music_volume_db, sqrt(_cue_share))
		if _cue_share <= 0.0:
			stop_cue()
	_floor = move_toward(_floor, 0.0 if _cue != null and not _cue_ending else 1.0, _step(delta, config.cue_fade_seconds))
	var piece_seconds: float = config.piece_fade_seconds if fade_seconds < 0.0 else fade_seconds
	var wanted: float = maxf(duck_db, config.pause_duck_db if get_tree().paused else 0.0)
	var most: float = maxf(maxf(config.hunt_duck_db, config.dialog_duck_db), maxf(config.pause_duck_db, 0.001))
	_duck = move_toward(_duck, wanted, _step(delta, config.duck_fade_seconds) * most)
	for name_of_piece: String in _players.keys():
		var player: AudioStreamPlayer = _players[name_of_piece]
		var on := name_of_piece == piece
		var fade: float = move_toward(player.get_meta("fade"), 1.0 if on else 0.0, _step(delta, piece_seconds))
		player.set_meta("fade", fade)
		if not on and fade <= 0.0:
			_players.erase(name_of_piece)
			player.queue_free()
			continue
		player.volume_db = _db(config.music_volume_db - _duck, sqrt(fade * _floor) * level)
		var stream: AudioStreamSynchronized = player.stream
		if player.get_meta("has_second"):
			var share: float = move_toward(player.get_meta("second"), 1.0 if second else 0.0, _step(delta, second_seconds))
			player.set_meta("second", share)
			stream.set_sync_stream_volume(1, _db(0.0, share))


## A player with the piece's layers started together.
func _start(name_of_piece: String) -> AudioStreamPlayer:
	var layers: Array[String] = [name_of_piece]
	if exists(name_of_piece + SECOND):
		layers.append(name_of_piece + SECOND)
	layers.append_array(more)
	var stream := AudioStreamSynchronized.new()
	stream.stream_count = layers.size()
	for i in layers.size():
		var layer: AudioStreamOggVorbis = load(DIR + layers[i] + ".ogg")
		layer.loop = loop
		stream.set_sync_stream(i, layer)
	var has_second := exists(name_of_piece + SECOND)
	if has_second:
		stream.set_sync_stream_volume(1, _db(0.0, 1.0 if second else 0.0))
	var player := AudioStreamPlayer.new()
	player.name = name_of_piece
	player.bus = &"Music"
	player.stream = stream
	player.volume_db = SILENT_DB
	player.set_meta("fade", 0.0)
	player.set_meta("second", 1.0 if second and has_second else 0.0)
	player.set_meta("has_second", has_second)
	add_child(player)
	player.play()
	return player


func _on_cue_finished(player: AudioStreamPlayer) -> void:
	if player == _cue:
		stop_cue()


static func _step(delta: float, seconds: float) -> float:
	return delta / maxf(seconds, 0.001)


## `base` decibels, lowered to `share` (0 to 1) of its loudness.
static func _db(base: float, share: float) -> float:
	return SILENT_DB if share <= 0.0 else maxf(base + linear_to_db(share), SILENT_DB)
