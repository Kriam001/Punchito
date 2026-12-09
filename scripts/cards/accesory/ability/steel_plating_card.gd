extends Card
class_name SteelPlatingCard

func _init():
	card_name = "Steel plating"
	effect_text = "Plating 2 for the rest of the combat.\nPurge."
	bonus_slot_effect = "Slot bonus: +1 Plating."
	purge = true
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(PlatingStatus.new(2 + (1 if has_bonus() else 0)))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
