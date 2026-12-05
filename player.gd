extends "res://character.gd"
## Nick. Press E (ability) to flip gravity and walk on the underside of platforms.


func _ability() -> void:
	set_gravity_direction(-gravity_direction)
