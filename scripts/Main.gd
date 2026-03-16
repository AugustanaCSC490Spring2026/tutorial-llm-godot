extends Node3D

var ray_origin = Vector3()
var ray_target = Vector3()

func _physics_process(_delta):

	var mouse_position = get_viewport().get_mouse_position()

	var camera = $CameraPivot/Camera3D

	ray_origin = camera.project_ray_origin(mouse_position)
	ray_target = ray_origin + camera.project_ray_normal(mouse_position) * 2000

	var space_state = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_target)
	var intersection = space_state.intersect_ray(query)

	if not intersection.is_empty():
		var pos = intersection.position
		var look_at_me = Vector3(pos.x, $Player.global_position.y, pos.z)
		$Player.look_at(look_at_me, Vector3.UP)
