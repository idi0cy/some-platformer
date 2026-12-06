extends Node2D

@onready var sprite = get_node('soulFire')
@onready var countdown = get_node('threshold')
@onready var player = get_node('/root').get_children()[0].get_children()[0]

var soulValue = 25

func _ready() -> void:
	sprite.play()
	bobbing()

func initiate(value):
	soulValue = value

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
	pass

func _on_detection_range_mouse_entered() -> void:
	countdown.start()

func _on_detection_range_mouse_exited() -> void:
	countdown.start()
	countdown.stop()

func _on_threshold_timeout() -> void:
	collected()

func collected():
	player.collectSoul(soulValue)
	modulate.a -= 0.5
