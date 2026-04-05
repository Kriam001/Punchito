extends Chip
class_name SlotChip

# Base class for chips that attach to a specific slot.
# Slot chip implementations go in this folder.

# When true, the slot bonus of any card executed here always triggers,
# regardless of whether the card type matches the slot type.
var forces_slot_bonus: bool = false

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
