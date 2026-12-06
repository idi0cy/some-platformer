extends CanvasLayer

@onready var healthBar = get_node('healthBar')
@onready var healthLabel = get_node('healthLabel')
@onready var healthBarBacking = get_node('healthBarBacking')

@onready var player = get_node('../Player')

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	manageHealthBar()

func manageHealthBar():
	if (healthBar.value >= player.health + 1):
		healthBar.value = player.health
	elif (healthBar.value <= player.health -1):
		healthBar.value += 1
	else:
		healthBar.value = player.health
	
	if (healthBarBacking.value >= player.health + 1):
		healthBarBacking.value -= 1
	elif (healthBarBacking.value <= player.health - 1):
		healthBarBacking.value = player.health
	else:
		healthBarBacking.value = player.health
	
	if player.health > 100:
		healthLabel.modulate = Color(1.0, 0.314, 1.0, 1.0)
	else:
		healthLabel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	healthLabel.text = str(player.health)
