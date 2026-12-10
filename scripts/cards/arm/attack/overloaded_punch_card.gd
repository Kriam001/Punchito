extends Card
class_name OverloadedPunchCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Overloaded punch"
	effect_text = "Punches {hits} times. \nBurn x3."
	bonus_slot_effect = "Slot bonus: +2 damage."
	damage = 8
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	var actual_damage: int = damage + (2 if has_bonus() else 0) + get_strength_bonus(_player)
	var params: Dictionary = {
		"damage": actual_damage,
	}
	await punch_animation.play(_player, _enemy, params)

	if current_slot:
		await current_slot.apply_burn(3)
