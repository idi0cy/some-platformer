extends CharacterBody2D

var speed = 500
var avoid
var parried := false
var baseSpeed

func initiate(orientation, location, enemyOrigin):
	$lifetime.start()
	global_rotation = orientation
	global_position = location
	avoid = enemyOrigin
	velocity = speed * transform.x
	baseSpeed = speed

func _process(delta: float) -> void:
	if !parried:
		velocity += get_gravity() * delta
	else:
		velocity = Vector2(0,0)
		
		global_position += baseSpeed * transform.x
	
	if !parried:
		move_and_slide()
	
	if $lifetime.is_stopped():
		pass
		#self.call_deferred('queue_free')

func getParried(player):
	parried = true
	$lifetime.start()
	avoid = player
	var direction = get_local_mouse_position().angle()
	rotation = direction

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body != avoid && body != self && body.get_class() != 'CharacterBody2D':
		#self.call_deferred('queue_free')
		pass

func _on_hitbox_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area != $hitbox && area.get_class() != 'CharacterBody2D' && area != avoid:
		
		if area.name == 'hurtbox':
			area.get_parent().damage(10)
			#self.call_deferred('queue_free')
