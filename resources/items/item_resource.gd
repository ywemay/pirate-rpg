extends Resource
class_name ItemResource

@export_group("Item Info")
@export var item_name: String = "Unnamed Item"
@export var description: String = ""
@export var icon: Texture2D
@export_enum("Weapon", "Armor", "Accessory", "Consumable") var item_type: String = "Weapon"
@export_enum("Common", "Uncommon", "Rare", "Epic", "Legendary") var rarity: String = "Common"

@export_group("Stats")
@export var speed_bonus: float = 0.0
@export var damage_bonus: float = 0.0
@export var defense_bonus: float = 0.0
@export var health_bonus: float = 0.0
@export var luck_bonus: float = 0.0

@export_group("Special Effects")
@export var special_effect: String = ""
@export var special_value: float = 0.0

func get_stat_dict() -> Dictionary:
	var stats = {}
	if speed_bonus != 0:
		stats["speed"] = speed_bonus
	if damage_bonus != 0:
		stats["damage"] = damage_bonus
	if defense_bonus != 0:
		stats["defense"] = defense_bonus
	if health_bonus != 0:
		stats["health"] = health_bonus
	return stats

func get_rarity_color() -> Color:
	match rarity:
		"Common":
			return Color.WHITE
		"Uncommon":
			return Color.GREEN
		"Rare":
			return Color.BLUE
		"Epic":
			return Color.PURPLE
		"Legendary":
			return Color.ORANGE
		_:
			return Color.WHITE
