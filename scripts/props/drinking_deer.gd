extends StaticBody3D
## A healed deer that drinks at the water. It is only there to be seen: it
## stops Ulun's steps like any animal would, but nothing can hit or wake it.

const Visuals := preload("res://scripts/enemies/deer_visuals.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const PeopleReveal := preload("res://systems/vision/people_reveal.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")

var faces := Vector2.RIGHT

var _visuals: Node3D
var _time := 0.0


func setup(entry: Dictionary, layers: int) -> void:
	name = "DrinkingDeer"
	faces = Vector2(entry["faces"] - entry["cell"]).normalized()
	position = Vector3(entry["cell"].x + 0.5, 0.0, entry["cell"].y + 0.5)
	_time = entry["cell"].x * 1.7
	collision_layer = layers
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = ConfigStore.deer.body_radius
	capsule.height = 1.0
	shape.shape = capsule
	shape.position.y = 0.5
	add_child(shape)
	_visuals = Visuals.new()
	_visuals.name = "Visuals"
	if entry["look"] != "":
		_visuals.look = entry["look"]
	add_child(_visuals)


func _ready() -> void:
	add_to_group(LightCard.GROUP)
	add_to_group(PeopleReveal.GROUP)
	_visuals.setup(ConfigStore.deer)
	_visuals.set_reveal(EnemyReveal.SHOWN, 0.0)
	_visuals.heal()
	_visuals.update(faces, "", 0.0, 60.0) # healed long ago


func _process(delta: float) -> void:
	_time += delta
	_visuals.update(faces, "", 0.0, delta)
	var config: Resource = ConfigStore.home
	var down: float = config.drink_squash * (0.5 - 0.5 * cos(_time * TAU / config.drink_seconds))
	_visuals.scale = Vector3(1.0 + down * 0.5, 1.0 - down, 1.0)


func card() -> Dictionary:
	var out: Dictionary = _visuals.card()
	if not out.is_empty() and has_meta(PeopleReveal.LIT_META):
		out["lit"] = true
	return out


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func person_sprite() -> SpriteBase3D:
	return _visuals.picture_sprite()


func set_presence(share: float) -> void:
	_visuals.reveal_state = EnemyReveal.SHOWN if share > 0.0 else EnemyReveal.HIDDEN


func shown_key() -> String:
	return _visuals.shown_key()
