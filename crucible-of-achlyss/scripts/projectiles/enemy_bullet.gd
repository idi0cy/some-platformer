extends CharacterBody2D

var speed = 500
var avoid
var parried := false
var baseSpeed
var direction
var damageAmount = 15

func initiate(orientation, location, enemyOrigin):
	$lifetime.start()
	global_rotation = orientation
	global_position = location
	avoid = enemyOrigin
	velocity = speed * transform.x
	baseSpeed = speed
	$AnimatedSprite2D.play()

func _process(delta: float) -> void:
	if !parried:
		velocity += get_gravity() * delta
	else:
		velocity = Vector2(0,0)
		global_position += baseSpeed * 0.015 * direction
		rotation_degrees += 15
	
	if !parried:
		move_and_slide()
	
	if $lifetime.is_stopped():
		self.call_deferred('queue_free')

func getParried(player):
	parried = true
	damageAmount *= 1.5
	$lifetime.start()
	avoid = player
	direction = global_position.direction_to(get_global_mouse_position())
	modulate = Color(1.0, 1.0, 0.0, 1.0)
	$lighting.color = Color(1.0, 1.0, 0.451, 1.0)
	await get_tree().create_timer(0.25).timeout
	$parriedParticles.emitting = true

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body != avoid && body != self && body.get_class() != 'CharacterBody2D':
		self.call_deferred('queue_free')

func _on_hitbox_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area != $hitbox && area.get_class() != 'CharacterBody2D' && area != avoid && area.get_parent() != self && area.name != 'hitbox':
		if is_instance_valid(avoid):
			if !avoid.get_children().has(area):
				if area.name == 'hurtbox':
					area.get_parent().damage(damageAmount)
					self.call_deferred('queue_free')
