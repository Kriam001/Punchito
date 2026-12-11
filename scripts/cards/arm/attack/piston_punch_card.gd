extends Card
class_name PistonPunchCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Piston punch"
	effect_text = "Punches {hits} times.\nNode: +3 punches."
	bonus_slot_effect = "Slot bonus: +2 punches."
	slot_bonus_values = {"hits": 2}
	damage = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})


func get_condition_extras() -> Array:
	return [extra("hits", 3, in_node(), "Node")]
