extends CanvasLayer

@onready var deck: Deck = $Deck
@onready var command_zone: CommandZone = $CommandZone
@onready var slot_manager: SlotManager = $SlotManager

func _on_button_pressed() -> void:
	deck.draw_card()


func _on_shuffle_deck_button_pressed() -> void:
	deck.shuffle_deck()


func _on_add_slot_button_pressed() -> void:
	var slot = slot_manager.create_slot()
	command_zone.add_slot_to_command_zone(slot)
