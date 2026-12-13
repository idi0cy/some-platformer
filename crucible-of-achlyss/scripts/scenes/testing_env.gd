extends Node2D

@onready var normalEnemy = load("res://scenes/entities/enemies/genericEnemy.tscn")
@onready var player = load("res://scenes/entities/player.tscn")

func _ready() -> void:
	
	var theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(831, 557)
	
	theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(-796, 261)
	
	theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(1677, 318)
	
	theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(486, 190)
