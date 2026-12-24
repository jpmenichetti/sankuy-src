extends Node
## Carries noises from whoever makes them (Ulun's footsteps and swings, deer
## crashes) to whoever listens (the deer). One bus lives in each game scene.
## Sound passes through walls and trees, so hearing depends on distance only.

## A noise at a ground spot (x, z). Louder noises are heard further away.
signal noise_made(at: Vector2, loudness: float, source: Object)


func make_noise(at: Vector2, loudness: float, source: Object) -> void:
	noise_made.emit(at, loudness, source)


## True when a listener `distance` tiles away hears a noise of this loudness.
static func can_hear(distance: float, loudness: float, hearing_range: float) -> bool:
	return distance <= hearing_range * loudness
