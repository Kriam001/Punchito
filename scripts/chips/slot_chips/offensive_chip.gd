extends SlotChip
class_name OffensiveChip

const DAMAGE_BONUS: int = 3

func _init() -> void:
	chip_name = "Offensive Chip"
	description = "Attacks executed in this slot deal +%d damage." % DAMAGE_BONUS
	color = Color(0.95, 0.3, 0.2, 1.0)  # Red-orange


# +3 hits for attack cards placed in this slot (shown on the card, see Card.get_value).
func get_card_value_bonus(card: Card, stat: String) -> int:
	if stat == "hits" and card.card_subtype == Card.CardSubtype.ATTACK:
		return DAMAGE_BONUS
	return 0
