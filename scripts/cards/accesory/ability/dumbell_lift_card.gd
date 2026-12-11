extends Card
class_name DumbellLiftCard

func _init():
	card_name = "Dumbell lift"
	effect_text = "Grants {strength} Strength."
	bonus_slot_effect = "Slot bonus: +1 Strength."
	base_values = {"strength": 2}
	slot_bonus_values = {"strength": 1}
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.RARE


func card_special_effect(_player: Player, _enemy: Enemy):
	await _player.add_strength(get_value("strength"))
