extends Node3D

var menu_scene = preload("res://main_menu.tscn")
var menu_instance

var game_started := false
var is_pause_open := false

@onready var menu_camera = $MenuCamera3D
@onready var player_camera = $CharacterBody3D/SpringArm3D/Camera3D
@onready var player = get_node_or_null("CharacterBody3D")
@onready var game_music = get_node_or_null("GameMusic")

@onready var pause_menu = get_node_or_null("PauseCanvas/PauseMenu")
@onready var pause_background = get_node_or_null("PauseCanvas/PauseMenu/PauseBackground")
@onready var pause_box = get_node_or_null("PauseCanvas/PauseMenu/PauseBox")

@onready var resume_button = get_node_or_null("PauseCanvas/PauseMenu/PauseBox/ResumeButton")
@onready var restart_button = get_node_or_null("PauseCanvas/PauseMenu/PauseBox/RestartButton")
@onready var exit_button = get_node_or_null("PauseCanvas/PauseMenu/PauseBox/ExitButton")

func _ready():
	# Main riceve input anche quando il gioco è in pausa
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Camera menu attiva all'inizio
	if menu_camera:
		menu_camera.make_current()

	if player_camera:
		player_camera.current = false
	
	# All'inizio blocchiamo il player perché siamo nel menu principale
	set_player_controls(false)
	
	# Aggiunge il menu principale
	menu_instance = menu_scene.instantiate()
	add_child(menu_instance)
	
	# Musica gameplay ferma all'inizio
	if game_music:
		game_music.volume_db = -14
		game_music.stop()
	else:
		print("ERRORE: GameMusic non trovato")
	
	# Menu pausa nascosto all'inizio
	if pause_menu:
		pause_menu.visible = false
		pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		print("ERRORE: PauseMenu non trovato")
	
	if pause_background:
		pause_background.process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		print("ERRORE: PauseBackground non trovato")
	
	if pause_box:
		pause_box.process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		print("ERRORE: PauseBox non trovato")
	
	# Bottoni pausa
	if resume_button:
		resume_button.process_mode = Node.PROCESS_MODE_ALWAYS
		resume_button.pressed.connect(_on_resume_pressed)
	else:
		print("ERRORE: ResumeButton non trovato")
	
	if restart_button:
		restart_button.process_mode = Node.PROCESS_MODE_ALWAYS
		restart_button.pressed.connect(_on_restart_pressed)
	else:
		print("ERRORE: RestartButton non trovato")
	
	if exit_button:
		exit_button.process_mode = Node.PROCESS_MODE_ALWAYS
		exit_button.pressed.connect(_on_exit_pressed)
	else:
		print("ERRORE: ExitButton non trovato")
	
	# Sistema il layout del menu pausa
	fix_pause_menu_layout()
	
	# All'inizio il gioco è fermo perché c'è il menu principale
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event):
	if event.is_action_pressed("ui_cance"):
		if game_started:
			toggle_pause()

func set_player_controls(enabled: bool):
	if player and "controls_enabled" in player:
		player.controls_enabled = enabled

func fix_pause_menu_layout():
	var screen_size = get_viewport().get_visible_rect().size

	# PauseMenu full screen
	if pause_menu:
		pause_menu.anchor_left = 0.0
		pause_menu.anchor_top = 0.0
		pause_menu.anchor_right = 1.0
		pause_menu.anchor_bottom = 1.0
		pause_menu.offset_left = 0
		pause_menu.offset_top = 0
		pause_menu.offset_right = 0
		pause_menu.offset_bottom = 0

	# Sfondo full screen
	if pause_background:
		pause_background.anchor_left = 0.0
		pause_background.anchor_top = 0.0
		pause_background.anchor_right = 1.0
		pause_background.anchor_bottom = 1.0
		pause_background.offset_left = 0
		pause_background.offset_top = 0
		pause_background.offset_right = 0
		pause_background.offset_bottom = 0

	# Box dei bottoni centrato e davanti allo sfondo
	if pause_box:
		pause_box.anchor_left = 0.5
		pause_box.anchor_top = 0.5
		pause_box.anchor_right = 0.5
		pause_box.anchor_bottom = 0.5
		
		pause_box.size = Vector2(340, 260)
		pause_box.offset_left = -170
		pause_box.offset_top = -130
		pause_box.offset_right = 170
		pause_box.offset_bottom = 130
		
		pause_box.move_to_front()

func start_game():
	game_started = true
	is_pause_open = false
	
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	set_player_controls(true)
	
	if pause_menu:
		pause_menu.visible = false
	
	if game_music:
		game_music.stream_paused = false
		if not game_music.playing:
			game_music.play()

func toggle_pause():
	if is_pause_open:
		resume_game()
	else:
		pause_game()

func pause_game():
	is_pause_open = true
	
	fix_pause_menu_layout()
	
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	set_player_controls(false)
	
	if pause_menu:
		pause_menu.visible = true
		pause_menu.move_to_front()
	
	if pause_background:
		pause_background.move_to_front()
	
	if pause_box:
		pause_box.move_to_front()
	
	if game_music:
		game_music.stream_paused = true

func resume_game():
	is_pause_open = false
	
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	set_player_controls(true)
	
	if pause_menu:
		pause_menu.visible = false
	
	if game_music:
		game_music.stream_paused = false

func _on_resume_pressed():
	resume_game()

func _on_restart_pressed():
	get_tree().paused = false
	set_player_controls(true)
	get_tree().reload_current_scene()

func _on_exit_pressed():
	get_tree().quit()
