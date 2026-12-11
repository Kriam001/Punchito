extends Card
class_name SteelPlatingCard

func _init():
	card_name = "Steel plating"
	effect_text = "Plating {plating} for the rest of the combat.\nPurge."
	bonus_slot_effect = "Slot bonus: +1 Plating."
	base_values = {"plating": 2}
	slot_bonus_values = {"plating": 1}
	purge = true
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.POWER
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	_player.add_status(PlatingStatus.new(get_value("plating")))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
