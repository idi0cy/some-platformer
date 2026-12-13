extends Node2D

@onready var normalEnemy = load("res://scenes/entities/enemies/genericEnemy.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
	var theEnemy = normalEnemy.instantiate()
	add_child(theEnemy)
	theEnemy.global_position = Vector2(831, 557)
