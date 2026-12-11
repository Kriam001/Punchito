extends Card
class_name KneeStrikeCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Knee strike"
	effect_text = "Kicks {hits} times.\nChain {LEG}: +2 kicks."
	bonus_slot_effect = "Slot bonus: +1 kick."
	slot_bonus_values = {"hits": 1}
	damage = 3
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	return [extra("hits", 2, chained_after(Types.CardSlotType.LEG), "Chain")]
