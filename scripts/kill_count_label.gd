extends Label

func _process(_delta):
	text = "Kills: " + str(GameManager.kill_count)
