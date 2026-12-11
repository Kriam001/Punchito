extends Card
class_name QuickStepCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Quick step"
	effect_text = "Grants {shield} shield.\nSplit-second."
	bonus_slot_effect = "Slot bonus: +2 shield."
	slot_bonus_values = {"shield": 2}
	shield = 3
	is_split_second = true
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))
