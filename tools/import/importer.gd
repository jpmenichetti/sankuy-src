extends RefCounted
## Processes the images listed in one request file: reads each original from
## the incoming folder (never changing it), cleans it up for its kind, and
## writes game-ready copies under the output folder. Sets the request's status
## to "received" once every listed file has been processed.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Background := preload("res://tools/import/background.gd")
const Canvas := preload("res://tools/import/canvas.gd")
const Sheet := preload("res://tools/import/sheet.gd")
const RequestFile := preload("res://tools/import/request_file.gd")

const OUTPUT_FOLDERS := {"character": "characters", "texture": "textures", "ui": "ui", "illustration": "illustrations"}
## Character files with this in their name are sprite sheets (spec: *_walk_side.png).
const SHEET_NAME_MARKER := "_walk_"


## Returns a report: {"request", "processed": Array[String] (output paths),
## "missing": Array[String], "failed": Array[String] ("file: reason"),
## "status": String (after the run)}.
static func run(request_path: String, incoming_dir: String, output_root: String, config: ImportConfig) -> Dictionary:
	var report := {"request": request_path, "processed": [], "missing": [], "failed": [], "status": ""}
	var text := FileAccess.get_file_as_string(request_path)
	if text == "":
		report.failed.append("%s: could not read the request file" % request_path)
		return report
	var request := RequestFile.parse(text)
	if request.has("error"):
		report.failed.append("%s: %s" % [request_path.get_file(), request.error])
		return report
	report.status = request.status

	var out_dir := output_root.path_join(OUTPUT_FOLDERS[request.kind])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))

	for file in request.files:
		var source_path := incoming_dir.path_join(file)
		if not FileAccess.file_exists(source_path):
			report.missing.append(file)
			continue
		var fixes: Dictionary = request.fixes.get(file, RequestFile.no_fixes())
		var result := _process(source_path, request.kind, fixes, out_dir, config)
		if result.has("error"):
			report.failed.append("%s: %s" % [file, result.error])
		else:
			report.processed.append_array(result.outputs)

	var all_done: bool = report.missing.is_empty() and report.failed.is_empty()
	if all_done and request.status == "requested":
		var file := FileAccess.open(request_path, FileAccess.WRITE)
		file.store_string(RequestFile.with_status(text, "received"))
		file.close()
		report.status = "received"
	return report


static func _process(source_path: String, kind: String, fixes: Dictionary, out_dir: String, config: ImportConfig) -> Dictionary:
	var original := Image.load_from_file(source_path)
	if original == null:
		return {"error": "not a readable image"}
	var stem := source_path.get_file().get_basename()
	var images: Array[Image] = []
	var names: Array[String] = []

	if kind == "texture":
		images.append(Canvas.texture(original, config))
		names.append(stem)
	elif kind == "illustration":
		var picture := Canvas.illustration(original, config)
		if picture == null:
			return {"error": "the image is empty after removing the background"}
		images.append(picture)
		names.append(stem)
	else:
		var clean := Background.remove(original, config)
		if kind == "character" and _is_sheet(stem, fixes):
			var frame_count: int = fixes.frames if fixes.frames > 0 else config.default_sheet_frames
			var split := Sheet.split_and_align(clean, frame_count, config)
			if split.has("error"):
				return split
			for i in split.frames.size():
				images.append(split.frames[i])
				names.append("%s_%d" % [stem, i])
		else:
			var placed := Canvas.character_view(clean, config) if kind == "character" else Canvas.ui_icon(clean, config)
			if placed == null:
				return {"error": "the image is empty after removing the background"}
			images.append(placed)
			names.append(stem)

	var outputs: Array[String] = []
	for i in images.size():
		if fixes.mirror:
			images[i].flip_x()
		var out_path := out_dir.path_join(names[i] + ".png")
		var err := images[i].save_png(out_path)
		if err != OK:
			return {"error": "could not save %s (error %d)" % [out_path, err]}
		outputs.append(out_path)
	return {"outputs": outputs}


static func _is_sheet(stem: String, fixes: Dictionary) -> bool:
	return fixes.frames > 0 or stem.contains(SHEET_NAME_MARKER)
