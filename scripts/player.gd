extends CharacterBody3D

var speed = 8

# --- Health ---
@export var max_health: int = 100
@export var knockback_force: float = 8.0
@export var invincibility_duration: float = 1.5

var health: int = 100
var is_invincible: bool = false
var is_dead: bool = false

func _ready():
	add_to_group("player")

func _physics_process(delta):
	if is_dead:
		return

	velocity = Vector3()
	if Input.is_action_pressed("ui_right"):
		velocity.z -= 1
	if Input.is_action_pressed("ui_left"):
		velocity.z += 1
	if Input.is_action_pressed("ui_up"):
		velocity.x -= 1
	if Input.is_action_pressed("ui_down"):
		velocity.x += 1
	velocity = velocity.normalized() * speed
	move_and_slide()

func take_damage(amount: int, enemy_position: Vector3):
	if is_invincible or is_dead:
		return

	health -= amount
	health = max(health, 0)
	print("Player health: ", health)

	# Knockback
	var knockback_dir = (global_position - enemy_position).normalized()
	knockback_dir.y = 0
	velocity += knockback_dir * knockback_force
	move_and_slide()

	if health <= 0:
		die()
		return

	# Invincibility frames
	is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false

func die():
	is_dead = true
	GameManager.show_death_screen()
