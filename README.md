# Pirate RPG

A 3D action RPG built in Godot 4.3 with pirate-themed combat and loot.

## Controls

| Action | Key |
|--------|-----|
| Move | W A S D |
| Sprint | Shift |
| Attack | Left Click |
| Dodge | Space |

## Features

- **Real-time combat** with light/heavy attacks, dodge rolls, and parries
- **Equipment system** - weapons, armor, and accessories that modify stats
- **Loot drops** - enemies drop items with rarity tiers (Common → Legendary)
- **No traditional leveling** - power progression through gear only

## Project Structure

```
pirate-rpg/
├── scenes/           # Player, enemies, loot, main scene
├── scripts/          # GDScript controllers
├── resources/items/  # Item definitions and templates
├── assets/           # Models, textures, audio (add your own)
└── addons/           # Third-party plugins
```

## Next Steps

1. **Add 3D models** - Replace placeholder capsules with pirate ships/characters
2. **Import animations** - Attack, dodge, hurt, death animations
3. **Create enemy types** - Skeleton pirates, sea monsters, rival captains
4. **Build levels** - Islands, ships, treasure caves
5. **Add audio** - Sword clashes, ocean waves, pirate shanties

## Asset Sources

- **Kenney.nl** - Free CC0 pirate pack available
- **OpenGameArt.org** - Community 3D assets
- **Sketchfab** - High-quality models (check licenses)
- **Itch.io** - Affordable asset packs

## Running

Open project in Godot 4.3+ and press F5.

```bash
~/bin/godot --path ~/Projects/godot/pirate-rpg
```
