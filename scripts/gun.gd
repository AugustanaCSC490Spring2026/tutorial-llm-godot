extends Node3D 

@export var Bullet: PackedScene

@onready var rof_timer = $Timer
var can_shoot = true

@export var muzzle_speed = 100
@export var millis_between_shot = 500   # 0.5 seconds

func _ready():
	rof_timer.wait_time = millis_between_shot / 1000.0
	rof_timer.one_shot = true

func _process(_delta):
	if Input.is_action_pressed("Shoot"):
		shoot()

func shoot():
	if can_shoot:
		var new_bullet = Bullet.instantiate()
		new_bullet.global_transform = $Muzzle.global_transform
		new_bullet.speed = muzzle_speed
		get_tree().current_scene.add_child(new_bullet)

		can_shoot = false
		rof_timer.start()

func _on_timer_timeout():
	can_shoot = true
