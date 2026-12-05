extends Area2D
## Attach to a void Area2D. When a character falls in, it is carried along an arc up to the
## nearest platform surface instead of dying. Works with every character because it pauses
## their _physics_process during the bounce rather than editing their velocity.

@export var tile_layer_path: NodePath = ^"../TileMapLayer"
## Where the character lands, relative to the surface point (characters have their origin at their feet).
@export var landing_offset := Vector2(0, -2)
@export var arc_height := 140.0
@export var duration := 0.9

var _surfaces: Array[Vector2] = []
var _busy := {}


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_collect_surfaces.call_deferred()


func _collect_surfaces() -> void:
	var layer := get_node_or_null(tile_layer_path) as TileMapLayer
	if layer == null:
		push_warning("VoidBounce: no TileMapLayer at %s" % tile_layer_path)
		return
	var half := layer.tile_set.tile_size.y / 2.0
	for cell in layer.get_used_cells():
		# A walkable surface is any tile with nothing directly above it.
		if layer.get_cell_source_id(cell + Vector2i.UP) == -1:
			var top := layer.map_to_local(cell) - Vector2(0, half)
			_surfaces.append(layer.to_global(top))


func _nearest_surface(from: Vector2) -> Variant:
	var best: Variant = null
	var best_d := INF
	for p in _surfaces:
		var d := from.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = p
	return best


func _on_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D or _busy.has(body):
		return
	var surface: Variant = _nearest_surface(body.global_position)
	if surface == null:
		return

	_busy[body] = true
	GameState.register_bounce()

	var character := body as CharacterBody2D
	var sprite := character.get_node_or_null("AnimatedSprite2D") as Node2D
	var start := character.global_position
	var end: Vector2 = surface + landing_offset

	character.set_physics_process(false)
	character.velocity = Vector2.ZERO
	if character.has_method("reset_gravity"):
		character.reset_gravity()

	var tween := create_tween().set_parallel(true)
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(character):
			var pos := start.lerp(end, t)
			pos.y -= 4.0 * arc_height * t * (1.0 - t)
			character.global_position = pos,
		0.0, 1.0, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if sprite:
		tween.tween_property(sprite, "rotation", TAU, duration)
	await tween.finished

	if is_instance_valid(character):
		character.velocity = Vector2.ZERO
		if sprite:
			sprite.rotation = 0.0
		character.set_physics_process(true)
		_burst(end)
	_busy.erase(body)


func _burst(at: Vector2) -> void:
	var puff := CPUParticles2D.new()
	puff.one_shot = true
	puff.emitting = true
	puff.amount = 14
	puff.lifetime = 0.5
	puff.explosiveness = 1.0
	puff.direction = Vector2.UP
	puff.spread = 70.0
	puff.initial_velocity_min = 40.0
	puff.initial_velocity_max = 90.0
	puff.gravity = Vector2(0, 200)
	puff.scale_amount_min = 2.0
	puff.scale_amount_max = 3.0
	puff.color = Color(0.5, 0.85, 0.35)
	puff.global_position = at
	get_tree().current_scene.add_child(puff)
	get_tree().create_timer(1.0).timeout.connect(puff.queue_free)
