extends Chip
class_name ProcessingUnitChip

func _init() -> void:
	chip_name = "Processing Unit"
	rarity = Card.Rarity.UNCOMMON
	description = "Draw 1 extra card each turn."
	color = Color(0.3, 0.9, 0.55, 1.0)

func on_equipped(player: Player) -> void:
	player.extra_draw_cards += 1

func on_removed(player: Player) -> void:
	player.extra_draw_cards -= 1
