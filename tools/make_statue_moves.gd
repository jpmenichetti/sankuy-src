extends SceneTree
## Draws the pictures between the watching statue's three poses, out of those
## three: assets/characters/statue_move_1.png to statue_move_5.png. Two raise
## the head, three lift the blade. Run it after importing new statue pictures,
## then tools/dev.sh check:
##   $GODOT --headless --path . --script tools/make_statue_moves.gd
## A picture drawn by hand with one of these names does just as well.

const FROM := "res://assets/characters/statue_%s.png"
const OUT := "res://assets/characters/statue_move_%d.png"
const SIDE := 512
## Where things are in the pictures, as shares of their side.
const NECK := Vector2(0.5, 0.335)
const HEAD_BOTTOM := 0.345
## Where the hands turn in the blade picture, whose body is further left.
const HANDS := Vector2(0.322, 0.47)
## The hands, the hilt and the blade in the blade picture.
const ARMS := [Rect2(0.262, 0.418, 0.25, 0.108), Rect2(0.505, 0.372, 0.08, 0.2), Rect2(0.575, 0.418, 0.42, 0.108)]

var _bowed: Image
var _raised: Image
var _blade: Image


func _initialize() -> void:
	_bowed = _load("bowed")
	_raised = _load("raised")
	_blade = _load("blade")
	# The bowed head leans over and shrinks to one side; then the raised one,
	# still low, comes the rest of the way up.
	var frames: Array[Image] = [
		_head(_bowed, Vector2(0.94, 0.985), Vector2(0.012, 0.004), 4.0),
		_head(_raised, Vector2(0.95, 0.97), Vector2(-0.008, 0.01), 7.0),
		_lift(72.0, 0.74),
		_lift(46.0, 0.86),
		_lift(18.0, 0.96),
	]
	var failed := false
	for i in frames.size():
		var error := frames[i].save_png(OUT % (i + 1))
		failed = failed or error != OK
		print("wrote %s" % (OUT % (i + 1)) if error == OK else "could not write %s" % (OUT % (i + 1)))
	quit(1 if failed else 0)


func _load(pose: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(FROM % pose))
	image.convert(Image.FORMAT_RGBA8)
	image.resize(SIDE, SIDE, Image.INTERPOLATE_LANCZOS)
	return image


## The raised picture's body, with `from`'s head squeezed, moved and turned
## (degrees clockwise) about the neck.
func _head(from: Image, squeeze: Vector2, move: Vector2, degrees: float) -> Image:
	var out := _raised.duplicate() as Image
	for y in SIDE:
		for x in SIDE:
			var at := Vector2(x, y) / SIDE
			if _is_head(at):
				out.set_pixel(x, y, Color.TRANSPARENT)
	# What the head hides: the neck, dark.
	_paste(out, func(at: Vector2) -> Color:
		var in_neck := absf(at.x - NECK.x) < 0.115 and at.y > 0.325 and at.y < HEAD_BOTTOM + 0.01
		return Color(0.2, 0.16, 0.14) if in_neck else Color.TRANSPARENT)
	_paste(out, func(at: Vector2) -> Color:
		var back := (at - NECK - move).rotated(-deg_to_rad(degrees)) / squeeze + NECK
		return _read(from, back) if _is_head(back) else Color.TRANSPARENT)
	return out


## The helmet, down to between the shoulder plates.
static func _is_head(at: Vector2) -> bool:
	if at.y > HEAD_BOTTOM:
		return false
	var down := clampf((at.y - 0.32) / (HEAD_BOTTOM - 0.32), 0.0, 1.0)
	return absf(at.x - NECK.x) < lerpf(0.2, 0.1, down)


## The blade picture with its arms and blade turned down by `degrees`, and as
## much shorter as they look while they point at the viewer.
func _lift(degrees: float, reach: float) -> Image:
	var out := _blade.duplicate() as Image
	# Take the arms away; behind them is the chest, or nothing.
	for y in SIDE:
		for x in SIDE:
			var at := Vector2(x, y) / SIDE
			if _is_arms(at):
				out.set_pixel(x, y, Color(0.5, 0.42, 0.37) if at.x < 0.435 else Color.TRANSPARENT)
	_paste(out, func(at: Vector2) -> Color:
		var back := (at - HANDS).rotated(-deg_to_rad(degrees)) / reach + HANDS
		return _read(_blade, back) if _is_arms(back) else Color.TRANSPARENT)
	return out


static func _is_arms(at: Vector2) -> bool:
	return ARMS.any(func(part: Rect2) -> bool: return part.has_point(at))


static func _read(image: Image, at: Vector2) -> Color:
	var p := at * SIDE - Vector2(0.5, 0.5)
	var low := Vector2i(p.floor())
	if low.x < 0 or low.y < 0 or low.x >= SIDE - 1 or low.y >= SIDE - 1:
		return Color.TRANSPARENT
	var part := p - Vector2(low)
	var top := image.get_pixelv(low).lerp(image.get_pixelv(low + Vector2i.RIGHT), part.x)
	return top.lerp(image.get_pixelv(low + Vector2i.DOWN).lerp(image.get_pixelv(low + Vector2i.ONE), part.x), part.y)


static func _paste(onto: Image, color_at: Callable) -> void:
	for y in SIDE:
		for x in SIDE:
			var color: Color = color_at.call((Vector2(x, y) + Vector2(0.5, 0.5)) / SIDE)
			if color.a > 0.0:
				onto.set_pixel(x, y, onto.get_pixel(x, y).blend(color))
