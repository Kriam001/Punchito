extends Card
class_name SpikedKnucklesCard

func _init():
	card_name = "Spiked knuckles"
	effect_text = "Thorns 2 for the rest of the combat.\nPurge."
	bonus_slot_effect = "Slot bonus: +1 Thorns."
	purge = true
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(ThornsStatus.new(2 + (1 if has_bonus() else 0)))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
