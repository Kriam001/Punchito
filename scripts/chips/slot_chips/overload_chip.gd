extends SlotChip
class_name OverloadChip

const BURN_PER_USE: int = 1

func _init() -> void:
	chip_name = "Overload Chip"
	rarity = Card.Rarity.RARE
	description = "Cards executed in this slot trigger an additional time. Afterwards, this slot gains Burn x%d." % BURN_PER_USE
	color = Color(1.0, 0.6, 0.15, 1.0)  # Overheated orange
	extra_executions = 1


func on_slot_finished(slot: Slot, _card: Card) -> void:
	# The slot overheats after the double run.
	await slot.pulse_chip_port()
	await slot.apply_burn(BURN_PER_USE)
