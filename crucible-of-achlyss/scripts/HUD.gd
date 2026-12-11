extends CanvasLayer

@onready var healthBar = get_node('healthBar')
@onready var healthLabel = get_node('healthLabel')
@onready var healthBarBacking = get_node('healthBarBacking')
@onready var hardDamageBlock = get_node('healthBar/hardDamageIndicator')

@onready var player = get_node('../Player')

func _ready() -> void:
	show()

func _process(_delta: float) -> void:
	manageHealthBar()

func manageHealthBar():
	if (healthBar.value >= player.health + 1):
		healthBar.value = player.health
		healthBarBacking.modulate = Color(1, 1, 1)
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
	
	if player.health <= 100:
		healthLabel.text = str(int(player.health))
	else:
		healthLabel.text = "100" + " + [color=magenta]" + str(int(player.health - 100)) + "[/color]"

func healthbarSoulFlash():
	healthBarBacking.modulate = Color(1.0, 0.573, 1.0, 1.0)
