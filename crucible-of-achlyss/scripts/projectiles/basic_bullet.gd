extends CharacterBody2D

var speed = 600
var avoid = self
var parried := false

func initiate(orientation, location, player):
	$lifetime.start()
	global_rotation = orientation
	global_position = location
	avoid = player

func _process(_delta: float) -> void:
	velocity = speed * transform.x
	
	if $lifetime.is_stopped():
		self.call_deferred('queue_free')
	
	move_and_slide()

func _on_bullet_hitbox_body_entered(body: Node2D) -> void:
	if body != avoid && body != self:
		if body is CharacterBody2D:
			body.damage(25)
		self.call_deferred('queue_free')
