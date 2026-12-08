extends Chip
class_name ComboBreakerChip

func _init() -> void:
	chip_name = "Combo Breaker"
	rarity = Card.Rarity.RARE
	description = "Gain permanent +1 Strength each time you trigger an enemy weakness combo."
	color = Color(1.0, 0.4, 0.9, 1.0)


func on_weakness_combo_triggered(player: Player) -> void:
	GameState.permanent_strength += 1
	await player.add_strength(1)
