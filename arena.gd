extends Node2D

var crank_level = 1
var score = 0
var lives = 3
var shake_strength = 0.0
var enemy_scene = preload("res://enemy.tscn")

@onready var player = $player
@onready var crank_label = $Label
@onready var score_label = $Label2
@onready var lives_label = $Label3
@onready var spawn_timer = $Timer2
@onready var cam = $Camera2D

func _ready():
	crank_label.text = "CRANK LEVEL: 1 / 11"
	score_label.text = "SCORE: 0"
	lives_label.text = "LIVES: 3"

func _process(delta):
	if shake_strength > 0:
		shake_strength = lerp(shake_strength, 0.0, 10.0 * delta)
		cam.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))

func add_shake(amount):
	shake_strength = max(shake_strength, amount)

func add_score(points):
	score += points * crank_level
	score_label.text = "SCORE: " + str(score)

func take_damage():
	lives -= 1
	lives_label.text = "LIVES: " + str(lives)
	add_shake(28.0)
	if lives <= 0:
		get_tree().reload_current_scene()

func _on_timer_timeout():
	if crank_level < 11:
		crank_level += 1
		crank_label.text = "CRANK LEVEL: " + str(crank_level) + " / 11"
		player.speed += 50.0
		spawn_timer.wait_time = max(0.35, spawn_timer.wait_time - 0.16)
		add_shake(18.0 + (crank_level * 2.0))

func _on_timer_2_timeout():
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
	enemy.speed = 200.0 + (crank_level * 35.0)
	add_child(enemy)
