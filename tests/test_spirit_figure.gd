extends "res://tests/test_case.gd"
## Kalunuyki's see-through figure: when it shows, how it looks and that nothing
## in the game can bump into it.

const Figure := preload("res://scripts/spirit/spirit_figure.gd")
const SpiritConfig := preload("res://scripts/config/spirit_config.gd")
const ULUN_SCENE := "res://scenes/ulun.tscn"

var _world: Node3D
var _allowed := true


func test_he_appears_on_his_first_unmarked_line_and_stays_until_the_end() -> void:
	var figure := await _figure()
	figure.on_line("Ulun", "")
	figure._process(0.1)
	assert_false(figure.visible, "not on Ulun's line")
	figure.on_line("Kalunuyki", "voice")
	figure._process(0.1)
	assert_false(figure.visible, "not on a voice-only line")
	figure.on_line("Kalunuyki", "")
	figure._process(0.1)
	assert_true(figure.visible, "he appears")
	assert_true(figure.shown_opacity() < figure.config.opacity, "fading in")
	figure._process(5.0)
	assert_almost(figure.shown_opacity(), figure.config.opacity, 0.001, "faded in")
	figure.on_line("Ulun", "")
	figure._process(1.0)
	assert_almost(figure.shown_opacity(), figure.config.opacity, 0.001, "he stays while Ulun answers")
	figure.on_scenes_finished()
	figure._process(0.1)
	assert_true(figure.visible, "fading out")
	figure._process(5.0)
	assert_false(figure.visible, "gone")
	_cleanup()


func test_he_flickers_while_he_is_afraid() -> void:
	var figure := await _figure()
	figure.on_line("Kalunuyki", "afraid")
	figure._process(5.0)
	var least := 1.0
	for i in 120:
		figure._process(1.0 / 60.0)
		least = minf(least, figure.flicker())
		assert_true(figure.flicker() >= figure.config.flicker_low - 0.001, "never quite gone")
	assert_true(least < 0.8, "his light shakes")
	figure.on_line("Kalunuyki", "")
	assert_almost(figure.flicker(), 1.0, 0.001, "and steadies on the next line")
	_cleanup()


func test_a_faint_line_dims_him_and_the_next_line_brings_him_back() -> void:
	var figure := await _figure()
	figure.on_line("Kalunuyki", "")
	figure._process(5.0)
	figure.on_line("Kalunuyki", "faint")
	figure._process(5.0)
	assert_almost(figure.shown_opacity(), figure.config.faint_opacity, 0.001, "fainter")
	figure.on_line("Ulun", "")
	figure._process(5.0)
	assert_almost(figure.shown_opacity(), figure.config.opacity, 0.001, "back")
	_cleanup()


func test_without_the_sword_or_with_another_choice_he_never_shows() -> void:
	var figure := await _figure()
	_allowed = false
	figure.on_line("Kalunuyki", "")
	figure._process(1.0)
	assert_false(figure.visible, "no sword")
	_allowed = true
	for choice in ["glow", "off"]:
		figure.config.show = choice
		figure._process(1.0)
		assert_false(figure.visible, choice)
	figure.config.show = "figure"
	figure._process(1.0)
	assert_true(figure.visible, "the choice works during a scene")
	_cleanup()


func test_vanish_removes_him_at_once() -> void:
	var figure := await _figure()
	figure.on_line("Kalunuyki", "")
	figure._process(5.0)
	figure.vanish()
	assert_false(figure.visible, "gone")
	figure._process(0.1)
	assert_false(figure.visible, "and stays gone")
	_cleanup()


func test_nothing_in_the_game_can_notice_him() -> void:
	var figure := await _figure()
	for node in [figure] + figure.find_children("*", "", true, false):
		assert_false(node is CollisionObject3D or node is CollisionShape3D, "%s is no body" % node.name)
		if node is GeometryInstance3D:
			assert_eq(node.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "no shadow")
		for group in ["light_cards", "npcs", "enemies", "fadeable"]:
			assert_false(node.is_in_group(group), "%s is not in %s" % [node.name, group])
	_cleanup()


func test_he_is_drawn_after_the_dimming_and_is_never_solid() -> void:
	var figure := await _figure()
	var post: Node = load("res://scenes/game.tscn").instantiate()
	var dimming: Material = post.get_node("Camera/VisionPost").mesh.material
	assert_true(figure._material.render_priority > dimming.render_priority, "after the dimming")
	post.free()
	var cfg := SpiritConfig.new()
	cfg.opacity = 1.0
	cfg.show = "Figure!"
	var report := cfg.clamp_values()
	assert_true(cfg.opacity < 1.0, "never solid")
	assert_eq(cfg.show, "figure", "an unknown choice is the figure")
	assert_eq(report.size(), 2, "both are reported")
	_cleanup()


func test_he_is_taller_than_ulun_and_turns_with_him() -> void:
	var figure := await _figure()
	figure.on_line("Kalunuyki", "")
	for i in 40:
		figure._process(0.2)
	assert_almost(figure.scale.y, ConfigStore.player.sprite_height_tiles * 1.15, 0.001, "15% taller")
	figure.ulun.facing.flipped = true
	figure._process(0.0)
	assert_true(figure._material.get_shader_parameter("flipped"), "mirrored with Ulun")
	_cleanup()


func test_while_he_rises_from_the_sword_he_stays_behind_ulun() -> void:
	var figure := await _figure()
	var camera := _world.get_viewport().get_camera_3d()
	var toward := Vector3(camera.global_basis.z.x, 0, camera.global_basis.z.z).normalized()
	for view in ["front", "back", "side"]:
		figure.vanish()
		figure.ulun.facing.view = view
		figure.ulun._update_sprite(0.0)
		figure.on_line("Kalunuyki", "")
		for i in 20:
			figure._process(0.05)
			assert_true((figure.global_position - figure.ulun.global_position).dot(toward) < 0.0, "%s, step %d" % [view, i])
	_cleanup()


func test_the_stand_in_shows_without_pictures() -> void:
	var figure := await _figure("res://no_such_folder/")
	assert_false(figure.uses_pictures, "no pictures")
	for view in Figure.VIEWS:
		assert_eq(figure.picture_for(view), "front", "the stand-in for " + view)
	figure.on_line("Kalunuyki", "")
	figure._process(1.0)
	assert_true(figure.visible, "and it shows")
	_cleanup()


func test_the_armored_pictures_are_never_used() -> void:
	assert_true(ResourceLoader.exists("res://assets/characters/kalunuyki_front.png"), "setup: the armored picture is there")
	var figure := await _figure()
	for view in figure._pictures:
		var path: String = figure._pictures[view].resource_path
		assert_true(path == "" or path.contains("kalunuyki_spirit_"), "%s shows %s" % [view, path])
	_cleanup()


func test_a_new_stand_in_color_shows_after_a_reload() -> void:
	var figure := await _figure("res://no_such_folder/")
	figure.config.stand_in_color = Color.RED
	figure.config.emit_changed()
	assert_eq(figure._pictures["front"].get_image().get_pixel(64, 64), Color.RED, "recolored")
	_cleanup()


func test_a_missing_view_uses_the_closest_one() -> void:
	var figure := await _figure()
	figure._pictures = {"front": null, "side": null, "back_side": null}
	assert_eq(figure.picture_for("front_side"), "side", "missing diagonal")
	assert_eq(figure.picture_for("back"), "back_side", "missing back")
	assert_eq(figure.picture_for("side"), "side", "one that exists")
	_cleanup()


func _figure(pictures := "") -> Node3D:
	_allowed = true
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.0
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var ulun: CharacterBody3D = load(ULUN_SCENE).instantiate()
	_world.add_child(ulun)
	await tree.physics_frame
	ulun.set_physics_process(false)
	var figure: Node3D = Figure.new()
	figure.config = SpiritConfig.new()
	figure.ulun = ulun
	figure.may_show = func() -> bool: return _allowed
	if pictures != "":
		figure.character_dir = pictures
	_world.add_child(figure)
	figure.set_process(false)
	return figure


func _cleanup() -> void:
	_world.queue_free()
	_world = null
