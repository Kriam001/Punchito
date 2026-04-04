extends Card
class_name CounterattackCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Counterattack"
	effect_text = "Riposte: punches 10 times.\nOtherwise, does nothing.\nBuffer."
	damage = 10
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	is_buffered = true

func card_special_effect(_player: Player, _enemy: Enemy):
	if not _player.took_damage_last_turn:
		return

	var params: Dictionary = {
		"damage": damage,
	}
	await punch_animation.play(_player, _enemy, params)
