extends "res://character.gd"
## Ability: flip gravity. Walk on the underside of platforms.


func _ability() -> void:
	gravity_direction *= -1.0
	up_direction = Vector2.UP if gravity_direction > 0.0 else Vector2.DOWN
	animated_sprite.flip_v = gravity_direction < 0.0
