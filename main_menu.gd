extends Control

@onready var play_button = $VBoxContainer/PlayButton
@onready var exit_button = $VBoxContainer/ExitButton
@onready var credits_button = $VBoxContainer2/CreditsButton
@onready var game_logo = $GameLogo

@onready var credits_panel = $CreditsPanel
@onready var title_label = $CreditsPanel/CreditsBox/TitleLabel
@onready var close_credits_button = $CreditsPanel/CreditsBox/CloseCreditsButton

@onready var button_click_sound = $ButtonClickSound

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

	# Sistema solo crediti e pannello
	fix_credits_layout()

	# Collega i bottoni
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	close_credits_button.pressed.connect(_on_close_credits_pressed)

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		fix_credits_layout()

func fix_credits_layout():
	# -------------------------
	# TASTO CREDITI IN BASSO A DESTRA
	# -------------------------
	$VBoxContainer2.anchor_left = 1.0
	$VBoxContainer2.anchor_top = 1.0
	$VBoxContainer2.anchor_right = 1.0
	$VBoxContainer2.anchor_bottom = 1.0

	$VBoxContainer2.offset_left = -95
	$VBoxContainer2.offset_top = -95
	$VBoxContainer2.offset_right = -25
	$VBoxContainer2.offset_bottom = -25

	credits_button.custom_minimum_size = Vector2(70, 70)

	# -------------------------
	# PANNELLO CREDITI CENTRATO
	# -------------------------
	credits_panel.anchor_left = 0.5
	credits_panel.anchor_top = 0.5
	credits_panel.anchor_right = 0.5
	credits_panel.anchor_bottom = 0.5

	credits_panel.offset_left = -300
	credits_panel.offset_top = -215
	credits_panel.offset_right = 300
	credits_panel.offset_bottom = 215

func play_click_sound():
	if button_click_sound:
		button_click_sound.play()

func _on_play_pressed():
	play_click_sound()

	# Aspetta un attimo così il suono del click non viene tagliato
	await get_tree().create_timer(0.15).timeout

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
	play_click_sound()

	# Aspetta un attimo prima di chiudere, così si sente il click
	await get_tree().create_timer(0.15).timeout

	get_tree().quit()

func _on_credits_pressed():
	play_click_sound()
	print("BOTTONE CREDITI PREMUTO")

	fix_credits_layout()

	# Mostra il pannello crediti
	credits_panel.visible = true
	credits_panel.show()
	credits_panel.move_to_front()

	# Nasconde logo e bottoni mentre i crediti sono aperti
	game_logo.visible = false
	$VBoxContainer.visible = false
	$VBoxContainer2.visible = false

func _on_close_credits_pressed():
	play_click_sound()

	# Nasconde il pannello crediti
	credits_panel.visible = false

	# Fa ricomparire logo e bottoni del menu
	game_logo.visible = true
	$VBoxContainer.visible = true
	$VBoxContainer2.visible = true

	fix_credits_layout()
