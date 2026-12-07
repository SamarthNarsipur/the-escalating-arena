extends CharacterBody2D

var speed = 450.0
var bullet_scene = preload("res://bullet.tscn")
var shoot_cooldown = 0.0

var heat = 0.0
var max_heat = 100.0
var overheated = false
var dash_timer = 0.0
var dash_cooldown = 0.0
var dash_dir = Vector2.ZERO

func _ready():
	position = Vector2(960, 540)

func _physics_process(delta):
	var x = int(Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")) - int(Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"))
	var y = int(Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")) - int(Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"))
	var direction = Vector2(x, y).normalized()

	dash_cooldown = max(0.0, dash_cooldown - delta)
	if Input.is_key_pressed(KEY_SPACE) and dash_cooldown <= 0.0 and direction != Vector2.ZERO:
		dash_timer = 0.16
		dash_cooldown = 0.85
		dash_dir = direction
		Sfx.play_dash()
		heat = max(0.0, heat - 40.0)
		if heat < 50.0:
			overheated = false

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity = dash_dir * (speed * 2.6)
	else:
		velocity = direction * speed

	move_and_slide()

	var cool_rate = 28.0 if overheated else 38.0
	heat = max(0.0, heat - cool_rate * delta)
	if overheated and heat <= 0.0:
		overheated = false

	shoot_cooldown -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and shoot_cooldown <= 0.0 and not overheated:
		shoot()

	queue_redraw()

func shoot():
	var crank = get_parent().crank_level
	shoot_cooldown = max(0.08, 0.26 - (crank * 0.016))
	var base_dir = (get_global_mouse_position() - position).normalized()

	var heat_gain = 14.0 if crank < 10 else 8.0
	heat += heat_gain
	if heat >= max_heat:
		heat = max_heat
		overheated = true
		Sfx.play_overheat()

	position -= base_dir * 4.0

	spawn_bullet(base_dir)
	Sfx.play_shoot()
	if crank >= 4:
		spawn_bullet(base_dir.rotated(0.18))
		spawn_bullet(base_dir.rotated(-0.18))
	if crank >= 8:
		spawn_bullet(base_dir.rotated(0.36))
		spawn_bullet(base_dir.rotated(-0.36))

func spawn_bullet(dir):
	var b = bullet_scene.instantiate()
	b.position = position
	b.direction = dir
	get_parent().add_child(b)

func _draw():
	if heat > 0.0:
		var bar_w = 52.0
		var bar_h = 6.0
		var pos = Vector2(-bar_w / 2.0, 32.0)
		draw_rect(Rect2(pos, Vector2(bar_w, bar_h)), Color(0.15, 0.15, 0.2, 0.85))
		var fill_color = Color(1.0, 0.2, 0.2) if overheated else Color(0.2, 0.9, 1.0).lerp(Color(1.0, 0.6, 0.1), heat / max_heat)
		draw_rect(Rect2(pos, Vector2(bar_w * (heat / max_heat), bar_h)), fill_color)
