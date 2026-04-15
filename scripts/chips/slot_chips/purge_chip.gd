extends SlotChip
class_name PurgeChip

func _init() -> void:
	chip_name = "Purge Chip"
	description = "Cards executed in this slot are permanently removed from the deck (Purged)."
	color = Color(0.9, 0.5, 0.1, 1.0)


func on_before_card_executed(_slot: Slot, card: Card) -> void:
	card.combat_purge = true
