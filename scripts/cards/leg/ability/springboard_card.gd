extends Card
class_name SpringboardCard

func _init():
	card_name = "Springboard"
	effect_text = "Momentum 1.\nOpener: Momentum 3 instead."
	bonus_slot_effect = "Slot bonus: +1 Momentum."
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = (3 if is_opener else 1) + (1 if has_bonus() else 0)
	_player.add_status(MomentumStatus.new(amount))
	await get_tree().create_timer(AnimationConfig.t(0.3)).timeout
