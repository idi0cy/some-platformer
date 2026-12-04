extends CharacterBody2D

var speed = 500
var avoid

func initiate(orientation, location, enemyOrigin):
	$lifetime.start()
	global_rotation = orientation
	global_position = location
	avoid = enemyOrigin
	velocity = speed * transform.x

func _process(delta: float) -> void:
	velocity += get_gravity() * delta
	
	move_and_slide()
	
	if $lifetime.is_stopped():
		self.call_deferred('queue_free')

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body != avoid && body != self:
		print("AAAAAAAAAA")
		if body is CharacterBody2D:
			body.damage()
		self.call_deferred('queue_free')
