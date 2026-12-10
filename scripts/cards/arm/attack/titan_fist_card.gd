extends Card
class_name TitanFistCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Titan fist"
	effect_text = "Punches {hits} times.\nEmpowered.\nShort-circuits you next turn."
	bonus_slot_effect = "Slot bonus: +3 punches."
	damage = 12
	is_empowered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.MYTHIC

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player) + (3 if has_bonus() else 0)
	await punch_animation.play(_player, _enemy, {"damage": hits})
	_player.add_status(ShortCircuitStatus.new(), true)
