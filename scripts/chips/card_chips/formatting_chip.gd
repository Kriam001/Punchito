extends CardChip
class_name FormattingChip

func _init() -> void:
	chip_name = "Formatting Chip"
	description = "Plug into a card: the card gains Purge."
	card_text = "Purge."
	color = Color(0.9, 0.5, 0.1, 1.0)
	rarity = Card.Rarity.COMMON


func can_apply_to(card: Card) -> bool:
	return not card.purge


func apply_to_card(card: Card) -> void:
	card.purge = true
