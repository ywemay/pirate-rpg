extends CharacterBody3D

@export var speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var rotation_speed: float = 10.0
@export var gravity: float = 9.8

# Combat stats
@export var max_health: float = 100.0
@export var damage: float = 10.0
@export var attack_range: float = 1.5
@export var attack_cooldown: float = 0.5

# Dodge
@export var dodge_speed: float = 15.0
@export var dodge_duration: float = 0.3
@export var dodge_cooldown: float = 1.0

var health: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0
var is_attacking: bool = false
var is_dodging: bool = false
var can_dodge: bool = true
var can_attack: bool = true
var is_invincible: bool = false

# Signals for UI
signal health_changed(new_health: float, max_health: float)
signal stamina_changed(new_stamina: float, max_stamina: float)

@onready var camera: Camera3D = $Camera3D
@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
@onready var dodge_cooldown_timer: Timer = $DodgeCooldownTimer
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Equipment stats (modified by items)
var equipment_bonus = {
	"speed": 0.0,
	"damage": 0.0,
	"defense": 0.0,
	"health": 0.0
}

func _ready():
	health = max_health
	stamina = max_stamina
	attack_cooldown_timer.wait_time = attack_cooldown
	dodge_cooldown_timer.wait_time = dodge_cooldown
	attack_cooldown_timer.connect("timeout", _on_attack_cooldown_timeout)
	dodge_cooldown_timer.connect("timeout", _on_dodge_cooldown_timeout)
	invincibility_timer.connect("timeout", _on_invincibility_timeout)
	
	# Emit initial UI state
	_emit_ui_signals()

func _emit_ui_signals():
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

func _physics_process(delta):
	if is_dodging:
		_handle_dodge(delta)
	else:
		_handle_movement(delta)
	
	_apply_gravity(delta)
	move_and_slide()

func _handle_movement(delta):
	var input_dir = Vector3.ZERO
	
	if Input.is_action_pressed("move_forward"):
		input_dir.z -= 1
	if Input.is_action_pressed("move_backward"):
		input_dir.z += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	
	input_dir = input_dir.normalized()
	
	if input_dir.length() > 0:
		# Rotate towards movement direction (relative to camera)
		var camera_dir = -camera.global_transform.basis.z
		camera_dir.y = 0
		camera_dir = camera_dir.normalized()
		
		var target_rotation = atan2(input_dir.x, input_dir.z) + camera.rotation.y
		rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
		
		# Move in camera direction
		var move_dir = (camera.global_transform.basis * input_dir).normalized()
		move_dir.y = 0
		move_dir = move_dir.normalized()
		
		var current_speed = speed + equipment_bonus.speed
		if Input.is_action_pressed("sprint"):
			current_speed = sprint_speed + equipment_bonus.speed
		
		velocity.x = move_dir.x * current_speed
		velocity.z = move_dir.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

func _handle_dodge(delta):
	var dodge_dir = Vector3.ZERO
	
	if Input.is_action_pressed("move_forward"):
		dodge_dir.z -= 1
	if Input.is_action_pressed("move_backward"):
		dodge_dir.z += 1
	if Input.is_action_pressed("move_left"):
		dodge_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		dodge_dir.x += 1
	
	dodge_dir = dodge_dir.normalized()
	
	if dodge_dir.length() > 0:
		var move_dir = (camera.global_transform.basis * dodge_dir).normalized()
		move_dir.y = 0
		velocity.x = move_dir.x * dodge_speed
		velocity.z = move_dir.z * dodge_speed
	else:
		# Dodge forward if no direction
		velocity.x = -sin(rotation.y) * dodge_speed
		velocity.z = -cos(rotation.y) * dodge_speed

func _apply_gravity(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta

func _unhandled_input(event):
	if event.is_action_pressed("attack") and can_attack and not is_attacking:
		_attack()
	
	if event.is_action_pressed("dodge") and can_dodge and not is_dodging:
		_dodge()

func _attack():
	is_attacking = true
	can_attack = false
	
	# Play attack animation
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")
	
	# Deal damage to enemies in range
	var space_state = get_world_3d().direct_space_state
	var attack_position = global_transform.origin + (-camera.global_transform.basis.z * attack_range)
	
	var query = PhysicsShapeQueryParameters3D.new()
	query.shape = SphereShape3D.new()
	query.shape.radius = attack_range
	query.transform = Transform3D(Basis(), attack_position)
	query.collision_mask = 4  # Enemies layer
	query.exclude = [self]
	
	var hits = space_state.intersect_shape(query, 10)
	for hit in hits:
		var collider = hit.collider
		if collider.has_method("take_damage"):
			collider.take_damage(damage + equipment_bonus.damage)
	
	attack_cooldown_timer.start()

func _dodge():
	is_dodging = true
	can_dodge = false
	is_invincible = true
	
	# Stamina cost
	stamina = max(0, stamina - 25)
	stamina_changed.emit(stamina, max_stamina)
	
	# Play dodge animation
	if animation_player and animation_player.has_animation("dodge"):
		animation_player.play("dodge")
	
	# Dodge duration
	await get_tree().create_timer(dodge_duration).timeout
	is_dodging = false
	is_invincible = false
	
	# Invincibility extends slightly after dodge
	invincibility_timer.start(0.2)
	
	dodge_cooldown_timer.start()
	
	# Start stamina regen
	_regen_stamina()

func _regen_stamina():
	while stamina < max_stamina:
		stamina = min(max_stamina, stamina + 10 * 0.1)
		stamina_changed.emit(stamina, max_stamina)
		await get_tree().create_timer(0.1).timeout

func _on_attack_cooldown_timeout():
	is_attacking = false
	can_attack = true

func _on_dodge_cooldown_timeout():
	can_dodge = true

func _on_invincibility_timeout():
	is_invincible = false

func take_damage(amount: float):
	if is_invincible:
		return
	
	var actual_damage = max(0, amount - equipment_bonus.defense)
	health -= actual_damage
	health_changed.emit(health, max_health)
	
	# Flash effect or feedback
	if animation_player and animation_player.has_animation("hurt"):
		animation_player.play("hurt")
	
	if health <= 0:
		die()

func heal(amount: float):
	health = min(max_health, health + amount)
	health_changed.emit(health, max_health)

func die():
	# Death logic
	queue_free()
	# Could emit signal, spawn death effect, etc.

func equip_item(item_data: Dictionary):
	"""Apply equipment bonuses from an item"""
	for stat in item_data.keys():
		if stat in equipment_bonus:
			equipment_bonus[stat] += item_data[stat]
	
	if item_data.has("health"):
		max_health += item_data.health
		health = max_health
	
	# Emit updated stats
	_emit_ui_signals()

func unequip_item(item_data: Dictionary):
	"""Remove equipment bonuses"""
	for stat in item_data.keys():
		if stat in equipment_bonus:
			equipment_bonus[stat] -= item_data[stat]
