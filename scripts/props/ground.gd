extends RefCounted
## The ground's shapes. Paths, trails, soil and worn earth are painted from the
## grid into one picture of the map (the mask), with rounded corners, and one
## shader draws every floor strip from it. Only the look: what can be walked on
## doesn't change.
##
## Mask channels: red path, green trail and worn earth, blue soil (healthy or
## grey), alpha how grey the soil is.

const SHADER := preload("res://scripts/props/ground.gdshader")
const House := preload("res://scripts/props/house.gd")
const GRASS_TEXTURE := "res://assets/textures/grass.png"
const PATH_TEXTURE := "res://assets/textures/path.png"
const SOIL_TEXTURE := "res://assets/textures/soil.png"
## Cracks, dead grass and noise for grey soil; drawn by tools/make_grey_ground.gd.
const GREY_TEXTURE := "res://assets/textures/grey_ground.png"
const SOIL := ["=", "%"]
## The same number as in the shader.
const MAX_GREEN_SPOTS := 4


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


## The patches of bare earth of a map, as {at (tiles), radius}: the ones its
## companion file lists, and one at every house door, well and exit.
static func worn_patches(grid: RefCounted, overrides: Dictionary, companion: RefCounted, config: Resource) -> Array:
	var out: Array = []
	for row in grid.height:
		for column in grid.width:
			var tile: String = overrides.get(Vector2i(column, row), grid.tile_at(column, row))
			var radius := 0.0
			if tile == "O":
				radius = config.worn_well_radius
			elif tile == ">":
				radius = config.worn_exit_radius
			if radius > 0.0:
				out.append({"at": Vector2(column + 0.5, row + 0.5), "radius": radius})
	if companion == null:
		return out
	for house in companion.buildings:
		out.append({"at": House.door_spot(house["min"], house["max"], house["variant"]), "radius": config.worn_door_radius})
	for patch in companion.worn:
		out.append({"at": Vector2(patch["center"]) + Vector2(0.5, 0.5), "radius": patch["radius"]})
	return out


## The middles of the patches that are still green, in tiles: one around each
## resting stone.
static func green_spots(companion: RefCounted) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for place in companion.resting_places:
		if place["kind"] == "stone":
			out.append(Vector2(place["cell"]) + Vector2(0.5, 0.5))
	return out


## The middle of the grey ground, in tiles.
static func grey_middle(grey: Dictionary) -> Vector2:
	return Vector2(grey["center"]) + grey["half"] + Vector2(0.5, 0.5)


## How far `point` (in tiles) is from the grey ground's middle or rectangle.
static func grey_distance(point: Vector2, grey: Dictionary) -> float:
	return ((point - grey_middle(grey)).abs() - grey["half"]).max(Vector2.ZERO).length()


## The share of the usual ground details and grass marks a map gets: less where
## there are deer to see.
static func calm_share(grid: RefCounted, config: Resource) -> float:
	return config.fight_detail_share if not grid.enemies.is_empty() else 1.0


## The mask for `grid` (tiles changed by `overrides`). `worn` holds
## {at (tiles), radius} patches of bare earth.
static func mask(grid: RefCounted, overrides: Dictionary, worn: Array, config: Resource) -> Image:
	var per_tile: int = config.mask_pixels_per_tile
	var image := Image.create_empty(grid.width * per_tile, grid.height * per_tile, false, Image.FORMAT_RGBA8)
	var tile := func(cell: Vector2i) -> String: return overrides.get(cell, grid.tile_at(cell.x, cell.y))
	var layers := _layers(tile)
	for row in grid.height:
		for column in grid.width:
			_paint_tile(image, Vector2i(column, row), tile, layers, worn, config)
	return image


## Paints the mask pixels of one tile. The tiles around it are looked at once,
## so only pixels near an edge have to be tested shape by shape.
static func _paint_tile(image: Image, here: Vector2i, tile: Callable, layers: Array, worn: Array, config: Resource) -> void:
	var per_tile: int = config.mask_pixels_per_tile
	# For each layer: 0 or 1 when the whole tile is the same, -1 when mixed.
	var whole: Array[int] = []
	for layer: Callable in layers:
		var count := 0
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				count += int(layer.call(here + Vector2i(dx, dy)))
		whole.append(0 if count == 0 else (1 if count == 9 else -1))
	var soil := _soil_near(tile, here, config.grey_fade_tiles)
	var middle := Vector2(here) + Vector2(0.5, 0.5)
	var near := worn.filter(func(patch: Dictionary) -> bool: return middle.distance_to(patch["at"]) <= patch["radius"] + 1.0)
	for y in range(here.y * per_tile, (here.y + 1) * per_tile):
		for x in range(here.x * per_tile, (here.x + 1) * per_tile):
			var point := (Vector2(x, y) + Vector2(0.5, 0.5)) / per_tile
			var color := Color(0, 0, 0, 0)
			for i in layers.size():
				if whole[i] == 1 or (whole[i] == -1 and covered(layers[i], point, config.corner_radius)):
					color[i] = 1.0
			for patch: Dictionary in near:
				var d: float = point.distance_to(patch["at"])
				color.g = maxf(color.g, (1.0 - smoothstep(patch["radius"] * 0.45, patch["radius"], d)) * config.worn_strength)
			if config.field_edge_tiles > 0.0:
				color.g = maxf(color.g, _field_edge(soil, point, config.field_edge_tiles) * config.worn_strength)
			color.a = _greyness(soil, point, config.grey_fade_tiles)
			image.set_pixel(x, y, color)


## The soil tiles close enough to `here` to colour it, as {middle, grey}.
static func _soil_near(tile: Callable, here: Vector2i, fade: float) -> Array:
	var reach := ceili(fade) + 1
	var soil: Array = []
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var cell := here + Vector2i(dx, dy)
			var kind: String = tile.call(cell)
			if kind in SOIL:
				soil.append({"middle": Vector2(cell) + Vector2(0.5, 0.5), "grey": kind == "%"})
	return soil


## 1 right beside a field's soil, falling to 0 `width` tiles away.
static func _field_edge(soil: Array, point: Vector2, width: float) -> float:
	var nearest := INF
	for patch: Dictionary in soil:
		var outside: Vector2 = ((point - patch["middle"]).abs() - Vector2(0.5, 0.5)).max(Vector2.ZERO)
		nearest = minf(nearest, outside.length())
	return 1.0 - smoothstep(0.0, width, nearest)


## How grey the soil is at `point`: 0 among healthy soil, 1 among grey, blended
## over `fade` tiles where they meet.
static func _greyness(soil: Array, point: Vector2, fade: float) -> float:
	var grey := 0.0
	var all := 0.0
	for patch: Dictionary in soil:
		var weight := maxf(1.0 - point.distance_to(patch["middle"]) / (fade + 0.5), 0.0)
		all += weight
		if patch["grey"]:
			grey += weight
	return grey / all if all > 0.0 else 0.0


## The mask of a map, as `mask` paints it. The map remembers its last painting,
## and only the tiles near a change since then are painted again: painting a
## whole map takes over a second, which froze the game when an exit opened.
static func painted(grid: RefCounted, overrides: Dictionary, companion: RefCounted, config: Resource) -> Image:
	var worn := worn_patches(grid, overrides, companion, config)
	var settings := [config.mask_pixels_per_tile, config.corner_radius, config.grey_fade_tiles, config.field_edge_tiles, config.worn_strength]
	var last: Dictionary = grid.ground_paint
	var image: Image
	if last.get("settings") != settings:
		image = mask(grid, overrides, worn, config)
	else:
		image = last["image"].duplicate()
		var tile := func(cell: Vector2i) -> String: return overrides.get(cell, grid.tile_at(cell.x, cell.y))
		var layers := _layers(tile)
		for cell: Vector2i in _stale_cells(grid, overrides, worn, last, config):
			_paint_tile(image, cell, tile, layers, worn, config)
	grid.ground_paint = {"settings": settings, "overrides": overrides.duplicate(), "worn": worn, "image": image}
	return image


## The cells whose painting may differ from `last`: those a changed tile can
## colour, and those under a bare patch that came or went.
static func _stale_cells(grid: RefCounted, overrides: Dictionary, worn: Array, last: Dictionary, config: Resource) -> Array:
	var spots: Array = [] # {middle, reach}
	var old: Dictionary = last["overrides"]
	var reach := ceili(config.grey_fade_tiles) + 1
	var changed := {}
	for cell: Vector2i in old.keys() + overrides.keys():
		if old.get(cell, grid.tile_at(cell.x, cell.y)) != overrides.get(cell, grid.tile_at(cell.x, cell.y)):
			changed[cell] = true
	for cell: Vector2i in changed:
		spots.append({"middle": cell, "reach": reach})
	for patch: Dictionary in worn + last["worn"]:
		if not (patch in worn and patch in last["worn"]):
			spots.append({"middle": Vector2i(Vector2(patch["at"]).floor()), "reach": ceili(patch["radius"]) + 1})
	var out := {}
	var map := Rect2i(0, 0, grid.width, grid.height)
	for spot: Dictionary in spots:
		for dy in range(-spot["reach"], spot["reach"] + 1):
			for dx in range(-spot["reach"], spot["reach"] + 1):
				var cell: Vector2i = spot["middle"] + Vector2i(dx, dy)
				if map.has_point(cell):
					out[cell] = true
	return out.keys()


## What each of the mask's painted channels covers.
static func _layers(tile: Callable) -> Array:
	return [
		func(cell: Vector2i) -> bool: return tile.call(cell) == ">",
		func(cell: Vector2i) -> bool: return tile.call(cell) == ":",
		func(cell: Vector2i) -> bool: return tile.call(cell) in SOIL,
	]


## The material every floor strip of the map shares. `companion` (or null) gives
## the map's worn spots, grey ground and how dry or green it is.
static func material(grid: RefCounted, overrides: Dictionary, companion: RefCounted, level: Resource, config: Resource) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	# A hidden section's ground (no companion) is another picture: not remembered.
	var image := painted(grid, overrides, companion, config) if companion != null else mask(grid, overrides, worn_patches(grid, overrides, companion, config), config)
	m.set_shader_parameter("mask", ImageTexture.create_from_image(image))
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
	var calm := calm_share(grid, config)
	m.set_shader_parameter("tint_strength", config.tint_strength * calm)
	m.set_shader_parameter("tint_size", config.tint_size_tiles)
	if companion != null:
		var spots := PackedVector2Array()
		for at in green_spots(companion):
			spots.append(at)
		m.set_shader_parameter("green_count", mini(spots.size(), MAX_GREEN_SPOTS))
		spots.resize(MAX_GREEN_SPOTS)
		m.set_shader_parameter("green_spots", spots)
		m.set_shader_parameter("green_radius", ConfigStore.rest.green_radius_tiles)
		m.set_shader_parameter("dryness", companion.ground["dryness"])
		m.set_shader_parameter("greenness", companion.ground["greenness"])
		var grey: Dictionary = companion.grey_ground
		if not grey.is_empty():
			m.set_shader_parameter("grey_centre", grey_middle(grey))
			m.set_shader_parameter("grey_half", grey["half"])
			m.set_shader_parameter("grey_radius", grey["radius"])
			m.set_shader_parameter("grey_falloff", grey["falloff"])
			m.set_shader_parameter("grey_color", level.grey_ground_color)
			m.set_shader_parameter("grey_strength", level.grey_ground_strength)
			if ResourceLoader.exists(GREY_TEXTURE):
				m.set_shader_parameter("grey_picture", load(GREY_TEXTURE))
				m.set_shader_parameter("grey_texture", level.grey_ground_texture)
				m.set_shader_parameter("picture_averages", Vector3(_average(GRASS_TEXTURE), _average(PATH_TEXTURE), _average(SOIL_TEXTURE)))
			m.set_shader_parameter("grey_dry_reach", config.grey_dry_reach_tiles)
	return m


static var _averages := {}


## How light a picture is on average, 0 to 1 (1 when it is missing, like the
## white the shader then uses).
static func _average(path: String) -> float:
	if not _averages.has(path):
		_averages[path] = 1.0
		if ResourceLoader.exists(path):
			var image: Image = load(path).get_image()
			if image.is_compressed():
				image.decompress()
			image.resize(1, 1, Image.INTERPOLATE_TRILINEAR)
			_averages[path] = image.get_pixel(0, 0).srgb_to_linear().get_luminance()
	return _averages[path]
