extends Node

# Sample pirate-themed items for the game

func create_rusty_cutlass() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Rusty Cutlass"
	item.description = "A worn blade, but better than nothing."
	item.item_type = "Weapon"
	item.rarity = "Common"
	item.damage_bonus = 5.0
	return item

func create_pirate_cutlass() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Pirate Cutlass"
	item.description = "A reliable blade for any buccaneer."
	item.item_type = "Weapon"
	item.rarity = "Uncommon"
	item.damage_bonus = 12.0
	item.speed_bonus = 1.0
	return item

func create_cursed_blade() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Cursed Blade"
	item.description = "Drains life from enemies. The sea claims all debts."
	item.item_type = "Weapon"
	item.rarity = "Legendary"
	item.damage_bonus = 25.0
	item.special_effect = "lifesteal"
	item.special_value = 0.3  # 30% lifesteal
	return item

func create_leather_vest() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Leather Vest"
	item.description = "Basic protection against blades."
	item.item_type = "Armor"
	item.rarity = "Common"
	item.defense_bonus = 3.0
	item.health_bonus = 10.0
	return item

func create_captains_coat() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Captain's Coat"
	item.description = "Commands respect on any deck."
	item.item_type = "Armor"
	item.rarity = "Rare"
	item.defense_bonus = 12.0
	item.health_bonus = 30.0
	item.luck_bonus = 2.0
	return item

func create_golden_amulet() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Golden Amulet"
	item.description = "Treasure from a sunken galleon."
	item.item_type = "Accessory"
	item.rarity = "Epic"
	item.luck_bonus = 5.0
	item.speed_bonus = 2.0
	return item

func create_sea_gods_charm() -> ItemResource:
	var item = ItemResource.new()
	item.item_name = "Sea God's Charm"
	item.description = "Blessed by the depths themselves."
	item.item_type = "Accessory"
	item.rarity = "Legendary"
	item.health_bonus = 50.0
	item.defense_bonus = 8.0
	item.special_effect = "water_resistance"
	item.special_value = 0.5
	return item
