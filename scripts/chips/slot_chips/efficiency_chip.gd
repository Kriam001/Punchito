extends SlotChip
class_name EfficiencyChip

func _init() -> void:
	chip_name = "Efficiency Chip"
	rarity = Card.Rarity.RARE
	description = "At the start of each turn, this slot gains Empowered."
	color = Color(0.6, 0.3, 1.0, 1.0) # Purple, matching the Empowered keyword color


func on_turn_start(slot: Slot) -> void:
	await slot.get_tree().process_frame
	if slot.has_upgrade(Types.SlotUpgrade.POWERED):
		return
	await slot.pulse_chip_port()
	slot.upgrades.append(Types.SlotUpgrade.POWERED)
	AudioManager.play_sfx("empower")
	slot.update_upgrades_display()
	await slot.play_pulse_animation()
