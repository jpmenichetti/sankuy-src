extends RefCounted
## Gives every Control under a window the game's font, so no piece of text has
## to ask for it. Emoji are not in the font; the engine falls back to the
## system's emoji font for them.


## The game's font made from the text config: the font file, slightly thickened.
## Null when the file can't be read (the engine's default font stays).
static func make_font(config: Resource) -> Font:
	var base := load(config.font_path) as Font if ResourceLoader.exists(config.font_path) else null
	if base == null:
		return null
	var font := FontVariation.new()
	font.base_font = base
	font.variation_embolden = config.embolden
	return font


## A theme whose default font is the game's font, or null when there is none.
static func make_theme(config: Resource) -> Theme:
	var font := make_font(config)
	if font == null:
		return null
	var theme := Theme.new()
	theme.default_font = font
	return theme


## Sets the theme on a window, so everything under it uses the game's font.
static func apply(window: Window, config: Resource) -> void:
	var theme := make_theme(config)
	if theme != null:
		window.theme = theme


## Sets the theme on each top-level control of a CanvasLayer. A theme does not
## pass through a CanvasLayer, so the window's theme never reaches the HUD.
static func apply_to_layer(layer: CanvasLayer, config: Resource) -> void:
	var theme := make_theme(config)
	if theme == null:
		return
	for child in layer.get_children():
		if child is Control:
			(child as Control).theme = theme


## Sets the theme on one control (and so on everything under it).
static func apply_to_layer_control(control: Control, config: Resource) -> void:
	var theme := make_theme(config)
	if theme != null:
		control.theme = theme
