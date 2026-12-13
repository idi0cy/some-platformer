extends CharacterBody2D

#region | Initial declarations

@onready var mainSprite = get_node('AnimatedSprite2D')
@onready var raycast = get_node('rangeRay')
@onready var attackCooldown = get_node('attackCooldown')
## Remember to always put the player first. Not like be nice to them, but like just put the node at the front.
@onready var player = get_node('/root').get_children()[0].get_children()[0]
@onready var chargeUpParticles = get_node('chargeUpParticles')

@onready var myBullet = preload('res://scenes/projectiles/enemy_bullet.tscn')
@onready var freeSoul = load('res://scenes/objects/free_soul.tscn')

var targetPos = Vector2(0,0)
var health = 100
var targetSpotted = false
#endregion


func _ready() -> void:
	rhythm()
	mainSprite.play()
	squish()

func _process(_delta: float) -> void:
	if targetPos != Vector2(0,0):
		global_position = global_position.lerp(targetPos, 0.05)
	
	velocity = Vector2(0,0)
	
	detectPlayer()
	manageAttacks()
	move_and_slide()

func rhythm():
	await get_tree().create_timer(randi_range(2,3)).timeout
	pathfind()
	rhythm()

func pathfind():
	if chargeUpParticles.emitting == false:
		var running = true
		var count = 0
		
		while running:
			var space_state = get_world_2d().direct_space_state
			
			var vector1 = randi_range(-250,250)
			var vector2 = pow(62500 - pow(vector1, 2), 0.5)
			if randi_range(0,1) == 1:
				vector2 *= -1
			var finalVector = Vector2(vector1, vector2)
			
			var ray = PhysicsRayQueryParameters2D.create(global_position, finalVector + global_position)
			ray.exclude = [self]
			var callbackPing = space_state.intersect_ray(ray)
			
			if callbackPing:
				if callbackPing.collider is StaticBody2D:
					targetPos = callbackPing.position
					running = false
			
			count += 1
			if count > 360:
				running = false

func detectPlayer():
	raycast.rotation = player.global_position.angle_to_point(global_position)
	
	if raycast.get_collider() == player:
		targetSpotted = true
	else:
		targetSpotted = false

func damage(amount):
	health -= amount
	pathfind()
	if health <= 0:
		var freeSoulInstance = freeSoul.instantiate()
		get_node('/root').get_children()[0].add_child(freeSoulInstance)
		freeSoulInstance.initiate(25, global_position)
		
		call_deferred('queue_free')

func manageAttacks():
	if targetSpotted && attackCooldown.is_stopped():
		attackCooldown.start()
		for i in 3:
			var bullet = myBullet.instantiate()
			var angle = ((player.global_position + Vector2(0,(-25 * (global_position.y - player.global_position.y + abs(global_position.x - player.global_position.x)) / 50.0))) - global_position).angle()
			
			get_node('/root').get_children()[0].add_child(bullet)
			bullet.initiate(angle, global_position, self)
			
			await get_tree().create_timer(0.25, false).timeout
		coolChargeup()

func coolChargeup():
	chargeUpParticles.emitting = true

var squishing = false

func squish():
	var random = randf()
	
	if random > 0.75:
		mainSprite.play()
		await get_tree().create_timer(0.8).timeout
		mainSprite.stop()
	
	await get_tree().create_timer(0.5).timeout
	squish()
