extends Card
class_name LowKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Low kick"
	effect_text = "Kicks {hits} times.\nWeakens the enemy for 2 turns."
	bonus_slot_effect = "Slot bonus: Weakened lasts 1 more turn."
	damage = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	await kick_animation.play(_player, _enemy, {"damage": hits})
	_enemy.add_status(WeakenedStatus.new(2 + (1 if has_bonus() else 0)))
