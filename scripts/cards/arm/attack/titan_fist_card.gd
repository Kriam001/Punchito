extends Card
class_name TitanFistCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Titan fist"
	effect_text = "Punches {hits} times.\nEmpowered.\nShort-circuits you next turn."
	bonus_slot_effect = "Slot bonus: +3 punches."
	slot_bonus_values = {"hits": 3}
	damage = 12
	is_empowered = true
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.MYTHIC

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})
	_player.add_status(ShortCircuitStatus.new(), true)
