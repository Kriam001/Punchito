extends Card
class_name EchoKickCard

var kick_animation: FlurryKickAnimation = FlurryKickAnimation.new()

func _init():
	card_name = "Echo kick"
	effect_text = "Kicks {hits} times.\nEcho."
	bonus_slot_effect = "Slot bonus: +1 extra kicks."
	slot_bonus_values = {"hits": 1}
	damage = 3
	card_type = Types.CardSlotType.LEG
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.UNCOMMON
	is_echo = true

func card_special_effect(_player: Player, _enemy: Enemy):
	await kick_animation.play(_player, _enemy, {"damage": get_value("hits")})
