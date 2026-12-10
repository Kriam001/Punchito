extends Card
class_name SpareBatteryCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Spare battery"
	effect_text = "Grants 4 shield.\nChain {ACCESSORY}: +4 shield."
	bonus_slot_effect = "Slot bonus: +2 shield."
	shield = 4
	card_type = Types.CardSlotType.ACCESORY
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var amount: int = shield
	if has_bonus():
		amount += 2
	if previous_was_type(Types.CardSlotType.ACCESORY):
		amount += 4
	await shield_animation.play(_player, amount)
