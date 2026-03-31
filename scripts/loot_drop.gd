extends Area3D

var item_resource_path: String = ""
var item_resource: ItemResource = null
var despawn_time: float = 30.0

@onready var timer: Timer = $Timer
@onready var label: Label3D = $Label3D
@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready():
	timer.connect("timeout", _on_timer_timeout)
	timer.start(despawn_time)
	
	# Rotate animation
	create_tween().set_loops().tween_property(self, "rotation:y", rotation.y + TAU, 2.0)

func set_item(item_path: String):
	item_resource_path = item_path
	var loaded_item = load(item_path)
	if loaded_item:
		item_resource = loaded_item
		if label:
			label.text = item_resource.item_name
		
		# Color code by rarity
		if mesh:
			mesh.material_override = StandardMaterial3D.new()
			mesh.material_override.albedo_color = item_resource.get_rarity_color()

func _on_body_entered(body):
	if body.is_in_group("player") and body.has_method("equip_item"):
		if item_resource:
			# Apply item stats
			body.equip_item(item_resource.get_stat_dict())
			
			# Show pickup message in UI
			_show_pickup_notification()
			
			# Destroy loot
			queue_free()

func _show_pickup_notification():
	var ui = get_tree().current_scene.find_child("UI", true, false)
	if ui and ui.has_method("show_pickup_message"):
		ui.show_pickup_message(item_resource.item_name, item_resource.rarity)

func _on_timer_timeout():
	# Despawn loot after timer
	queue_free()
