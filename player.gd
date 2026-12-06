extends CharacterBody2D

var speed = 450.0
var bullet_scene = preload("res://bullet.tscn")
var shoot_cooldown = 0.0

func _ready():
	position = Vector2(960, 540)

func _physics_process(delta):
	var x = int(Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")) - int(Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"))
	var y = int(Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")) - int(Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"))
	var direction = Vector2(x, y).normalized()
	velocity = direction * speed
	move_and_slide()

	shoot_cooldown -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and shoot_cooldown <= 0.0:
		shoot()

func shoot():
	var crank = get_parent().crank_level
	shoot_cooldown = max(0.08, 0.28 - (crank * 0.018))
	var base_dir = (get_global_mouse_position() - position).normalized()
	
	spawn_bullet(base_dir)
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
