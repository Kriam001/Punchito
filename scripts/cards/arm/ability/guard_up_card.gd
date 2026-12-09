extends Card
class_name GuardUpCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Guard up"
	effect_text = "Grants 4 shield.\nFinisher: +2 shield."
	bonus_slot_effect = "Slot bonus: +2 shield."
	shield = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield
	if has_bonus():
		amount += 2
	if is_finisher:
		amount += 2
	await shield_animation.play(_player, amount)
