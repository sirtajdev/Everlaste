
extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_direction := 1.0

@onready var animated_sprite = $AnimatedSprite2D


func _physics_process(delta):
	if Input.is_action_just_pressed("ability"):
		gravity_direction *= -1.0
		up_direction = Vector2.UP if gravity_direction > 0.0 else Vector2.DOWN

	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * gravity_direction * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY * gravity_direction

	# Get horizontal movement
	var direction = Input.get_axis("move_left", "move_right")

	# Flip sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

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
