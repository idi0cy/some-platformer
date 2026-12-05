extends Node2D

@onready var sprite = get_node('soulFire')

func _ready() -> void:
	sprite.play()

func bobbing():
	pass

func _process(delta: float) -> void:
	pass
