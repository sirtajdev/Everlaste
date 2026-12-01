
extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0
const TELEPORT_DISTANCE = 160.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing_direction := 1.0

@onready var animated_sprite = $AnimatedSprite2D


func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get horizontal movement
	var direction = Input.get_axis("move_left", "move_right")

	# Flip sprite
	if direction > 0:
		animated_sprite.flip_h = false
		facing_direction = 1.0
	elif direction < 0:
		animated_sprite.flip_h = true
		facing_direction = -1.0

	if Input.is_action_just_pressed("ability"):
		global_position.x += facing_direction * TELEPORT_DISTANCE

	# Handle animations
	if not is_on_floor() or direction == 0:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")
	else:
		if animated_sprite.animation != "sidewalk":
			animated_sprite.play("sidewalk")

	# Horizontal movement
	if direction != 0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Move player
	move_and_slide()
