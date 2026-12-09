extends CardChip
class_name RamChip

func _init() -> void:
	chip_name = "RAM Chip"
	description = "Plug into a card: the card gains Buffer."
	card_text = "Buffer."
	color = Color(0.35, 0.75, 1.0, 1.0)
	rarity = Card.Rarity.UNCOMMON


func can_apply_to(card: Card) -> bool:
	return not card.is_buffered


func apply_to_card(card: Card) -> void:
	card.is_buffered = true
