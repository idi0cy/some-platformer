extends Node2D

@onready var normalEnemy = load("res://scenes/entities/enemies/genericEnemy.tscn")
@onready var player = get_node('Player')


func _ready() -> void:
	var theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(831, 557)
	
	player.createRespawnPoint(Vector2(171, 502))
