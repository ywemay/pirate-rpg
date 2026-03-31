extends CharacterBody3D
class_name EnemyController

@export var max_health: float = 50.0
@export var damage: float = 8.0
@export var speed: float = 3.0
@export var detection_range: float = 10.0
@export var attack_range: float = 1.2
@export var attack_cooldown_time: float = 1.0

var health: float = 50.0
var is_alive: bool = true
var is_attacking: bool = false
var can_attack: bool = true
var player_detected: bool = false

@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var detection_area: Area3D = $DetectionArea

var target: Node3D = null

func _ready():
	health = max_health
	attack_cooldown_timer.wait_time = attack_cooldown_time
	attack_cooldown_timer.connect("timeout", _on_attack_cooldown_timeout)
	
	# Connect detection area signals
	if detection_area:
		detection_area.connect("body_entered", _on_detection_area_body_entered)
		detection_area.connect("body_exited", _on_detection_area_body_exited)

func _physics_process(delta):
	if not is_alive or not target:
		return
	
	var distance_to_target = global_transform.origin.distance_to(target.global_transform.origin)
	
	if distance_to_target <= attack_range:
		# In attack range
		_look_at_target()
		if can_attack and not is_attacking:
			_attack()
	else:
		# Chase player
		_move_towards_target(delta)

func _look_at_target():
	var look_pos = target.global_transform.origin
	look_pos.y = global_transform.origin.y
	look_at(look_pos)

func _move_towards_target(delta):
	var direction = (target.global_transform.origin - global_transform.origin).normalized()
	direction.y = 0
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	# Rotate towards target
	var target_rotation = atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, target_rotation, 5.0 * delta)

func _attack():
	is_attacking = true
	can_attack = false
	
	if animation_player and animation_player.has_animation("attack"):
		animation_player.play("attack")
	
	# Check if player is in range
	if target and target.has_method("take_damage"):
		var distance = global_transform.origin.distance_to(target.global_transform.origin)
		if distance <= attack_range:
			target.take_damage(damage)
	
	attack_cooldown_timer.start()

func _on_attack_cooldown_timeout():
	is_attacking = false
	can_attack = true

func _on_detection_area_body_entered(body):
	if body.is_in_group("player"):
		target = body
		player_detected = true

func _on_detection_area_body_exited(body):
	if body == target:
		target = null
		player_detected = false

func take_damage(amount: float):
	if not is_alive:
		return
	
	health -= amount
	
	if animation_player and animation_player.has_animation("hurt"):
		animation_player.play("hurt")
	
	if health <= 0:
		die()

func die():
	is_alive = false
	
	# Spawn loot
	_spawn_loot()
	
	# Death animation or effect
	if animation_player and animation_player.has_animation("death"):
		animation_player.play("death")
		await animation_player.animation_finished
	queue_free()
	else:
		queue_free()

func _spawn_loot():
	# Loot drop logic - random chance to drop an item
	var loot_table = get_loot_table()
	var roll = randf()
	var cumulative = 0.0
	
	for loot_entry in loot_table:
		cumulative += loot_entry.chance
		if roll <= cumulative:
			# Spawn the loot item
			_spawn_loot_item(loot_entry.item_resource)
			break

func get_loot_table() -> Array:
	# Define loot drops for this enemy
	# Each entry: {item_resource, chance}
	return [
		{"item_resource": null, "chance": 0.2},  # 20% chance of nothing
		{"item_resource": "res://resources/items/rusty_cutlass.tres", "chance": 0.3},
		{"item_resource": "res://resources/items/leather_vest.tres", "chance": 0.25},
		{"item_resource": "res://resources/items/pirate_cutlass.tres", "chance": 0.15},
		{"item_resource": "res://resources/items/captains_coat.tres", "chance": 0.08},
		{"item_resource": "res://resources/items/golden_amulet.tres", "chance": 0.02}
	]

func _spawn_loot_item(item_path: String):
	if item_path.is_empty():
		return
	
	# Load and instantiate loot
	var loot_scene = load("res://scenes/loot_drop.tscn")
	if loot_scene:
		var loot_instance = loot_scene.instantiate()
		get_tree().current_scene.add_child(loot_instance)
		loot_instance.global_transform.origin = global_transform.origin
		loot_instance.set_item(item_path)
