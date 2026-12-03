extends CharacterBody2D

#region | Initial declarations

var targetPos = Vector2(0,0)

#endregion


func _ready() -> void:
	rhythm()


func _process(_delta: float) -> void:
	
	if targetPos != Vector2(0,0):
		global_position = global_position.lerp(targetPos, 0.05)
	
	pass

func rhythm():
	await get_tree().create_timer(randi_range(3,5)).timeout
	pathfind()
	rhythm()

func pathfind():
	pass
	##I'm going to have to code some weird pathfinding for these stupid enemies.
	##might have to mess with some raytracing
	var running = true
	var count = 0
	
	while running:
		var space_state = get_world_2d().direct_space_state
		var ray = PhysicsRayQueryParameters2D.create(global_position, Vector2(randi_range(-250, 250),randi_range(-250, 250)) + global_position)
		ray.exclude = [self]
		var callbackPing = space_state.intersect_ray(ray)
		
		if callbackPing:
			print(callbackPing)
			targetPos = callbackPing.position
			
			running = false
		
		count += 1
		if count > 1000:
			running = false
