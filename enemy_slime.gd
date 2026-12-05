
extends CharacterBody2D

# Movement
@export var speed: float = 50.0
@export var chase_speed: float = 85.0
@export var gravity: float = 980.0

# Jumping
@export var jump_velocity: float = -150.0
@export var jump_cooldown: float = 1.2
@export var chase_jump_distance: float = 80.0

# Detection
@export var wall_distance: float = 15.0
@export var ledge_distance: float = 30.0
@export var ledge_forward_offset: float = 12.0

# Enemy state
var direction: int = 1
var player: CharacterBody2D = null
var jump_timer: float = 0.0

# Nodes
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_check: RayCast2D = $WallCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var detection_area: Area2D = $DetectionArea
@onready var stomp_area: Area2D = $StompArea
@onready var hurt_area: Area2D = $HurtArea

func _ready() -> void:
	wall_check.enabled = true
	ledge_check.enabled = true
	stomp_area.body_entered.connect(_on_stomp_area_entered)
	hurt_area.body_entered.connect(_on_hurt_area_entered)
	detection_area.body_entered.connect(_on_player_entered)
	detection_area.body_exited.connect(_on_player_exited)

	update_sprite()


func _physics_process(delta: float) -> void:

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	jump_timer = maxf(jump_timer - delta, 0.0)

	var chasing := is_instance_valid(player)

	# Face the player
	if chasing:
		var difference := player.global_position.x - global_position.x

		if absf(difference) > 5.0:
			direction = signi(difference)

	# Update raycasts
	wall_check.target_position = Vector2(wall_distance * direction, 0)

	ledge_check.position.x = ledge_forward_offset * direction
	ledge_check.target_position = Vector2(0, ledge_distance)

	wall_check.force_raycast_update()
	ledge_check.force_raycast_update()

	var wall_ahead := wall_check.is_colliding()
	var edge_ahead := is_on_floor() and not ledge_check.is_colliding()

	# Handle walls
	if wall_ahead and is_on_floor():
		if chasing and jump_timer <= 0.0:
			velocity.y = jump_velocity
			jump_timer = jump_cooldown
		elif not chasing:
			direction *= -1

	# Handle platform edges
	elif edge_ahead:
		if not chasing:
			direction *= -1

		# Stop rather than walk off the platform
		velocity.x = 0.0

	# Jump toward a player on a higher platform
	if chasing and is_on_floor() and jump_timer <= 0.0:
		var horizontal_distance := absf(
			player.global_position.x - global_position.x
		)

		var player_is_higher := (
			player.global_position.y < global_position.y - 20.0
		)

		if horizontal_distance <= chase_jump_distance and player_is_higher:
			velocity.y = jump_velocity
			jump_timer = jump_cooldown

	# Horizontal movement
	if edge_ahead:
		velocity.x = 0.0
	elif chasing:
		velocity.x = direction * chase_speed
	else:
		velocity.x = direction * speed

	update_sprite()
	move_and_slide()


func update_sprite() -> void:
	sprite.flip_h = direction < 0

	if sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation("walk"):
			if sprite.animation != "walk":
				sprite.play("walk")


func _on_player_entered(body: Node2D) -> void:
	if body.name == "Player" and body is CharacterBody2D:
		player = body


func _on_player_exited(body: Node2D) -> void:
	if body == player:
		player = null

func die() -> void:
	queue_free()

## Touching the side or underside of the slime bounces the player back (landing on top defeats it).
func _on_hurt_area_entered(body: Node2D) -> void:
	if not body.has_method("hurt"):
		return
	var g: float = body.get("gravity_direction") if body.get("gravity_direction") != null else 1.0
	var stomping: bool = body.velocity.y * g > 0.0 and (body.global_position.y - global_position.y) * g < -5.0
	if stomping:
		return
	body.call("hurt")


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		# Check that the player is falling onto the slime
		if body.velocity.y > 0:
			# Check that the player is above the slime
			if body.global_position.y < global_position.y:
				die()
func _on_stomp_area_entered(body: Node2D) -> void:
	if body.name != "Player":
		return

	if body is CharacterBody2D:
		if body.velocity.y > 0:
			if body.global_position.y < global_position.y:
				body.velocity.y = -350.0
				die()
