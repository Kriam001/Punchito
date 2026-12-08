extends SlotChip
class_name RecallChip

func _init() -> void:
	chip_name = "Recall Chip"
	rarity = Card.Rarity.UNCOMMON
	description = "The card executed in this slot returns to hand Buffered instead of going to the discard pile."
	color = Color(0.4, 0.9, 0.5, 1.0)  # Green, matching the Buffer keyword color


func on_card_executed(slot: Slot, card: Card) -> void:
	await slot.get_tree().process_frame
	card.is_recalled = true
