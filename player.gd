extends CharacterBody3D

@export var speed := 8.0
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.003

@export var move_anim := "Run"
@export var idle_anim := "Idle"
@export var hang_anim := "Idle"
@export var climb_anim := "Jump_Start"
@export var fall_anim := "Fall"

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var spawn_position: Vector3
var camera_rotation := 0.0
var is_hanging := false
var is_climbing := false

@onready var spring_arm = $SpringArm3D
@onready var anim = $Human_Player_Animations/AnimationPlayer
@onready var ledge_ray = $LedgeRay

func _ready():
	spawn_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anim.speed_scale = 1.0
	play_anim_safe(idle_anim)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_rotation -= event.relative.y * mouse_sensitivity
		camera_rotation = clamp(camera_rotation, -1.0, 0.7)
		spring_arm.rotation.x = camera_rotation

func play_anim_safe(name: String) -> void:
	if anim == null:
		print("ERRORE: AnimationPlayer non trovato")
		return

	if anim.has_animation(name):
		if anim.current_animation != name:
			anim.play(name)
	else:
		print("Animazione non trovata: ", name)

func _physics_process(delta):
	if is_climbing:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	if is_hanging:
		velocity = Vector3.ZERO
		anim.speed_scale = 1.0
		play_anim_safe(hang_anim)

		if Input.is_action_just_pressed("jump"):
			is_hanging = false
			is_climbing = true

			anim.speed_scale = 1.0
			play_anim_safe(climb_anim)

			await get_tree().create_timer(0.45).timeout

			global_position.y += 1.2
			global_position += -transform.basis.z * 0.8

			velocity = Vector3.ZERO
			is_climbing = false
			anim.speed_scale = 1.0
			play_anim_safe(idle_anim)

		move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if not is_on_floor() and velocity.y < 0 and ledge_ray.is_colliding():
		is_hanging = true
		velocity = Vector3.ZERO
		anim.speed_scale = 1.0
		play_anim_safe(hang_anim)
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		anim.speed_scale = 1.0
		play_anim_safe("Jump_Start")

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

	if global_position.y < -10:
		global_position = spawn_position
		velocity = Vector3.ZERO
		is_hanging = false
		is_climbing = false
		anim.speed_scale = 1.0
		play_anim_safe(idle_anim)

	move_and_slide()
