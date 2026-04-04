extends SlotChip
class_name DefensiveChip

const SHIELD_PER_EXECUTION: int = 5

func _init() -> void:
	chip_name = "Defensive Chip"
	description = "Each time a card executes in this slot, gain %d shield." % SHIELD_PER_EXECUTION
	color = Color(0.3, 0.8, 1.0, 1.0) # Cyan, matching the Shield keyword color


func on_card_executed(_slot: Slot, _card: Card) -> void:
	var scene_root: Node = _slot.get_parent().get_parent()
	var player: Player = scene_root.get_node("Player")
	await _slot.pulse_chip_port()
	await ShieldAnimation.new().play(player, SHIELD_PER_EXECUTION)
