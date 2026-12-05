extends CanvasLayer

@onready var player = get_node('../Player')

func _ready() -> void:
	print(player)



func _process(delta: float) -> void:
	pass
