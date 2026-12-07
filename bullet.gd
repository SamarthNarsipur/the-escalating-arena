extends Area2D

var speed = 1100.0
var direction = Vector2.RIGHT

func _process(delta):
	position += direction * speed * delta
	if position.x < 0 or position.x > 1920 or position.y < 0 or position.y > 1080:
		queue_free()

func _on_area_entered(area):
	if area.is_in_group("enemies"):
		spawn_explosion(area.position)
		Sfx.play_explosion()
		get_parent().add_score(100)
		get_parent().add_shake(6.0 + get_parent().crank_level)
		area.queue_free()
		queue_free()

func spawn_explosion(pos):
	var p = CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18
	p.lifetime = 0.35
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 360.0
	p.scale_amount_min = 6.0
	p.scale_amount_max = 10.0
	p.color = Color(1.0, 0.35, 0.2)
	get_parent().add_child(p)
	get_tree().create_timer(0.5).timeout.connect(p.queue_free)
