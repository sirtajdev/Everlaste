extends CharacterBody2D
## Shared movement for every playable character.
## Subclasses (player, antigravity, teleport) only override _ability().

const SPEED := 130.0
const JUMP_VELOCITY := -300.0
const COYOTE_TIME := 0.10          # can still jump this long after walking off an edge
const JUMP_BUFFER_TIME := 0.10     # a jump pressed this early before landing still counts
const JUMP_RELEASE_FACTOR := 0.5   # letting go of jump early cuts the jump short

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_direction := 1.0
var facing := 1.0

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


## Called when the "ability" action is pressed. Override in subclasses.
func _ability() -> void:
	pass


## Called by the void when it rescues the character.
func reset_gravity() -> void:
	gravity_direction = 1.0
	up_direction = Vector2.UP
	animated_sprite.flip_v = false


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("ability"):
		_ability()

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * gravity_direction * delta

	# Coyote time and jump buffering
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY * gravity_direction
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	# Variable jump height
	if Input.is_action_just_released("jump") and velocity.y * gravity_direction < 0.0:
		velocity.y *= JUMP_RELEASE_FACTOR

	# Horizontal input
	var direction := Input.get_axis("move_left", "move_right")

	if direction > 0.0:
		animated_sprite.flip_h = false
		facing = 1.0
	elif direction < 0.0:
		animated_sprite.flip_h = true
		facing = -1.0

	# Animations
	if not is_on_floor() or direction == 0.0:
		if animated_sprite.animation != &"idle":
			animated_sprite.play(&"idle")
	else:
		if animated_sprite.animation != &"sidewalk":
			animated_sprite.play(&"sidewalk")

	# Horizontal movement
	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	move_and_slide()
