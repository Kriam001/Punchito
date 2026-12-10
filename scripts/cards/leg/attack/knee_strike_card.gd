extends Card
class_name KneeStrikeCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Knee strike"
	effect_text = "Kicks {hits} times.\nChain (LEG): +2 kicks."
	bonus_slot_effect = "Slot bonus: +1 kick."
	damage = 3
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 1
	if previous_was_type(Types.CardSlotType.LEG):
		hits += 2
	await kick_animation.play(_player, _enemy, {"damage": hits})
