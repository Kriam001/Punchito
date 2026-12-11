extends Card
class_name OverloadedPunchCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Overloaded punch"
	effect_text = "Punches {hits} times. \nBurn x3."
	bonus_slot_effect = "Slot bonus: +2 damage."
	slot_bonus_values = {"hits": 2}
	damage = 8
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})
	if current_slot:
		await current_slot.apply_burn(3)
