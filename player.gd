extends CharacterBody3D

@export var speed := 8.0
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.003

@export var move_anim := "Run"
@export var idle_anim := "Idle"
@export var hang_anim := "Idle"
@export var climb_anim := "Jump_Start"
@export var fall_anim := "Fall"

# Nuova arrampicata
@export var climb_speed := 3.8
@export var climb_duration := 0.55
@export var climb_forward_amount := 0.35
@export var ledge_grab_cooldown_time := 0.55

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var spawn_position: Vector3
var camera_rotation := 0.0

var is_hanging := false
var is_climbing := false
var climb_timer := 0.0

var was_on_floor := false
var can_play_land_sound := false
var ledge_grab_cooldown := 0.0

# Serve per bloccare il player quando il menu pausa è aperto
var controls_enabled := true

@onready var spring_arm = $SpringArm3D
@onready var anim = $Human_Player_Animations/AnimationPlayer
@onready var ledge_ray = $LedgeRay

@onready var jump_sound = $JumpSound
@onready var climb_sound = $ClimbSound
@onready var land_sound = $LandSound

func _ready():
	spawn_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anim.speed_scale = 1.0
	play_anim_safe(idle_anim)

	was_on_floor = is_on_floor()

	await get_tree().create_timer(0.3).timeout
	can_play_land_sound = true

func _unhandled_input(event):
	if not controls_enabled:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_rotation -= event.relative.y * mouse_sensitivity
		camera_rotation = clamp(camera_rotation, -1.0, 0.7)
		spring_arm.rotation.x = camera_rotation

func play_anim_safe(anim_name: String) -> void:
	if anim == null:
		print("ERRORE: AnimationPlayer non trovato")
		return

	if anim.has_animation(anim_name):
		if anim.current_animation != anim_name:
			anim.play(anim_name)
	else:
		print("Animazione non trovata: ", anim_name)

func play_sound_safe(sound_player: AudioStreamPlayer3D) -> void:
	if sound_player:
		sound_player.play()

func start_climb():
	if not controls_enabled:
		return

	if is_climbing:
		return

	is_hanging = false
	is_climbing = true
	climb_timer = climb_duration
	ledge_grab_cooldown = ledge_grab_cooldown_time

	velocity = Vector3.ZERO

	play_sound_safe(climb_sound)

	anim.speed_scale = 1.0
	play_anim_safe(climb_anim)

func finish_climb():
	is_climbing = false
	is_hanging = false
	velocity = Vector3.ZERO

	# Piccolo spostamento in avanti solo se non c'è collisione
	var forward_dir = -transform.basis.z.normalized()
	var steps := 5
	var step_amount := climb_forward_amount / float(steps)

	for i in range(steps):
		var motion = forward_dir * step_amount

		if not test_move(global_transform, motion):
			global_position += motion
		else:
			break

	anim.speed_scale = 1.0
	play_anim_safe(idle_anim)

func _physics_process(delta):
	if not controls_enabled:
		velocity = Vector3.ZERO
		anim.speed_scale = 1.0
		if not is_hanging and not is_climbing:
			play_anim_safe(idle_anim)
		move_and_slide()
		return

	if ledge_grab_cooldown > 0.0:
		ledge_grab_cooldown -= delta

	# -------------------------
	# ARRAMPICATA NUOVA
	# -------------------------
	if is_climbing:
		climb_timer -= delta

		velocity.x = 0
		velocity.z = 0
		velocity.y = climb_speed

		move_and_slide()

		if climb_timer <= 0.0:
			finish_climb()

		return

	# -------------------------
	# APPESO AL BORDO
	# -------------------------
	if is_hanging:
		velocity = Vector3.ZERO
		anim.speed_scale = 1.0
		play_anim_safe(hang_anim)

		if Input.is_action_just_pressed("jump"):
			start_climb()

		move_and_slide()
		return

	# -------------------------
	# GRAVITÀ
	# -------------------------
	if not is_on_floor():
		velocity.y -= gravity * delta

	# -------------------------
	# AGGANCIO AL BORDO
	# -------------------------
	if not is_on_floor() and velocity.y < 0 and ledge_ray.is_colliding() and ledge_grab_cooldown <= 0.0:
		is_hanging = true
		velocity = Vector3.ZERO
		anim.speed_scale = 1.0
		play_anim_safe(hang_anim)
		move_and_slide()
		return

	# -------------------------
	# SALTO
	# -------------------------
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		anim.speed_scale = 1.0
		play_anim_safe("Jump_Start")
		play_sound_safe(jump_sound)

	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var direction = (
		transform.basis *
		Vector3(input_dir.x, 0, input_dir.y)
	).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed

		if is_on_floor():
			anim.speed_scale = 1.15
			play_anim_safe(move_anim)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

		if is_on_floor():
			anim.speed_scale = 1.0
			play_anim_safe(idle_anim)

	if not is_on_floor():
		anim.speed_scale = 1.0

		if velocity.y < 0:
			play_anim_safe(fall_anim)
		else:
			play_anim_safe("Jump")

	# -------------------------
	# RESET SE CADE
	# -------------------------
	if global_position.y < -10:
		global_position = spawn_position
		velocity = Vector3.ZERO
		is_hanging = false
		is_climbing = false
		climb_timer = 0.0
		was_on_floor = false
		ledge_grab_cooldown = ledge_grab_cooldown_time
		anim.speed_scale = 1.0
		play_anim_safe(idle_anim)

	var on_floor_now = is_on_floor()

	if can_play_land_sound and on_floor_now and not was_on_floor:
		play_sound_safe(land_sound)

	was_on_floor = on_floor_now

	move_and_slide()
