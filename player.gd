extends CharacterBody3D

@export var speed := 7.0
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.003

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var spawn_position: Vector3
var camera_rotation := 0.0
var is_hanging := false
var is_climbing := false

@onready var spring_arm = $SpringArm3D
@onready var anim = $UAL2_Standard/AnimationPlayer
@onready var ledge_ray = $LedgeRay

func _ready():
	spawn_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anim.play("Idle_No")

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_rotation -= event.relative.y * mouse_sensitivity
		camera_rotation = clamp(camera_rotation, -1.0, 0.7)
		spring_arm.rotation.x = camera_rotation

func _physics_process(delta):
	if is_climbing:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	if is_hanging:
		velocity = Vector3.ZERO

		if anim.current_animation != "Idle_Rail":
			anim.play("Idle_Rail")

		if Input.is_action_just_pressed("jump"):
			is_hanging = false
			is_climbing = true
			anim.play("ClimbUp_1m_RM")
			await get_tree().create_timer(0.8).timeout
			global_position.y += 1.2
			global_position += -transform.basis.z * 0.8
			velocity = Vector3.ZERO
			is_climbing = false
			anim.play("Idle_No")

		move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if not is_on_floor() and velocity.y < 0 and ledge_ray.is_colliding():
		is_hanging = true
		velocity = Vector3.ZERO
		anim.play("Idle_Rail")
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		anim.play("NinjaJump_Start")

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

		if is_on_floor() and anim.current_animation != "Walk_Carry":
			anim.play("Walk_Carry")
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

		if is_on_floor() and anim.current_animation != "Idle_No":
			anim.play("Idle_No")

	if not is_on_floor() and anim.current_animation != "NinjaJump_Idle":
		anim.play("NinjaJump_Idle")

	if global_position.y < -10:
		global_position = spawn_position
		velocity = Vector3.ZERO
		is_hanging = false
		is_climbing = false

	move_and_slide()
