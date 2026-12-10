extends Card
class_name EchoKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Echo kick"
	effect_text = "Kicks {hits} times.\nEcho."
	bonus_slot_effect = "Slot bonus: +1 extra kicks."
	damage = 3
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON
	is_echo = true

func card_special_effect(_player: Player, _enemy: Enemy):
	var effective_damage: int = damage + get_strength_bonus(_player)
	if has_bonus():
		effective_damage += 1

	var params: Dictionary = {
		"damage": effective_damage,
	}
	await kick_animation.play(_player, _enemy, params)
