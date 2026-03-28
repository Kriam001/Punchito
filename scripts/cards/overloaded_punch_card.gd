extends Card
class_name OverloadedPunchCard

var punch_animation: PunchAnimation = PunchAnimation.new()

func _init():
	card_name = "Overloaded punch"
	effect_text = "Deals 10 damage. Applies Burn x3 to this slot."
	damage = 10
	card_type = Types.CardSlotType.ARM

func card_special_effect(_player: Player, _enemy: Enemy):
	var params: Dictionary = {
		"damage": damage,
		"attack_distance": 110.0,
		"attack_speed": 0.12,
		"impact_speed": 0.08,
		"shake_strength": 14.0,
		"tilt_angle": 10.0
	}
	await punch_animation.play(_player, _enemy, params)

	if current_slot:
		await current_slot.apply_burn(3)
