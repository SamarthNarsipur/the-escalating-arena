extends Area2D

var speed = 220.0
var player = null

func _ready():
	player = get_parent().get_node_or_null("player")

func _process(delta):
	if player:
		var direction = (player.position - position).normalized()
		position += direction * speed * delta

func _on_body_entered(body):
	if body.name == "player":
		get_parent().take_damage()
		queue_free()
