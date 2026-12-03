extends CharacterBody2D

#region | Initial declarations
@onready var raycast = get_node('rangeRay')
@onready var player = get_node('/root').get_children()[0].get_children()[0] ## now I just have to make sure to never break this node formatting

var targetPos = Vector2(0,0)
var health = 100
#endregion


func _ready() -> void:
	rhythm()

func _process(_delta: float) -> void:
	
	if targetPos != Vector2(0,0):
		global_position = global_position.lerp(targetPos, 0.05)
	
	velocity = Vector2(0,0)
	
	detectPlayer()
	move_and_slide()

func rhythm():
	await get_tree().create_timer(randi_range(2,3)).timeout
	pathfind()
	rhythm()

func pathfind():
	var running = true
	var count = 0
	
	while running:
		var space_state = get_world_2d().direct_space_state
		var ray = PhysicsRayQueryParameters2D.create(global_position, Vector2(randi_range(-250, 250),randi_range(-250, 250)) + global_position)
		ray.exclude = [self]
		var callbackPing = space_state.intersect_ray(ray)
		
		if callbackPing:
			if callbackPing.collider is StaticBody2D:
				targetPos = callbackPing.position
				running = false
		
		count += 1
		if count > 1000:
			running = false

func detectPlayer():
	raycast.rotation = player.global_position.angle_to_point(global_position)
	
	if raycast.get_collider() == player:
		print("i've got you in my sights... or something. that sounded cringe.")
	else:
		print("i've lost my sight. Yay.")

func damage():
	health -= 25
	
	if health <= 0:
		self.call_deferred('queue_free')
