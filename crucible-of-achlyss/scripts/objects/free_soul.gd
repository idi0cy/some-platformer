extends Node2D

@onready var sprite = get_node('soulFire')
@onready var countdown = get_node('threshold')
@onready var player = get_node('/root').get_children()[0].get_children()[0]
@onready var flameParticles = get_node('flameParticles')

var soulValue = 25
var dying = false
var chasing = false
var targetPosition = global_position
var originalPosition = global_position

func _ready() -> void:
	sprite.play()
	bobbing()

func initiate(value, location):
	soulValue = value
	targetPosition = location
	originalPosition = location
	global_position = location

func bobbing():
	sprite.position += Vector2(randi_range(-1, 1), randi_range(-1, 1))
	
	if sprite.position.x > 1 || sprite.position.x < -1 || sprite.position.y > 1 || sprite.position.y < -1:
		sprite.position = Vector2(0,0)
	if 1.0/countdown.time_left < 3:
		await get_tree().create_timer(0.15 * (1.0 / countdown.time_left)).timeout
	elif countdown.is_stopped():
		await get_tree().create_timer(0.15).timeout
	else:
		await get_tree().create_timer(0.15).timeout
	bobbing()

func _process(delta: float) -> void:
	if dying:
		modulate.a -= 0.025
		if modulate.a <= 0:
			call_deferred('queue_free')
	if chasing:
		var orientation = position.direction_to(get_global_mouse_position())
		targetPosition = originalPosition + (orientation * 5)
		global_position = global_position.lerp(targetPosition, 0.1)
	else:
		global_position = global_position.lerp(originalPosition, 0.1)
	
	var dist = global_position.distance_to(get_global_mouse_position())
	if dist <= 40:
		sprite.speed_scale = 2 + ((40-dist) * 0.1)
	else:
		sprite.speed_scale = 1

func _on_detection_range_mouse_entered() -> void:
	countdown.start()

func _on_detection_range_mouse_exited() -> void:
	countdown.start()
	countdown.stop()

func _on_threshold_timeout() -> void:
	if !dying:
		collected()

func collected():
	player.collectSoul(soulValue)
	flameParticles.emitting = true
	dying = true

func _on_attraction_zone_mouse_entered() -> void:
	chasing = true

func _on_attraction_zone_mouse_exited() -> void:
	chasing = false
