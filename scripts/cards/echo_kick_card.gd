extends Card
class_name EchoKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Echo kick"
	effect_text = "Kicks 4 times.\nEmpowered."
	bonus_slot_effect = "Slot bonus: +2 extra kicks."
	damage = 4
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	is_empowered = true

func card_special_effect(_player: Player, _enemy: Enemy):
	var effective_damage := damage
	if has_bonus():
		effective_damage += 2

	var params: Dictionary = {
		"damage": effective_damage,
	}
	await kick_animation.play(_player, _enemy, params)
