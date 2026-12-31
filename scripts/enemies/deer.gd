extends CharacterBody3D
## A poisoned deer in the world. Its rules live in deer_brain.gd; this body
## hears noises from the noise bus, moves, notices crashes and reaching Ulun,
## makes its sounds, and tells its visuals how to look.

const Brain := preload("res://scripts/enemies/deer_brain.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const PeopleReveal := preload("res://systems/vision/people_reveal.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const LightCard := preload("res://systems/vision/light_card.gd")

## Emitted when a healed deer has run off and is about to leave the room.
signal left
## Emitted when the last hit heals it.
signal healed
## Emitted when it runs head-on into something.
signal crashed

var config: Resource
## Where noises come from. Set before adding the deer to the tree.
var noise_bus: Node
## The player, for charge contact. Set before adding the deer to the tree.
var ulun: Node3D
## The level's ground, for going around obstacles. Set before adding the
## deer to the tree; without it the deer always charges straight.
var terrain: RefCounted
var brain: RefCounted
## Whether the world stands still (story/world_hold.gd). Without it the deer
## never waits.
var world: RefCounted
## Its name in the map's companion file, or "" for a deer with no entry.
var id := ""
## Which pictures it uses ("stag"), or "" for the ordinary deer.
var look := ""
## How strongly it shows as a shape in the fog; 0 uses the usual strength.
var fog_opacity := 0.0

@onready var visuals: Node3D = $Visuals
@onready var _shape: CollisionShape3D = $Collision

var _hooves: AudioStreamPlayer3D
var _voice: AudioStreamPlayer3D
var _hoof_time := 0.0
var _debug_label: Label3D
var _debug_ring: MeshInstance3D


func _ready() -> void:
	if config == null:
		config = ConfigStore.deer
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 1 << (ConfigStore.level.enemies_layer - 1)
	collision_mask = 1 << (ConfigStore.level.solid_layer - 1)
	add_to_group("enemies")
	add_to_group(LightCard.GROUP)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	brain = Brain.new(config, ground_position(), rng)
	brain.terrain = terrain
	var cylinder := CylinderShape3D.new()
	cylinder.radius = config.body_radius
	cylinder.height = config.body_height
	_shape.shape = cylinder
	_shape.position.y = config.body_height / 2.0
	_hooves = _player("Hooves")
	_voice = _player("Voice")
	if look != "":
		visuals.look = look
	visuals.setup(config)
	if noise_bus:
		noise_bus.noise_made.connect(_on_noise)


## Where the deer stands, as (x, z) on the ground.
func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## True while it could hear Ulun and charge.
func is_awake() -> bool:
	return not brain.state in [Brain.State.HEALED, Brain.State.ASLEEP]


## Healed before the room opened: calm, in its own colors, from the start.
func show_healed() -> void:
	remove_from_group("enemies")
	visuals.heal()
	set_reveal(EnemyReveal.SHOWN)
	add_to_group(PeopleReveal.GROUP)


## One scrape of a hoof, for finding it by ear.
func scrape() -> void:
	_play(_hooves, "deer_hoof")


## How fast the deer moves right now, in tiles per second.
func speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


## Three ground points the reveal pass checks: the middle of the body and its
## two edges, sideways to the line from `from`.
func sight_points(from: Vector2) -> Array[Vector2]:
	return EnemyReveal.body_points(ground_position(), config.body_radius, from)


## The picture as the dimming and the reveal pass see it.
func card() -> Dictionary:
	var out: Dictionary = visuals.card()
	if not out.is_empty() and has_meta(PeopleReveal.LIT_META):
		out["lit"] = true
	return out


func person_sprite() -> SpriteBase3D:
	return visuals.picture_sprite()


func set_presence(share: float) -> void:
	visuals.reveal_state = EnemyReveal.SHOWN if share > 0.0 else EnemyReveal.HIDDEN


## Called by the reveal pass: shown, fog shape or hidden.
func set_reveal(state: int) -> void:
	# A herd that has left is hidden for good: the people pass lets go of it.
	if state == EnemyReveal.HIDDEN and is_in_group(PeopleReveal.GROUP):
		remove_from_group(PeopleReveal.GROUP)
	visuals.set_reveal(state, fog_opacity if fog_opacity > 0.0 else ConfigStore.vision.fog_shape_opacity)


## A sword hit from a swing made at `from`.
func receive_hit(from: Vector3) -> void:
	brain.hit(Vector2(from.x, from.z))


func _on_noise(at: Vector2, loudness: float, source: Object) -> void:
	if source == self or _is_held():
		return
	brain.hear(at, loudness)


## A healed deer is no longer an enemy, so it still runs off during a scene.
func _is_held() -> bool:
	return world != null and world.is_held() and brain.state != Brain.State.HEALED


func _physics_process(delta: float) -> void:
	if _is_held():
		velocity = Vector3.ZERO
		_hoof_time = 0.0
		visuals.update(brain.facing, _pose(), 0.0, delta)
		return
	brain.position = ground_position()
	if terrain:
		terrain.space = get_world_3d().direct_space_state
	var move: Vector2 = brain.tick(delta)
	velocity = Vector3(move.x, 0.0, move.y)
	var charging: bool = brain.state == Brain.State.CHARGING
	move_and_slide()
	if charging:
		_check_crash()
	if brain.state == Brain.State.CHARGING and ulun:
		var ulun_ground := Vector2(ulun.global_position.x, ulun.global_position.z)
		if ulun_ground.distance_to(ground_position()) <= config.contact_radius_tiles:
			if brain.touched_ulun() and ulun.has_method("take_charge"):
				ulun.take_charge(global_position)
	_handle_events()
	_update_hooves(delta)
	visuals.update(brain.facing, _pose(), speed(), delta)
	_update_debug()


func _pose() -> String:
	match brain.state:
		Brain.State.WARNING:
			return "warning"
		Brain.State.DAZED:
			return "dazed"
		Brain.State.CHARGING:
			return "charging"
	return ""


## A crash is a head-on hit against something solid; a glancing touch just
## slides along it.
func _check_crash() -> void:
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		var flat := Vector2(normal.x, normal.z).normalized()
		if flat.dot(-brain.charge_direction) >= config.crash_head_on_dot:
			brain.crashed()
			return


func _handle_events() -> void:
	for event in brain.take_events():
		match event:
			"warning":
				_play(_voice, "deer_snort")
			"crash":
				_play(_voice, "deer_crash")
				if noise_bus:
					noise_bus.make_noise(ground_position(), config.crash_loudness, self)
				crashed.emit()
			"hit":
				visuals.show_hit(float(brain.hits) / float(config.hits_to_heal))
				_play(_voice, "deer_hit")
			"healed":
				remove_from_group("enemies")
				visuals.heal()
				set_reveal(EnemyReveal.SHOWN)
				add_to_group(PeopleReveal.GROUP)
				_play(_voice, "deer_heal")
				healed.emit()
			"done":
				left.emit()
				queue_free()


func _update_hooves(delta: float) -> void:
	if speed() < visuals.MOVING_SPEED:
		_hoof_time = 0.0
		return
	var interval: float = config.hoof_interval_charge if brain.state == Brain.State.CHARGING else config.hoof_interval_walk
	_hoof_time += delta
	if _hoof_time >= interval:
		_hoof_time -= interval
		_play(_hooves, "deer_hoof")


func _player(player_name: String) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.name = player_name
	add_child(player)
	return player


func _play(player: AudioStreamPlayer3D, sound_name: String) -> void:
	var sound: Resource = ConfigStore.sound
	player.stream = Sounds.stream(sound_name)
	player.volume_db = Sounds.volume_db(sound_name, sound)
	player.unit_size = Sounds.full_volume_tiles(sound_name, sound)
	player.attenuation_model = sound.fade_model
	player.max_distance = sound.max_distance_tiles
	player.play()


## With show_enemy_debug on, a ring for the hearing range and the state name.
func _update_debug() -> void:
	var on: bool = ConfigStore.debug.show_enemy_debug
	if not on:
		if _debug_label:
			_debug_label.visible = false
			_debug_ring.visible = false
		return
	if _debug_label == null:
		_debug_label = Label3D.new()
		_debug_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_debug_label.no_depth_test = true
		_debug_label.render_priority = 20
		_debug_label.font_size = 48
		_debug_label.pixel_size = 0.01
		_debug_label.position.y = config.body_height + 0.6
		add_child(_debug_label)
		_debug_ring = MeshInstance3D.new()
		_debug_ring.mesh = ImmediateMesh.new()
		_debug_ring.top_level = true
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(1.0, 0.85, 0.3)
		material.render_priority = 20
		material.no_depth_test = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_debug_ring.material_override = material
		add_child(_debug_ring)
	_debug_label.visible = true
	_debug_ring.visible = true
	_debug_label.text = String(Brain.State.keys()[brain.state]).to_lower()
	var mesh: ImmediateMesh = _debug_ring.mesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var r: float = config.hearing_range_tiles
	for i in 65:
		var a := TAU * i / 64.0
		mesh.surface_add_vertex(global_position + Vector3(cos(a) * r, 0.05, sin(a) * r))
	mesh.surface_end()
