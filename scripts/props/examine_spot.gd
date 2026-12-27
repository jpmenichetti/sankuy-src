extends StaticBody3D
## Something in a room Ulun can look at: he presses Interact beside it and its
## scene plays. The things themselves are built in offerings.gd.

const Chest := preload("res://scripts/props/chest.gd")
const Offerings := preload("res://scripts/props/offerings.gd")

var prompt := "Look"
var kind := ""
var scene := ""


func setup(cell: Vector2i, what: String, scene_id: String, level: Resource, layers: int) -> void:
	name = "ExamineSpot"
	kind = what
	scene = scene_id
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var solid := Offerings.build(self, what, level)
	if solid != Vector3.ZERO:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = solid
		shape.shape = box
		shape.position = Vector3(0, solid.y / 2.0, -0.05)
		add_child(shape)
	add_to_group(Chest.GROUP)


func can_use() -> bool:
	return true


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func head_height() -> float:
	return 0.9
