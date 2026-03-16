extends CanvasLayer

@onready var health_bar = $HealthBar
@onready var death_screen = $UIRoot/DeathScreen
@onready var kill_label = $KillCountLabel

func _ready():
	death_screen.visible = false
	death_screen.add_to_group("death_screen")
	health_bar.max_value = 100
	health_bar.value = 100

func _process(_delta):
	kill_label.text = "Kills: " + str(GameManager.kill_count)
	var player = get_tree().get_first_node_in_group("player")
	if player:
		health_bar.value = player.health
