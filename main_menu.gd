extends Control

@onready var play_button = get_node_or_null("VBoxContainer/PlayButton")
@onready var exit_button = get_node_or_null("VBoxContainer/ExitButton")
@onready var credits_button = get_node_or_null("VBoxContainer2/CreditsButton")
@onready var game_logo = get_node_or_null("GameLogo")

@onready var credits_panel = get_node_or_null("CreditsPanel")
@onready var title_label = get_node_or_null("CreditsPanel/CreditsBox/TitleLabel")
@onready var close_credits_button = get_node_or_null("CreditsPanel/CreditsBox/CloseCreditsButton")

@onready var button_click_sound = get_node_or_null("ButtonClickSound")
@onready var menu_music = get_node_or_null("MenuMusic")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Fa partire la musica del menu
	if menu_music:
		menu_music.volume_db = -14
		if not menu_music.playing:
			menu_music.play()
	else:
		print("ERRORE: MenuMusic non trovato")

	# Il pannello crediti parte nascosto
	if credits_panel:
		credits_panel.visible = false

	# Il logo parte visibile
	if game_logo:
		game_logo.visible = true

	# Centra il titolo CREDITI
	if title_label:
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Sistema solo crediti e pannello
	fix_credits_layout()

	# Collega i bottoni solo se esistono
	if play_button:
		play_button.pressed.connect(_on_play_pressed)
	else:
		print("ERRORE: PlayButton non trovato")

	if exit_button:
		exit_button.pressed.connect(_on_exit_pressed)
	else:
		print("ERRORE: ExitButton non trovato")

	if credits_button:
		credits_button.pressed.connect(_on_credits_pressed)
	else:
		print("ERRORE: CreditsButton non trovato. Controlla che sia dentro VBoxContainer2 e si chiami CreditsButton")

	if close_credits_button:
		close_credits_button.pressed.connect(_on_close_credits_pressed)
	else:
		print("ERRORE: CloseCreditsButton non trovato")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cance"):
		play_click_sound()
		await get_tree().create_timer(0.15).timeout
		get_tree().quit()

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		fix_credits_layout()

func fix_credits_layout():
	var credits_container = get_node_or_null("VBoxContainer2")

	# -------------------------
	# TASTO CREDITI IN BASSO A DESTRA
	# -------------------------
	if credits_container:
		credits_container.anchor_left = 1.0
		credits_container.anchor_top = 1.0
		credits_container.anchor_right = 1.0
		credits_container.anchor_bottom = 1.0

		credits_container.offset_left = -95
		credits_container.offset_top = -95
		credits_container.offset_right = -25
		credits_container.offset_bottom = -25

	if credits_button:
		credits_button.custom_minimum_size = Vector2(70, 70)

	# -------------------------
	# PANNELLO CREDITI CENTRATO
	# -------------------------
	if credits_panel:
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

func stop_menu_music():
	if menu_music:
		menu_music.stop()

func start_game_music(main):
	var game_music = main.get_node_or_null("GameMusic")
	if game_music:
		game_music.volume_db = -14
		if not game_music.playing:
			game_music.play()
		game_music.stream_paused = false
	else:
		print("ERRORE: GameMusic non trovato nel main.tscn")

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

	# Ferma la musica del menu
	stop_menu_music()

	# Fa partire la musica del gameplay
	start_game_music(main)

	# Dice a main.gd che il gioco è iniziato
	# Così Esc potrà aprire il menu pausa
	if main.has_method("start_game"):
		main.start_game()
	else:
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
	if credits_panel:
		credits_panel.visible = true
		credits_panel.show()
		credits_panel.move_to_front()

	# Nasconde logo e bottoni mentre i crediti sono aperti
	if game_logo:
		game_logo.visible = false

	var main_buttons = get_node_or_null("VBoxContainer")
	if main_buttons:
		main_buttons.visible = false

	var credits_container = get_node_or_null("VBoxContainer2")
	if credits_container:
		credits_container.visible = false

func _on_close_credits_pressed():
	play_click_sound()

	# Nasconde il pannello crediti
	if credits_panel:
		credits_panel.visible = false

	# Fa ricomparire logo e bottoni del menu
	if game_logo:
		game_logo.visible = true

	var main_buttons = get_node_or_null("VBoxContainer")
	if main_buttons:
		main_buttons.visible = true

	var credits_container = get_node_or_null("VBoxContainer2")
	if credits_container:
		credits_container.visible = true

	fix_credits_layout()
