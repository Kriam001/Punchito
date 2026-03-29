extends Card
class_name OverloadedPunchCard

#var punch_animation: PunchAnimation = PunchAnimation.new()
var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Overloaded punch"
	effect_text = "Punches 10 times. \nBurn x3."
	damage = 10
	card_type = Types.CardSlotType.ARM

func card_special_effect(_player: Player, _enemy: Enemy):
	var params: Dictionary = {
		"damage": damage,
		"attack_distance": 110.0,
		"attack_speed": 0.12,
		"hit_duration": 0.2,
		"hit_distance": 14.0
	}
	await punch_animation.play(_player, _enemy, params)

	if current_slot:
		await current_slot.apply_burn(3)
