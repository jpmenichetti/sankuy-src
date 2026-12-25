extends "res://tests/test_case.gd"
## The game's font (Macondo), its scaling with the window and its coverage of
## the characters the game writes.

const TextTheme := preload("res://scripts/ui/text_theme.gd")
const DialogFiles := ["farm", "village", "ruins"]


func test_a_label_under_a_themed_window_uses_macondo_thickened_by_the_config() -> void:
	var window := Window.new()
	TextTheme.apply(window, ConfigStore.text)
	var label := Label.new()
	window.add_child(label)
	var font: Font = label.get_theme_default_font()
	assert_true(font is FontVariation, "the font is the thickened variation")
	assert_eq((font as FontVariation).base_font.resource_path, "res://assets/fonts/Macondo-Regular.ttf", "Macondo is the base")
	assert_almost((font as FontVariation).variation_embolden, ConfigStore.text.embolden, 0.0001, "embolden comes from the config")
	window.free()


func test_a_missing_font_file_leaves_the_engine_default_in_place() -> void:
	var window := Window.new()
	var config := ConfigStore.TextConfig.new()
	config.font_path = "res://assets/fonts/nothing.ttf"
	TextTheme.apply(window, config)
	assert_true(window.theme == null, "no theme was set")
	window.free()


func test_the_project_scales_text_and_interface_with_the_window() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "canvas items stretch")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand", "wider windows show more, not bars")


func test_text_config_values_are_clamped() -> void:
	var config := ConfigStore.TextConfig.new()
	config.embolden = -3.0
	config.label_size = 0
	var report := config.clamp_values()
	assert_eq(report.size(), 2, "two fields fixed")
	assert_eq(config.label_size, 8, "label size raised to the lowest allowed")


func test_the_font_has_every_letter_the_game_writes() -> void:
	var font := load("res://assets/fonts/Macondo-Regular.ttf") as Font
	var missing := {}
	var files: Array[String] = []
	for name in DialogFiles:
		files.append("res://dialog/%s.txt" % name)
	files.append_array(["res://dialog/terms.json", "res://library/library.txt"])
	for path in files:
		for character in FileAccess.get_file_as_string(path):
			var code := character.unicode_at(0)
			# Emoji and symbols (from U+2190 up) come from the system font; so does the invisible variation selector.
			if code >= 0x2190 or code < 0x20 or code == 0xFE0F:
				continue
			if not font.has_char(code):
				missing[character] = path
	assert_eq(missing, {}, "characters Macondo lacks (the game would draw them in another font)")


func test_the_games_hud_text_uses_the_font_even_behind_a_canvas_layer() -> void:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	tree.root.add_child(game)
	await tree.physics_frame
	for node in [game.get_node("Hud/Label"), game.dialog_box._speaker_name, game.menu]:
		var font: Font = (node as Control).get_theme_default_font()
		assert_true(font is FontVariation and (font as FontVariation).base_font.resource_path.ends_with("Macondo-Regular.ttf"), "%s uses Macondo" % node.name)
	game.queue_free()
	await tree.process_frame


func test_every_dialog_line_fits_in_a_bubble_of_three_lines() -> void:
	var store: Node = load("res://scripts/dialog/dialog_store.gd").new()
	store.load_from("res://dialog")
	var box: Control = load("res://scenes/dialog_box.tscn").instantiate()
	tree.root.add_child(box)
	TextTheme.apply_to_layer_control(box, ConfigStore.text)
	var too_long: Array[String] = []
	for id in store.scenes:
		for item in store.scene(id)["items"]:
			if item["type"] != "line":
				continue
			var problems: Array[String] = []
			box.show_line({}, store.terms.split(item["text"], "t:1", problems))
			box.finish()
			await tree.process_frame
			var lines: int = box._text.get_line_count()
			if lines > 3:
				too_long.append("%s line %d has %d lines" % [id, item["line"], lines])
	assert_eq(too_long, [] as Array[String], "bubbles taller than three lines")
	box.queue_free()
	store.free()
