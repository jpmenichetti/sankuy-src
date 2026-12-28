extends SceneTree
## Draws the guardian with its sword arm in every pose, seen like in the game,
## next to its reference picture, and after those its five views and the pictures
## it shows getting up and going down, all at the same scale. Run it with tools/dev.sh arm-sheet <path.png>.

const CELL := Vector2i(560, 560)
const COLUMNS := 4
const TILE_PIXELS := 170.0


func _initialize() -> void:
	_draw.call_deferred()


func _draw() -> void:
	# Loaded here: the script names an autoload, which only exists once the tree runs.
	var GuardianVisuals: GDScript = load("res://scripts/enemies/guardian_visuals.gd")
	var cfg: Resource = root.get_node("ConfigStore").guardian
	var poses := [["Reference", 0.0, 0.0, 0.0], ["At rest", cfg.rest_degrees, 0.0, 0.0],
		["Shield up", cfg.rest_degrees, 0.0, 1.0], ["Shield halfway", cfg.rest_degrees, 0.0, 0.5], ["Blade raised (the warning)", cfg.raised_degrees, -cfg.lean_back_degrees, 0.0],
		["Mid-swing", (cfg.raised_degrees + cfg.down_degrees) / 2.0, 0.0, 0.0], ["Blade down", cfg.down_degrees, cfg.lean_in_degrees, 0.0],
		["Mirrored", cfg.raised_degrees, -cfg.lean_back_degrees, 1.0]]
	# name, view, pose and whether it is healed.
	var looks := [["View: front", "front", "stand", false], ["View: front side", "front_side", "stand", false], ["View: side", "side", "stand", false],
		["View: back side", "back_side", "stand", false], ["View: back", "back", "stand", false], ["Halfway up", "front", "rise", false],
		["On its knees", "front", "kneel", false], ["Healed, halfway", "front", "rise", true], ["Healed, hands shut", "front", "kneel_shut", true], ["Healed, hand open", "front", "kneel", true]]
	for look: Array in looks:
		poses.append([look[0], cfg.rest_degrees, 0.0, 0.0, look])
	var view := SubViewport.new()
	view.own_world_3d = true
	view.size = Vector2i(CELL.x * COLUMNS, CELL.y * ceili(poses.size() / float(COLUMNS)))
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("6b6660")
	view.add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = view.size.y / TILE_PIXELS
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = camera.basis.z * 50.0
	camera.far = 100.0
	view.add_child(camera)
	camera.make_current()
	for index in poses.size():
		var pose: Array = poses[index]
		var corner := Vector2(CELL * Vector2i(index % COLUMNS, index / COLUMNS))
		var spot := corner + Vector2(CELL.x * (0.38 if pose[0] == "Mirrored" else 0.61), CELL.y * 0.9) - view.size / 2.0
		var feet := (camera.basis.x * spot.x - camera.basis.y * spot.y) / TILE_PIXELS
		if index == 0:
			var picture := Sprite3D.new()
			picture.texture = load("res://assets/characters/guardian_front.png")
			picture.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			picture.pixel_size = cfg.height_tiles / cfg.picture_pixels
			picture.offset.y = cfg.picture_pixels / 2.0
			picture.position = feet
			view.add_child(picture)
		else:
			var guardian: Node3D = GuardianVisuals.new()
			guardian.position = feet
			view.add_child(guardian)
			guardian.setup(cfg)
			guardian.arm_degrees = pose[1]
			guardian.lean_degrees = pose[2]
			guardian.shield_raise = pose[3]
			guardian.flipped = pose[0] == "Mirrored"
			if pose.size() > 4:
				guardian.view = pose[4][1]
				guardian.show_pose(pose[4][2])
				guardian.healed = pose[4][3]
		var label := Label.new()
		label.text = pose[0]
		label.position = corner + Vector2(16, 10)
		label.add_theme_font_size_override("font_size", 26)
		view.add_child(label)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	quit(0 if view.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]) == OK else 1)
