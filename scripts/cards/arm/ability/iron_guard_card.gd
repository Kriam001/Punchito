extends Card
class_name IronGuardCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Iron guard"
	effect_text = "Grants 6 shield.\nBuffer."
	bonus_slot_effect = "Slot bonus: +2 shield."
	shield = 6
	is_buffered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.DEFENSE
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield
	if has_bonus():
		amount += 2
	await shield_animation.play(_player, amount)
