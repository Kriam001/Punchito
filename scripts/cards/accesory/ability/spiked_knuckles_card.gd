extends Card
class_name SpikedKnucklesCard

func _init():
	card_name = "Spiked knuckles"
	effect_text = "Thorns {thorns} for the rest of the combat.\nPurge."
	bonus_slot_effect = "Slot bonus: +1 Thorns."
	base_values = {"thorns": 2}
	slot_bonus_values = {"thorns": 1}
	purge = true
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(ThornsStatus.new(get_value("thorns")))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
