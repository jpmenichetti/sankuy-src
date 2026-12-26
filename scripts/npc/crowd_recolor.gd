extends RefCounted
## Villager recoloring: the artists paint every villager with a flat green
## (#4E9A4A) and a flat blue (#3D6FB6); the game swaps those two for a palette.
## `recolor` is the same math as villager_recolor.gdshader, so tests can check it.

const KEY_GREEN := Color("4E9A4A")
const KEY_BLUE := Color("3D6FB6")
const SHADER := preload("res://scripts/npc/villager_recolor.gdshader")


## `pixel` with the key green or blue (within `tolerance`) swapped for `green`
## or `blue`, keeping the shading (the pixel's brightness against the key's).
static func recolor(pixel: Color, green: Color, blue: Color, tolerance: float) -> Color:
	for pair in [[KEY_GREEN, green], [KEY_BLUE, blue]]:
		var key: Color = pair[0]
		var distance := Vector3(pixel.r - key.r, pixel.g - key.g, pixel.b - key.b).length()
		if distance <= tolerance:
			var shade := _luma(pixel) / maxf(_luma(key), 0.001)
			var swap: Color = pair[1]
			return Color(clampf(swap.r * shade, 0.0, 1.0), clampf(swap.g * shade, 0.0, 1.0), clampf(swap.b * shade, 0.0, 1.0), pixel.a)
	return pixel


static func _luma(c: Color) -> float:
	return c.r * 0.299 + c.g * 0.587 + c.b * 0.114


## A material for a villager's sprite with this palette.
static func make_material(green: Color, blue: Color, tolerance: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("palette_green", green)
	m.set_shader_parameter("palette_blue", blue)
	m.set_shader_parameter("tolerance", tolerance)
	return m
