extends Node3D

@export var speed = 70
@export var damage = 20
const KILL_TIME = 2
var timer = 0

func _physics_process(delta):
	var direction = -global_transform.basis.z
	global_position += direction * speed * delta
	timer += delta
	if timer > KILL_TIME:
		queue_free()

func _on_area_3d_body_entered(body: Node3D):
	print("Hit: ", body.name)
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
