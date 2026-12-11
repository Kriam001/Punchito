extends Card
class_name BasicPunchAttackCard

#var punch_animation: PunchAnimation = PunchAnimation.new()
var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Strong punch"
	effect_text = "Punches {hits} times."
	bonus_slot_effect = "Slot bonus: +2 punches."
	slot_bonus_values = {"hits": 2}
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})
