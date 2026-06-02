extends Control

@onready var play_button = $VBoxContainer/PlayButton
@onready var exit_button = $VBoxContainer/ExitButton
@onready var credits_button = $VBoxContainer2/CreditsButton
@onready var game_logo = $GameLogo

@onready var credits_panel = $CreditsPanel
@onready var title_label = $CreditsPanel/CreditsBox/TitleLabel
@onready var close_credits_button = $CreditsPanel/CreditsBox/CloseCreditsButton

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Il pannello crediti parte nascosto
	credits_panel.visible = false

	# Il logo parte visibile
	game_logo.visible = true

	# Centra il titolo CREDITI
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Collega i bottoni
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	close_credits_button.pressed.connect(_on_close_credits_pressed)

func _on_play_pressed():
	var main = get_tree().current_scene

	var menu_camera = main.get_node_or_null("MenuCamera3D")
	var player_camera = main.get_node_or_null("CharacterBody3D/SpringArm3D/Camera3D")

	if menu_camera:
		menu_camera.current = false

	if player_camera:
		player_camera.make_current()
	else:
		print("ERRORE: Camera player non trovata")

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_free()

func _on_exit_pressed():
	get_tree().quit()

func _on_credits_pressed():
	print("BOTTONE CREDITI PREMUTO")

	# Mostra il pannello crediti
	credits_panel.visible = true
	credits_panel.show()
	credits_panel.move_to_front()

	# Nasconde logo e bottoni mentre i crediti sono aperti
	game_logo.visible = false
	$VBoxContainer.visible = false
	$VBoxContainer2.visible = false

func _on_close_credits_pressed():
	# Nasconde il pannello crediti
	credits_panel.visible = false

	# Fa ricomparire logo e bottoni del menu
	game_logo.visible = true
	$VBoxContainer.visible = true
	$VBoxContainer2.visible = true
