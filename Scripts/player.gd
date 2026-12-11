extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: Health = $Health
@onready var pop_sound = $pop
@onready var die_sound = $die  


# constants
const SPEED = 110.0
const JUMP_VELOCITY = -300.0
const DASH_SPEED = 200.0
const DASH_TIME = 0.4
const CLIMB_SPEED = 150.0


# jump variables
var jump_count = 0 
var max_jumps = 2

# dash variable
var dashing = false 
var dash_timer = 0.0 
var dash_cooldown = 1.0
var cooldown_timer = 0.0
var is_climbing = false

# death variables
@onready var death_timer: Timer = $Timer
var respawn_point: Vector2
var is_dead = false

# fall damage variables
const FALL_DAMAGE_HEIGHT_1: float = 200.0;
const FALL_DAMAGE_HEIGHT_2: float = 400.0;
const FALL_DAMAGE_HEIGHT_3: float = 600.0;
var was_in_air: bool = false
var fall_start_y: float = 0.0



func _ready() -> void:
	add_to_group("Player")
	respawn_point = global_position

func is_on_ladder() -> bool:
	for ladder in get_tree().get_nodes_in_group("ladders"):
		if ladder.overlaps_body(self):
			return true
	return false


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if is_on_ladder():
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			is_climbing = true
		elif Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			is_climbing = true
	else:
		is_climbing = false

	if is_climbing:
		was_in_air = false
		fall_start_y = global_position.y
		velocity.y = 0

		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			velocity.y = -CLIMB_SPEED
		elif Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			velocity.y = CLIMB_SPEED

		velocity.x = Input.get_axis("move left", "move right") * SPEED
		animated_sprite.play("idle")
		move_and_slide()
		return
		
		
	# Add the gravity.
	if not is_on_floor():
		if !was_in_air:
			fall_start_y = global_position.y
			was_in_air = true
		velocity += get_gravity() * delta
		
		
	if is_on_floor():
		jump_count=0

		if was_in_air:
			var fall_distance: float = maxf(0.0, global_position.y - fall_start_y)
			was_in_air = false

			if fall_distance >= FALL_DAMAGE_HEIGHT_3:
				health.set_health(health.get_health() - 3)
			elif fall_distance >= FALL_DAMAGE_HEIGHT_2:
				health.set_health(health.get_health() - 2)
			elif fall_distance >= FALL_DAMAGE_HEIGHT_1:
				health.set_health(health.get_health() - 1)

			if is_dead:
				return
		
		
	if cooldown_timer > 0:
		cooldown_timer -= delta
		
	if dashing:
		dash_timer -=delta
		
		if dash_timer <= 0:
			dashing = false

	# Handle jump.
	if Input.is_action_just_pressed("jump") and jump_count < max_jumps:
		velocity.y = JUMP_VELOCITY
		jump_count+=1
		pop_sound.play()



	# Get the input direction: -1, 0, 1
	var direction := Input.get_axis("move left", "move right")
	
	# Flip the Sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	
	if Input.is_action_just_pressed("dash") and cooldown_timer <= 0 and not dashing:
		dashing = true
		dash_timer = DASH_TIME
		cooldown_timer = dash_cooldown

	# Play animations
	if dashing:
		animated_sprite.play("dash")
	elif is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else:
		animated_sprite.play("jump")
		
	
	if direction:
		if dashing: 
			velocity.x = direction * DASH_SPEED
		else:
			velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


func _on_health_depleted() -> void:
	if is_dead:
		return

	is_dead = true
	print("You died!")
	die_sound.play()
	print("Death sound playing: ", die_sound.playing)
	set_physics_process(false)
	animated_sprite.play("death")
	Engine.time_scale = 0.5
	death_timer.wait_time = 0.6
	death_timer.start()

func _on_timer_timeout() -> void:
	Engine.time_scale = 1.0
	death_timer.stop()
	global_position = respawn_point
	health.set_health(health.get_max_health())
	%GameManager.update_health(health.get_health())
	velocity = Vector2.ZERO
	dashing = false
	dash_timer = 0.0
	jump_count = 0
	is_dead = false
	is_climbing = false
	was_in_air = false
	fall_start_y = global_position.y
	animated_sprite.play("idle")
	set_physics_process(true)
