extends CharacterBody2D

var speed = 600

func initiate(orientation, location):
	$lifetime.start()
	global_rotation = orientation
	global_position = location

func _process(_delta: float) -> void:
	velocity = speed * transform.x
	
	if $lifetime.is_stopped():
		self.call_deferred('queue_free')
	
	move_and_slide()

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		self.call_deferred('queue_free')
