extends "res://tests/test_case.gd"
## Which deer picture shows for each direction on screen, with stand-ins for
## views that haven't been drawn yet.

const Visuals := preload("res://scripts/enemies/deer_visuals.gd")
const DIR := "user://deer_views_fixture/"

var _world: Node3D


func test_each_screen_direction_shows_its_view_or_the_side_picture_as_a_stand_in() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED, "poisoned_front": Color.GREEN})
	var cases := [
		[0.0, "poisoned_side", false],     # right on screen
		[90.0, "poisoned_front", false],   # down: toward the camera
		[180.0, "poisoned_side", true],    # left: mirrored side
		[45.0, "poisoned_side", false],    # right-down: no diagonal drawn, side stands in
		[-90.0, "poisoned_side", false],   # up: no back drawn, side stands in
	]
	for c in cases:
		_face(visuals, c[0])
		assert_eq(visuals.shown_key(), c[1], "at %s degrees" % c[0])
		assert_eq(visuals.is_flipped(), c[2], "mirrored at %s degrees" % c[0])
	_cleanup()


func test_a_drawn_diagonal_and_back_view_are_used_when_they_exist() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED, "poisoned_front_side": Color.BLUE,
		"poisoned_back_side": Color.YELLOW, "poisoned_back": Color.CYAN})
	_face(visuals, 45.0)
	assert_eq(visuals.shown_key(), "poisoned_front_side", "right-down")
	_face(visuals, 135.0)
	assert_eq(visuals.shown_key(), "poisoned_front_side", "left-down")
	assert_true(visuals.is_flipped(), "mirrored for the left")
	_face(visuals, -45.0)
	assert_eq(visuals.shown_key(), "poisoned_back_side", "right-up")
	_face(visuals, -90.0)
	assert_eq(visuals.shown_key(), "poisoned_back", "up: away from the camera")
	_cleanup()


func test_a_healed_deer_uses_its_own_views_and_its_side_picture_as_the_stand_in() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED, "poisoned_back": Color.CYAN,
		"healed_side": Color.ORANGE, "healed_back": Color.BROWN})
	visuals.heal()
	_face(visuals, -90.0)
	assert_eq(visuals.shown_key(), "healed_back", "its own back view")
	_face(visuals, 90.0)
	assert_eq(visuals.shown_key(), "healed_side", "no healed front drawn: its side stands in")
	_cleanup()


func test_the_ash_puff_and_the_daze_wobble_follow_the_config() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED})
	visuals.config.hit_ash_seconds = 1.5
	visuals.config.hit_ash_spread_degrees = 30.0
	visuals.config.hit_ash_flake_size = 0.2
	visuals.show_hit(0.3)
	var ash: CPUParticles3D = visuals.get_node("Ash")
	assert_almost(ash.lifetime, 1.5, 0.001, "puff duration from the config")
	assert_almost(ash.spread, 30.0, 0.001, "spread from the config")
	assert_almost((ash.mesh as QuadMesh).size.x, 0.2, 0.001, "flake size from the config")
	_cleanup()


func test_a_newly_seen_deer_fades_in_within_the_fade_time() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED})
	visuals.set_reveal(2, 0.25) # hidden
	var picture: Sprite3D = visuals.get_children().filter(func(c: Node) -> bool: return c is Sprite3D)[0]
	assert_false(picture.visible, "hidden at once the first time")
	visuals.set_reveal(0, 0.25) # shown
	visuals.update(Vector2.RIGHT, "", 0.0, ConfigStore.vision.reveal_fade_seconds / 2.0)
	assert_true(picture.visible and picture.modulate.a < 1.0, "part way")
	visuals.update(Vector2.RIGHT, "", 0.0, ConfigStore.vision.reveal_fade_seconds)
	assert_almost(picture.modulate.a, 1.0, 0.001, "fully drawn")
	visuals.set_reveal(2, 0.25)
	visuals.update(Vector2.RIGHT, "", 0.0, ConfigStore.vision.reveal_fade_seconds)
	assert_false(picture.visible, "gone again")
	_cleanup()


# --- helpers ---

func test_a_stag_uses_its_own_pictures_and_the_deers_for_the_ones_it_lacks() -> void:
	var visuals := await _visuals({"poisoned_side": Color.RED, "poisoned_back": Color.CYAN, "healed_side": Color.ORANGE}, {"poisoned_side": Color.BLUE})
	var config := DeerConfig.new()
	_face(visuals, 0.0)
	assert_almost(visuals.shown_figure_height(), config.stag_side_height_tiles, 0.01, "its own side, at the stag's height")
	_face(visuals, -90.0)
	assert_eq(visuals.shown_key(), "poisoned_back", "the deer's back view")
	assert_almost(visuals.shown_figure_height(), config.sprite_height_tiles, 0.01, "at the deer's height")
	visuals.heal()
	_face(visuals, 0.0)
	assert_eq(visuals.shown_key(), "healed_side", "and the deer's healed colors")
	_cleanup()


func _visuals(pictures: Dictionary, stag: Dictionary = {}) -> Node3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	_world.add_child(camera)
	camera.make_current()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + f))
	for look in [["deer", pictures], ["stag", stag]]:
		for key in look[1]:
			var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
			image.fill_rect(Rect2i(8, 16, 48, 48), look[1][key])
			image.save_png(ProjectSettings.globalize_path(DIR + "%s_%s.png" % [look[0], key]))
	var visuals: Node3D = Visuals.new()
	if not stag.is_empty():
		visuals.look = "stag"
	visuals.character_dir = DIR
	_world.add_child(visuals)
	visuals.setup(DeerConfig.new())
	await tree.process_frame
	return visuals


## Faces the deer `degrees` around the screen (0 = right, 90 = down) and lets
## the view settle.
func _face(visuals: Node3D, degrees: float) -> void:
	var camera := _world.get_viewport().get_camera_3d()
	var right := Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized()
	var down := Vector2(camera.global_basis.z.x, camera.global_basis.z.z).normalized()
	var a := deg_to_rad(degrees)
	var facing := (right * cos(a) + down * sin(a)).normalized()
	visuals.update(facing, "", 0.0, 1.0 / 60.0)


func _cleanup() -> void:
	_world.free()
	_world = null
