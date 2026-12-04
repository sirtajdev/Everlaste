extends Area2D
## Rescues a character onto the nearest platform when it enters a void region.

@export var tile_layer_path: NodePath = ^"../TileMapLayer"
@export var landing_offset := Vector2(0, -2)
@export var arc_height := 140.0
@export var duration := 0.9

var _surfaces: Array[Vector2] = []
var _busy: Dictionary = {}

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_collect_surfaces.call_deferred()

func _collect_surfaces() -> void:
	_surfaces.clear()
	# Generated levels publish exact platform-top positions. This also works without a TileMapLayer.
	for platform in get_tree().get_nodes_in_group("platform_surface"):
		if is_instance_valid(platform) and platform.has_meta("surface_top"):
			_surfaces.append(platform.to_global(platform.get_meta("surface_top") - platform.position))
	if not _surfaces.is_empty():
		return
	var layer := get_node_or_null(tile_layer_path) as TileMapLayer
	if layer == null:
		push_warning("VoidBounce: no platform surfaces or TileMapLayer found")
		return
	var half_height := layer.tile_set.tile_size.y / 2.0
	for cell in layer.get_used_cells():
		if layer.get_cell_source_id(cell + Vector2i.UP) == -1:
			var local_top := layer.map_to_local(cell) - Vector2(0, half_height)
			_surfaces.append(layer.to_global(local_top))

func _nearest_surface(from: Vector2) -> Variant:
	var best: Variant = null
	var best_distance := INF
	for point in _surfaces:
		var distance := from.distance_squared_to(point)
		if distance < best_distance:
			best_distance = distance
			best = point
	return best

func _on_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D or _busy.has(body):
		return
	if _surfaces.is_empty():
		_collect_surfaces()
	var destination: Variant = _nearest_surface(body.global_position)
	if destination == null:
		push_warning("VoidBounce: rescue skipped because no landing platform exists")
		return
	_busy[body] = true
	GameState.register_bounce()
	var character := body as CharacterBody2D
	var sprite := character.get_node_or_null("AnimatedSprite2D") as Node2D
	var start := character.global_position
	var finish: Vector2 = destination + landing_offset
	character.set_physics_process(false)
	character.velocity = Vector2.ZERO
	if character.has_method("reset_gravity"):
		character.reset_gravity()
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(character):
			var position := start.lerp(finish, t)
			position.y -= 4.0 * arc_height * t * (1.0 - t)
			character.global_position = position
	, 0.0, 1.0, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if sprite:
		tween.parallel().tween_property(sprite, "rotation", TAU, duration)
	await tween.finished
	if is_instance_valid(character):
		character.global_position = finish
		character.velocity = Vector2.ZERO
		if sprite:
			sprite.rotation = 0.0
		character.set_physics_process(true)
		_burst(finish)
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
