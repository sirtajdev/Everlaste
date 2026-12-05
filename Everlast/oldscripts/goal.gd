extends Area2D
## Attach to the Goal Area2D. Touching it finishes the level. Draws a pulsing marker so it is visible.

var _done := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _done or not body is CharacterBody2D:
		return
	_done = true
	GameState.level_completed.emit()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 300.0)
	var rect := Rect2(-24, -48, 48, 96)
	draw_rect(rect, Color(1.0, 0.85, 0.3, 0.15 + 0.15 * pulse))
	draw_rect(rect, Color(1.0, 0.92, 0.55, 0.9), false, 2.0)
