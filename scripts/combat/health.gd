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
## Hearts on top of the config's, from the chests he has opened.
var extra := 0
var _unhurtable := 0.0


func _init(combat_config: Resource) -> void:
	config = combat_config
	reset()


## Back to full hearts, hurtable at once.
func reset() -> void:
	max_hearts = config.max_hearts + extra
	hearts = max_hearts
	_unhurtable = 0.0
	changed.emit(hearts, max_hearts)


## Changes how many hearts he has on top of the config's. The new ones are empty.
func set_extra(amount: int) -> void:
	extra = amount
	max_hearts = config.max_hearts + extra
	hearts = mini(hearts, max_hearts)
	changed.emit(hearts, max_hearts)


## The hearts a save left him with: at least one, at most all of them.
func restore(amount: int) -> void:
	hearts = clampi(amount, 1, max_hearts)
	changed.emit(hearts, max_hearts)


## Fills one heart. False when they were all full.
func refill_one() -> bool:
	if hearts >= max_hearts:
		return false
	hearts += 1
	changed.emit(hearts, max_hearts)
	return true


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
