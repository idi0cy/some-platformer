extends Node2D

@onready var normalEnemy = load("res://scenes/entities/enemies/genericEnemy.tscn")
@onready var player = load("res://scenes/entities/player.tscn")

func _ready() -> void:
	
	var theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(831, 557)
