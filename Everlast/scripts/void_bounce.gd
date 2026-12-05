extends Area2D
## Put this on a void Area2D (below and above the level). A character that touches it is not
## killed: it is carried along an arc back to the last place it stood on solid ground
## (the character remembers that spot, including which way gravity was pulling).
##
## Falling in the void can never skip part of a level, and it works for every character and
## for both falling down and "falling up" with antigravity.

@export var arc_height := 48.0
@export var duration := 0.7


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body.has_method("rescue"):
		body.call("rescue", arc_height, duration)
