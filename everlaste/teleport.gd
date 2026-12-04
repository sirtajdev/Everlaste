extends "res://character.gd"
## Ability: blink forward. Stops short of walls instead of ending up inside them.

const TELEPORT_DISTANCE := 160.0
const TELEPORT_COOLDOWN := 0.3
const STEP := 8.0

var _cooldown := 0.0


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func _ability() -> void:
	if _cooldown > 0.0:
		return
	var distance := TELEPORT_DISTANCE
	while distance > 0.0 and test_move(global_transform, Vector2(facing * distance, 0.0)):
		distance -= STEP
	if distance > 0.0:
		global_position.x += facing * distance
		_cooldown = TELEPORT_COOLDOWN
