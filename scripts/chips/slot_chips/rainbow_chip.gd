extends SlotChip
class_name RainbowChip

func _init() -> void:
	chip_name = "Rainbow Chip"
	rarity = Card.Rarity.UNCOMMON
	description = "Cards executed in this slot always trigger their Slot Bonus, regardless of their type."
	color = Color(0.95, 0.85, 0.2, 1.0)  # Golden yellow
	forces_slot_bonus = true
