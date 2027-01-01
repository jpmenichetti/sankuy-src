extends "res://tests/test_case.gd"
## The importer driven by request files, on fixture folders.

const Fixtures := preload("res://tests/import_fixtures.gd")
const Importer := preload("res://tools/import/importer.gd")
const ImportConfig := preload("res://scripts/config/import_config.gd")

var config := ImportConfig.new()


func test_partial_delivery_processes_what_is_there() -> void:
	var dirs := Fixtures.folders("partial")
	Fixtures.disc_on(Fixtures.MAGENTA).save_png(dirs.incoming.path_join("hero_front.png"))
	var request_path: String = dirs.requests.path_join("hero.md")
	Fixtures.write_text(request_path, Fixtures.request_text("character",
		["hero_front.png", "hero_back.png", "hero_side.png", "hero_walk_side.png"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.processed.size(), 1, "one file processed")
	assert_eq(report.missing, ["hero_back.png", "hero_side.png", "hero_walk_side.png"], "missing files reported")
	assert_eq(report.status, "requested", "status unchanged")
	assert_true(FileAccess.get_file_as_string(request_path).contains("Status: requested"), "request file unchanged")


func test_complete_delivery_marks_request_received() -> void:
	var dirs := Fixtures.folders("complete")
	Fixtures.disc_on(Fixtures.MAGENTA).save_png(dirs.incoming.path_join("gem.png"))
	var request_path: String = dirs.requests.path_join("gem.md")
	var original_text := Fixtures.request_text("ui", ["gem.png"])
	Fixtures.write_text(request_path, original_text)
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	assert_eq(report.status, "received", "status after the run")
	var text := FileAccess.get_file_as_string(request_path)
	assert_eq(text, original_text.replace("Status: requested", "Status: received"), "only the status changed")
	var icon := Image.load_from_file(dirs.out.path_join("ui/gem.png"))
	assert_eq(icon.get_size(), Vector2i(256, 256), "UI icon size")


func test_texture_is_center_cropped_to_a_square() -> void:
	var dirs := Fixtures.folders("texture")
	var source := Image.create_empty(800, 500, false, Image.FORMAT_RGBA8)
	source.fill(Color(0.2, 0.4, 0.9))
	source.fill_rect(Rect2i(0, 0, 100, 500), Color(1, 0, 0))
	source.fill_rect(Rect2i(700, 0, 100, 500), Color(1, 0, 0))
	source.save_png(dirs.incoming.path_join("soil.png"))
	var request_path: String = dirs.requests.path_join("soil.md")
	Fixtures.write_text(request_path, Fixtures.request_text("texture", ["soil.png"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	var texture := Image.load_from_file(dirs.out.path_join("textures/soil.png"))
	assert_eq(texture.get_size(), Vector2i(config.texture_size, config.texture_size), "texture is a configured square")
	for x in [0, config.texture_size - 1]:
		var edge := texture.get_pixel(x, config.texture_size / 2)
		assert_true(edge.r < 0.5, "red side strips are cropped away (x=%d)" % x)
	assert_true(texture.get_pixel(config.texture_size / 2, config.texture_size / 2).b > 0.8, "center survives")


func test_a_body_line_places_by_an_imported_picture() -> void:
	var dirs := Fixtures.folders("body")
	for file in ["hero.png", "hero_armed.png"]:
		Fixtures.disc_on(Fixtures.MAGENTA).save_png(dirs.incoming.path_join(file))
	Fixtures.write_text(dirs.requests.path_join("plain.md"), Fixtures.request_text("character", ["hero.png"]))
	Importer.run(dirs.requests.path_join("plain.md"), dirs.incoming, dirs.out, config)
	Fixtures.write_text(dirs.requests.path_join("armed.md"),
		Fixtures.request_text("character", ["hero_armed.png"], ["hero_armed.png: body=hero"]))
	var report := Importer.run(dirs.requests.path_join("armed.md"), dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	assert_eq(report.warnings, [], "the same head")
	var model := Image.load_from_file(dirs.out.path_join("characters/hero.png"))
	var armed := Image.load_from_file(dirs.out.path_join("characters/hero_armed.png"))
	assert_eq(armed.get_used_rect().size.y, model.get_used_rect().size.y, "his height")
	Fixtures.write_text(dirs.requests.path_join("lost.md"),
		Fixtures.request_text("character", ["hero_armed.png"], ["hero_armed.png: body=nobody"]))
	var lost := Importer.run(dirs.requests.path_join("lost.md"), dirs.incoming, dirs.out.path_join("lost"), config)
	assert_true(str(lost.failed).contains("nobody"), "names the missing picture: %s" % str(lost.failed))
	assert_false(FileAccess.file_exists(dirs.out.path_join("lost/characters/hero_armed.png")), "nothing written")


func test_mirror_fix_flips_the_output() -> void:
	var dirs := Fixtures.folders("mirror")
	var sheet := Fixtures.sheet([300], [120], 300, 400, 380)
	var source := Image.create_empty(400, 400, false, Image.FORMAT_RGBA8)
	source.blit_rect(sheet, Rect2i(0, 0, 300, 400), Vector2i(50, 0))
	source.save_png(dirs.incoming.path_join("hero_back.png"))
	Fixtures.write_text(dirs.requests.path_join("plain.md"), Fixtures.request_text("character", ["hero_back.png"]))
	Importer.run(dirs.requests.path_join("plain.md"), dirs.incoming, dirs.out.path_join("plain"), config)
	Fixtures.write_text(dirs.requests.path_join("mirrored.md"),
		Fixtures.request_text("character", ["hero_back.png"], ["hero_back.png: mirror"]))
	Importer.run(dirs.requests.path_join("mirrored.md"), dirs.incoming, dirs.out.path_join("mirrored"), config)
	var plain := Image.load_from_file(dirs.out.path_join("plain/characters/hero_back.png"))
	var mirrored := Image.load_from_file(dirs.out.path_join("mirrored/characters/hero_back.png"))
	plain.flip_x()
	assert_eq(mirrored.get_data(), plain.get_data(), "mirrored output is the horizontal flip")


func test_crossing_sheet_writes_no_frames() -> void:
	var dirs := Fixtures.folders("crossing")
	Fixtures.sheet([300, 285, 310, 296], [120, 170, 150, 290], 300, 400, 380).save_png(dirs.incoming.path_join("hero_walk_side.png"))
	var request_path: String = dirs.requests.path_join("hero.md")
	Fixtures.write_text(request_path, Fixtures.request_text("character", ["hero_walk_side.png"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed.size(), 1, "the sheet is reported as failed")
	assert_true(str(report.failed).contains("hero_walk_side.png"), "failure names the file")
	assert_false(FileAccess.file_exists(dirs.out.path_join("characters/hero_walk_side_0.png")), "no frames written")
	assert_eq(report.status, "requested", "status unchanged")


func test_sheet_frame_count_comes_from_the_request() -> void:
	var dirs := Fixtures.folders("frames")
	Fixtures.sheet([300, 290, 305], [150, 150, 150], 300, 400, 380).save_png(dirs.incoming.path_join("hero_walk_side.png"))
	var request_path: String = dirs.requests.path_join("hero.md")
	Fixtures.write_text(request_path, Fixtures.request_text("character", ["hero_walk_side.png"], ["hero_walk_side.png: frames=3"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.processed.size(), 3, "three frames written")
	assert_false(FileAccess.file_exists(dirs.out.path_join("characters/hero_walk_side_3.png")), "no fourth frame")


func test_originals_are_never_changed() -> void:
	var dirs := Fixtures.folders("originals")
	Fixtures.disc_on(Fixtures.MAGENTA).save_png(dirs.incoming.path_join("hero_front.png"))
	Fixtures.sheet([300, 285, 310, 296], [120, 170, 150, 135], 300, 400, 380).save_png(dirs.incoming.path_join("hero_walk_side.png"))
	var before := Fixtures.checksums(dirs.incoming)
	var request_path: String = dirs.requests.path_join("hero.md")
	Fixtures.write_text(request_path, Fixtures.request_text("character", ["hero_front.png", "hero_walk_side.png"], ["hero_front.png: mirror"]))
	Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(Fixtures.checksums(dirs.incoming), before, "incoming files have the same checksums")


func test_real_farmer_art_imports_cleanly() -> void:
	# Uses the real originals and a copy of the real request file; writes only
	# to a temporary folder, so the repo is untouched.
	var dirs := Fixtures.folders("real_farmer")
	var request_path: String = dirs.requests.path_join("farmer.md")
	var request_text := FileAccess.get_file_as_string("res://assets/requests/farmer.md")
	Fixtures.write_text(request_path, request_text)
	var before := Fixtures.checksums("res://assets/incoming")
	var report := Importer.run(request_path, "res://assets/incoming", dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	assert_eq(report.missing, [], "nothing missing")
	assert_eq(report.status, "done", "status stays done")
	assert_eq(FileAccess.get_file_as_string(request_path), request_text, "request file unchanged")
	for name in ["farmer_front", "farmer_back", "farmer_side", "farmer_walk_side_0", "farmer_walk_side_1", "farmer_walk_side_2", "farmer_walk_side_3"]:
		var image := Image.load_from_file(dirs.out.path_join("characters/%s.png" % name))
		assert_true(image != null, "%s written" % name)
		if image:
			assert_eq(image.get_size(), Vector2i(1024, 1024), "%s canvas" % name)
			assert_eq(Fixtures.lowest_opaque_row(image), 1023, "%s feet on the bottom edge" % name)
	assert_false(FileAccess.file_exists(dirs.out.path_join("characters/farmer_walk_side_4.png")), "exactly 4 walk frames")
	assert_eq(Fixtures.checksums("res://assets/incoming"), before, "originals unchanged")


func test_illustration_without_transparency_stays_whole_and_is_capped() -> void:
	var dirs := Fixtures.folders("illustration_map")
	var source := Image.create_empty(3000, 2000, false, Image.FORMAT_RGB8)
	source.fill(Color(0.3, 0.6, 0.2))
	source.fill_rect(Rect2i(0, 0, 50, 50), Color(1, 0, 1))
	source.save_png(dirs.incoming.path_join("map.png"))
	var request_path: String = dirs.requests.path_join("map.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["map.png"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	var out := Image.load_from_file(dirs.out.path_join("illustrations/map.png"))
	assert_true(out != null, "written under illustrations")
	if out:
		assert_eq(out.get_size(), Vector2i(config.illustration_max_size, roundi(config.illustration_max_size * 2000.0 / 3000.0)), "long side capped, aspect kept")
		assert_eq(out.get_pixel(1, 1).a, 1.0, "nothing is made transparent, not even magenta-looking corners")


func test_illustration_smaller_than_the_cap_is_not_scaled_up() -> void:
	var dirs := Fixtures.folders("illustration_small")
	var source := Image.create_empty(400, 300, false, Image.FORMAT_RGB8)
	source.fill(Color(0.3, 0.6, 0.2))
	source.save_png(dirs.incoming.path_join("small.png"))
	var request_path: String = dirs.requests.path_join("small.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["small.png"]))
	Importer.run(request_path, dirs.incoming, dirs.out, config)
	var out := Image.load_from_file(dirs.out.path_join("illustrations/small.png"))
	assert_eq(out.get_size(), Vector2i(400, 300), "not enlarged")


func test_illustration_with_transparent_margins_is_trimmed_and_keeps_its_figure() -> void:
	var dirs := Fixtures.folders("illustration_figure")
	Fixtures.disc_on(Color(0, 0, 0, 0), 600, 150.0).save_png(dirs.incoming.path_join("figure.png"))
	var request_path: String = dirs.requests.path_join("figure.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["figure.png"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	var out := Image.load_from_file(dirs.out.path_join("illustrations/figure.png"))
	assert_true(out.get_width() < 400 and out.get_width() >= 298, "trimmed to the disc, uncropped (width %d)" % out.get_width())
	assert_eq(out.get_pixel(out.get_width() / 2, out.get_height() / 2).a, 1.0, "figure stays opaque")
	assert_true(out.get_pixel(0, 0).a < 0.5, "corner stays transparent")


func test_illustration_on_a_magenta_background_loses_the_magenta() -> void:
	var dirs := Fixtures.folders("illustration_magenta")
	var source := Fixtures.disc_on(Fixtures.MAGENTA, 600, 150.0)
	source.save_png(dirs.incoming.path_join("pink.png"))
	var request_path: String = dirs.requests.path_join("pink.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["pink.png"]))
	Importer.run(request_path, dirs.incoming, dirs.out, config)
	var out := Image.load_from_file(dirs.out.path_join("illustrations/pink.png"))
	assert_true(out.get_pixel(0, 0).a < 0.5, "keyed background is transparent")


func test_illustration_run_leaves_the_originals_unchanged() -> void:
	var dirs := Fixtures.folders("illustration_originals")
	Fixtures.disc_on(Color(0, 0, 0, 0), 600, 150.0).save_png(dirs.incoming.path_join("figure.png"))
	var request_path: String = dirs.requests.path_join("figure.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["figure.png"]))
	var before := Fixtures.checksums(dirs.incoming)
	Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(Fixtures.checksums(dirs.incoming), before, "incoming files have the same checksums")


func test_a_layer_keeps_its_full_canvas() -> void:
	var dirs := Fixtures.folders("layer")
	var hills := Image.create_empty(320, 180, false, Image.FORMAT_RGBA8)
	hills.fill(Fixtures.MAGENTA)
	hills.fill_rect(Rect2i(0, 90, 320, 90), Color(0.2, 0.4, 0.2))
	hills.save_png(dirs.incoming.path_join("hills.png"))
	var sky := Image.create_empty(320, 180, false, Image.FORMAT_RGB8)
	sky.fill(Color(0.3, 0.25, 0.6))
	sky.save_png(dirs.incoming.path_join("sky.png"))
	var request_path: String = dirs.requests.path_join("landing.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["hills.png", "sky.png"],
		["hills.png: layer", "sky.png: layer"]))
	var report := Importer.run(request_path, dirs.incoming, dirs.out, config)
	assert_eq(report.failed, [], "no failures")
	var out := Image.load_from_file(dirs.out.path_join("illustrations/hills.png"))
	assert_eq(out.get_size(), Vector2i(320, 180), "nothing is trimmed")
	assert_eq(out.get_pixel(160, 20).a, 0.0, "the magenta half is see-through")
	assert_eq(out.get_pixel(160, 150).a, 1.0)
	var painted := Image.load_from_file(dirs.out.path_join("illustrations/sky.png"))
	assert_eq(painted.get_size(), Vector2i(320, 180))
	assert_eq(painted.get_pixel(0, 0).a, 1.0, "a fully painted layer stays opaque")


func test_a_large_layer_is_capped_by_its_own_limit() -> void:
	var dirs := Fixtures.folders("layer_large")
	var sky := Image.create_empty(3200, 1800, false, Image.FORMAT_RGB8)
	sky.fill(Color(0.3, 0.25, 0.6))
	sky.save_png(dirs.incoming.path_join("sky.png"))
	var request_path: String = dirs.requests.path_join("landing.md")
	Fixtures.write_text(request_path, Fixtures.request_text("illustration", ["sky.png"], ["sky.png: layer"]))
	Importer.run(request_path, dirs.incoming, dirs.out, config)
	var out := Image.load_from_file(dirs.out.path_join("illustrations/sky.png"))
	assert_eq(out.get_size(), Vector2i(config.layer_max_size, roundi(config.layer_max_size * 9.0 / 16.0)))
