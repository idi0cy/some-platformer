extends Node2D

var speedX = 5
var speedY = 5
var speed = Vector2(5,5)

func initiate(orientation, location, globalMousePos):
	global_rotation = orientation
	speedX *= orientation
	speedY *= orientation
	speed[0] *= globalMousePos.direction_to(global_position)[0]
	speed[1] *= globalMousePos.direction_to(global_position)[1]
	global_position = location
	print(globalMousePos.direction_to(global_position))
	look_at(get_global_mouse_position())


func _ready() -> void:
	pass # Replace with function body.


func _process(_delta: float) -> void:
	position += speed

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body is StaticBody2D:
		self.call_deferred('queue_free')
