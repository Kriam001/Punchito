extends Card
class_name TornadoKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Tornado kick"
	effect_text = "Kicks {hits} times.\nFinisher: +3 kicks for each card in the sequence."
	bonus_slot_effect = "Slot bonus: +2 kicks."
	damage = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player) + (2 if has_bonus() else 0)
	if is_finisher:
		hits += 3 * count_sequence_cards()
	await kick_animation.play(_player, _enemy, {"damage": hits})
