extends CanvasLayer

@onready var deck: Deck = $Deck
@onready var command_zone: CommandZone = $CommandZone
@onready var slot_manager: SlotManager = $SlotManager

func _on_button_pressed() -> void:
	deck.draw_card()


func _on_shuffle_deck_button_pressed() -> void:
	deck.shuffle_deck()


func _on_reset_combat_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_add_slot_button_pressed() -> void:
	var random_type = randi_range(0, Types.CardSlotType.size() - 1)
	var slot = slot_manager.create_slot(random_type)
	#var slot = slot_manager.create_slot(Types.CardSlotType.ARM)
	command_zone.add_slot_to_command_zone(slot)
