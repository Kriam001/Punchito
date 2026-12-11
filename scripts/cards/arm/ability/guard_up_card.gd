extends Card
class_name GuardUpCard

var shield_animation: ShieldAnimation = ShieldAnimation.new()

func _init():
	card_name = "Guard up"
	effect_text = "Grants {shield} shield.\nFinisher: +2 shield."
	bonus_slot_effect = "Slot bonus: +2 shield."
	slot_bonus_values = {"shield": 2}
	shield = 4
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ABILITY
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	await shield_animation.play(_player, get_value("shield"))


func get_condition_extras() -> Array:
	return [extra("shield", 2, in_finisher(), "Finisher")]
