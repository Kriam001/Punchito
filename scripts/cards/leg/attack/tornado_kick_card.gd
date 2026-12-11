extends Card
class_name TornadoKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Tornado kick"
	effect_text = "Kicks {hits} times.\nFinisher: +3 kicks for each card in the sequence."
	bonus_slot_effect = "Slot bonus: +2 kicks."
	slot_bonus_values = {"hits": 2}
	damage = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	return [extra("hits", 3 * count_sequence_cards(), in_finisher(), "Finisher")]
