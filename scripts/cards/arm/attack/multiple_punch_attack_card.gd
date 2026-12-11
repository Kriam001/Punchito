extends Card
class_name MultiplePunchAttackCard

#var punch_animation: PunchAnimation = PunchAnimation.new()
var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Multiple punch"
	effect_text = "Punches {hits} times twice."
	bonus_slot_effect = "Slot bonus: +1 extra punch on each burst."
	slot_bonus_values = {"hits": 1}
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	# The value is the hits of each burst.
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits"), "burst_count": 2})
