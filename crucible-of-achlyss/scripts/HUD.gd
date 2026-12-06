extends CanvasLayer

@onready var healthBar = get_node('healthBar')
@onready var healthLabel = get_node('healthLabel')

@onready var player = get_node('../Player')

func _ready() -> void:
	print(player)

func _process(delta: float) -> void:
	if (healthBar.value >= player.health + 1):
		healthBar.value -= 1
	elif (healthBar.value <= player.health -1):
		healthBar.value += 1
	else:
		healthBar.value = player.health
	#healthBar.value = healthBar.value + ((player.health - healthBar.value) * 0.2)
	healthLabel.text = str(player.health)
