extends CharacterBody2D

var speed = 500
var avoid
var parried := false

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

func getParried():
	avoid = get_node('/root').get_child(0).get_child(0)
	print(avoid)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body != avoid && body != self && body.get_class() != 'CharacterBody2D':
		
		self.call_deferred('queue_free')

func _on_hitbox_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area != $hitbox && area.get_class() != 'CharacterBody2D':
		
		if area.name == 'hurtbox':
			area.get_parent().damage(10)
			self.call_deferred('queue_free')
