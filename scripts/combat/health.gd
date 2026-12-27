extends RefCounted
## Ulun's hearts. After a hit he can't be hurt again for a moment. Pure logic.

## Emitted whenever the hearts change.
signal changed(hearts: int, max_hearts: int)
## Emitted once, when the last heart is lost.
signal died

var config: Resource
var hearts := 0
var max_hearts := 0
## While true nothing can hurt him (a scene is playing, a chest is opening).
var protected := false
var _unhurtable := 0.0


func _init(combat_config: Resource) -> void:
	config = combat_config
	reset()


## Back to full hearts, hurtable at once.
func reset() -> void:
	max_hearts = config.max_hearts
	hearts = max_hearts
	_unhurtable = 0.0
	changed.emit(hearts, max_hearts)


func tick(delta: float) -> void:
	_unhurtable = maxf(_unhurtable - delta, 0.0)


## Takes `amount` hearts. Returns true when the hit landed.
func take(amount: int) -> bool:
	if is_dead() or protected or _unhurtable > 0.0:
		return false
	hearts = maxi(hearts - amount, 0)
	_unhurtable = config.unhurtable_seconds
	changed.emit(hearts, max_hearts)
	if hearts == 0:
		died.emit()
	return true


func is_dead() -> bool:
	return hearts <= 0


func is_unhurtable() -> bool:
	return _unhurtable > 0.0
