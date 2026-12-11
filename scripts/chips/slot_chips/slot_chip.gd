extends Chip
class_name SlotChip

# Base class for chips that attach to a specific slot.
# Slot chip implementations go in this folder.

# When true, the slot bonus of any card executed here always triggers,
# regardless of whether the card type matches the slot type.
var forces_slot_bonus: bool = false
# When true, enemy debuffs (Disabled, Burn) aimed at this slot are blocked.
var blocks_debuffs: bool = false
# Extra times a card executed in this slot triggers (multiplies with Empowered).
var extra_executions: int = 0

# Flat amount this chip adds to a value of the card placed in its slot
# (Card.get_value: "hits", "shield"…). It shows on the card text while the card
# sits in the slot, and it is what the card uses when it executes.
func get_card_value_bonus(_card: Card, _stat: String) -> int:
	return 0

# Called when this chip is plugged into a slot.
func on_slot_equipped(_slot: Slot) -> void:
	pass

# Called when this chip is unplugged from a slot.
func on_slot_removed(_slot: Slot) -> void:
	pass

# Called at the start of each player turn for the slot this chip is in.
func on_turn_start(_slot: Slot) -> void:
	await _slot.get_tree().process_frame

# Called immediately before a card executes in this slot (before each repetition).
func on_before_card_executed(_slot: Slot, _card: Card) -> void:
	await _slot.get_tree().process_frame

# Called each time a card finishes executing in the slot this chip is in.
func on_card_executed(_slot: Slot, _card: Card) -> void:
	await _slot.get_tree().process_frame

# Called once after a card has finished all its executions in this slot.
func on_slot_finished(_slot: Slot, _card: Card) -> void:
	await _slot.get_tree().process_frame

# Called when an enemy debuff aimed at this slot is stopped (blocks_debuffs).
func block_debuff(_slot: Slot) -> void:
	await _slot.get_tree().process_frame
