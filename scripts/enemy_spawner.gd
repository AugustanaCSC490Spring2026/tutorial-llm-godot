extends Node3D

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 20.0
@export var respawn_delay: float = 1.0
@export var min_spawn_distance_from_player: float = 8.0

var nav_map: RID
var respawn_timer: Timer
var player: Node3D

func _ready():
	if enemy_scene == null:
		push_error("Enemy scene is null! Assign it in the Inspector!")
		return

	# Find player
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		player = get_parent().get_node_or_null("Player")

	respawn_timer = Timer.new()
	respawn_timer.one_shot = true
	respawn_timer.wait_time = respawn_delay
	respawn_timer.timeout.connect(spawn_enemy)
	add_child(respawn_timer)

	nav_map = get_world_3d().get_navigation_map()
	while NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		await get_tree().physics_frame

	spawn_enemy()

func spawn_enemy():
	if enemy_scene == null:
		push_error("No enemy scene assigned!")
		return

	var enemy = enemy_scene.instantiate()
	get_parent().add_child(enemy)
	enemy.global_position = get_spawn_position()
	enemy.tree_exited.connect(_on_enemy_died)

func _on_enemy_died():
	respawn_timer.start()

func get_spawn_position() -> Vector3:
	for i in range(30):
		var random_x = randf_range(-spawn_radius, spawn_radius)
		var random_z = randf_range(-spawn_radius, spawn_radius)
		var desired = Vector3(random_x, global_position.y, random_z)

		var valid_point = NavigationServer3D.map_get_closest_point(nav_map, desired)
		var horizontal_dist = Vector2(valid_point.x - desired.x, valid_point.z - desired.z).length()

		if horizontal_dist < 1.0:
			# Check distance from player
			if player != null:
				var dist_from_player = Vector2(valid_point.x - player.global_position.x, valid_point.z - player.global_position.z).length()
				if dist_from_player < min_spawn_distance_from_player:
					continue  # Too close to player, try again

			return Vector3(valid_point.x, global_position.y + 1.0, valid_point.z)

	# Fallback
	return Vector3(global_position.x, global_position.y + 1.0, global_position.z)
