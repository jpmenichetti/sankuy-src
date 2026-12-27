extends SceneTree
## Draws assets/textures/grey_ground.png, the repeating picture the ground
## shader reads for grey soil, so it needn't work the shapes out every frame:
##   red    how far a point is from the nearest crack (0 on it, 1 half a plate away)
##   green  small fans of dead grass, as strokes that point up on the screen
##   blue   soft noise
## Run it after changing a shape here, then tools/dev.sh check to import it:
##   $GODOT --headless --path . --script tools/make_grey_ground.gd

const OUT := "res://assets/textures/grey_ground.png"
const SIDE := 1024
## How many plates, fans and noise spots fit across the picture. The shader
## divides by the same numbers.
const PLATES := 12
const FANS := 16
const SPOTS := 32

var _rows: Array[PackedByteArray] = []
var _seeds: Array[Vector2] = []
var _spots := PackedFloat32Array()


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in PLATES * PLATES:
		_seeds.append(Vector2(rng.randf_range(0.1, 0.9), rng.randf_range(0.1, 0.9)))
	for i in SPOTS * SPOTS:
		_spots.append(rng.randf())
	var straw := _straw(rng)
	_rows.resize(SIDE)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_draw_row.bind(straw), SIDE))
	var bytes := PackedByteArray()
	for row in _rows:
		bytes.append_array(row)
	var error := Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RGB8, bytes).save_png(OUT)
	print("wrote %s" % OUT if error == OK else "could not write %s" % OUT)
	quit(0 if error == OK else 1)


func _draw_row(y: int, straw: PackedFloat32Array) -> void:
	var row := PackedByteArray()
	row.resize(SIDE * 3)
	for x in SIDE:
		var at := Vector2(x + 0.5, y + 0.5) / SIDE
		row[x * 3] = roundi(clampf(_to_crack(at * PLATES) * 2.0, 0.0, 1.0) * 255.0)
		row[x * 3 + 1] = roundi(straw[y * SIDE + x] * 255.0)
		row[x * 3 + 2] = roundi(_noise(at * SPOTS) * 255.0)
	_rows[y] = row


## The distance to the line between the two nearest plates.
func _to_crack(p: Vector2) -> float:
	var cell := Vector2i(p.floor())
	var near: Array[Vector2] = []
	var nearest := Vector2(9, 9)
	for y in range(-2, 3):
		for x in range(-2, 3):
			var there := cell + Vector2i(x, y)
			var to: Vector2 = Vector2(there) + _seeds[posmod(there.y, PLATES) * PLATES + posmod(there.x, PLATES)] - p
			near.append(to)
			if to.length_squared() < nearest.length_squared():
				nearest = to
	var out := 8.0
	for to in near:
		var between := to - nearest
		if between.length_squared() > 0.0001:
			out = minf(out, (0.5 * (to + nearest)).dot(between.normalized()))
	return out


func _noise(p: Vector2) -> float:
	var i := Vector2i(p.floor())
	var f := p - p.floor()
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	var spot := func(x: int, y: int) -> float: return _spots[posmod(y, SPOTS) * SPOTS + posmod(x, SPOTS)]
	return lerpf(lerpf(spot.call(i.x, i.y), spot.call(i.x + 1, i.y), f.x), lerpf(spot.call(i.x, i.y + 1), spot.call(i.x + 1, i.y + 1), f.x), f.y)


func _straw(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(SIDE * SIDE)
	var unit := float(SIDE) / FANS
	for row in FANS:
		for column in FANS:
			if rng.randf() < 0.25:
				continue
			var foot := (Vector2(column, row) + Vector2(rng.randf_range(0.2, 0.8), rng.randf_range(0.2, 0.8))) * unit
			var tall := rng.randf_range(0.28, 0.5) * unit
			var lean := rng.randf_range(-0.2, 0.2)
			for k in [-1, 0, 1]:
				# Up on the screen is toward -x, -z on the ground.
				_stroke(out, foot, Vector2.from_angle(-PI * 0.75 + k * 0.55 + lean) * tall, unit)
	return out


## One blade from `foot` along `reach`, thin at its tip.
func _stroke(out: PackedFloat32Array, foot: Vector2, reach: Vector2, unit: float) -> void:
	var low := Vector2i(foot.min(foot + reach).floor()) - Vector2i(5, 5)
	var high := Vector2i(foot.max(foot + reach).ceil()) + Vector2i(5, 5)
	for y in range(low.y, high.y):
		for x in range(low.x, high.x):
			var from_foot := Vector2(x + 0.5, y + 0.5) - foot
			var up := clampf(from_foot.dot(reach) / reach.length_squared(), 0.0, 1.0)
			var wide := lerpf(0.05, 0.015, up) * unit
			var ink := 1.0 - smoothstep(wide * 0.5, wide + 0.6, from_foot.distance_to(reach * up))
			var i := posmod(y, SIDE) * SIDE + posmod(x, SIDE)
			out[i] = maxf(out[i], ink)
