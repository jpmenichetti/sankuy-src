extends SceneTree
## Draws the guardian pictures the game uses until the real ones arrive, out of
## guardian_body_front.png: its back with the big crack, and its front once it is
## healed. Run it after importing a new front picture, then tools/dev.sh check:
##   $GODOT --headless --path . --script tools/make_guardian_stand_ins.gd

const FROM := "res://assets/characters/guardian_body_front.png"
const OUT := "res://assets/characters/guardian_stand_in_%s.png"
const LINE := Color(0.1, 0.075, 0.06)
const PALE := Color(0.93, 1.0, 0.97)
## The face, the chest and the belt, which nobody sees from behind.
const FRONT := [Rect2(300, 60, 335, 285), Rect2(320, 325, 300, 215), Rect2(300, 520, 340, 285)]
## Stone blocks drawn there instead: their lower edges, from left to right.
const JOINTS := [
	[Vector2(330, 205), Vector2(470, 222), Vector2(610, 205)], [Vector2(470, 95), Vector2(466, 215)],
	[Vector2(350, 335), Vector2(465, 350), Vector2(590, 335)], [Vector2(320, 520), Vector2(465, 532), Vector2(615, 520)],
	[Vector2(310, 612), Vector2(465, 624), Vector2(625, 612)], [Vector2(400, 625), Vector2(392, 760)], [Vector2(540, 625), Vector2(548, 760)],
]
const CRACK := [Vector2(505, 350), Vector2(478, 392), Vector2(503, 430), Vector2(455, 480), Vector2(482, 528), Vector2(440, 585), Vector2(462, 625)]
const BRANCHES := [[Vector2(503, 430), Vector2(548, 452), Vector2(560, 482)], [Vector2(455, 480), Vector2(402, 470), Vector2(380, 500)]]


func _initialize() -> void:
	var front := Image.load_from_file(ProjectSettings.globalize_path(FROM))
	front.convert(Image.FORMAT_RGBA8)
	var failed := _back(front).save_png(OUT % "back") != OK
	failed = _healed(front).save_png(OUT % "healed") != OK or failed
	quit(1 if failed else 0)


func _back(front: Image) -> Image:
	var out := front.duplicate() as Image
	for area: Rect2 in FRONT:
		for y in range(int(area.position.y), int(area.end.y)):
			for x in range(int(area.position.x), int(area.end.x)):
				if _is_inside(front, x, y):
					out.set_pixel(x, y, _stone(x, y))
	for joint: Array in JOINTS:
		_stroke(out, front, joint, 13.0, LINE)
	for line: Array in [CRACK] + BRANCHES:
		_stroke(out, front, line, 17.0 if line == CRACK else 11.0, LINE)
	for line: Array in [CRACK] + BRANCHES:
		_stroke(out, front, line, 10.0 if line == CRACK else 5.0, PALE)
	out.flip_x()
	return out


## Away from the outline of the figure.
func _is_inside(image: Image, x: int, y: int) -> bool:
	for step in 12:
		var at := Vector2(x, y) + Vector2.from_angle(TAU * step / 12.0) * 16.0
		if image.get_pixel(clampi(int(at.x), 0, 1023), clampi(int(at.y), 0, 1023)).a < 0.9:
			return false
	return image.get_pixel(x, y).a > 0.9


## Two flat tones, darker away from the light at the top left.
func _stone(x: int, y: int) -> Color:
	var light := Color(0.64, 0.56, 0.5)
	var dark := Color(0.47, 0.41, 0.38)
	var row := fposmod(y - 40.0, 150.0) / 150.0
	return dark if row + (x - 465.0) / 700.0 + 0.06 * sin(x * 0.05) > 0.72 else light


func _stroke(out: Image, front: Image, points: Array, width: float, color: Color) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var area := Rect2(a, Vector2.ZERO).expand(b).grow(width)
		for y in range(int(area.position.y), int(area.end.y)):
			for x in range(int(area.position.x), int(area.end.x)):
				var near := Geometry2D.get_closest_point_to_segment(Vector2(x, y), a, b)
				if near.distance_to(Vector2(x, y)) <= width / 2.0 and front.get_pixel(x, y).a > 0.9:
					out.set_pixel(x, y, color)


## The pale light has gone out of the cracks.
func _healed(front: Image) -> Image:
	var out := front.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a > 0.0 and c.g >= c.r - 0.01 and c.v > 0.42:
				out.set_pixel(x, y, Color(LINE, c.a))
			else:
				out.set_pixel(x, y, Color(minf(c.r * 1.05, 1.0), c.g * 1.01, c.b * 0.97, c.a))
	return out
