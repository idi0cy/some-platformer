extends Node2D

var speed = 1000

func initiate(orientation, location):
	global_rotation = orientation
	global_position = location

func _process(delta: float) -> void:
	position += speed * delta * transform.x

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		self.call_deferred('queue_free')
