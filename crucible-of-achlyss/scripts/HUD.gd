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
	## this calculation is so far incredibly wrong
	#print(player.health)
	#print(hardDamageBlock.size.x)
	var targetHealth = (player.health) + (hardDamageBlock.size.x / 2.56)
	#print(targetHealth)
	if (healthBar.value >= targetHealth + 1):
		healthBar.value = targetHealth
		healthBarBacking.modulate = Color(1, 1, 1)
	elif (healthBar.value <= targetHealth -1):
		healthBar.value += 1
	else:
		healthBar.value = targetHealth
	
	if (healthBarBacking.value >= targetHealth + 1):
		healthBarBacking.value -= 1
	elif (healthBarBacking.value <= targetHealth - 1):
		healthBarBacking.value = targetHealth
	else:
		healthBarBacking.value = targetHealth
	
	if player.health <= player.healthRoof:
		healthLabel.text = str(int(player.health))
	else:
		healthLabel.text = "100" + " + [color=magenta]" + str(int(player.health - player.healthRoof)) + "[/color]"
	
	hardDamageBlock.size.x = floor((1 - (player.healthRoof * 0.01)) * 256)
	
	#print(str(player.healthRoof) + " | " + str(hardDamageBlock.size.x))

func healthbarSoulFlash():
	healthBarBacking.modulate = Color(1.0, 0.573, 1.0, 1.0)
