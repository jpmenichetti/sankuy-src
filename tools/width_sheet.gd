extends SceneTree
## Draws the width sheet: every character's front picture before and after the
## narrowing in config/character_widths.tres, next to the diagonal it should
## match. Uses the game's own characters and camera angle. Run it with
## tools/dev.sh widths <path.png>.

const VILLAGER := "res://scenes/villager.tscn"
const ULUN := "res://scenes/ulun.tscn"
const CELL := Vector2i(260, 235)
const LEFT := 190
const TOP := 70
const TILE_PIXELS := 190.0
const BACKGROUND := Color("6f8f5a")
const COLUMNS := ["Before", "After", "Diagonal (to match)"]
## name shown, picture name, which way he or she looks, and the diagonal.
const ROWS := [
	["Ulun", "ulun", "front"],
	["Ulun, back", "ulun", "back"],
	["Ñay", "nay", "front"],
	["Yalan", "yalan", "front"],
	["Kalnal", "kalnal", "front"],
	["Villager", "villager_adult", "front"],
	["Child", "villager_child", "front"],
	["Kalunuyki (spirit)", "kalunuyki_spirit", "front"],
]
const NAMES := {"nay": "Ñay", "yalan": "Yalan", "kalnal": "Kalnal"}

var _view: SubViewport
var _camera: Camera3D


func _initialize() -> void:
	_draw.call_deferred()


func _draw() -> void:
	var target := OS.get_cmdline_user_args()[0]
	var widths: Resource = root.get_node("ConfigStore").character_widths
	var rows := ROWS.filter(func(row: Array) -> bool:
		return row[1] == "ulun" or ResourceLoader.exists("res://assets/characters/%s_front.png" % row[1]))
	_build_view(Vector2i(LEFT + CELL.x * COLUMNS.size(), TOP + CELL.y * rows.size()))
	for column in COLUMNS.size():
		_caption(COLUMNS[column], Vector2(LEFT + CELL.x * column, 18), 26)
	for index in rows.size():
		var row: Array = rows[index]
		var percent: float = (1.0 - widths.scale_for(row[1], row[2])) * 100.0
		_caption("%s\n%s%% narrower" % [row[0], String.num(percent, 1)], Vector2(16, TOP + CELL.y * index + 90), 22, LEFT - 20)
		for column in COLUMNS.size():
			var shown: String = row[2] + "_side" if column == 2 else row[2]
			_place(row[1], shown, column == 0, _feet(column, index))
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := _view.get_texture().get_image()
	for index in rows.size():
		var sizes: Array[Vector2i] = []
		for column in COLUMNS.size():
			sizes.append(_drawn_size(picture, Rect2i(LEFT + CELL.x * column, TOP + CELL.y * index, CELL.x, CELL.y)))
		print("%-20s before %s  after %s  diagonal %s  (width x%.3f)" % [rows[index][0], sizes[0], sizes[1], sizes[2], float(sizes[1].x) / maxf(sizes[0].x, 1.0)])
	var result := picture.save_png(target)
	quit(0 if result == OK else 1)


func _build_view(size: Vector2i) -> void:
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.size = size
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_view)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = BACKGROUND
	_view.add_child(environment)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = size.y / TILE_PIXELS
	_camera.rotation_degrees = Vector3(-35.264, 45, 0)
	_camera.position = _camera.basis.z * 50.0
	_camera.far = 100.0
	_view.add_child(_camera)
	_camera.make_current()


## Where the feet go for a cell, on a plane facing the camera.
func _feet(column: int, row: int) -> Vector3:
	var spot := Vector2(LEFT + CELL.x * (column + 0.5), TOP + CELL.y * (row + 0.96)) - _view.size / 2.0
	return (_camera.basis.x * spot.x - _camera.basis.y * spot.y) / TILE_PIXELS


func _place(slug: String, shown: String, full_width: bool, feet: Vector3) -> void:
	var body: Node3D
	var sprite: AnimatedSprite3D
	if slug == "ulun":
		body = load(ULUN).instantiate()
		body.position = feet
		_view.add_child(body)
		body.set_physics_process(false)
		body.set_process(false)
		sprite = body.get_node("Sprite")
		body.facing.view = shown
		body.facing.flipped = false
		body._update_sprite(0.0)
		body.held_sword.visible = false # only his body changes width
	else:
		body = load(VILLAGER).instantiate()
		if slug in NAMES:
			body.id = NAMES[slug]
		else:
			body.picture_slug = slug
		if slug.begins_with("villager_"):
			body.palette.assign([Color("b5533c"), Color("d9b25f")]) # the crowd's own shader
		body.position = feet
		_view.add_child(body)
		body.set_process(false)
		body.set_physics_process(false)
		sprite = body.get_node("Sprite")
		sprite.play(shown if sprite.sprite_frames.has_animation(shown) else "side")
		body._time = 0.0
		body._process(0.0)
	if full_width:
		sprite.scale.x = 1.0


func _caption(text: String, spot: Vector2, size: int, width := 0) -> void:
	var label := Label.new()
	label.text = text
	label.position = spot
	label.add_theme_font_size_override("font_size", size)
	if width > 0:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.custom_minimum_size.x = width
	else:
		label.custom_minimum_size.x = CELL.x
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_view.add_child(label)


## How many pixels wide and tall the character in this cell is.
func _drawn_size(picture: Image, cell: Rect2i) -> Vector2i:
	var empty := picture.get_pixel(cell.position.x + 2, cell.position.y + 2)
	var low := cell.end
	var high := cell.position
	for y in range(cell.position.y, cell.end.y):
		for x in range(cell.position.x, cell.end.x):
			var pixel := picture.get_pixel(x, y)
			if absf(pixel.r - empty.r) + absf(pixel.g - empty.g) + absf(pixel.b - empty.b) > 0.05:
				low = low.min(Vector2i(x, y))
				high = high.max(Vector2i(x, y))
	return (high - low + Vector2i.ONE).max(Vector2i.ZERO)
