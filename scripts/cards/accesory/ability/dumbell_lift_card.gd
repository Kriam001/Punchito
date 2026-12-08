extends Card
class_name DumbellLiftCard

func _init():
	card_name = "Dumbell lift"
	effect_text = "Grants 2 Strength."
	bonus_slot_effect = "Slot bonus: +1 Strength."
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.RARE


func card_special_effect(_player: Player, _enemy: Enemy):
	var amount := 2
	if has_bonus():
		amount += 1
	await _player.add_strength(amount)
