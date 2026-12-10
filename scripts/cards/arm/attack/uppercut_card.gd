extends Card
class_name UppercutCard

var punch_animation: FlurryAnimation = FlurryAnimation.new()

func _init():
	card_name = "Uppercut"
	effect_text = "Punches {hits} times.\nFinisher: +3 punches."
	bonus_slot_effect = "Slot bonus: +1 punch."
	damage = 3
	card_type = Types.CardSlotType.ARM
	card_subtype = Card.CardSubtype.ATTACK
	rarity = Card.Rarity.COMMON

func card_special_effect(_player: Player, _enemy: Enemy):
	var hits: int = damage + get_strength_bonus(_player)
	if has_bonus():
		hits += 1
	if is_finisher:
		hits += 3
	await punch_animation.play(_player, _enemy, {"damage": hits})
