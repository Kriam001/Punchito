extends CardChip
class_name BoosterChip

func _init() -> void:
	chip_name = "Booster Chip"
	description = "Plug into a card: the card gains Empowered."
	card_text = "Empowered."
	color = Color(1.0, 0.3, 0.3, 1.0)
	rarity = Card.Rarity.MYTHIC


func can_apply_to(card: Card) -> bool:
	return not card.is_empowered


func apply_to_card(card: Card) -> void:
	card.is_empowered = true
