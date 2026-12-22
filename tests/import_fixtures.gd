extends RefCounted
## Builds images and folders for the import tool tests. Everything lives under
## user://import_tests/, outside the project, so Godot never imports it.

const MAGENTA := Color(1, 0, 1)
const FIGURE_COLOR := Color(0.1, 0.2, 0.6)
const ROOT := "user://import_tests"


## A disc of FIGURE_COLOR with an antialiased edge on a flat background.
static func disc_on(background: Color, size: int = 600, radius: float = 200.0) -> Image:
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size / 2.0, size / 2.0)
	for y in size:
		for x in size:
			var coverage := clampf(radius + 0.5 - Vector2(x + 0.5, y + 0.5).distance_to(center), 0.0, 1.0)
			image.set_pixel(x, y, background.lerp(FIGURE_COLOR, coverage))
	return image


## A sheet of `heights.size()` figures on a transparent background. Each
## figure is a wide body with a square head on top; the head's center x
## (within its column) is `head_xs[i]`. Columns are `column_width` wide and
## the sheet is `sheet_height` tall, with every figure's feet at `baseline`.
static func sheet(heights: Array, head_xs: Array, column_width: int, sheet_height: int, baseline: int) -> Image:
	var image := Image.create_empty(column_width * heights.size(), sheet_height, false, Image.FORMAT_RGBA8)
	for i in heights.size():
		var h: int = heights[i]
		var hx: int = head_xs[i]
		var head := roundi(h * 0.3)
		var top := baseline - h
		var left := i * column_width
		# Head: a square `head` pixels wide centered on hx.
		image.fill_rect(Rect2i(left + hx - head / 2, top, head, head), FIGURE_COLOR)
		# Body: wider, offset to one side so it doesn't share the head's center.
		image.fill_rect(Rect2i(left + hx - head / 2 - 20, top + head, head + 60, h - head), FIGURE_COLOR)
	return image


## Fresh empty folders for one test: {"incoming", "requests", "out"}.
static func folders(test_name: String) -> Dictionary:
	var base := ROOT.path_join(test_name)
	_remove_tree(ProjectSettings.globalize_path(base))
	var dirs := {"incoming": base.path_join("incoming"), "requests": base.path_join("requests"), "out": base.path_join("out")}
	for key in dirs:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dirs[key]))
	return dirs


static func write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


static func request_text(kind: String, files: Array, import_lines: Array = [], status: String = "requested") -> String:
	var lines := ["# Asset request: test", "Status: %s            # requested / received / done" % status,
		"Kind: %s" % kind, "Used in: tests", "Files to save in assets/incoming/:"]
	for file in files:
		lines.append("  - %s" % file)
	if not import_lines.is_empty():
		lines.append("Import:")
		for entry in import_lines:
			lines.append("  - %s" % entry)
	lines.append("")
	lines.append("## Prompt 1 — keep this text exactly")
	lines.append("Status: this line is part of a prompt and must not change.")
	lines.append("")
	return "\n".join(lines)


## SHA-256 of every file in a folder, by file name.
static func checksums(dir_path: String) -> Dictionary:
	var sums := {}
	for file in DirAccess.get_files_at(dir_path):
		sums[file] = FileAccess.get_sha256(dir_path.path_join(file))
	return sums


## Lowest row with an opaque pixel, or -1.
static func lowest_opaque_row(image: Image) -> int:
	var used := image.get_used_rect()
	return used.position.y + used.size.y - 1 if used.size.y > 0 else -1


## Center x of the opaque pixels in the topmost `rows` opaque rows.
static func top_center_x(image: Image, rows: int) -> float:
	var used := image.get_used_rect()
	var min_x := image.get_width()
	var max_x := -1
	for y in range(used.position.y, mini(used.position.y + rows, image.get_height())):
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				min_x = mini(min_x, x)
				max_x = maxi(max_x, x)
	return (min_x + max_x + 1) / 2.0


static func _remove_tree(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for file in dir.get_files():
		dir.remove(file)
	for sub in dir.get_directories():
		_remove_tree(path.path_join(sub))
	DirAccess.remove_absolute(path)
