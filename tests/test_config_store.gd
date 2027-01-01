extends "res://tests/test_case.gd"
## The config store: loading, live reload, clamping, the override folder and
## the dev keys that depend on it. Fixture folders live in user:// and are
## injected into the store, so nothing touches the project's real configs.

const Store := preload("res://scripts/autoload/config_store.gd")
const DevKeysScript := preload("res://scripts/autoload/dev_keys.gd")
const OverlayScript := preload("res://scripts/ui/message_overlay.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")
const CameraConfig := preload("res://scripts/config/camera_config.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const DebugConfig := preload("res://scripts/config/debug_config.gd")
const DeerConfig := preload("res://scripts/config/deer_config.gd")
const CombatConfig := preload("res://scripts/config/combat_config.gd")
const SoundConfig := preload("res://scripts/config/sound_config.gd")

const FIXTURE := "user://config_fixture"


func test_project_configs_load_with_the_right_types_and_in_range_values() -> void:
	var store := Store.new()
	var report := store.reload_all()
	assert_true(store.vision is VisionConfig, "vision type")
	assert_true(store.player is PlayerConfig, "player type")
	assert_true(store.camera is CameraConfig, "camera type")
	assert_true(store.level is LevelConfig, "level type")
	assert_true(store.debug is DebugConfig, "debug type")
	assert_true(store.deer is DeerConfig, "deer type")
	assert_true(store.combat is CombatConfig, "combat type")
	assert_true(store.sound is SoundConfig, "sound type")
	for key in ["deer", "combat", "sound", "dialog", "npc"]:
		assert_true(report["files"].has(key), "%s.tres is part of the reload" % key)
	for key in report["files"]:
		assert_true(report["files"][key]["ok"], "%s loads" % key)
		assert_eq(report["files"][key]["clamped"].size(), 0, "%s needs no clamping" % key)
	assert_eq(store.vision.cone_angle_degrees, 90.0, "vision value comes from the file")
	assert_eq(store.player.look_deadzone, 0.25, "player value comes from the file")


func test_reload_updates_the_object_an_earlier_holder_references() -> void:
	var store := Store.new()
	store.reload_all()
	var held := store.vision
	var changes := [0]
	held.changed.connect(func() -> void: changes[0] += 1)
	_write_override("vision", _vision_text("cone_angle_degrees = 120.0"))
	store.override_dir = _fixture_dir()
	var report := store.reload_all()
	assert_true(report["files"]["vision"]["ok"], "vision reloads")
	assert_eq(held.cone_angle_degrees, 120.0, "held reference sees the new value")
	assert_eq(changes[0], 1, "changed fires once")
	_clean()


func test_syntax_error_keeps_old_values_and_names_the_file() -> void:
	var store := Store.new()
	store.reload_all()
	_write_override("vision", "[gd_resource type=\"Resource\"\nthis is not valid ][")
	store.override_dir = _fixture_dir()
	var report: Dictionary = expect_engine_errors(func(): return store.reload_all())
	assert_false(report["files"]["vision"]["ok"], "vision reload fails")
	assert_eq(store.vision.cone_angle_degrees, 90.0, "old value is kept")
	assert_true("\n".join(Store.describe(report)).contains("vision.tres not reloaded"), "message names the file")
	_clean()


func test_wrong_resource_type_is_rejected() -> void:
	var store := Store.new()
	store.reload_all()
	var camera_text := FileAccess.get_file_as_string("res://config/camera.tres")
	_write_override("vision", camera_text)
	store.override_dir = _fixture_dir()
	var report := store.reload_all()
	assert_false(report["files"]["vision"]["ok"], "a camera config saved as vision.tres is rejected")
	assert_eq(store.vision.cone_angle_degrees, 90.0, "old value is kept")
	_clean()


func test_out_of_range_values_are_clamped_and_reported() -> void:
	var store := Store.new()
	_write_override("vision", _vision_text("cone_angle_degrees = 400.0\ncone_range_tiles = -2.0\nray_count = 1000"))
	store.override_dir = _fixture_dir()
	var report := store.reload_all()
	assert_eq(store.vision.cone_angle_degrees, 360.0, "angle clamps to the maximum")
	assert_eq(store.vision.cone_range_tiles, 1.0, "range clamps to the minimum")
	assert_eq(store.vision.ray_count, 256, "ray count clamps to 256")
	var text := "\n".join(Store.describe(report))
	assert_true(text.contains("cone_angle_degrees"), "report lists the angle")
	assert_true(text.contains("cone_range_tiles"), "report lists the range")
	assert_true(text.contains("ray_count"), "report lists the ray count")
	_clean()


func test_override_folder_wins_and_a_missing_folder_falls_back_to_the_packed_copy() -> void:
	var store := Store.new()
	_write_override("vision", _vision_text("cone_angle_degrees = 100.0"))
	store.override_dir = _fixture_dir()
	var report := store.reload_all()
	assert_eq(store.vision.cone_angle_degrees, 100.0, "reads the override folder")
	assert_eq(report["source"], _fixture_dir(), "report names the folder it read")
	assert_eq(store.player.move_speed, 4.0, "a file missing from the override folder uses the packed copy")
	store.vision.cone_angle_degrees = 123.0 # the packed copy must overwrite this
	store.override_dir = _fixture_dir() + "_absent"
	report = store.reload_all()
	assert_eq(store.vision.cone_angle_degrees, 90.0, "absent folder reads the packed copy")
	assert_eq(report["source"], "res://config", "report names the packed folder")
	_clean()


func test_debug_flag_is_never_read_from_the_override_folder() -> void:
	var store := Store.new()
	_write_override("debug", FileAccess.get_file_as_string("res://config/debug.tres").replace(
		"dev_tools_enabled = true", "dev_tools_enabled = false"))
	store.override_dir = _fixture_dir()
	store.reload_all()
	assert_true(store.debug.dev_tools_enabled, "dev tools stay on: the override's debug.tres is ignored")
	_clean()


func test_dev_keys_do_nothing_when_dev_tools_are_off() -> void:
	var store := Store.new()
	store.reload_all()
	var overlay := OverlayScript.new()
	var keys := DevKeysScript.new()
	keys.store = store
	keys.messages = overlay
	var gold_signals := [0]
	keys.gold_preview_changed.connect(func(_on: bool) -> void: gold_signals[0] += 1)
	store.debug.dev_tools_enabled = false
	assert_false(keys.reload_configs(), "reload is ignored")
	assert_false(keys.toggle_gold(), "gold toggle is ignored")
	assert_eq(gold_signals[0], 0, "no gold signal")
	assert_eq(overlay.lines().size(), 0, "no message")
	store.debug.dev_tools_enabled = true
	assert_true(keys.toggle_gold(), "gold toggle works with dev tools on")
	assert_true(keys.gold_preview, "gold preview is on")
	assert_true(keys.reload_configs(), "reload works with dev tools on")
	assert_true(overlay.lines().any(func(l: String) -> bool: return l.begins_with("Configs reloaded")), "reload shows its report")
	overlay.free()
	keys.free()


func test_fight_values_come_from_their_files() -> void:
	var store := Store.new()
	store.reload_all()
	assert_eq(store.deer.hearing_range_tiles, 7.0, "hearing range")
	assert_eq(store.deer.charge_speed, 9.0, "charge speed")
	assert_eq(store.deer.dazed_seconds, 2.5, "dazed time")
	assert_eq(store.deer.hits_to_heal, 3, "hits to heal")
	assert_eq(store.combat.max_hearts, 3, "hearts")
	assert_eq(store.vision.fog_shape_opacity, 0.25, "fog shape opacity")
	assert_true(store.vision.fog_shapes_only_when_moving, "fog shapes only when moving")
	assert_eq(store.vision.cone_angle_degrees, 90.0, "the cone keeps its value")


func test_a_too_fast_charge_is_clamped_and_named() -> void:
	var store := Store.new()
	_write_override("deer", _config_text("deer", "charge_speed = 50.0"))
	store.override_dir = _fixture_dir()
	var report := store.reload_all()
	assert_eq(store.deer.charge_speed, 20.0, "clamped to the maximum")
	assert_true("\n".join(Store.describe(report)).contains("charge_speed"), "report names the field")
	_clean()


func test_a_reloaded_hearing_range_reaches_an_earlier_holder() -> void:
	var store := Store.new()
	store.reload_all()
	var held := store.deer
	_write_override("deer", _config_text("deer", "hearing_range_tiles = 4.5"))
	store.override_dir = _fixture_dir()
	store.reload_all()
	assert_eq(held.hearing_range_tiles, 4.5, "held reference sees the new range")
	_clean()


# --- helpers ---

func _fixture_dir() -> String:
	return ProjectSettings.globalize_path(FIXTURE)


func _vision_text(overrides: String) -> String:
	return _config_text("vision", overrides)


func _config_text(config_name: String, overrides: String) -> String:
	## The project's config file with some lines replaced by the overrides.
	var base := FileAccess.get_file_as_string("res://config/%s.tres" % config_name)
	var keys := {}
	for line in overrides.split("\n"):
		keys[line.split(" = ")[0]] = line
	var out: Array[String] = []
	for line in base.split("\n"):
		var name := line.split(" = ")[0]
		out.append(keys[name] if keys.has(name) else line)
	return "\n".join(out)


func _write_override(name: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(_fixture_dir())
	var file := FileAccess.open(_fixture_dir().path_join(name + ".tres"), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clean() -> void:
	var dir := DirAccess.open(_fixture_dir())
	if dir == null:
		return
	for file in dir.get_files():
		dir.remove(file)


func test_a_release_build_has_no_dev_tools() -> void:
	var store := Store.new()
	store.release_build = true
	store.reload_all()
	assert_false(store.debug.dev_tools_enabled, "off after loading")
	store.debug.dev_tools_enabled = true
	store.reload_all()
	assert_false(store.debug.dev_tools_enabled, "and after reloading")
	store.free()
	var from_project := Store.new()
	from_project.reload_all()
	assert_true(from_project.debug.dev_tools_enabled, "on when run from the project")
	from_project.free()
