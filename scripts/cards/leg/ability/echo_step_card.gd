extends Card
class_name EchoStepCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Echo step"
	effect_text = "Grants {shield} shield.\nEcho."
	bonus_slot_effect = "Slot bonus: +1 shield."
	slot_bonus_values = {"shield": 1}
	shield = 3
	is_echo = true
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
