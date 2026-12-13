extends CharacterBody2D

#region | Setting up initial variables

@onready var camera = get_node('Camera')
@onready var canvasModulate = get_node('../canvasModulate') #Yet another formatting thing that I have to worry about

@onready var outerWheelSprite = get_node('outerWheelSprite')
@onready var eyeSprite = get_node('eyeSprite')
@onready var irisSprite = get_node('irisSprite')

@onready var HUD = get_node('../HUD')

@onready var hitbox = get_node('hitbox')
@onready var hurtbox = get_node('hurtbox')
@onready var physicalCollision = get_node('collisionShape')

@onready var coyoteTimer = get_node('coyoteFrames')
@onready var inputBuffer = get_node('inputBuffer')
@onready var slideDashBuffer = get_node('dashToSlideBuffer')
@onready var attackCooldown = get_node('attackCooldown')
@onready var parryCooldown = get_node('parryCooldown')
@onready var iFrames = get_node('invincibilityFrames')

@onready var slideParticles = get_node('slideParticles')
@onready var clingingParticles = get_node('clingingParticles')
@onready var deathParticles = get_node('deathParticles')

@onready var basicBullet = load('res://scenes/projectiles/basic_bullet.tscn')

@onready var parry_sfx = get_node('sfx/parry')

const jumpPower_default = 750
const accel_default = 50
const speed_default = 250

const accel = 50
const speed = 250
var jumpPower = 1000
const slideStopHopPower = 500
const dashSpeed = 1250 + speed

var health = 100
var healthRoof = 100
var dead = false

var momentum = Vector2(0,0)
var leftRightPlayer = 0
var leftRightValue = 0
var dashMomentum = Vector2(0,0)
var wallJumpMomentum = Vector2(0,0)

var airFriction = 0

var jumping = false
var accelJumping = false
var deaccelJumping = false
var jumpMomentum = 0

var slideStopHopMomentum = 0
var slideStopHopping = false

var playerGravity = Vector2(0,0)

const slideThresh = 500
var slideSpeed = 0
var sliding = false
var slideDashDirection = 0

var dashing = false
var availableDashes = 1

var clinging = false
var clingSpeedWeight = 0
var clingEntrySpeed = 0

var invincibility = false

var respawnPos = Vector2(0,0)

#endregion

func _ready() -> void:
	outerWheelSprite.show()
	outerWheelSprite.play()
	
	slideParticles.show()
	clingingParticles.show()
	
	slideParticles.emitting = false
	clingingParticles.emitting = false

func _process(delta: float) -> void:
	if !(is_on_floor()):
		if !dashing && !clinging && !jumping && !slideStopHopping:
			playerGravity += get_gravity() * delta
		
	else:
		if !dashing:
			availableDashes = 1
			jumpMomentum = 0
			slideStopHopMomentum = 0
	
	if is_on_floor():
		playerGravity = Vector2(0,0)
	
	if jumpMomentum != 0:
		jumping = true
	else:
		jumping = false
	
	if slideStopHopMomentum != 0:
		slideStopHopping = true
	else:
		slideStopHopping = false
	
	if health < 0:
		health = 0
	elif health > healthRoof:
		health = healthRoof
	if healthRoof >100:
		healthRoof = 100
	if healthRoof <= 0:
		healthRoof = 1
	
	if !dead:
		handleAttackInput()
		
		handleSlides()
		handleJumps()
		
		handleMomentum()
		handleDashes()
		handleWallMechanics()
	else:
		velocity = Vector2(0,0)
	
	handleSprites()
	handleParries()
	
	move_and_slide()
	
	manageDeath()



#region | Sprite Logic

var blinking = false

func handleSprites():
	outerWheelSprite.speed_scale = (velocity.x / 100.0) * -1 + (velocity.y / 100.0) * -1
	
	irisMovement()
	if blinking:
		irisSprite.scale = irisSprite.scale.lerp(Vector2(1,0), 0.2)
	else:
		irisSprite.scale = irisSprite.scale.lerp(Vector2(1,1), 0.2)

func irisMovement():
	if global_position.distance_to(get_global_mouse_position()) > 10:
		var irisTarget = 3 * global_position.direction_to(get_global_mouse_position())
		irisSprite.position = irisSprite.position.lerp(irisTarget, 0.1)
	else:
		irisSprite.position = irisSprite.position.lerp(Vector2(0,0), 0.1)

func blink():
	eyeSprite.play()
	blinking = true
	await get_tree().create_timer((1/60.0) * 10).timeout
	eyeSprite.stop()
	blinking = false

#endregion

func handleMomentum():
	
	if !dashing && !sliding:
		var directionX = Input.get_axis('a','d')
		if abs(directionX) == directionX && directionX != 0:
			if leftRightPlayer < speed:
				leftRightPlayer += accel
			else:
				leftRightPlayer = speed * directionX
		elif directionX != 0:
			if leftRightPlayer > (speed * -1):
				leftRightPlayer -= accel
			else:
				leftRightPlayer = speed * directionX
		else:
			if leftRightPlayer > 0:
				leftRightPlayer -= accel
			elif leftRightPlayer < 0:
				leftRightPlayer += accel
	
		velocity.x = leftRightPlayer + dashMomentum[0]
	if !dashing:
		velocity.y = dashMomentum[1] - jumpMomentum - slideStopHopMomentum
		velocity += playerGravity
		velocity += wallJumpMomentum
	elif sliding && !dashing:
		velocity.x = slideSpeed
	if clinging:
		velocity.y = clingEntrySpeed
	
	var directionX2 = Input.get_axis('a','d')
	if directionX2 == 0:
		if (airFriction < 10 && airFriction > -10):
			airFriction = airFriction + (velocity.x - airFriction) * 0.2
		else:
			airFriction = 0
	else:
		airFriction = 0
	
	velocity.x -= airFriction

func handleJumps():
	if is_on_floor():
		coyoteTimer.start()
	if Input.is_action_just_pressed('space'):
		inputBuffer.start()
	
	if !coyoteTimer.is_stopped() && !inputBuffer.is_stopped() && !dashing:
		playerGravity = Vector2(0,0)
		jump()
		coyoteTimer.stop()
		inputBuffer.stop()
	
	if jumping:
		if accelJumping:
			if jumpMomentum > 100:
				jumpMomentum = jumpMomentum + (100 - jumpMomentum) * 0.2
		elif deaccelJumping:
			if jumpMomentum > -900:
				jumpMomentum = jumpMomentum + (-980 - jumpMomentum) * 0.3
			else:
				deaccelJumping = false
				jumping = false
				playerGravity += Vector2(0, jumpMomentum)
				jumpMomentum = 0
	
		if Input.is_action_just_released('space'):
			accelJumping = false
			deaccelJumping = true
		if floor(jumpMomentum) - 2 < 100:
			accelJumping = false
			deaccelJumping = true
			jumpMomentum = 0
		if is_on_ceiling():
			jumpMomentum = 0
	if slideStopHopping:
		if slideStopHopMomentum > 75:
			slideStopHopMomentum = slideStopHopMomentum + (75 - slideStopHopMomentum) * 0.2
		
		if floor(slideStopHopMomentum) - 50 < 75:
			slideStopHopMomentum = 0
		if is_on_ceiling():
			slideStopHopMomentum = 0

func jump():
	accelJumping = true
	jumpMomentum += jumpPower
	sliding = false
	slideParticles.emitting = false
func shortJump():
	slideStopHopMomentum += slideStopHopPower
	sliding = false
	slideParticles.emitting = false

func handleSlides():
	if Input.is_action_pressed("s") && !sliding && is_on_floor() && abs(velocity.x) > (speed) && !dashing:
		sliding = true
		slideSpeed = velocity.x * 1.15
		slideParticles.emitting = true
	elif Input.is_action_pressed("s") && !slideDashBuffer.is_stopped() && !sliding && is_on_floor() && !dashing:
		if slideDashDirection == 0 || slideDashDirection == 1:
			slideSpeed = 450 * 1.15
		else:
			slideSpeed = -(450 * 1.15)
		sliding = true
		slideParticles.emitting = true
	if not (Input.is_action_pressed("s")) && sliding:
		sliding = false
		slideParticles.emitting = false
	if dashing:
		sliding = false
		slideParticles.emitting = false
	
	if sliding:
		outerWheelSprite.scale = outerWheelSprite.scale.lerp(Vector2(1, 0.75), 0.1)
		physicalCollision.scale = physicalCollision.scale.lerp(Vector2(1, 0.75), 0.1)
	else:
		outerWheelSprite.scale = outerWheelSprite.scale.lerp(Vector2(1, 1), 0.1)
		physicalCollision.scale = physicalCollision.scale.lerp(Vector2(1, 1,), 0.1)
	
	var directionX = Input.get_axis('a', 'd')
	
	if (Input.is_action_pressed('a') || Input.is_action_pressed('d')) && directionX == 0 && sliding:
		if is_on_floor():
			shortJump()
	
	if sliding && directionX != 0:
		if (directionX == -1 && abs(velocity.x) == velocity.x):
			if !(slideSpeed > -15 && slideSpeed < 15):
				if slideSpeed > 0:
					slideSpeed -= 15
				else:
					slideSpeed += 15
			else:
				sliding = false
				slideParticles.emitting = false
		elif (directionX == 1 && abs(velocity.x) != velocity.x):
			if !(slideSpeed > -15 && slideSpeed < 15):
				if slideSpeed > 0:
					slideSpeed -= 15
				else:
					slideSpeed += 15
			else:
				sliding = false
				slideParticles.emitting = false
	
	elif sliding && !(Input.is_action_pressed('a') || Input.is_action_pressed('d')):
		if !(slideSpeed > -15 && slideSpeed < 15):
			if slideSpeed > 0:
				slideSpeed -= 15
			else:
				slideSpeed += 15
		else:
			sliding = false
			slideParticles.emitting = false
	if sliding:
		velocity.x = slideSpeed
		
	if sliding && (velocity.x > -15 && velocity.x < 15):
		sliding = false
		slideParticles.emitting = false

func handleDashes():
	if (!dashing) && (Input.is_action_just_pressed('dash')) && (availableDashes > 0) && !sliding:
		var dashDirection = Input.get_vector("a", "d", "w", "s")
		
		if dashDirection != Vector2(0,0):
			wallJumpMomentum = Vector2(0,0)
			jumpMomentum = 0
			availableDashes -= 1
			
			coyoteTimer.stop()
			
			velocity = dashDirection * dashSpeed
			dashing = true
			
			playerGravity = Vector2(0,0)
			await get_tree().create_timer(0.15).timeout
			dashing = false
			
			dashMomentum = dashDirection * 200
			
			velocity = Vector2(0,0)
			
			if dashDirection != Vector2(0, 1):
				slideDashDirection = floor(dashDirection[0])
				slideDashBuffer.start()
	
	if (dashMomentum[0] < 10 && dashMomentum[0] > -10) && (dashMomentum[1] < 10 && dashMomentum[1] > -10):
		dashMomentum = Vector2(0,0)
	else:
		if dashMomentum[0] > 0:
			dashMomentum[0] -= 4
		else:
			dashMomentum[0] += 4
		if dashMomentum[1] > 0:
			dashMomentum[1] -= 4
		else:
			dashMomentum[1] += 4
	if is_on_floor():
		dashMomentum = Vector2(0,0)

func handleWallMechanics():
	if is_on_wall() && !is_on_floor() && !dashing && !sliding:
		var directionX = Input.get_axis('a','d')
		
		if !clinging && (get_wall_normal()[0] * -1) == directionX:
			if directionX == 1:
				clingingParticles.position = Vector2(11,-8)
				clingingParticles.initial_velocity_min = -25
				clingingParticles.initial_velocity_max = -50
			elif directionX == -1:
				clingingParticles.position = Vector2(-11, -8)
				clingingParticles.initial_velocity_min = 25
				clingingParticles.initial_velocity_max = 50
			
			clinging = true
			clingSpeedWeight = velocity.y
			clingSpeedWeight *= 0.75
			if clingSpeedWeight < 200:
				clingSpeedWeight = 200
			clingEntrySpeed = velocity.y
		elif clinging && directionX == 0:
			clinging = false
	else:
		clinging = false
	
	if clinging == true && abs(velocity.y) == velocity.y && velocity.y > 100:
		clingingParticles.emitting = true
	else:
		clingingParticles.emitting = false
	
	if clinging:
		var directionY = Input.get_axis('s','w')
		
		if directionY == 1:
			clingEntrySpeed *= 0.96
			playerGravity *= 0.95
		elif directionY == -1:
			if clingEntrySpeed < (clingSpeedWeight * 1.5):
				if clingEntrySpeed > 0:
					clingEntrySpeed *= 1.02
				else:
					clingEntrySpeed *=0.96
		else:
			if !(clingEntrySpeed > (clingSpeedWeight-5) && clingEntrySpeed < (clingSpeedWeight+5)):
				if velocity.y > clingSpeedWeight:
					clingEntrySpeed -= 4
				else:
					clingEntrySpeed += 4
		if clingEntrySpeed < -100:
			clingEntrySpeed *= 0.95
	
	if Input.is_action_just_pressed("space"):
		clinging = false
		var wallNearReturn = detectWallNear()
		
		if wallNearReturn != 0:
			wallJump(wallNearReturn * -1)
	
	wallJumpMomentum *= 0.95
	if (wallJumpMomentum[0] < 10 && wallJumpMomentum[0] > -10):
		wallJumpMomentum[0] = 0
	if (wallJumpMomentum[1] < 10 && wallJumpMomentum[1] > -10):
		wallJumpMomentum[1] = 0
	
	if is_on_floor():
		wallJumpMomentum = Vector2(0,0)
	
	detectWallNear()
	
func wallJump(orientation):
	playerGravity = Vector2(0,0)
	wallJumpMomentum += Vector2((500*orientation), -600)
func detectWallNear():
	var collideRight = false
	var collideLeft = false
	
	$wallCast.target_position = Vector2(-20, 0)
	$wallCast.force_raycast_update()
	if $wallCast.get_collider() is StaticBody2D:
		collideLeft = true
	
	$wallCast.target_position = Vector2(20, 0)
	$wallCast.force_raycast_update()
	if $wallCast.get_collider() is StaticBody2D:
		collideRight = true
	
	if (collideRight && collideLeft) || (!collideRight && !collideLeft):
		return 0
	elif collideRight:
		return 1
	elif collideLeft:
		return -1

#region | Basic attack script
func handleAttackInput():
	if Input.is_action_just_pressed('click') && attackCooldown.is_stopped():
		var angleOf = get_local_mouse_position().angle()
		var spawnedProjectile = basicBullet.instantiate()
		get_node('/root/testingEnv').add_child(spawnedProjectile)
		spawnedProjectile.initiate(angleOf, global_position, self)
		
		attackCooldown.start()
#endregion

func damage(amount):
	if iFrames.is_stopped():
		health -= amount
		healthRoof -= amount * 0.2

func manageDeath():
	if health <= 0 && !dead:
		die()

func die():
	dead = true
	outerWheelSprite.scale = Vector2(0,0)
	deathParticles.scale = Vector2(1,1)
	deathParticles.emitting = true
	hurtbox.scale = Vector2(0,0)
	irisSprite.hide()
	eyeShake()
	
	await get_tree().create_timer(1.5).timeout
	organizeOnRespawn()

func createRespawnPoint(location):
	respawnPos = location

func organizeOnRespawn():
	global_position = respawnPos
	outerWheelSprite.scale = Vector2(1,1)
	hurtbox.scale = Vector2(1,1)
	irisSprite.show()
	
	health = 100
	healthRoof = 100
	dead = false

func eyeShake():
	for i in 50:
		eyeSprite.position = Vector2(randi_range(-1,1), randi_range(-1,1))
		await get_tree().create_timer(0.03).timeout
	eyeSprite.position = Vector2(0,0)

func collectSoul(soulValue):
	healthRoof += soulValue
	HUD.healthbarSoulFlash()

#region | Parrying mechanics

var registry = []

func _on_hitbox_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area != hurtbox && area.name != "hurtbox":
		if area.get_parent().has_method('getParried'):
			registry.append(area)
func _on_hitbox_area_shape_exited(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	registry.erase(area)

func handleParries():
	if blinking:
		hitbox.scale = Vector2(1.5, 1.5)
	else:
		hitbox.scale = Vector2(1,1)
	
	if Input.is_action_just_pressed('parry') && parryCooldown.is_stopped():
		parryCooldown.start()
		blink()
	
	if blinking:
		if registry != []:
			successfulParry(registry)
			


func successfulParry(targets):
	blinking = false
	get_tree().paused  = true
	canvasModulate.color = Color(1.0, 1.0, 0.502, 1.0)
	cameraShake(10, 10, false)
	
	if availableDashes < 2:
		availableDashes += 1
	
	for target in targets:
		if target.get_parent().has_method('getParried'):
			target.get_parent().getParried(self)
	
	parry_sfx.play()
	eyeSprite.stop()
	irisSprite.scale = Vector2(1, 0)
	await get_tree().create_timer(0.25).timeout
	get_tree().paused = false
	canvasModulate.color = Color(0.784, 0.784, 0.784, 1.0)
	parryCooldown.stop()
	health += 25
	iFrames.start()
#endregion



func cameraShake(intensity, duration, rotationIncluded):
	for i in duration:
		camera.position = Vector2(randi_range(-intensity, intensity), randi_range(-intensity, intensity))
		if rotationIncluded:
			camera.rotation_degrees = randi_range(-intensity, intensity)
		await get_tree().create_timer(0.025).timeout
	camera.position = Vector2(0,0)
	camera.rotation_degrees = 0
