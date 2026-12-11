extends Card
class_name SwiftStrikeCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Swift Strike"
	effect_text = "Punches {hits} times.\nSplit-second."
	bonus_slot_effect = "Slot bonus: +1 hit."
	slot_bonus_values = {"hits": 1}
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE
	is_split_second = true

func card_special_effect(_player: Player, _enemy: Enemy):
	await punch_animation.play(_player, _enemy, {"damage": get_value("hits")})
