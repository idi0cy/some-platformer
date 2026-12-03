extends CharacterBody2D

#region | Initial declarations

@onready var raytrace = get_node('raytrace')

#endregion


func _ready() -> void:
	rhythm()


func _process(delta: float) -> void:
	pass
	
	move_and_slide()
	
	var space_state = get_world_2d().direct_space_state
	var ray = PhysicsRayQueryParameters2D.create(Vector2(0,0), global_position)
	var callbackPing = space_state.intersect_ray(ray)
	
	if callbackPing:
		print(callbackPing.collider)

func rhythm():
	##I hope this is how you spell that word
	await get_tree().create_timer(randi_range(3,5)).timeout
	pathfind()
	rhythm()

func pathfind():
	pass
	##I'm going to have to code some weird pathfinding for these stupid enemies.
	##might have to mess with some raytracing
	#print(raytrace.is_colliding())
	
