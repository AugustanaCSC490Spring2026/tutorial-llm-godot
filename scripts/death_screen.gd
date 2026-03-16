extends Control

func _ready():
	$ContinueButton.pressed.connect(_on_continue)
	$ExitButton.pressed.connect(_on_exit)
	$YouDiedLabel.text = "You Died"

func _on_continue():
	get_tree().paused = false
	visible = false
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.health = player.max_health
		player.is_dead = false
		player.global_position = Vector3(0, 2, 0)

func _on_exit():
	get_tree().quit()
