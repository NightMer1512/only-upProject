extends Node3D

var menu_scene = preload("res://main_menu.tscn")
var menu_instance

@onready var menu_camera = $MenuCamera3D
@onready var player_camera = $CharacterBody3D/SpringArm3D/Camera3D

func _ready():
	menu_camera.make_current()
	player_camera.current = false
	
	menu_instance = menu_scene.instantiate()
	add_child(menu_instance)
	
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
