extends Node3D
## How a deer looks: its picture from eight directions like Ulun's (side,
## front, back and the two diagonals, mirrored for the left; poisoned or
## healed), or a few grey blocks while the art is missing. Also draws the faint, detail-less
## shape a hidden deer shows in the fog, and shows sword hits: a white flash,
## a puff of grey ash, and the grey warming a step toward healthy each time.
## A dazed deer has stars and little clouds circling over its head.
## While it moves it plays its drawn walk sheet, or hops once per step until
## the sheets exist.
##
## Reveal states come from the enemy reveal pass: shown, fog or hidden.

const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const Facing := preload("res://scripts/player/facing.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const CHARACTER_DIR := "res://assets/characters/"
## The views a deer can be drawn in, like Ulun's: side, front, back and the
## two diagonals, all facing right (mirrored in code for the left).
const VIEWS := ["side", "front", "back", "front_side", "back_side"]
const STAR_PATH := "res://assets/ui/daze_star.png"
const CLOUD_PATH := "res://assets/ui/daze_cloud.png"
## Drawn over everything else, so the stars read even over a tree crown.
const DAZE_RENDER_PRIORITY := 12
const WALK_FRAMES := 4
## Slower than this, in tiles per second, a deer counts as standing still:
## no walk cycle, no hooves.
const MOVING_SPEED := 0.1
## Drawn after the dimming quad (which has priority 0), so fog shapes stay
## faint instead of disappearing under it.
const FOG_RENDER_PRIORITY := 10
const POISONED_COLOR := Color(0.55, 0.53, 0.52)
const HEALED_COLOR := Color(0.62, 0.36, 0.2)

static var _blurred := {}
static var _white := {}
static var _drawn_star: Texture2D
static var _drawn_cloud: Texture2D

var config: Resource
var reveal_state: int = EnemyReveal.SHOWN
## Where the deer's pictures are read from. Tests point it elsewhere.
var character_dir := CHARACTER_DIR
## The first word of its picture files. A picture this look doesn't have is
## the ordinary deer's.
var look := "deer"

var _textures := {}
var _cycles := {}
## How tall each still picture stands, in tiles.
var _heights := {}
## Per walk sheet: how much to size its frames so the tallest frame stands as
## tall as the still picture.
var _cycle_fit := {}
var _view_key := "poisoned_side"
var _facing_view: Facing
var _step_time := 0.0
var _step_height := 0.0
var _sprite: Sprite3D
var _fog: Sprite3D
var _blocks: Node3D
## How far the picture has faded in, from 0 to 1; below zero until the first
## reveal, which shows or hides it at once.
var _fade := -1.0
var _block_material: StandardMaterial3D
var _fog_material: StandardMaterial3D
var _healed := false
var _heal_time := -1.0
var _pose_time := 0.0
var _pose := ""
var _opacity := 0.25
var _flash: Sprite3D
var _flash_left := 0.0
var _ash: CPUParticles3D
var _ash_bursts := 0
## Share of the grey burnt off so far, from 0 (fully poisoned) to 1.
var _healing := 0.0
var _daze: Node3D
var _daze_turn := 0.0
var _facing := Vector2.RIGHT


func setup(deer_config: Resource) -> void:
	config = deer_config
	_facing_view = Facing.new(config)
	for state in ["poisoned", "healed"]:
		for view in VIEWS:
			var key: String = "%s_%s" % [state, view]
			# Walk sheets only go with stills of the same look.
			var own := look
			var still := _load_picture("%s_%s.png" % [own, key])
			if still == null:
				own = "deer"
				still = _load_picture("deer_%s.png" % key)
			if still:
				_textures[key] = still
				_heights[still] = _standing_height(own, view)
			# Walk sheets: deer_walk_<view>_N (poisoned), deer_walk_healed_<view>_N.
			var sheet: String = "walk_%s" % view if state == "poisoned" else "walk_healed_%s" % view
			var frames: Array[Texture2D] = []
			for i in WALK_FRAMES:
				var frame := _load_picture("%s_%s_%d.png" % [own, sheet, i])
				if frame:
					frames.append(frame)
			if frames.size() == WALK_FRAMES and _textures.has(key):
				_add_cycle(key, frames)
	if _textures.has("poisoned_side"):
		for texture in _textures.values():
			_white_copy(texture) # made now, so the first hit doesn't stall
		_build_sprites()
	else:
		_build_blocks()
	_build_ash()
	_build_daze()


## A stag's antlers stand above the ears; from the side its head hangs low.
func _standing_height(own: String, view: String) -> float:
	if own != "stag":
		return config.sprite_height_tiles
	return config.stag_side_height_tiles if view == "side" else config.stag_height_tiles


## A walk sheet for a still picture, sized so its tallest frame stands as
## tall as the still.
func _add_cycle(key: String, frames: Array[Texture2D]) -> void:
	_cycles[key] = frames
	var tallest := 0.0
	for frame in frames:
		tallest = maxf(tallest, _figure_height(frame))
	_cycle_fit[key] = _figure_height(_textures[key]) / tallest


## A sword hit: flash, ash, and the grey warmed to `healing` (0 to 1) of the
## way to healthy.
func show_hit(healing: float) -> void:
	_healing = clampf(healing, 0.0, 1.0)
	_flash_left = config.hit_flash_seconds
	_apply_ash_settings()
	_ash.amount = maxi(config.hit_ash_amount, 1)
	_ash.restart()
	_ash.emitting = config.hit_ash_amount > 0
	_ash_bursts += 1
	_apply_tint()


## How high the picture is hopping right now, in tiles (0 when still or
## when a drawn walk sheet is playing).
func step_height() -> float:
	return _step_height


## The picture key shown right now (for example "poisoned_front_side"), and
## whether it is mirrored.
func shown_key() -> String:
	return _view_key


func is_flipped() -> bool:
	return _sprite.flip_h if _sprite else false


## True when the deer has drawn walk sheets.
func has_walk_sheet() -> bool:
	return not _cycles.is_empty()


## The picture shown right now, and how tall its figure stands, in tiles.
func shown_texture() -> Texture2D:
	return _sprite.texture if _sprite else null


func shown_figure_height() -> float:
	return _figure_height(_sprite.texture) * _sprite.pixel_size if _sprite else 0.0


## True while the stars over a dazed deer's head are on screen.
func daze_marker_shown() -> bool:
	return _daze.visible


## Where each star is right now, in world space.
func daze_star_positions() -> Array:
	return _daze.get_children().filter(func(c: Node) -> bool: return c.get_meta("star")).map(
		func(c: Node3D) -> Vector3: return c.global_position)


## Share of the grey shown as burnt off (0 to 1).
func healing_shown() -> float:
	return _healing


func is_flashing() -> bool:
	return _flash_left > 0.0


## How many puffs of ash have come off this deer.
func ash_bursts() -> int:
	return _ash_bursts


## Called every physics frame with the way the deer faces, its state and its
## speed. `pose` is "warning", "dazed", "charging" or "".
func update(facing: Vector2, pose: String, speed: float, delta: float) -> void:
	_pose_time = _pose_time + delta if pose == _pose else 0.0
	_pose = pose
	var squash := Vector3.ONE
	if pose == "warning":
		var crouch: float = config.warning_squash
		squash = Vector3(1.0 + crouch * 0.6, 1.0 - crouch, 1.0) # head down, ready to charge
	elif pose == "dazed":
		var wobble: float = sin(_pose_time * TAU * config.dazed_wobble_hz) * config.dazed_wobble
		squash = Vector3(1.0 + wobble, 1.0 - wobble, 1.0)
	if _heal_time >= 0.0:
		_heal_time += delta
		var t := clampf(_heal_time / maxf(config.heal_seconds, 0.001), 0.0, 1.0)
		squash *= 1.0 + config.heal_pop * sin(PI * t) # a little pop as the grey burns off
		if _block_material:
			_block_material.albedo_color = POISONED_COLOR.lerp(HEALED_COLOR, t)
	if _flash_left > 0.0:
		_flash_left -= delta
	_facing = facing
	if _sprite:
		_apply_fade(delta)
	_update_daze(pose == "dazed", delta)
	var moving := speed > MOVING_SPEED
	var charging := pose == "charging"
	if moving:
		_step_time += delta * (config.charge_steps_per_second if charging else config.walk_steps_per_second)
	else:
		_step_time = 0.0
	_step_height = 0.0
	if _sprite:
		_show_view(facing)
		if moving and _cycles.has(_view_key):
			var fps: float = config.charge_fps if charging else config.walk_fps
			var steps_per_second: float = config.charge_steps_per_second if charging else config.walk_steps_per_second
			var frame := int(_step_time / steps_per_second * fps) % WALK_FRAMES
			_set_texture(_cycles[_view_key][frame], _textures[_view_key], _cycle_fit[_view_key])
		elif moving:
			var hop := absf(sin(_step_time * PI))
			_step_height = hop * config.step_bob_height
			squash *= Vector3(1.0 + hop * config.step_squash, 1.0 - hop * config.step_squash, 1.0)
		for sprite in [_sprite, _fog, _flash]:
			sprite.position.y = _step_height
		_sprite.scale = squash
		_fog.scale = squash
		_flash.scale = squash
		var flash_t := clampf(_flash_left / maxf(config.hit_flash_seconds, 0.001), 0.0, 1.0)
		_flash.visible = _flash_left > 0.0 and reveal_state == EnemyReveal.SHOWN
		_flash.modulate = Color(1, 1, 1, config.hit_flash_opacity * flash_t)
	elif _blocks:
		if moving:
			_step_height = absf(sin(_step_time * PI)) * config.step_bob_height
		_blocks.position.y = _step_height
		_blocks.rotation.y = atan2(-facing.y, facing.x)
		_blocks.scale = squash


## The picture's feet and size, whether or not it is on screen, or {} for the
## stand-in blocks.
func card() -> Dictionary:
	if _sprite == null:
		return {}
	var out := LightCard.from_sprite(_sprite)
	out["drawn"] = _sprite.visible
	return out


## Moves the picture toward shown or unseen, dithered while in between.
func _apply_fade(delta: float) -> void:
	if _fade < 0.0:
		return
	var goal := 1.0 if reveal_state == EnemyReveal.SHOWN else 0.0
	var seconds: float = ConfigStore.vision.reveal_fade_seconds
	_fade = goal if seconds <= 0.0 else move_toward(_fade, goal, delta / seconds)
	_sprite.visible = _fade > 0.0
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD if _fade >= 1.0 else SpriteBase3D.ALPHA_CUT_HASH
	_sprite.modulate.a = _fade


## The deer's own picture, or null while it is made of blocks.
func picture_sprite() -> SpriteBase3D:
	return _sprite


## Shown, drawn as a fog shape with the given opacity, or hidden.
func set_reveal(state: int, opacity: float) -> void:
	reveal_state = state
	_opacity = opacity
	if _sprite:
		if _fade < 0.0:
			_fade = 1.0 if state == EnemyReveal.SHOWN else 0.0
			_sprite.visible = state == EnemyReveal.SHOWN
		_fog.visible = state == EnemyReveal.FOG
		_fog.modulate = Color(ConfigStore.vision.fog_shape_color, opacity)
	elif _blocks:
		_blocks.visible = state != EnemyReveal.HIDDEN
		_fog_material.albedo_color = Color(ConfigStore.vision.fog_shape_color, opacity)
		for mesh in _blocks.get_children():
			mesh.material_override = _fog_material if state == EnemyReveal.FOG else null


## Starts the grey burning off.
func heal() -> void:
	_healed = true
	_heal_time = 0.0
	_healing = 1.0
	if _sprite:
		_show_view(_facing)
	_apply_tint()


## Picks the view from where the deer faces on screen, with the same eight
## directions as Ulun. A view not drawn yet shows the side picture instead.
func _show_view(facing: Vector2) -> void:
	var camera := get_viewport().get_camera_3d()
	var yaw := 0.0
	if camera:
		var right := Vector3(camera.global_basis.x.x, 0, camera.global_basis.x.z).normalized()
		yaw = atan2(-right.z, right.x)
	_facing_view.update(facing, yaw)
	var state := "healed" if _healed else "poisoned"
	var key := "%s_%s" % [state, _facing_view.view]
	if not _textures.has(key):
		key = "%s_side" % state
	if not _textures.has(key):
		key = "poisoned_side"
	_view_key = key
	_set_texture(_textures[key])
	_sprite.flip_h = _facing_view.flipped
	_fog.flip_h = _sprite.flip_h
	_flash.flip_h = _sprite.flip_h


## Shows `texture`, sized like `size_from` (its still picture) times `fit`,
## so walk frames don't change the deer's height.
func _set_texture(texture: Texture2D, size_from: Texture2D = null, fit: float = 1.0) -> void:
	if _sprite.texture == texture:
		return
	if size_from == null:
		size_from = texture
	_sprite.texture = texture
	_fog.texture = _blurred_copy(texture, ConfigStore.vision.fog_shape_blur)
	_flash.texture = _white_copy(texture)
	# Sized by the figure, not the canvas, so every view stands the same height.
	_sprite.pixel_size = _heights.get(size_from, config.sprite_height_tiles) / _figure_height(size_from) * float(size_from.get_height()) / float(texture.get_height()) * fit
	_fog.pixel_size = _sprite.pixel_size
	_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # hooves on the origin
	_fog.offset = _sprite.offset
	var flash_texture: Texture2D = _flash.texture
	var ratio := float(texture.get_height()) / float(flash_texture.get_height())
	_flash.pixel_size = _sprite.pixel_size * ratio
	_flash.offset = Vector2(0.0, flash_texture.get_height() / 2.0)


func _build_sprites() -> void:
	_sprite = _new_sprite()
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_fog = _new_sprite()
	_fog.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_fog.transparent = true
	_fog.render_priority = FOG_RENDER_PRIORITY
	_fog.visible = false
	_flash = _new_sprite()
	_flash.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_flash.transparent = true
	_flash.render_priority = FOG_RENDER_PRIORITY + 1
	_flash.visible = false
	_set_texture(_textures["poisoned_side"])


func _new_sprite() -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.shaded = false
	sprite.centered = true
	add_child(sprite)
	return sprite


## Stars and little clouds over the head, circling while the deer is dazed.
## Shown only when the deer itself is drawn, so they never give away a
## hidden deer.
func _update_daze(dazed: bool, delta: float) -> void:
	_daze.visible = dazed and reveal_state == EnemyReveal.SHOWN
	if not _daze.visible:
		_daze_turn = 0.0
		return
	_daze_turn += delta * config.daze_orbit_speed
	var head: Vector3 = Vector3(_facing.x, 0.0, _facing.y) * config.body_radius * 0.8
	head.y = config.sprite_height_tiles + config.daze_height_above
	var marks := _daze.get_children()
	for i in marks.size():
		var a := TAU * (_daze_turn + float(i) / marks.size())
		var mark: Sprite3D = marks[i]
		mark.position = head + Vector3(cos(a), 0.0, sin(a)) * config.daze_orbit_radius
		mark.pixel_size = config.daze_star_size / float(mark.texture.get_height())
		if mark.get_meta("star"):
			mark.modulate = Color.WHITE if ResourceLoader.exists(STAR_PATH) else config.daze_star_color


func _build_daze() -> void:
	_daze = Node3D.new()
	_daze.name = "Daze"
	_daze.visible = false
	add_child(_daze)
	var star: Texture2D = load(STAR_PATH) if ResourceLoader.exists(STAR_PATH) else _star_texture()
	var cloud: Texture2D = load(CLOUD_PATH) if ResourceLoader.exists(CLOUD_PATH) else _cloud_texture()
	# Stars and clouds take turns around the circle.
	for i in config.daze_star_count * 2:
		var is_star: bool = i % 2 == 0
		var mark := Sprite3D.new()
		mark.texture = star if is_star else cloud
		mark.set_meta("star", is_star)
		mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mark.shaded = false
		mark.transparent = true
		mark.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		mark.no_depth_test = true
		mark.render_priority = DAZE_RENDER_PRIORITY
		_daze.add_child(mark)


## A plain five-pointed star with a dark outline, drawn in code until star
## art exists. White, so the configured color can tint it.
static func _star_texture() -> Texture2D:
	if _drawn_star:
		return _drawn_star
	var side := 64
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for y in side:
		for x in side:
			var p := (Vector2(x, y) + Vector2(0.5, 0.5)) / side * 2.0 - Vector2.ONE
			var r := p.length()
			var a := atan2(p.x, -p.y)
			# Radius of a five-pointed star at this angle: 1 at the points.
			var k := absf(fposmod(a, TAU / 5.0) - TAU / 10.0) / (TAU / 10.0)
			var edge := lerpf(0.45, 0.95, k)
			if r <= edge - 0.12:
				image.set_pixel(x, y, Color.WHITE)
			elif r <= edge:
				image.set_pixel(x, y, Color(0.25, 0.2, 0.1))
	_drawn_star = ImageTexture.create_from_image(image)
	return _drawn_star


## A small soft white puff, drawn in code until cloud art exists.
static func _cloud_texture() -> Texture2D:
	if _drawn_cloud:
		return _drawn_cloud
	var side := 64
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	var blobs := [Vector3(0.35, 0.58, 0.24), Vector3(0.55, 0.45, 0.28), Vector3(0.72, 0.6, 0.2)]
	for y in side:
		for x in side:
			var p := (Vector2(x, y) + Vector2(0.5, 0.5)) / side
			var alpha := 0.0
			for b in blobs:
				var d: float = p.distance_to(Vector2(b.x, b.y))
				alpha = maxf(alpha, 1.0 - smoothstep(b.z - 0.03, b.z, d))
			if alpha > 0.0:
				image.set_pixel(x, y, Color(0.97, 0.97, 1.0, alpha * 0.9))
	_drawn_cloud = ImageTexture.create_from_image(image)
	return _drawn_cloud


## The grey warms toward the healing tint as hits add up. The healed
## picture has its own colors, so it is shown untinted.
func _apply_tint() -> void:
	var tint: Color = Color.WHITE if _healed else Color.WHITE.lerp(config.healing_tint, _healing)
	if _sprite:
		_sprite.modulate = Color(tint, _sprite.modulate.a)
	elif _block_material and not _healed:
		_block_material.albedo_color = POISONED_COLOR.lerp(HEALED_COLOR, _healing * 0.6)


## A puff of grey ash flakes, drawn after the dimming so it reads clearly.
func _build_ash() -> void:
	_ash = CPUParticles3D.new()
	_ash.name = "Ash"
	_ash.one_shot = true
	_ash.emitting = false
	_ash.explosiveness = 1.0
	_ash.position.y = config.body_height * 0.6
	_ash.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_ash.direction = Vector3.UP
	# Each flake is a little bigger or smaller than the configured size.
	_ash.scale_amount_min = 0.6
	_ash.scale_amount_max = 1.2
	var quad := QuadMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.render_priority = FOG_RENDER_PRIORITY
	quad.material = material
	_ash.mesh = quad
	add_child(_ash)
	_apply_ash_settings()


## The puff's tunable values, read again on every hit so F5 reaches them.
func _apply_ash_settings() -> void:
	_ash.lifetime = config.hit_ash_seconds
	_ash.emission_sphere_radius = config.body_radius
	_ash.spread = config.hit_ash_spread_degrees
	_ash.initial_velocity_min = minf(config.hit_ash_speed_min, config.hit_ash_speed_max)
	_ash.initial_velocity_max = maxf(config.hit_ash_speed_min, config.hit_ash_speed_max)
	_ash.gravity = Vector3(0, -config.hit_ash_fall, 0)
	var color: Color = config.hit_ash_color
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 1.0))
	fade.set_color(1, Color(color, 0.0))
	_ash.color_ramp = fade
	(_ash.mesh as QuadMesh).size = Vector2.ONE * config.hit_ash_flake_size


## A pure white copy of a picture (same outline), for the hit flash. Made
## at a smaller size, which is plenty for a flash that lasts a moment, with
## a firm cutoff so the faint alpha that compression leaves in empty areas
## doesn't turn into white blocks.
static func _white_copy(texture: Texture2D) -> Texture2D:
	if _white.has(texture):
		return _white[texture]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var side := 256
	image.resize(side, side, Image.INTERPOLATE_BILINEAR)
	for y in side:
		for x in side:
			var a := image.get_pixel(x, y).a
			image.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.35, 0.65, a)))
	var copy := ImageTexture.create_from_image(image)
	_white[texture] = copy
	return copy


## A picture from the character folder, or null when it doesn't exist.
func _load_picture(file: String) -> Texture2D:
	var path := character_dir + file
	if path.begins_with("res://"):
		return load(path) if ResourceLoader.exists(path) else null
	if not FileAccess.file_exists(path):
		return null
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))


## Height in pixels of the drawn figure inside its canvas.
static func _figure_height(texture: Texture2D) -> float:
	return maxf(LightCard.used_rect(texture).size.y, 1.0)


## A soft copy of a picture for the fog shape, made once per picture and
## blur amount.
static func _blurred_copy(texture: Texture2D, blur: int) -> Texture2D:
	var key := [texture, blur]
	if _blurred.has(key):
		return _blurred[key]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var w := image.get_width()
	var h := image.get_height()
	image.resize(maxi(w / blur, 1), maxi(h / blur, 1), Image.INTERPOLATE_BILINEAR)
	image.resize(w, h, Image.INTERPOLATE_BILINEAR)
	var copy := ImageTexture.create_from_image(image)
	_blurred[key] = copy
	return copy


func _build_blocks() -> void:
	_blocks = Node3D.new()
	add_child(_blocks)
	_block_material = StandardMaterial3D.new()
	_block_material.albedo_color = POISONED_COLOR
	_fog_material = StandardMaterial3D.new()
	_fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fog_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fog_material.render_priority = FOG_RENDER_PRIORITY
	var h: float = config.body_height
	# Body, neck and head, then four legs; the deer faces +x.
	_block(Vector3(0.8, 0.35, 0.32), Vector3(0.0, h * 0.62, 0.0))
	_block(Vector3(0.16, 0.35, 0.16), Vector3(0.36, h * 0.85, 0.0))
	_block(Vector3(0.3, 0.2, 0.22), Vector3(0.48, h * 1.0, 0.0))
	for x in [-0.3, 0.3]:
		for z in [-0.1, 0.1]:
			_block(Vector3(0.09, h * 0.45, 0.09), Vector3(x, h * 0.225, z))


func _block(size: Vector3, at: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _block_material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	_blocks.add_child(node)
