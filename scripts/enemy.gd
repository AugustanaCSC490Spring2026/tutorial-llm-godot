extends CharacterBody3D

# --- Movement parameters ---
@export var speed: float = 4.0
@export var chase_speed: float = 8.0
@export var roam_radius: float = 100.0
@export var detection_distance: float = 25.0

# --- Roam timing ---
@export var min_roam_time: float = 2.0
@export var max_roam_time: float = 5.0
@export var min_stop_time: float = 1.0
@export var max_stop_time: float = 3.0

# --- Player reference ---
@export var player: Node3D

# --- Health ---
@export var max_health: float = 100.0
var health: float = 100.0

# --- Attacking ---
@export var damage: int = 10
@export var attack_range: float = 1.5
@export var attack_cooldown: float = 1.0
var can_attack: bool = true

# --- Internal state ---
var nav_agent: NavigationAgent3D
var target_position: Vector3
var chasing: bool = false
var stopped: bool = false
var map_ready: bool = false

var roam_timer: float = 0.0
var stop_timer: float = 0.0
var roam_duration: float = 0.0
var stop_duration: float = 0.0

func _ready():
	nav_agent = $NavAgent

	if player == null:
		player = get_tree().get_first_node_in_group("player")
	if player == null:
		player = get_parent().get_node_or_null("Player")

	var nav_map = nav_agent.get_navigation_map()
	while NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		await get_tree().physics_frame

	map_ready = true
	_start_roaming()

func _start_roaming():
	if nav_agent == null or not map_ready:
		return
	stopped = false
	roam_timer = 0.0
	roam_duration = randf_range(min_roam_time, max_roam_time)
	pick_new_roam_point()

func _start_stopping():
	if nav_agent == null:
		return
	stopped = true
	stop_timer = 0.0
	stop_duration = randf_range(min_stop_time, max_stop_time)
	nav_agent.target_position = global_transform.origin

func _physics_process(delta):
	if nav_agent == null or not map_ready:
		return
	if chasing:
		try_attack_player()

	# --- Detection ---
	if player != null:
		var dist = global_transform.origin.distance_to(player.global_transform.origin)
		chasing = dist <= detection_distance
	else:
		chasing = false

	# --- Chase ---
	if chasing:
		stopped = false
		nav_agent.target_position = player.global_transform.origin

	# --- Roam timing (only when not chasing) ---
	if not chasing:
		if not stopped:
			roam_timer += delta
			if roam_timer >= roam_duration:
				_start_stopping()
		else:
			stop_timer += delta
			if stop_timer >= stop_duration:
				_start_roaming()

	# --- Movement ---
	if not nav_agent.is_navigation_finished():
		var next_point = nav_agent.get_next_path_position()
		var dir = (next_point - global_transform.origin)
		dir.y = 0
		if dir.length() > 0.1:
			dir = dir.normalized()
			velocity = dir * (chase_speed if chasing else speed)
			look_at(global_transform.origin + dir, Vector3.UP)
		else:
			velocity = Vector3.ZERO
	else:
		velocity = Vector3.ZERO
		if not chasing and not stopped:
			_start_roaming()

	move_and_slide()

func pick_new_roam_point():
	if nav_agent == null or not map_ready:
		return
	var random_offset = Vector3(
		randf_range(-roam_radius, roam_radius),
		0,
		randf_range(-roam_radius, roam_radius)
	)
	target_position = global_transform.origin + random_offset
	nav_agent.target_position = target_position
	
func take_damage(amount: float):
	health -= amount
	print("Enemy health: ", health)
	if health <= 0:
		die()

func die():
	print("Enemy died!")
	GameManager.add_kill()
	queue_free()

func try_attack_player():
	if player == null or not can_attack:
		return
	var dist = global_position.distance_to(player.global_position)
	if dist < attack_range:
		can_attack = false
		if player.has_method("take_damage"):
			player.take_damage(damage, global_position)
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true
