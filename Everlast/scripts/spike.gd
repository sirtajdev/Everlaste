extends Area2D
## Spike. Touching it bounces the character back to the last safe spot (same as falling in the void).


func _ready() -> void:
	add_to_group("spike")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.has_method("hurt"):
		body.call("hurt")
