extends Card
class_name QuickStepCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Quick step"
	effect_text = "Grants 3 shield.\nSplit-second."
	bonus_slot_effect = "Slot bonus: +2 shield."
	shield = 3
	is_split_second = true
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.DEFENSE
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield
	if has_bonus():
		amount += 2
	await shield_animation.play(_player, amount)
