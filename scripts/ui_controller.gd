extends CanvasLayer

@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var health_label: Label = $HealthBar/HealthLabel
@onready var stamina_label: Label = $StaminaBar/StaminaLabel
@onready var pickup_notification: Label = $PickupNotification

var player: Node3D = null

func _ready():
	# Find player in scene
	await get_tree().process_frame
	player = get_tree().current_scene.find_child("Player", true, false)
	
	if player:
		# Connect to player signals
		if player.has_signal("health_changed"):
			player.health_changed.connect(_on_player_health_changed)
		if player.has_signal("stamina_changed"):
			player.stamina_changed.connect(_on_player_stamina_changed)
		
		# Initial update
		_on_player_health_changed(player.health, player.max_health)
		_on_player_stamina_changed(player.stamina, player.max_stamina)

func _on_player_health_changed(new_health: float, max_health: float):
	update_health(new_health, max_health)

func _on_player_stamina_changed(new_stamina: float, max_stamina: float):
	update_stamina(new_stamina, max_stamina)

func _process(_delta):
	pass  # No longer needed - using signals instead

func update_health(current: float, max_val: float = 100.0):
	if health_bar:
		health_bar.max_value = max_val
		health_bar.value = current
	if health_label:
		health_label.text = "❤️  %.0f / %.0f" % [current, max_val]

func update_stamina(current: float, max_val: float = 100.0):
	if stamina_bar:
		stamina_bar.max_value = max_val
		stamina_bar.value = current
	if stamina_label:
		stamina_label.text = "⚡  %.0f / %.0f" % [current, max_val]

func show_pickup_message(item_name: String, rarity: String):
	if pickup_notification:
		var color = _get_rarity_color(rarity)
		pickup_notification.text = "[color=%s]+ %s (%s)[/color]" % [color, item_name, rarity]
		pickup_notification.visible = true
		
		# Fade out after 2 seconds
		await get_tree().create_timer(2.0).timeout
		pickup_notification.visible = false

func _get_rarity_color(rarity: String) -> String:
	match rarity:
		"Common": return "#FFFFFF"
		"Uncommon": return "#00FF00"
		"Rare": return "#0080FF"
		"Epic": return "#BF00FF"
		"Legendary": return "#FFA500"
		_: return "#FFFFFF"
