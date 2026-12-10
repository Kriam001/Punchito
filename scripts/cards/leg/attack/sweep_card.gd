extends Card
class_name SweepCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Sweep"
	effect_text = "Break.\nKicks {hits} times."
	bonus_slot_effect = "Slot bonus: +2 kicks."
	damage = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	_enemy.break_shield()
	var hits: int = damage + get_strength_bonus(_player) + (2 if has_bonus() else 0)
	await kick_animation.play(_player, _enemy, {"damage": hits})
