extends Card
class_name OverloadedPunchCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Overloaded punch"
	effect_text = "Punches 10 times. \nBurn x3. \nApplies Short-circuit."
	damage = 10
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK

func card_special_effect(_player: Player, _enemy: Enemy):
	var params: Dictionary = {
		"damage": damage,
	}
	await punch_animation.play(_player, _enemy, params)

	if current_slot:
		await current_slot.apply_burn(3)

	var ShortCircuitStatusScript = load("res://scripts/statuses/short_circuit_status.gd")
	_player.add_status(ShortCircuitStatusScript.new(2))
