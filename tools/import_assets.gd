extends SceneTree
## Command-line entry for the asset import tool. Run through
## `tools/dev.sh import [name]`: processes assets/requests/<name>.md, or every
## request file when no name is given. Exits with code 1 if anything failed.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Importer := preload("res://tools/import/importer.gd")

const REQUESTS_DIR := "res://assets/requests"
const INCOMING_DIR := "res://assets/incoming"
const OUTPUT_ROOT := "res://assets"


func _initialize() -> void:
	var config := load("res://config/import.tres") as ImportConfig
	var names := OS.get_cmdline_user_args()
	var requests: Array[String] = []
	if names.is_empty():
		for file in DirAccess.get_files_at(REQUESTS_DIR):
			if file.ends_with(".md") and not file.begins_with("_"):
				requests.append(REQUESTS_DIR.path_join(file))
	else:
		for name in names:
			requests.append(REQUESTS_DIR.path_join(name.trim_suffix(".md") + ".md"))

	var any_failed := false
	for path in requests:
		if not FileAccess.file_exists(path):
			print("%s: no such request file" % path)
			any_failed = true
			continue
		var report := Importer.run(path, INCOMING_DIR, OUTPUT_ROOT, config)
		print("%s (status: %s)" % [path.get_file(), report.status])
		for out in report.processed:
			print("  wrote ", out)
		for file in report.missing:
			print("  waiting for ", file, " in assets/incoming/")
		for warning in report.warnings:
			print("  CHECK ", warning)
		for problem in report.failed:
			print("  FAILED ", problem)
		any_failed = any_failed or not report.failed.is_empty()
	quit(1 if any_failed else 0)
