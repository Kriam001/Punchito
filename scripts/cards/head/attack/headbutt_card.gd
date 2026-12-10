extends Card
class_name HeadbuttCard

var headbutt_animation: FlurryHeadbuttAnimation = FlurryHeadbuttAnimation.new()

func _init():
	card_name = "Headbutt"
	effect_text = "Headbutts {hits} times."
	bonus_slot_effect = "Slot bonus: +4 hits."
	damage = 4
	card_type = Types.CardSlotType.HEAD
	card_subtype = Card.CardSubtype.ATTACK


func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + (4 if has_bonus() else 0) + get_strength_bonus(_player)
	var params: Dictionary = {"damage": hits}
	await headbutt_animation.play(_player, _enemy, params)
