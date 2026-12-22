extends RefCounted
## Makes an image's background transparent. Uses the image's own alpha when
## its border is already transparent; otherwise keys out the flat key color
## (magenta), with a soft edge band that also removes the magenta tint.

const ImportConfig := preload("res://scripts/config/import_config.gd")


## Returns a new RGBA8 image with the background removed. The input is not changed.
static func remove(source: Image, config: ImportConfig) -> Image:
	var image := source.duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	if not has_transparent_border(image, config):
		_key_out(image, config)
	_clear_faint_alpha(image, config.alpha_threshold)
	return image


## True when enough of the image's border pixels are transparent.
static func has_transparent_border(image: Image, config: ImportConfig) -> bool:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0
	var clear := 0
	for x in w:
		for y in [0, h - 1]:
			total += 1
			if image.get_pixel(x, y).a < 0.5:
				clear += 1
	for y in range(1, h - 1):
		for x in [0, w - 1]:
			total += 1
			if image.get_pixel(x, y).a < 0.5:
				clear += 1
	return total > 0 and float(clear) / total >= config.transparent_border_share


static func _key_out(image: Image, config: ImportConfig) -> void:
	var w := image.get_width()
	var h := image.get_height()
	var data := image.get_data()
	var key := config.key_color
	var max_distance := sqrt(3.0)
	var hard := config.key_hard_distance
	var soft := maxf(config.key_soft_distance, hard + 0.001)

	# Pass 1: pixels close to the key color are background.
	var distance := PackedFloat32Array()
	distance.resize(w * h)
	var keyed := PackedByteArray()
	keyed.resize(w * h)
	for p in w * h:
		var i := p * 4
		var dr := data[i] / 255.0 - key.r
		var dg := data[i + 1] / 255.0 - key.g
		var db := data[i + 2] / 255.0 - key.b
		distance[p] = sqrt(dr * dr + dg * dg + db * db) / max_distance
		if distance[p] < hard:
			keyed[p] = 1
			data[i + 3] = 0

	# Pass 2: only pixels next to the background are edge pixels. They blend
	# figure and background, so they get partial alpha and lose the magenta
	# tint. Pixels further inside keep their color, even pinkish or light ones.
	var reach := config.key_edge_width
	for y in h:
		for x in w:
			var p := y * w + x
			if keyed[p] == 1 or not _near_keyed(keyed, w, h, x, y, reach):
				continue
			var i := p * 4
			var r := data[i] / 255.0
			var g := data[i + 1] / 255.0
			var b := data[i + 2] / 255.0
			var spill := minf(r, b) - g
			if spill > 0.0:
				data[i] = roundi((r - spill) * 255.0)
				data[i + 2] = roundi((b - spill) * 255.0)
			if distance[p] < soft:
				data[i + 3] = roundi((distance[p] - hard) / (soft - hard) * data[i + 3])
	image.set_data(w, h, false, Image.FORMAT_RGBA8, data)


static func _near_keyed(keyed: PackedByteArray, w: int, h: int, x: int, y: int, reach: int) -> bool:
	for dy in range(-reach, reach + 1):
		var ny := y + dy
		if ny < 0 or ny >= h:
			continue
		for dx in range(-reach, reach + 1):
			var nx := x + dx
			if nx >= 0 and nx < w and keyed[ny * w + nx] == 1:
				return true
	return false


static func _clear_faint_alpha(image: Image, threshold: float) -> void:
	var data := image.get_data()
	var limit := roundi(threshold * 255.0)
	for i in range(3, data.size(), 4):
		if data[i] < limit:
			data[i] = 0
	image.set_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8, data)
