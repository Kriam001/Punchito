extends Card
class_name LowKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Low kick"
	effect_text = "Kicks {hits} times.\nWeakens the enemy for {turns} turns."
	bonus_slot_effect = "Slot bonus: Weakened lasts 1 more turn."
	base_values = {"turns": 2}
	slot_bonus_values = {"turns": 1}
	damage = 2
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})
	_enemy.add_status(WeakenedStatus.new(get_value("turns")))
