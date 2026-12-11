extends Card
class_name HeadbuttCard

var headbutt_animation: FlurryHeadbuttAnimation = FlurryHeadbuttAnimation.new()

func _init():
	card_name = "Headbutt"
	effect_text = "Headbutts {hits} times."
	bonus_slot_effect = "Slot bonus: +4 hits."
	slot_bonus_values = {"hits": 4}
	damage = 4
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ATTACK


func card_special_effect(_player: Player, _enemy: Enemy):
	await headbutt_animation.play(_player, _enemy, {"damage": get_value("hits")})
