extends Card
class_name OverclockCard

func _init():
	card_name = "Overclock"
	effect_text = "Empowers every slot after this one.\nShort-circuits you next turn."
	bonus_slot_effect = ""
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	for slot in get_following_slots():
		if slot.get_command_card() and not slot.has_upgrade(Types.SlotUpgrade.POWERED):
			await slot.add_upgrade(Types.SlotUpgrade.POWERED)
	_player.add_status(ShortCircuitStatus.new(), true)
