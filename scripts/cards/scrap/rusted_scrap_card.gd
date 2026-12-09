extends Card
class_name RustedScrapCard

# Scrap card: enemies slip it into the player's deck or discard pile during a
# combat (Deck.add_card_to_combat). It can't be played: it only clogs the hand.
# Listed in CardManager.SCRAP_CARD_SCENES, never in ALL_CARD_SCENES, so it doesn't
# show up in rewards or the shop (the debug card list shows it).

func _init():
	card_name = "Rusted scrap"
	effect_text = "Unplayable."
	bonus_slot_effect = ""
	card_type = Types.CardSlotType.NOTHING
	card_subtype = Card.CardSubtype.SCRAP
	rarity = Card.Rarity.COMMON
	is_unplayable = true


func card_special_effect(_player: Player, _enemy: Enemy) -> void:
	await get_tree().process_frame
