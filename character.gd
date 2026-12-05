extends CharacterBody2D
## Shared movement for every playable character.
## player.gd extends this and defines the ability (E flips gravity).

const SPEED := 80.0
const JUMP_VELOCITY := -200.0
const COYOTE_TIME := 0.10          # can still jump this long after walking off an edge
const JUMP_BUFFER_TIME := 0.10     # a jump pressed this early before landing still counts
const JUMP_RELEASE_FACTOR := 0.5   # letting go of jump early cuts the jump short

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity_direction := 1.0
var facing := 1.0

## True while the void is carrying this character back to safety.
var rescuing := false
## Short grace period after being bounced back, so a spike or enemy cannot re-hit at once.
var invulnerable_until := 0.0
## The last spot where the character stood on solid ground (with ground under both sides of
## its feet). The void bounces the character back here.
var safe_position := Vector2.ZERO
var safe_gravity_direction := 1.0

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _body_shape: CollisionShape2D = $CollisionShape2D


## Called when the "ability" action is pressed. Override in subclasses.
func _ability() -> void:
	pass


## Sets which way gravity pulls (1.0 = down, -1.0 = up) and keeps floor detection and the sprite in sync.
func set_gravity_direction(direction: float) -> void:
	gravity_direction = direction
	up_direction = Vector2.UP if direction > 0.0 else Vector2.DOWN
	animated_sprite.flip_v = direction < 0.0


func reset_gravity() -> void:
	set_gravity_direction(1.0)


## Called by the void. Flies the character back to the last safe spot along an arc.
func rescue(arc_height: float = 48.0, duration: float = 0.7) -> void:
	if rescuing:
		return
	rescuing = true
	GameState.register_bounce()
	set_physics_process(false)
	velocity = Vector2.ZERO
	var start := global_position
	var finish := safe_position
	set_gravity_direction(safe_gravity_direction)
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		var point := start.lerp(finish, t)
		point.y -= 4.0 * arc_height * t * (1.0 - t)
		global_position = point
	, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(animated_sprite, "rotation", TAU, duration)
	await tween.finished
	global_position = finish
	velocity = Vector2.ZERO
	animated_sprite.rotation = 0.0
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	rescuing = false
	set_physics_process(true)
	_start_invulnerability(1.0)


## Called by spikes and enemies. Bounces the character back to the last safe spot.
func hurt() -> void:
	if rescuing or Time.get_ticks_msec() / 1000.0 < invulnerable_until:
		return
	rescue(32.0, 0.6)


func _start_invulnerability(seconds: float) -> void:
	invulnerable_until = Time.get_ticks_msec() / 1000.0 + seconds
	var blink := create_tween().set_loops(int(seconds / 0.2))
	blink.tween_property(animated_sprite, "modulate:a", 0.35, 0.1)
	blink.tween_property(animated_sprite, "modulate:a", 1.0, 0.1)
	blink.finished.connect(func() -> void: animated_sprite.modulate.a = 1.0)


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

	if is_on_floor() and _has_ground_under_feet():
		safe_position = global_position
		safe_gravity_direction = gravity_direction


## True when both sides of the feet have ground right under them, so the last safe spot is
## never on a crumbling edge. Works upside down too: "down" follows gravity.
func _has_ground_under_feet() -> bool:
	var space := get_world_2d().direct_space_state
	var down := Vector2(0.0, gravity_direction)
	var shape := _body_shape.shape as RectangleShape2D
	var half := shape.size * _body_shape.scale.abs() / 2.0
	var feet := _body_shape.global_position + down * half.y
	for side in [-1.0, 1.0]:
		var x_offset := Vector2(side * maxf(half.x - 0.5, 0.5), 0.0)
		var query := PhysicsRayQueryParameters2D.create(
			feet + x_offset - down * 2.0, feet + x_offset + down * 3.0)
		query.exclude = [get_rid()]
		if space.intersect_ray(query).is_empty():
			return false
	return true
