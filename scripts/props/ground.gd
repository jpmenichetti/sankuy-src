extends RefCounted
## The ground's shapes. Paths, trails, soil and worn earth are painted from the
## grid into one picture of the map (the mask), with rounded corners, and one
## shader draws every floor strip from it. Only the look: what can be walked on
## doesn't change.
##
## Mask channels: red path, green trail and worn earth, blue soil (healthy or
## grey), alpha how grey the soil is.

const SHADER := preload("res://scripts/props/ground.gdshader")
const GRASS_TEXTURE := "res://assets/textures/grass.png"
const PATH_TEXTURE := "res://assets/textures/path.png"
const SOIL_TEXTURE := "res://assets/textures/soil.png"
const SOIL := ["=", "%"]


## True when the ground point `point` (in tiles) is covered by the shape made of
## the tiles for which `inside.call(cell)` is true: outer corners are rounded
## with `radius`, inner corners are filled by the same curve.
static func covered(inside: Callable, point: Vector2, radius: float) -> bool:
	var cell := Vector2i(floori(point.x), floori(point.y))
	var local := point - Vector2(cell) - Vector2(0.5, 0.5)
	var step := Vector2i(1 if local.x >= 0.0 else -1, 1 if local.y >= 0.0 else -1)
	var corner := local.abs() - Vector2.ONE * (0.5 - radius)
	var in_corner := corner.x > 0.0 and corner.y > 0.0
	var beside: bool = inside.call(cell + Vector2i(step.x, 0))
	var above: bool = inside.call(cell + Vector2i(0, step.y))
	if inside.call(cell):
		if in_corner and not beside and not above and not inside.call(cell + step):
			return corner.length() <= radius
		return true
	return in_corner and beside and above and corner.length() >= radius


## The mask for `grid` (tiles changed by `overrides`). `worn` holds
## {center (cell), radius (tiles)} patches of bare earth.
static func mask(grid: RefCounted, overrides: Dictionary, worn: Array, config: Resource) -> Image:
	var per_tile: int = config.mask_pixels_per_tile
	var image := Image.create_empty(grid.width * per_tile, grid.height * per_tile, false, Image.FORMAT_RGBA8)
	var tile := func(cell: Vector2i) -> String: return overrides.get(cell, grid.tile_at(cell.x, cell.y))
	var layers := [
		func(cell: Vector2i) -> bool: return tile.call(cell) == ">",
		func(cell: Vector2i) -> bool: return tile.call(cell) == ":",
		func(cell: Vector2i) -> bool: return tile.call(cell) in SOIL,
	]
	for y in image.get_height():
		for x in image.get_width():
			var point := (Vector2(x, y) + Vector2(0.5, 0.5)) / per_tile
			var color := Color(0, 0, 0, 0)
			for i in layers.size():
				if covered(layers[i], point, config.corner_radius):
					color[i] = 1.0
			for patch in worn:
				var d: float = point.distance_to(Vector2(patch["center"]) + Vector2(0.5, 0.5))
				color.g = maxf(color.g, (1.0 - smoothstep(patch["radius"] * 0.45, patch["radius"], d)) * config.worn_strength)
			color.a = _greyness(tile, point, config.grey_fade_tiles)
			image.set_pixel(x, y, color)
	return image


## How grey the soil is at `point`: 0 among healthy soil, 1 among grey, blended
## over `fade` tiles where they meet.
static func _greyness(tile: Callable, point: Vector2, fade: float) -> float:
	var reach := ceili(fade) + 1
	var grey := 0.0
	var all := 0.0
	var here := Vector2i(floori(point.x), floori(point.y))
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var cell := here + Vector2i(dx, dy)
			var kind: String = tile.call(cell)
			if not kind in SOIL:
				continue
			var weight := maxf(1.0 - point.distance_to(Vector2(cell) + Vector2(0.5, 0.5)) / (fade + 0.5), 0.0)
			all += weight
			if kind == "%":
				grey += weight
	return grey / all if all > 0.0 else 0.0


## The material every floor strip of the map shares.
static func material(grid: RefCounted, overrides: Dictionary, worn: Array, level: Resource, config: Resource) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("mask", ImageTexture.create_from_image(mask(grid, overrides, worn, config)))
	m.set_shader_parameter("map_size", Vector2(grid.width, grid.height))
	m.set_shader_parameter("tiling", level.texture_tiling)
	for entry in [["grass", GRASS_TEXTURE, level.floor_color], ["path", PATH_TEXTURE, level.path_color], ["soil", SOIL_TEXTURE, level.soil_color]]:
		var has := ResourceLoader.exists(entry[1])
		if has:
			m.set_shader_parameter(entry[0] + "_picture", load(entry[1]))
		m.set_shader_parameter(entry[0] + "_color", Color.WHITE if has else entry[2])
	m.set_shader_parameter("grey_soil_color", level.crop_grey_color)
	m.set_shader_parameter("waviness", config.edge_waviness)
	m.set_shader_parameter("softness", config.edge_softness)
	m.set_shader_parameter("tint_strength", config.tint_strength)
	m.set_shader_parameter("tint_size", config.tint_size_tiles)
	return m
