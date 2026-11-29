extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
# --- Tuning ---
const MAX_SPEED: float = 187.0
const ACCEL: float = 1200.0
const FRICTION: float = 1400.0
const GRAVITY: float = 900.0
const MAX_FALL: float = 230.0
const WALL_SLIDE_SPEED: float = 30.0
const JUMP_VELOCITY: float = -245.0
const WALL_JUMP_PUSH: float = 130.0
const DASH_SPEED: float = 400.0
const DASH_TIME: float = 0.18
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER: float = 0.1

# --- Climbing / para moverle a stamina ---
const MAX_STAMINA: float = 180.0
const CLIMB_SPEED: float = 50.0
const CLIMB_UP_COST: float = 45.0    
const CLIMB_HOLD_COST: float = 10.0 
const TIRED_SLIDE_SPEED: float = 50.0
const CLIMB_LOCK_TIME: float = 0.2

# --- State ---
var coyote: float = 0.0
var jump_buffer: float = 0.0
var can_dash: bool = true
var dashing: bool = false
var dash_timer: float = 0.0
var dash_dir: Vector2 = Vector2.ZERO
var facing: int = 1

var stamina: float = MAX_STAMINA
var climbing: bool = false
var climb_lock: float = 0.0
var bounce_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	Transition.apply_to(self)

	# Fallback: creates the input actions in code if they are missing.
	var keys := {
		"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S,
		"jump": KEY_SPACE, "dash": KEY_X, "grab": KEY_C
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var ev := InputEventKey.new()
			ev.physical_keycode = keys[action]
			InputMap.action_add_event(action, ev)


func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("left", "right", "up", "down")

	if bounce_timer > 0.0:
		bounce_timer = maxf(bounce_timer - delta, 0.0)
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		_move_and_animate(input)
		return

	if dashing:
		_step_dash(delta, input)
		return

	if input.x > 0.0:
		facing = 1
	elif input.x < 0.0:
		facing = -1

	# --- Timers ---
	if is_on_floor():
		coyote = COYOTE_TIME
		can_dash = true
		stamina = MAX_STAMINA
	else:
		coyote -= delta
	climb_lock -= delta
	jump_buffer -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer = JUMP_BUFFER

	# --- Horizontal movement ---
	var rate: float = ACCEL if input.x != 0.0 else FRICTION
	velocity.x = move_toward(velocity.x, input.x * MAX_SPEED, rate * delta)

	# --- Climbing ---
	climbing = false
	if Input.is_action_pressed("grab") and is_on_wall() and climb_lock <= 0.0:
		var climb_wall_x: float = get_wall_normal().x
		if stamina > 0.0:
			climbing = true
			facing = -1 if climb_wall_x > 0.0 else 1
			velocity.x = -climb_wall_x * 10.0  # para mantenerse pegado a la pared
			if input.y < 0.0:
				velocity.y = -CLIMB_SPEED
				stamina -= CLIMB_UP_COST * delta
			elif input.y > 0.0:
				velocity.y = CLIMB_SPEED
			else:
				velocity.y = 0.0
				stamina -= CLIMB_HOLD_COST * delta
		else:
			# exhausted: forced to slide down, can't grab again until landing
			velocity.y = minf(velocity.y + GRAVITY * delta, TIRED_SLIDE_SPEED)
	stamina = maxf(stamina, 0.0)

	# Tired warning: flash red when stamina is low
	if stamina < 25.0 and not is_on_floor() and fmod(Time.get_ticks_msec() / 1000.0, 0.2) < 0.1:
		modulate = Color(1.0, 0.4, 0.4)
	else:
		modulate = Color.WHITE

	# --- Gravity (lighter at the jump apex, like Celeste) ---
	if not is_on_floor() and not climbing:
		var g: float = GRAVITY
		if absf(velocity.y) < 40.0 and Input.is_action_pressed("jump"):
			g *= 0.5
		velocity.y = minf(velocity.y + g * delta, MAX_FALL)

	# --- Wall slide ---
	var on_wall: bool = is_on_wall_only()
	var pushing_wall: bool = false
	if on_wall:
		var wall_x: float = get_wall_normal().x
		pushing_wall = (input.x > 0.0 and wall_x < 0.0) or (input.x < 0.0 and wall_x > 0.0)
	if pushing_wall and velocity.y > 0.0 and not climbing:
		velocity.y = minf(velocity.y, WALL_SLIDE_SPEED)

	# --- Jump / wall jump ---
	if jump_buffer > 0.0:
		if coyote > 0.0:
			velocity.y = JUMP_VELOCITY
			jump_buffer = 0.0
			coyote = 0.0
			climbing = false
		elif on_wall:
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH
			velocity.y = JUMP_VELOCITY
			jump_buffer = 0.0
			climb_lock = CLIMB_LOCK_TIME
			climbing = false

	# --- Variable jump height ---
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	# --- Dash ---
	if Input.is_action_just_pressed("dash") and can_dash:
		if input != Vector2.ZERO:
			dash_dir = input.normalized()
		else:
			dash_dir = Vector2(facing, 0)
		dashing = true
		climbing = false
		can_dash = false
		dash_timer = DASH_TIME
		if dash_dir.x != 0.0:
			facing = 1 if dash_dir.x > 0.0 else -1
		_step_dash(delta, input)
		return

	_move_and_animate(input)


func _step_dash(delta: float, input: Vector2) -> void:
	velocity = dash_dir * DASH_SPEED
	_move_and_animate(input)
	dash_timer -= delta
	if dash_timer <= 0.0:
		dashing = false
		velocity *= 0.5  # mantener momentum al terminar


func _move_and_animate(input: Vector2) -> void:
	# Una sola llamada por ciclo de fisica, antes de animar.
	move_and_slide()
	if global_position.y > get_viewport_rect().size.y + 50.0:
		die()
		return
	_update_animation(input)


@warning_ignore("unused_parameter")
func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.


@warning_ignore("unused_parameter")
func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	pass # Replace with function body.

func _update_animation(input: Vector2) -> void:
	sprite.flip_h = facing < 0
	var frames: SpriteFrames = sprite.sprite_frames
	sprite.speed_scale = 1.0   # <-- add

	if dashing and frames.has_animation("dash"):
		_play("dash")
	elif climbing and frames.has_animation("climb"):  
		_play("climb")
		# freeze the animation while hanging still
		if absf(velocity.y) < 1.0:
			sprite.speed_scale = 0.0
	elif not is_on_floor():
		if velocity.y < 0.0 or not frames.has_animation("fall"):
			_play("jump")
		else:
			_play("fall")
	elif absf(velocity.x) > 5.0 and input.x != 0.0:
		_play("walk")
	elif frames.has_animation("idle"):
		_play("idle")
	else:
		sprite.stop()
		sprite.animation = "walk"
		sprite.frame = 0


func _play(anim: String) -> void:
	var frames: SpriteFrames = sprite.sprite_frames
	if not frames.has_animation(anim):
		return
	# start when the animation changes, or restart a looping one that stopped
	if sprite.animation != anim or (frames.get_animation_loop(anim) and not sprite.is_playing()):
		sprite.play(anim)
func die() -> void:
	Transition.respawn(self)


func bounce_launch(force: Vector2, refill_dash: bool = true) -> void:
	velocity = force
	dashing = false
	climbing = false
	climb_lock = CLIMB_LOCK_TIME
	bounce_timer = 0.2
	coyote = 0.0
	jump_buffer = 0.0

	if refill_dash:
		can_dash = true

	if force.x > 0.0:
		facing = 1
	elif force.x < 0.0:
		facing = -1

	if sprite.sprite_frames.has_animation("bounce"):
		sprite.stop()
		sprite.play("bounce")
