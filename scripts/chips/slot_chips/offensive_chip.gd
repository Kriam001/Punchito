extends SlotChip
class_name OffensiveChip

const DAMAGE_BONUS: int = 3

func _init() -> void:
	chip_name = "Offensive Chip"
	description = "Attacks executed in this slot deal +%d damage." % DAMAGE_BONUS
	color = Color(0.95, 0.3, 0.2, 1.0)  # Red-orange


func on_before_card_executed(_slot: Slot, card: Card) -> void:
	await _slot.get_tree().process_frame
	card.damage += DAMAGE_BONUS


func on_card_executed(_slot: Slot, card: Card) -> void:
	await _slot.get_tree().process_frame
	card.damage -= DAMAGE_BONUS
