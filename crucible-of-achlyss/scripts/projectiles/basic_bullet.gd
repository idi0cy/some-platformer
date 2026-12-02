extends Node2D

var speed = 200

func initiate(orientation, location, globalMousePos):
	global_rotation = orientation
	global_position = location


func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	position += speed * delta * transform.x

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		self.call_deferred('queue_free')
