extends Card
class_name SwiftStrikeCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Swift Strike"
	effect_text = "Punches {hits} times.\nSplit-second."
	bonus_slot_effect = "Slot bonus: +1 hit."
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.RARE
	is_split_second = true

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + (1 if has_bonus() else 0) + get_strength_bonus(_player)
	var params: Dictionary = {
		"damage": hits,
	}
	await punch_animation.play(_player, _enemy, params)
