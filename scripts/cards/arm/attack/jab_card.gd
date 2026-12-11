extends Card
class_name JabCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Jab"
	effect_text = "Punches {hits} times.\nOpener: +2 punches."
	bonus_slot_effect = "Slot bonus: +1 punch."
	slot_bonus_values = {"hits": 1}
	damage = 2
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	return [extra("hits", 2, in_opener(), "Opener")]
