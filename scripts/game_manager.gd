extends Node

var kill_count: int = 0

func add_kill():
	kill_count += 1

func show_death_screen():
	get_tree().paused = true
	var death_screen = get_tree().get_first_node_in_group("death_screen")
	if death_screen:
		death_screen.visible = true
