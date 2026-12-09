extends Card
class_name EchoStepCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Echo step"
	effect_text = "Grants 3 shield.\nEcho."
	bonus_slot_effect = "Slot bonus: +1 shield."
	shield = 3
	is_echo = true
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield
	if has_bonus():
		amount += 1
	await shield_animation.play(_player, amount)
