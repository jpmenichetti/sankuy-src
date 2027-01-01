extends RefCounted
## Short sounds for the fight, built in code until real recordings exist.
## A file named like the sound in assets/audio/ (for example
## assets/audio/deer_snort.wav or .ogg) is used instead, with no code change.
## Numbered files (deer_hoof_1, deer_hoof_2...) play in turn, never the same
## one twice. `tools/dev.sh sounds` puts the recordings there.
## Each clip is made once and reused.

const AUDIO_DIR := "res://assets/audio/"
const MIX_RATE := 22050
const NAMES := ["deer_hoof", "deer_snort", "deer_crash", "deer_hit", "deer_heal", "sword_swing", "ulun_hurt", "step_grass", "step_earth", "step_stone", "step_wood", "text_tick", "rumble", "stone_scrape", "eye_open", "eye_shut", "pillar_sink", "chest_open", "heart_chime", "heart_tick", "statue_scrape", "guardian_turn", "guardian_step", "guardian_raise", "guardian_blow", "guardian_hit", "shield_ring", "seal_break", "water_clears", "laughter", "bucket", "stream_loop", "wood_wind_loop", "dusk_loop", "drip", "leaf_ash", "morning_birds"]
## The ones that play over and over as a place's background.
const LOOPS := ["stream_loop", "wood_wind_loop", "guardian_turn", "dusk_loop", "morning_birds"]

static var _cache := {}


## The sound with this name, or null for an unknown name.
static func stream(sound_name: String) -> AudioStream:
	if not sound_name in NAMES:
		return null
	if _cache.has(sound_name):
		return _cache[sound_name]
	var result := recorded(sound_name, AUDIO_DIR)
	if result == null:
		result = _build(sound_name)
	_cache[sound_name] = result
	return result


## The recording of `sound_name` in `dir`: one file, or its numbered takes, or
## null when there is none. A sound that repeats is set to loop.
static func recorded(sound_name: String, dir: String) -> AudioStream:
	var single := _file(dir + sound_name)
	if single != null:
		return _looping(single) if sound_name in LOOPS else single
	var takes: Array[AudioStream] = []
	while _file("%s%s_%d" % [dir, sound_name, takes.size() + 1]) != null:
		takes.append(_file("%s%s_%d" % [dir, sound_name, takes.size() + 1]))
	if takes.is_empty():
		return null
	var turns := AudioStreamRandomizer.new()
	for take in takes:
		turns.add_stream(-1, take)
	return turns


static func _file(path: String) -> AudioStream:
	for extension in [".wav", ".ogg"]:
		if ResourceLoader.exists(path + extension):
			return load(path + extension)
	return null


static func _looping(stream: AudioStream) -> AudioStream:
	var copy: AudioStream = stream.duplicate()
	if copy is AudioStreamOggVorbis:
		copy.loop = true
	elif copy is AudioStreamWAV:
		copy.loop_mode = AudioStreamWAV.LOOP_FORWARD
		copy.loop_end = int(copy.get_length() * copy.mix_rate) - 1
	return copy


## The volume to play a sound at, in decibels, from the sound config.
static func volume_db(sound_name: String, config: Resource) -> float:
	return config.master_volume_db + float(config.get(sound_name + "_volume_db"))


## Distance in tiles within which a deer sound plays at full volume.
static func full_volume_tiles(sound_name: String, config: Resource) -> float:
	return float(config.get(sound_name + "_full_volume_tiles"))


## A second of silence that repeats. Played all the time, it keeps the Mac's
## sound output awake: once it dozes off, starting the next sound freezes the
## game for a moment (seen as a stop in the middle of a line of dialog).
static func silence() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(MIX_RATE)
	var wav := _to_wav(samples)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	# The last sample the loop plays, not the count: one past it reads junk and
	# clicks every time round.
	wav.loop_end = samples.size() - 1
	return wav


static func _build(sound_name: String) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(sound_name)
	var samples := PackedFloat32Array()
	match sound_name:
		"deer_hoof":
			samples = _noise(rng, 0.07, 0.25, 40.0)
		"step_grass":
			# A short rustle.
			samples = _noise(rng, 0.12, 0.55, 28.0)
			_shape(samples, func(t: float) -> float: return 0.5 * minf(t / 0.02, 1.0))
		"step_earth":
			# A soft, dull thump.
			samples = _mix(_tone(0.09, 110.0, 70.0, 45.0), _noise(rng, 0.09, 0.12, 40.0))
		"step_stone":
			# A short, hard tap.
			samples = _mix(_tone(0.07, 340.0, 210.0, 70.0), _noise(rng, 0.05, 0.6, 80.0))
		"step_wood":
			# A hollow knock.
			samples = _mix(_tone(0.11, 190.0, 150.0, 35.0), _noise(rng, 0.04, 0.2, 70.0))
		"deer_snort":
			samples = _noise(rng, 0.35, 0.12, 6.0)
			_shape(samples, func(t: float) -> float: return minf(t / 0.04, 1.0))
		"deer_crash":
			samples = _mix(_tone(0.45, 70.0, 35.0, 7.0), _noise(rng, 0.3, 0.3, 12.0))
		"deer_hit":
			samples = _mix(_tone(0.18, 420.0, 180.0, 18.0), _noise(rng, 0.08, 0.5, 30.0))
		"deer_heal":
			samples = _mix(_tone(0.7, 880.0, 880.0, 4.0), _tone(0.7, 1320.0, 1320.0, 5.0))
		"sword_swing":
			samples = _noise(rng, 0.18, 0.6, 2.0)
			_shape(samples, func(t: float) -> float: return sin(PI * clampf(t / 0.18, 0.0, 1.0)))
		"ulun_hurt":
			samples = _square(0.16, 240.0, 150.0)
		"text_tick":
			samples = _tone(0.035, 1400.0, 1000.0, 60.0)
		"rumble":
			samples = _mix(_tone(1.6, 48.0, 34.0, 1.2), _noise(rng, 1.6, 0.04, 1.5))
			_shape(samples, func(t: float) -> float: return minf(t / 0.2, 1.0))
		"stone_scrape":
			samples = _noise(rng, 1.2, 0.08, 1.2)
			_shape(samples, func(t: float) -> float: return sin(PI * clampf(t / 1.2, 0.0, 1.0)))
		"statue_scrape":
			samples = _noise(rng, 0.5, 0.05, 3.0)
			_shape(samples, func(t: float) -> float: return sin(PI * clampf(t / 0.5, 0.0, 1.0)))
		"guardian_turn":
			# Stone on stone, rough and slow, for as long as it turns.
			samples = _mix(_endless(_noise(rng, 1.7, 0.09, 0.0), 0.2), _endless(_noise(rng, 1.7, 0.02, 0.0), 0.2))
			_shape(samples, func(t: float) -> float: return 0.55 + 0.35 * absf(sin(TAU * t * 4.0)))
		"guardian_step":
			samples = _mix(_tone(0.3, 62.0, 38.0, 14.0), _noise(rng, 0.2, 0.1, 25.0))
		"guardian_raise":
			# A scrape that climbs: the warning.
			samples = _mix(_noise(rng, 0.7, 0.12, 1.0), _tone(0.7, 90.0, 210.0, 1.0))
			_shape(samples, func(t: float) -> float: return minf(t / 0.25, 1.0) * (1.0 - t / 0.7))
		"guardian_blow":
			samples = _mix(_tone(0.5, 85.0, 30.0, 8.0), _noise(rng, 0.35, 0.35, 14.0))
		"guardian_hit":
			samples = _mix(_noise(rng, 0.35, 0.5, 12.0), _mix(_tone(0.5, 330.0, 140.0, 8.0), _tone(0.5, 660.0, 640.0, 7.0)))
		"shield_ring":
			samples = _mix(_tone(0.8, 1240.0, 1230.0, 5.0), _tone(0.8, 1873.0, 1860.0, 7.0))
		"seal_break":
			samples = _mix(_tone(1.4, 55.0, 28.0, 2.0), _noise(rng, 1.4, 0.3, 3.0))
		"water_clears":
			samples = _mix(_tone(1.8, 523.0, 523.0, 1.6), _mix(_tone(1.8, 784.0, 784.0, 1.8), _tone(1.8, 1047.0, 1047.0, 2.2)))
			_shape(samples, func(t: float) -> float: return minf(t / 0.4, 1.0))
		"eye_open":
			samples = _mix(_tone(1.2, 180.0, 360.0, 2.0), _noise(rng, 1.2, 0.3, 3.0))
			_shape(samples, func(t: float) -> float: return minf(t / 0.05, 1.0))
		"eye_shut":
			samples = _mix(_tone(0.6, 300.0, 120.0, 5.0), _noise(rng, 0.6, 0.2, 7.0))
		"pillar_sink":
			# Grinding down, then the thud as it lands.
			samples = _mix(_noise(rng, 2.0, 0.08, 0.0), _tone(2.0, 70.0, 45.0, 0.3))
			_shape(samples, func(t: float) -> float:
				return 0.5 * minf(t / 0.1, 1.0) if t < 1.55 else exp(-(t - 1.55) * 12.0))
		"laughter":
			samples.resize(int(MIX_RATE * 1.8))
			for i in 16:
				var from := rng.randf_range(520.0, 880.0)
				var note := _tone(0.09, from, from * 0.82, 22.0)
				_add(samples, note, 0.1 * i + rng.randf_range(0.0, 0.07), 0.5)
		"bucket":
			samples = _noise(rng, 0.9, 0.25, 2.0)
			_shape(samples, func(t: float) -> float: return minf(t / 0.1, 1.0) * (0.6 + 0.4 * sin(TAU * t * 9.0)))
		"chest_open":
			# Two rattles, then the scrape of the lid and its thud.
			samples = _mix(_noise(rng, 0.9, 0.3, 0.6), _tone(0.9, 95.0, 60.0, 0.5))
			_shape(samples, func(t: float) -> float:
				if t < 0.4:
					return exp(-fmod(t, 0.2) * 30.0)
				return 0.35 if t < 0.65 else exp(-(t - 0.65) * 18.0))
		"heart_chime":
			samples = _mix(_tone(1.0, 659.0, 659.0, 3.0), _tone(1.0, 988.0, 988.0, 3.5))
		"heart_tick":
			samples = _tone(0.12, 1175.0, 1175.0, 25.0)
		"stream_loop":
			# A soft hiss that swells and falls a whole number of times.
			samples = _endless(_noise(rng, 6.5, 0.2, 0.0), 0.5)
			_shape(samples, func(t: float) -> float: return 0.5 + 0.12 * sin(TAU * t * 0.5) + 0.08 * sin(TAU * t * 1.5))
		"wood_wind_loop":
			samples = _endless(_noise(rng, 8.5, 0.02, 0.0), 0.5)
			_shape(samples, func(t: float) -> float: return 1.6 + 0.6 * sin(TAU * t / 8.0))
		"dusk_loop":
			# A low wind, with a cricket now and then.
			samples = _endless(_noise(rng, 8.5, 0.025, 0.0), 0.5)
			_shape(samples, func(t: float) -> float: return 1.2 + 0.4 * sin(TAU * t / 8.0))
			for from: float in [0.9, 2.4, 2.65, 4.7, 6.3, 6.55]:
				for chirp in 4:
					_add(samples, _tone(0.025, 4300.0, 4300.0, 30.0), from + chirp * 0.045, 0.12)
		"morning_birds":
			samples = _endless(_noise(rng, 10.5, 0.015, 0.0), 0.5)
			for from: float in [1.1, 1.35, 3.8, 6.9, 7.1, 7.3]:
				_add(samples, _tone(0.11, rng.randf_range(2100.0, 2600.0), rng.randf_range(2900.0, 3500.0), 18.0), from, 0.18)
		"drip":
			# The plop, and its echo in the well.
			samples.resize(int(MIX_RATE * 0.8))
			_add(samples, _tone(0.16, 520.0, 1150.0, 22.0), 0.0, 1.0)
			_add(samples, _tone(0.16, 520.0, 1150.0, 22.0), 0.22, 0.3)
			_add(samples, _tone(0.16, 520.0, 1150.0, 22.0), 0.44, 0.1)
		"leaf_ash":
			# Dry little snaps, thinning out to nothing.
			samples.resize(int(MIX_RATE * 3.0))
			for i in 60:
				var at := 2.7 * pow(rng.randf(), 1.6)
				_add(samples, _noise(rng, 0.018, 0.8, 120.0), at, 0.5 * (1.0 - at / 3.0))
	var wav := _to_wav(samples)
	if sound_name in LOOPS:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples.size() - 1
	return wav


## Plays a sound effect once, on a player of its own under `parent`.
static func play_once(parent: Node, sound_name: String) -> void:
	var player := AudioStreamPlayer.new()
	player.bus = &"Sounds"
	player.stream = stream(sound_name)
	player.volume_db = volume_db(sound_name, ConfigStore.sound)
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


## Adds `sound` into `samples` from `at` seconds on, at `share` of its loudness.
static func _add(samples: PackedFloat32Array, sound: PackedFloat32Array, at: float, share: float) -> void:
	var start := int(MIX_RATE * at)
	for i in sound.size():
		if start + i < samples.size():
			samples[start + i] += sound[i] * share


## Blends the last `seconds` of a sound into its start, so it repeats with no gap.
static func _endless(samples: PackedFloat32Array, seconds: float) -> PackedFloat32Array:
	var tail := int(seconds * MIX_RATE)
	var length := samples.size() - tail
	var out := samples.slice(0, length)
	for i in tail:
		var share := float(i) / tail
		out[i] = samples[i] * sqrt(share) + samples[length + i] * sqrt(1.0 - share)
	return out


## White noise smoothed by a one-pole filter (smaller `smoothing` is duller),
## fading out at `decay` per second.
static func _noise(rng: RandomNumberGenerator, seconds: float, smoothing: float, decay: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * MIX_RATE))
	var value := 0.0
	for i in out.size():
		value += (rng.randf_range(-1.0, 1.0) - value) * smoothing
		out[i] = value * exp(-decay * float(i) / MIX_RATE) * 2.0
	return out


## A sine that slides from one pitch to another and fades out.
static func _tone(seconds: float, from_hz: float, to_hz: float, decay: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * MIX_RATE))
	var phase := 0.0
	for i in out.size():
		var t := float(i) / MIX_RATE
		phase += TAU * lerpf(from_hz, to_hz, t / seconds) / MIX_RATE
		out[i] = sin(phase) * exp(-decay * t) * 0.8
	return out


static func _square(seconds: float, from_hz: float, to_hz: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * MIX_RATE))
	var phase := 0.0
	for i in out.size():
		var t := float(i) / MIX_RATE
		phase += lerpf(from_hz, to_hz, t / seconds) / MIX_RATE
		out[i] = (0.35 if fmod(phase, 1.0) < 0.5 else -0.35) * (1.0 - t / seconds)
	return out


static func _mix(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate()
	if b.size() > out.size():
		out.resize(b.size())
	for i in b.size():
		out[i] += b[i]
	return out


## Multiplies each sample by `envelope(time in seconds)`.
static func _shape(samples: PackedFloat32Array, envelope: Callable) -> void:
	for i in samples.size():
		samples[i] *= envelope.call(float(i) / MIX_RATE)


static func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	return wav
