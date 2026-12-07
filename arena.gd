extends Node2D

var crank_level = 1
var score = 0
var lives = 3
var shake_strength = 0.0
var pulse_time = 0.0
var siren_timer = 0.0
var game_active = false
var red_overlay = ColorRect.new()
var ui_layer = CanvasLayer.new()
var enemy_scene = preload("res://enemy.tscn")

var start_panel = PanelContainer.new()
var info_label = Label.new()
var end_panel = PanelContainer.new()
var end_title = Label.new()
var end_score = Label.new()

@onready var player = $player
@onready var crank_label = $Label
@onready var score_label = $Label2
@onready var lives_label = $Label3
@onready var crank_timer = $Timer
@onready var spawn_timer = $Timer2
@onready var cam = $Camera2D

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	crank_timer.process_mode = Node.PROCESS_MODE_PAUSABLE
	spawn_timer.process_mode = Node.PROCESS_MODE_PAUSABLE
	crank_timer.wait_time = 7.0
	crank_label.text = "CRANK LEVEL: 1 / 11"
	score_label.text = "SCORE: 0"
	lives_label.text = "LIVES: 3"

	red_overlay.size = Vector2(1920, 1080)
	red_overlay.position = Vector2.ZERO
	red_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	red_overlay.color = Color(1.0, 0.05, 0.05, 0.0)
	red_overlay.z_index = 50
	add_child(red_overlay)

	ui_layer.layer = 100
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)
	build_start_screen()
	build_end_screen()
	get_tree().paused = true


func make_styled_button(text_str):
	var btn = Button.new()
	btn.text = text_str
	btn.custom_minimum_size = Vector2(340, 64)
	btn.add_theme_font_size_override("font_size", 28)
	return btn

func build_start_screen():
	var bg = ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.07, 0.88)
	bg.size = Vector2(1920, 1080)
	start_panel.add_child(bg)

	var center = CenterContainer.new()
	center.custom_minimum_size = Vector2(1920, 1080)
	start_panel.add_child(center)

	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(box)

	var title = Label.new()
	title.text = "THE ESCALATING ARENA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 68)
	title.modulate = Color(0.2, 0.95, 1.0)
	box.add_child(title)

	var sub = Label.new()
	sub.text = "SURVIVE ALL 11 CRANK LEVELS"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 26)
	sub.modulate = Color(0.85, 0.85, 0.95)
	box.add_child(sub)

	var play_btn = make_styled_button("PLAY")
	play_btn.pressed.connect(start_game)
	box.add_child(play_btn)

	var ctrl_btn = make_styled_button("CONTROLS")
	ctrl_btn.pressed.connect(show_controls)
	box.add_child(ctrl_btn)

	var about_btn = make_styled_button("ABOUT AUTHOR")
	about_btn.pressed.connect(show_about)
	box.add_child(about_btn)

	info_label.text = ""
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.add_theme_font_size_override("font_size", 24)
	info_label.modulate = Color(1.0, 0.9, 0.4)
	box.add_child(info_label)

	ui_layer.add_child(start_panel)

func build_end_screen():
	var bg = ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.07, 0.90)
	bg.size = Vector2(1920, 1080)
	end_panel.add_child(bg)

	var center = CenterContainer.new()
	center.custom_minimum_size = Vector2(1920, 1080)
	end_panel.add_child(center)

	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 26)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(box)

	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_title.add_theme_font_size_override("font_size", 72)
	box.add_child(end_title)

	end_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_score.add_theme_font_size_override("font_size", 38)
	box.add_child(end_score)

	var again_btn = make_styled_button("PLAY AGAIN")
	again_btn.pressed.connect(restart_game)
	box.add_child(again_btn)

	end_panel.visible = false
	ui_layer.add_child(end_panel)

func show_controls():
	info_label.text = "MOVE: WASD or Arrow Keys   |   AIM & SHOOT: Mouse + Left Click\nDASH & COOL GUN: Spacebar   |   Avoid overheating your weapon!"

func show_about():
	info_label.text = "Created by Samarth Narsipur for The MFG Gambler's Jam\nTheme: CRANKED TO 11!   |   Modifier: Only One Level"

func start_game():
	start_panel.visible = false
	game_active = true
	get_tree().paused = false
	crank_timer.start()
	spawn_timer.start()

func restart_game():
	get_tree().paused = false
	get_tree().reload_current_scene()

func trigger_end(won):
	game_active = false
	red_overlay.color = Color(1.0, 0.05, 0.05, 0.0)
	cam.offset = Vector2.ZERO
	if won:
		end_title.text = "VICTORY! CRANKED TO 11!"
		end_title.modulate = Color(0.2, 1.0, 0.5)
	else:
		end_title.text = "GAME OVER"
		end_title.modulate = Color(1.0, 0.25, 0.25)
	end_score.text = "FINAL SCORE: " + str(score) + "   (REACHED CRANK " + str(crank_level) + " / 11)"
	end_panel.visible = true
	get_tree().paused = true

func _process(delta):
	if not game_active:
		return

	var base_rumble = min(5.5, max(0.0, (crank_level - 1) * 0.55))
	shake_strength = lerp(shake_strength, base_rumble, 10.0 * delta)
	if shake_strength > 0.05:
		cam.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
	else:
		cam.offset = Vector2.ZERO

	if crank_level >= 7:
		var pulse_speed = 5.0 + ((crank_level - 7) * 1.5)
		pulse_time += delta * pulse_speed
		var max_alpha = min(0.30, 0.16 + ((crank_level - 7) * 0.035))
		var alpha = ((sin(pulse_time) + 1.0) * 0.5) * max_alpha
		red_overlay.color = Color(1.0, 0.05, 0.05, alpha)
		crank_label.modulate = Color(1.0, 0.3, 0.3)

		siren_timer -= delta
		if siren_timer <= 0.0:
			Sfx.play_siren()
			siren_timer = max(0.55, 1.10 - ((crank_level - 7) * 0.12))

func add_shake(amount):
	shake_strength = min(14.0, max(shake_strength, amount * 0.55))

func add_score(points):
	score += points * crank_level
	score_label.text = "SCORE: " + str(score)

func take_damage():
	if not game_active:
		return
	lives -= 1
	Sfx.play_hurt()
	lives_label.text = "LIVES: " + str(lives)
	add_shake(22.0)
	if lives <= 0:
		trigger_end(false)

func _on_timer_timeout():
	if not game_active:
		return
	if crank_level < 11:
		crank_level += 1
		Sfx.play_crank()
		crank_label.text = "CRANK LEVEL: " + str(crank_level) + " / 11"
		player.speed += 45.0
		spawn_timer.wait_time = max(0.45, spawn_timer.wait_time - 0.13)
		add_shake(14.0 + crank_level)
		queue_redraw()
	else:
		Sfx.play_crank()
		trigger_end(true)

func _on_timer_2_timeout():
	if not game_active:
		return
	var enemy = enemy_scene.instantiate()
	var side = randi() % 4
	if side == 0:
		enemy.position = Vector2(randf_range(80, 1840), 70)
	elif side == 1:
		enemy.position = Vector2(randf_range(80, 1840), 1010)
	elif side == 2:
		enemy.position = Vector2(70, randf_range(80, 1000))
	else:
		enemy.position = Vector2(1850, randf_range(80, 1000))
	enemy.speed = 180.0 + (crank_level * 24.0)
	add_child(enemy)

func _draw():
	var grid_color = Color(0.15 + (crank_level * 0.04), 0.12, 0.35, 0.45)
	for x in range(40, 1881, 80):
		draw_line(Vector2(x, 40), Vector2(x, 1040), grid_color, 2.0)
	for y in range(40, 1041, 80):
		draw_line(Vector2(40, y), Vector2(1880, y), grid_color, 2.0)
