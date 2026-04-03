extends SlotChip
class_name EfficiencyChip

func _init() -> void:
	chip_name = "Efficiency Chip"
	description = "At the start of each turn, this slot gains Empowered."
	color = Color(0.6, 0.3, 1.0, 1.0) # Purple, matching the Empowered keyword color


func on_turn_start(slot: Slot) -> void:
	if not slot.has_upgrade(Types.SlotUpgrade.POWERED):
		slot.upgrades.append(Types.SlotUpgrade.POWERED)
		slot.update_upgrades_display()
