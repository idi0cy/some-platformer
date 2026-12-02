extends Node2D

var speed = 500

func initiate(orientation, location):
	$lifetime.start()
	global_rotation = orientation
	global_position = location

func _process(delta: float) -> void:
	position += speed * delta * transform.x
	
	if $lifetime.is_stopped():
		self.call_deferred('queue_free')

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		self.call_deferred('queue_free')
