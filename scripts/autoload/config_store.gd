extends Node
## Loads every tunable config in config/ and can reload them while the game
## runs. All game code reads configs from here instead of calling load().
##
## A reload copies the new values onto the same objects, so code that already
## holds a config sees them. A file that fails to load or has the wrong type
## leaves the old values in place; out-of-range values are clamped. The report
## says what happened.

const VisionConfig := preload("res://scripts/config/vision_config.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")
const CameraConfig := preload("res://scripts/config/camera_config.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const DebugConfig := preload("res://scripts/config/debug_config.gd")
const DeerConfig := preload("res://scripts/config/deer_config.gd")
const CombatConfig := preload("res://scripts/config/combat_config.gd")
const SoundConfig := preload("res://scripts/config/sound_config.gd")
const MusicConfig := preload("res://scripts/config/music_config.gd")
const DialogConfig := preload("res://scripts/config/dialog_config.gd")
const NpcConfig := preload("res://scripts/config/npc_config.gd")
const SwordLookConfig := preload("res://scripts/config/sword_look_config.gd")
const SwordHandsConfig := preload("res://scripts/config/sword_hands_config.gd")
const SwordEyesConfig := preload("res://scripts/config/sword_eyes_config.gd")
const CharacterWidthsConfig := preload("res://scripts/config/character_widths_config.gd")
const SpiritConfig := preload("res://scripts/config/spirit_config.gd")
const MenuConfig := preload("res://scripts/config/menu_config.gd")
const TitleConfig := preload("res://scripts/config/title_config.gd")
const ObjectiveConfig := preload("res://scripts/config/objective_config.gd")
const TextConfig := preload("res://scripts/config/text_config.gd")
const GroundConfig := preload("res://scripts/config/ground_config.gd")
const ChestConfig := preload("res://scripts/config/chest_config.gd")
const RestConfig := preload("res://scripts/config/rest_config.gd")
const HerdConfig := preload("res://scripts/config/herd_config.gd")
const PuzzleConfig := preload("res://scripts/config/puzzle_config.gd")
const GuardianConfig := preload("res://scripts/config/guardian_config.gd")
const PicturesConfig := preload("res://scripts/config/pictures_config.gd")
const HomeConfig := preload("res://scripts/config/home_config.gd")
const TimeOfDayConfig := preload("res://scripts/config/time_of_day_config.gd")

const PACKED_DIR := "res://config"
const LEVELS_PACKED_DIR := "res://levels"
## Read from the packed copy only, so an edited file next to the app can't turn dev tools on.
const ALWAYS_PACKED := ["debug"]

## Emitted after every reload with the report from reload_all().
signal reloaded(report: Dictionary)

var vision := VisionConfig.new()
var player := PlayerConfig.new()
var camera := CameraConfig.new()
var level := LevelConfig.new()
var debug := DebugConfig.new()
var deer := DeerConfig.new()
var combat := CombatConfig.new()
var sound := SoundConfig.new()
var music := MusicConfig.new()
var dialog := DialogConfig.new()
var npc := NpcConfig.new()
var sword_look := SwordLookConfig.new()
var sword_hands := SwordHandsConfig.new()
var sword_eyes := SwordEyesConfig.new()
var character_widths := CharacterWidthsConfig.new()
var spirit := SpiritConfig.new()
var menu := MenuConfig.new()
var title := TitleConfig.new()
var text := TextConfig.new()
var objective := ObjectiveConfig.new()
var ground := GroundConfig.new()
var chest := ChestConfig.new()
var rest := RestConfig.new()
var herd := HerdConfig.new()
var puzzle := PuzzleConfig.new()
var guardian := GuardianConfig.new()
var pictures := PicturesConfig.new()
var home := HomeConfig.new()
## The time-of-day presets by name ("morning", "interior_dark"): each one is
## config/time_of_day/<name>.tres.
var time_of_day := {}

## Folder with config files that win over the packed copies. Empty means
## "use res://config". In the exported app this is the repo's config folder
## next to the app bundle, when it exists.
var override_dir := ""
## True in an exported game, which has no test keys. Tests set it.
var release_build := not OS.is_debug_build()

var _kinds := {
	"vision": VisionConfig,
	"player": PlayerConfig,
	"camera": CameraConfig,
	"level": LevelConfig,
	"debug": DebugConfig,
	"deer": DeerConfig,
	"combat": CombatConfig,
	"sound": SoundConfig,
	"music": MusicConfig,
	"dialog": DialogConfig,
	"npc": NpcConfig,
	"sword_look": SwordLookConfig,
	"sword_hands": SwordHandsConfig,
	"sword_eyes": SwordEyesConfig,
	"character_widths": CharacterWidthsConfig,
	"spirit": SpiritConfig,
	"menu": MenuConfig,
	"title": TitleConfig,
	"text": TextConfig,
	"objective": ObjectiveConfig,
	"ground": GroundConfig,
	"chest": ChestConfig,
	"rest": RestConfig,
	"herd": HerdConfig,
	"puzzle": PuzzleConfig,
	"guardian": GuardianConfig,
	"pictures": PicturesConfig,
	"home": HomeConfig,
}

## The presets a map can name.
const PRESETS := ["morning", "interior_dark", "overcast", "dusk", "night"]


func _init() -> void:
	for preset in PRESETS:
		time_of_day[preset] = TimeOfDayConfig.new()


func _ready() -> void:
	override_dir = exported_app_config_dir()
	reload_all()


## The repo's config folder next to the exported app (build/Sankuy.app ->
## config/), or "" when running from the project or when it isn't there. Only the
## Mac app sits inside the repo; other builds always use their packed files.
static func exported_app_config_dir() -> String:
	if OS.has_feature("editor") or not OS.has_feature("macos"):
		return ""
	# .../build/Sankuy.app/Contents/MacOS/Sankuy -> .../build
	var build_dir := OS.get_executable_path().get_base_dir().get_base_dir().get_base_dir().get_base_dir()
	var candidate := build_dir.path_join("../config").simplify_path()
	return candidate if DirAccess.dir_exists_absolute(candidate) else ""


## The folder holding the repo's levels next to the exported app, or "".
static func exported_app_levels_dir() -> String:
	var config_dir := exported_app_config_dir()
	if config_dir == "":
		return ""
	var candidate := config_dir.get_base_dir().path_join("levels")
	return candidate if DirAccess.dir_exists_absolute(candidate) else ""


## The folder configs are read from right now.
func source_dir() -> String:
	if override_dir != "" and DirAccess.dir_exists_absolute(override_dir):
		return override_dir
	return PACKED_DIR


## Reloads every config file. Returns {"source": folder, "files": {name:
## {"ok": bool, "path": String, "error": String, "clamped": Array[String]}}}.
func reload_all() -> Dictionary:
	var report := {"source": source_dir(), "files": {}}
	for key in _kinds:
		var dir: String = PACKED_DIR if key in ALWAYS_PACKED else report["source"]
		report["files"][key] = _reload_one(key, dir)
	for preset in PRESETS:
		var dir: String = report["source"]
		report["files"]["time_of_day/" + preset] = _reload_one("time_of_day/" + preset, dir)
	if release_build:
		debug.dev_tools_enabled = false
	reloaded.emit(report)
	return report


## Plain-language lines for the screen: what was read, what failed, what was
## clamped.
static func describe(report: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	var failed := 0
	for key in report["files"]:
		var entry: Dictionary = report["files"][key]
		if not entry["ok"]:
			failed += 1
			lines.append("%s.tres not reloaded, kept the old values: %s" % [key, entry["error"]])
		for note in entry["clamped"]:
			lines.append("%s.tres %s" % [key, note])
	var head := "Configs reloaded from %s" % report["source"]
	if failed > 0:
		head += " (%d failed)" % failed
	lines.push_front(head)
	return lines


func _reload_one(key: String, dir: String) -> Dictionary:
	var path := dir.path_join(key + ".tres")
	if not FileAccess.file_exists(path):
		path = PACKED_DIR.path_join(key + ".tres")
	var entry := {"ok": false, "path": path, "error": "", "clamped": [] as Array[String]}
	var loaded := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if loaded == null:
		entry["error"] = "the file could not be read (check it for typos)"
		return entry
	var expected: Script = _kinds.get(key, TimeOfDayConfig)
	var script := loaded.get_script() as Script
	if script == null or script.resource_path != expected.resource_path:
		entry["error"] = "the file is not a %s config" % key
		return entry
	entry["clamped"] = loaded.clamp_values()
	var live: Resource = time_of_day[key.trim_prefix("time_of_day/")] if key.begins_with("time_of_day/") else get(key)
	live.copy_from(loaded)
	live.emit_changed()
	entry["ok"] = true
	return entry
