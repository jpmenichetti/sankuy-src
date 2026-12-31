extends CharacterBody3D
## The stone guardian in the world. Its rules live in guardian_brain.gd; this
## body walks, feels the cone, makes its sounds, strikes Ulun and tells its
## visuals how to look. The fight around it (waking, hints, the end) is run by
## story/guardian_fight.gd.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const Brain := preload("res://scripts/enemies/guardian_brain.gd")
const Visuals := preload("res://scripts/enemies/guardian_visuals.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const LightCard := preload("res://systems/vision/light_card.gd")

## The last strike landed.
signal healed
## A stone step of it getting up or going down, for the camera.
signal shook
## A foot of its walking pictures has come down.
signal trod

var config: Resource
var ulun: Node3D
## Whether the world stands still (story/world_hold.gd).
var world: RefCounted
## Gives what the cone shows now (visibility.gd), and whether it is gold.
var vision: Node3D
var brain: RefCounted
var visuals: Node3D
## Where it walks while a scene plays, or null.
var walking_to: Variant = null
## Whom it turns to while it gets up, or null.
var turning_to: Node3D

var _grind: AudioStreamPlayer3D
var _voice: AudioStreamPlayer3D
var _swing: AudioStreamPlayer3D
var _speed := 0.0
var _layers := 0


## Before it is added to the tree. `room` is the floor it may walk on.
func setup(at: Vector3, toward: Vector2, room: Rect2) -> void:
	name = "StoneGuardian"
	config = ConfigStore.guardian
	position = at
	brain = Brain.new(config, Vector2(at.x, at.z), toward)
	brain.room = room


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var solid: int = 1 << (ConfigStore.level.solid_layer - 1)
	_layers = solid | 1 << (ConfigStore.level.enemies_layer - 1)
	collision_layer = _layers
	collision_mask = solid
	add_to_group(LightCard.GROUP)
	add_to_group(DarkPictures.GROUP)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = config.body_radius
	cylinder.height = config.body_height
	shape.shape = cylinder
	shape.position.y = config.body_height / 2.0
	add_child(shape)
	_grind = _player("Grind")
	_voice = _player("Voice")
	_swing = _player("Swing")
	visuals = Visuals.new()
	visuals.name = "Visuals"
	add_child(visuals)
	visuals.setup(config)
	visuals.stepped.connect(func() -> void:
		_play(_voice, "guardian_step")
		shook.emit())
	visuals.trod.connect(func() -> void:
		_play(_voice, "guardian_step")
		trod.emit())


## Up from its knees, and an enemy from now on. It does not move or strike
## until it stands.
func wake() -> void:
	if visuals.kneeling:
		visuals.stand_up()
	turning_to = null
	add_to_group("enemies")
	brain.wake()


func kneel(quietly := false) -> void:
	if quietly:
		visuals.kneeling = true
		visuals.set_reveal(EnemyReveal.SHOWN, 0.0)
		visuals.follow(brain, 0.0, 0.0)
		visuals.settle()
	else:
		visuals.go_down()


## Back on its knees at `at`, whole again, with nothing remembered.
func start_over(at: Vector3, toward: Vector2) -> void:
	if is_in_group("enemies"):
		remove_from_group("enemies")
	var room: Rect2 = brain.room
	brain = Brain.new(config, Vector2(at.x, at.z), toward)
	brain.room = room
	turning_to = null
	_place(at)
	kneel(true)


## Healed, on its knees by the seal, holding out its empty hand.
func rest_healed(at: Vector3, toward: Vector2, at_once := true) -> void:
	walking_to = null
	turning_to = null
	brain.state = Brain.State.HEALED
	brain.facing = toward
	_place(at)
	collision_layer = _layers
	visuals.hand_out = true
	kneel(at_once)


func walk_to(spot: Vector2) -> void:
	walking_to = spot
	collision_layer = 0 # Ulun walks at the same time; neither stops the other.


func _place(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_speed = 0.0
	reset_physics_interpolation()


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func is_awake() -> bool:
	return brain.is_fighting()


## A turning guardian, and one with its back open, counts as moving, so its
## shape shows in the dark.
func speed() -> float:
	return maxf(_speed, 1.0 if brain.is_grinding() or brain.is_crack_open() else 0.0)


func sight_points(from: Vector2) -> Array[Vector2]:
	return EnemyReveal.body_points(ground_position(), config.body_radius, from)


func card() -> Dictionary:
	return visuals.card()


func set_reveal(state: int) -> void:
	visuals.set_reveal(state, config.shape_opacity)


func receive_hit(from: Vector3) -> void:
	if world != null and world.is_held() or not visuals.is_up():
		return
	brain.hit(Vector2(from.x, from.z))


func _physics_process(delta: float) -> void:
	if walking_to != null:
		_walk_home(delta)
	elif world != null and world.is_held() or not brain.is_fighting() or not visuals.is_up():
		velocity = Vector3.ZERO
		_speed = 0.0
		if turning_to != null:
			_turn_toward(turning_to.global_position, delta)
	else:
		_feel_the_light()
		brain.position = ground_position()
		var move: Vector2 = brain.tick(delta)
		velocity = Vector3(move.x, 0.0, move.y)
		move_and_slide()
		_speed = Vector2(velocity.x, velocity.z).length()
	_handle_events()
	var grinding: bool = brain.is_grinding() and not (world != null and world.is_held())
	if grinding != _grind.playing:
		if grinding:
			_play(_grind, "guardian_turn")
		else:
			_grind.stop()
	visuals.follow(brain, _speed, delta)


## Where the cone is, for the rules. The pale cone means nothing to it.
func _feel_the_light() -> void:
	var seen: RefCounted = vision.visibility
	var at := ground_position()
	var side: Vector2 = (at - seen.origin).orthogonal().normalized() * config.light_radius
	brain.lit = vision.is_gold() and seen.reaches(at) and [at, at + side, at - side].any(seen.in_cone)
	brain.prey = ulun.ground_position()
	brain.lit_spot = seen.middle_spot() if vision.is_gold() else brain.position + brain.facing


func _turn_toward(point: Vector3, delta: float) -> void:
	var off: float = brain.facing.angle_to(Vector2(point.x, point.z) - ground_position())
	var most: float = deg_to_rad(config.turn_degrees_per_second[0]) * delta
	brain.facing = brain.facing.rotated(clampf(off, -most, most))


func show_light(amount: float) -> void:
	visuals.light = amount


func brightness() -> float:
	return visuals.light


func _walk_home(delta: float) -> void:
	var to: Vector2 = walking_to - ground_position()
	if to.length() < 0.05:
		walking_to = null
		_speed = 0.0
		return
	var move: Vector2 = to.normalized() * minf(config.home_speed, to.length() / delta)
	brain.facing = to.normalized()
	velocity = Vector3(move.x, 0.0, move.y)
	move_and_slide()
	_speed = config.home_speed


func _handle_events() -> void:
	for event in brain.take_events():
		match event:
			"step":
				# With walking pictures the feet make the sound.
				if not visuals.walks():
					_play(_voice, "guardian_step")
			"warning":
				_play(_swing, "guardian_raise")
			"swing":
				_play(_swing, "sword_swing")
			"blow":
				_play(_voice, "guardian_blow")
				if brain.blow_reaches():
					ulun.take_charge(global_position)
			"glance":
				_play(_voice, "shield_ring")
			"hit":
				visuals.flash()
				_play(_voice, "guardian_hit")
				if not brain.state == Brain.State.HEALED:
					ulun.push_back_from(global_position)
			"healed":
				remove_from_group("enemies")
				visuals.set_reveal(EnemyReveal.SHOWN, 0.0)
				_play(_swing, "deer_heal")
				healed.emit()


func _player(player_name: String) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.name = player_name
	player.bus = &"Sounds"
	add_child(player)
	return player


func _play(player: AudioStreamPlayer3D, sound_name: String) -> void:
	var sound: Resource = ConfigStore.sound
	player.stream = Sounds.stream(sound_name)
	player.volume_db = Sounds.volume_db(sound_name, sound)
	player.unit_size = sound.guardian_full_volume_tiles
	player.attenuation_model = sound.fade_model
	player.max_distance = sound.max_distance_tiles
	player.play()
