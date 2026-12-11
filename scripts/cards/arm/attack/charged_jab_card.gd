extends Card
class_name ChargedJabCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Charged jab"
	effect_text = "Punches {hits} times.\nChain {ACCESSORY}: +4 punches."
	bonus_slot_effect = "Slot bonus: +1 punch."
	slot_bonus_values = {"hits": 1}
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	return [extra("hits", 4, chained_after(Types.CardSlotType.ACCESORY), "Chain")]
